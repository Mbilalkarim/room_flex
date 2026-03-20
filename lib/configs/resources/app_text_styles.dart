import 'package:flutter/material.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'resources.dart';

class AppTextStyles {
  final BuildContext _context;

  AppTextStyles(this._context);

  //Inter

  static const String inter = 'Inter';

  /// ----- Dynamic Styles -----
  TextStyle interText({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) {
    return TextStyle(
      fontFamily: inter,
      fontSize: fontSize ?? 14.sp,
      fontWeight: fontWeight ?? FontWeight.w400,
      color: color ?? _context.colors.black,
      height: height,
      letterSpacing: letterSpacing,
      fontStyle: fontStyle,
    );
  }

  /// ----- Static Styles -----
  TextStyle get fs8_400IN => TextStyle(
    fontFamily: inter,
    fontSize: 8.sp,
    fontWeight: FontWeight.w400,
    color: _context.colors.black,
  );

  TextStyle get fs10_400IN => TextStyle(
    fontFamily: inter,
    fontSize: 10.sp,
    fontWeight: FontWeight.w400,
    color: _context.colors.black,
  );

  TextStyle get fs12_400IN => TextStyle(
    fontFamily: inter,
    fontSize: 12.sp,
    fontWeight: FontWeight.w400,
    color: _context.colors.black,
  );

  TextStyle get fs12_500IN => TextStyle(
    fontFamily: inter,
    fontSize: 12.sp,
    fontWeight: FontWeight.w500,
    color: _context.colors.black,
  );

  TextStyle get fs14_400IN => TextStyle(
    fontFamily: inter,
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
    color: _context.colors.black,
  );

  TextStyle get fs14_500IN => TextStyle(
    fontFamily: inter,
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    color: _context.colors.black,
  );

  TextStyle get fs14_600IN => TextStyle(
    fontFamily: inter,
    fontSize: 14.sp,
    fontWeight: FontWeight.w600,
    color: _context.colors.black,
  );

  TextStyle get fs14_700IN => TextStyle(
    fontFamily: inter,
    fontSize: 14.sp,
    fontWeight: FontWeight.w700,
    color: _context.colors.black,
  );

  TextStyle get fs16_400IN => TextStyle(
    fontFamily: inter,
    fontSize: 16.sp,
    fontWeight: FontWeight.w400,
    color: _context.colors.black,
  );

  TextStyle get fs16_500IN => TextStyle(
    fontFamily: inter,
    fontSize: 16.sp,
    fontWeight: FontWeight.w500,
    color: _context.colors.black,
  );

  TextStyle get fs16_600IN => TextStyle(
    fontFamily: inter,
    fontSize: 16.sp,
    fontWeight: FontWeight.w600,
    color: _context.colors.black,
  );

  TextStyle get fs16_700IN => TextStyle(
    fontFamily: inter,
    fontSize: 16.sp,
    fontWeight: FontWeight.w700,
    color: _context.colors.black,
  );

  TextStyle get fs18_500IN => TextStyle(
    fontFamily: inter,
    fontSize: 18.sp,
    fontWeight: FontWeight.w500,
    color: _context.colors.black,
  );

  TextStyle get fs18_600IN => TextStyle(
    fontFamily: inter,
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
    color: _context.colors.black,
  );

  TextStyle get fs18_700IN => TextStyle(
    fontFamily: inter,
    fontSize: 18.sp,
    fontWeight: FontWeight.w700,
    color: _context.colors.black,
  );

  TextStyle get fs20_500IN => TextStyle(
    fontFamily: inter,
    fontSize: 20.sp,
    fontWeight: FontWeight.w500,
    color: _context.colors.black,
  );

  TextStyle get fs20_700IN => TextStyle(
    fontFamily: inter,
    fontSize: 20.sp,
    fontWeight: FontWeight.w700,
    color: _context.colors.black,
  );

  TextStyle get fs22_600IN => TextStyle(
    fontFamily: inter,
    fontSize: 22.sp,
    fontWeight: FontWeight.w600,
    color: _context.colors.black,
  );

  TextStyle get fs24_700IN => TextStyle(
    fontFamily: inter,
    fontSize: 24.sp,
    fontWeight: FontWeight.w700,
    color: _context.colors.black,
  );

  TextStyle get fs24_600IN => TextStyle(
    fontFamily: inter,
    fontSize: 24.sp,
    fontWeight: FontWeight.w600,
    color: _context.colors.black,
  );

  TextStyle get fs26_800IN => TextStyle(
    fontFamily: inter,
    fontSize: 26.sp,
    fontWeight: FontWeight.w800,
    color: _context.colors.black,
  );

  TextStyle get fs28_800IN => TextStyle(
    fontFamily: inter,
    fontSize: 28.sp,
    fontWeight: FontWeight.w800,
    color: _context.colors.black,
  );

  TextStyle get fs30_900IN => TextStyle(
    fontFamily: inter,
    fontSize: 30.sp,
    fontWeight: FontWeight.w900,
    color: _context.colors.black,
  );

  TextStyle get fs30_600IN => TextStyle(
    fontFamily: inter,
    fontSize: 30.sp,
    fontWeight: FontWeight.w600,
    color: _context.colors.black,
  );

  TextStyle get fs44_700IN => TextStyle(
    fontFamily: inter,
    fontSize: 44.sp,
    fontWeight: FontWeight.w700,
    color: _context.colors.black,
  );

  TextStyle get italic_fs18_600IN => TextStyle(
    fontFamily: inter,
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
    color: _context.colors.black,
    fontStyle: FontStyle.italic,
  );

  //Outfit
  static const String outfit = 'Outfit';

  /// ----- Dynamic Styles -----
  TextStyle outfitText({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) {
    return TextStyle(
      fontFamily: outfit,
      fontSize: fontSize ?? 14.sp,
      fontWeight: fontWeight ?? FontWeight.w400,
      color: color ?? _context.colors.black,
      height: height,
      letterSpacing: letterSpacing,
      fontStyle: fontStyle,
    );
  }

  /// ----- Static Styles -----
  TextStyle get fs8_400OF => TextStyle(
    fontFamily: outfit,
    fontSize: 8.sp,
    fontWeight: FontWeight.w400,
    color: _context.colors.black,
  );

  TextStyle get fs10_400OF => TextStyle(
    fontFamily: outfit,
    fontSize: 10.sp,
    fontWeight: FontWeight.w400,
    color: _context.colors.black,
  );

  TextStyle get fs12_400OF => TextStyle(
    fontFamily: outfit,
    fontSize: 12.sp,
    fontWeight: FontWeight.w400,
    color: _context.colors.black,
  );

  TextStyle get fs12_500OF => TextStyle(
    fontFamily: outfit,
    fontSize: 12.sp,
    fontWeight: FontWeight.w500,
    color: _context.colors.black,
  );

  TextStyle get fs14_400OF => TextStyle(
    fontFamily: outfit,
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
    color: _context.colors.black,
  );

  TextStyle get fs14_500OF => TextStyle(
    fontFamily: outfit,
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    color: _context.colors.black,
  );

  TextStyle get fs14_600OF => TextStyle(
    fontFamily: outfit,
    fontSize: 14.sp,
    fontWeight: FontWeight.w600,
    color: _context.colors.black,
  );

  TextStyle get fs14_700OF => TextStyle(
    fontFamily: outfit,
    fontSize: 14.sp,
    fontWeight: FontWeight.w700,
    color: _context.colors.black,
  );
  TextStyle get fs11_700OF => TextStyle(
    fontFamily: outfit,
    fontSize: 11.sp,
    fontWeight: FontWeight.w700,
    color: _context.colors.black,
  );

  TextStyle get fs16_400OF => TextStyle(
    fontFamily: outfit,
    fontSize: 16.sp,
    fontWeight: FontWeight.w400,
    color: _context.colors.black,
  );

  TextStyle get fs16_500OF => TextStyle(
    fontFamily: outfit,
    fontSize: 16.sp,
    fontWeight: FontWeight.w500,
    color: _context.colors.black,
  );

  TextStyle get fs16_600OF => TextStyle(
    fontFamily: outfit,
    fontSize: 16.sp,
    fontWeight: FontWeight.w600,
    color: _context.colors.black,
  );

  TextStyle get fs16_700OF => TextStyle(
    fontFamily: outfit,
    fontSize: 16.sp,
    fontWeight: FontWeight.w700,
    color: _context.colors.black,
  );

  TextStyle get fs18_500OF => TextStyle(
    fontFamily: outfit,
    fontSize: 18.sp,
    fontWeight: FontWeight.w500,
    color: _context.colors.black,
  );

  TextStyle get fs18_600OF => TextStyle(
    fontFamily: outfit,
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
    color: _context.colors.black,
  );

  TextStyle get fs18_700OF => TextStyle(
    fontFamily: outfit,
    fontSize: 18.sp,
    fontWeight: FontWeight.w700,
    color: _context.colors.black,
  );

  TextStyle get fs20_500OF => TextStyle(
    fontFamily: outfit,
    fontSize: 20.sp,
    fontWeight: FontWeight.w500,
    color: _context.colors.black,
  );

  TextStyle get fs20_700OF => TextStyle(
    fontFamily: outfit,
    fontSize: 20.sp,
    fontWeight: FontWeight.w700,
    color: _context.colors.black,
  );

  TextStyle get fs22_600OF => TextStyle(
    fontFamily: outfit,
    fontSize: 22.sp,
    fontWeight: FontWeight.w600,
    color: _context.colors.black,
  );

  TextStyle get fs24_700OF => TextStyle(
    fontFamily: outfit,
    fontSize: 24.sp,
    fontWeight: FontWeight.w700,
    color: _context.colors.black,
  );
  TextStyle get fs24_400OF => TextStyle(
    fontFamily: outfit,
    fontSize: 24.sp,
    fontWeight: FontWeight.w400,
    color: _context.colors.black,
  );
  TextStyle get fs24_600OF => TextStyle(
    fontFamily: outfit,
    fontSize: 24.sp,
    fontWeight: FontWeight.w600,
    color: _context.colors.black,
  );
  TextStyle get fs26_600OF => TextStyle(
    fontFamily: outfit,
    fontSize: 26.sp,
    fontWeight: FontWeight.w600,
    color: _context.colors.black,
  );

  TextStyle get fs26_800OF => TextStyle(
    fontFamily: outfit,
    fontSize: 26.sp,
    fontWeight: FontWeight.w800,
    color: _context.colors.black,
  );

  TextStyle get fs28_800OF => TextStyle(
    fontFamily: outfit,
    fontSize: 28.sp,
    fontWeight: FontWeight.w800,
    color: _context.colors.black,
  );

  TextStyle get fs30_900OF => TextStyle(
    fontFamily: outfit,
    fontSize: 30.sp,
    fontWeight: FontWeight.w900,
    color: _context.colors.black,
  );
  TextStyle get fs30_600OF => TextStyle(
    fontFamily: outfit,
    fontSize: 30.sp,
    fontWeight: FontWeight.w600,
    color: _context.colors.black,
  );

  TextStyle get fs44_700OF => TextStyle(
    fontFamily: outfit,
    fontSize: 44.sp,
    fontWeight: FontWeight.w700,
    color: _context.colors.black,
  );

  TextStyle get italic_fs18_600OF => TextStyle(
    fontFamily: outfit,
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
    color: _context.colors.black,
    fontStyle: FontStyle.italic,
  );
}
