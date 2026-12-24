import 'package:byte_trading_mobile/core/util/thousands_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TextEditingValue type(String text, int cursor) =>
      ThousandsFormatter().formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: cursor),
        ),
      );

  test('groups digits and keeps the cursor after the same digit', () {
    expect(type('10000000', 8).text, '10.000.000');
    expect(type('10000000', 8).selection.end, 10);
    // Chèn số 5 ngay sau số đầu tiên của 1.000.
    expect(type('15.000', 2).text, '15.000');
    expect(type('15.000', 2).selection.end, 2);
    expect(type('', 0).text, '');
    expect(ThousandsFormatter.parse('10.000.000'), 10000000);
  });
}
