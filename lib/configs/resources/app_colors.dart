import 'package:flutter/material.dart';
import 'package:room_flex/routes/app_routes.dart';

class AppColors {
  // lib/configs/theme/app_colors.dart

  // MARK: - Core Brand Colors (Enhanced Vibrancy)
  // ---------------------------------------------------------------------------
  // [INSTRUCTIONS]
  // To change the OVERALL APP COLOR and PALETTE:
  // 1. Uncomment the lines below.
  // 2. Change the hex codes for primaryColor and secondary to your desired brand colors.
  // 3. For a complete re-theme, also adjust the accent colors and gradients below.
  // ---------------------------------------------------------------------------

  // MARK: - Core Brand Colors (Enhanced Vibrancy)

  // Note: These getters make the colors reactive to the current theme mode
  // by checking the brightness from the navigator context.

  final BuildContext? context;
  AppColors([this.context]);

  Color get primaryColor => brandPrimary;
  Color get secondary => brandSecondary;

  // Accent colors for variety
  Color accentBlue = const Color(0xFF6366F1);
  Color accentPurple = const Color(0xFF8B5CF6);
  Color accentPink = const Color(0xFFEC4899);

  // MARK: - Backgrounds
  Color get scaffoldBackground =>
      _isDark ? scaffoldBackgroundDark : scaffoldBackgroundLight;
  Color get cardBackground =>
      _isDark ? cardBackgroundDark : cardBackgroundLight;
  Color get darkBackground => const Color(0xFF1A1A1A);

  // MARK: - Text Colors
  Color get textPrimary => _isDark ? textPrimaryDark : textPrimaryLight;
  Color get textSecondary => _isDark ? textSecondaryDark : textSecondaryLight;
  Color get textDisabled => _isDark
      ? textSecondaryDark.withValues(alpha: 0.6)
      : textSecondaryLight.withValues(alpha: 0.6);
  Color get textOnPrimary => const Color(0xFF171C29);
  Color get textOnDark => const Color(0xFFFFFFFF);

  // MARK: - Subtle Accents
  Color goldGlow = const Color(0xFFD5AC7F);
  Color sandGlow = const Color(0xFFE4C7A9);
  Color get divider => _isDark ? dividerDark : dividerLight;

  // MARK: - Status Colors
  Color success = const Color(0xFF10B981);
  Color error = const Color(0xFFEF4444);
  Color warning = const Color(0xFFF59E0B);
  Color info = const Color(0xFF3B82F6);

  // Helper to check brightness
  bool get _isDark {
    final ctx = context ?? navigatorKey.currentContext;
    if (ctx == null) return false;
    return Theme.of(ctx).brightness == Brightness.dark;
  }

  // MARK: - Gradients
  LinearGradient primaryGradient = const LinearGradient(
    colors: [Color(0xFFD5AC7F), Color(0xFFE4C7A9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient accentGradient = const LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient successGradient = const LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient warningGradient = const LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient errorGradient = const LinearGradient(
    colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient infoGradient = const LinearGradient(
    colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // MARK: - Chart Colors
  List<Color> chartColors = const [
    Color(0xFF6366F1), // Indigo
    Color(0xFF8B5CF6), // Purple
    Color(0xFFEC4899), // Pink
    Color(0xFFF59E0B), // Amber
    Color(0xFF10B981), // Emerald
    Color(0xFF3B82F6), // Blue
    Color(0xFF14B8A6), // Teal
    Color(0xFFF97316), // Orange
  ];

  // MARK: - Legacy Colors (for backward compatibility)
  Color black = const Color(0xff000000);
  Color blackText = const Color.fromRGBO(43, 43, 43, 1);
  Color white = const Color(0xFFffffff);
  Color whiteBg = const Color.fromRGBO(245, 244, 247, 1);
  Color white10 = const Color(0xFFffffff).withValues(alpha: 0.1);
  Color transparent = const Color(0x0000ffff);
  Color red = Colors.red;
  Color baseColor = const Color(0xff181A18);
  Color lightTextGreyColor = const Color.fromRGBO(149, 149, 149, 1);
  Color primaryTextColor = const Color(0xffFFFFFF);
  Color lightGreyColor = const Color(0xff979797);
  Color lightestGreyColor = const Color.fromRGBO(245, 244, 247, 1);
  Color greyBackgroundColor = const Color(0xffF5F5F5);

  List<Color> cartGradient = const [
    Color.fromRGBO(189, 150, 40, 1),
    Color.fromRGBO(248, 219, 138, 1),
  ];

  // MARK: - Static Theme Colors for ThemeProvider
  // Light Theme
  static const Color scaffoldBackgroundLight = Color(0xFFF5F0EC);
  static const Color cardBackgroundLight = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF171C29);
  static const Color textSecondaryLight = Color(0xFF252D3D);
  static const Color dividerLight = Color(0xFFE4C7A9);

  // Dark Theme
  static const Color scaffoldBackgroundDark = Color(0xFF121212);
  static const Color cardBackgroundDark = Color(0xFF1E1E1E);
  static const Color textPrimaryDark = Color(0xFFE0E0E0);
  static const Color textSecondaryDark = Color(0xFFB0B0B0);
  static const Color dividerDark = Color(0xFF333333);

  // Static Brand Colors (for ThemeProvider)
  static const Color brandPrimary = Color(0xFFD5AC7F);
  static const Color brandSecondary = Color(0xFFE4C7A9);
}
