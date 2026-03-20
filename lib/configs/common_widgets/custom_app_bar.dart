import 'package:flutter/material.dart';

import '../resources/resources.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title; // Made optional with nullability
  final bool showBackButton;
  final bool centerTitle;
  final VoidCallback? onBackPressed;
  final Color backgroundColor;
  final IconData backIcon;
  final double elevation;
  final TextStyle? textStyle;
  final List<Widget>? action;

  const CustomAppBar({
    super.key,
    this.title, // Optional title
    this.centerTitle = true, // Optional title
    this.showBackButton = true,
    this.textStyle,
    this.onBackPressed,
    this.action,
    this.backgroundColor = const Color(0xFFF5F4F7),
    this.backIcon = Icons.arrow_back_ios_new_rounded,
    this.elevation = 0.0,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: showBackButton
          ? IconButton(
              splashRadius: 2,
              icon: Icon(backIcon),
              onPressed:
                  onBackPressed ??
                  () {
                    Navigator.of(context).pop();
                  },
            )
          : null,
      centerTitle: centerTitle,
      title: title != null
          ? Text(title!, style: textStyle ?? context.textStyles.fs24_600OF)
          : null, // Only show title if provided
      backgroundColor: backgroundColor,
      elevation: elevation,
      actions: action,
    );
  }
}
