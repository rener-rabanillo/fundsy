import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/id_generator.dart';

import '../../helpers/fixtures.dart';

void main() {
  test('ids round-trip through 16-byte blobs', () {
    final id = IdGenerator.newId();
    final bytes = DbCodecs.encodeId(id);
    expect(bytes.length, 16);
    expect(DbCodecs.decodeId(bytes), id);
  });

  test('generated ids are UUID v7', () {
    expect(IdGenerator.newId()[14], '7');
  });

  group('money', () {
    test('stores minor units and reads them back in the given currency', () {
      final money = Money.parseWithCurrency('1250.75', currency);
      final stored = DbCodecs.encodeMoney(money);

      expect(stored, 125075);
      expect(DbCodecs.decodeMoney(stored, currency), money);
      expect(DbCodecs.decodeMoney(stored, currency).currency.isoCode, 'PHP');
    });

    test('keeps the sign of owed balances', () {
      expect(DbCodecs.encodeMoney(php(-250000)), -250000);
    });

    test('rescales results of money arithmetic to the currency digits', () {
      final quarter = php(1000).multiplyByFixed(Fixed.parse('0.25', decimalDigits: 2));
      expect(DbCodecs.encodeMoney(quarter), 250);
    });

    test('uses the currency’s own decimal digits', () {
      final yen = Currencies().find('JPY')!;
      expect(DbCodecs.decodeMoney(500, yen), Money.parseWithCurrency('500', yen));
      expect(DbCodecs.encodeMoney(Money.parseWithCurrency('500', yen)), 500);
    });

    test('null stays null', () {
      expect(DbCodecs.encodeMoneyOrNull(null), isNull);
      expect(DbCodecs.decodeMoneyOrNull(null, currency), isNull);
    });
  });

  test('dates use YYYY-MM-DD and drop the time', () {
    expect(DbCodecs.encodeDate(DateTime(2026, 3, 7, 23, 59)), '2026-03-07');
    expect(DbCodecs.decodeDate('2026-03-07'), DateTime(2026, 3, 7));
  });

  test('local date-times are stored without an offset', () {
    final value = DateTime(2026, 12, 1, 7, 5, 9);
    final encoded = DbCodecs.encodeLocalDateTime(value);
    expect(encoded, '2026-12-01T07:05:09');
    expect(DbCodecs.decodeLocalDateTime(encoded), value);
  });

  test('utcNow matches the schema default format', () {
    expect(RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z$').hasMatch(DbCodecs.utcNow()), isTrue);
  });

  test('rates round-trip without losing precision', () {
    final rate = Fixed.parse('0.0625', decimalDigits: 4);
    expect(DbCodecs.decodeRate(DbCodecs.encodeRate(rate)), rate);
  });
}
