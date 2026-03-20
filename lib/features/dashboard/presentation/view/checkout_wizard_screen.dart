import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/utils/settings_provider.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/features/tenant_management/data/models/tenant_management_models.dart';
import 'package:room_flex/features/tenant_management/presentation/provider/tenant_management_provider.dart';
import 'package:room_flex/features/properties/presentation/provider/property_provider.dart';
import 'package:room_flex/configs/networking/api_response.dart';

class CheckoutWizardScreen extends StatefulWidget {
  static String route = "/CheckoutWizardScreen";
  final Tenant tenant;

  const CheckoutWizardScreen({super.key, required this.tenant});

  @override
  State<CheckoutWizardScreen> createState() => _CheckoutWizardScreenState();
}

class _CheckoutWizardScreenState extends State<CheckoutWizardScreen> {
  bool _rentCleared = false;
  bool _roomInspected = false;
  final Map<String, bool> _depositReturned = {};
  bool _ownerOverride = false;

  @override
  void initState() {
    super.initState();
    // Initialize deposit return status
    for (var deposit in widget.tenant.deposits) {
      _depositReturned[deposit.id] = deposit.isReturned;
    }
  }

  bool get _canCheckout {
    if (_ownerOverride) return true;

    final allDepositsReturned = _depositReturned.values.every((v) => v);
    return _rentCleared && _roomInspected && allDepositsReturned;
  }

  double get _pendingRent {
    return widget.tenant.rentAmount - widget.tenant.paidAmount;
  }

