import 'package:money2/money2.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/receipts/domain/entities/receipt_interpretation.dart';
import 'package:fundsy/features/receipts/domain/services/receipt_category_keywords.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

/// Reads a receipt's details from its recognized text with fixed rules, on
/// the device (no connection, no AI):
///
/// - **amount**: the total on a labeled line (`GRAND TOTAL`, `AMOUNT DUE`,
///   `TOTAL`…), never the subtotal, VAT, cash tendered or change; a label
///   alone on its line takes the amount on the next line or two;
/// - **date and time**: `YYYY-MM-DD`, `MM/DD/YYYY` or `DD/MM/YYYY` (whichever
///   isn't in the future; left out when both could be), or a month name
///   (`Dec 11, 2026`, `11 Dec 2026`), with the first time printed;
/// - **description**: the store name, the first meaningful line at the top;
/// - **type**: a refund when the receipt says so, otherwise a purchase;
/// - **account**: the account whose name has the card's last four digits, or
///   whose name is printed on the receipt (e.g. `GCASH`), when only one fits;
/// - **category**: the one used most for earlier purchases from the same
///   store, otherwise the best match of the categories' names and the default
///   categories' keywords ([ReceiptCategoryKeywords]).
///
/// Anything it can't tell is left null. [ScanReceipt] checks the result.
class ReceiptTextReader {
  const ReceiptTextReader(this._currency);

  final Currency _currency;

  /// [history] is the user's earlier transactions, newest first or in any
  /// order, used to repeat the category of earlier purchases from a store.
  ReceiptInterpretation read(
    String text, {
    required List<Account> accounts,
    required List<Category> categories,
    required DateTime now,
    List<Transaction> history = const [],
  }) {
    final lines = [
      for (final line in text.split('\n'))
        if (line.replaceAll(RegExp(r'\s+'), ' ').trim() case final clean when clean.isNotEmpty) clean,
    ];
    final type = _hasAny(_words(text), _refundWords) ? TransactionType.inflow : TransactionType.outflow;
    final store = _storeName(lines);
    return ReceiptInterpretation(
      type: type,
      occurredAt: _occurredAt(lines, now),
      amount: _total(lines),
      description: store,
      accountId: _account(text, accounts),
      categoryId: _category(
        lines,
        store: store,
        categories: [
          for (final category in categories)
            if (category.type == (type == TransactionType.inflow ? CategoryType.income : CategoryType.expense))
              category,
        ],
        history: history,
      ),
    );
  }

  // ---------------------------------------------------------------- amount

  /// Total labels, strongest first.
  static const _totalLabels = [
    'grand total',
    'total amount due',
    'amount due',
    'total due',
    'balance due',
    'amount payable',
    'total payable',
    'net amount',
    'total amount',
    'kabuuan',
    'total',
  ];

  /// Lines with these words aren't the total, even with a total label
  /// ("SUBTOTAL", "TOTAL QTY", "VAT", "CASH", "CHANGE"…).
  static const _notTotalWords = [
    'sub',
    'subtotal',
    'qty',
    'quantity',
    'item',
    'items',
    'savings',
    'saved',
    'discount',
    'vat',
    'vatable',
    'tax',
    'exempt',
    'cash',
    'tendered',
    'tender',
    'change',
    'points',
  ];

  /// An amount: `1,500.00`, `1500.00`, `660,80`, `1.500,00` or `1500`. The
  /// last `.` or `,` followed by exactly two digits is the decimal point.
  static final _amountPattern = RegExp(r'(?<![\d.,])(\d{1,3}(?:[.,]\d{3})+|\d+)(?:[.,](\d{2}))?(?![\d]|[.,]\d)');

  /// A line holding only an amount, maybe with a currency sign or code.
  static final _amountOnlyLine = RegExp(r'^[^\da-zA-Z]*(?:[a-zA-Z]{1,3}\.?\s*)?[\d.,]+\s*$');

  Money? _total(List<String> lines) {
    Money? best;
    var bestRank = _totalLabels.length;
    for (var index = 0; index < lines.length; index++) {
      final words = _words(lines[index]);
      if (_hasAny(words, _notTotalWords)) continue;
      final rank = _totalLabels.indexWhere((label) => _has(words, label));
      if (rank < 0 || rank > bestRank) continue;
      var amount = _lastAmount(lines[index]);
      // A label alone on its line: the amount is printed under it.
      for (var next = index + 1; amount == null && next < lines.length && next <= index + 2; next++) {
        if (_amountOnlyLine.hasMatch(lines[next])) amount = _lastAmount(lines[next]);
      }
      if (amount != null) {
        best = amount;
        bestRank = rank;
      }
    }
    return best;
  }

