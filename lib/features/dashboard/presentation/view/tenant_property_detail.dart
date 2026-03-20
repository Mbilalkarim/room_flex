import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/features/dashboard/presentation/view/tenant_dashboard.dart';
import 'package:room_flex/configs/utils/settings_provider.dart';

class TenantPropertyDetailsScreen extends StatelessWidget {
  static const String route = "/tenant-property-details";
  final TenantProperty property;

  const TenantPropertyDetailsScreen({super.key, required this.property});

  DateTime? _parseDate(String dateString) {
    try {
      return DateFormat('dd MMM yyyy').parseStrict(dateString);
    } catch (_) {
      try {
        return DateFormat.yMMMMd('en_US').parseLoose(dateString);
      } catch (_) {
        return null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final startDate = _parseDate(property.contractStart) ?? DateTime.now();
    final endDate = _parseDate(property.contractEnd);
    final monthsStayed = (now.difference(startDate).inDays / 30).floor();

    // If ongoing (endDate is null), assume 12 month view for progress context or just 100% if stayed > 12?
    // Let's just use 12 months as a denominator if indefinite, or prevent division by zero.
    final totalMonths = endDate != null
        ? (endDate.difference(startDate).inDays / 30).floor()
        : 12;

    final progress = totalMonths > 0 ? (monthsStayed / totalMonths) * 100 : 0.0;

    // Ensure progress is within 0-100
    final safeProgress = progress.clamp(0.0, 100.0);

    return Scaffold(
      backgroundColor: context.colors.scaffoldBackground,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildSliverAppBar(context),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 100.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildQuickInfoRow(context),
                      SizedBox(height: 32.h),
                      _buildFinancialCard(context),
                      SizedBox(height: 32.h),
                      _buildSectionHeader(
                        context,
                        "Contract",
                        "Lease details and progress",
                      ),
                      SizedBox(height: 16.h),
                      _buildContractStatus(
                        context,
                        monthsStayed,
                        totalMonths,
                        safeProgress,
                        property.contractStart,
                        property.contractEnd,
                      ),
                      SizedBox(height: 32.h),
                      _buildSectionHeader(
                        context,
                        "Amenities",
                        "Included facilities",
                      ),
                      SizedBox(height: 16.h),
                      _buildAmenitiesList(context),
                      SizedBox(height: 32.h),
                      _buildSectionHeader(
                        context,
                        "Owner",
                        "Manage contact & info",
                      ),
                      SizedBox(height: 16.h),
                      _buildOwnerContactCard(context),
                      SizedBox(height: 32.h),
                      _buildSectionHeader(
                        context,
                        "Documents",
                        "Important files",
                      ),
                      SizedBox(height: 16.h),
                      _buildDocuments(context),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Floating Bottom Payment Button
          Positioned(
            bottom: 30.h,
            left: 20.w,
            right: 20.w,
            child: _buildBottomAction(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 400.h,
      pinned: true,
      stretch: true,
      backgroundColor: context.colors.scaffoldBackground,
      leading: Container(
        margin: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2), // Frosted glass effect
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20.sp,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
        ],
        background: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: "property_img_${property.id}",
              child: property.imageUrl != null
                  ? Image.network(property.imageUrl!, fit: BoxFit.cover)
                  : Container(color: context.colors.primaryColor),
            ),
            // Sophisticated Gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.1),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.4),
                    Colors.black.withValues(alpha: 0.9),
                  ],
                  stops: const [0.0, 0.4, 0.7, 1.0],
                ),
              ),
            ),
            Positioned(
              bottom: 30.h,
              left: 20.w,
              right: 20.w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.primaryColor,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: context.colors.primaryColor.withValues(
                            alpha: 0.4,
                          ),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      "Occupied",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    property.name,
                    style: TextStyle(
                      fontSize: 32.sp,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.1,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: Colors.white70,
                        size: 16.sp,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          property.address,
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.white.withValues(alpha: 0.9),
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
      ),
    );
  }

  Widget _buildQuickInfoRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildInfoChip(
          context,
          Icons.meeting_room_outlined,
          "Room ${property.roomNumber}",
        ),
        Container(width: 1, height: 24.h, color: context.colors.divider),
        _buildInfoChip(context, Icons.bed_outlined, property.bedName ?? "-"),
        Container(width: 1, height: 24.h, color: context.colors.divider),
        _buildInfoChip(
          context,
          Icons.layers_outlined,
          property.floorName ?? "-",
        ),
      ],
    );
  }

  Widget _buildInfoChip(BuildContext context, IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 20.sp, color: context.colors.textSecondary),
        SizedBox(width: 8.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: context.colors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildFinancialCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: context.colors.textPrimary, // Dark card
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Monthly Rent",
                    style: TextStyle(color: Colors.white54, fontSize: 13.sp),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    CurrencyUtils.format(property.rent),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.account_balance_wallet_rounded,
                  color: context.colors.primaryColor,
                  size: 28.sp,
                ),
              ),
            ],
          ),
          SizedBox(height: 24.h),
          Divider(color: Colors.white.withValues(alpha: 0.1)),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildFinanceDetail(
                context,
                "Deposit",
                CurrencyUtils.format(property.securityDeposit),
              ),
              _buildFinanceDetail(
                context,
                "Next Due",
                "10th Feb",
              ), // Dynamic in real app
              _buildFinanceDetail(
                context,
                "Status",
                _getRentStatusText(property.rentStatus),
                isStatus: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinanceDetail(
    BuildContext context,
    String label,
    String value, {
    bool isStatus = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white54, fontSize: 12.sp),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            color: isStatus ? context.colors.primaryColor : Colors.white,
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    String subtitle,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w900,
            color: context.colors.textPrimary,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 14.sp,
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildContractStatus(
    BuildContext context,
    int stayed,
    int total,
    double progress,
    String startLabel,
    String endLabel,
  ) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.colors.divider),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                startLabel,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
              ),
              Text(
                endLabel,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Stack(
            children: [
              Container(
                height: 10.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: context.colors.scaffoldBackground,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  return Container(
                    height: 10.h,
                    width: constraints.maxWidth * (progress / 100),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          context.colors.primaryColor,
                          context.colors.secondary,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  );
                },
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            "$stayed months completed of ${total > 12 && endLabel == 'Ongoing' ? 'ongoing lease' : total}",
            style: TextStyle(
              color: context.colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmenitiesList(BuildContext context) {
    // Scrollable horizontal list for modern feel
    final amenities = [
      {'icon': Icons.wifi_rounded, 'label': 'Wi-Fi'},
      {'icon': Icons.ac_unit_rounded, 'label': 'AC'},
      {'icon': Icons.local_laundry_service_rounded, 'label': 'Laundry'},
      {'icon': Icons.kitchen_rounded, 'label': 'Kitchen'},
    ];

    return SizedBox(
      height: 100.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: amenities.length,
        separatorBuilder: (_, __) => SizedBox(width: 16.w),
        itemBuilder: (context, index) {
          return Container(
            width: 90.w,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: context.colors.divider),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  amenities[index]['icon'] as IconData,
                  size: 28.sp,
                  color: context.colors.primaryColor,
                ),
                SizedBox(height: 8.h),
                Text(
                  amenities[index]['label'] as String,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOwnerContactCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: context.colors.primaryColor.withValues(alpha: 0.1),
          child: Text(
            "RK",
            style: TextStyle(
              color: context.colors.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          "Rajesh Kumar",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
        ),
        subtitle: Text(
          "Owner • +91 98*** **210",
          style: TextStyle(
            color: context.colors.textSecondary,
            fontSize: 13.sp,
          ),
        ),
        trailing: IconButton(
          icon: Icon(Icons.phone_rounded, color: Colors.green),
          onPressed: () {}, // Action
        ),
      ),
    );
  }

  Widget _buildDocuments(BuildContext context) {
    return Column(
      children: [
        _buildDocTile(context, "Rental_Agreement.pdf", "2.4 MB"),
        SizedBox(height: 12.h),
        _buildDocTile(context, "House_Rules_v2.pdf", "1.1 MB"),
      ],
    );
  }

  Widget _buildDocTile(BuildContext context, String name, String size) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.colors.divider.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.picture_as_pdf_rounded,
              color: Colors.red,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  size,
                  style: TextStyle(
                    color: context.colors.textSecondary,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.download_rounded, color: context.colors.textSecondary),
        ],
      ),
    );
  }

  Widget _buildBottomAction(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: context.colors.primaryColor.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          // Trigger Pay Rent Logic
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: context.colors.primaryColor,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 18.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.payment_rounded),
            SizedBox(width: 12.w),
            Text(
              "Pay Rent Now",
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

// Additional Helpers need to be available or added here if not in dashboard
String _getRentStatusText(RentStatus status) {
  switch (status) {
    case RentStatus.paid:
      return 'Paid';
    case RentStatus.pendingApproval:
      return 'Pending';
    case RentStatus.due:
      return 'Due';
    case RentStatus.overdue:
      return 'Overdue';
  }
}
