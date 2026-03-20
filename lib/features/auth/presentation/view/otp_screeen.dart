// lib/features/auth/presentation/screens/forgot_password_otp_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import '../../../../configs/common_widgets/app_button.dart';
import '../../../../configs/common_widgets/backgroundWidget.dart';
import '../../../../configs/resources/resources.dart';
import '../../../../configs/resources/sizing.dart';
import 'forgot_password_screen.dart';
import 'reset_password_screen.dart';

class ForgotPasswordOtpScreen extends StatefulWidget {
  static String route = "/ForgotPasswordOtpScreen";
  const ForgotPasswordOtpScreen({super.key});

  @override
  State<ForgotPasswordOtpScreen> createState() =>
      _ForgotPasswordOtpScreenState();
}

class _ForgotPasswordOtpScreenState extends State<ForgotPasswordOtpScreen> {
  late String email;
  Timer? _timer;
  int _seconds = 60;
  final _otpController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final extra = GoRouterState.of(context).extra as Map<String, dynamic>?;
    email = extra?['email'] ?? "your email";
  }

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    _seconds = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds == 0) {
        timer.cancel();
      } else {
        setState(() => _seconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _verifyOtp() {
    if (_otpController.text.length != 6) return;

    context.go(
      ResetPasswordScreen.route,
      extra: {'email': email, 'otp': _otpController.text},
    );
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 60,
      textStyle: TextStyle(
        fontSize: 22.sp,
        fontWeight: FontWeight.w600,
        color: context.colors.textPrimary,
      ),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: 16.borderRadius,
        border: Border.all(
          color: context.colors.secondary.withValues(alpha: 0.3),
        ),
      ),
    );

    return Scaffold(
      body: AppBackground(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              children: [
                SizedBox(height: 100.h),
                Container(
                  width: 110.w,
                  height: 110.h,
                  decoration: BoxDecoration(
                    color: context.colors.cardBackground,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: context.colors.primaryColor.withValues(
                          alpha: 0.4,
                        ),
                        blurRadius: 60,
                        offset: Offset(0, 20),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.sms_rounded,
                    size: 60.sp,
                    color: context.colors.primaryColor,
                  ),
                ),
                SizedBox(height: 48.h),
                Text(
                  "Verify Code",
                  style: TextStyle(
                    fontSize: 34.sp,
                    fontWeight: FontWeight.w800,
                    color: context.colors.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  "We sent a 6-digit code to",
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: context.colors.textSecondary,
                  ),
                ),
                Text(
                  email,
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.bold,
                    color: context.colors.textPrimary,
                  ),
                ),
                SizedBox(height: 56.h),

                // Animated Pinput
                Pinput(
                  controller: _otpController,
                  length: 6,
                  defaultPinTheme: defaultPinTheme,
                  focusedPinTheme: defaultPinTheme.copyWith(
                    decoration: defaultPinTheme.decoration!.copyWith(
                      border: Border.all(
                        color: context.colors.primaryColor,
                        width: 2,
                      ),
                    ),
                  ),
                  submittedPinTheme: defaultPinTheme.copyWith(
                    decoration: defaultPinTheme.decoration!.copyWith(
                      border: Border.all(color: context.colors.primaryColor),
                    ),
                  ),
                  onCompleted: (_) => _verifyOtp(),
                  hapticFeedbackType: HapticFeedbackType.lightImpact,
                ),

                SizedBox(height: 40.h),

                // Resend & Change Email
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: _seconds > 0
                          ? null
                          : () {
                              startTimer();
                              // TODO: Call resend OTP API
                            },
                      child: Text(
                        _seconds > 0
                            ? "Resend in $_seconds sec"
                            : "Resend Code",
                        style: TextStyle(
                          color: _seconds > 0
                              ? context.colors.textSecondary
                              : context.colors.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.go(ForgotPasswordEmailScreen.route),
                      child: Text(
                        "Change Email",
                        style: TextStyle(color: context.colors.primaryColor),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 48.h),

                AppButton(
                  buttonTitle: "Verify & Continue",
                  onTap: _otpController.text.length == 6 ? _verifyOtp : null,
                  buttonHeight: 58.h,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
