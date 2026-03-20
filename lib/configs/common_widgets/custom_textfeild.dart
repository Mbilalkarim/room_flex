import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter/services.dart'; // For TextInputFormatter
import 'package:intl/intl.dart';
import 'package:room_flex/configs/resources/sizing.dart';

import '../resources/resources.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    this.focusNode,
    this.enabled,
    this.errorText,
    this.autoFocus,
    this.prefixIcon,
    this.onChangeFtn,
    this.initialValue,
    this.initialDateTime,
    this.validator,
    this.textAlignment,
    required this.name,
    required this.hint,
    this.isPass = false,
    this.textCapitalization,
    this.isSuffixIcon = false,
    required this.textInputType,
    this.width = double.infinity,
    this.textInputAction = TextInputAction.done,
    this.readOnly,
    this.onTap,
    this.minLines,
    this.maxLines,
    this.textController,
    this.onSubmitFtn,
    this.helperText,
    this.expand,
    this.helperStyle,
    this.textStyle,
    this.hintStyle,
    this.suffixIcon,
    this.isObscure = false,
    this.borderColor,
    this.onTapEye,
    this.fillColor,
    this.focusedColor,
    this.contentPadding,
    this.isPriceField,
    this.borderRadius,
    this.inputFormatters,
    this.isDateTimeField = false, // New flag for date/time picker
    this.dateFormat = "yyyy-MM-dd", // Default date format
    this.showTime = true,
    this.showCursor = false, // Whether to show the time picker
  });

  final String name;
  final int? maxLines;
  final int? minLines;
  final TextEditingController? textController;
  final String? hint, helperText, errorText, initialValue;
  final DateTime? initialDateTime; // Initial value for date/time picker
  final String dateFormat; // Custom date format
  final bool showTime; // Flag to show/hide time picker
  final TextStyle? helperStyle;
  final TextStyle? hintStyle;
  final TextStyle? textStyle;
  final bool? isPass, isObscure, readOnly, enabled, autoFocus, isSuffixIcon;
  final double? width;
  final FocusNode? focusNode;
  final Widget? prefixIcon, suffixIcon;
  final TextInputType? textInputType;
  final TextInputAction? textInputAction;
  final TextCapitalization? textCapitalization;
  final VoidCallback? onTap, onTapEye;
  final TextAlign? textAlignment;
  final Color? borderColor;
  final bool? expand;
  final bool? showCursor;
  final Color? fillColor;
  final Color? focusedColor;
  final EdgeInsets? contentPadding;
  final bool? isPriceField;
  final bool isDateTimeField;
  final double? borderRadius;
  final List<TextInputFormatter>? inputFormatters;

  final String? Function(String?)? validator; // Validator function
  final void Function(String?)? onChangeFtn; // Updated type
  final void Function(String?)? onSubmitFtn; // Updated type

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (isDateTimeField) {
          // Render a date/time picker instead of a text field
          return FormBuilderDateTimePicker(
            name: name,
            showCursor: focusNode?.hasFocus ?? false,
            enableInteractiveSelection: focusNode?.hasFocus ?? false,
            textInputAction: textInputAction,

            initialValue: initialDateTime,
            format: DateFormat(dateFormat),
            // Custom format
            inputType: showTime ? InputType.both : InputType.date,
            // Conditional time picker
            decoration: InputDecoration(
              filled: true,
              fillColor: fillColor ?? context.colors.white,
              prefixIcon: prefixIcon,
              suffixIcon: IconButton(
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: context.colors.primaryTextColor,
                ), // Dropdown icon
                onPressed: () {
                  // You can add any action here to show the Date Picker dialog
                },
              ),
              hintText: hint,
              hintStyle: hintStyle ?? context.textStyles.fs14_600OF,
              contentPadding:
                  contentPadding ??
                  EdgeInsets.symmetric(
                    horizontal: 15.w,
                    vertical: 15.h,
                  ).copyWith(left: 25.w),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius ?? 12.sp),
                borderSide: BorderSide(
                  color: borderColor ?? context.colors.greyBackgroundColor,
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius ?? 12.sp),
                borderSide: BorderSide(
                  color: context.colors.primaryColor,
                  width: 1.5,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius ?? 12.sp),
                borderSide: BorderSide(color: context.colors.red),
              ),
            ),
            onChanged: (value) {
              final textValue = value?.toIso8601String();
              onChangeFtn?.call(textValue);
            },
            validator: (value) {
              return validator?.call(value?.toIso8601String());
            },
          );
        }

        // Default text field behavior
        return FormBuilderTextField(
          textAlign: textAlignment ?? TextAlign.start,
          cursorColor: context.colors.primaryColor,
          style: textStyle ?? context.textStyles.fs14_600OF,
          autocorrect: false,
          controller: textController,
          onTap: onTap,
          minLines: minLines ?? 1,
          textCapitalization: textCapitalization ?? TextCapitalization.none,
          enabled: enabled ?? true,
          initialValue: initialValue,
          name: name,
          maxLength: isPriceField == true ? 12 : null,
          autofocus: autoFocus ?? false,
          textInputAction: textInputAction,
          onEditingComplete: () {
            FocusScope.of(context).unfocus();
          },
          // showCursor: focusNode?.hasFocus ?? false,
          enableInteractiveSelection: focusNode?.hasFocus ?? false,
          keyboardType: textInputType,
          focusNode: focusNode,
          expands: expand ?? false,
          readOnly: readOnly ?? false,
          obscureText: isPass! && !(isObscure ?? false),
          maxLines: maxLines ?? 1,
          inputFormatters: isPriceField == true
              ? [
                  FilteringTextInputFormatter.digitsOnly,
                  TextInputFormatter.withFunction((oldValue, newValue) {
                    final text = newValue.text.replaceAll(RegExp(r'\\s+'), '');
                    final formattedText = _formatPrice(text);
                    return newValue.copyWith(
                      text: formattedText,
                      selection: TextSelection.collapsed(
                        offset: formattedText.length,
                      ),
                    );
                  }),
                ]
              : inputFormatters,
          decoration: InputDecoration(
            counterText: '',
            filled: true,
            focusColor: context.colors.greyBackgroundColor,
            fillColor: fillColor ?? context.colors.white,
            hoverColor: context.colors.lightGreyColor,
            helperMaxLines: 2,
            helperStyle: helperStyle,
            helperText: helperText,
            errorText: errorText,
            suffixIcon: isPass!
                ? IconButton(
                    splashRadius: 8,
                    onPressed: onTapEye,
                    icon: Icon(
                      (isObscure ?? false)
                          ? Icons.visibility_off
                          : Icons.visibility,
                      size: 20.sp,
                      color: context.colors.black,
                    ),
                  )
                : suffixIcon,
            prefixIcon: prefixIcon,
            contentPadding:
                contentPadding ??
                EdgeInsets.symmetric(
                  horizontal: 15.w,
                  vertical: 15.h,
                ).copyWith(left: 25.w),
            hintText: hint,
            hintStyle:
                hintStyle ??
                context.textStyles.fs14_600OF.copyWith(
                  color: context.colors.primaryTextColor.withOpacity(0.3),
                ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 12.sp),
              borderSide: BorderSide(
                color: borderColor ?? context.colors.greyBackgroundColor,
                width: 1.5,
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 12.sp),
              borderSide: const BorderSide(),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 12.sp),
              borderSide: BorderSide(color: context.colors.red),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 12.sp),
              borderSide: BorderSide(
                color: focusedColor ?? context.colors.primaryColor,
                width: 1.5,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 12.sp),
              borderSide: BorderSide.none,
            ),
          ),
          validator: validator,
          onChanged: onChangeFtn,
          onSubmitted: onSubmitFtn,
        );
      },
    );
  }

  // Helper function to format price
  String _formatPrice(String text) {
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      if (i != 0 && (text.length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(text[i]);
    }
    return buffer.toString();
  }
}
