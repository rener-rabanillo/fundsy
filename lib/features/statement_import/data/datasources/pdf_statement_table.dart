import 'dart:math' as math;

import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/statement_import/domain/entities/statement_preview.dart';
import 'package:fundsy/features/statement_import/domain/entities/statement_table.dart';
import 'package:fundsy/features/statement_import/domain/services/statement_validator.dart';

/// One word of a PDF page and its box, with y growing downwards (the PDF's
/// own y axis is flipped before this).
final class PdfWord {
  const PdfWord({
    required this.page,
    required this.text,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  final int page;
  final String text;
  final double left;
  final double top;
  final double right;
  final double bottom;

  double get height => bottom - top;

  double get centerY => (top + bottom) / 2;

  @override
  String toString() => 'PdfWord($page, "$text", $left, $top, $right, $bottom)';
}

/// One character of a page's text and its box, y growing downwards.
typedef PdfCharBox = ({String char, double left, double top, double right, double bottom});

/// Joins a page's characters into words: whitespace ends a word, and so does
/// a jump to another line (a box that doesn't overlap the word vertically) or a horizontal gap wider than a third of the
/// character height (PDFs often place words apart without a space).
List<PdfWord> pdfWordsOf(int page, List<PdfCharBox> chars) {
  final words = <PdfWord>[];
  final buffer = StringBuffer();
  double? left, top, right, bottom;

  void flush() {
    if (buffer.isNotEmpty) {
      words.add(PdfWord(page: page, text: buffer.toString(), left: left!, top: top!, right: right!, bottom: bottom!));
    }
    buffer.clear();
    left = top = right = bottom = null;
  }

  for (final box in chars) {
    if (box.char.trim().isEmpty || box.right <= box.left) {
      flush();
      continue;
    }
    if (buffer.isNotEmpty) {
      final height = bottom! - top!;
      // Glyph boxes are tight: a comma hangs below the digits around it and
      // shares little of their height, so only a box with no vertical overlap
      // with the word is on another line.
      final newLine = box.top >= bottom! || box.bottom <= top!;
      final gap = box.left - right!;
      if (newLine || gap > height / 3 || gap < -height) flush();
    }
    buffer.write(box.char);
    left = left == null ? box.left : math.min(left!, box.left);
    top = top == null ? box.top : math.min(top!, box.top);
    right = right == null ? box.right : math.max(right!, box.right);
    bottom = bottom == null ? box.bottom : math.max(bottom!, box.bottom);
  }
  flush();
  return words;
}

/// Rebuilds a statement's table from the words on its pages.
///
/// 1. Words on the same baseline form a line; words close together on a line
///    form a cell (a column gap is wider than a space).
/// 2. The heading row is the first line whose cells name Date and time,
///    Description, Debit and Credit (the same names a CSV accepts). Every cell
///    of that line becomes a column, ignored ones (Balance…) included, so
///    their values can't leak into a neighbor.
/// 3. Each later cell goes to the column its horizontal span overlaps most.
/// 4. A line with a date starts a record. A line with only description text,
///    right under a record, continues its description (wrapped text). Page
///    footers (`Page 1 of 3`) and dateless summary lines (`Total…`, `Ending
///    balance…`) are skipped; anything else becomes a record without a date,
///    which then fails validation where the user can see it.
/// 5. Repeated heading rows on later pages are skipped.
abstract final class PdfStatementTableBuilder {
  static final RegExp _pageFooter = RegExp(r'^page\s*\d+(\s*(of|/)\s*\d+)?$', caseSensitive: false);
  static final RegExp _summary = RegExp(
    r'\b(total|totals|subtotal|beginning balance|opening balance|ending balance|closing balance|balance forward)\b',
    caseSensitive: false,
  );
  static final RegExp _startsWithDigitOrMonth = RegExp(
    r'^(\d|(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\.?\s+\d)',
    caseSensitive: false,
  );

  /// Throws [RuleViolationException] when there are no words (a scanned
  /// PDF) or no heading row.
  static StatementTable build(List<PdfWord> words) {
    if (words.every((word) => word.text.trim().isEmpty)) {
      throw const RuleViolationException('The PDF has no readable text.', code: AppErrorCode.statementPdfNoText);
    }

    final lines = _lines(words);
    List<_Column>? columns;
    List<String>? heading;
    final rows = <List<String>>[];
    _Line? lastRecordLine;

    for (final line in lines) {
      final cells = _cells(line);
      if (_isHeading(cells)) {
        if (columns == null) {
          columns = _columns(cells);
          heading = [for (final cell in cells) cell.text];
        }
        lastRecordLine = null;
        continue;
      }
      if (columns == null) continue;

      final text = line.words.map((word) => word.text).join(' ').trim();
      if (text.isEmpty || _pageFooter.hasMatch(text)) continue;

      final values = _assign(cells, columns);
      final dateIndex = columns.indexWhere((column) => column.kind == StatementColumn.dateTime);
      final descriptionIndex = columns.indexWhere((column) => column.kind == StatementColumn.description);
      final hasDate = values[dateIndex].isNotEmpty && _startsWithDigitOrMonth.hasMatch(values[dateIndex]);

      if (!hasDate) {
        final onlyDescription = [
          for (var index = 0; index < values.length; index++)
            if (index != descriptionIndex && values[index].isNotEmpty) index,
        ].isEmpty;
        final previous = lastRecordLine;
        final closeToPrevious =
            previous != null && previous.page == line.page && line.top - previous.bottom < 1.5 * line.height;
        if (onlyDescription && closeToPrevious && rows.isNotEmpty) {
          final last = rows.last;
          last[descriptionIndex] = '${last[descriptionIndex]} ${values[descriptionIndex]}'.trim();
          lastRecordLine = line;
          continue;
        }
        if (_summary.hasMatch(text) || onlyDescription) {
          lastRecordLine = null;
          continue;
        }
      }

      rows.add(values);
      lastRecordLine = line;
    }

    if (heading == null) {
      throw const RuleViolationException(
        'No table with Date and time, Description, Debit and Credit headings was found.',
        code: AppErrorCode.statementPdfNoTable,
      );
    }
    return StatementTable([heading, ...rows]);
  }

  /// Groups words into lines by page and vertical position, top to bottom.
  static List<_Line> _lines(List<PdfWord> words) {
    final sorted = words.where((word) => word.text.trim().isNotEmpty).toList()
      ..sort((a, b) {
        final byPage = a.page.compareTo(b.page);
        return byPage != 0 ? byPage : a.centerY.compareTo(b.centerY);
      });

    final lines = <_Line>[];
    for (final word in sorted) {
      final current = lines.isEmpty ? null : lines.last;
      if (current != null &&
          current.page == word.page &&
          (word.centerY - current.centerY).abs() <= 0.5 * math.min(word.height, current.height)) {
        current.add(word);
      } else {
        lines.add(_Line(word));
      }
    }
    for (final line in lines) {
      line.words.sort((a, b) => a.left.compareTo(b.left));
    }
    return lines;
  }

  /// Splits a line into cells where the gap between words is wider than
  /// about one character height (a space is about a quarter of one).
  static List<_Cell> _cells(_Line line) {
    final cells = <_Cell>[];
    for (final word in line.words) {
      final last = cells.isEmpty ? null : cells.last;
      if (last != null && word.left - last.right <= 0.9 * line.height) {
        last.add(word);
      } else {
        cells.add(_Cell(word));
      }
    }
    return cells;
  }

  static bool _isHeading(List<_Cell> cells) {
    final kinds = cells.map((cell) => StatementValidator.columnFor(cell.text)).nonNulls.toSet();
    return kinds.containsAll(StatementValidator.requiredColumns);
  }

  /// Each heading cell owns the span from halfway to its left neighbor to
  /// halfway to its right neighbor; the outer ones extend to the page edges.
  static List<_Column> _columns(List<_Cell> cells) => [
    for (var index = 0; index < cells.length; index++)
      _Column(
        kind: StatementValidator.columnFor(cells[index].text),
        left: index == 0 ? double.negativeInfinity : (cells[index - 1].right + cells[index].left) / 2,
        right: index == cells.length - 1 ? double.infinity : (cells[index].right + cells[index + 1].left) / 2,
      ),
  ];

  /// The text of each column on this line (cells joined by a space).
  static List<String> _assign(List<_Cell> cells, List<_Column> columns) {
    final values = List.filled(columns.length, '');
    for (final cell in cells) {
      var best = 0;
      var bestOverlap = double.negativeInfinity;
      for (var index = 0; index < columns.length; index++) {
        final column = columns[index];
        final overlap = math.min(cell.right, column.right) - math.max(cell.left, column.left);
        if (overlap > bestOverlap) {
          best = index;
          bestOverlap = overlap;
        }
      }
      values[best] = values[best].isEmpty ? cell.text : '${values[best]} ${cell.text}';
    }
    return values;
  }
}

final class _Line {
  _Line(PdfWord first) : page = first.page, words = [first], top = first.top, bottom = first.bottom;

  final int page;
  final List<PdfWord> words;
  double top;
  double bottom;

  double get height => bottom - top;

  double get centerY => (top + bottom) / 2;

  void add(PdfWord word) {
    words.add(word);
    top = math.min(top, word.top);
    bottom = math.max(bottom, word.bottom);
  }
}

final class _Cell {
  _Cell(PdfWord first) : words = [first], left = first.left, right = first.right;

  final List<PdfWord> words;
  final double left;
  double right;

  String get text => words.map((word) => word.text).join(' ');

  void add(PdfWord word) {
    words.add(word);
    right = math.max(right, word.right);
  }
}

final class _Column {
  const _Column({required this.kind, required this.left, required this.right});

  /// Null for a column the importer ignores (Balance, Reference…).
  final StatementColumn? kind;
  final double left;
  final double right;
}
