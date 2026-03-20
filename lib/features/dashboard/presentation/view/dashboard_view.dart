// lib/features/dashboard/presentation/view/admin_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:room_flex/l10n/app_localizations.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/features/dashboard/presentation/provider/announcement_provider.dart';
import 'package:room_flex/configs/resources/design_system.dart';
import 'package:room_flex/features/auth/presentation/provider/auth_provider.dart'
    as auth;
import 'package:room_flex/configs/common_widgets/glass_card.dart';
import 'package:room_flex/configs/common_widgets/chart_widgets.dart';
import 'package:room_flex/features/dashboard/presentation/provider/dashboard_provider.dart';
import 'package:room_flex/features/dashboard/presentation/view/complaint_view.dart';
import 'package:room_flex/features/dashboard/presentation/view/main_payment_screen.dart';
import 'package:room_flex/features/dashboard/presentation/view/owner_profile_screen.dart';
import 'package:room_flex/features/dashboard/presentation/view/owner_notification_screen.dart';
import 'package:room_flex/features/dashboard/presentation/view/community_board_screen.dart';
import 'package:room_flex/features/properties/presentation/view/properties_view.dart';

class AdminDashboardScreen extends StatefulWidget {
  static String route = "/AdminDashboardScreen";
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: DesignSystem.slowAnimation,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));
    _fadeController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminDashboardProvider>().loadDashboardData();
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<auth.AuthProvider>(
      builder: (context, authProvider, _) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;
            final shouldExit = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Exit App'),
                content: const Text('Are you sure you want to exit?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text(
                      'Exit',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            );
            if (shouldExit == true) {
              SystemNavigator.pop();
            }
          },
          child: Scaffold(
            backgroundColor: context.colors.scaffoldBackground,
            body: SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    _buildHeader(authProvider),
                    Expanded(
                      child: Consumer<AdminDashboardProvider>(
                        builder: (context, dashboardProvider, _) {
                          return RefreshIndicator(
                            onRefresh: () =>
                                dashboardProvider.loadDashboardData(),
                            color: context.colors.primaryColor,
                            child: CustomScrollView(
                              physics: const BouncingScrollPhysics(),
                              slivers: [
                                _buildOverviewSection(context),
                                _buildQuickStatsGrid(
                                  context,
                                  dashboardProvider,
                                ),
                                _buildRevenueChart(context, dashboardProvider),
                                _buildOccupancyAndMaintenance(
                                  context,
                                  dashboardProvider,
                                ),
                                _buildRecentActivity(
                                  context,
                                  dashboardProvider,
                                ),
                                SliverToBoxAdapter(
                                  child: SizedBox(height: 100.h),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(auth.AuthProvider authProvider) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const OwnerProfileScreen(),
                ),
              );
            },
            child: Container(
              width: 52.w,
              height: 52.w,
              decoration: BoxDecoration(
                gradient: context.colors.primaryGradient,
                borderRadius: BorderRadius.circular(DesignSystem.radiusMd),
                boxShadow: [DesignSystem.shadowMd(context.colors.primaryColor)],
              ),
              child: Center(
                child: Text(
                  authProvider.user?.name?.substring(0, 1).toUpperCase() ?? 'U',
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: DesignSystem.fontExtraBold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Welcome back,",
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: context.colors.textSecondary.withOpacity(0.8),
                    fontWeight: DesignSystem.fontMedium,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  authProvider.user?.name ?? 'User',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: DesignSystem.fontExtraBold,
                    color: context.colors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: context.colors.cardBackground,
              borderRadius: BorderRadius.circular(DesignSystem.radiusMd),
              boxShadow: [DesignSystem.shadowSm(Colors.black)],
            ),
            child: Stack(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.notifications_outlined,
                    color: context.colors.textPrimary,
                    size: DesignSystem.iconMd,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OwnerNotificationScreen(),
                      ),
                    );
                  },
                ),
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: context.colors.error,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: context.colors.error.withOpacity(0.5),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewSection(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Overview",
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: DesignSystem.fontBold,
                color: context.colors.textPrimary,
              ),
            ),
            SizedBox(height: DesignSystem.spaceMd),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStatsGrid(
    BuildContext context,
    AdminDashboardProvider provider,
  ) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      sliver: SliverToBoxAdapter(
        child: Column(
          children: [
            Row(
              children: [
                // Large card - Total Properties
                Expanded(
                  flex: 3,
                  child: GestureDetector(
                    onTap: () => context.push(PropertiesScreen.route),
                    child: Container(
                      height: 160.h,
                      padding: EdgeInsets.all(DesignSystem.spaceMd),
                      decoration: BoxDecoration(
                        gradient: context.colors.primaryGradient,
                        borderRadius: BorderRadius.circular(
                          DesignSystem.radiusLg,
                        ),
                        boxShadow: [
                          DesignSystem.shadowLg(context.colors.primaryColor),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: EdgeInsets.all(10.w),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(
                                DesignSystem.radiusMd,
                              ),
                            ),
                            child: Icon(
                              Icons.apartment_rounded,
                              color: Colors.white,
                              size: DesignSystem.iconLg,
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${provider.totalProperties}",
                                style: TextStyle(
                                  fontSize: 32.sp,
                                  fontWeight: DesignSystem.fontBlack,
                                  color: Colors.white,
                                  height: 1,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                "Total Properties",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: DesignSystem.fontMedium,
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ),
                              Text(
                                "Tenants: ${provider.overdueData['tenants']}",
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  fontWeight: DesignSystem.fontMedium,
                                  color: Colors.white.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: DesignSystem.spaceMd),
                // Right column with 2 smaller cards
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      // Rent Collected
                      GestureDetector(
                        onTap: () => context.push(PaymentsScreen.route),
                        child: Container(
                          height: 72.h,
                          padding: EdgeInsets.all(DesignSystem.spaceSm),
                          decoration: BoxDecoration(
                            color: context.colors.cardBackground,
                            borderRadius: BorderRadius.circular(
                              DesignSystem.radiusMd,
                            ),
                            boxShadow: [DesignSystem.shadowSm(Colors.black)],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(8.w),
                                decoration: BoxDecoration(
                                  color: context.colors.success.withOpacity(
                                    0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    DesignSystem.radiusSm,
                                  ),
                                ),
                                child: Icon(
                                  Icons.check_circle_rounded,
                                  color: context.colors.success,
                                  size: DesignSystem.iconSm,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Rent Collected",
                                      style: TextStyle(
                                        fontSize: 10.sp,
                                        color: context.colors.textSecondary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      "90% Collected",
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: DesignSystem.fontBold,
                                        color: context.colors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: DesignSystem.spaceMd),
                      // Maintenance Requests
                      GestureDetector(
                        onTap: () => context.push(ComplaintsScreen.route),
                        child: Container(
                          height: 72.h,
                          padding: EdgeInsets.all(DesignSystem.spaceSm),
                          decoration: BoxDecoration(
                            color: context.colors.cardBackground,
                            borderRadius: BorderRadius.circular(
                              DesignSystem.radiusMd,
                            ),
                            boxShadow: [DesignSystem.shadowSm(Colors.black)],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(8.w),
                                decoration: BoxDecoration(
                                  color: context.colors.accentBlue.withOpacity(
                                    0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    DesignSystem.radiusSm,
                                  ),
                                ),
                                child: Icon(
                                  Icons.build_rounded,
                                  color: context.colors.accentBlue,
                                  size: DesignSystem.iconSm,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Maintenance Requests",
                                      style: TextStyle(
                                        fontSize: 10.sp,
                                        color: context.colors.textSecondary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      "5 Pending",
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: DesignSystem.fontBold,
                                        color: context.colors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: DesignSystem.spaceMd),
            // Community Board
            Consumer<AnnouncementProvider>(
              builder: (context, announcementProvider, _) {
                final newPostsCount = announcementProvider.announcements.length;
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const CommunityBoardScreen(isOwnerView: true),
                      ),
                    );
                  },
                  child: Container(
                    height: 72.h,
                    padding: EdgeInsets.all(DesignSystem.spaceSm),
                    decoration: BoxDecoration(
                      color: context.colors.cardBackground,
                      borderRadius: BorderRadius.circular(
                        DesignSystem.radiusMd,
                      ),
                      boxShadow: [DesignSystem.shadowSm(Colors.black)],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(
                            color: Colors.purple.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(
                              DesignSystem.radiusSm,
                            ),
                          ),
                          child: Icon(
                            Icons.campaign_rounded,
                            color: Colors.purple,
                            size: DesignSystem.iconSm,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.communityBoard,
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: context.colors.textSecondary,
                                ),
                              ),
                              Text(
                                AppLocalizations.of(
                                  context,
                                )!.posts(newPostsCount),
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: DesignSystem.fontBold,
                                  color: context.colors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueChart(
    BuildContext context,
    AdminDashboardProvider provider,
  ) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 0),
      sliver: SliverToBoxAdapter(
        child: GlassCard(
          padding: EdgeInsets.all(DesignSystem.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Monthly Revenue",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: DesignSystem.fontBold,
                          color: context.colors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        provider.revenueData['amount'] ?? "0",
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: DesignSystem.fontBlack,
                          color: context.colors.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  if (provider.revenueData['change'] != "")
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(
                          DesignSystem.radiusFull,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.arrow_upward_rounded,
                            color: context.colors.success,
                            size: 14.sp,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            provider.revenueData['change'],
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: DesignSystem.fontBold,
                              color: context.colors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              SizedBox(height: DesignSystem.spaceLg),
              SimpleLineChart(
                data: const [
                  3.2,
                  4.5,
                  3.8,
                  5.2,
                  4.8,
                  6.5,
                  5.9,
                  7.2,
                  6.5,
                  7.8,
                  8.5,
                  9.5,
                ],
                labels: const [
                  'J',
                  'F',
                  'M',
                  'A',
                  'M',
                  'J',
                  'J',
                  'A',
                  'S',
                  'O',
                  'N',
                  'D',
                ],
                color: context.colors.primaryColor,
                height: 180,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOccupancyAndMaintenance(
    BuildContext context,
    AdminDashboardProvider provider,
  ) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 0),
      sliver: SliverToBoxAdapter(
        child: Row(
          children: [
            // Occupancy Rate
            Expanded(
              child: GlassCard(
                padding: EdgeInsets.all(DesignSystem.spaceMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Occupancy Rate",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: DesignSystem.fontSemiBold,
                        color: context.colors.textPrimary,
                      ),
                    ),
                    SizedBox(height: DesignSystem.spaceMd),
                    Center(
                      child: DonutChart(
                        percentage: provider.occupancyRate,
                        color: context.colors.primaryColor,
                        size: 100,
                        strokeWidth: 10,
                        center: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "${provider.occupancyRate.toInt()}%",
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: DesignSystem.fontBlack,
                                color: context.colors.textPrimary,
                              ),
                            ),
                            Text(
                              "Occupancy",
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: context.colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: DesignSystem.spaceMd),
            // Maintenance Status
            Expanded(
              child: GlassCard(
                padding: EdgeInsets.all(DesignSystem.spaceMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Maintenance",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: DesignSystem.fontSemiBold,
                        color: context.colors.textPrimary,
                      ),
                    ),
                    SizedBox(height: DesignSystem.spaceMd),
                    _buildMaintenanceItem(
                      context,
                      "Scheduled",
                      "12",
                      context.colors.accentBlue,
                    ),
                    SizedBox(height: 8.h),
                    _buildMaintenanceItem(
                      context,
                      "In Progress",
                      "8",
                      context.colors.warning,
                    ),
                    SizedBox(height: 8.h),
                    _buildMaintenanceItem(
                      context,
                      "Completed",
                      "45",
                      context.colors.success,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaintenanceItem(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: context.colors.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: DesignSystem.fontBold,
            color: context.colors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentActivity(
    BuildContext context,
    AdminDashboardProvider provider,
  ) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 0),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Recent Activity",
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: DesignSystem.fontBold,
                color: context.colors.textPrimary,
              ),
            ),
            SizedBox(height: DesignSystem.spaceMd),
            if (provider.recentActivities.isEmpty && !provider.isLoading)
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.h),
                  child: Text(
                    "No recent activities",
                    style: TextStyle(color: context.colors.textSecondary),
                  ),
                ),
              ),
            ...provider.recentActivities.take(10).map((activity) {
              return _ActivityTile(
                icon: _getActivityIcon(activity.event),
                title: activity.title,
                subtitle: activity.description,
                time: activity.formattedTime,
                color: _getActivityColor(context, activity.event),
              );
            }),
          ],
        ),
      ),
    );
  }

  IconData _getActivityIcon(String type) {
    switch (type.toLowerCase()) {
      case 'tenant':
        return Icons.person_add_rounded;
      case 'payment':
        return Icons.payment_rounded;
      case 'complaint':
        return Icons.report_problem_rounded;
      case 'maintenance':
        return Icons.build_rounded;
      default:
        return Icons.info_outline_rounded;
    }
  }

  Color _getActivityColor(BuildContext context, String type) {
    switch (type.toLowerCase()) {
      case 'tenant':
        return context.colors.success;
      case 'payment':
        return context.colors.accentBlue;
      case 'complaint':
        return context.colors.error;
      case 'maintenance':
        return context.colors.warning;
      default:
        return context.colors.primaryColor;
    }
  }
}

class _ActivityTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String time;
  final Color color;

  const _ActivityTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(DesignSystem.spaceMd),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(DesignSystem.radiusMd),
        boxShadow: [DesignSystem.shadowSm(Colors.black)],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(DesignSystem.radiusSm),
            ),
            child: Icon(icon, color: color, size: DesignSystem.iconSm),
          ),
          SizedBox(width: DesignSystem.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: DesignSystem.fontSemiBold,
                    color: context.colors.textPrimary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(
              fontSize: 11.sp,
              color: context.colors.textSecondary.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}
