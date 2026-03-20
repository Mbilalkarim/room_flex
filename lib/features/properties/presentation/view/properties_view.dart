import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For HapticFeedback
import 'package:provider/provider.dart';
import 'package:room_flex/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:room_flex/features/properties/presentation/view/add_property_view.dart';
import 'package:room_flex/features/properties/presentation/view/property_detail_view.dart';
import 'package:room_flex/features/properties/data/models/properties_models.dart';
import '../provider/property_provider.dart';

import '../../../../configs/resources/resources.dart';
import '../../../../configs/resources/sizing.dart';
import '../../../../configs/utils/currency_utils.dart';
import '../../../auth/presentation/provider/auth_provider.dart';
import '../../../dashboard/presentation/view/owner_notification_screen.dart';

// Extended model for UI purposes (mocking missing backend fields)
class PropertyViewModel {
  final Property property;
  final int totalUnits;
  final int occupiedUnits;
  final double monthlyRevenue;
  final String status;

  PropertyViewModel({
    required this.property,
    required this.totalUnits,
    required this.occupiedUnits,
    required this.monthlyRevenue,
    required this.status,
  });
}

class PropertiesScreen extends StatefulWidget {
  static String route = "/PropertiesScreen";
  const PropertiesScreen({super.key});

  @override
  State<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends State<PropertiesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _selectedFilter = 'All';
  String _searchQuery = "";
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.offset > 50 && !_isScrolled) {
        setState(() => _isScrolled = true);
      } else if (_scrollController.offset <= 50 && _isScrolled) {
        setState(() => _isScrolled = false);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, PropertyProvider>(
      builder: (context, authProvider, propertyProvider, _) {
        final permissions = authProvider.permissions;

        // Filter properties
        final filteredList = propertyProvider.properties.where((p) {
          final matchesFilter =
              _selectedFilter == 'All' || p.category == _selectedFilter;
          final matchesSearch =
              _searchQuery.isEmpty ||
              p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              (p.address?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
                  false);
          return matchesFilter && matchesSearch;
        }).toList();

        final properties = filteredList.map((p) {
          // Mapping Property to PropertyViewModel
          // In real app, stats would come from backend
          return PropertyViewModel(
            property: p,
            totalUnits: p.floors.fold(
              0,
              (sum, f) => sum + f.rooms.length,
            ), // Approximate logic
            occupiedUnits: propertyProvider.getoccupiedUnitsCount(p.id),
            monthlyRevenue: 0, // Mock
            status: 'Active',
          );
        }).toList();

        return Scaffold(
          backgroundColor: context.colors.scaffoldBackground,
          body: RefreshIndicator(
            onRefresh: () async {
              // Simulate refresh delay
              await Future.delayed(Duration(seconds: 1));
              setState(() {});
            },
            child: CustomScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  pinned: true,
                  floating: true,
                  backgroundColor: context.colors.scaffoldBackground,
                  surfaceTintColor: context.colors.scaffoldBackground,
                  expandedHeight: 140.h,
                  title: Text(
                    AppLocalizations.of(context)!.properties,
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      color: context.colors.textPrimary,
                    ),
                  ),
                  actions: [
                    IconButton(
                      icon: Icon(
                        Icons.filter_list_rounded,
                        color: context.colors.primaryColor,
                        size: 24.sp,
                      ),
                      onPressed: _showFilterSheet,
                    ),
                    if (permissions?.propertiesAdd ?? false)
                      IconButton(
                        icon: Icon(
                          Icons.add_circle_outline_rounded,
                          color: context.colors.primaryColor,
                          size: 24.sp,
                        ),
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          context.push(AddPropertyScreen.route);
                        },
                      ),
                    IconButton(
                      icon: Icon(
                        Icons.notifications_outlined,
                        color: context.colors.textPrimary,
                        size: 24.sp,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const OwnerNotificationScreen(),
                          ),
                        );
                      },
                    ),
                    SizedBox(width: 8.w),
                  ],
                  bottom: PreferredSize(
                    preferredSize: Size.fromHeight(72.h),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.colors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: context.colors.divider),
                        ),
                        child: TextField(
                          onChanged: (val) =>
                              setState(() => _searchQuery = val),
                          decoration: InputDecoration(
                            hintText: "Search name, location...",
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
                  ),
                ),
                if (properties.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.apartment_outlined,
                            size: 80.sp,
                            color: context.colors.textSecondary.withValues(
                              alpha: 0.3,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            "No properties found",
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: context.colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 100.h),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        return _PropertyCard(
                          viewModel: properties[index],
                          authProvider: authProvider,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PropertyDetailScreen(
                                  property: properties[index].property,
                                ),
                              ),
                            );
                          },
                        );
                      }, childCount: properties.length),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _FilterSheet(
        selectedFilter: _selectedFilter,
        onSelect: (val) {
          setState(() => _selectedFilter = val);
          Navigator.pop(context);
        },
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// UI COMPONENTS
// -----------------------------------------------------------------------------

class _PropertyCard extends StatelessWidget {
  final PropertyViewModel viewModel;
  final AuthProvider authProvider;
  final VoidCallback onTap;

  const _PropertyCard({
    required this.viewModel,
    required this.authProvider,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final permissions = authProvider.permissions;
    final property = viewModel.property;

    return Container(
      margin: EdgeInsets.only(bottom: 24.h),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Image Header Section
              Stack(
                children: [
                  // Image
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    child: property.images.isNotEmpty
                        ? Image.network(
                            property.images.first,
                            height: 180.h,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                _buildImagePlaceholder(context, 180.h),
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                height: 180.h,
                                width: double.infinity,
                                color: context.colors.cardBackground,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: context.colors.primaryColor
                                        .withValues(alpha: 0.3),
                                  ),
                                ),
                              );
                            },
                          )
                        : _buildImagePlaceholder(context, 180.h),
                  ),

                  // Gradient Overlay for Text Readability
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withValues(alpha: 0.0),
                            Colors.black.withValues(alpha: 0.7),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),

                  // Status Chip (Glassmorphism)
                  Positioned(
                    top: 16.h,
                    right: 16.w,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 8.w,
                                height: 8.w,
                                decoration: BoxDecoration(
                                  color: _getStatusColor(viewModel.status),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: _getStatusColor(
                                        viewModel.status,
                                      ).withValues(alpha: 0.5),
                                      blurRadius: 4,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                viewModel.status.toUpperCase(),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10.sp,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Property Name & Address
                  Positioned(
                    bottom: 16.h,
                    left: 16.w,
                    right: 16.w,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          property.name,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.5),
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: Colors.white.withValues(alpha: 0.8),
                              size: 14.sp,
                            ),
                            SizedBox(width: 4.w),
                            Expanded(
                              child: Text(
                                property.address ?? "No Address",
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // 2. Info & Stats Section
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _StatBadge(
                          icon: Icons.meeting_room_outlined,
                          label:
                              "${viewModel.occupiedUnits}/${viewModel.totalUnits} Units",
                          color: context.colors.primaryColor,
                        ),
                        SizedBox(width: 12.w),
                        _StatBadge(
                          icon: Icons.payments_outlined,
                          label:
                              "${CurrencyUtils.format(viewModel.monthlyRevenue)} /mo",
                          color: context.colors.success,
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: context.colors.textSecondary.withValues(
                              alpha: 0.1,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            property.category?.toUpperCase() ?? "PROPERTY",
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                              color: context.colors.textSecondary,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        Spacer(),
                        if (permissions?.propertiesEdit ?? false)
                          _ActionCircleButton(
                            icon: Icons.edit_rounded,
                            // Navigate to Add Property screen (simulating Edit)
                            onTap: () {
                              HapticFeedback.lightImpact();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddPropertyScreen(
                                    propertyToEdit: property,
                                  ),
                                ),
                              );
                            },
                            color: context.colors.primaryColor,
                          ),
                        if (permissions?.propertiesDelete ?? false) ...[
                          SizedBox(width: 8.w),
                          _ActionCircleButton(
                            icon: Icons.delete_outline_rounded,
                            // Show delete confirmation
                            onTap: () {
                              HapticFeedback.lightImpact();

                              // SAFEGUARD: Check for occupancy
                              if (viewModel.occupiedUnits > 0) {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: Row(
                                      children: [
                                        Icon(
                                          Icons.warning_amber_rounded,
                                          color: Colors.orange,
                                        ),
                                        SizedBox(width: 8),
                                        Text("Cannot Delete"),
                                      ],
                                    ),
                                    content: Text(
                                      "This property has Active Tenants.\n\nYou must remove/reassign all tenants from Beds, Rooms, and Floors before deleting the property.",
                                    ),
                                    actions: [
                                      TextButton(
                                        child: Text("OK"),
                                        onPressed: () => Navigator.pop(ctx),
                                      ),
                                    ],
                                  ),
                                );
                                return;
                              }

                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text("Delete Property"),
                                  content: Text(
                                    "Are you sure you want to delete ${property.name}?",
                                  ),
                                  actions: [
                                    TextButton(
                                      child: Text("Cancel"),
                                      onPressed: () => Navigator.pop(ctx),
                                    ),
                                    TextButton(
                                      child: Text(
                                        "Delete",
                                        style: TextStyle(color: Colors.red),
                                      ),
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        // In real app, call provider to delete
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              "${property.name} deleted",
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                            color: Colors.red,
                          ),
                        ],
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

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.greenAccent;
      case 'full':
        return Colors.orangeAccent;
      case 'inactive':
        return Colors.grey;
      default:
        return Colors.white;
    }
  }

  Widget _buildImagePlaceholder(BuildContext context, double height) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        gradient: LinearGradient(
          colors: [
            context.colors.primaryColor.withValues(alpha: 0.8),
            context.colors.secondary.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.apartment_rounded,
          color: Colors.white.withValues(alpha: 0.5),
          size: 50.sp,
        ),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16.sp, color: color),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: context.colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  const _ActionCircleButton({
    required this.icon,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.1),
        ),
        child: Icon(icon, size: 18.sp, color: color),
      ),
    );
  }
}

class _FilterSheet extends StatelessWidget {
  final String selectedFilter;
  final Function(String) onSelect;

  const _FilterSheet({required this.selectedFilter, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 50.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            "Filter Properties",
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: context.colors.textPrimary,
            ),
          ),
          SizedBox(height: 20.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: [
              _buildChip(context, 'All'),
              _buildChip(context, 'Hostel'),
              _buildChip(context, 'PG'),
              _buildChip(context, 'Apartment'),
              _buildChip(context, 'Commercial'),
            ],
          ),
          SizedBox(height: 40.h),
        ],
      ),
    );
  }

  Widget _buildChip(BuildContext context, String label) {
    final isSelected = selectedFilter == label;
    return InkWell(
      onTap: () => onSelect(label),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected
              ? context.colors.primaryColor
              : context.colors.cardBackground,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected
                ? context.colors.primaryColor
                : Colors.grey.shade300,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: context.colors.primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : context.colors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 14.sp,
          ),
        ),
      ),
    );
  }
}
