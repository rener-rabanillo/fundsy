import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/statement_import/data/datasources/statement_file_reader.dart';

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));

void main() {
  test('reads quoted fields, a BOM and CRLF line endings', () {
    final table = StatementFileReader.readCsv(
      _bytes('\uFEFFDate,Description,Debit,Credit\r\n2026-12-01,"Coffee, large","1,120.50",\r\n'),
    );

    expect(table.rows.first, ['Date', 'Description', 'Debit', 'Credit']);
    expect(table.rows[1], ['2026-12-01', 'Coffee, large', '1,120.50', '']);
  });

  test('detects a semicolon delimiter', () {
    final table = StatementFileReader.readCsv(_bytes('Date;Description;Debit;Credit\n2026-12-01;Tea;80;\n'));

    expect(table.rows[1], ['2026-12-01', 'Tea', '80', '']);
  });

  test('keeps blank lines so row numbers match the file', () {
    final table = StatementFileReader.readCsv(_bytes('Date,Description\n\n2026-12-01,Tea\n'));

    expect(table.rows[2], ['2026-12-01', 'Tea']);
  });

  test('an empty file has no rows', () {
    expect(StatementFileReader.readCsv(_bytes('  \n')).rows, isEmpty);
  });

  test('rejects text that is not UTF-8', () {
    expect(
      () => StatementFileReader.readCsv(Uint8List.fromList([0xFF, 0xFE, 0x00, 0xD8])),
      throwsA(isA<RuleViolationException>().having((e) => e.code, 'code', AppErrorCode.statementUnreadable)),
    );
  });
}
