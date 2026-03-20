import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:room_flex/features/auth/presentation/view/forgot_password_screen.dart';
import 'package:room_flex/features/auth/presentation/view/otp_screeen.dart';
import 'package:room_flex/features/auth/presentation/view/reset_password_screen.dart';
import 'package:room_flex/features/auth/presentation/view/sign_in_screen.dart';
import 'package:room_flex/features/onboarding_screen/presentation/view/onboarding_screen_view.dart';
import 'package:room_flex/features/dashboard/presentation/view/complaint_view.dart';
import 'package:room_flex/features/dashboard/presentation/view/main_payment_screen.dart';
import 'package:room_flex/features/dashboard/presentation/view/activity_screen.dart';
import 'package:room_flex/features/dashboard/presentation/view/dashboard_view.dart';
import 'package:room_flex/features/dashboard/presentation/view/main_navigation_shell.dart';
import 'package:room_flex/features/dashboard/presentation/view/checkout_wizard_screen.dart';
import 'package:room_flex/features/properties/presentation/view/add_property_view.dart';
import 'package:room_flex/features/properties/presentation/view/properties_view.dart';
import 'package:room_flex/features/properties/data/models/properties_models.dart';
import 'package:room_flex/features/properties/presentation/view/property_detail_view.dart';
import 'package:room_flex/features/properties/presentation/view/tenant_property_list.dart';
import 'package:room_flex/features/tenant_management/presentation/view/add_tenant.dart';
import 'package:room_flex/features/tenant_management/presentation/view/tenant_view.dart';
import 'package:room_flex/features/tenant_management/data/models/tenant_management_models.dart';
import 'package:room_flex/features/splash_screen/presentation/view/splash_screen_view.dart';
import 'package:room_flex/features/dashboard/presentation/view/tenant_complaint.dart';
import 'package:room_flex/features/dashboard/presentation/view/tenant_dashboard.dart';
import 'package:room_flex/features/dashboard/presentation/view/tenant_payment_history.dart';
import 'package:room_flex/features/dashboard/presentation/view/tenant_property_detail.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> authShellNavigatorKey =
    GlobalKey<NavigatorState>();

BuildContext getContext() => navigatorKey.currentContext!;

abstract class AppRoutes {
  static final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: SplashScreen.route,
    // initialLocation: TenantPropertyListScreen.route,
    routes: [
      GoRoute(
        path: SplashScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: SplashScreen());
        },
      ),
      // ✅ PRIMARY POST-LOGIN ROUTE: Admin/Manager shell with bottom nav
      GoRoute(
        path: MainNavigationShell.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: MainNavigationShell());
        },
      ),
      // ✅ Tenant checkout/offboarding flow
      GoRoute(
        path: CheckoutWizardScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final data = state.extra as Map<String, dynamic>?;
          return NoTransitionPage(
            child: CheckoutWizardScreen(tenant: data?['tenant'] as Tenant),
          );
        },
      ),
      GoRoute(
        path: TenantPropertyDetailsScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final data = state.extra as Map<String, dynamic>?;
          return NoTransitionPage(
            child: TenantPropertyDetailsScreen(
              property: data?['property'] as TenantProperty,
            ),
          );
        },
      ),
      GoRoute(
        path: SignInScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: SignInScreen());
        },
      ),
      GoRoute(
        path: TenantPaymentsHistoryScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return NoTransitionPage(child: TenantPaymentsHistoryScreen());
        },
      ),
      GoRoute(
        path: TenantComplaintsScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: TenantComplaintsScreen());
        },
      ),
      GoRoute(
        path: TenantsScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: TenantsScreen());
        },
      ),
      GoRoute(
        path: TenantPropertyListScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: TenantPropertyListScreen());
        },
      ),
      GoRoute(
        path: AddPropertyScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: AddPropertyScreen());
        },
      ),
      GoRoute(
        path: AddTenantScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: AddTenantScreen());
        },
      ),
      GoRoute(
        path: TenantDashboardScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: TenantDashboardScreen());
        },
      ),
      GoRoute(
        path: PropertiesScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: PropertiesScreen());
        },
      ),
      GoRoute(
        path: ComplaintsScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: ComplaintsScreen());
        },
      ),
      GoRoute(
        path: PaymentsScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: PaymentsScreen());
        },
      ),
      GoRoute(
        path: ForgotPasswordEmailScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: ForgotPasswordEmailScreen());
        },
      ),
      GoRoute(
        path: ActivityScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: ActivityScreen());
        },
      ),
      GoRoute(
        path: ForgotPasswordOtpScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: ForgotPasswordOtpScreen());
        },
      ),
      GoRoute(
        path: ResetPasswordScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: ResetPasswordScreen());
        },
      ),

      GoRoute(
        path: OnboardingScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: OnboardingScreen());
        },
      ),
      GoRoute(
        path: AdminDashboardScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          return const NoTransitionPage(child: AdminDashboardScreen());
        },
      ),
      GoRoute(
        path: PropertyDetailScreen.route,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final data = state.extra as Map<String, dynamic>?;
          return NoTransitionPage(
            child: PropertyDetailScreen(
              property: data?['property'] as Property,
            ),
          );
        },
      ),

      // GoRoute(
      //   path: ProductDetailScreen.route,
      //   pageBuilder: (BuildContext context, GoRouterState state) {
      //     final data = state.extra as Map<String, dynamic>?;
      //     return NoTransitionPage(
      //       child: ProductDetailScreen(
      //         product: data?['product'] as ProductModel,
      //       ),
      //     );
      //   },
      // ),
    ],
  );
}
