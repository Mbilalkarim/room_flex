// lib/features/payments/presentation/view/payments_screen.dart

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/configs/common_widgets/app_list_header.dart';
import 'package:room_flex/features/dashboard/data/models/payment_model.dart';
import 'package:room_flex/features/dashboard/presentation/provider/payment_provider.dart';
import 'package:room_flex/configs/networking/api_response.dart';
import 'package:room_flex/configs/utils/settings_provider.dart';

enum FilterType { tenant, room, property }

class PaymentsScreen extends StatefulWidget {
  static String route = "/PaymentsScreen";
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  FilterType _filterType = FilterType.tenant;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _searchController.addListener(
      () => setState(() => _searchQuery = _searchController.text),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PaymentProvider>().fetchPayments(refresh: true);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Payment> _filterPayments(List<Payment> allPayments) {
    if (_searchQuery.isEmpty) return allPayments;

    final q = _searchQuery.toLowerCase();
    return allPayments.where((p) {
      switch (_filterType) {
        case FilterType.tenant:
          return (p.tenantName ?? "").toLowerCase().contains(q);
        case FilterType.room:
          return "-".toLowerCase().contains(
            q,
          ); // We don't have room number in Payment model yet, but model can be updated.
        case FilterType.property:
          return (p.propertyName ?? "").toLowerCase().contains(q);
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PaymentProvider>(
      builder: (context, paymentProvider, _) {
        final allPayments = paymentProvider.payments;
        final filteredList = _filterPayments(allPayments);

        // Calculate Summary Stats
        double totalCollected = 0;
        double totalDue = 0;
        int pendingRequests = 0;

        for (var p in allPayments) {
          if (p.status.toLowerCase() == "paid") totalCollected += p.amount;
          if (p.status.toLowerCase() == "pending") pendingRequests++;
          if (p.isOverdue || p.status.toLowerCase() == "due") {
            totalDue += p.amount;
          }
        }

        return Scaffold(
          backgroundColor: context.colors.scaffoldBackground,
          body: Column(
            children: [
              AppListHeader(
                title: "Payments",
                searchHint: "Search ${_filterType.name}...",
                onSearchChanged: (value) {
                  setState(() => _searchQuery = value);
                },
                additionalActions: [
                  IconButton(
                    icon: Icon(
                      Icons.filter_list_rounded,
                      color: context.colors.textPrimary,
                      size: 24.sp,
                    ),
                    onPressed: () {
                      final nextIndex =
                          (_filterType.index + 1) % FilterType.values.length;
                      setState(
                        () => _filterType = FilterType.values[nextIndex],
                      );
                    },
                  ),
                ],
              ),
              // Summary Card
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
                child: Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [context.colors.primaryColor, Color(0xFF6A1B9A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: context.colors.primaryColor.withValues(
                          alpha: 0.3,
                        ),
                        blurRadius: 12,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSummaryItem(
                        "Pending",
                        pendingRequests.toString(),
                        Icons.pending_actions_rounded,
                        Colors.orange,
                      ),
                      Container(width: 1, height: 40.h, color: Colors.white24),
                      _buildSummaryItem(
                        "Overdue",
                        CurrencyUtils.format(totalDue),
                        Icons.warning_rounded,
                        Colors.redAccent,
                      ),
                      Container(width: 1, height: 40.h, color: Colors.white24),
                      _buildSummaryItem(
                        "Collected",
                        CurrencyUtils.format(totalCollected),
                        Icons.check_circle_rounded,
                        Colors.greenAccent,
                      ),
                    ],
                  ),
                ),
              ),
              // Tab Bar
              Container(
                margin: EdgeInsets.symmetric(horizontal: 20.w),
                decoration: BoxDecoration(
                  color: context.colors.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TabBar(
                  controller: _tabController,
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        context.colors.primaryColor,
                        context.colors.secondary,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.white,
                  unselectedLabelColor: context.colors.textSecondary,
                  labelStyle: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                  ),
                  tabs: const [
                    Tab(text: "All"),
                    Tab(text: "Paid"),
                    Tab(text: "Pending"),
                    Tab(text: "Due"),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              // Tab Content
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => paymentProvider.fetchPayments(refresh: true),
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildList(filteredList, context), // All
                      _buildList(
                        filteredList
                            .where((p) => p.status.toLowerCase() == "paid")
                            .toList(),
                        context,
                      ), // Paid
                      _buildList(
                        filteredList
                            .where((p) => p.status.toLowerCase() == "pending")
                            .toList(),
                        context,
                      ), // Pending
                      _buildList(
                        filteredList
                            .where(
                              (p) =>
                                  p.status.toLowerCase() == "due" ||
                                  p.isOverdue,
                            )
                            .toList(),
                        context,
                      ), // Due
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 16.sp),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildList(List<Payment> list, BuildContext context) {
    if (list.isEmpty) return _buildEmptyState();

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      itemCount: list.length,
      itemBuilder: (context, i) => _PaymentCard(
        payment: list[i],
        onTap: () => _showPaymentDialog(context, list[i]),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(40.w),
            decoration: BoxDecoration(
              color: context.colors.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.payments_rounded,
              size: 80.sp,
              color: context.colors.primaryColor,
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            "No Payments Found",
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w900,
              color: context.colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  void _showPaymentDialog(BuildContext context, Payment payment) {
    Color statusColor;
    final status = payment.status.toLowerCase();
    if (status == "paid") {
      statusColor = Colors.green;
    } else if (status == "pending") {
      statusColor = Colors.orange;
    } else if (payment.isOverdue || status == "overdue") {
      statusColor = Colors.red;
    } else {
      statusColor = context.colors.primaryColor; // Due
    }

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          decoration: BoxDecoration(
            color: context.colors.scaffoldBackground,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(28.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [statusColor, statusColor.withValues(alpha: 0.8)],
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Colors.white24,
                      child: Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 32.sp,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            payment.tenantName ?? "Unknown Tenant",
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            CurrencyUtils.format(payment.amount),
                            style: TextStyle(
                              fontSize: 34.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 28.sp,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(28.w),
                  child: Column(
                    children: [
                      _InfoRow(
                        "Type",
                        payment.type.toUpperCase(),
                        Icons.category_rounded,
                        Colors.blue,
                      ),
                      _InfoRow(
                        "Property",
                        payment.propertyName ?? "-",
                        Icons.apartment_rounded,
                        Colors.purple,
                      ),
                      _InfoRow(
                        "Status",
                        payment.status.toUpperCase(),
                        Icons.info_outline_rounded,
                        statusColor,
                      ),

                      SizedBox(height: 32.h),

                      if (payment.status.toLowerCase() == "pending") ...[
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(vertical: 16.h),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: () async {
                                  final provider = context
                                      .read<PaymentProvider>();
                                  final res = await provider.verifyPayment(
                                    payment.id,
                                    "approve",
                                  );
                                  if (context.mounted) {
                                    Navigator.pop(context);
                                    if (res.status == Status.success) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text("Payment Approved"),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    }
                                  }
                                },
                                child: const Text("Approve"),
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  side: const BorderSide(color: Colors.red),
                                  padding: EdgeInsets.symmetric(vertical: 16.h),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: () async {
                                  final provider = context
                                      .read<PaymentProvider>();
                                  await provider.verifyPayment(
                                    payment.id,
                                    "reject",
                                  );
                                  if (context.mounted) Navigator.pop(context);
                                },
                                child: const Text("Reject"),
                              ),
                            ),
                          ],
                        ),
                      ] else if (payment.status.toLowerCase() != "paid")
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            icon: const Icon(
                              Icons.notifications_active_rounded,
                            ),
                            label: const Text("Send Reminder"),
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Reminder Sent!")),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 16.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _InfoRow(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20.sp),
          ),
          SizedBox(width: 16.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: context.colors.textSecondary,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: context.colors.textPrimary,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  final Payment payment;
  final VoidCallback onTap;

  const _PaymentCard({required this.payment, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    final status = payment.status.toLowerCase();
    if (status == "paid") {
      statusColor = Colors.green;
    } else if (status == "pending") {
      statusColor = Colors.orange;
    } else if (payment.isOverdue || status == "overdue") {
      statusColor = Colors.red;
    } else {
      statusColor = context.colors.primaryColor;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: context.colors.cardBackground,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: statusColor.withOpacity(0.5),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: statusColor.withOpacity(0.1),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: statusColor.withOpacity(0.2),
                  child: Icon(Icons.payments_outlined, color: statusColor),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        payment.tenantName ?? "Anonymous",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                          color: context.colors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        "${payment.type.toUpperCase()} • ${CurrencyUtils.format(payment.amount)}",
                        style: TextStyle(
                          color: context.colors.textSecondary,
                          fontSize: 13.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    payment.status.toUpperCase(),
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
