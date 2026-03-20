import 'package:flutter/material.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/common_widgets/custom_app_bar.dart';

class UtilitiesScreen extends StatelessWidget {
  static const String route = "/UtilitiesScreen";

  const UtilitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.scaffoldBackground,
      appBar: const CustomAppBar(title: "Utilities"),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bolt_rounded,
              size: 80,
              color: context.colors.textSecondary.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              "Utilities Management",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: context.colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Coming Soon",
              style: TextStyle(
                fontSize: 16,
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
