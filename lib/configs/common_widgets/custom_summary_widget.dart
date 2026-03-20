import 'package:flutter/material.dart';
import 'package:room_flex/configs/resources/sizing.dart';

import '../resources/resources.dart';

class SummaryItem {
  final String? name;
  final String? value;
  final Color? nameColor;
  final Color? valueColor;
  final TextStyle? nameStyle;
  final TextStyle? valueStyle;

  // NEW FLEX FIELDS
  final int? nameFlex;
  final int? valueFlex;

  SummaryItem({
    this.name,
    this.value,
    this.nameColor,
    this.valueColor,
    this.nameStyle,
    this.valueStyle,
    this.nameFlex,
    this.valueFlex,
  });
}

class CustomSummarySection extends StatelessWidget {
  final String? heading;
  final TextStyle? headingStyle;
  final List<SummaryItem> items;
  final double padding;
  final double borderRadius;
  final Color containerColor;
  final List<BoxShadow>? boxShadow;

  const CustomSummarySection({
    super.key,
    required this.items,
    this.heading,
    this.headingStyle,
    this.padding = 20.0,
    this.borderRadius = 16.0,
    this.containerColor = Colors.white,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (heading != null) ...[
          Text(heading!, style: headingStyle ?? context.textStyles.fs18_500OF),
          20.heightBox,
        ],
        Container(
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: containerColor,
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow:
                boxShadow ??
                [
                  BoxShadow(
                    color: context.colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  final name = item.name;
                  final value = item.value?.toString() ?? '';
                  final nameColor = item.nameColor;
                  final valueColor = item.valueColor;
                  final nameStyle = item.nameStyle;
                  final valueStyle = item.valueStyle;

                  final defaultNameStyle = context.textStyles.fs14_500IN
                      .copyWith(color: context.colors.lightTextGreyColor);
                  final defaultValueStyle = context.textStyles.fs14_600IN
                      .copyWith(color: context.colors.blackText);

                  final effectiveNameStyle =
                      nameStyle ??
                      (nameColor != null
                          ? defaultNameStyle.copyWith(color: nameColor)
                          : defaultNameStyle);

                  final effectiveValueStyle =
                      valueStyle ??
                      (valueColor != null
                          ? defaultValueStyle.copyWith(color: valueColor)
                          : defaultValueStyle);

                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (name != null)
                            Flexible(
                              flex: item.nameFlex ?? 6, // DEFAULT 6
                              child: Text(name, style: effectiveNameStyle),
                            ),

                          Flexible(
                            flex: item.valueFlex ?? 4, // DEFAULT 4
                            child: Text(
                              value,
                              textAlign: TextAlign.end,
                              style: effectiveValueStyle,
                            ),
                          ),
                        ],
                      ),
                      if (index < items.length - 1)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: DottedLine(
                            height: 1,
                            thickness: 1,
                            color: Colors.grey.shade300,
                            indent: 2,
                            endIndent: 1,
                            dashWidth: 4.0,
                            dashSpace: 2.0,
                          ),
                        ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DottedLine extends StatelessWidget {
  final double height;
  final double thickness;
  final Color color;
  final double indent;
  final double endIndent;
  final double dashWidth;
  final double dashSpace;
  final EdgeInsetsGeometry? padding;

  const DottedLine({
    super.key,
    this.height = 1.0,
    this.thickness = 1.0,
    this.color = Colors.grey,
    this.indent = 0.0,
    this.endIndent = 0.0,
    this.dashWidth = 4.0,
    this.dashSpace = 2.0,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: CustomPaint(
        painter: _DottedLinePainter(
          color: color,
          thickness: thickness,
          dashWidth: dashWidth,
          dashSpace: dashSpace,
        ),
        child: SizedBox(height: height, width: double.infinity),
      ),
    );
  }
}

class _DottedLinePainter extends CustomPainter {
  final Color color;
  final double thickness;
  final double dashWidth;
  final double dashSpace;

  _DottedLinePainter({
    required this.color,
    required this.thickness,
    required this.dashWidth,
    required this.dashSpace,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..style = PaintingStyle.stroke;

    double startX = 0.0;
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(startX + dashWidth, size.height / 2),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
