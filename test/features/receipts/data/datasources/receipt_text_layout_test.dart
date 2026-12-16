import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/receipts/data/datasources/receipt_text_layout.dart';

ReceiptTextLine _line(String text, double left, double top, {double height = 20}) =>
    ReceiptTextLine(text, left: left, top: top, right: left + 100, bottom: top + height);

void main() {
  test('puts labels and amounts from separate blocks back on their rows', () {
    // How ML Kit lists a two-column receipt: every label, then every amount.
    final lines = [
      _line('STORE', 100, 0, height: 30),
      _line('Rice', 10, 50),
      _line('TOTAL', 10, 80),
      _line('CASH', 10, 110),
      _line('320.00', 300, 52),
      _line('320.00', 300, 79),
      _line('500.00', 300, 111),
    ];
    expect(ReceiptTextLayout.rows(lines), 'STORE\nRice  320.00\nTOTAL  320.00\nCASH  500.00');
  });

  test('a slightly tilted row stays together, the next row does not join it', () {
    final lines = [_line('TOTAL', 10, 100), _line('99.00', 300, 106), _line('THANK YOU', 10, 125)];
    expect(ReceiptTextLayout.rows(lines), 'TOTAL  99.00\nTHANK YOU');
  });

  test('blank lines are dropped', () {
    expect(ReceiptTextLayout.rows([_line(' ', 0, 0), _line('A', 0, 30)]), 'A');
    expect(ReceiptTextLayout.rows(const []), '');
  });
}
