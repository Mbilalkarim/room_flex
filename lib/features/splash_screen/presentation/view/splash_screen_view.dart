import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../configs/resources/resources.dart';
import '../../../../configs/resources/sizing.dart';
import '../../../auth/presentation/view/sign_in_screen.dart';

import 'package:room_flex/configs/networking/api_response.dart';
import 'package:room_flex/features/auth/presentation/provider/auth_provider.dart';
import 'package:room_flex/features/dashboard/presentation/view/main_navigation_shell.dart';
import 'package:room_flex/features/dashboard/presentation/view/tenant_dashboard.dart';
import '../provider/splash_screen_provider.dart';

class SplashScreen extends StatelessWidget {
  static String route = "/splash";
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Trigger initialization once
    final splashProvider = Provider.of<SplashProvider>(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await splashProvider.initialize();

      if (!context.mounted) return;

      // Smart navigation based on token presence
      if (splashProvider.isAuthenticated) {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);

        // Attempt to restore session
        final result = await authProvider.getProfile();

        if (!context.mounted) return;

        if (result.status == Status.success && authProvider.user != null) {
          // Valid session -> Go to dashboard
          if (authProvider.isTenant) {
            context.go(TenantDashboardScreen.route);
          } else {
            context.go(MainNavigationShell.route);
          }
        } else {
          // Invalid/Expired token -> Go to login
          context.go(SignInScreen.route);
        }
      } else {
        // No token -> Go to login (or onboarding if implemented)
        context.go(SignInScreen.route);
      }
    });

    return const _SplashScreenBody();
  }
}

// Pure visual body — no logic, no setState, just beauty
class _SplashScreenBody extends StatefulWidget {
  const _SplashScreenBody();

  @override
  State<_SplashScreenBody> createState() => _SplashScreenBodyState();
}

class _SplashScreenBodyState extends State<_SplashScreenBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 2400),
      vsync: this,
    )..forward();

    _fade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _scale = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
      ),
    );

    _pulse = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 1.0, curve: Curves.easeInOut),
      ),
    );

    // Infinite smooth pulse
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _controller.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.scaffoldBackground,
      body: Stack(
        children: [
          // Subtle background circles
          Positioned(
            top: -140.h,
            left: -140.w,
            child: _buildExpandingCircle(
              420.sp,
              context.colors.secondary.withOpacity(0.14),
            ),
          ),
          Positioned(
            bottom: -160.h,
            right: -100.w,
            child: _buildExpandingCircle(
              460.sp,
              context.colors.primaryColor.withOpacity(0.11),
            ),
          ),

          // Main animated content
          Center(
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Pulsing luxury logo
                    SizedBox(
                      width: 156.w,
                      height: 156.h,
                      child: AnimatedBuilder(
                        animation: _pulse,
                        builder: (_, __) => Transform.scale(
                          scale: _pulse.value,
                          alignment: Alignment.center,
                          child: Container(
                            decoration: BoxDecoration(
                              color: context.colors.cardBackground,
                              borderRadius: 38.borderRadius,
                              boxShadow: [
                                BoxShadow(
                                  color: context.colors.primaryColor
                                      .withOpacity(0.38),
                                  blurRadius: 70,
                                  offset: const Offset(0, 25),
                                ),
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.12),
                                  blurRadius: 40,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Icon(
                                Icons.home_rounded,
                                size: 88.sp,
                                color: context.colors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 56.h),

                    // App name
                    Text(
                      'RoomFlex',
                      style: TextStyle(
                        fontSize: 62.sp,
                        fontWeight: FontWeight.w800,
                        color: context.colors.textPrimary,
                        letterSpacing: -1.2,
                      ),
                    ),

                    SizedBox(height: 14.h),

                    // Tagline
                    Text(
                      'Your Property, Simplified',
                      style: TextStyle(
                        fontSize: 19.sp,
                        color: context.colors.textSecondary,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.4,
                      ),
                    ),

                    SizedBox(height: 90.h),

                    // Animated loading dots
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        return AnimatedBuilder(
                          animation: _controller,
                          builder: (_, __) {
                            final delayedValue =
                                ((_controller.value + index * 0.2) % 1.0);
                            final opacity = delayedValue > 0.5
                                ? (1.9 - delayedValue * 2)
                                : (delayedValue * 2);
                            return Container(
                              margin: EdgeInsets.symmetric(horizontal: 7.w),
                              width: 11.h,
                              height: 11.h,
                              decoration: BoxDecoration(
                                color: context.colors.primaryColor.withOpacity(
                                  opacity.clamp(0.0, 1.0),
                                ),
                                shape: BoxShape.circle,
                              ),
                            );
                          },
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Version
          Positioned(
            bottom: 50.h,
            left: 0,
            right: 0,
            child: Text(
              'Version 1.0.0',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.colors.textSecondary.withOpacity(0.7),
                fontSize: 14.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandingCircle(double size, Color color) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 2600),
      curve: Curves.easeOutCubic,
      builder: (_, value, __) {
        return Container(
          width: size * value,
          height: size * value,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        );
      },
    );
  }
}
