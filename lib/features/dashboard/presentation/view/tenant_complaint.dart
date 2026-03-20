import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:shimmer/shimmer.dart';
import 'package:room_flex/features/dashboard/presentation/provider/complaint_provider.dart';
import 'package:room_flex/features/dashboard/data/models/complaint_model.dart'
    as model;
import 'package:room_flex/features/auth/presentation/provider/auth_provider.dart';
import 'package:room_flex/features/tenant_management/presentation/provider/tenant_management_provider.dart';
import 'package:provider/provider.dart';

class TenantComplaintsScreen extends StatefulWidget {
  static String route = "/TenantComplaintsScreen";
  const TenantComplaintsScreen({super.key});

  @override
  State<TenantComplaintsScreen> createState() => _TenantComplaintsScreenState();
}

class _TenantComplaintsScreenState extends State<TenantComplaintsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ComplaintProvider>().fetchComplaints(refresh: true);
    });
  }

  void _showFileComplaintDialog({required BuildContext context}) {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    String selectedCategory = 'Maintenance';
    String title = '';
    String description = '';
    List<String> selectedImages = [];

    final authProvider = context.read<AuthProvider>();
    final tenantProvider = context.read<TenantProvider>();

    // Attempt to auto-fill property/room info
    String propertyName = "General";
    String roomInfo = "N/A";

    final myTenants = tenantProvider.tenants
        .where((t) => t.phone == authProvider.user?.phone)
        .toList();
    if (myTenants.isNotEmpty) {
      propertyName = myTenants.first.propertyName;
      roomInfo =
          "${myTenants.first.roomName} • ${myTenants.first.floorName ?? ''}";
    }

    final categories = [
      'Maintenance',
      'Cleaning',
      'Security',
      'Connectivity',
      'Urgent',
      'Electricity',
      'Plumbing',
      'Other',
    ];

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.all(20.w),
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
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: EdgeInsets.fromLTRB(28.w, 28.h, 28.w, 20.h),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          context.colors.primaryColor,
                          context.colors.secondary,
                        ],
                      ),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(14.w),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.add_alert_rounded,
                            color: Colors.white,
                            size: 28.sp,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Text(
                            "File New Complaint",
                            style: TextStyle(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -0.5,
                            ),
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
                      child: Form(
                        key: formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Property Info (Auto-filled in real app)
                            Container(
                              padding: EdgeInsets.all(20.w),
                              decoration: BoxDecoration(
                                color: context.colors.cardBackground,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: context.colors.divider,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.home_rounded,
                                    color: context.colors.primaryColor,
                                    size: 24.sp,
                                  ),
                                  SizedBox(width: 12.w),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        propertyName,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15.sp,
                                        ),
                                      ),
                                      Text(
                                        roomInfo,
                                        style: TextStyle(
                                          color: context.colors.textSecondary,
                                          fontSize: 13.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 24.h),

                            // Title Field
                            TextFormField(
                              decoration: InputDecoration(
                                labelText: "Complaint Title",
                                hintText: "e.g., AC Not Cooling",
                                prefixIcon: Icon(Icons.title_rounded),
                                filled: true,
                                fillColor: context.colors.cardBackground,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide(
                                    color: context.colors.divider,
                                  ),
                                ),
                              ),
                              validator: (v) => v?.trim().isEmpty ?? true
                                  ? "Title required"
                                  : null,
                              onChanged: (v) => title = v,
                            ),

                            SizedBox(height: 20.h),

                            // Category Dropdown
                            DropdownButtonFormField<String>(
                              initialValue: selectedCategory,
                              decoration: InputDecoration(
                                labelText: "Category",
                                prefixIcon: Icon(Icons.category_rounded),
                                filled: true,
                                fillColor: context.colors.cardBackground,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide(
                                    color: context.colors.divider,
                                  ),
                                ),
                              ),
                              items: categories
                                  .map(
                                    (cat) => DropdownMenuItem(
                                      value: cat,
                                      child: Text(cat),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) => selectedCategory = v!,
                            ),

                            SizedBox(height: 20.h),

                            // Description Field
                            TextFormField(
                              maxLines: 5,
                              decoration: InputDecoration(
                                labelText: "Description",
                                hintText: "Describe the issue in detail...",
                                alignLabelWithHint: true,
                                prefixIcon: Padding(
                                  padding: EdgeInsets.only(bottom: 80.h),
                                  child: Icon(Icons.description_rounded),
                                ),
                                filled: true,
                                fillColor: context.colors.cardBackground,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide(
                                    color: context.colors.divider,
                                  ),
                                ),
                              ),
                              validator: (v) => v?.trim().isEmpty ?? true
                                  ? "Description required"
                                  : null,
                              onChanged: (v) => description = v,
                            ),

                            SizedBox(height: 24.h),

                            // Attach Photos (Optional)
                            if (selectedImages.isNotEmpty)
                              Padding(
                                padding: EdgeInsets.only(bottom: 16.h),
                                child: SizedBox(
                                  height: 100.h,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: selectedImages.length,
                                    separatorBuilder: (_, __) =>
                                        SizedBox(width: 8.w),
                                    itemBuilder: (context, index) => Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          child: Image.file(
                                            File(selectedImages[index]),
                                            width: 100.w,
                                            height: 100.h,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        Positioned(
                                          top: 4,
                                          right: 4,
                                          child: GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                selectedImages.removeAt(index);
                                              });
                                            },
                                            child: Container(
                                              padding: EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                color: Colors.black.withValues(
                                                  alpha: 0.5,
                                                ),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(
                                                Icons.close,
                                                size: 16.sp,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                            InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () async {
                                final XFile? image = await _picker.pickImage(
                                  source: ImageSource.gallery,
                                );
                                if (image != null) {
                                  setState(() {
                                    selectedImages.add(image.path);
                                  });
                                }
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  vertical: 16.h,
                                  horizontal: 20.w,
                                ),
                                decoration: BoxDecoration(
                                  color: context.colors.cardBackground,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: context.colors.primaryColor
                                        .withValues(alpha: 0.4),
                                    style: BorderStyle.solid,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.photo_camera_rounded,
                                      color: context.colors.primaryColor,
                                    ),
                                    SizedBox(width: 12.w),
                                    Text(
                                      "Add Photos (Optional)",
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        color: context.colors.textPrimary,
                                      ),
                                    ),
                                    Spacer(),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: context.colors.textSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            SizedBox(height: 32.h),

                            // Submit Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () async {
                                  if (formKey.currentState!.validate()) {
                                    final complaintProvider = context
                                        .read<ComplaintProvider>();

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Filing complaint..."),
                                      ),
                                    );

                                    final success = await complaintProvider
                                        .fileComplaint(
                                          title: title,
                                          category: selectedCategory,
                                          description: description,
                                          images: selectedImages
                                              .map((path) => File(path))
                                              .toList(),
                                        );

                                    if (success) {
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            "Complaint filed successfully!",
                                          ),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    } else {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            complaintProvider.errorMessage ??
                                                "Failed to file complaint",
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: context.colors.primaryColor,
                                  padding: EdgeInsets.symmetric(vertical: 18.h),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  elevation: 8,
                                  shadowColor: context.colors.primaryColor
                                      .withValues(alpha: 0.4),
                                ),
                                child: Text(
                                  "Submit Complaint",
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'resolved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    return status.replaceAll('_', ' ').toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.scaffoldBackground,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showFileComplaintDialog(context: context);
        },
        backgroundColor: context.colors.primaryColor,
        icon: Icon(Icons.add_rounded, size: 24.sp),
        label: Text(
          "File Complaint",
          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800),
        ),
        elevation: 12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      body: SafeArea(
        child: Consumer<ComplaintProvider>(
          builder: (context, provider, _) {
            return Column(
              children: [
                _buildHeader(provider.complaints.length),
                _buildTabBar(provider),
                Expanded(
                  child: provider.isLoading
                      ? _buildShimmerList()
                      : RefreshIndicator(
                          onRefresh: () =>
                              provider.fetchComplaints(refresh: true),
                          color: context.colors.primaryColor,
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _buildComplaintsList(provider, null),
                              _buildComplaintsList(provider, 'pending'),
                              _buildComplaintsList(provider, 'in_progress'),
                              _buildComplaintsList(provider, 'resolved'),
                            ],
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(int totalComplaints) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
      decoration: BoxDecoration(
        color: context.colors.scaffoldBackground,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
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
                  "My Complaints",
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w900,
                    color: context.colors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  "$totalComplaints total complaints",
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: context.colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(ComplaintProvider provider) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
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
        tabs: [
          Tab(text: "All (${provider.complaints.length})"),
          Tab(
            text:
                "Pending (${provider.complaints.where((c) => c.status.toLowerCase() == 'pending').length})",
          ),
          Tab(
            text:
                "Active (${provider.complaints.where((c) => c.status.toLowerCase() == 'in_progress').length})",
          ),
          Tab(
            text:
                "Closed (${provider.complaints.where((c) => c.status.toLowerCase() == 'resolved').length})",
          ),
        ],
      ),
    );
  }

  Widget _buildComplaintsList(
    ComplaintProvider provider,
    String? filterStatus,
  ) {
    final filteredComplaints = filterStatus == null
        ? provider.complaints
        : provider.complaints
              .where((c) => c.status.toLowerCase() == filterStatus)
              .toList();

    if (filteredComplaints.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 100.h),
      itemCount: filteredComplaints.length,
      itemBuilder: (context, index) {
        return _ComplaintCard(
          complaint: filteredComplaints[index],
          onTap: () => _showComplaintDetails(filteredComplaints[index]),
        );
      },
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: EdgeInsets.all(20.w),
      itemCount: 6,
      itemBuilder: (_, index) => Padding(
        padding: EdgeInsets.only(bottom: 16.h),
        child: Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            height: 140.h,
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
              Icons.check_circle_outline_rounded,
              size: 80.sp,
              color: context.colors.primaryColor,
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            "No Complaints",
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w900,
              color: context.colors.textPrimary,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            "You haven't filed any complaints yet",
            style: TextStyle(
              fontSize: 15.sp,
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _showComplaintDetails(model.Complaint complaint) {
    final statusColor = _getStatusColor(complaint.status);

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
            children: [
              // Header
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
                        Icons.report_problem_rounded,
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
                            "Complaint #${complaint.id}",
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            _getStatusText(complaint.status),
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

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(28.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        complaint.title,
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w900,
                          color: context.colors.textPrimary,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: 24.h),

                      // Info Grid
                      _buildDetailRow(
                        Icons.category_rounded,
                        "Category",
                        complaint.category,
                      ),
                      _buildDetailRow(
                        Icons.calendar_today_rounded,
                        "Submitted",
                        complaint.formattedSubmitted,
                      ),
                      if (complaint.resolvedAt != null)
                        _buildDetailRow(
                          Icons.check_circle_rounded,
                          "Resolved",
                          complaint.formattedResolved,
                          isGreen: true,
                        ),

                      SizedBox(height: 24.h),
                      Divider(color: context.colors.divider),
                      SizedBox(height: 24.h),

                      // Description
                      Text(
                        "Description",
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: context.colors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        complaint.description,
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: context.colors.textPrimary,
                          height: 1.5,
                        ),
                      ),

                      if (complaint.adminRemarks != null) ...[
                        SizedBox(height: 24.h),
                        Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: Colors.blue.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.blue.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.admin_panel_settings_rounded,
                                    size: 16.sp,
                                    color: Colors.blue,
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    "Admin Remarks",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Colors.blue,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                complaint.adminRemarks!,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: context.colors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      if (complaint.imageUrls.isNotEmpty) ...[
                        SizedBox(height: 24.h),
                        Text(
                          "Attachments",
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: context.colors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        SizedBox(
                          height: 120.h,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: complaint.imageUrls.length,
                            separatorBuilder: (_, __) => SizedBox(width: 12.w),
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: () => _openImageGallery(
                                  complaint.imageUrls,
                                  index,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.network(
                                    complaint.imageUrls[index],
                                    width: 120.w,
                                    height: 120.h,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],

                      SizedBox(height: 40.h),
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

  Widget _buildDetailRow(
    IconData icon,
    String label,
    String value, {
    bool isGreen = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: context.colors.cardBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 20.sp,
              color: isGreen ? Colors.green : context.colors.textSecondary,
            ),
          ),
          SizedBox(width: 16.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: context.colors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: isGreen ? Colors.green : context.colors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ComplaintCard extends StatelessWidget {
  final model.Complaint complaint;
  final VoidCallback onTap;

  const _ComplaintCard({required this.complaint, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    IconData statusIcon;
    final status = complaint.status.toLowerCase();

    if (status == 'pending') {
      statusColor = Colors.orange;
      statusIcon = Icons.access_time_rounded;
    } else if (status == 'in_progress') {
      statusColor = Colors.blue;
      statusIcon = Icons.construction_rounded;
    } else if (status == 'resolved') {
      statusColor = Colors.green;
      statusIcon = Icons.check_circle_rounded;
    } else {
      statusColor = Colors.red;
      statusIcon = Icons.cancel_rounded;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 16,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(statusIcon, size: 14.sp, color: statusColor),
                        SizedBox(width: 6.w),
                        Text(
                          status.replaceAll('_', ' ').toUpperCase(),
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    DateFormat('MMM dd').format(complaint.createdAt),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Text(
                complaint.title,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                  color: context.colors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 6.h),
              Text(
                complaint.description,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: context.colors.textSecondary,
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 16.h),
              Divider(height: 1, color: context.colors.divider),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 14.sp,
                    color: context.colors.textSecondary,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    complaint.category,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: context.colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Spacer(),
                  if (complaint.imageUrls.isNotEmpty)
                    Row(
                      children: [
                        Icon(
                          Icons.attach_file,
                          size: 14.sp,
                          color: context.colors.textSecondary,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          "${complaint.imageUrls.length}",
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: context.colors.textSecondary,
                            fontWeight: FontWeight.w500,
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
    );
  }
}
