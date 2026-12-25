import 'package:flutter/services.dart';

import 'currency_formatter.dart';

/// TextInputFormatter yang otomatis format Rupiah saat user mengetik.
class RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return const TextEditingValue();
    }
    final amount = CurrencyFormatter.parse(newValue.text);
    if (amount == null) return oldValue;
    final formatted = CurrencyFormatter.format(amount);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}