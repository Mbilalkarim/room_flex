// lib/features/auth/presentation/screens/signin_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:room_flex/features/auth/presentation/view/forgot_password_screen.dart';

import '../../../../configs/common_widgets/app_button.dart';
import '../../../../configs/common_widgets/backgroundWidget.dart';
import '../../../../configs/common_widgets/label_textfield.dart';
import '../../../../configs/networking/api_response.dart';
import '../../../../configs/resources/resources.dart';
import '../../../../configs/resources/sizing.dart';
import '../../../../l10n/app_localizations.dart';
import '../provider/auth_provider.dart';

class SignInScreen extends StatefulWidget {
  static String route = "/SignInScreen";
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  bool _isPasswordVisible = false;

  Future<void> _handleSignIn() async {
    if (_formKey.currentState?.saveAndValidate() != true) return;

    final values = _formKey.currentState!.value;
    final identifier = values['identifier'] as String;
    final password = values['password'] as String;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final result = await authProvider.signIn(
      email: identifier.trim(),
      password: password,
      tenantName: 'admin', // Requested by user for admin login test
      deviceName: 'room_flex_mobile', // Needed payload for session tracking
    );

    if (!mounted) return;

    if (result.status == Status.success) {
      // Navigation is handled by AuthProvider's _navigateAfterLogin() based on role.
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.message ?? AppLocalizations.of(context)!.invalidCredentials,
          ),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  Future<void> _quickLogin(String role) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Use the demo login with predefined valid email
    final result = await authProvider.signIn(
      email: "${role.toLowerCase()}@demo.com",
      password: "123456",
      tenantName: role.toLowerCase() == 'admin' ? 'admin' : null,
      deviceName: 'room_flex_mobile',
    );

    if (!mounted) return;

    if (result.status == Status.success) {
      // Navigation is handled by AuthProvider's _navigateAfterLogin() based on role.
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo
                Center(
                  child: Container(
                    width: 110.w,
                    height: 110.h,
                    decoration: BoxDecoration(
                      color: context.colors.cardBackground,
                      borderRadius: 30.borderRadius,
                      boxShadow: [
                        BoxShadow(
                          color: context.colors.primaryColor.withOpacity(0.4),
                          blurRadius: 60,
                          offset: const Offset(0, 25),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.home_rounded,
                      size: 62.sp,
                      color: context.colors.primaryColor,
                    ),
                  ),
                ),

                SizedBox(height: 56.h),

                // Quick Login Buttons (Development/Testing)
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: context.colors.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: context.colors.primaryColor.withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.flash_on,
                            color: context.colors.primaryColor,
                            size: 18.sp,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            "Quick Login (Testing)",
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: context.colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: _QuickLoginButton(
                              label: "Owner",
                              icon: Icons.admin_panel_settings,
                              color: Colors.purple,
                              onTap: () => _quickLogin("admin"),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: _QuickLoginButton(
                              label: "Manager",
                              icon: Icons.manage_accounts,
                              color: Colors.blue,
                              onTap: () => _quickLogin("manager"),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: _QuickLoginButton(
                              label: "Tenant",
                              icon: Icons.person,
                              color: Colors.green,
                              onTap: () => _quickLogin("tenant"),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 32.h),

                // Divider
                Row(
                  children: [
                    Expanded(child: Divider(color: context.colors.divider)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Text(
                        AppLocalizations.of(context)!.dividerOr,
                        style: TextStyle(
                          color: context.colors.textSecondary,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(child: Divider(color: context.colors.divider)),
                  ],
                ),

                SizedBox(height: 32.h),

                // Title
                Text(
                  AppLocalizations.of(context)!.welcomeBackTitle,
                  style: TextStyle(
                    fontSize: 38.sp,
                    fontWeight: FontWeight.w800,
                    color: context.colors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),

                SizedBox(height: 12.h),

                Text(
                  AppLocalizations.of(context)!.signInSubtitle,
                  style: TextStyle(
                    fontSize: 18.sp,
                    color: context.colors.textSecondary,
                    height: 1.5,
                  ),
                ),

                SizedBox(height: 48.h),

                // Phone or Email Field
                LabeledTextField(
                  label: AppLocalizations.of(context)!.phoneOrEmailLabel,
                  name: "identifier",
                  hint: AppLocalizations.of(context)!.phoneOrEmailHint,
                  textInputType: TextInputType.emailAddress,
                  prefixIcon: Icon(
                    Icons.person_outline,
                    color: context.colors.textSecondary.withOpacity(0.7),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppLocalizations.of(context)!.phoneOrEmailError;
                    }
                    return null;
                  },
                ),

                SizedBox(height: 24.h),

                // Password Field
                FormBuilderField<bool>(
                  name: "showPassword",
                  builder: (field) => LabeledTextField(
                    label: AppLocalizations.of(context)!.passwordLabel,
                    name: "password",
                    hint: AppLocalizations.of(context)!.enterPassword,
                    textInputType: TextInputType.visiblePassword,
                    isPass: true,
                    isObscure: !_isPasswordVisible,
                    prefixIcon: Icon(
                      Icons.lock_outline,
                      color: context.colors.textSecondary.withOpacity(0.7),
                    ),
                    onTapEye: () => setState(
                      () => _isPasswordVisible = !_isPasswordVisible,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppLocalizations.of(context)!.passwordEmptyError;
                      }
                      if (value.length < 6) {
                        return AppLocalizations.of(context)!.passwordShortError;
                      }
                      return null;
                    },
                  ),
                ),

                SizedBox(height: 16.h),

                // Forgot Password
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () =>
                        context.push(ForgotPasswordEmailScreen.route),
                    child: Text(
                      "${AppLocalizations.of(context)!.forgotPassword}?",
                      style: TextStyle(
                        color: context.colors.primaryColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 15.sp,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 40.h),

                // Sign In Button
                Consumer<AuthProvider>(
                  builder: (context, auth, _) => AppButton(
                    buttonTitle: AppLocalizations.of(context)!.signInButton,
                    onTap: auth.isLoading ? null : _handleSignIn, // Fixed
                    isLoading: auth.isLoading,
                    color: context.colors.primaryColor,
                    textColor: context.colors.white,
                    borderRadius: 16,
                    elevation: 12,
                    shadowColor: context.colors.primaryColor.withOpacity(0.5),
                    buttonHeight: 58.h,
                  ),
                ),

                SizedBox(height: 40.h),

                // Version
                Center(
                  child: Text(
                    "${AppLocalizations.of(context)!.version} 1.0.0",
                    style: TextStyle(
                      color: context.colors.textSecondary.withOpacity(0.6),
                      fontSize: 14.sp,
                    ),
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

// Quick Login Button Widget
class _QuickLoginButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickLoginButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28.sp),
              SizedBox(height: 6.h),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
