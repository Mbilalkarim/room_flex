import 'package:flutter/material.dart';

class GradientText extends StatelessWidget {
  const GradientText(
      {super.key,
        this.text = '',
        this.style,
        required this.gradient,
        this.textSpan = const TextSpan(text: ''),
        this.isText = true
      });

  final String text;
  final TextStyle? style;
  final Gradient gradient;
  final TextSpan textSpan;
  final bool isText;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => gradient.createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      child: isText ? Text(text, style: style) : RichText(text: textSpan),
    );
  }
}