// lib/configs/common_widgets/labeled_textfield.dart

import 'package:flutter/material.dart';
import 'package:room_flex/configs/resources/sizing.dart';

import '../resources/resources.dart';
import 'custom_textfeild.dart';

class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    super.key,
    required this.label,
    required this.name,
    required this.hint,
    required this.textInputType,
    this.validator,
    this.prefixIcon,
    this.isPass = false,
    this.isObscure = false,
    this.onTapEye,
    this.borderRadius,
    this.fillColor,
  });

  final String label;
  final String name;
  final String hint;
  final TextInputType textInputType;
  final String? Function(String?)? validator;
  final Widget? prefixIcon;
  final bool isPass;
  final bool isObscure;
  final VoidCallback? onTapEye;
  final double? borderRadius;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textStyles.fs16_500OF.copyWith(
            color: context.colors.black,
          ),
        ),
        12.heightBox,
        CustomTextField(
          name: name,
          hint: hint,
          borderRadius: borderRadius ?? 40,
          fillColor: fillColor ?? context.colors.whiteBg,
          prefixIcon: prefixIcon,
          isPass: isPass,
          isObscure: isObscure, // controls visibility
          onTapEye: onTapEye,
          textInputType: textInputType,
          validator: validator,
        ),
      ],
    );
  }
}
