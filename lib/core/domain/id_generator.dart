import 'package:uuid/uuid.dart';

/// Generates entity ids. UUID v7 is time-ordered, which keeps inserts into
/// `WITHOUT ROWID` tables cheap, and is still unique across devices.
abstract final class IdGenerator {
  static const Uuid _uuid = Uuid();

  static String newId() => _uuid.v7();
}
