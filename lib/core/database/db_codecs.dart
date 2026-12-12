import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:uuid/uuid.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/core/domain/year_month.dart';

/// Conversions between domain values and SQLite column values. Models use
/// these so every table encodes the same type the same way.
abstract final class DbCodecs {
  // Ids: UUID string <-> 16-byte BLOB.
  static Uint8List encodeId(String id) => Uint8List.fromList(Uuid.parse(id));
  static String decodeId(Object? bytes) => Uuid.unparse(bytes as Uint8List);
  static Uint8List? encodeIdOrNull(String? id) => id == null ? null : encodeId(id);
  static String? decodeIdOrNull(Object? bytes) => bytes == null ? null : decodeId(bytes);

  // Booleans: bool <-> 0/1.
  static int encodeBool(bool value) => value ? 1 : 0;
  static bool decodeBool(Object? value) => value as int == 1;

  // Money: Money <-> integer minor units of its currency. The currency is not
  // stored: it is the app-wide setting (CurrencySettings) that repositories
  // pass in when decoding.
  static int encodeMoney(Money money) =>
      money.toFixed().copyWith(decimalDigits: money.currency.decimalDigits).minorUnits.toInt();
  static Money decodeMoney(Object? value, Currency currency) => Money.fromIntWithCurrency(value as int, currency);
  static int? encodeMoneyOrNull(Money? money) => money == null ? null : encodeMoney(money);
  static Money? decodeMoneyOrNull(Object? value, Currency currency) =>
      value == null ? null : decodeMoney(value, currency);

  // Rates and percentages: Fixed <-> REAL.
  static const int _rateDecimalDigits = 6;
  static double encodeRate(Fixed rate) => rate.toDecimal().toDouble();
  static Fixed decodeRate(Object? value) => Fixed.fromNum(value as num, decimalDigits: _rateDecimalDigits);
  static double? encodeRateOrNull(Fixed? rate) => rate == null ? null : encodeRate(rate);
  static Fixed? decodeRateOrNull(Object? value) => value == null ? null : decodeRate(value);

  // Colors: Color <-> ARGB int.
  static int encodeColor(Color color) => color.toARGB32();
  static Color decodeColor(Object? value) => Color(value as int);

  // Frequencies: enum <-> snake_case text.
  static String encodeFrequency(Frequency frequency) => frequency.dbValue;
  static Frequency decodeFrequency(Object? value) => Frequency.fromDb(value as String);
  static String? encodeFrequencyOrNull(Frequency? frequency) => frequency?.dbValue;
  static Frequency? decodeFrequencyOrNull(Object? value) => value == null ? null : Frequency.fromDb(value as String);

  // Local calendar dates: DateTime <-> `YYYY-MM-DD` (time is dropped).
  static String encodeDate(DateTime date) => '${_pad(date.year, 4)}-${_pad(date.month, 2)}-${_pad(date.day, 2)}';
  static DateTime decodeDate(Object? value) {
    final parts = (value as String).split('-');
    return DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
  }

  static String? encodeDateOrNull(DateTime? date) => date == null ? null : encodeDate(date);
  static DateTime? decodeDateOrNull(Object? value) => value == null ? null : decodeDate(value);

  // Local wall-clock date-times: DateTime <-> `YYYY-MM-DDTHH:MM:SS`.
  // Values are converted to local time before encoding.
  static String encodeLocalDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    return '${encodeDate(local)}T${_pad(local.hour, 2)}:${_pad(local.minute, 2)}:${_pad(local.second, 2)}';
  }

  static DateTime decodeLocalDateTime(Object? value) => DateTime.parse(value as String);

  // Budget months: YearMonth <-> `YYYY-MM`.
  static String encodeMonth(YearMonth month) => month.toString();
  static YearMonth decodeMonth(Object? value) => YearMonth.parse(value as String);

  // Audit timestamps: UTC ISO-8601 with milliseconds and a trailing Z,
  // matching the schema's `strftime('%Y-%m-%dT%H:%M:%fZ', 'now')` default.
  static String utcNow() => encodeUtc(DateTime.now());

  /// [moment] as an audit timestamp (converted to UTC).
  static String encodeUtc(DateTime moment) {
    final utc = moment.toUtc();
    return '${encodeDate(utc)}T${_pad(utc.hour, 2)}:${_pad(utc.minute, 2)}:'
        '${_pad(utc.second, 2)}.${_pad(utc.millisecond, 3)}Z';
  }

  static String _pad(int value, int width) => value.toString().padLeft(width, '0');
}
