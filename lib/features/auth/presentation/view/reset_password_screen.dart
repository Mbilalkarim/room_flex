// lib/features/auth/presentation/screens/reset_password_screen.dart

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
import 'sign_in_screen.dart';

class ResetPasswordScreen extends StatefulWidget {
  static String route = "/ResetPasswordScreen";
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  bool _showPassword = false;
  bool _showConfirm = false;

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.saveAndValidate()) return;

    final values = _formKey.currentState!.value;
    final email = (GoRouterState.of(context).extra as Map)['email'];
    final password = values['password'];
    final confirm = values['confirm_password'];

    if (password != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.passwordsDoNotMatch),
        ),
      );
      return;
    }

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final result = await auth.resetPassword(
      email: email,
      password: password,
      confirmPassword: confirm,
    );

    if (!mounted) return;

    if (result.status == Status.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.resetPasswordSuccess),
          backgroundColor: Colors.green,
        ),
      );
      context.go(SignInScreen.route);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.message ?? AppLocalizations.of(context)!.resetFailed,
          ),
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
                    Icons.check_circle_rounded,
                    size: 60.sp,
                    color: Colors.green.shade600,
                  ),
                ),
                SizedBox(height: 48.h),
                Text(
                  AppLocalizations.of(context)!.setNewPasswordTitle,
                  style: TextStyle(
                    fontSize: 34.sp,
                    fontWeight: FontWeight.w800,
                    color: context.colors.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  AppLocalizations.of(context)!.setNewPasswordSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.colors.textSecondary),
                ),
                SizedBox(height: 56.h),

                LabeledTextField(
                  label: AppLocalizations.of(context)!.newPasswordLabel,
                  name: "password",
                  hint: AppLocalizations.of(context)!.enterNewPasswordHint,
                  isPass: true,
                  isObscure: !_showPassword,
                  onTapEye: () =>
                      setState(() => _showPassword = !_showPassword),
                  validator: (v) => v!.length < 6
                      ? AppLocalizations.of(context)!.minPasswordLengthError
                      : null,
                  textInputType: TextInputType.text,
                ),

                SizedBox(height: 24.h),

                LabeledTextField(
                  label: AppLocalizations.of(context)!.confirmPasswordLabel,
                  name: "confirm_password",
                  hint: AppLocalizations.of(context)!.reEnterPasswordHint,
                  isPass: true,
                  isObscure: !_showConfirm,
                  onTapEye: () => setState(() => _showConfirm = !_showConfirm),
                  validator: (v) => v!.length < 6
                      ? AppLocalizations.of(context)!.minPasswordLengthError
                      : null,
                  textInputType: TextInputType.text,
                ),

                SizedBox(height: 48.h),

                Consumer<AuthProvider>(
                  builder: (ctx, auth, _) => AppButton(
                    buttonTitle: AppLocalizations.of(
                      context,
                    )!.setNewPasswordTitle,
                    onTap: auth.isLoading ? null : _resetPassword,
                    isLoading: auth.isLoading,
                    buttonHeight: 58.h,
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
