import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:room_flex/configs/resources/const/extensions.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import '../resources/resources.dart';
import '../utils/heights_widths.dart';


class AppButton extends StatelessWidget {
  final String buttonTitle;
  final GestureTapCallback? onTap;
  final Color? color;
  final Color? textColor;
  final Color? borderColor;
  final Color? shadowColor;
  final double? textSize;
  final double? borderRadius;
  final double? borderWidth;
  final double? letterSpacing;
  final double? vertPadding;
  final double? textPadding;
  final double? elevation;
  final FontWeight? fontWeight;
  final double? buttonWidth;
  final double? buttonHeight;
  final double? horizontalMargin;
  final double? verticalMargin;
  final double? horizentalPadding;
  final TextStyle? textStyle;

  /// 🔹 Loader-related fields
  final bool isLoading;
  final Color? loaderColor;
  final double? loaderSize;

  const AppButton({
    super.key,
    required this.buttonTitle,
    required this.onTap,
    this.borderRadius,
    this.color,
    this.borderColor,
    this.textColor,
    this.borderWidth,
    this.textSize,
    this.letterSpacing,
    this.vertPadding,
    this.fontWeight,
    this.textPadding,
    this.elevation,
    this.shadowColor,
    this.buttonWidth,
    this.buttonHeight,
    this.horizentalPadding,
    this.horizontalMargin,
    this.verticalMargin,
    this.textStyle,

    /// 🔹 Default loader values
    this.isLoading = false,
    this.loaderColor,
    this.loaderSize,
  });

  @override
  Widget build(BuildContext context) {
    final buttonDisabled = isLoading ? null : onTap;

    return SizedBox(
      width: buttonWidth ?? MediaQuery.sizeOf(context).width,
      height: buttonHeight,
      child: ElevatedButton(
        onPressed: buttonDisabled,
        style: ElevatedButton.styleFrom(
          elevation: elevation ?? 0,
          padding: EdgeInsets.symmetric(vertical: vertPadding ?? 14),
          backgroundColor: color ?? context.colors.primaryColor,
          side: BorderSide(
            color: borderColor ?? context.colors.transparent,
            width: borderWidth ?? 1.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? 40),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            /// 🔹 Loader on the left side (optional)
            if (isLoading) ...[
              SizedBox(
                height: loaderSize ?? 18,
                width: loaderSize ?? 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: loaderColor ?? context.colors.white,
                ),
              ),
              const SizedBox(width: 10),
            ],

            /// 🔹 Button Text
            Text(
              buttonTitle,
              textAlign: TextAlign.center,
              style:
                  textStyle ??
                  context.textStyles.fs14_600OF.copyWith(
                    color: textColor ?? context.colors.white,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppGradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final TextStyle? textStyle;
  final List<Color> gradientColors;
  final Alignment begin;
  final Alignment end;
  final bool isLoading; // 🔹 NEW

  const AppGradientButton({
    super.key,
    required this.text,
    required this.onTap,
    this.borderRadius = 12,
    this.padding = const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
    this.textStyle,
    this.gradientColors = const [
      Color.fromRGBO(99, 102, 241, 1), // rgba(99, 102, 241, 1)
      Color.fromRGBO(124, 58, 237, 1), // rgba(124, 58, 237, 1)
      Color.fromRGBO(145, 70, 255, 1), // rgba(145, 70, 255, 1)
    ],
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
    this.isLoading = false, // 🔹 default false
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap, // 🔹 disable taps while loading
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: begin,
            end: end,
          ),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        padding: padding,
        child: Center(
          child: isLoading
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      text, // or keep "text" if you prefer
                      style: textStyle ?? context.textStyles.fs18_700OF,
                    ),
                  ],
                )
              : Text(text, style: textStyle ?? context.textStyles.fs18_700OF),
        ),
      ),
    );
  }
}

