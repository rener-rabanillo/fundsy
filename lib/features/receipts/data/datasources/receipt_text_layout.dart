/// One line of text the recognizer found, with its box in image pixels.
class ReceiptTextLine {
  const ReceiptTextLine(this.text, {required this.left, required this.top, required this.right, required this.bottom});

  final String text;
  final double left;
  final double top;
  final double right;
  final double bottom;

  double get centerY => (top + bottom) / 2;
  double get height => bottom - top;
}

/// Rebuilds a receipt's printed rows from recognized lines.
///
/// The recognizer groups text into blocks, and on a receipt a label and its
/// amount ("TOTAL" … "1,500.00") often land in different blocks, so the plain
/// text lists all labels and then all amounts. Lines whose vertical centers
/// line up are put back on one row, left to right, so each amount sits next
/// to its label again.
abstract final class ReceiptTextLayout {
  /// The text of [lines], one printed row per line, top to bottom. Pieces of
  /// a row are separated by two spaces.
  static String rows(List<ReceiptTextLine> lines) {
    final sorted = [
      for (final line in lines)
        if (line.text.trim().isNotEmpty && line.height > 0) line,
    ]..sort((a, b) => a.centerY.compareTo(b.centerY));
    final rows = <List<ReceiptTextLine>>[];
    for (final line in sorted) {
      final row = rows.isEmpty ? null : rows.last;
      if (row != null && _sameRow(row, line)) {
        row.add(line);
      } else {
        rows.add([line]);
      }
    }
    return [
      for (final row in rows)
        (row..sort((a, b) => a.left.compareTo(b.left))).map((line) => line.text.trim()).join('  '),
    ].join('\n');
  }

  /// [line] belongs to [row] when its center is within half a line height of
  /// the row's center (the smaller height, so tall headings don't swallow the
  /// rows around them).
  static bool _sameRow(List<ReceiptTextLine> row, ReceiptTextLine line) {
    final center = row.map((piece) => piece.centerY).reduce((a, b) => a + b) / row.length;
    final height = row.map((piece) => piece.height).reduce((a, b) => a < b ? a : b);
    final tolerance = (height < line.height ? height : line.height) / 2;
    return (line.centerY - center).abs() <= tolerance;
  }
}
