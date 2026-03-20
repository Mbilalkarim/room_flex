import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/features/properties/data/models/properties_models.dart';
import 'package:room_flex/features/properties/presentation/provider/property_provider.dart';
import 'package:room_flex/features/tenant_management/presentation/provider/tenant_management_provider.dart';

class InteractiveFloorPlan extends StatelessWidget {
  final Property property;

  const InteractiveFloorPlan({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    return Consumer2<PropertyProvider, TenantProvider>(
      builder: (context, propertyProvider, tenantProvider, _) {
        return Container(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Legend
              _buildLegend(context),
              SizedBox(height: 20.h),

              // Floors
              Expanded(
                child: ListView.builder(
                  itemCount: property.floors.length,
                  itemBuilder: (context, index) {
                    final floor = property.floors[index];
                    return _FloorSection(
                      floor: floor,
                      tenantProvider: tenantProvider,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLegend(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildLegendItem(context, Colors.green, "Available"),
          _buildLegendItem(context, Colors.red, "Occupied"),
          _buildLegendItem(context, Colors.orange, "Notice"),
        ],
      ),
    );
  }

  Widget _buildLegendItem(BuildContext context, Color color, String label) {
    return Row(
      children: [
        Container(
          width: 16.w,
          height: 16.w,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _FloorSection extends StatelessWidget {
  final PropertyFloor floor;
  final TenantProvider tenantProvider;

  const _FloorSection({required this.floor, required this.tenantProvider});

  @override
  Widget build(BuildContext context) {
    if (floor.isEmptyHall) {
      return _buildHallCard(context);
    }

    return Container(
      margin: EdgeInsets.only(bottom: 20.h),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Floor Header
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: context.colors.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.layers_rounded,
                  color: context.colors.primaryColor,
                  size: 20.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  floor.floorName,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: context.colors.textPrimary,
                  ),
                ),
                Spacer(),
                Text(
                  "${floor.rooms.length} Rooms",
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // Rooms Grid
          Padding(
            padding: EdgeInsets.all(16.w),
            child: floor.rooms.isEmpty
                ? Center(
                    child: Text(
                      "No rooms configured",
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: context.colors.textSecondary,
                      ),
                    ),
                  )
                : Column(
                    children: floor.rooms.map((room) {
                      return _RoomRow(
                        room: room,
                        tenantProvider: tenantProvider,
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHallCard(BuildContext context) {
    final isOccupied = floor.assignedTenantId != null;
    final tenant = isOccupied
        ? tenantProvider.tenants.firstWhere(
            (t) => t.id == floor.assignedTenantId,
            orElse: () => throw Exception(),
          )
        : null;

    return Container(
      margin: EdgeInsets.only(bottom: 20.h),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOccupied ? Colors.red.shade200 : Colors.green.shade200,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: isOccupied
                  ? Colors.red.withOpacity(0.1)
                  : Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.meeting_room_rounded,
              color: isOccupied ? Colors.red : Colors.green,
              size: 32.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${floor.floorName} (Hall)",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: context.colors.textPrimary,
                  ),
                ),
                if (floor.hallArea != null)
                  Text(
                    "${floor.hallArea} sq.ft",
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: context.colors.textSecondary,
                    ),
                  ),
                SizedBox(height: 4.h),
                Text(
                  isOccupied
                      ? "Rented to: ${tenant?.name ?? 'Unknown'}"
                      : "Available",
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: isOccupied ? Colors.red : Colors.green,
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

class _RoomRow extends StatelessWidget {
  final PropertyRoom room;
  final TenantProvider tenantProvider;

  const _RoomRow({required this.room, required this.tenantProvider});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Room Label
          Row(
            children: [
              Icon(
                Icons.door_front_door_rounded,
                size: 16.sp,
                color: context.colors.textSecondary,
              ),
              SizedBox(width: 6.w),
              Text(
                room.name ?? "Room ${room.roomNumber}",
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: context.colors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),

          // Beds Grid
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: room.beds.map((bed) {
              return _BedIcon(bed: bed, tenantProvider: tenantProvider);
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _BedIcon extends StatelessWidget {
  final PropertyBed bed;
  final TenantProvider tenantProvider;

  const _BedIcon({required this.bed, required this.tenantProvider});

  @override
  Widget build(BuildContext context) {
    final isOccupied = bed.assignedTenantId != null;
    final tenant = isOccupied
        ? tenantProvider.tenants.cast<dynamic>().firstWhere(
            (t) => t.id == bed.assignedTenantId,
            orElse: () => null,
          )
        : null;

    final isOnNotice = tenant != null && tenant.status == 'Notice';

    Color bedColor;
    if (!isOccupied) {
      bedColor = Colors.green;
    } else if (isOnNotice) {
      bedColor = Colors.orange;
    } else {
      bedColor = Colors.red;
    }

    return GestureDetector(
      onTap: () => _showBedDetails(context, tenant),
      child: Tooltip(
        message: isOccupied ? tenant?.name ?? "Occupied" : "Available",
        child: Container(
          width: 50.w,
          height: 50.w,
          decoration: BoxDecoration(
            color: bedColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: bedColor, width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.bed_rounded, color: bedColor, size: 20.sp),
              Text(
                bed.name ?? "B${bed.bedNumber}",
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.bold,
                  color: bedColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBedDetails(BuildContext context, dynamic tenant) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: context.colors.scaffoldBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              bed.name ?? "Bed ${bed.bedNumber}",
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: context.colors.textPrimary,
              ),
            ),
            SizedBox(height: 16.h),
            if (tenant != null) ...[
              ListTile(
                leading: CircleAvatar(
                  backgroundImage: tenant.image != null
                      ? NetworkImage(tenant.image!)
                      : null,
                  child: tenant.image == null ? Text(tenant.name[0]) : null,
                ),
                title: Text(tenant.name),
                subtitle: Text(tenant.status),
                trailing: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: tenant.status == 'Notice'
                        ? Colors.orange
                        : Colors.red,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "Occupied",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ] else ...[
              Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 32.sp),
                    SizedBox(width: 16.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Available",
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        Text(
                          "This bed is ready for a new tenant",
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}
