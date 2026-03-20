import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/configs/utils/settings_provider.dart';

class OwnerNotificationScreen extends StatefulWidget {
  static String route = "/OwnerNotificationScreen";
  const OwnerNotificationScreen({super.key});

  @override
  State<OwnerNotificationScreen> createState() =>
      _OwnerNotificationScreenState();
}

class _OwnerNotificationScreenState extends State<OwnerNotificationScreen> {
  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: '1',
      title: 'Rent Due Reminder',
      body:
          'Ahmed Khan\'s rent of ${CurrencyUtils.format(15000)} is due in 3 days',
      type: 'payment',
      createdAt: DateTime.now().subtract(Duration(hours: 2)),
      isRead: false,
    ),
    NotificationItem(
      id: '2',
      title: 'New Payment Received',
      body: 'Fatima Bibi paid ${CurrencyUtils.format(12000)} for Room 102',
      type: 'payment',
      createdAt: DateTime.now().subtract(Duration(hours: 5)),
      isRead: false,
    ),
    NotificationItem(
      id: '3',
      title: 'Maintenance Request',
      body: 'Complaint #45: AC not working in Room 205',
      type: 'complaint',
      createdAt: DateTime.now().subtract(Duration(days: 1)),
      isRead: true,
    ),
    NotificationItem(
      id: '4',
      title: 'Tenant Notice Period',
      body: 'Mohammad Ali has given notice. 28 days remaining.',
      type: 'notice',
      createdAt: DateTime.now().subtract(Duration(days: 2)),
      isRead: true,
    ),
    NotificationItem(
      id: '5',
      title: 'Overdue Payment Alert',
      body:
          'Sara Ahmad\'s rent is 5 days overdue. Total due: ${CurrencyUtils.format(18000)}',
      type: 'overdue',
      createdAt: DateTime.now().subtract(Duration(days: 3)),
      isRead: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: context.colors.scaffoldBackground,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 120.h,
            backgroundColor: context.colors.scaffoldBackground,
            surfaceTintColor: context.colors.scaffoldBackground,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_rounded,
                color: context.colors.textPrimary,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              "Notifications",
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: context.colors.textPrimary,
              ),
            ),
            actions: [
              if (unreadCount > 0)
                Padding(
                  padding: EdgeInsets.only(right: 8.w),
                  child: TextButton(
                    onPressed: _markAllRead,
                    child: Text(
                      "Mark all read",
                      style: TextStyle(
                        color: context.colors.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (_notifications.isEmpty)
            SliverFillRemaining(child: _buildEmptyState())
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 40.h),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: _NotificationCard(
                      notification: _notifications[index],
                      onTap: () => _handleTap(_notifications[index]),
                      onDismiss: () => _dismissNotification(index),
                    ),
                  ),
                  childCount: _notifications.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 80.sp,
            color: context.colors.textSecondary.withOpacity(0.3),
          ),
          SizedBox(height: 16.h),
          Text(
            "No Notifications",
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: context.colors.textSecondary,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            "You're all caught up!",
            style: TextStyle(
              fontSize: 14.sp,
              color: context.colors.textSecondary.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  void _markAllRead() {
    setState(() {
      for (var n in _notifications) {
        n.isRead = true;
      }
    });
  }

  void _handleTap(NotificationItem notification) {
    setState(() {
      notification.isRead = true;
    });
    // Navigate to relevant screen based on type
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Opening: ${notification.title}")));
  }

  void _dismissNotification(int index) {
    final removed = _notifications[index];
    setState(() {
      _notifications.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Notification dismissed"),
        action: SnackBarAction(
          label: "Undo",
          onPressed: () {
            setState(() {
              _notifications.insert(index, removed);
            });
          },
        ),
      ),
    );
  }
}

class NotificationItem {
  final String id;
  final String title;
  final String body;
  final String type;
  final DateTime createdAt;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = false,
  });
}

class _NotificationCard extends StatelessWidget {
  final NotificationItem notification;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _NotificationCard({
    required this.notification,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('dd MMM, hh:mm a');

    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismiss(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20.w),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.red),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: notification.isRead
                ? context.colors.cardBackground
                : context.colors.primaryColor.withOpacity(0.03),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: notification.isRead
                  ? context.colors.divider
                  : context.colors.primaryColor.withOpacity(0.2),
              width: notification.isRead ? 1 : 1.5,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: _getTypeColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _getTypeIcon(),
                  color: _getTypeColor(),
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: notification.isRead
                                  ? FontWeight.w600
                                  : FontWeight.bold,
                              color: context.colors.textPrimary,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 10.w,
                            height: 10.w,
                            decoration: BoxDecoration(
                              color: context.colors.primaryColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: context.colors.primaryColor
                                      .withOpacity(0.4),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      notification.body,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: context.colors.textSecondary,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          dateFormatter.format(notification.createdAt),
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: context.colors.textSecondary.withOpacity(
                              0.6,
                            ),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (!notification.isRead)
                          Text(
                            "NEW",
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                              color: context.colors.primaryColor,
                              letterSpacing: 1,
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
      ),
    );
  }

  IconData _getTypeIcon() {
    switch (notification.type) {
      case 'payment':
        return Icons.account_balance_wallet_rounded;
      case 'overdue':
        return Icons.priority_high_rounded;
      case 'complaint':
        return Icons.report_problem_rounded;
      case 'notice':
        return Icons.event_note_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color _getTypeColor() {
    switch (notification.type) {
      case 'payment':
        return Colors.green;
      case 'overdue':
        return Colors.red;
      case 'complaint':
        return Colors.orange;
      case 'notice':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }
}
