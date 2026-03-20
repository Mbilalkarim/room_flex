import 'package:flutter/material.dart';

/// Comprehensive design system for the room_flex app
/// Contains all design tokens, constants, and reusable styles
class DesignSystem {
  // Private constructor to prevent instantiation
  DesignSystem._();

  // MARK: - Glassmorphism
  static const double glassBlur = 10.0;
  static const double glassBlurStrong = 20.0;
  static const double glassOpacity = 0.15;
  static const double glassOpacityStrong = 0.25;
  static const double glassBorderOpacity = 0.2;

  // MARK: - Animation Durations
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);
  static const Duration verySlowAnimation = Duration(milliseconds: 800);

  // MARK: - Animation Curves
  static const Curve defaultCurve = Curves.easeInOutCubic;
  static const Curve bounceCurve = Curves.elasticOut;
  static const Curve smoothCurve = Curves.easeOutCubic;

  // MARK: - Spacing System (4px base grid)
  static const double spaceXxs = 2.0;
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 16.0;
  static const double spaceLg = 24.0;
  static const double spaceXl = 32.0;
  static const double spaceXxl = 48.0;

  // MARK: - Border Radius
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 20.0;
  static const double radiusXxl = 24.0;
  static const double radiusFull = 999.0;

  // MARK: - Elevation / Shadow
  static BoxShadow shadowSm(Color color) => BoxShadow(
    color: color.withOpacity(0.08),
    blurRadius: 8,
    offset: const Offset(0, 2),
  );

  static BoxShadow shadowMd(Color color) => BoxShadow(
    color: color.withOpacity(0.12),
    blurRadius: 16,
    offset: const Offset(0, 4),
  );

  static BoxShadow shadowLg(Color color) => BoxShadow(
    color: color.withOpacity(0.16),
    blurRadius: 24,
    offset: const Offset(0, 8),
  );

  static BoxShadow shadowXl(Color color) => BoxShadow(
    color: color.withOpacity(0.2),
    blurRadius: 32,
    offset: const Offset(0, 12),
  );

  // MARK: - Glow Effects
  static BoxShadow glowEffect(Color color, {double intensity = 0.3}) =>
      BoxShadow(
        color: color.withOpacity(intensity),
        blurRadius: 20,
        spreadRadius: 2,
      );

  // MARK: - Typography Scale
  static const double fontSizeXs = 10.0;
  static const double fontSizeSm = 12.0;
  static const double fontSizeMd = 14.0;
  static const double fontSizeLg = 16.0;
  static const double fontSizeXl = 18.0;
  static const double fontSize2xl = 20.0;
  static const double fontSize3xl = 24.0;
  static const double fontSize4xl = 28.0;
  static const double fontSize5xl = 32.0;
  static const double fontSize6xl = 36.0;

  // MARK: - Font Weights
  static const FontWeight fontLight = FontWeight.w300;
  static const FontWeight fontRegular = FontWeight.w400;
  static const FontWeight fontMedium = FontWeight.w500;
  static const FontWeight fontSemiBold = FontWeight.w600;
  static const FontWeight fontBold = FontWeight.w700;
  static const FontWeight fontExtraBold = FontWeight.w800;
  static const FontWeight fontBlack = FontWeight.w900;

  // MARK: - Icon Sizes
  static const double iconXs = 16.0;
  static const double iconSm = 20.0;
  static const double iconMd = 24.0;
  static const double iconLg = 28.0;
  static const double iconXl = 32.0;
  static const double icon2xl = 40.0;
  static const double icon3xl = 48.0;

  // MARK: - Chart Colors
  static const List<Color> chartColors = [
    Color(0xFF6366F1), // Indigo
    Color(0xFF8B5CF6), // Purple
    Color(0xFFEC4899), // Pink
    Color(0xFFF59E0B), // Amber
    Color(0xFF10B981), // Emerald
    Color(0xFF3B82F6), // Blue
    Color(0xFF14B8A6), // Teal
    Color(0xFFF97316), // Orange
  ];

  // MARK: - Gradient Presets
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFD5AC7F), Color(0xFFE4C7A9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warningGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient errorGradient = LinearGradient(
    colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // MARK: - Glassmorphism Styles
  static BoxDecoration glassDecoration({
    Color? color,
    double? borderRadius,
    Border? border,
    List<BoxShadow>? shadows,
  }) {
    return BoxDecoration(
      color: (color ?? Colors.white).withOpacity(glassOpacity),
      borderRadius: BorderRadius.circular(borderRadius ?? radiusLg),
      border:
          border ??
          Border.all(
            color: Colors.white.withOpacity(glassBorderOpacity),
            width: 1.5,
          ),
      boxShadow: shadows ?? [shadowMd(Colors.black)],
    );
  }

  // MARK: - Card Styles
  static BoxDecoration cardDecoration({
    Color? color,
    double? borderRadius,
    List<BoxShadow>? shadows,
    Gradient? gradient,
  }) {
    return BoxDecoration(
      color: gradient == null ? (color ?? Colors.white) : null,
      gradient: gradient,
      borderRadius: BorderRadius.circular(borderRadius ?? radiusLg),
      boxShadow: shadows ?? [shadowMd(Colors.black)],
    );
  }

  // MARK: - Button Styles
  static BoxDecoration buttonDecoration({
    required Color color,
    double? borderRadius,
    List<BoxShadow>? shadows,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(borderRadius ?? radiusMd),
      boxShadow: shadows ?? [shadowSm(color)],
    );
  }

  // MARK: - Input Styles
  static InputDecoration inputDecoration({
    required String hint,
    String? label,
    IconData? prefixIcon,
    Widget? suffixIcon,
    Color? fillColor,
    Color? borderColor,
  }) {
    return InputDecoration(
      hintText: hint,
      labelText: label,
      prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: fillColor ?? Colors.grey.shade50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: BorderSide(color: borderColor ?? Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: BorderSide(color: borderColor ?? Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: BorderSide(
          color: borderColor ?? const Color(0xFFD5AC7F),
          width: 2,
        ),
      ),
    );
  }

  // MARK: - Transition Builders
  static Widget fadeTransition({
    required Animation<double> animation,
    required Widget child,
  }) {
    return FadeTransition(opacity: animation, child: child);
  }

  static Widget slideTransition({
    required Animation<double> animation,
    required Widget child,
    Offset begin = const Offset(0, 0.1),
  }) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: begin,
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: defaultCurve)),
      child: child,
    );
  }

  static Widget scaleTransition({
    required Animation<double> animation,
    required Widget child,
    double begin = 0.8,
  }) {
    return ScaleTransition(
      scale: Tween<double>(
        begin: begin,
        end: 1.0,
      ).animate(CurvedAnimation(parent: animation, curve: defaultCurve)),
      child: child,
    );
  }
}
