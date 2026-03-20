import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/features/properties/data/models/room_asset_model.dart';

class RoomInventorySheet extends StatefulWidget {
  final List<RoomAsset> assets;
  final bool isOwnerView;
  final Function(RoomAsset)? onAddAsset;
  final Function(RoomAsset)? onReportDamage;

  const RoomInventorySheet({
    super.key,
    required this.assets,
    this.isOwnerView = false,
    this.onAddAsset,
    this.onReportDamage,
  });

  @override
  State<RoomInventorySheet> createState() => _RoomInventorySheetState();
}

class _RoomInventorySheetState extends State<RoomInventorySheet> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: context.colors.scaffoldBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          // Handle
          Padding(
            padding: EdgeInsets.only(top: 12.h),
            child: Container(
              width: 50.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(20.w),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: context.colors.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.inventory_2_rounded,
                    color: context.colors.primaryColor,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 16.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Room Inventory",
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: context.colors.textPrimary,
                      ),
                    ),
                    Text(
                      "${widget.assets.length} items",
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Spacer(),
                if (widget.isOwnerView)
                  IconButton(
                    onPressed: () => _showAddAssetDialog(context),
                    icon: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: context.colors.primaryColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.add, color: Colors.white, size: 20.sp),
                    ),
                  ),
              ],
            ),
          ),

          Divider(color: context.colors.divider),

          // Asset List
          Expanded(
            child: widget.assets.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    padding: EdgeInsets.all(20.w),
                    itemCount: widget.assets.length,
                    separatorBuilder: (_, __) => SizedBox(height: 12.h),
                    itemBuilder: (context, index) {
                      return _AssetCard(
                        asset: widget.assets[index],
                        isOwnerView: widget.isOwnerView,
                        onReportDamage: widget.onReportDamage,
                      );
                    },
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
            Icons.inventory_2_outlined,
            size: 80.sp,
            color: context.colors.textSecondary.withOpacity(0.3),
          ),
          SizedBox(height: 16.h),
          Text(
            "No Assets Recorded",
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: context.colors.textSecondary,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            widget.isOwnerView
                ? "Add items like AC, Furniture, Appliances"
                : "No inventory items in this room",
            style: TextStyle(
              fontSize: 14.sp,
              color: context.colors.textSecondary.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showAddAssetDialog(BuildContext context) {
    final nameController = TextEditingController();
    final serialController = TextEditingController();
    final brandController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Add Asset"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Item Name *",
                hintText: "e.g., AC, Geyser, Bed",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: brandController,
              decoration: InputDecoration(
                labelText: "Brand (Optional)",
                hintText: "e.g., Samsung, LG",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: serialController,
              decoration: InputDecoration(
                labelText: "Serial Number (Optional)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                final asset = RoomAsset(
                  id: 'ASSET_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameController.text,
                  brand: brandController.text.isNotEmpty
                      ? brandController.text
                      : null,
                  serialNumber: serialController.text.isNotEmpty
                      ? serialController.text
                      : null,
                );
                widget.onAddAsset?.call(asset);
                Navigator.pop(ctx);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: context.colors.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text("Add", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _AssetCard extends StatelessWidget {
  final RoomAsset asset;
  final bool isOwnerView;
  final Function(RoomAsset)? onReportDamage;

  const _AssetCard({
    required this.asset,
    required this.isOwnerView,
    this.onReportDamage,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('dd MMM yyyy');
    final isDamaged = asset.condition == 'Damaged';

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDamaged ? Colors.red.shade200 : context.colors.divider,
          width: isDamaged ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: _getConditionColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getAssetIcon(),
                  color: _getConditionColor(),
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      asset.name,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: context.colors.textPrimary,
                      ),
                    ),
                    if (asset.brand != null)
                      Text(
                        asset.brand!,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: context.colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: _getConditionColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  asset.condition,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: _getConditionColor(),
                  ),
                ),
              ),
            ],
          ),

          if (asset.serialNumber != null) ...[
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(
                  Icons.qr_code_rounded,
                  size: 14.sp,
                  color: context.colors.textSecondary,
                ),
                SizedBox(width: 6.w),
                Text(
                  "S/N: ${asset.serialNumber}",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: context.colors.textSecondary,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ],

          if (isDamaged && asset.damageNotes != null) ...[
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_rounded, size: 16.sp, color: Colors.red),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      asset.damageNotes!,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.red.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          SizedBox(height: 12.h),
          Row(
            children: [
              Text(
                "Added: ${dateFormatter.format(asset.addedOn)}",
                style: TextStyle(
                  fontSize: 11.sp,
                  color: context.colors.textSecondary.withOpacity(0.6),
                ),
              ),
              Spacer(),
              if (!isOwnerView && asset.condition != 'Damaged')
                TextButton.icon(
                  onPressed: () => _showReportDamageDialog(context),
                  icon: Icon(Icons.report_problem_rounded, size: 16.sp),
                  label: Text("Report Issue"),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.orange,
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getAssetIcon() {
    final name = asset.name.toLowerCase();
    if (name.contains('ac') || name.contains('air')) {
      return Icons.ac_unit_rounded;
    }
    if (name.contains('bed')) return Icons.bed_rounded;
    if (name.contains('fan')) return Icons.wind_power_rounded;
    if (name.contains('geyser') || name.contains('water')) {
      return Icons.water_drop_rounded;
    }
    if (name.contains('tv') || name.contains('television')) {
      return Icons.tv_rounded;
    }
    if (name.contains('fridge') || name.contains('refrigerator')) {
      return Icons.kitchen_rounded;
    }
    if (name.contains('table')) return Icons.table_bar_rounded;
    if (name.contains('chair')) return Icons.chair_rounded;
    if (name.contains('wardrobe') || name.contains('almirah')) {
      return Icons.checkroom_rounded;
    }
    return Icons.category_rounded;
  }

  Color _getConditionColor() {
    switch (asset.condition) {
      case 'Good':
        return Colors.green;
      case 'Fair':
        return Colors.orange;
      case 'Damaged':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  void _showReportDamageDialog(BuildContext context) {
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.report_problem_rounded, color: Colors.orange),
            SizedBox(width: 8.w),
            Text("Report Damage"),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Reporting issue for: ${asset.name}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: context.colors.textPrimary,
              ),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: notesController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: "Describe the issue",
                hintText: "e.g., Not cooling, making noise...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              final updatedAsset = asset.copyWith(
                condition: 'Damaged',
                damageNotes: notesController.text,
              );
              onReportDamage?.call(updatedAsset);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Damage reported successfully"),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text("Submit", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
