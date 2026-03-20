import '../localization/app_localization.dart';

extension IntegerToBoolExtension on int? {
  bool? toBool() {
    if (this == null) {
      return null;
    }
    return this == 1 ? true : (this == 0 ? false : null);
  }
}

extension BoolToIntegerExtension on bool? {
  int? toInt() {
    if (this == null) {
      return null;
    }
    return this == true ? 1 : 0;
  }
}

extension Localize on String {
  String L() {
    return LocalizationMap.getTranslatedValues(this);
  }
}

extension PriceFormatter on String {
  String priceFormatWithSpaces({String? currencySign}) {
    if (isEmpty) return this;

    // Split the string into integer and decimal parts
    final parts = split('.');
    final integerPart = parts[0]; // The part before the decimal
    final decimalPart = parts.length > 1
        ? '.${parts[1]}'
        : ''; // The part after the decimal (if exists)

    // Format the integer part with spaces
    final buffer = StringBuffer();
    final reversed = integerPart.split('').reversed.join();
    for (int i = 0; i < reversed.length; i++) {
      if (i != 0 && i % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(reversed[i]);
    }
    var formatted = buffer.toString().split('').reversed.join();

    // Combine the formatted integer part with the decimal part
    formatted += decimalPart;

    // Add the currency sign if provided
    if (currencySign != null && currencySign.isNotEmpty) {
      formatted = '$formatted$currencySign';
    }

    return formatted;
  }
}
