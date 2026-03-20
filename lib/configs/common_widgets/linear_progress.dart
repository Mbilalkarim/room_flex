import 'package:flutter/material.dart';

class StepProgressIndicator extends StatelessWidget {
  final int totalSteps;
  final int currentStep;
  final double height;
  final Color backgroundColor;
  final Color progressColor;

  const StepProgressIndicator({
    super.key,
    required this.totalSteps,
    required this.currentStep,
    this.height = 2.0,
    this.backgroundColor = const Color(0xFFCCCCCC), // Default grey
    this.progressColor = const Color(0xFF6200EA), // Default violet
  });

  @override
  Widget build(BuildContext context) {
    // Ensure currentStep stays in range
    final safeCurrentStep = currentStep.clamp(1, totalSteps);
    final progressWidthFactor = (safeCurrentStep / totalSteps).clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: Container(
        height: height,
        color: backgroundColor,
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: progressWidthFactor,
            child: Container(
              color: progressColor,
            ),
          ),
        ),
      ),
    );
  }
}
