// lib/features/activity/presentation/view/activity_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/features/auth/presentation/provider/auth_provider.dart';
import 'package:room_flex/configs/utils/settings_provider.dart';

class ActivityScreen extends StatefulWidget {
  static String route = "/ActivityScreen";
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;

  String _selectedFilter = 'All';
  final List<String> _filters = [
    'All',
    'Tenants',
    'Payments',
    'Maintenance',
    'Complaints',
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _slideAnimations = List.generate(
      10,
      (index) =>
          Tween<Offset>(begin: const Offset(0.3, 0), end: Offset.zero).animate(
            CurvedAnimation(
              parent: _animationController,
              curve: Interval(index * 0.1, 1.0, curve: Curves.easeOutCubic),
            ),
          ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return Scaffold(
          backgroundColor: context.colors.scaffoldBackground,
          appBar: _buildAppBar(),
          body: Column(
            children: [
              // Filter Chips
              _buildFilterChips(),

              // Activity List
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _handleRefresh,
                  color: context.colors.primaryColor,
                  child: ListView.builder(
                    padding: EdgeInsets.all(20.w),
                    physics: const BouncingScrollPhysics(),
                    itemCount: _getActivities().length,
                    itemBuilder: (context, index) {
                      final activity = _getActivities()[index];
                      return SlideTransition(
                        position:
                            _slideAnimations[index % _slideAnimations.length],
                        child: FadeTransition(
                          opacity: _animationController,
                          child: _ActivityCard(
                            activity: activity,
                            authProvider: authProvider,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: context.colors.scaffoldBackground,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: context.colors.textPrimary),
        onPressed: () => context.pop(),
      ),
      title: Text(
        'Recent Activity',
        style: TextStyle(
          color: context.colors.textPrimary,
          fontSize: 20.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(
            Icons.filter_list_rounded,
            color: context.colors.textPrimary,
          ),
          onPressed: _showFilterDialog,
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    return Container(
      height: 50.h,
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter;

          return Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: FilterChip(
              selected: isSelected,
              label: Text(filter),
              labelStyle: TextStyle(
                color: isSelected
                    ? context.colors.textPrimary
                    : context.colors.textSecondary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                fontSize: 13.sp,
              ),
              backgroundColor: context.colors.cardBackground,
              selectedColor: context.colors.primaryColor.withOpacity(0.2),
              checkmarkColor: context.colors.primaryColor,
              side: BorderSide(
                color: isSelected
                    ? context.colors.primaryColor
                    : context.colors.divider,
                width: 1.5,
              ),
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = filter;
                  _animationController.reset();
                  _animationController.forward();
                });
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleRefresh() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {});
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Filter Activities',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _filters.map((filter) {
            return RadioListTile<String>(
              value: filter,
              groupValue: _selectedFilter,
              title: Text(filter),
              activeColor: context.colors.primaryColor,
              onChanged: (value) {
                setState(() => _selectedFilter = value!);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  List<ActivityData> _getActivities() {
    // TODO: Replace with actual data
    return List.generate(20, (index) {
      final types = ['tenant', 'payment', 'complaint', 'maintenance', 'task'];
      final type = types[index % types.length];

      return ActivityData(
        id: 'act_$index',
        type: type,
        title: _getTitle(type, index),
        description: _getDescription(type, index),
        time: _getTime(index),
        icon: _getIcon(type),
        color: _getColor(type),
      );
    }).where((activity) {
      if (_selectedFilter == 'All') return true;
      return activity.type == _selectedFilter.toLowerCase();
    }).toList();
  }

  String _getTitle(String type, int index) {
    switch (type) {
      case 'tenant':
        return 'New tenant added';
      case 'payment':
        return 'Payment received';
      case 'complaint':
        return 'Complaint filed';
      case 'maintenance':
        return 'Maintenance scheduled';
      case 'task':
        return 'Task completed';
      default:
        return 'Activity';
    }
  }

  String _getDescription(String type, int index) {
    switch (type) {
      case 'tenant':
        return 'John Doe - Room ${100 + index}';
      case 'payment':
        return '${CurrencyUtils.format(15000 + (index * 100).toDouble())} from Room ${200 + index}';
      case 'complaint':
        return 'Water leakage - Room ${300 + index}';
      case 'maintenance':
        return 'AC repair - Room ${400 + index}';
      case 'task':
        return 'Painting - Room ${500 + index}';
      default:
        return 'Activity description';
    }
  }

  String _getTime(int index) {
    if (index < 1) return 'Just now';
    if (index < 5) return '${index}h ago';
    if (index < 10) return '${index}h ago';
    return '${index}h ago';
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'tenant':
        return Icons.person_add_rounded;
      case 'payment':
        return Icons.payment_rounded;
      case 'complaint':
        return Icons.report_problem_rounded;
      case 'maintenance':
        return Icons.build_rounded;
      case 'task':
        return Icons.check_circle_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  Color _getColor(String type) {
    switch (type) {
      case 'tenant':
        return Colors.green;
      case 'payment':
        return Colors.blue;
      case 'complaint':
        return Colors.red;
      case 'maintenance':
        return Colors.orange;
      case 'task':
        return Colors.green;
      default:
        return context.colors.primaryColor;
    }
  }
}

class ActivityData {
  final String id;
  final String type;
  final String title;
  final String description;
  final String time;
  final IconData icon;
  final Color color;

  ActivityData({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.time,
    required this.icon,
    required this.color,
  });
}

class _ActivityCard extends StatelessWidget {
  final ActivityData activity;
  final AuthProvider authProvider;

  const _ActivityCard({required this.activity, required this.authProvider});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Navigate to detail
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: context.colors.cardBackground,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: activity.color.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: activity.color.withOpacity(0.15),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Icon
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: activity.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    activity.icon,
                    color: activity.color,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 16.w),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity.title,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: context.colors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        activity.description,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: context.colors.textSecondary.withOpacity(0.7),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Time
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      activity.time,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: context.colors.textSecondary.withOpacity(0.6),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: activity.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        activity.type.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w800,
                          color: activity.color,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
