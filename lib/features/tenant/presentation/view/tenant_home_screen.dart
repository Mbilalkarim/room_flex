import 'package:flutter/material.dart';

import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/configs/utils/settings_provider.dart';
import 'package:room_flex/configs/common_widgets/analytics_card.dart';
import 'package:room_flex/configs/common_widgets/quick_action_card.dart';

class TenantHomeScreen extends StatefulWidget {
  static String route = "/TenantHomeScreen";
  const TenantHomeScreen({super.key});

  @override
  State<TenantHomeScreen> createState() => _TenantHomeScreenState();
}

class _TenantHomeScreenState extends State<TenantHomeScreen> {
  // Dummy data - will be replaced with provider data
  final String tenantName = "Rakuti I.";
  final double totalRent = 15000;
  final double pendingPayments = 0;
  final int activeComplaints = 1;
  final String contractStatus = "Active";
  final DateTime contractEnd = DateTime(2024, 12, 31);

  @override
  Widget build(BuildContext context) {
    final daysUntilExpiry = contractEnd.difference(DateTime.now()).inDays;

    return Scaffold(
      backgroundColor: context.colors.scaffoldBackground,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 120.h,
            floating: false,
            pinned: true,
            backgroundColor: context.colors.scaffoldBackground,
            elevation: 0,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: EdgeInsets.only(left: 20.w, bottom: 16.h),
              title: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Welcome back,",
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: context.colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    tenantName,
                    style: TextStyle(
                      fontSize: 24.sp,
                      color: context.colors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  Icons.notifications_outlined,
                  color: context.colors.textPrimary,
                  size: 24.sp,
                ),
                onPressed: () {
                  // Navigate to notifications
                },
              ),
              SizedBox(width: 8.w),
            ],
          ),

          // Content
          SliverPadding(
            padding: EdgeInsets.all(20.w),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Analytics Section
                Text(
                  "Overview",
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: context.colors.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),

                // Analytics Grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16.h,
                  crossAxisSpacing: 16.w,
                  childAspectRatio: 1.1,
                  children: [
                    AnalyticsCard(
                      title: "Monthly Rent",
                      value: CurrencyUtils.format(totalRent),
                      icon: Icons.home_rounded,
                      color: context.colors.primaryColor,
                      subtitle: "Due on 10th",
                    ),
                    AnalyticsCard(
                      title: "Pending",
                      value: CurrencyUtils.format(pendingPayments),
                      icon: Icons.pending_actions_rounded,
                      color: pendingPayments > 0 ? Colors.orange : Colors.green,
                      subtitle: pendingPayments > 0 ? "Pay now" : "All clear",
                    ),
                    AnalyticsCard(
                      title: "Complaints",
                      value: "$activeComplaints",
                      icon: Icons.report_problem_outlined,
                      color: activeComplaints > 0 ? Colors.red : Colors.green,
                      subtitle: activeComplaints > 0 ? "Active" : "None",
                    ),
                    AnalyticsCard(
                      title: "Contract",
                      value: contractStatus,
                      icon: Icons.description_outlined,
                      color: Colors.blue,
                      subtitle: "$daysUntilExpiry days left",
                    ),
                  ],
                ),

                SizedBox(height: 32.h),

                // Quick Actions
                Text(
                  "Quick Actions",
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: context.colors.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16.h,
                  crossAxisSpacing: 16.w,
                  childAspectRatio: 1.3,
                  children: [
                    QuickActionCard(
                      label: "Pay Rent",
                      icon: Icons.payment_rounded,
                      color: context.colors.primaryColor,
                      onTap: () {
                        // Navigate to payments
                      },
                    ),
                    QuickActionCard(
                      label: "Submit Complaint",
                      icon: Icons.report_outlined,
                      color: Colors.orange,
                      onTap: () {
                        // Navigate to complaints
                      },
                    ),
                    QuickActionCard(
                      label: "View Agreement",
                      icon: Icons.description_rounded,
                      color: Colors.blue,
                      onTap: () {
                        // Navigate to agreements
                      },
                    ),
                    QuickActionCard(
                      label: "Contact Support",
                      icon: Icons.support_agent_rounded,
                      color: Colors.green,
                      onTap: () {
                        // Show support dialog
                      },
                    ),
                  ],
                ),

                SizedBox(height: 32.h),

                // Recent Activity
                Text(
                  "Recent Activity",
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: context.colors.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),

                _buildActivityItem(
                  icon: Icons.check_circle_rounded,
                  color: Colors.green,
                  title: "Payment Approved",
                  subtitle: "December rent payment approved",
                  time: "2 days ago",
                ),
                _buildActivityItem(
                  icon: Icons.report_problem_rounded,
                  color: Colors.orange,
                  title: "Complaint Submitted",
                  subtitle: "AC not working - Under review",
                  time: "5 days ago",
                ),
                _buildActivityItem(
                  icon: Icons.notifications_rounded,
                  color: context.colors.primaryColor,
                  title: "Rent Reminder",
                  subtitle: "January rent due on 10th",
                  time: "1 week ago",
                ),

                SizedBox(height: 100.h), // Bottom nav spacing
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required String time,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.divider),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: context.colors.textPrimary,
                  ),
                ),
                SizedBox(height: 4.h),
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
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
