import 'package:flutter/services.dart';

class FrenchPhoneNumberFormatter extends TextInputFormatter {
  static const String prefix = '+33 ';

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text;

    // Enforce prefix
    if (!newText.startsWith(prefix)) {
      // Extract digits only
      String digits = newText.replaceAll(RegExp(r'\D'), '');
      if (digits.startsWith('33')) {
        digits = digits.substring(2);
      }
      newText = prefix + digits;
    }

    // Extract digits after prefix
    String digitsAfterPrefix =
        newText.substring(prefix.length).replaceAll(RegExp(r'\D'), '');

    // Limit to 9 digits
    if (digitsAfterPrefix.length > 9) {
      digitsAfterPrefix = digitsAfterPrefix.substring(0, 9);
    }

    // Format as +33 X XX XX XX XX
    final buffer = StringBuffer(prefix);
    for (int i = 0; i < digitsAfterPrefix.length; i++) {
      if (i > 0 && i % 2 == 1) buffer.write(' ');
      buffer.write(digitsAfterPrefix[i]);
    }
    final formatted = buffer.toString();

    // ---- Cursor logic ----
    int oldCursor = oldValue.selection.baseOffset;
    int newCursor = newValue.selection.baseOffset;

    // Count digits before old cursor
    int digitsBeforeCursor = 0;
    if (oldCursor > 0 && oldCursor <= oldValue.text.length) {
      digitsBeforeCursor = oldValue.text
          .substring(0, oldCursor)
          .replaceAll(RegExp(r'\D'), '')
          .length;
    }

    // Map digit index back into formatted string
    int cursorPosition = formatted.length;
    int seenDigits = 0;
    for (int i = prefix.length; i < formatted.length; i++) {
      if (RegExp(r'\d').hasMatch(formatted[i])) {
        seenDigits++;
        if (seenDigits >= digitsBeforeCursor) {
          cursorPosition = i + 1;
          break;
        }
      }
    }

    // Clamp cursor
    if (cursorPosition < prefix.length) cursorPosition = prefix.length;
    if (cursorPosition > formatted.length) cursorPosition = formatted.length;

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }
}
