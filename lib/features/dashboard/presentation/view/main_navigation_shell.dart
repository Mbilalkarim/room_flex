import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:room_flex/configs/common_widgets/bottom_nav_bar.dart';
import 'package:room_flex/features/dashboard/presentation/view/dashboard_view.dart';
import 'package:room_flex/features/dashboard/presentation/view/tenant_dashboard.dart';
import 'package:room_flex/features/properties/presentation/view/properties_view.dart';
import 'package:room_flex/features/tenant_management/presentation/view/tenant_view.dart';
import 'package:room_flex/features/dashboard/presentation/view/main_payment_screen.dart';
import 'package:room_flex/features/auth/presentation/provider/auth_provider.dart';

/// Main navigation shell with bottom navigation bar
class MainNavigationShell extends StatefulWidget {
  static String route = "/MainNavigationShell";

  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final isTenant = authProvider.isTenant;

        // Tenant gets the original comprehensive dashboard (no bottom nav)
        if (isTenant) {
          return const TenantDashboardScreen();
        }

        // Admin/Manager get the full navigation shell
        // Admin/Manager get the full navigation shell with permission checks
        final user = authProvider.user;
        final permissions = user?.permissions;

        // Define all possible screens and their corresponding permission checks
        // If permissions is null (shouldn't happen for logged in user), default to false for safety
        final canViewProperties = permissions?.propertiesView ?? false;
        final canViewTenants = permissions?.tenantsView ?? false;
        final canViewPayments = permissions?.paymentsView ?? false;

        // Dashboard is always visible if we are here, or check dashboardView
        final canViewDashboard = permissions?.dashboardView ?? true;

        final List<Widget> screens = [];
        final List<BottomNavItem> navItems = [];

        // 1. Dashboard
        if (canViewDashboard) {
          screens.add(const AdminDashboardScreen());
          navItems.add(
            const BottomNavItem(
              icon: Icons.dashboard_outlined,
              activeIcon: Icons.dashboard_rounded,
              label: 'Dashboard',
            ),
          );
        }

        // 2. Properties
        if (canViewProperties) {
          screens.add(const PropertiesScreen());
          navItems.add(
            const BottomNavItem(
              icon: Icons.apartment_outlined,
              activeIcon: Icons.apartment_rounded,
              label: 'Properties',
            ),
          );
        }

        // 3. Tenants
        if (canViewTenants) {
          screens.add(const TenantsScreen());
          navItems.add(
            const BottomNavItem(
              icon: Icons.people_outline_rounded,
              activeIcon: Icons.people_rounded,
              label: 'Tenants',
            ),
          );
        }

        // 4. Payments
        if (canViewPayments) {
          screens.add(const PaymentsScreen());
          navItems.add(
            const BottomNavItem(
              icon: Icons.payment_outlined,
              activeIcon: Icons.payment_rounded,
              label: 'Payments',
              badge: 3, // Example badge
            ),
          );
        }

        return Scaffold(
          body: IndexedStack(index: _currentIndex, children: screens),
          bottomNavigationBar: GlassBottomNavBar(
            currentIndex: _currentIndex,
            items: navItems,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
          ),
          extendBody: true, // Allow content to extend behind bottom nav
        );
      },
    );
  }
}
