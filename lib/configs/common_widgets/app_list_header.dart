import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/features/dashboard/presentation/view/notification_screen.dart';

class AppListHeader extends StatelessWidget {
  final String title;
  final bool showSearch;
  final String? searchHint;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onNotificationTap;
  final List<Widget>? additionalActions;

  const AppListHeader({
    super.key,
    required this.title,
    this.showSearch = true,
    this.searchHint = "Search...",
    this.onSearchChanged,
    this.onNotificationTap,
    this.additionalActions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.colors.scaffoldBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 12.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.bold,
                    color: context.colors.textPrimary,
                  ),
                ),
                Row(
                  children: [
                    if (additionalActions != null) ...additionalActions!,
                    IconButton(
                      icon: Icon(
                        Icons.notifications_outlined,
                        color: context.colors.textPrimary,
                        size: 24.sp,
                      ),
                      onPressed:
                          onNotificationTap ??
                          () {
                            context.push(NotificationScreen.route);
                          },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Search Bar
          if (showSearch)
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
              child: Container(
                decoration: BoxDecoration(
                  color: context.colors.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: context.colors.divider),
                ),
                child: TextField(
                  onChanged: onSearchChanged,
                  decoration: InputDecoration(
                    hintText: searchHint,
                    hintStyle: TextStyle(
                      color: context.colors.textSecondary,
                      fontSize: 14.sp,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: context.colors.textSecondary,
                      size: 22.sp,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
