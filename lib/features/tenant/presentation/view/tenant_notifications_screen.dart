import 'package:flutter/material.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/configs/utils/settings_provider.dart';

enum NotificationType { rent, payment, alert, general }

class TenantNotificationsScreen extends StatefulWidget {
  static String route = "/TenantNotificationsScreen";
  const TenantNotificationsScreen({super.key});

  @override
  State<TenantNotificationsScreen> createState() =>
      _TenantNotificationsScreenState();
}

class _TenantNotificationsScreenState extends State<TenantNotificationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Dummy notifications
  final List<Map<String, dynamic>> notifications = [
    {
      "id": "1",
      "title": "Rent Due Reminder",
      "message":
          "Your January rent of ${CurrencyUtils.format(15000)} is due on 10th Jan. Please pay to avoid late fees.",
      "time": "2 hours ago",
      "type": NotificationType.rent,
      "isRead": false,
    },
    {
      "id": "2",
      "title": "Owner Acknowledgment",
      "message":
          "Mr. Rajesh Kumar has received your maintenance request for AC repair.",
      "time": "5 hours ago",
      "type": NotificationType.alert,
      "isRead": true,
    },
    {
      "id": "3",
      "title": "Payment Approved",
      "message":
          "Your December rent payment of ${CurrencyUtils.format(15000)} has been verified and approved.",
      "time": "1 day ago",
      "type": NotificationType.payment,
      "isRead": true,
    },
    {
      "id": "4",
      "title": "Water Tank Cleaning",
      "message":
          "Scheduled maintenance: Water tank cleaning on Sunday, 15th Jan from 10 AM to 2 PM.",
      "time": "2 days ago",
      "type": NotificationType.general,
      "isRead": true,
    },
    {
      "id": "5",
      "title": "Lease Renewal",
      "message":
          "Your lease expires in 30 days. Please contact the owner regarding renewal terms.",
      "time": "1 week ago",
      "type": NotificationType.alert,
      "isRead": true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildNotificationList(null), // All
                  _buildNotificationList(
                    NotificationType.rent,
                  ), // Rent/Payments
                  _buildNotificationList(
                    NotificationType.general,
                  ), // Updates/General
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: context.colors.cardBackground,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(
                Icons.arrow_back_rounded,
                color: context.colors.textPrimary,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          SizedBox(width: 16.w),
          Text(
            "Notifications",
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w800,
              color: context.colors.textPrimary,
            ),
          ),
          Spacer(),
          TextButton(
            onPressed: () {}, // Mark all read logic
            child: Text(
              "Mark all read",
              style: TextStyle(
                color: context.colors.primaryColor,
                fontWeight: FontWeight.w600,
                fontSize: 13.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: context.colors.primaryColor,
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: context.colors.textSecondary,
        labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.sp),
        tabs: [
          Tab(text: "All"),
          Tab(text: "Payments"),
          Tab(text: "Updates"),
        ],
      ),
    );
  }

  Widget _buildNotificationList(NotificationType? type) {
    // Filter logic:
    // If type is null -> All
    // If type is rent -> rent or payment
    // If type is general -> general or alert

    final filtered = notifications.where((n) {
      if (type == null) return true;
      if (type == NotificationType.rent) {
        return n['type'] == NotificationType.rent ||
            n['type'] == NotificationType.payment;
      }
      return n['type'] == NotificationType.general ||
          n['type'] == NotificationType.alert;
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 64.sp,
              color: Colors.grey.withValues(alpha: 0.3),
            ),
            SizedBox(height: 16.h),
            Text(
              "No notifications",
              style: TextStyle(
                color: context.colors.textSecondary,
                fontSize: 16.sp,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final notification = filtered[index];
        return _buildNotificationItem(notification);
      },
    );
  }

  Widget _buildNotificationItem(Map<String, dynamic> notification) {
    final type = notification['type'] as NotificationType;
    final isRead = notification['isRead'] as bool;

    IconData icon;
    Color color;

    switch (type) {
      case NotificationType.rent:
        icon = Icons.currency_rupee_rounded;
        color = Colors.orange;
        break;
      case NotificationType.payment:
        icon = Icons.check_circle_rounded;
        color = Colors.green;
        break;
      case NotificationType.alert:
        icon = Icons.priority_high_rounded;
        color = Colors.red;
        break;
      case NotificationType.general:
        icon = Icons.info_rounded;
        color = Colors.blue;
        break;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: isRead
            ? context.colors.cardBackground
            : context.colors.primaryColor.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isRead
              ? context.colors.divider
              : context.colors.primaryColor.withValues(alpha: 0.2),
        ),
        boxShadow: [
          if (!isRead)
            BoxShadow(
              color: context.colors.primaryColor.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification['title'],
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: isRead
                              ? FontWeight.w700
                              : FontWeight.w800,
                          color: context.colors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      notification['time'],
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: context.colors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Text(
                  notification['message'],
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: context.colors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
