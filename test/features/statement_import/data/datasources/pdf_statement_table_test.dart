import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/statement_import/data/datasources/pdf_statement_table.dart';

/// Lays words out like a PDF page: 10pt text, a 4pt space between words of a
/// cell, every row 14pt below the last.
final class _Page {
  _Page(this.page);

  final int page;
  final List<PdfWord> words = [];
  double _y = 40;

  /// Each cell is `(x, text)`; its words are placed left to right from x.
  void line(List<(double, String)> cells, {double gapAfter = 4}) {
    for (final (x, text) in cells) {
      var left = x;
      for (final word in text.split(' ')) {
        final width = word.length * 5.0;
        words.add(PdfWord(page: page, text: word, left: left, top: _y, right: left + width, bottom: _y + 10));
        left += width + 3;
      }
    }
    _y += 10 + gapAfter;
  }

  void skip(double points) => _y += points;
}

const _date = 40.0;
const _description = 120.0;
const _debit = 330.0;
const _credit = 400.0;
const _balance = 470.0;

List<(double, String)> _heading() => [
  (_date, 'Date'),
  (_description, 'Description'),
  (_debit, 'Debit'),
  (_credit, 'Credit'),
  (_balance, 'Balance'),
];

void main() {
  test('rebuilds rows, keeps ignored columns apart and joins wrapped descriptions', () {
    final page = _Page(1)
      ..line([(_date, 'ACME BANK Statement of account')])
      ..line([(_date, 'Period: Dec 1 - Dec 31, 2026')])
      ..skip(20)
      ..line(_heading())
      ..line([(_date, 'Dec 01, 2026'), (_description, 'Coffee shop'), (_debit + 5, '120.50'), (_balance, '9,879.50')])
      ..line([
        (_date, 'Dec 02, 2026'),
        (_description, 'Transfer from'),
        (_credit, '25,000.00'),
        (_balance, '34,879.50'),
      ])
      ..line([(_description, 'ACME PAYROLL INC')])
      ..skip(30)
      ..line([(_description, 'Total'), (_debit, '120.50'), (_credit, '25,000.00')])
      ..line([(250, 'Page 1 of 1')]);

    final table = PdfStatementTableBuilder.build(page.words);

    expect(table.rows, [
      ['Date', 'Description', 'Debit', 'Credit', 'Balance'],
      ['Dec 01, 2026', 'Coffee shop', '120.50', '', '9,879.50'],
      ['Dec 02, 2026', 'Transfer from ACME PAYROLL INC', '', '25,000.00', '34,879.50'],
    ]);
  });

  test('continues the table on later pages and skips the repeated heading', () {
    final first = _Page(1)
      ..line(_heading())
      ..line([(_date, '2026-12-01'), (_description, 'Lunch'), (_debit, '250.00')]);
    final second = _Page(2)
      ..line(_heading())
      ..line([(_date, '2026-12-02'), (_description, 'Refund'), (_credit, '50.00')]);

    final table = PdfStatementTableBuilder.build([...second.words, ...first.words]);

    expect(table.rows.skip(1), [
      ['2026-12-01', 'Lunch', '250.00', '', ''],
      ['2026-12-02', 'Refund', '', '50.00', ''],
    ]);
  });

  test('a dateless row with an amount is kept so validation can flag it', () {
    final page = _Page(1)
      ..line(_heading())
      ..line([(_date, '2026-12-01'), (_description, 'Lunch'), (_debit, '250.00')])
      ..line([(_description, 'Service charge'), (_debit, '10.00')]);

    expect(PdfStatementTableBuilder.build(page.words).rows.last, ['', 'Service charge', '10.00', '', '']);
  });

  test('multi-word headings match the CSV aliases', () {
    final page = _Page(1)
      ..line([
        (_date, 'Transaction Date'),
        (_description + 40, 'Particulars'),
        (_debit, 'Withdrawals'),
        (_credit + 30, 'Deposits'),
      ])
      ..line([(_date, '01 Dec 2026'), (_description + 40, 'ATM'), (_debit, '1,000.00')]);

    final table = PdfStatementTableBuilder.build(page.words);

    expect(table.rows.first, ['Transaction Date', 'Particulars', 'Withdrawals', 'Deposits']);
    expect(table.rows.last, ['01 Dec 2026', 'ATM', '1,000.00', '']);
  });

  test('throws when there is no text or no heading row', () {
    expect(
      () => PdfStatementTableBuilder.build(const []),
      throwsA(isA<RuleViolationException>().having((e) => e.code, 'code', AppErrorCode.statementPdfNoText)),
    );
    final page = _Page(1)..line([(_date, 'Just a letter')]);
    expect(
      () => PdfStatementTableBuilder.build(page.words),
      throwsA(isA<RuleViolationException>().having((e) => e.code, 'code', AppErrorCode.statementPdfNoTable)),
    );
  });

  group('pdfWordsOf', () {
    PdfCharBox char(String c, double left, {double top = 0}) =>
        (char: c, left: left, top: top, right: left + 5, bottom: top + 10);

    test('splits on spaces, on wide gaps and on new lines', () {
      final words = pdfWordsOf(1, [
        char('A', 0),
        char('B', 5),
        char(' ', 10),
        char('C', 15),
        char('D', 40), // a 20pt gap without a space
        char('E', 0, top: 20), // the next line
      ]);

      expect(words.map((word) => word.text), ['AB', 'C', 'D', 'E']);
      expect(words.first.left, 0);
      expect(words.first.right, 10);
    });

    test('keeps a comma that hangs below the digits in the same word', () {
      final words = pdfWordsOf(1, [
        char('3', 0),
        (char: ',', left: 5, top: 8, right: 7, bottom: 12), // below the baseline
        char('0', 7),
        char('0', 12),
      ]);

      expect(words.map((word) => word.text), ['3,00']);
      expect(words.single.bottom, 12);
    });
  });
}
