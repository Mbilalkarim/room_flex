import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class CurrencyFormatter extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat.decimalPattern('fr_FR');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    // If the new value is empty, allow it
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Clean the input by removing all non-numeric characters (including spaces)
    final cleanText = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    final number = int.tryParse(cleanText);

    // If parsing fails, retain the old value
    if (number == null) {
      return oldValue;
    }

    // Format the number with spaces as per French grouping
    final formattedText = _formatter.format(number);

    // Calculate cursor position after formatting
    final cursorPosition = formattedText.length - (cleanText.length - newValue.selection.end);

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(
        offset: cursorPosition.clamp(0, formattedText.length),
      ),
    );
  }
}