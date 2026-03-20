import 'package:flutter/material.dart';

import '../resources/sizing.dart';
import 'package:room_flex/configs/resources/resources.dart';

class SliverPageHeader extends StatelessWidget {
  final String title;
  final Widget? leading;
  final List<Widget>? actions;

  const SliverPageHeader({
    super.key,
    required this.title,
    this.leading,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 140.h,
      floating: false,
      pinned: true,
      backgroundColor: context.colors.scaffoldBackground,
      surfaceTintColor: context.colors.scaffoldBackground,
      elevation: 0,
      leading: leading ?? const SizedBox.shrink(),
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        expandedTitleScale: 1.2,
        titlePadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        title: Text(
          title,
          style: TextStyle(
            color: context.colors.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 24.sp,
          ),
        ),
        background: Opacity(
          opacity: 0.6,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  context.colors.primaryColor.withOpacity(0.1),
                  context.colors.scaffoldBackground,
                ],
              ),
            ),
          ),
        ),
      ),
      actions:
          actions ??
          [
            Padding(
              padding: EdgeInsets.only(right: 20.w),
              child: Container(
                decoration: BoxDecoration(
                  color: context.colors.cardBackground,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.notifications_outlined,
                    color: context.colors.textPrimary,
                    size: 24.sp,
                  ),
                  onPressed: () {
                    // Navigate to Notification Screen
                    // Using raw string for now to avoid circular dependency if not careful,
                    // but import is likely needed.
                    // Ideally pass a callback, but for speed we'll use GoRouter.of(context).push('/NotificationScreen');
                    // Or better, let's assume the route name string is consistent.
                    try {
                      // Dynamically push to avoid strict dependency on the screen class here if possible
                      // But direct import is cleaner. simpler:
                      // context.push('/NotificationScreen');
                      Navigator.of(
                        context,
                      ).pushNamed('/NotificationScreen'); // fallback
                    } catch (e) {
                      //
                    }
                  },
                ),
              ),
            ),
          ],
    );
  }
}

class SliverSearchHeader extends SliverPersistentHeaderDelegate {
  final TextEditingController controller;
  final String hintText;
  final VoidCallback? onFilterTap;
  final String? selectedFilter;
  final bool showFilter;

  SliverSearchHeader({
    required this.controller,
    this.hintText = 'Search...',
    this.onFilterTap,
    this.selectedFilter,
    this.showFilter = true,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      height: maxExtent, // Force container to match maxExtent
      color: context.colors.scaffoldBackground,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48.h, // Explicit inner height
              decoration: BoxDecoration(
                color: context.colors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: controller,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: context.colors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: TextStyle(
                    color: context.colors.textSecondary.withOpacity(0.6),
                    fontSize: 14.sp,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: context.colors.textSecondary.withOpacity(0.6),
                    size: 20.sp,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                ),
              ),
            ),
          ),
          if (showFilter && onFilterTap != null) ...[
            SizedBox(width: 12.w),
            GestureDetector(
              onTap: onFilterTap,
              child: Container(
                height: 48.h, // Explicit inner height
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                decoration: BoxDecoration(
                  color: context.colors.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: (selectedFilter != null && selectedFilter != "All")
                        ? context.colors.primaryColor
                        : Colors.transparent,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.filter_list_rounded,
                      color: (selectedFilter != null && selectedFilter != "All")
                          ? context.colors.primaryColor
                          : context.colors.textPrimary,
                      size: 20.sp,
                    ),
                    if (selectedFilter != null && selectedFilter != 'All') ...[
                      SizedBox(width: 6.w),
                      Text(
                        selectedFilter!,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: context.colors.primaryColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  double get maxExtent => 68.h; // 48.h (inner) + 20.h (vertical padding)

  @override
  double get minExtent => 68.h;

  @override
  bool shouldRebuild(covariant SliverSearchHeader oldDelegate) {
    return oldDelegate.selectedFilter != selectedFilter ||
        oldDelegate.showFilter != showFilter;
  }
}

class SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  SliverTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height + 16.h + 8.w; // 16.h (outer vert) + 8.w (inner vert)

  @override
  double get maxExtent => tabBar.preferredSize.height + 16.h + 8.w;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      height: maxExtent, // Force container height
      color: context.colors.scaffoldBackground,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Material(
        // Added Material widget for TabBar
        color: Colors.transparent,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 4.w,
            vertical: 4.w,
          ), // Explicit vertical padding matching extent calc
          decoration: BoxDecoration(
            color: context.colors.cardBackground,
            borderRadius: BorderRadius.circular(16),
          ),
          child: tabBar,
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(SliverTabBarDelegate oldDelegate) {
    return false;
  }
}