////////////////////// 2nd button //////////////////
class AppIconButton extends StatelessWidget {
  // ────── EXISTING PARAMETERS ──────
  final String? buttonTitle;
  final GestureTapCallback? onTap;
  final Color? color;
  final Color? textColor;
  final Color? borderColor;
  final Color? shadowColor;
  final double? textSize;
  final double? borderRadius;
  final double? borderWidth;
  final double? letterSpacing;
  final double? vertPadding;
  final double? elevation;
  final FontWeight? fontWeight;
  final double? iconHeight;
  final double? iconWidth;
  final double? buttonWidth;
  final bool isImage;
  final String? image; // PNG/JPG asset
  final String? icon; // SVG asset OR network URL
  final IconData? iconData; // Material icon
  final TextStyle? style;
  final bool? isImagePrefix;

  AppIconButton({
    super.key,
    this.buttonTitle,
    this.onTap,
    this.color,
    this.textColor,
    this.borderColor,
    this.shadowColor,
    this.iconHeight,
    this.iconWidth,
    this.textSize,
    this.borderRadius,
    this.borderWidth,
    this.letterSpacing,
    this.vertPadding,
    this.elevation,
    this.fontWeight,
    this.style,
    this.buttonWidth,
    this.isImage = false,
    this.image,
    this.icon,
    this.iconData,
    this.isImagePrefix = false,
  }) : assert(
         !(isImage && (image == null || image.isEmpty)),
         'If isImage is true, image must be provided and not empty.',
       );

  // ────── PRIVATE: Build any type of icon ──────
  Widget _buildIcon(BuildContext context) {
    final double w = iconWidth ?? 20;
    final double h = iconHeight ?? 20;
    final Color tint = textColor ?? context.colors.white;

    // 1. Material IconData
    if (iconData != null) {
      return Icon(iconData, size: w, color: tint);
    }

    // 2. PNG/JPG Asset
    if (isImage && image != null && image!.isNotEmpty) {
      return Image.asset(
        image!,
        width: w,
        height: h,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            Icon(Icons.broken_image, size: w, color: Colors.red),
      );
    }

    // 3. SVG Asset or Network Image
    if (icon != null && icon!.isNotEmpty) {
      // Network Image
      if (icon!.startsWith('http://') || icon!.startsWith('https://')) {
        return CachedNetworkImage(
          imageUrl: icon!,
          width: w,
          height: h,
          color: tint,
          fit: BoxFit.contain,
          placeholder: (_, __) => SizedBox(
            width: w,
            height: h,
            child: const CircularProgressIndicator(strokeWidth: 1.5),
          ),
          errorWidget: (_, __, ___) =>
              Icon(Icons.broken_image, size: w, color: Colors.red),
        );
      }

      // Local SVG
      return SvgPicture.asset(
        icon!,
        width: w,
        height: h,
        colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
        placeholderBuilder: (_) => SizedBox(
          width: w,
          height: h,
          child: const CircularProgressIndicator(strokeWidth: 1.5),
        ),
      );
    }

    // Fallback: no icon
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final bool showPrefix = isImagePrefix ?? false;
    final bool showSuffix = !(isImagePrefix ?? true);

    return SizedBox(
      width: buttonWidth ?? MediaQuery.sizeOf(context).width,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          elevation: elevation ?? 0,
          padding: EdgeInsets.symmetric(vertical: vertPadding ?? 14),
          side: BorderSide(
            color: borderColor ?? context.colors.transparent,
            width: borderWidth ?? 1.2,
          ),
          backgroundColor: color ?? context.colors.primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? 12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ────── PREFIX ICON ──────
            if (showPrefix) ...[_buildIcon(context), const SizedBox(width: 6)],

            // ────── TITLE ──────
            Flexible(
              child: Text(
                buttonTitle == null ? 'confirmer'.L() : buttonTitle!,
                textAlign: TextAlign.center,
                style:
                    style ??
                    context.textStyles.fs16_600OF.copyWith(
                      color: context.colors.white,
                      fontSize: textSize,
                      letterSpacing: letterSpacing,
                      fontWeight: fontWeight,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // ────── SUFFIX ICON ──────
            if (showSuffix) ...[const SizedBox(width: 6), _buildIcon(context)],
          ],
        ),
      ),
    );
  }
}

