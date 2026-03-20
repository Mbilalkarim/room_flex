import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/features/properties/data/models/properties_models.dart';
import 'package:room_flex/features/tenant_management/data/models/tenant_management_models.dart';
import 'package:room_flex/features/tenant_management/presentation/provider/tenant_management_provider.dart';
import 'package:room_flex/features/properties/presentation/provider/property_provider.dart';
import 'package:room_flex/features/tenant_management/presentation/view/tenant_view.dart';
import 'package:room_flex/features/tenant_management/presentation/view/add_tenant.dart';
import 'package:room_flex/features/properties/presentation/widgets/interactive_floor_plan.dart';

import 'package:go_router/go_router.dart';
import 'package:room_flex/configs/utils/settings_provider.dart';
import 'package:room_flex/configs/utils/currency_utils.dart';
import 'package:room_flex/l10n/app_localizations.dart';

class PropertyDetailScreen extends StatelessWidget {
  static const String route = "/PropertyDetailScreen";

  final Property property;

  const PropertyDetailScreen({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    return Consumer<TenantProvider>(
      builder: (context, tenantProvider, _) {
        // --- DATA PREPARATION ---
        final allTenants = tenantProvider.tenants
            .where((t) => t.propertyId == property.id)
            .toList();

        int totalBeds = 0;
        int occupiedBeds = 0;
        double totalRevenue = 0;

        for (var floor in property.floors) {
          for (var room in floor.rooms) {
            totalBeds += room.beds.length;
            // Check occupancy for each bed
            for (var bed in room.beds) {
              if (allTenants.any(
                (t) => t.roomName == room.name && t.bedName == bed.name,
              )) {
                occupiedBeds++;
              }
            }
            // Handle rooms without beds (e.g. whole room rented) logic if needed specific to model
            // For now assuming beds map to occupancy slots.
          }
        }

        // Revenue calculation from active tenants
        for (var t in allTenants) {
          totalRevenue += t.rentAmount;
        }

        final occupancyRate = totalBeds > 0 ? (occupiedBeds / totalBeds) : 0.0;

        return Scaffold(
          backgroundColor: context.colors.scaffoldBackground,
          body: CustomScrollView(
            slivers: [
              // 1. HERO HEADER
              SliverAppBar(
                expandedHeight: 280.h,
                pinned: true,
                backgroundColor: context.colors.scaffoldBackground,
                leading: IconButton(
                  icon: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'property_img_${property.id}',
                        child: property.images.isNotEmpty
                            ? Image.network(
                                property.images.first,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      color: context.colors.primaryColor,
                                      child: Icon(
                                        Icons.apartment,
                                        size: 80.sp,
                                        color: Colors.white24,
                                      ),
                                    ),
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return Center(
                                        child: CircularProgressIndicator(
                                          value:
                                              loadingProgress
                                                      .expectedTotalBytes !=
                                                  null
                                              ? loadingProgress
                                                        .cumulativeBytesLoaded /
                                                    loadingProgress
                                                        .expectedTotalBytes!
                                              : null,
                                          color: Colors.white24,
                                        ),
                                      );
                                    },
                              )
                            : Container(
                                color: context.colors.primaryColor,
                                child: Icon(
                                  Icons.apartment,
                                  size: 80.sp,
                                  color: Colors.white24,
                                ),
                              ),
                      ),
                      // Gradient Overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.3),
                              Colors.transparent,
                              context.colors.scaffoldBackground.withOpacity(
                                0.0,
                              ),
                            ],
                            stops: const [0.0, 0.4, 0.8],
                          ),
                        ),
                      ),
                      // Title & Location
                      Positioned(
                        bottom: 20.h,
                        left: 20.w,
                        right: 20.w,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              property.name,
                              style: TextStyle(
                                color: context.colors.textPrimary,
                                fontSize: 28.sp,
                                fontWeight: FontWeight.bold,
                                height: 1.1,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  size: 16.sp,
                                  color: context.colors.textSecondary,
                                ),
                                SizedBox(width: 4.w),
                                Expanded(
                                  child: Text(
                                    "${property.address ?? 'No Address'}, ${property.city ?? ''}",
                                    style: TextStyle(
                                      color: context.colors.textSecondary,
                                      fontSize: 14.sp,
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
                ),
                bottom: PreferredSize(
                  preferredSize: Size.fromHeight(20.h),
                  child: Container(
                    height: 20.h,
                    decoration: BoxDecoration(
                      color: context.colors.scaffoldBackground,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                    ),
                  ),
                ),
              ),

              // 2. STATS OVERVIEW
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            context,
                            AppLocalizations.of(context)!.occupancy,
                            "${(occupancyRate * 100).toStringAsFixed(0)}%",
                            "$occupiedBeds/$totalBeds ${AppLocalizations.of(context)!.beds}",
                            Icons.pie_chart_rounded,
                            Colors.blue,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _buildStatCard(
                            context,
                            AppLocalizations.of(context)!.estRevenue,
                            "${CurrencyUtils.format(totalRevenue)}/mo",
                            AppLocalizations.of(context)!.perMonth,
                            Icons.monetization_on_rounded,
                            Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.layout,
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          _buildCompactActionBtn(
                            context,
                            Icons.map_outlined,
                            AppLocalizations.of(context)!.plan,
                            () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (ctx) =>
                                    InteractiveFloorPlan(property: property),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(padding: EdgeInsets.only(bottom: 12.h)),

              // 3. HIERARCHICAL LIST
              if (property.floors.isEmpty)
                SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40.0),
                      child: Text(
                        AppLocalizations.of(context)!.noLayoutDetails,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                ),

              SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final floor = property.floors[index];
                  return _FloorWidget(
                    floor: floor,
                    allTenants: allTenants,
                    propertyId: property.id,
                    propertyName: property.name,
                  );
                }, childCount: property.floors.length),
              ),

              SliverPadding(padding: EdgeInsets.only(bottom: 100.h)),
            ],
          ),

          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              context.push(
                AddTenantScreen.route,
                extra: {'propertyId': property.id},
              );
            },
            backgroundColor: context.colors.primaryColor,
            elevation: 4,
            icon: Icon(Icons.add_rounded, color: Colors.white),
            label: Text(
              "${AppLocalizations.of(context)!.add} ${AppLocalizations.of(context)!.tenants}",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    String sub,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 18.sp),
              ),
              SizedBox(width: 8.w),
              Text(
                title,
                style: TextStyle(
                  color: context.colors.textSecondary,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            value,
            style: TextStyle(
              color: context.colors.textPrimary,
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            sub,
            style: TextStyle(
              color: context.colors.textSecondary,
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactActionBtn(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          border: Border.all(
            color: context.colors.primaryColor.withOpacity(0.3),
          ),
          borderRadius: BorderRadius.circular(12),
          color: context.colors.primaryColor.withOpacity(0.05),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14.sp, color: context.colors.primaryColor),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                color: context.colors.primaryColor,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FloorWidget extends StatelessWidget {
  final PropertyFloor floor;
  final List<Tenant> allTenants;
  final String propertyId;
  final String propertyName;

  const _FloorWidget({
    required this.floor,
    required this.allTenants,
    required this.propertyId,
    required this.propertyName,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate stats for this floor
    int totalUnits = floor.rooms.length;
    int rentedUnits = 0;
    int vacantUnits = 0;

    for (var room in floor.rooms) {
      bool isRented = false;
      // Check whole room rental
      if (room.assignedTenantId != null) {
        isRented = true;
      } else if (room.beds.isNotEmpty) {
        // Check exact occupancy (Strict Bed Match)
        int occupiedBedsInRange = 0;
        for (var bed in room.beds) {
          final isBedOccupied = allTenants.any(
            (t) =>
                t.roomName == room.name &&
                t.bedName == bed.name &&
                t.propertyId == propertyId,
          );
          if (isBedOccupied) occupiedBedsInRange++;
        }

        // If room is full, mark as rented. If partial or empty, mark as vacant (available)
        if (occupiedBedsInRange == room.beds.length) {
          isRented = true;
        }
      }

      if (isRented) {
        rentedUnits++;
      } else {
        vacantUnits++;
      }
    }

    return Container(
      margin: EdgeInsets.only(bottom: 16.h, left: 20.w, right: 20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: false, // Collapsed by default
          tilePadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          title: Text(
            floor.floorName,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16.sp,
              color: context.colors.textPrimary,
            ),
          ),
          subtitle: Builder(
            builder: (context) {
              final isExpanded = ExpansibleController.of(context).isExpanded;
              if (isExpanded) {
                return Text(
                  "$totalUnits ${AppLocalizations.of(context)!.unitsTotal}",
                  style: TextStyle(
                    color: context.colors.textSecondary,
                    fontSize: 12.sp,
                  ),
                );
              } else {
                return Row(
                  children: [
                    Text(
                      "$totalUnits ${AppLocalizations.of(context)!.units}",
                      style: TextStyle(
                        color: context.colors.textSecondary,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      width: 1,
                      height: 12.h,
                      color: Colors.grey.shade300,
                    ),
                    SizedBox(width: 8.w),
                    _buildMiniBadge(
                      context,
                      "$rentedUnits ${AppLocalizations.of(context)!.rented}",
                      Colors.redAccent,
                    ),
                    SizedBox(width: 6.w),
                    _buildMiniBadge(
                      context,
                      "$vacantUnits ${AppLocalizations.of(context)!.vacant}",
                      Colors.green,
                    ),
                  ],
                );
              }
            },
          ),
          childrenPadding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
          children: [
            if (floor.rooms.isEmpty)
              Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  AppLocalizations.of(context)!.noRoomsOnFloor,
                  style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                ),
              ),

            GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.6,
                crossAxisSpacing: 10.w,
                mainAxisSpacing: 10.h,
              ),
              itemCount: floor.rooms.length,
              itemBuilder: (ctx, i) {
                return _RoomCard(
                  room: floor.rooms[i],
                  allTenants: allTenants,
                  propertyId: propertyId,
                  propertyName: propertyName,
                  floorName: floor.floorName,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniBadge(BuildContext context, String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  final PropertyRoom room;
  final List<Tenant> allTenants;
  final String propertyId;
  final String propertyName;
  final String floorName;

  const _RoomCard({
    required this.room,
    required this.allTenants,
    required this.propertyId,
    required this.propertyName,
    required this.floorName,
  });

  IconData _getRoomTypeIcon() {
    switch (room.roomType) {
      case RoomType.shop:
        return Icons.storefront_rounded;
      case RoomType.hall:
        return Icons.meeting_room_rounded;
      case RoomType.kitchen:
        return Icons.kitchen_rounded;
      case RoomType.office:
        return Icons.business_center_rounded;
      case RoomType.bedroom:
        return Icons.bed_rounded;
      case RoomType.other:
        return Icons.room_rounded;
    }
  }

  Color _getRoomTypeColor(BuildContext context) {
    switch (room.roomType) {
      case RoomType.shop:
        return Colors.purple;
      case RoomType.hall:
        return Colors.teal;
      case RoomType.kitchen:
        return Colors.orange;
      case RoomType.office:
        return Colors.indigo;
      case RoomType.bedroom:
        return context.colors.primaryColor;
      case RoomType.other:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Calculate Room Status
    int totalBeds = room.beds.length;
    List<Tenant> roomTenants = [];

    // Check if whole room is rented
    bool isWholeRoomRented = room.assignedTenantId != null;

    // Match tenants to this room's beds
    if (!isWholeRoomRented) {
      for (var b in room.beds) {
        final t = allTenants
            .where((ten) => ten.roomName == room.name && ten.bedName == b.name)
            .firstOrNull;
        if (t != null) roomTenants.add(t);
      }
    }

    int occupied = isWholeRoomRented ? totalBeds : roomTenants.length;
    bool isFull = isWholeRoomRented || (totalBeds > 0 && occupied == totalBeds);
    bool isEmpty = !isWholeRoomRented && occupied == 0;

    Color statusColor = isEmpty
        ? Colors.green
        : (isFull ? Colors.red : Colors.orange);
    String statusText = isEmpty
        ? AppLocalizations.of(context)!.vacant.toUpperCase()
        : (isFull
              ? AppLocalizations.of(context)!.rented.toUpperCase()
              : AppLocalizations.of(context)!.partial.toUpperCase());

    final roomTypeColor = _getRoomTypeColor(context);

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (ctx) => _RoomDetailSheet(
            room: room,
            roomTenants: roomTenants,
            allTenants: allTenants,
            propertyId: propertyId,
            propertyName: propertyName,
            floorName: floorName,
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: context.colors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: roomTypeColor.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                // Room Type Icon
                Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: roomTypeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getRoomTypeIcon(),
                    size: 16.sp,
                    color: roomTypeColor,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    room.name ?? "Unit",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.sp,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Status Badge
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 8.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Occupancy indicator (only for rooms with beds)
                if (totalBeds > 0)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.person_outline,
                        size: 12.sp,
                        color: context.colors.textSecondary,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        "$occupied/$totalBeds",
                        style: TextStyle(
                          color: context.colors.textSecondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 10.sp,
                        ),
                      ),
                    ],
                  )
                else if (room.area != null)
                  Text(
                    "${room.area?.toStringAsFixed(0)} sqft",
                    style: TextStyle(
                      color: context.colors.textSecondary,
                      fontSize: 10.sp,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomDetailSheet extends StatelessWidget {
  final PropertyRoom room;
  final List<Tenant> roomTenants;
  final List<Tenant> allTenants;
  final String propertyId;
  final String propertyName;
  final String floorName;

  const _RoomDetailSheet({
    required this.room,
    required this.roomTenants,
    required this.allTenants,
    required this.propertyId,
    required this.propertyName,
    required this.floorName,
  });

  IconData _getRoomTypeIcon() {
    switch (room.roomType) {
      case RoomType.shop:
        return Icons.storefront_rounded;
      case RoomType.hall:
        return Icons.meeting_room_rounded;
      case RoomType.kitchen:
        return Icons.kitchen_rounded;
      case RoomType.office:
        return Icons.business_center_rounded;
      case RoomType.bedroom:
        return Icons.bed_rounded;
      case RoomType.other:
        return Icons.room_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Check if this is a whole-room rental (no beds, or room has assignedTenantId)
    final bool isWholeRoomRental =
        room.beds.isEmpty || room.assignedTenantId != null;

    // For whole-room rentals, find tenant by room name
    Tenant? wholeRoomTenant;
    if (isWholeRoomRental) {
      wholeRoomTenant = allTenants
          .where((t) => t.roomName == room.name && t.propertyId == propertyId)
          .firstOrNull;
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      snap: true,
      snapSizes: const [0.5, 0.75, 0.95],
      builder: (_, controller) {
        return Container(
          decoration: BoxDecoration(
            color: context.colors.scaffoldBackground,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: Offset(0, -5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            child: Column(
              children: [
                // Drag Handle
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    child: Center(
                      child: Container(
                        width: 40.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ),

                // Compact Header
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    children: [
                      // Room Type Icon
                      Container(
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                          color: _getRoomTypeColor().withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _getRoomTypeIcon(),
                          color: _getRoomTypeColor(),
                          size: 22.sp,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      // Title & Subtitle
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              room.name ?? "Unit Details",
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "$floorName · ${room.area != null ? '${room.area!.toInt()} sqft' : room.roomType.name}",
                              style: TextStyle(
                                color: context.colors.textSecondary,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Status Badge or Close
                      if (isWholeRoomRental && wholeRoomTenant != null)
                        _buildStatusBadge(
                          context,
                          wholeRoomTenant.paymentStatus,
                        )
                      else
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "VACANT",
                            style: TextStyle(
                              color: Colors.green,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),
                Divider(height: 1, color: context.colors.divider),

                // Content
                Expanded(
                  child: isWholeRoomRental
                      ? _buildWholeRoomContent(context, wholeRoomTenant)
                      : _buildBedListContent(context, controller),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getRoomTypeColor() {
    switch (room.roomType) {
      case RoomType.shop:
        return Colors.purple;
      case RoomType.hall:
        return Colors.teal;
      case RoomType.kitchen:
        return Colors.orange;
      case RoomType.office:
        return Colors.indigo;
      case RoomType.bedroom:
        return Colors.blue;
      case RoomType.other:
        return Colors.grey;
    }
  }

  /// Content for whole-room rentals (shops, offices, halls, or rooms rented as a unit)
  Widget _buildWholeRoomContent(BuildContext context, Tenant? tenant) {
    if (tenant != null) {
      return SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tenant Header
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: context.colors.primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: context.colors.primaryColor.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30.w,
                    backgroundColor: context.colors.primaryColor.withOpacity(
                      0.1,
                    ),
                    backgroundImage: tenant.image != null
                        ? NetworkImage(tenant.image!)
                        : null,
                    child: tenant.image == null
                        ? Icon(
                            Icons.person,
                            size: 30.sp,
                            color: context.colors.primaryColor,
                          )
                        : null,
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tenant.name,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          tenant.phone,
                          style: TextStyle(
                            color: context.colors.textSecondary,
                            fontSize: 14.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(context, tenant.paymentStatus),
                ],
              ),
            ),
            SizedBox(height: 20.h),

            // Rent & Payment Info
            Text(
              "Rental Details",
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12.h),
            _buildInfoRow(
              context,
              "Monthly Rent",
              CurrencyUtils.format(tenant.rentAmount),
            ),
            _buildInfoRow(
              context,
              "Security Deposit",
              CurrencyUtils.format(tenant.securityDeposit),
            ),
            _buildInfoRow(
              context,
              "Lease Start",
              "${tenant.startDate.day}/${tenant.startDate.month}/${tenant.startDate.year}",
            ),
            if (tenant.numberOfPersons > 1)
              _buildInfoRow(
                context,
                "Occupants",
                "${tenant.numberOfPersons} persons",
              ),
            SizedBox(height: 20.h),

            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Reminder sent to ${tenant.phone}"),
                        ),
                      );
                    },
                    icon: Icon(Icons.notifications_outlined),
                    label: Text("Remind"),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (c) => TenantDetailSheet(
                          tenant: tenant,
                          onReminder: () {},
                          onCheckout: () {},
                          onDelete: () {},
                        ),
                      );
                    },
                    icon: Icon(Icons.info_outline),
                    label: Text("Full Details"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.colors.primaryColor,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.h),

            // Agreement Details
            if (tenant.agreement != null) ...[
              _buildSectionHeader(
                context,
                "Agreement Details",
                Icons.description_outlined,
              ),
              SizedBox(height: 12.h),
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    if (tenant.agreement!.agreementNumber != null)
                      _buildInfoRow(
                        context,
                        "Agreement #",
                        tenant.agreement!.agreementNumber!,
                      ),
                    _buildInfoRow(
                      context,
                      "Lease Duration",
                      "${tenant.agreement!.leaseDurationMonths} months",
                    ),
                    _buildInfoRow(
                      context,
                      "Lock-in Period",
                      "${tenant.agreement!.lockInPeriodMonths} months",
                    ),
                    if (tenant.agreement!.annualIncrement != null)
                      _buildInfoRow(
                        context,
                        "Annual Increment",
                        "${tenant.agreement!.annualIncrement}%",
                      ),
                    if (tenant.agreement!.signedOn != null)
                      _buildInfoRow(
                        context,
                        "Signed On",
                        "${tenant.agreement!.signedOn!.day}/${tenant.agreement!.signedOn!.month}/${tenant.agreement!.signedOn!.year}",
                      ),
                  ],
                ),
              ),
              if (tenant.agreement!.termsAndConditions.isNotEmpty) ...[
                SizedBox(height: 12.h),
                Text(
                  "Terms & Conditions:",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: context.colors.textSecondary,
                  ),
                ),
                SizedBox(height: 4.h),
                ...tenant.agreement!.termsAndConditions.map(
                  (term) => Padding(
                    padding: EdgeInsets.only(left: 8.w, bottom: 4.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("• ", style: TextStyle(fontSize: 12.sp)),
                        Expanded(
                          child: Text(term, style: TextStyle(fontSize: 12.sp)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              SizedBox(height: 20.h),
            ],

            // Utilities
            if (tenant.utilities.isNotEmpty) ...[
              _buildSectionHeader(context, "Utilities", Icons.bolt_outlined),
              SizedBox(height: 12.h),
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.withOpacity(0.2)),
                ),
                child: Column(
                  children: tenant.utilities.map((utility) {
                    String billingText;
                    Color badgeColor;
                    switch (utility.billingType) {
                      case UtilityBillingType.free:
                        billingText = "FREE";
                        badgeColor = Colors.green;
                        break;
                      case UtilityBillingType.fixed:
                        billingText =
                            "${CurrencyUtils.format(utility.fixedAmount ?? 0)}/mo";
                        badgeColor = Colors.blue;
                        break;
                      case UtilityBillingType.metered:
                        billingText =
                            "${CurrencyUtils.format(utility.meterRate ?? 0)}/${utility.meterUnit ?? 'unit'}";
                        badgeColor = Colors.purple;
                        break;
                    }
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 6.h),
                      child: Row(
                        children: [
                          Icon(
                            _getUtilityIcon(utility.name),
                            size: 18.sp,
                            color: context.colors.textSecondary,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              utility.name,
                              style: TextStyle(fontSize: 14.sp),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              billingText,
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.bold,
                                color: badgeColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              SizedBox(height: 20.h),
            ],

            // Contact info if available
            if (tenant.email != null || tenant.idProofType != null) ...[
              _buildSectionHeader(
                context,
                "Contact & ID",
                Icons.badge_outlined,
              ),
              SizedBox(height: 12.h),
              if (tenant.email != null)
                _buildInfoRow(context, "Email", tenant.email!),
              if (tenant.idProofType != null)
                _buildInfoRow(
                  context,
                  tenant.idProofType!,
                  tenant.idProofNumber ?? "N/A",
                ),
            ],
          ],
        ),
      );
    } else {
      // Vacant unit - compact actionable design
      return Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Info Cards Row
            Row(
              children: [
                Expanded(
                  child: _buildQuickInfoCard(
                    context,
                    Icons.category_outlined,
                    "Type",
                    room.roomType.name.toUpperCase(),
                    _getRoomTypeColor(),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _buildQuickInfoCard(
                    context,
                    Icons.square_foot,
                    "Area",
                    room.area != null ? "${room.area!.toInt()} sqft" : "N/A",
                    Colors.blue,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),

            // Location Info
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: context.colors.cardBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16.sp,
                        color: context.colors.textSecondary,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        "Location",
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    "$floorName, $propertyName",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            Spacer(),

            // Add Tenant Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  context.push(
                    AddTenantScreen.route,
                    extra: {
                      'propertyId': propertyId,
                      'propertyName': propertyName,
                      'floorName': floorName,
                      'roomName': room.name ?? room.roomNumber.toString(),
                      'roomType': room.roomType.name,
                    },
                  );
                },
                icon: Icon(Icons.person_add_rounded),
                label: Text("Add Tenant"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colors.primaryColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      );
    }
  }

  /// Content for rooms with individual beds
  Widget _buildBedListContent(
    BuildContext context,
    ScrollController controller,
  ) {
    return ListView.builder(
      controller: controller,
      padding: EdgeInsets.all(24.w),
      itemCount: room.beds.length,
      itemBuilder: (ctx, i) {
        final bed = room.beds[i];
        final tenant = allTenants
            .where((t) => t.roomName == room.name && t.bedName == bed.name)
            .firstOrNull;

        return Container(
          margin: EdgeInsets.only(bottom: 16.h),
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.colors.divider),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Bed Icon / Avatar
              Container(
                width: 50.w,
                height: 50.w,
                decoration: BoxDecoration(
                  color: tenant != null
                      ? context.colors.primaryColor.withOpacity(0.1)
                      : Colors.grey.shade100,
                  shape: BoxShape.circle,
                ),
                child: tenant != null && tenant.image != null
                    ? CircleAvatar(backgroundImage: NetworkImage(tenant.image!))
                    : Icon(
                        Icons.bed_rounded,
                        color: tenant != null
                            ? context.colors.primaryColor
                            : Colors.grey.shade400,
                      ),
              ),
              SizedBox(width: 16.w),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bed.name ?? "Bed ${i + 1}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    if (tenant != null) ...[
                      Text(
                        tenant.name,
                        style: TextStyle(
                          color: context.colors.textPrimary,
                          fontSize: 14.sp,
                        ),
                      ),
                      Text(
                        CurrencyUtils.format(tenant.rentAmount),
                        style: TextStyle(
                          color: context.colors.textSecondary,
                          fontSize: 12.sp,
                        ),
                      ),
                    ] else
                      Text(
                        "Vacant",
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 12.sp,
                        ),
                      ),
                  ],
                ),
              ),

              // Action Button
              if (tenant != null)
                IconButton(
                  icon: Icon(
                    Icons.info_outline_rounded,
                    color: context.colors.primaryColor,
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (c) => TenantDetailSheet(
                        tenant: tenant,
                        onReminder: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Reminder sent to ${tenant.phone}"),
                            ),
                          );
                        },
                        onCheckout: () {
                          Provider.of<PropertyProvider>(
                            context,
                            listen: false,
                          ).vacateBedByTenantId(tenant.id);
                          Provider.of<TenantProvider>(
                            context,
                            listen: false,
                          ).deleteTenant(tenant.id);
                          Navigator.pop(ctx);
                          Navigator.pop(context);
                        },
                        onDelete: () {
                          Provider.of<PropertyProvider>(
                            context,
                            listen: false,
                          ).vacateBedByTenantId(tenant.id);
                          Provider.of<TenantProvider>(
                            context,
                            listen: false,
                          ).deleteTenant(tenant.id);
                          Navigator.pop(ctx);
                          Navigator.pop(context);
                        },
                      ),
                    );
                  },
                )
              else
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    context.push(
                      AddTenantScreen.route,
                      extra: {
                        'propertyId': propertyId,
                        'floorName': floorName,
                        'roomName': room.name ?? room.roomNumber,
                        'bedName': bed.name ?? bed.bedNumber,
                      },
                    );
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: context.colors.primaryColor,
                    textStyle: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  child: Text("Assign"),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge(BuildContext context, String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'paid':
        color = Colors.green;
        break;
      case 'pending':
        color = Colors.orange;
        break;
      case 'overdue':
        color = Colors.red;
        break;
      default:
        color = Colors.blue;
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: context.colors.textSecondary,
              fontSize: 14.sp,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.sp),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, size: 18.sp, color: context.colors.primaryColor),
        SizedBox(width: 8.w),
        Text(
          title,
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  IconData _getUtilityIcon(String name) {
    final lowerName = name.toLowerCase();
    if (lowerName.contains('electric')) return Icons.bolt;
    if (lowerName.contains('water')) return Icons.water_drop;
    if (lowerName.contains('gas')) return Icons.local_fire_department;
    if (lowerName.contains('wifi') || lowerName.contains('internet')) {
      return Icons.wifi;
    }
    if (lowerName.contains('laundry')) return Icons.local_laundry_service;
    if (lowerName.contains('maintenance')) return Icons.build;
    if (lowerName.contains('ac') || lowerName.contains('air')) {
      return Icons.ac_unit;
    }
    if (lowerName.contains('parking')) return Icons.local_parking;
    return Icons.receipt_long;
  }

  Widget _buildQuickInfoCard(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14.sp, color: color),
              SizedBox(width: 6.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
