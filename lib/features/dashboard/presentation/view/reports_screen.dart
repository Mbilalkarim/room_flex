import 'package:flutter/material.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/common_widgets/custom_app_bar.dart';

class ReportsScreen extends StatelessWidget {
  static const String route = "/ReportsScreen";

  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.scaffoldBackground,
      appBar: const CustomAppBar(title: "Reports & Analytics"),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.analytics_outlined,
              size: 80,
              color: context.colors.textSecondary.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              "Advanced Reports",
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
