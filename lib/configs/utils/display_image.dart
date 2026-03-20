import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:room_flex/configs/resources/resources.dart';

class DisplayImage extends StatelessWidget {
  final String? imageUrl;
  final String? firstName;
  final String? lastName;
  final bool showInitial;
  final double? width, height, borderRadius;
  final bool? isCircle;
  final bool? hasMargin;
  final bool? hasBorder;
  final bool? isProfileImage;
  final double? borderWidth;
  final Color? borderColor;
  final BoxFit? fit;
  final ValueChanged<ImageProvider>? image;
  final GestureTapCallback? onTap;

  // ────── BADGE PARAMETERS ──────
  final bool showBadge;
  final Widget? badgeIcon;
  final List<Color> badgeGradientColors;
  final double badgeSize;
  final double badgeOffsetX;
  final double badgeOffsetY;
  // ───────────────────────────────

  const DisplayImage({
    super.key,
    this.imageUrl,
    this.firstName,
    this.lastName,
    this.showInitial = false,
    this.width = 30,
    this.height = 30,
    this.borderRadius = 10,
    this.borderWidth,
    this.borderColor,
    this.image,
    this.onTap,
    this.isCircle = false,
    this.hasMargin = true,
    this.hasBorder = false,
    this.isProfileImage = true,
    this.fit = BoxFit.cover,

    // Badge defaults
    this.showBadge = false,
    this.badgeIcon,
    this.badgeGradientColors = const [Color(0xFF00C853), Color(0xFF64DD17)],
    this.badgeSize = 22,
    this.badgeOffsetX = -4,
    this.badgeOffsetY = 4,
  });

  // Helper: reusable image container
  Widget _buildImageContainer(
    BuildContext context, {
    DecorationImage? decorationImage,
  }) {
    return Container(
      width: width,
      height: height,
      margin: hasMargin! ? const EdgeInsets.only(right: 10) : EdgeInsets.zero,
      decoration: BoxDecoration(
        borderRadius: isCircle!
            ? null
            : BorderRadius.circular(borderRadius ?? 10),
        shape: isCircle! ? BoxShape.circle : BoxShape.rectangle,
        color: hasBorder! ? Colors.white : null,
        border: hasBorder!
            ? Border.all(
                color: borderColor ?? context.colors.primaryColor,
                width: borderWidth ?? 1,
              )
            : null,
        image: decorationImage,
      ),
    );
  }

  // Badge widget
  Widget? _buildBadge() {
    if (!showBadge) return null;

    return Positioned(
      left: badgeOffsetX,
      bottom: badgeOffsetY,
      child: Container(
        width: badgeSize,
        height: badgeSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: badgeGradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child:
            badgeIcon ?? const Icon(Icons.edit, size: 12, color: Colors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final badge = _buildBadge();

    return GestureDetector(
      onTap: onTap,
      child: CachedNetworkImage(
        imageUrl: imageUrl ?? "",
        imageBuilder: (context, imageProvider) {
          if (image != null) {
            image!(imageProvider);
          }
          return Stack(
            clipBehavior: Clip.none,
            children: [
              _buildImageContainer(
                context,
                decorationImage: DecorationImage(
                  image: imageProvider,
                  fit: fit,
                ),
              ),
              if (badge != null) badge,
            ],
          );
        },
        progressIndicatorBuilder: (context, url, downloadProgress) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              _buildImageContainer(context),
              Center(child: SpinKitPulse(color: context.colors.primaryColor)),
              if (badge != null) badge,
            ],
          );
        },
        errorWidget: (context, url, error) {
          Widget fallback;

          if (showInitial) {
            fallback = InitialsAvatar(
              firstName: firstName,
              lastName: lastName,
              size: width ?? 30,
              onTap: onTap,
            );
          } else {
            fallback = Container(
              decoration: BoxDecoration(
                borderRadius: isCircle! ? null : BorderRadius.circular(10),
                shape: isCircle! ? BoxShape.circle : BoxShape.rectangle,
                color: Colors.white,

                border: hasBorder!
                    ? Border.all(
                        color: borderColor ?? context.colors.primaryColor,
                        width: borderWidth ?? 1,
                      )
                    : null,
              ),
              child: isProfileImage!
                  ? const Icon(Icons.person, color: Colors.grey, size: 20)
                  : const Icon(Icons.error),
            );
          }

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: width,
                height: height,
                margin: hasMargin!
                    ? const EdgeInsets.only(right: 10)
                    : EdgeInsets.zero,
                child: fallback,
              ),
              if (badge != null) badge,
            ],
          );
        },
      ),
    );
  }
}

class InitialsAvatar extends StatelessWidget {
  final String? firstName;
  final String? lastName;
  final double size;
  final Color backgroundColor;
  final Color textColor;
  final double fontSize;
  final GestureTapCallback? onTap;

  const InitialsAvatar({
    super.key,
    this.firstName,
    this.lastName,
    this.size = 50,
    this.backgroundColor = Colors.grey,
    this.textColor = Colors.white,
    this.fontSize = 20,
    this.onTap,
  });

  String _clean(String? value) {
    if (value == null) return '';
    final cleaned = value.trim().toLowerCase();
    return (cleaned.isEmpty || cleaned == 'null') ? '' : value.trim();
  }

  String get initials {
    final fName = _clean(firstName);
    final lName = _clean(lastName);

    if (fName.isEmpty && lName.isEmpty) return 'A';

    final firstInitial = fName.isNotEmpty ? fName[0].toUpperCase() : '';
    final lastInitial = lName.isNotEmpty ? lName[0].toUpperCase() : '';
    return '$firstInitial$lastInitial';
  }

  String get displayName {
    final fName = _clean(firstName);
    final lName = _clean(lastName);

    if (fName.isEmpty && lName.isEmpty) return 'Agent';

    return '$fName $lName'.trim();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: backgroundColor,
        child: Text(
          initials,
          style: TextStyle(
            color: textColor,
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
