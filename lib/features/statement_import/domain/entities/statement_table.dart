/// The file format of an uploaded bank statement.
enum StatementFormat { csv, pdf }

/// A statement file read into rows of text cells, before validation.
final class StatementTable {
  const StatementTable(this.rows);

  /// Every row of the file in order, including the heading row. Blank rows
  /// are kept as empty lists so row numbers match the file.
  final List<List<String>> rows;
}
