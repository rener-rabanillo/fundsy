import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/statement_import/data/datasources/pdf_statement_reader.dart';
import 'package:fundsy/features/statement_import/domain/entities/statement_table.dart';
import 'package:fundsy/features/statement_import/domain/repositories/statement_reader.dart';

/// Reads statement files on the device. CSV goes through the `csv` package
/// (delimiter auto-detected, so Excel's `;` files work too); PDF through
/// [PdfStatementReader] (`pdfrx`).
class StatementFileReader implements StatementReader {
  const StatementFileReader();

  @override
  Future<StatementTable> read(Uint8List bytes, StatementFormat format, {String? password}) async => switch (format) {
    StatementFormat.csv => readCsv(bytes),
    StatementFormat.pdf => PdfStatementReader.read(bytes, password: password),
  };

  /// UTF-8 (a BOM is dropped). Blank lines are kept as empty rows so row
  /// numbers match the file.
  static StatementTable readCsv(Uint8List bytes) {
    final String text;
    try {
      text = utf8.decode(bytes).replaceFirst('\uFEFF', '');
    } on FormatException {
      throw const RuleViolationException('The file isn’t a UTF-8 CSV file.', code: AppErrorCode.statementUnreadable);
    }
    if (text.trim().isEmpty) return const StatementTable([]);

    final List<List<dynamic>> rows;
    try {
      rows = Csv(skipEmptyLines: false).decode(text);
    } catch (_) {
      throw const RuleViolationException('The file isn’t a valid CSV file.', code: AppErrorCode.statementUnreadable);
    }
    return StatementTable([
      for (final row in rows) [for (final cell in row) cell?.toString() ?? ''],
    ]);
  }
}