  int _daysRemainingInMonth() {
    final now = DateTime.now();
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);
    return lastDayOfMonth.day - now.day;
  }

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('dd MMM yyyy');

    return Scaffold(
      backgroundColor: context.colors.scaffoldBackground,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 140.h,
            backgroundColor: Colors.orange,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                "Checkout Wizard",
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.orange, Colors.deepOrange],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.logout_rounded,
                    size: 48.sp,
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tenant Info Card
                  Container(
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: context.colors.cardBackground,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30.sp,
                          backgroundImage: widget.tenant.image != null
                              ? NetworkImage(widget.tenant.image!)
                              : null,
                          child: widget.tenant.image == null
                              ? Text(
                                  widget.tenant.name[0],
                                  style: TextStyle(
                                    fontSize: 24.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : null,
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.tenant.name,
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                  color: context.colors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                "${widget.tenant.propertyName} • ${widget.tenant.roomName ?? 'N/A'}",
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: context.colors.textSecondary,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                "Since ${dateFormatter.format(widget.tenant.startDate)}",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: context.colors.textSecondary
                                      .withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Checkout Checklist
                  Text(
                    "Checkout Checklist",
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: context.colors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // Days Remaining Info Card
                  Container(
                    padding: EdgeInsets.all(16.w),
                    margin: EdgeInsets.only(bottom: 16.h),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.calendar_today,
                            color: Colors.blue,
                            size: 24.sp,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Current Month Progress",
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade900,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                "${_daysRemainingInMonth()} days remaining in ${DateFormat('MMMM yyyy').format(DateTime.now())}",
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: Colors.blue.shade700,
                                ),
                              ),
                              if (_pendingRent > 0)
                                Text(
                                  "Monthly rent status: ${widget.tenant.paymentStatus}",
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: widget.tenant.paymentStatus == 'Paid'
                                        ? Colors.green
                                        : Colors.red,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 1. Rent Cleared
                  _buildChecklistItem(
                    title: "Rent Cleared",
                    subtitle: _pendingRent > 0
                        ? "Pending: ${CurrencyUtils.format(_pendingRent)}"
                        : "All rent paid ✓",
                    icon: Icons.currency_rupee_rounded,
                    iconColor: _pendingRent > 0 ? Colors.red : Colors.green,
                    isChecked: _rentCleared,
                    onChanged: (val) =>
                        setState(() => _rentCleared = val ?? false),
                    warning: _pendingRent > 0,
                  ),

                  // 2. Room Inspected
                  _buildChecklistItem(
                    title: "Room Inspected",
                    subtitle: "Check for damages and missing items",
                    icon: Icons.search_rounded,
                    iconColor: Colors.blue,
                    isChecked: _roomInspected,
                    onChanged: (val) =>
                        setState(() => _roomInspected = val ?? false),
                  ),

                  // 3. Security Deposits
                  if (widget.tenant.deposits.isNotEmpty) ...[
                    SizedBox(height: 24.h),
                    Text(
                      "Security Deposits",
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: context.colors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      "Mark each deposit as returned",
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: context.colors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    ...widget.tenant.deposits.map((deposit) {
                      return _buildDepositItem(deposit);
                    }),
                  ],

                  // Legacy single deposit
                  if (widget.tenant.deposits.isEmpty &&
                      widget.tenant.securityDeposit > 0) ...[
                    SizedBox(height: 16.h),
                    _buildChecklistItem(
                      title: "Security Deposit Returned",
                      subtitle: CurrencyUtils.format(
                        widget.tenant.securityDeposit,
                      ),
                      icon: Icons.account_balance_wallet_rounded,
                      iconColor: Colors.purple,
                      isChecked: _depositReturned['legacy'] ?? false,
                      onChanged: (val) => setState(
                        () => _depositReturned['legacy'] = val ?? false,
                      ),
                    ),
                  ],

                  SizedBox(height: 24.h),

                  // Owner Override
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.amber.shade200),
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _ownerOverride,
                          onChanged: (val) =>
                              setState(() => _ownerOverride = val ?? false),
                          activeColor: Colors.amber.shade700,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Owner Override",
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber.shade900,
                                ),
                              ),
                              Text(
                                "Skip all checks and force checkout",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: Colors.amber.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 32.h),

                  // Complete Checkout Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _canCheckout ? _completeCheckout : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        disabledBackgroundColor: Colors.grey.shade300,
                        padding: EdgeInsets.symmetric(vertical: 18.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        "Complete Checkout",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  if (!_canCheckout)
                    Center(
                      child: Text(
                        "Complete all items or use Owner Override",
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required bool isChecked,
    required ValueChanged<bool?> onChanged,
    bool warning = false,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isChecked
              ? Colors.green.shade300
              : (warning ? Colors.red.shade200 : context.colors.divider),
          width: isChecked ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: context.colors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: warning
                        ? Colors.red.shade700
                        : context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Checkbox(
            value: isChecked,
            onChanged: onChanged,
            activeColor: Colors.green,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDepositItem(deposit) {
    final isReturned = _depositReturned[deposit.id] ?? false;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isReturned ? Colors.green.shade300 : context.colors.divider,
          width: isReturned ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.account_balance_wallet_rounded,
              color: Colors.purple,
              size: 24.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deposit.type,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: context.colors.textPrimary,
                  ),
                ),
                Text(
                  CurrencyUtils.format(deposit.amount),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
          ),
          Checkbox(
            value: isReturned,
            onChanged: (val) {
              setState(() => _depositReturned[deposit.id] = val ?? false);
              Provider.of<TenantProvider>(
                context,
                listen: false,
              ).updateDepositStatus(widget.tenant.id, deposit.id, val ?? false);
            },
            activeColor: Colors.green,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  void _completeCheckout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Confirm Checkout"),
        content: Text(
          "Are you sure you want to checkout ${widget.tenant.name}? This action cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              // 1. Checkout Tenant (API handles unit vacancy)
              final tenantProvider = Provider.of<TenantProvider>(
                context,
                listen: false,
              );

              tenantProvider.checkoutTenant(widget.tenant.id).then((response) {
                if (response.status == Status.success) {
                  // Refresh properties to reflect vacancy
                  Provider.of<PropertyProvider>(
                    context,
                    listen: false,
                  ).fetchProperties(refresh: true);

                  Navigator.pop(ctx); // Close dialog
                  Navigator.pop(context); // Close wizard

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "${widget.tenant.name} has been checked out",
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  Navigator.pop(ctx); // Close dialog
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(response.message ?? "Checkout Failed"),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: Text("Checkout", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