class AppIconButtonWithOutFrench extends StatelessWidget {
  final String? buttonTitle;
  final GestureTapCallback? onTap;
  final Color? color;
  final Color? textColor;
  final Color? borderColor;
  final Color? shadowColor;
  final double? textSize;
  final double? borderRadius;
  final double? borderWidth;
  final double? letterSpacing;
  final double? vertPadding;
  final double? elevation;
  final FontWeight? fontWeight;
  final double? buttonWidth;
  final bool isImage;
  final String? image;
  final Icon? icon;

  AppIconButtonWithOutFrench({
    super.key,
    this.buttonTitle,
    required this.onTap,
    this.color,
    this.textColor,
    this.borderColor,
    this.shadowColor,
    this.textSize,
    this.borderRadius,
    this.borderWidth,
    this.letterSpacing,
    this.vertPadding,
    this.elevation,
    this.fontWeight,
    this.buttonWidth,
    this.isImage = false,
    this.image,
    this.icon,
  }) : assert(
         !(isImage && (image == null || image.isEmpty)),
         'If isImage is true, image must be provided and not empty.',
       );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: buttonWidth ?? MediaQuery.sizeOf(context).width,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          elevation: elevation ?? 0,
          padding: EdgeInsets.symmetric(vertical: vertPadding ?? 14),
          side: BorderSide(
            color: borderColor ?? context.colors.transparent,
            width: borderWidth ?? 1.2,
          ),
          backgroundColor: color ?? context.colors.primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? 12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              buttonTitle == null ? 'confirmer'.L() : buttonTitle!,
              textAlign: TextAlign.center,
              style: context.textStyles.outfitText(
                fontSize: textSize ?? 16.sp,
                color: textColor,
              ),
            ),
            w2,
            isImage
                ? Image.asset(image!)
                : icon ??
                      Icon(
                        Icons.arrow_forward,
                        color: textColor ?? context.colors.primaryTextColor,
                        size: 18,
                      ),
          ],
        ),
      ),
    );
  }
}

class AppIconButtonColumn extends StatelessWidget {
  final String? buttonTitle;
  final GestureTapCallback? onTap;
  final Color? color;
  final Color? textColor;
  final Color? borderColor;
  final Color? shadowColor;
  final double? textSize;
  final double? borderRadius;
  final double? borderWidth;
  final double? letterSpacing;
  final double? vertPadding;
  final double? elevation;
  final FontWeight? fontWeight;
  final double? buttonWidth;
  final bool isImage;
  final String? image;
  final Icon? icon;

  AppIconButtonColumn({
    super.key,
    this.buttonTitle,
    required this.onTap,
    this.color,
    this.textColor,
    this.borderColor,
    this.shadowColor,
    this.textSize,
    this.borderRadius,
    this.borderWidth,
    this.letterSpacing,
    this.vertPadding,
    this.elevation,
    this.fontWeight,
    this.buttonWidth,
    this.isImage = false,
    this.image,
    this.icon,
  }) : assert(
         !(isImage && (image == null || image.isEmpty)),
         'If isImage is true, image must be provided and not empty.',
       );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: buttonWidth ?? MediaQuery.sizeOf(context).width,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          elevation: elevation ?? 0,
          padding: EdgeInsets.symmetric(vertical: vertPadding ?? 14),
          side: BorderSide(
            color: borderColor ?? context.colors.transparent,
            width: borderWidth ?? 1.2,
          ),
          backgroundColor: color ?? context.colors.primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? 12),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            isImage
                ? SizedBox(
                    height: 33,
                    width: 33,
                    child: Image.asset(image!, color: Colors.white),
                  )
                : icon ??
                      Icon(
                        Icons.arrow_forward,
                        color: textColor ?? context.colors.primaryTextColor,
                        size: 18,
                      ),
            Text(
              buttonTitle == null ? 'confirmer'.L() : buttonTitle!,
              textAlign: TextAlign.center,
              style: context.textStyles.outfitText(
                fontSize: textSize ?? 16.sp,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
