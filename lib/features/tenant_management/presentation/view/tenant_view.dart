import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import '../../../../configs/resources/resources.dart';
import 'package:room_flex/features/dashboard/presentation/view/owner_notification_screen.dart';
import 'add_tenant.dart';
import 'package:room_flex/features/tenant_management/presentation/provider/tenant_management_provider.dart';
import 'package:room_flex/features/tenant_management/data/models/tenant_management_models.dart';
import 'package:room_flex/features/properties/presentation/provider/property_provider.dart';
import 'package:room_flex/features/dashboard/presentation/view/checkout_wizard_screen.dart';
import 'package:room_flex/features/services/receipt_service.dart';
import 'package:room_flex/features/tenant/presentation/view/payment_history_screen.dart';
import 'package:room_flex/configs/common_widgets/custom_cached_image.dart';
import 'package:room_flex/configs/utils/settings_provider.dart';

class TenantsScreen extends StatefulWidget {
  static String route = "/TenantsScreen";
  const TenantsScreen({super.key});

  @override
  State<TenantsScreen> createState() => _TenantsScreenState();
}

class _TenantsScreenState extends State<TenantsScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = "";
  late TabController _tabController;

  final List<String> _tabs = ['All', 'Paid', 'Due', 'Overdue', 'Pending'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _searchCtrl.addListener(() {
      setState(() {
        _searchQuery = _searchCtrl.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _sendReminder(Tenant tenant) {
    final phone = tenant.phone.replaceAll(RegExp(r'[+\\s]'), '');
    final due = tenant.rentAmount - tenant.paidAmount;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Reminder sent to $phone")));
  }

  void _showTenantDetail(Tenant tenant) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => TenantDetailSheet(
        tenant: tenant,
        onReminder: () => _sendReminder(tenant),
        onCheckout: () {
          // Navigate to Checkout Wizard for comprehensive checkout
          Navigator.pop(context); // Close detail sheet first
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CheckoutWizardScreen(tenant: tenant),
            ),
          );
        },
        onDelete: () {
          showDialog(
            context: context,
            builder: (ctxDialog) => AlertDialog(
              title: const Text("Delete Tenant"),
              content: Text("Are you sure you want to delete ${tenant.name}?"),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctxDialog),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () {
                    Provider.of<PropertyProvider>(
                      context,
                      listen: false,
                    ).vacateBedByTenantId(tenant.id);
                    Provider.of<TenantProvider>(
                      context,
                      listen: false,
                    ).deleteTenant(tenant.id);

                    Navigator.pop(ctxDialog);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("${tenant.name} deleted")),
                    );
                  },
                  child: const Text(
                    "Delete",
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Tenant> _getFilteredTenants(List<Tenant> tenants) {
    final selectedTab = _tabs[_tabController.index];

    var filtered = tenants.where((t) {
      // Filter by search query
      final query = _searchQuery.toLowerCase();
      final matchesSearch =
          t.name.toLowerCase().contains(query) ||
          (t.roomName?.toLowerCase().contains(query) ?? false) ||
          t.propertyName.toLowerCase().contains(query);

      if (!matchesSearch) return false;

      // Filter by tab
      if (selectedTab == 'All') return true;
      return t.paymentStatus == selectedTab;
    }).toList();

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TenantProvider>(
      builder: (context, tenantProvider, child) {
        final tenants = tenantProvider.tenants;
        final filteredValues = _getFilteredTenants(tenants);

        return Scaffold(
          backgroundColor: context.colors.scaffoldBackground,
          body: RefreshIndicator(
            onRefresh: () async {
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
                  expandedHeight: 120.h,
                  title: Text(
                    "Tenants",
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      color: context.colors.textPrimary,
                    ),
                  ),
                  actions: [
                    IconButton(
                      icon: Icon(
                        Icons.person_add_alt_1_rounded,
                        color: context.colors.primaryColor,
                        size: 24.sp,
                      ),
                      onPressed: () => context.push(AddTenantScreen.route),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.notifications_outlined,
                        color: context.colors.textPrimary,
                        size: 24.sp,
                      ),
                      onPressed: () {
                        // Navigate to owner notifications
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
                    preferredSize: Size.fromHeight(60.h),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.colors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: context.colors.divider),
                        ),
                        child: TextField(
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value.toLowerCase();
                            });
                          },
                          decoration: InputDecoration(
                            hintText: "Search tenant, room or property...",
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
                SliverToBoxAdapter(
                  child: Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 16.h,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TabBar(
                      controller: _tabController,
                      onTap: (index) => setState(() {}),
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      indicator: BoxDecoration(
                        color: context.colors.primaryColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      labelColor: Colors.white,
                      unselectedLabelColor: context.colors.textSecondary,
                      labelStyle: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                      unselectedLabelStyle: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      tabs: _tabs.map((tab) => Tab(text: tab)).toList(),
                    ),
                  ),
                ),
                if (filteredValues.isEmpty)
                  SliverFillRemaining(child: _buildEmptyState())
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 100.h),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, i) {
                        final t = filteredValues[i];
                        return _TenantCard(
                          tenant: t,
                          onTap: () => _showTenantDetail(t),
                        );
                      }, childCount: filteredValues.length),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 80.sp,
            color: context.colors.textSecondary.withValues(alpha: 0.3),
          ),
          SizedBox(height: 16.h),
          Text(
            "No tenants found",
            style: TextStyle(
              fontSize: 16.sp,
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// Redesigned Tenant Card
class _TenantCard extends StatelessWidget {
  final Tenant tenant;
  final VoidCallback onTap;

  const _TenantCard({required this.tenant, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final due = tenant.rentAmount - tenant.paidAmount;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _getStatusColor(tenant.paymentStatus).withValues(alpha: 0.2),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 60.w,
                  height: 60.w,
                  decoration: BoxDecoration(shape: BoxShape.circle),
                  clipBehavior: Clip.hardEdge,
                  child: CachedImageWidget(
                    imageUrl: tenant.image ?? '',
                    width: 60.w,
                    height: 60.w,
                    fit: BoxFit.cover,
                    placeholder: Container(
                      color: context.colors.primaryColor.withValues(alpha: 0.1),
                      child: Center(
                        child: Text(
                          tenant.name.isNotEmpty ? tenant.name[0] : '?',
                          style: TextStyle(
                            fontSize: 24.sp,
                            fontWeight: FontWeight.bold,
                            color: context.colors.primaryColor,
                          ),
                        ),
                      ),
                    ),
                    errorWidget: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            context.colors.primaryColor,
                            context.colors.secondary,
                          ],
                        ),
                      ),
                      child: Center(
                        child: Text(
                          tenant.name.isNotEmpty ? tenant.name[0] : '?',
                          style: TextStyle(
                            fontSize: 24.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16.w),

                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              tenant.name,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: context.colors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          _StatusBadge(status: tenant.paymentStatus),
                          if (tenant.noticeGivenOn != null) ...[
                            SizedBox(width: 8.w),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.orange.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.orange.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 12.sp,
                                    color: Colors.orange,
                                  ),
                                  SizedBox(width: 4.w),
                                  Text(
                                    "${tenant.noticeDaysRemaining} days",
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        "${tenant.propertyName} • ${tenant.roomName ?? 'N/A'}",
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: context.colors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          Icon(
                            Icons.currency_rupee_rounded,
                            size: 16.sp,
                            color: _getStatusColor(tenant.paymentStatus),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            due > 0
                                ? "${CurrencyUtils.format(due)} Due"
                                : "Paid",
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: _getStatusColor(tenant.paymentStatus),
                            ),
                          ),
                          Spacer(),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: context.colors.textSecondary,
                            size: 20.sp,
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
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Paid':
        return Colors.green;
      case 'Due':
        return Colors.blue;
      case 'Overdue':
        return Colors.red;
      case 'Pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: _getColor().withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getColor().withValues(alpha: 0.3)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
          color: _getColor(),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Color _getColor() {
    switch (status) {
      case 'Paid':
        return Colors.green;
      case 'Due':
        return Colors.blue;
      case 'Overdue':
        return Colors.red;
      case 'Pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}

// Continue with existing TenantDetailSheet...
class TenantDetailSheet extends StatelessWidget {
  final Tenant tenant;
  final VoidCallback onReminder;
  final VoidCallback onDelete;
  final VoidCallback onCheckout;

  const TenantDetailSheet({
    super.key,
    required this.tenant,
    required this.onReminder,
    required this.onDelete,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    final double rent = tenant.rentAmount;
    final double paid = tenant.paidAmount;
    final double due = rent - paid;
    final String paymentStatus = tenant.paymentStatus;
    final DateTime dueDate = tenant.startDate;

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      maxChildSize: 0.96,
      minChildSize: 0.7,
      builder: (_, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: ListView(
          controller: scrollController,
          padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 40.h),
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 60.w,
                height: 6.h,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            SizedBox(height: 20.h),

            // Avatar + Name
            Container(
              width: 112.w, // radius 56 * 2
              height: 112.w,
              decoration: BoxDecoration(shape: BoxShape.circle),
              clipBehavior: Clip.antiAlias,
              child: CachedImageWidget(
                imageUrl: tenant.image ?? '',
                width: 112.w,
                height: 112.w,
                fit: BoxFit.cover,
                placeholder: Container(
                  color: context.colors.primaryColor.withValues(alpha: 0.1),
                  child: Center(
                    child: Text(
                      tenant.name.isNotEmpty ? tenant.name[0] : '?',
                      style: TextStyle(
                        fontSize: 48.sp,
                        fontWeight: FontWeight.bold,
                        color: context.colors.primaryColor,
                      ),
                    ),
                  ),
                ),
                errorWidget: Container(
                  color: context.colors.primaryColor.withValues(alpha: 0.1),
                  child: Center(
                    child: Text(
                      tenant.name.isNotEmpty ? tenant.name[0] : '?',
                      style: TextStyle(
                        fontSize: 48.sp,
                        fontWeight: FontWeight.bold,
                        color: context.colors.primaryColor,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              tenant.name,
              style: TextStyle(fontSize: 28.sp, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            Text(
              tenant.roomName ?? tenant.bedName ?? "N/A",
              style: TextStyle(
                fontSize: 19.sp,
                color: context.colors.primaryColor,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 28.h),

            // Payment Status Badge
            Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: _getStatusColor(paymentStatus).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _getStatusColor(paymentStatus),
                    width: 2,
                  ),
                ),
                child: Text(
                  paymentStatus.toUpperCase(),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: _getStatusColor(paymentStatus),
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
            SizedBox(height: 28.h),

            // Property + Unit Row
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 18.h, horizontal: 20.w),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildPairedInfo(
                        context,
                        icon: Icons.home_work_rounded,
                        label: "Property",
                        value: tenant.propertyName,
                      ),
                    ),
                    Container(
                      width: 1.5,
                      height: 60.h,
                      color: Colors.grey.shade300,
                    ),
                    Expanded(
                      child: _buildPairedInfo(
                        context,
                        icon: Icons.door_front_door_rounded,
                        label: "Unit",
                        value: tenant.roomName ?? "N/A",
                        alignEnd: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16.h),

            // Rent + Due Date Row
            Card(
              elevation: 6,
              color: paymentStatus == "Overdue"
                  ? Colors.red.shade50
                  : paymentStatus == "Due"
                  ? Colors.orange.shade50
                  : paymentStatus == "Pending"
                  ? Colors.amber.shade50
                  : Colors.green.shade50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 18.h, horizontal: 20.w),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildPairedInfo(
                        context,
                        icon: Icons.currency_rupee_rounded,
                        label: "Monthly Rent",
                        value: CurrencyUtils.format(rent),
                        valueColor: context.colors.primaryColor,
                      ),
                    ),
                    Container(
                      width: 1.5,
                      height: 60.h,
                      color: Colors.grey.shade300,
                    ),
                    Expanded(
                      child: _buildPairedInfo(
                        context,
                        icon: Icons.calendar_today_rounded,
                        label: "Due Date",
                        value: DateFormat('dd MMM yyyy').format(dueDate),
                        valueColor: paymentStatus == "Overdue"
                            ? Colors.red.shade700
                            : null,
                        alignEnd: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20.h),

            // Payment Proof (if Pending)
            if (paymentStatus == "Pending" &&
                tenant.paymentProofUrl != null) ...[
              Text(
                "Payment Proof",
                style: TextStyle(fontSize: 19.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CachedImageWidget(
                  imageUrl: tenant.paymentProofUrl!,
                  height: 200.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorWidget: Container(
                    height: 200.h,
                    color: Colors.grey.shade200,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.broken_image, size: 40, color: Colors.grey),
                        SizedBox(height: 8.h),
                        Text(
                          "Failed to load proof",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Provider.of<TenantProvider>(
                          context,
                          listen: false,
                        ).approvePayment(tenant.id);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              "Payment approved for ${tenant.name}",
                            ),
                          ),
                        );
                      },
                      icon: Icon(Icons.check_circle, color: Colors.white),
                      label: Text("Approve"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Provider.of<TenantProvider>(
                          context,
                          listen: false,
                        ).rejectPayment(tenant.id);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              "Payment rejected for ${tenant.name}",
                            ),
                          ),
                        );
                      },
                      icon: Icon(Icons.cancel, color: Colors.red),
                      label: Text("Reject"),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: BorderSide(color: Colors.red),
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
            ],

            if (tenant.occupants != null &&
                (tenant.occupants as List).isNotEmpty) ...[
              SizedBox(height: 16.h),
              Text(
                "Other Occupants",
                style: TextStyle(fontSize: 19.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12.h),
              ...(tenant.occupants as List).map(
                (o) => _buildOccupantItem(
                  context,
                  o['name'] ?? 'Occupant',
                  "${o['phone'] ?? ''} • ${o['relation'] ?? ''}",
                ),
              ),
            ],

            if (tenant.fixedBills != null &&
                (tenant.fixedBills as List).isNotEmpty) ...[
              SizedBox(height: 16.h),
              Text(
                "Fixed Bills",
                style: TextStyle(fontSize: 19.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12.h),
              ...(tenant.fixedBills as List).map(
                (b) => _buildFixedBillItem(
                  context,
                  b['name'] ?? 'Bill',
                  (b['amount'] as num?)?.toDouble() ?? 0.0,
                ),
              ),
            ],

            if (tenant.documents.isNotEmpty) ...[
              SizedBox(height: 16.h),
              Text(
                "Documents",
                style: TextStyle(fontSize: 19.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12.h),
              ...tenant.documents.map(
                (doc) => _buildDocumentItem(context, doc),
              ),
            ],

            SizedBox(height: 28.h),

            // Payment Summary
            Card(
              elevation: 6,
              color: due > 0 ? Colors.red.shade50 : Colors.green.shade50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: due > 0 ? Colors.red.shade200 : Colors.green.shade200,
                  width: 1.5,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  children: [
                    Text(
                      "Payment Summary",
                      style: TextStyle(
                        fontSize: 19.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    _summaryRow(
                      context,
                      "Total Rent",
                      CurrencyUtils.format(rent),
                    ),
                    _summaryRow(
                      context,
                      "Paid",
                      CurrencyUtils.format(paid),
                      color: Colors.green.shade700,
                    ),
                    const Divider(height: 28),
                    _summaryRow(
                      context,
                      "Pending Amount",
                      CurrencyUtils.format(due),
                      color: due > 0
                          ? Colors.red.shade700
                          : Colors.green.shade700,
                      bold: true,
                      size: 22.sp,
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16.h),
            TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PaymentHistoryScreen(tenant: tenant),
                  ),
                );
              },
              icon: Icon(Icons.history_rounded, size: 20.sp),
              label: Text(
                "View Payment History",
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
              ),
              style: TextButton.styleFrom(
                foregroundColor: context.colors.primaryColor,
                padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
              ),
            ),
            SizedBox(height: 24.h),

            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete_forever_rounded,
                      color: Colors.red,
                    ),
                    label: const Text(
                      "Delete",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      padding: EdgeInsets.symmetric(vertical: 18.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onCheckout,
                    icon: const Icon(
                      Icons.outbound_rounded,
                      color: Colors.white,
                    ),
                    label: const Text(
                      "Checkout",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: EdgeInsets.symmetric(vertical: 18.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),

            // Generate Receipt Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  try {
                    final pdfBytes = await ReceiptService.generateReceipt(
                      tenant: tenant,
                      amountPaid: paid,
                      paymentDate: DateTime.now(),
                      receiptNumber:
                          "REC-${DateTime.now().millisecondsSinceEpoch}",
                      paymentMethod: "Cash",
                    );

                    // Show share options
                    showModalBottomSheet(
                      context: context,
                      builder: (ctx) => SafeArea(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              leading: Icon(
                                Icons.print,
                                color: context.colors.primaryColor,
                              ),
                              title: Text("Print Receipt"),
                              onTap: () async {
                                Navigator.pop(ctx);
                                await ReceiptService.printReceipt(pdfBytes);
                              },
                            ),
                            ListTile(
                              leading: Icon(Icons.share, color: Colors.green),
                              title: Text("Share via WhatsApp / Other"),
                              onTap: () async {
                                Navigator.pop(ctx);
                                await ReceiptService.shareReceipt(
                                  pdfBytes: pdfBytes,
                                  tenantName: tenant.name,
                                  message:
                                      'Rent Receipt for ${tenant.name} - ${tenant.propertyName}',
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Error generating receipt: $e")),
                    );
                  }
                },
                icon: const Icon(
                  Icons.receipt_long_rounded,
                  color: Colors.white,
                ),
                label: const Text(
                  "Generate Receipt",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colors.primaryColor,
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
                label: const Text(
                  "Close",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 18.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            SizedBox(height: 12.h),
            if (due > 0 && paymentStatus != 'Pending')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onReminder,
                  icon: const Icon(Icons.send_rounded),
                  label: Text("Send Reminder"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: paymentStatus == "Overdue"
                        ? Colors.red.shade600
                        : context.colors.primaryColor,
                    padding: EdgeInsets.symmetric(vertical: 18.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 6,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPairedInfo(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
    bool alignEnd = false,
  }) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: alignEnd
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          children: [
            if (!alignEnd)
              Icon(icon, color: context.colors.primaryColor, size: 20.sp),
            if (!alignEnd) SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                color: context.colors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (alignEnd) SizedBox(width: 8.w),
            if (alignEnd)
              Icon(icon, color: context.colors.primaryColor, size: 20.sp),
          ],
        ),
        SizedBox(height: 6.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: valueColor ?? context.colors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildOccupantItem(BuildContext context, String name, String details) {
    return _buildInfoRow(context, name, details, Icons.people_alt_rounded);
  }

  Widget _buildFixedBillItem(BuildContext context, String name, double amount) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: context.colors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.colors.divider),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              name,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: context.colors.textPrimary,
              ),
            ),
            Text(
              CurrencyUtils.format(amount),
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: context.colors.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentItem(BuildContext context, String url) {
    final fileName = url.split('/').last;
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: InkWell(
        onTap: () {
          // Open document logic
        },
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: context.colors.primaryColor.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: context.colors.primaryColor.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.description_rounded,
                color: context.colors.primaryColor,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  fileName,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: context.colors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                Icons.open_in_new_rounded,
                size: 18.sp,
                color: context.colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: context.colors.primaryColor, size: 24.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: context.colors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: context.colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    BuildContext context,
    String label,
    String value, {
    Color? color,
    bool bold = false,
    double? size,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: size ?? 15.sp,
              fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              color: color ?? context.colors.textPrimary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: size ?? 15.sp,
              fontWeight: FontWeight.bold,
              color: color ?? context.colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Paid':
        return Colors.green;
      case 'Due':
        return Colors.blue;
      case 'Overdue':
        return Colors.red;
      case 'Pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
