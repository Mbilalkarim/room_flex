// lib/features/tenant/presentation/view/tenant_payments_screen.dart

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:shimmer/shimmer.dart';
import 'package:room_flex/configs/utils/settings_provider.dart';
import 'package:room_flex/features/dashboard/presentation/provider/payment_provider.dart';
import 'package:room_flex/features/dashboard/data/models/payment_model.dart'
    as model;
import 'package:room_flex/configs/utils/currency_utils.dart';
import 'package:provider/provider.dart';

class TenantPaymentsHistoryScreen extends StatefulWidget {
  static String route = "/TenantPaymentsScreen";
  const TenantPaymentsHistoryScreen({super.key});

  @override
  State<TenantPaymentsHistoryScreen> createState() =>
      _TenantPaymentsHistoryScreenState();
}

class _TenantPaymentsHistoryScreenState
    extends State<TenantPaymentsHistoryScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;
  final bool _isLoading = true;
  List<model.Payment> payments = [];
  List<String> properties = [];
  List<String> months = [];
  String? _startMonth;
  String? _endMonth;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    context.read<PaymentProvider>().fetchPayments(refresh: true);
  }

  void _extractFilters(List<model.Payment> payments) {
    properties =
        payments
            .where((p) => p.propertyName != null)
            .map((p) => p.propertyName!)
            .toSet()
            .toList()
          ..sort();

    final monthSet = payments
        .where((p) => p.dueDate != null || p.createdAt != null)
        .map((p) {
          final date = p.dueDate ?? p.createdAt!;
          return DateFormat('MMM yyyy').format(date);
        })
        .toSet();
    months = monthSet.toList();
    months.sort(
      (a, b) => DateFormat(
        'MMM yyyy',
      ).parse(a).compareTo(DateFormat('MMM yyyy').parse(b)),
    );
  }

  List<model.Payment> _getFilteredPayments(
    List<model.Payment> payments, {
    required String property,
  }) {
    var list = payments;
    if (property != 'All') {
      list = list.where((p) => p.propertyName == property).toList();
    }

    if (_startMonth != null) {
      final start = DateFormat('MMM yyyy').parse(_startMonth!);
      list = list.where((p) {
        final date = p.dueDate ?? p.createdAt;
        return date != null && !date.isBefore(start);
      }).toList();
    }
    if (_endMonth != null) {
      final end = DateFormat(
        'MMM yyyy',
      ).parse(_endMonth!).add(const Duration(days: 31));
      list = list.where((p) {
        final date = p.dueDate ?? p.createdAt;
        return date != null && date.isBefore(end);
      }).toList();
    }
    return list;
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PaymentProvider>(
      builder: (context, provider, _) {
        final allPayments = provider.payments;
        _extractFilters(allPayments);

        if (_tabController == null ||
            _tabController!.length != properties.length + 1) {
          _tabController?.dispose();
          _tabController = TabController(
            length: properties.length + 1,
            vsync: this,
          );
        }

        return Scaffold(
          backgroundColor: context.colors.scaffoldBackground,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(allPayments.length),
                _buildDateFilterBar(),
                if (!provider.isLoading) _buildTabBar(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => provider.fetchPayments(refresh: true),
                    color: context.colors.primaryColor,
                    child: provider.isLoading
                        ? _buildShimmer()
                        : TabBarView(
                            controller: _tabController,
                            physics: const BouncingScrollPhysics(),
                            children: List.generate(
                              properties.length + 1,
                              (i) => _buildList(
                                _getFilteredPayments(
                                  allPayments,
                                  property: i == 0 ? 'All' : properties[i - 1],
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(int totalCount) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: context.colors.cardBackground,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(
                Icons.arrow_back_rounded,
                color: context.colors.textPrimary,
                size: 24.sp,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "My Payments",
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w900,
                    color: context.colors.textPrimary,
                  ),
                ),
                Text(
                  "$totalCount payments recorded",
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateFilterBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue: _startMonth,
              hint: Text(
                "From Month",
                style: TextStyle(color: context.colors.textSecondary),
              ),
              decoration: _filterDecoration(),
              items: [null, ...months]
                  .map(
                    (m) => DropdownMenuItem(
                      value: m,
                      child: Text(m ?? "Any", overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _startMonth = v),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue: _endMonth,
              hint: Text(
                "To Month",
                style: TextStyle(color: context.colors.textSecondary),
              ),
              decoration: _filterDecoration(),
              items: [null, ...months]
                  .map(
                    (m) => DropdownMenuItem(
                      value: m,
                      child: Text(m ?? "Any", overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _endMonth = v),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _filterDecoration() => InputDecoration(
    filled: true,
    fillColor: context.colors.cardBackground,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(color: context.colors.divider),
    ),
    contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
  );

  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicator: BoxDecoration(
          gradient: LinearGradient(
            colors: [context.colors.primaryColor, context.colors.secondary],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: context.colors.textSecondary,
        labelStyle: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
        tabs: ['All', ...properties].map((p) => Tab(text: p)).toList(),
      ),
    );
  }

  Widget _buildList(List<model.Payment> list) {
    if (list.isEmpty) return _buildEmptyState();
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 100.h),
      itemCount: list.length,
      itemBuilder: (_, i) => _TenantPaymentCard(
        payment: list[i],
        onTap: () => _showPaymentDetails(list[i]),
      ),
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      padding: EdgeInsets.all(20.w),
      itemCount: 8,
      itemBuilder: (_, i) => Padding(
        padding: EdgeInsets.only(bottom: 16.h),
        child: Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            height: 100.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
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
              color: context.colors.primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_rounded,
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
          SizedBox(height: 12.h),
          Text(
            "Try adjusting filters",
            style: TextStyle(
              fontSize: 15.sp,
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _showPaymentDetails(model.Payment payment) {
    final statusColor = _getStatusColor(context, payment.status);

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.85),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.88,
          ),
          decoration: BoxDecoration(
            color: context.colors.scaffoldBackground,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 40,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.receipt_rounded,
                        color: Colors.white,
                        size: 28.sp,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            payment.propertyName ?? "Unknown Property",
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            payment.dueDate != null
                                ? DateFormat(
                                    'MMM yyyy',
                                  ).format(payment.dueDate!)
                                : "N/A",
                            style: TextStyle(
                              fontSize: 18.sp,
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
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(28.w),
                  child: Column(
                    children: [
                      Center(
                        child: Text(
                          CurrencyUtils.format(payment.amount),
                          style: TextStyle(
                            fontSize: 34.sp,
                            fontWeight: FontWeight.w900,
                            color: statusColor,
                          ),
                        ),
                      ),
                      SizedBox(height: 28.h),
                      _DetailRow(
                        "Status",
                        _getStatusText(payment.status),
                        Icons.info_rounded,
                        statusColor,
                      ),
                      _DetailRow(
                        "Due Date",
                        payment.dueDate != null
                            ? DateFormat('dd MMM yyyy').format(payment.dueDate!)
                            : "N/A",
                        Icons.calendar_today_rounded,
                        Colors.orange,
                      ),
                      if (payment.paymentDate != null)
                        _DetailRow(
                          "Paid On",
                          DateFormat(
                            'dd MMM yyyy',
                          ).format(payment.paymentDate!),
                          Icons.check_circle_rounded,
                          Colors.green,
                        ),
                      if (payment.proofUrl != null) ...[
                        SizedBox(height: 28.h),
                        Text(
                          "Payment Proof",
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        GestureDetector(
                          onTap: () =>
                              _openImageGallery([payment.proofUrl!], 0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: _buildImage(payment.proofUrl!),
                          ),
                        ),
                      ],
                      if (payment.status == 'due' ||
                          payment.status == 'overdue')
                        Padding(
                          padding: EdgeInsets.only(top: 32.h),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: Icon(Icons.cloud_upload_rounded),
                              label: Text(
                                "Upload Payment Proof",
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: context.colors.primaryColor,
                                padding: EdgeInsets.symmetric(vertical: 18.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                elevation: 10,
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                                _showUploadProofDialog(payment);
                              },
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

  Widget _buildImage(String path) {
    if (path.startsWith('http')) {
      return Image.network(path, fit: BoxFit.cover);
    } else {
      return Image.file(File(path), fit: BoxFit.cover);
    }
  }

  void _showUploadProofDialog(model.Payment payment) {
    List<String> tempImages = [];

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            backgroundColor: context.colors.scaffoldBackground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            title: Row(
              children: [
                Icon(
                  Icons.cloud_upload_rounded,
                  color: context.colors.primaryColor,
                ),
                SizedBox(width: 12.w),
                Text(
                  "Upload Payment Proof",
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Upload screenshot of payment receipt",
                  style: TextStyle(
                    fontSize: 15.sp,
                    color: context.colors.textSecondary,
                  ),
                ),
                SizedBox(height: 20.h),
                InkWell(
                  onTap: () async {
                    final XFile? image = await _picker.pickImage(
                      source: ImageSource.gallery,
                    );
                    if (image != null) {
                      setState(() {
                        tempImages.add(image.path);
                      });
                    }
                  },
                  child: Container(
                    height: 120.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: context.colors.cardBackground,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: context.colors.primaryColor.withValues(
                          alpha: 0.4,
                        ),
                        style: BorderStyle.solid,
                        width: 2,
                      ),
                    ),
                    child: tempImages.isEmpty
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_a_photo_rounded,
                                size: 40.sp,
                                color: context.colors.primaryColor.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                "Tap to add photo",
                                style: TextStyle(
                                  color: context.colors.textSecondary,
                                ),
                              ),
                            ],
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: _buildImage(tempImages.last),
                          ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  "Cancel",
                  style: TextStyle(color: context.colors.textSecondary),
                ),
              ),
              ElevatedButton(
                onPressed: tempImages.isEmpty
                    ? null
                    : () async {
                        final provider = context.read<PaymentProvider>();
                        if (tempImages.isNotEmpty) {
                          // This will require adding uploadPaymentProof to provider
                          // For now, let's keep it consistent while I update provider next
                          await provider.uploadPaymentProof(
                            payment.id,
                            tempImages.first,
                          );

                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 12.w),
                                    Text("Proof uploaded! Awaiting approval"),
                                  ],
                                ),
                                backgroundColor: Colors.orange,
                              ),
                            );
                          }
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  disabledBackgroundColor: Colors.orange.withValues(alpha: 0.4),
                ),
                child: Text(
                  "Submit Proof",
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openImageGallery(List<String> images, int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          body: PhotoViewGallery.builder(
            itemCount: images.length,
            builder: (_, i) => PhotoViewGalleryPageOptions(
              imageProvider: _getImageProvider(images[i]),
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 4,
            ),
            pageController: PageController(initialPage: index),
          ),
        ),
      ),
    );
  }

  ImageProvider _getImageProvider(String path) {
    if (path.startsWith('http')) {
      return NetworkImage(path);
    } else {
      return FileImage(File(path));
    }
  }

  Color _getStatusColor(BuildContext context, String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'overdue':
        return Colors.red;
      case 'due':
        return context.colors.primaryColor;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return "Paid";
      case 'pending':
        return "Pending Approval";
      case 'overdue':
        return "Overdue";
      case 'due':
        return "Due";
      case 'rejected':
        return "Rejected";
      default:
        return status[0].toUpperCase() + status.substring(1);
    }
  }
}

class _TenantPaymentCard extends StatelessWidget {
  final model.Payment payment;
  final VoidCallback onTap;

  const _TenantPaymentCard({required this.payment, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(context, payment.status);
    final hasProof = payment.proofUrl != null;

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  context.colors.cardBackground,
                  statusColor.withValues(alpha: 0.08),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: statusColor.withValues(alpha: 0.4),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: statusColor.withValues(alpha: 0.15),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            payment.propertyName ?? "Unknown Property",
                            style: TextStyle(
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w800,
                              color: context.colors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            "${CurrencyUtils.format(payment.amount)} • ${payment.dueDate != null ? DateFormat('MMM yyyy').format(payment.dueDate!) : 'N/A'}",
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: context.colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        _getStatusText(payment.status),
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      payment.status.toLowerCase() == 'paid'
                          ? "Paid: ${payment.paymentDate != null ? DateFormat('dd MMM yyyy').format(payment.paymentDate!) : 'N/A'}"
                          : "Due: ${payment.dueDate != null ? DateFormat('dd MMM yyyy').format(payment.dueDate!) : 'N/A'}",
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: context.colors.textSecondary.withValues(
                          alpha: 0.9,
                        ),
                      ),
                    ),
                    if (hasProof)
                      Row(
                        children: [
                          Icon(
                            Icons.attach_file_rounded,
                            size: 16.sp,
                            color: context.colors.textSecondary,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            "Proof Attached",
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: context.colors.textSecondary,
                            ),
                          ),
                        ],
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

  Color _getStatusColor(BuildContext context, String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'overdue':
        return Colors.red;
      case 'due':
        return context.colors.primaryColor;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return "Paid";
      case 'pending':
        return "Pending Approval";
      case 'overdue':
        return "Overdue";
      case 'due':
        return "Due";
      case 'rejected':
        return "Rejected";
      default:
        return status[0].toUpperCase() + status.substring(1);
    }
  }
}

class _DetailRow extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;

  const _DetailRow(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: [
          Icon(icon, size: 24.sp, color: color),
          SizedBox(width: 16.w),
          Text(
            "$label:",
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: context.colors.textSecondary,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
                color: context.colors.textPrimary,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
