// lib/features/onboarding/presentation/screens/onboarding_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:room_flex/features/auth/presentation/view/sign_in_screen.dart';
import '../../../../configs/resources/const/shared_pref_keys.dart';
import '../../../../configs/resources/resources.dart';
import '../../../../configs/resources/sizing.dart';
import '../../../../configs/utils/shared_prefs.dart';

class OnboardingScreen extends StatefulWidget {
  static String route = "/onboarding";
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  late final PageController _pageController;
  int _currentPage = 0;

  final List<OnboardingPageData> _pages = [
    OnboardingPageData(
      title: "Welcome to RoomFlex",
      description:
          "The all-in-one property management platform built for landlords, PG/hostel owners, and property managers.",
      icon: Icons.apartment_rounded,
    ),
    OnboardingPageData(
      title: "Digital First, Forever",
      description:
          "Tenants upload agreements, IDs, and payment proofs once. You access everything instantly — no more lost files or WhatsApp chaos.",
      icon: Icons.cloud_done_rounded,
    ),
    OnboardingPageData(
      title: "End Payment Chasing",
      description:
          "Tenants submit rent receipts instantly. Review, approve, or reject with one tap. Automatic records and notifications.",
      icon: Icons.receipt_long_rounded,
    ),
    OnboardingPageData(
      title: "Track Everything That Matters",
      description:
          "Rent, utilities, maintenance requests, complaints, warnings — all in one clean dashboard with real-time alerts.",
      icon: Icons.dashboard_customize_rounded,
    ),
    OnboardingPageData(
      title: "Ready to Take Control?",
      description:
          "Add your properties, invite tenants, and run your business like a pro — in minutes, not hours.",
      icon: Icons.rocket_launch_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    await SharedPrefs.setBool(
      SharedPreferencesKey.hasCompletedOnboarding,
      true,
    );
    if (!mounted) return;
    context.go(SignInScreen.route);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: context.colors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Skip Button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.only(top: 20.h, right: 24.w),
                child: TextButton(
                  onPressed: _completeOnboarding,
                  child: Text(
                    "Skip",
                    style: TextStyle(
                      color: context.colors.textSecondary.withOpacity(0.7),
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

            // Main Content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _pages.length,
                itemBuilder: (_, index) =>
                    OnboardingPage(pageData: _pages[index]),
              ),
            ),

            // Bottom Controls — 100% safe on all screen sizes
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                24.w,
                20.h,
                24.w,
                screenHeight < 700 ? 30.h : 50.h,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Dots Indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        margin: EdgeInsets.symmetric(horizontal: 6.w),
                        width: _currentPage == i ? 32.w : 10.w,
                        height: 10.h,
                        decoration: BoxDecoration(
                          color: _currentPage == i
                              ? context.colors.primaryColor
                              : context.colors.secondary.withOpacity(0.4),
                          borderRadius: 20.borderRadius,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 32.h),

                  // Buttons
                  Row(
                    children: [
                      if (_currentPage > 0)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _pageController.previousPage(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOut,
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: context.colors.textPrimary,
                              side: BorderSide(
                                color: context.colors.primaryColor.withOpacity(
                                  0.5,
                                ),
                                width: 1.5,
                              ),
                              padding: EdgeInsets.symmetric(vertical: 18.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: 16.borderRadius,
                              ),
                            ),
                            child: Text(
                              "Back",
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                      if (_currentPage > 0) SizedBox(width: 16.w),

                      Expanded(
                        flex: _currentPage == 0 ? 2 : 1,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_currentPage == _pages.length - 1) {
                              _completeOnboarding();
                            } else {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 400),
                                curve: Curves.easeInOut,
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: context.colors.primaryColor,
                            foregroundColor: context.colors.textOnPrimary,
                            elevation: 10,
                            shadowColor: context.colors.primaryColor
                                .withOpacity(0.4),
                            padding: EdgeInsets.symmetric(vertical: 20.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: 16.borderRadius,
                            ),
                          ),
                          child: Text(
                            _currentPage == _pages.length - 1
                                ? "Get Started"
                                : "Next",
                            style: TextStyle(
                              fontSize: 17.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Single Page
class OnboardingPage extends StatelessWidget {
  final OnboardingPageData pageData;
  const OnboardingPage({required this.pageData, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.elasticOut,
            builder: (_, value, __) => Transform.scale(
              scale: value,
              child: Container(
                width: 220.w,
                height: 220.h,
                decoration: BoxDecoration(
                  color: context.colors.cardBackground,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: context.colors.primaryColor.withOpacity(0.28),
                      blurRadius: 60,
                      offset: const Offset(0, 20),
                    ),
                  ],
                ),
                child: Icon(
                  pageData.icon,
                  size: 110.sp,
                  color: context.colors.primaryColor,
                ),
              ),
            ),
          ),

          SizedBox(height: 48.h),

          Text(
            pageData.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 30.sp,
              fontWeight: FontWeight.w800,
              color: context.colors.textPrimary,
              height: 1.2,
            ),
          ),

          SizedBox(height: 20.h),

          Text(
            pageData.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17.sp,
              color: context.colors.textSecondary,
              height: 1.55,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingPageData {
  final String title;
  final String description;
  final IconData icon;
  OnboardingPageData({
    required this.title,
    required this.description,
    required this.icon,
  });
}
