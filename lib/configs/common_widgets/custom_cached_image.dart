import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:room_flex/configs/resources/sizing.dart';

class CachedImageWidget extends StatelessWidget {
  final String imageUrl;
  final Widget? placeholder;
  final Widget? errorWidget;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final BoxShape shape;
  final BoxShadow? shadow;

  const CachedImageWidget({
    super.key,
    required this.imageUrl,
    this.placeholder,
    this.errorWidget,
    this.fit = BoxFit.cover,
    this.width = 40,
    this.height = 40,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
    this.shadow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: shape == BoxShape.rectangle
            ? 6.borderRadius
            : borderRadius,
        boxShadow: shadow != null ? [shadow!] : null,
      ),
      clipBehavior: Clip.hardEdge,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        fit: fit,
        placeholder: (context, url) =>
            placeholder ?? const Center(child: CircularProgressIndicator()),
        errorWidget: (context, url, error) =>
            errorWidget ??
            Container(
              color: Colors.white,
              child: Center(
                child: Icon(Icons.person, size: 40, color: Colors.grey),
              ),
            ),
      ),
    );
  }
}
