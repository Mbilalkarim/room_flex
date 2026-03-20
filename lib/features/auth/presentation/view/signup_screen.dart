// // lib/features/auth/presentation/screens/signup_screen.dart
//
// import 'package:flutter/material.dart';
// import 'package:flutter_form_builder/flutter_form_builder.dart';
// import 'package:provider/provider.dart';
// import '../../../../configs/common_widgets/custom_app_bar.dart';
// import '../../../../configs/common_widgets/label_textfield.dart';
// import '../../../../configs/resources/resources.dart';
// import '../../../../configs/resources/sizing.dart';
// import '../../../../configs/common_widgets/app_button.dart';
// import '../provider/auth_provider.dart';
//
// class SignUpScreen extends StatefulWidget {
//   static String route = "/SignUpScreen";
//
//   const SignUpScreen({Key? key}) : super(key: key);
//
//   @override
//   State<SignUpScreen> createState() => _SignUpScreenState();
// }
//
// class _SignUpScreenState extends State<SignUpScreen> {
//   final _formKey = GlobalKey<FormBuilderState>();
//   bool _obscurePassword = true;
//   bool _obscureConfirmPassword = true;
//   bool _agreedToTerms = false;
//
//   Future<void> _signUp() async {
//     if (!_agreedToTerms) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: const Text('Please agree to Terms & Conditions'),
//           backgroundColor: R.colors.red,
//         ),
//       );
//       return;
//     }
//
//     if (_formKey.currentState!.saveAndValidate()) {
//       final formData = _formKey.currentState!.value;
//
//       final authProvider = Provider.of<AuthProvider>(context, listen: false);
//
//       final result = await authProvider.signUp(
//         name: formData['name'],
//         email: formData['email'],
//         password: formData['password'],
//         confirmPassword: formData['confirmPassword'],
//       );
//
//       if (!mounted) return;
//
//       if (result.status == Status.success) {
//         Navigator.of(context).pushReplacementNamed('/dashboard');
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(result.message ?? 'Sign up failed'),
//             backgroundColor: R.colors.red,
//           ),
//         );
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       appBar: const CustomAppBar(
//         title: null,
//         backgroundColor: Color(0xFFF8FAFC),
//       ),
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
//           ),
//         ),
//         child: Stack(
//           children: [
//             // Background decoration
//             Positioned(
//               top: -100.h,
//               left: -100.w,
//               child: Container(
//                 width: 300.w,
//                 height: 300.h,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: LinearGradient(
//                     colors: [
//                       const Color(0xFF9333EA).withOpacity(0.2),
//                       const Color(0xFFEC4899).withOpacity(0.2),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             Positioned(
//               bottom: -150.h,
//               right: -150.w,
//               child: Container(
//                 width: 350.w,
//                 height: 350.h,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: LinearGradient(
//                     colors: [
//                       const Color(0xFF3B82F6).withOpacity(0.2),
//                       const Color(0xFF6366F1).withOpacity(0.2),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//
//             // Main content
//             SafeArea(
//               child: SingleChildScrollView(
//                 padding: EdgeInsets.all(24.w),
//                 child: FormBuilder(
//                   key: _formKey,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       20.heightBox,
//
//                       // Header
//                       Text(
//                         'Create Account',
//                         style: R.textStyles.fs24_600OF.copyWith(
//                           fontSize: 36.sp,
//                           fontWeight: FontWeight.bold,
//                           color: const Color(0xFF1E293B),
//                         ),
//                       ),
//                       8.heightBox,
//                       Text(
//                         'Join RoomFlex today',
//                         style: R.textStyles.fs16_500OF.copyWith(
//                           color: R.colors.black.withOpacity(0.6),
//                         ),
//                       ),
//                       40.heightBox,
//
//                       // Full Name field
//                       LabeledTextField(
//                         label: 'Full Name',
//                         name: 'name',
//                         hint: 'John Doe',
//                         textInputType: TextInputType.name,
//                         prefixIcon: Padding(
//                           padding: EdgeInsets.all(12.w),
//                           child: Icon(
//                             Icons.person_outline,
//                             color: R.colors.black.withOpacity(0.6),
//                           ),
//                         ),
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return 'Please enter your full name';
//                           }
//                           if (value.length < 3) {
//                             return 'Name must be at least 3 characters';
//                           }
//                           return null;
//                         },
//                       ),
//                       20.heightBox,
//
//                       // Email field
//                       LabeledTextField(
//                         label: 'Email Address',
//                         name: 'email',
//                         hint: 'your.email@example.com',
//                         textInputType: TextInputType.emailAddress,
//                         prefixIcon: Padding(
//                           padding: EdgeInsets.all(12.w),
//                           child: Icon(
//                             Icons.mail_outline,
//                             color: R.colors.black.withOpacity(0.6),
//                           ),
//                         ),
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return 'Please enter your email';
//                           }
//                           if (!RegExp(
//                             r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
//                           ).hasMatch(value)) {
//                             return 'Please enter a valid email';
//                           }
//                           return null;
//                         },
//                       ),
//                       20.heightBox,
//
//                       // Password field
//                       LabeledTextField(
//                         label: 'Password',
//                         name: 'password',
//                         hint: '••••••••',
//                         textInputType: TextInputType.visiblePassword,
//                         isPass: true,
//                         isObscure: _obscurePassword,
//                         prefixIcon: Padding(
//                           padding: EdgeInsets.all(12.w),
//                           child: Icon(
//                             Icons.lock_outline,
//                             color: R.colors.black.withOpacity(0.6),
//                           ),
//                         ),
//                         onTapEye: () {
//                           setState(() => _obscurePassword = !_obscurePassword);
//                         },
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return 'Please enter a password';
//                           }
//                           if (value.length < 8) {
//                             return 'Password must be at least 8 characters';
//                           }
//                           if (!RegExp(
//                             r'^(?=.*[A-Za-z])(?=.*\d)',
//                           ).hasMatch(value)) {
//                             return 'Password must contain letters and numbers';
//                           }
//                           return null;
//                         },
//                       ),
//                       20.heightBox,
//
//                       // Confirm Password field
//                       LabeledTextField(
//                         label: 'Confirm Password',
//                         name: 'confirmPassword',
//                         hint: '••••••••',
//                         textInputType: TextInputType.visiblePassword,
//                         isPass: true,
//                         isObscure: _obscureConfirmPassword,
//                         prefixIcon: Padding(
//                           padding: EdgeInsets.all(12.w),
//                           child: Icon(
//                             Icons.lock_outline,
//                             color: R.colors.black.withOpacity(0.6),
//                           ),
//                         ),
//                         onTapEye: () {
//                           setState(
//                             () => _obscureConfirmPassword =
//                                 !_obscureConfirmPassword,
//                           );
//                         },
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return 'Please confirm your password';
//                           }
//                           final password =
//                               _formKey.currentState?.fields['password']?.value;
//                           if (value != password) {
//                             return 'Passwords do not match';
//                           }
//                           return null;
//                         },
//                       ),
//                       24.heightBox,
//
//                       // Terms and conditions checkbox
//                       Row(
//                         children: [
//                           SizedBox(
//                             width: 24.w,
//                             height: 24.h,
//                             child: Checkbox(
//                               value: _agreedToTerms,
//                               onChanged: (value) {
//                                 setState(() => _agreedToTerms = value ?? false);
//                               },
//                               activeColor: const Color(0xFF6366F1),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(4.sp),
//                               ),
//                             ),
//                           ),
//                           12.widthBox,
//                           Expanded(
//                             child: Wrap(
//                               children: [
//                                 Text(
//                                   'I agree to the ',
//                                   style: R.textStyles.fs14_600OF.copyWith(
//                                     color: R.colors.black.withOpacity(0.6),
//                                   ),
//                                 ),
//                                 GestureDetector(
//                                   onTap: () {},
//                                   child: Text(
//                                     'Terms & Conditions',
//                                     style: R.textStyles.fs14_600OF.copyWith(
//                                       color: const Color(0xFF6366F1),
//                                     ),
//                                   ),
//                                 ),
//                                 Text(
//                                   ' and ',
//                                   style: R.textStyles.fs14_600OF.copyWith(
//                                     color: R.colors.black.withOpacity(0.6),
//                                   ),
//                                 ),
//                                 GestureDetector(
//                                   onTap: () {},
//                                   child: Text(
//                                     'Privacy Policy',
//                                     style: R.textStyles.fs14_600OF.copyWith(
//                                       color: const Color(0xFF6366F1),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                       30.heightBox,
//
//                       // Sign up button
//                       Consumer<AuthProvider>(
//                         builder: (context, authProvider, _) {
//                           return AppButton(
//                             buttonTitle: 'Create Account',
//                             isLoading: authProvider.isLoading,
//                             onTap: authProvider.isLoading ? null : _signUp,
//                             color: const Color(0xFF6366F1),
//                             textColor: Colors.white,
//                             borderRadius: 16.sp,
//                             buttonHeight: 56.h,
//                           );
//                         },
//                       ),
//                       30.heightBox,
//
//                       // Divider
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Divider(
//                               color: R.colors.black.withOpacity(0.2),
//                             ),
//                           ),
//                           Padding(
//                             padding: EdgeInsets.symmetric(horizontal: 16.w),
//                             child: Text(
//                               'Or sign up with',
//                               style: R.textStyles.fs14_600OF.copyWith(
//                                 color: R.colors.black.withOpacity(0.6),
//                               ),
//                             ),
//                           ),
//                           Expanded(
//                             child: Divider(
//                               color: R.colors.black.withOpacity(0.2),
//                             ),
//                           ),
//                         ],
//                       ),
//                       30.heightBox,
//
//                       // Social signup buttons
//                       Row(
//                         children: [
//                           Expanded(
//                             child: _buildSocialButton(
//                               label: 'Google',
//                               icon: Icons.g_mobiledata,
//                               onPressed: () {},
//                             ),
//                           ),
//                           16.widthBox,
//                           Expanded(
//                             child: _buildSocialButton(
//                               label: 'Facebook',
//                               icon: Icons.facebook,
//                               onPressed: () {},
//                             ),
//                           ),
//                         ],
//                       ),
//                       30.heightBox,
//
//                       // Sign in link
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Text(
//                             'Already have an account? ',
//                             style: R.textStyles.fs14_600OF.copyWith(
//                               color: R.colors.black.withOpacity(0.6),
//                             ),
//                           ),
//                           TextButton(
//                             onPressed: () => Navigator.pop(context),
//                             child: Text(
//                               'Sign In',
//                               style: R.textStyles.fs14_600OF.copyWith(
//                                 color: const Color(0xFF6366F1),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       20.heightBox,
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSocialButton({
//     required String label,
//     required IconData icon,
//     required VoidCallback onPressed,
//   }) {
//     return Container(
//       height: 50.h,
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12.sp),
//         border: Border.all(color: R.colors.black.withOpacity(0.2), width: 2),
//       ),
//       child: TextButton(
//         onPressed: onPressed,
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, size: 24.sp, color: R.colors.black),
//             8.widthBox,
//             Text(
//               label,
//               style: R.textStyles.fs14_600OF.copyWith(
//                 color: R.colors.black.withOpacity(0.7),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// enum Status { success, error, loading }
