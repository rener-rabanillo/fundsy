import 'package:intl/intl.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/search/domain/entities/search_result.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

/// In-memory search over everything on the device (offline-first: the data
/// is local, so the whole index is built once per search screen and every
/// keystroke filters it synchronously).
///
/// What each kind matches on:
/// - accounts: name, type and balance;
/// - categories: name and type (income/expense);
/// - goals: name and target amount;
/// - transactions: description, note, category name, account names, type,
///   amount, and date/time in several spellings ("Dec 9", "December 9, 2026",
///   "2026-12-09", "12/9/2026", "Tuesday", "3:45 PM"…).
///
/// A query matches when every word of it appears in the item (in any order,
/// case-insensitive). Amounts match with or without the currency symbol,
/// thousands separators and decimals ("1250", "1,250.00", "₱1,250"). Best
/// matches come first: names that start with the query, then names that
/// contain it, then items that contain it as a phrase; transactions otherwise
/// newest first, everything else by name.
final class SearchIndex {
  SearchIndex._(this._entries);

  factory SearchIndex.build({
    required List<Account> accounts,
    required List<Category> categories,
    required List<Goal> goals,
    required List<TransactionEntry> transactions,
  }) {
    final accountsById = {for (final account in accounts) account.id: account};
    final categoriesById = {for (final category in categories) category.id: category};
    return SearchIndex._([
      for (final account in accounts)
        _Entry(AccountHit(account), [account.name, account.type.label, ..._amountTexts(account.balance)]),
      for (final category in categories) _Entry(CategoryHit(category), [category.name, category.type.label]),
      for (final goal in goals) _Entry(GoalHit(goal), [goal.name, ..._amountTexts(goal.targetAmount)]),
      for (final entry in transactions) _transactionEntry(entry, accountsById, categoriesById),
    ]);
  }

  final List<_Entry> _entries;

  /// Every match of [query], grouped by kind. Empty for a blank query.
  SearchResults search(String query) {
    final tokens = _tokens(query);
    if (tokens.isEmpty) return SearchResults.empty;
    final phrase = _normalize(query);
    final scored = <(_Entry, int)>[
      for (final entry in _entries)
        if (tokens.every(entry.text.contains)) (entry, entry.score(phrase)),
    ]..sort((a, b) => _compare(a.$1, a.$2, b.$1, b.$2));
    final hits = <SearchKind, List<SearchHit>>{};
    for (final (entry, _) in scored) {
      (hits[entry.hit.kind] ??= []).add(entry.hit);
    }
    return SearchResults(query.trim(), hits);
  }

  /// Up to [limit] distinct names that match [query], best first, to offer
  /// while the user types.
  List<SearchSuggestion> suggest(String query, {int limit = 8}) {
    final results = search(query);
    final phrase = _normalize(query);
    final hits = [for (final kind in results.kinds) ...results.of(kind)]
      ..sort((a, b) => _titleScore(b.title, phrase).compareTo(_titleScore(a.title, phrase)));
    final suggestions = <SearchSuggestion>[];
    final seen = <String>{};
    for (final hit in hits) {
      final title = hit.title.trim();
      if (title.isEmpty || !seen.add(title.toLowerCase())) continue;
      suggestions.add(SearchSuggestion(title, hit.kind));
      if (suggestions.length == limit) break;
    }
    return suggestions;
  }

  static int _compare(_Entry a, int scoreA, _Entry b, int scoreB) {
    if (scoreA != scoreB) return scoreB.compareTo(scoreA);
    if (a.hit.kind != b.hit.kind) return a.hit.kind.index.compareTo(b.hit.kind.index);
    return switch ((a.hit, b.hit)) {
      (TransactionHit(entry: final x), TransactionHit(entry: final y)) => y.occurredAt.compareTo(x.occurredAt),
      _ => a.hit.title.toLowerCase().compareTo(b.hit.title.toLowerCase()),
    };
  }

  static _Entry _transactionEntry(
    TransactionEntry entry,
    Map<String, Account> accounts,
    Map<String, Category> categories,
  ) {
    final category = categories[entry.categoryId];
    final accountNames = switch (entry) {
      SingleEntry(:final transaction) => [accounts[transaction.accountId]?.name],
      TransferEntry(:final transfer) => [
        accounts[transfer.sourceAccountId]?.name,
        accounts[transfer.destinationAccountId]?.name,
      ],
    };
    final title = switch (entry) {
      _ when entry.description.trim().isNotEmpty => entry.description,
      TransferEntry() => 'Transfer',
      _ => category?.name ?? entry.type.label,
    };
    return _Entry(TransactionHit(entry, title), [
      entry.description,
      ?entry.note,
      ?category?.name,
      ...accountNames.nonNulls,
      entry.type.label,
      ..._amountTexts(entry.amount),
      ..._dateTexts(entry.occurredAt),
    ]);
  }

  /// "1250.00", "1,250.00", "₱1,250.00", "₱1250.00" (and "1250" for whole
  /// amounts) for the absolute amount.
  static List<String> _amountTexts(Money amount) {
    final absolute = amount.isNegative ? -amount : amount;
    final digits = absolute.currency.decimalDigits;
    final plain = absolute.format(digits > 0 ? '0.${'0' * digits}' : '0');
    final grouped = absolute.format(digits > 0 ? '#,##0.${'0' * digits}' : '#,##0');
    final symbol = absolute.currency.symbol;
    return [plain, grouped, '$symbol$plain', '$symbol$grouped'];
  }

  static final List<DateFormat> _dateFormats = [
    DateFormat('yyyy-MM-dd'),
    DateFormat('M/d/yyyy'),
    DateFormat('MM/dd/yyyy'),
    DateFormat('MMM d, yyyy'),
    DateFormat('MMMM d, yyyy'),
    DateFormat('d MMM yyyy'),
    DateFormat('EEEE'),
    DateFormat('h:mm a'),
    DateFormat('HH:mm'),
  ];

  static List<String> _dateTexts(DateTime date) => [for (final format in _dateFormats) format.format(date)];

  /// 3: the name starts with the query; 2: the name contains it; 0 otherwise.
  static int _titleScore(String title, String phrase) {
    final name = _normalize(title);
    if (name.startsWith(phrase)) return 3;
    if (name.contains(phrase)) return 2;
    return 0;
  }

  /// Lower case, single spaces, and intl's narrow/no-break spaces ("3:45 PM")
  /// as plain spaces.
  static String _normalize(String text) =>
      text.toLowerCase().replaceAll(RegExp(r'[  ]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

  /// The query's words, without trailing punctuation ("Dec." → "dec",
  /// "9," → "9"); separators inside a word stay ("1,250.00").
  static List<String> _tokens(String query) => [
    for (final word in _normalize(query).split(' '))
      if (word.replaceAll(RegExp(r'[.,;:!?]+$'), '') case final token when token.isNotEmpty) token,
  ];
}

final class _Entry {
  _Entry(this.hit, List<String> fields) : text = SearchIndex._normalize(fields.join(' | '));

  final SearchHit hit;

  /// Every searchable field, normalized and joined.
  final String text;

  int score(String phrase) {
    final title = SearchIndex._titleScore(hit.title, phrase);
    if (title > 0) return title;
    return text.contains(phrase) ? 1 : 0;
  }
}