  /// The last amount on [line]: one with decimals if there is any, otherwise
  /// a whole number that isn't part of a date or time.
  Money? _lastAmount(String line) {
    final matches = _amountPattern.allMatches(line).toList();
    RegExpMatch? match = matches.where((match) => match.group(2) != null).lastOrNull;
    match ??= matches.where((match) {
      final before = match.start > 0 ? line[match.start - 1] : ' ';
      final after = match.end < line.length ? line[match.end] : ' ';
      return !'/:-%'.contains(before) && !'/:-%'.contains(after);
    }).lastOrNull;
    if (match == null) return null;
    final whole = match.group(1)!.replaceAll(RegExp(r'[.,]'), '');
    if (whole.length > 12) return null;
    try {
      return Money.parseWithCurrency('$whole.${match.group(2) ?? '00'}', _currency);
    } catch (_) {
      return null;
    }
  }

  // ----------------------------------------------------------- date & time

  static const _months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];

  static final _isoDate = RegExp(r'(?<!\d)(\d{4})[/\-.](\d{1,2})[/\-.](\d{1,2})(?!\d)');
  static final _numericDate = RegExp(r'(?<!\d)(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{4}|\d{2})(?!\d)');
  static final _dayMonthName = RegExp(
    r'(?<!\d)(\d{1,2})(?:st|nd|rd|th)?[\s\-.,]*(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\.?[\s\-.,]*(\d{4}|\d{2})(?!\d)',
    caseSensitive: false,
  );
  static final _monthNameDay = RegExp(
    r'(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\.?[\s\-.]*(\d{1,2})(?:st|nd|rd|th)?,?[\s\-.,]*(\d{4}|\d{2})(?!\d)',
    caseSensitive: false,
  );
  static final _time = RegExp(
    r'(?<![\d:])(\d{1,2}):(\d{2})(?::(\d{2}))?(?!\d)(?:\s*([ap])\.?\s?m\b\.?)?',
    caseSensitive: false,
  );

  DateTime? _occurredAt(List<String> lines, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    for (final line in lines) {
      final date = _date(line, today);
      if (date == null) continue;
      final time = _timeOf(line) ?? lines.map(_timeOf).nonNulls.firstOrNull;
      final at = time == null ? date : date.add(time);
      return at.isAfter(now) ? date : at;
    }
    return null;
  }

  /// The first date on [line] that isn't after [today].
  DateTime? _date(String line, DateTime today) {
    DateTime? usable(DateTime? date) => date != null && !date.isAfter(today) ? date : null;

    for (final match in _isoDate.allMatches(line)) {
      final date = usable(_validDate(_int(match, 1), _int(match, 2), _int(match, 3)));
      if (date != null) return date;
    }
    for (final match in _numericDate.allMatches(line)) {
      final year = _year(match.group(3)!);
      final first = _int(match, 1);
      final second = _int(match, 2);
      final monthFirst = usable(_validDate(year, first, second));
      final dayFirst = usable(_validDate(year, second, first));
      // Both readings possible and different: the date is left to the user.
      if (monthFirst != null && dayFirst != null && monthFirst != dayFirst) continue;
      final date = monthFirst ?? dayFirst;
      if (date != null) return date;
    }
    for (final match in _dayMonthName.allMatches(line)) {
      final date = usable(_validDate(_year(match.group(3)!), _month(match.group(2)!), _int(match, 1)));
      if (date != null) return date;
    }
    for (final match in _monthNameDay.allMatches(line)) {
      final date = usable(_validDate(_year(match.group(3)!), _month(match.group(1)!), _int(match, 2)));
      if (date != null) return date;
    }
    return null;
  }

  /// The first time of day on [line], as the time since midnight.
  static Duration? _timeOf(String line) {
    for (final match in _time.allMatches(line)) {
      var hour = _int(match, 1);
      final minute = _int(match, 2);
      final second = match.group(3) == null ? 0 : _int(match, 3);
      final half = match.group(4)?.toLowerCase();
      if (half != null) {
        if (hour < 1 || hour > 12) continue;
        hour = hour % 12 + (half == 'p' ? 12 : 0);
      }
      if (hour > 23 || minute > 59 || second > 59) continue;
      return Duration(hours: hour, minutes: minute, seconds: second);
    }
    return null;
  }

  static int _int(RegExpMatch match, int group) => int.parse(match.group(group)!);

  static int _year(String text) => text.length == 2 ? 2000 + int.parse(text) : int.parse(text);

  static int _month(String name) => _months.indexOf(name.substring(0, 3).toLowerCase()) + 1;

  /// The date, or null when it doesn't exist (2026-02-30) or is before 2000.
  static DateTime? _validDate(int year, int month, int day) {
    if (year < 2000 || month < 1 || month > 12 || day < 1) return null;
    final date = DateTime(year, month, day);
    return date.month == month && date.day == day ? date : null;
  }

  // ----------------------------------------------------------------- store

  /// Lines at the top that aren't the store's name.
  static const _notStoreWords = [
    'official',
    'receipt',
    'invoice',
    'sales',
    'tin',
    'vat',
    'reg',
    'tel',
    'phone',
    'mobile',
    'telephone',
    'www',
    'http',
    'https',
    'com',
    'welcome',
    'date',
    'time',
    'cashier',
    'terminal',
    'pos',
    'min',
    'sn',
    'order',
    'table',
    'customer',
    'copy',
  ];

  static String? _storeName(List<String> lines) {
    for (final line in lines.take(6)) {
      final letters = line.replaceAll(RegExp('[^A-Za-z]'), '');
      if (letters.length < 3 || letters.length * 2 < line.replaceAll(' ', '').length) continue;
      if (_hasAny(_words(line), _notStoreWords)) continue;
      final name = line.replaceAll(RegExp(r'^[^A-Za-z0-9]+|[^A-Za-z0-9.)!]+$'), '');
      return name == name.toUpperCase() ? _titleCase(name) : name;
    }
    return null;
  }

  /// "SAVEMORE GROCERY" → "Savemore Grocery".
  static String _titleCase(String text) => text
      .toLowerCase()
      .split(' ')
      .map((word) => word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');

  // --------------------------------------------------------------- account

  static final _cardDigits = RegExp(
    r'(?:[*xX•#]{2,}\s*|ending(?:\s+in)?\s*|card\s*(?:no\.?|number)?\s*:?\s*)(\d{4})(?!\d)',
    caseSensitive: false,
  );

  static String? _account(String text, List<Account> accounts) {
    final digits = {for (final match in _cardDigits.allMatches(text)) match.group(1)!};
    final words = _words(text);
    final matches = {
      for (final account in accounts)
        if (digits.any(account.name.contains) ||
            (_normalize(account.name).length >= 3 && _has(words, _normalize(account.name))))
          account.id,
    };
    return matches.length == 1 ? matches.single : null;
  }

  // -------------------------------------------------------------- category

  /// Phrases that make the receipt a refund. Not "refund" or "return" alone:
  /// footers often say "NO REFUND, NO EXCHANGE" or "RETURNS WITHIN 7 DAYS".
  static const _refundWords = [
    'refund receipt',
    'refund slip',
    'refund amount',
    'amount refunded',
    'refunded',
    'return slip',
    'credit memo',
    'reversal',
  ];

  /// Hits in the store's name weigh more than hits in the items.
  static const _storeWeight = 3;

  static String? _category(
    List<String> lines, {
    required String? store,
    required List<Category> categories,
    required List<Transaction> history,
  }) {
    if (categories.isEmpty) return null;
    final ids = {for (final category in categories) category.id};

    // The category used most for earlier purchases from the same store.
    final storeKey = store == null ? '' : _normalize(store);
    if (storeKey.length >= 3) {
      final counts = <String, int>{};
      final newestFirst = [...history]..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
      for (final transaction in newestFirst) {
        final id = transaction.categoryId;
        if (transaction.kind != TransactionKind.standard || id == null || !ids.contains(id)) continue;
        if (_has(_words(transaction.note ?? ''), storeKey) || _has(_words(transaction.description), storeKey)) {
          counts[id] = (counts[id] ?? 0) + 1;
        }
      }
      if (counts.isNotEmpty) {
        final most = counts.values.reduce((a, b) => a > b ? a : b);
        // Ties go to the most recent (the map keeps the order of first sight).
        return counts.entries.firstWhere((entry) => entry.value == most).key;
      }
    }

    // The categories' names and the default categories' keywords.
    final storeWords = _words(store ?? '');
    final textWords = _words(lines.join('\n'));
    final scores = <String, int>{};
    for (final category in categories) {
      final keywords = {
        ..._nameKeywords(category.name),
        for (final entry in ReceiptCategoryKeywords.byCategory.entries)
          if (entry.key.id == category.id) ...entry.value,
      };
      var score = 0;
      for (final keyword in keywords) {
        if (_has(storeWords, keyword)) score += _storeWeight;
        if (_has(textWords, keyword)) score++;
      }
      if (score > 0) scores[category.id] = score;
    }
    if (scores.isEmpty) return null;
    final best = scores.values.reduce((a, b) => a > b ? a : b);
    final winners = [
      for (final entry in scores.entries)
        if (entry.value == best) entry.key,
    ];
    return winners.length == 1 ? winners.single : null;
  }

  /// A category's name with its singular or plural ("Groceries" → "grocery",
  /// "Food" → "foods").
  static Set<String> _nameKeywords(String name) {
    final normalized = _normalize(name);
    if (normalized.length < 3) return const {};
    return {
      normalized,
      if (!normalized.endsWith('s')) '${normalized}s',
      if (normalized.endsWith('ies')) '${normalized.substring(0, normalized.length - 3)}y',
      if (normalized.endsWith('s') && !normalized.endsWith('ss')) normalized.substring(0, normalized.length - 1),
    };
  }

  // ------------------------------------------------------------------ text

  /// Lower case, letters and digits only, single spaces.
  static String _normalize(String text) => text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

  /// [text] normalized and padded with spaces, for whole-word lookups.
  static String _words(String text) => ' ${_normalize(text)} ';

  /// True when [phrase] (normalized) appears in [words] as whole words.
  static bool _has(String words, String phrase) => phrase.isNotEmpty && words.contains(' $phrase ');

  static bool _hasAny(String words, List<String> phrases) => phrases.any((phrase) => _has(words, phrase));
}
