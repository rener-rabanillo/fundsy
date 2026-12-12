import 'dart:typed_data';

import 'package:fundsy/features/statement_import/domain/entities/statement_table.dart';

/// Turns an uploaded statement file into rows of text cells.
abstract interface class StatementReader {
  /// Throws `RuleViolationException` when the file can't be read in [format]
  /// (including a missing or wrong [password] for a protected PDF).
  Future<StatementTable> read(Uint8List bytes, StatementFormat format, {String? password});
}
