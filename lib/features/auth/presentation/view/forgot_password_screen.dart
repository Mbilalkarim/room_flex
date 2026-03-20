// lib/features/auth/presentation/screens/forgot_password_email_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../configs/common_widgets/app_button.dart';
import '../../../../configs/common_widgets/backgroundWidget.dart';
import '../../../../configs/common_widgets/label_textfield.dart';
import '../../../../configs/networking/api_response.dart';
import '../../../../configs/resources/resources.dart';
import '../../../../configs/resources/sizing.dart';
import '../../../../l10n/app_localizations.dart';
import '../provider/auth_provider.dart';
import 'otp_screeen.dart';

class ForgotPasswordEmailScreen extends StatefulWidget {
  static String route = "/ForgotPasswordEmailScreen";
  const ForgotPasswordEmailScreen({super.key});

  @override
  State<ForgotPasswordEmailScreen> createState() =>
      _ForgotPasswordEmailScreenState();
}

class _ForgotPasswordEmailScreenState extends State<ForgotPasswordEmailScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.saveAndValidate()) return;

    final email = _formKey.currentState!.value['email'] as String;

    final auth = Provider.of<AuthProvider>(context, listen: false);

    final result = await auth.forgotPassword(email: email);

    if (!mounted) return;

    if (result.status == Status.success) {
      context.go(ForgotPasswordOtpScreen.route, extra: {'email': email});
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.message ?? AppLocalizations.of(context)!.failedToSendOtp,
          ),
          backgroundColor: Colors.red.shade600,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: FormBuilder(
            key: _formKey,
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
                        color: context.colors.primaryColor.withOpacity(0.4),
                        blurRadius: 60,
                        offset: Offset(0, 20),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.lock_reset_rounded,
                    size: 60.sp,
                    color: context.colors.primaryColor,
                  ),
                ),
                SizedBox(height: 48.h),
                Text(
                  AppLocalizations.of(context)!.forgotPassword,
                  style: TextStyle(
                    fontSize: 34.sp,
                    fontWeight: FontWeight.w800,
                    color: context.colors.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  AppLocalizations.of(context)!.forgotPasswordSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17.sp,
                    color: context.colors.textSecondary,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 56.h),
                LabeledTextField(
                  label: AppLocalizations.of(context)!.emailOrPhoneLabel,
                  name: "email",
                  hint: AppLocalizations.of(context)!.emailOrPhoneHint,
                  textInputType: TextInputType.emailAddress,
                  prefixIcon: Icon(
                    Icons.alternate_email_rounded,
                    color: context.colors.textSecondary.withOpacity(0.7),
                  ),
                  validator: (v) => v?.isEmpty == true
                      ? AppLocalizations.of(context)!.requiredField
                      : null,
                ),
                SizedBox(height: 48.h),
                Consumer<AuthProvider>(
                  builder: (ctx, auth, _) => AppButton(
                    buttonTitle: AppLocalizations.of(context)!.sendCodeButton,
                    onTap: auth.isLoading ? null : _sendOtp,
                    isLoading: auth.isLoading,
                    buttonHeight: 58.h,
                  ),
                ),
                SizedBox(height: 32.h),
                TextButton(
                  onPressed: () => context.pop(),
                  child: Text(
                    AppLocalizations.of(context)!.backToSignIn,
                    style: TextStyle(color: context.colors.primaryColor),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
