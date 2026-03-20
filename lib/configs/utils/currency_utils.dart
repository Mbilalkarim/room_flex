import 'package:intl/intl.dart';

enum SupportedCurrency {
  pkr('PKR', '₨', 'Pakistani Rupee'),
  inr('INR', '₹', 'Indian Rupee'),
  usd('USD', '\$', 'US Dollar'),
  aed('AED', 'د.إ', 'UAE Dirham');

  final String code;
  final String symbol;
  final String name;

  const SupportedCurrency(this.code, this.symbol, this.name);
}

class CurrencyUtils {
  static SupportedCurrency _currentCurrency =
      SupportedCurrency.pkr; // Default changed to PKR

  static SupportedCurrency get currentCurrency => _currentCurrency;

  static void setCurrency(SupportedCurrency currency) {
    _currentCurrency = currency;
  }

  /// Format amount with current currency
  static String format(double amount, {bool showSymbol = true}) {
    final formatter = NumberFormat.currency(
      symbol: showSymbol ? _currentCurrency.symbol : '',
      decimalDigits: _getDecimalDigits(),
    );
    return formatter.format(amount);
  }

  /// Format amount with specific currency
  static String formatWith(double amount, SupportedCurrency currency) {
    final formatter = NumberFormat.currency(
      symbol: currency.symbol,
      decimalDigits: _getDecimalDigits(),
    );
    return formatter.format(amount);
  }

  /// Compact format for large numbers (e.g., 1.5L, 50K)
  static String formatCompact(double amount) {
    final formatter = NumberFormat.compactCurrency(
      symbol: _currentCurrency.symbol,
      decimalDigits: 1,
    );
    return formatter.format(amount);
  }

  static int _getDecimalDigits() {
    // USD uses 2 decimals, others typically use 0
    return _currentCurrency == SupportedCurrency.usd ? 2 : 0;
  }
}
