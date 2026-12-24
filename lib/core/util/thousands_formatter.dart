import 'package:flutter/services.dart';

/// Chỉ cho nhập số và chấm mỗi ba chữ số: 10000000 thành 10.000.000.
class ThousandsFormatter extends TextInputFormatter {
  static final _notDigit = RegExp(r'[^0-9]');
  static const _maxDigits = 15;

  static String format(String digits) =>
      digits.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');

  static double? parse(String text) =>
      double.tryParse(text.replaceAll(_notDigit, ''));

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(_notDigit, '');
    if (digits.length > _maxDigits) return oldValue;
    final text = format(digits);

    // Giữ con trỏ sau đúng số chữ số đã đứng trước nó.
    final end = newValue.selection.end.clamp(0, newValue.text.length);
    var remaining = newValue.text
        .substring(0, end)
        .replaceAll(_notDigit, '')
        .length;
    var offset = 0;
    while (offset < text.length && remaining > 0) {
      if (text[offset] != '.') remaining--;
      offset++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
