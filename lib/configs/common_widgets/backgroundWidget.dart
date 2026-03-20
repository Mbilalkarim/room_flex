// lib/common/widgets/app_background.dart

import 'package:flutter/material.dart';
import '../../configs/resources/sizing.dart';
import 'package:room_flex/configs/resources/resources.dart';

class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: context.colors.scaffoldBackground, // #F5F0EC cream
      ),
      child: Stack(
        children: [
          // Top-right subtle gold circle
          Positioned(
            top: -120.h,
            right: -120.w,
            child: Container(
              width: 380.w,
              height: 380.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.colors.primaryColor.withOpacity(0.12),
              ),
            ),
          ),
          // Bottom-left soft glow
          Positioned(
            bottom: -160.h,
            left: -160.w,
            child: Container(
              width: 420.w,
              height: 420.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.colors.secondary.withOpacity(0.10),
              ),
            ),
          ),
          // Light overlay gradient for depth
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withOpacity(0.08),
                  Colors.transparent,
                  Colors.black.withOpacity(0.03),
                ],
              ),
            ),
          ),
          // Main content
          SafeArea(child: child),
        ],
      ),
    );
  }
}
