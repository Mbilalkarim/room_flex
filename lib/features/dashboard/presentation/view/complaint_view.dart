// lib/features/complaints/presentation/view/complaints_screen.dart

import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:provider/provider.dart';
import 'package:room_flex/configs/networking/api_response.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:shimmer/shimmer.dart';
import 'package:room_flex/configs/common_widgets/sliver_page_header.dart';
import 'package:room_flex/features/dashboard/data/models/complaint_model.dart'
    as model;
import 'package:room_flex/features/dashboard/presentation/provider/complaint_provider.dart';

enum FilterType { tenant, room, property }

class ComplaintsScreen extends StatefulWidget {
  static String route = "/ComplaintsScreen";
  const ComplaintsScreen({super.key});

  @override
  State<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  FilterType _filterType = FilterType.tenant;
  model.ComplaintStatus? _selectedStatusFilter;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(
      () => setState(() => _searchQuery = _searchController.text.toLowerCase()),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ComplaintProvider>().fetchComplaints(refresh: true);
    });
  }

  List<model.Complaint> _filterComplaints(List<model.Complaint> allComplaints) {
    var list = allComplaints;

    if (_selectedStatusFilter != null) {
      list = list
          .where(
            (c) =>
                c.status.toLowerCase() ==
                _selectedStatusFilter!.name.toLowerCase(),
          )
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      list = list.where((c) {
        final q = _searchQuery;
        switch (_filterType) {
          case FilterType.tenant:
            return c.tenantName?.toLowerCase().contains(q) ?? false;
          case FilterType.room:
            return false; // Not in model yet
          case FilterType.property:
            return c.propertyName?.toLowerCase().contains(q) ?? false;
        }
      }).toList();
    }

    return list;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.scaffoldBackground,
      body: Consumer<ComplaintProvider>(
        builder: (context, provider, _) {
          final allComplaints = provider.complaints;
          final filteredRows = _filterComplaints(allComplaints);

          return RefreshIndicator(
            onRefresh: () => provider.fetchComplaints(refresh: true),
            color: context.colors.primaryColor,
            backgroundColor: context.colors.cardBackground,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                const SliverPageHeader(title: "Complaints"),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: SliverSearchHeader(
                    controller: _searchController,
                    hintText: "Search ${_filterType.name}...",
                    selectedFilter: _filterType.name.toUpperCase(),
                    onFilterTap: () {
                      final nextIndex =
                          (_filterType.index + 1) % FilterType.values.length;
                      setState(
                        () => _filterType = FilterType.values[nextIndex],
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: _buildStatusFilterChips(allComplaints),
                ),
                if (provider.isLoading && allComplaints.isEmpty)
                  _buildShimmerList(),
                if (!provider.isLoading && filteredRows.isEmpty)
                  _buildEmptyState(),
                if (filteredRows.isNotEmpty)
                  SliverPadding(
                    padding: EdgeInsets.all(20.w),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => _ComplaintCard(
                          complaint: filteredRows[i],
                          onUpdate: () => setState(() {}),
                        ),
                        childCount: filteredRows.length,
                      ),
                    ),
                  ),
                SliverToBoxAdapter(child: SizedBox(height: 20.h)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusFilterChips(List<model.Complaint> allComplaints) {
    final counts = {
      null: allComplaints.length,
      model.ComplaintStatus.pending: allComplaints
          .where((c) => c.status.toLowerCase() == "pending")
          .length,
      model.ComplaintStatus.inProgress: allComplaints
          .where((c) => c.status.toLowerCase() == "in_progress")
          .length,
      model.ComplaintStatus.resolved: allComplaints
          .where((c) => c.status.toLowerCase() == "resolved")
          .length,
      model.ComplaintStatus.rejected: allComplaints
          .where((c) => c.status.toLowerCase() == "rejected")
          .length,
    };

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _FilterChip(
              label: "All",
              count: counts[null]!,
              isSelected: _selectedStatusFilter == null,
              onTap: () => setState(() => _selectedStatusFilter = null),
            ),
            SizedBox(width: 12.w),
            _FilterChip(
              label: "Pending",
              count: counts[model.ComplaintStatus.pending]!,
              color: Colors.orange,
              isSelected:
                  _selectedStatusFilter == model.ComplaintStatus.pending,
              onTap: () => setState(
                () => _selectedStatusFilter = model.ComplaintStatus.pending,
              ),
            ),
            SizedBox(width: 12.w),
            _FilterChip(
              label: "In Progress",
              count: counts[model.ComplaintStatus.inProgress]!,
              color: Colors.blue,
              isSelected:
                  _selectedStatusFilter == model.ComplaintStatus.inProgress,
              onTap: () => setState(
                () => _selectedStatusFilter = model.ComplaintStatus.inProgress,
              ),
            ),
            SizedBox(width: 12.w),
            _FilterChip(
              label: "Resolved",
              count: counts[model.ComplaintStatus.resolved]!,
              color: Colors.green,
              isSelected:
                  _selectedStatusFilter == model.ComplaintStatus.resolved,
              onTap: () => setState(
                () => _selectedStatusFilter = model.ComplaintStatus.resolved,
              ),
            ),
            SizedBox(width: 12.w),
            _FilterChip(
              label: "Rejected",
              count: counts[model.ComplaintStatus.rejected]!,
              color: Colors.red,
              isSelected:
                  _selectedStatusFilter == model.ComplaintStatus.rejected,
              onTap: () => setState(
                () => _selectedStatusFilter = model.ComplaintStatus.rejected,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerList() {
    return SliverPadding(
      padding: EdgeInsets.all(20.w),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, i) => Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                height: 140.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
            ),
          ),
          childCount: 8,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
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
                Icons.sentiment_very_satisfied_rounded,
                size: 80.sp,
                color: context.colors.primaryColor,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              "All Clear!",
              style: TextStyle(
                fontSize: 28.sp,
                fontWeight: FontWeight.w900,
                color: context.colors.textPrimary,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              "No complaints to show",
              style: TextStyle(
                fontSize: 16.sp,
                color: context.colors.textSecondary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              "Everything is running smoothly",
              style: TextStyle(
                fontSize: 14.sp,
                color: context.colors.textSecondary.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final Color? color;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.count,
    this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isSelected
        ? (color ?? context.colors.primaryColor)
        : context.colors.cardBackground;
    final textColor = isSelected ? Colors.white : context.colors.textPrimary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: (color ?? context.colors.primaryColor).withOpacity(
              isSelected ? 1 : 0.3,
            ),
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: (color ?? context.colors.primaryColor).withOpacity(
                      0.4,
                    ),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: textColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComplaintCard extends StatelessWidget {
  final model.Complaint complaint;
  final VoidCallback onUpdate;

  const _ComplaintCard({required this.complaint, required this.onUpdate});

  Color statusColor(BuildContext context) {
    switch (complaint.status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'resolved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return context.colors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentStatusColor = statusColor(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => _showComplaintDetails(context),
          child: Container(
            padding: EdgeInsets.all(22.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  context.colors.cardBackground,
                  currentStatusColor.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: currentStatusColor.withOpacity(0.5),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: currentStatusColor.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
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
                            complaint.title,
                            style: TextStyle(
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w800,
                              color: context.colors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            "${complaint.tenantName ?? 'Unknown'} • ${complaint.propertyName ?? 'Unknown'}",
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
                        color: currentStatusColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        complaint.status.toUpperCase().replaceAll("_", " "),
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w800,
                          color: currentStatusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Text(
                  complaint.description,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: context.colors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 12.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 16.sp,
                          color: context.colors.textSecondary,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          complaint.formattedSubmitted,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    if (complaint.imageUrls.isNotEmpty)
                      Row(
                        children: [
                          Icon(
                            Icons.attach_file_rounded,
                            size: 16.sp,
                            color: context.colors.textSecondary,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            "${complaint.imageUrls.length}",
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

  void _showComplaintDetails(BuildContext context) {
    final remarkController = TextEditingController(
      text: complaint.adminRemarks,
    );
    // Determine initial enum value from string status
    final initialEnum = model.ComplaintStatus.values.firstWhere(
      (e) =>
          e.name.toLowerCase() ==
          complaint.status.toLowerCase().replaceAll("_", ""),
      orElse: () => model.ComplaintStatus.pending,
    );
    final newStatus = ValueNotifier<model.ComplaintStatus>(initialEnum);

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.85),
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
              BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 40),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(28.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [statusColor(context), statusColor(context)],
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.report_problem_rounded,
                      color: Colors.white,
                      size: 34.sp,
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Text(
                        "Complaint #${complaint.id}",
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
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
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(28.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DetailRow(
                        "Tenant",
                        complaint.tenantName ?? "-",
                        Icons.person_rounded,
                      ),
                      _DetailRow(
                        "Property",
                        complaint.propertyName ?? "-",
                        Icons.apartment_rounded,
                      ),
                      _DetailRow(
                        "Category",
                        complaint.category,
                        Icons.category_rounded,
                      ),
                      _DetailRow(
                        "Submitted",
                        complaint.formattedSubmitted,
                        Icons.schedule_rounded,
                      ),
                      if (complaint.resolvedAt != null)
                        _DetailRow(
                          "Resolved",
                          complaint.formattedResolved,
                          Icons.check_circle_rounded,
                          Colors.green,
                        ),

                      SizedBox(height: 24.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          color: context.colors.cardBackground,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          complaint.description,
                          style: TextStyle(
                            fontSize: 15.sp,
                            height: 1.6,
                            color: context.colors.textPrimary,
                          ),
                        ),
                      ),

                      if (complaint.imageUrls.isNotEmpty) ...[
                        SizedBox(height: 28.h),
                        Text(
                          "Attachments",
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 16.w,
                                mainAxisSpacing: 16.h,
                              ),
                          itemCount: complaint.imageUrls.length,
                          itemBuilder: (context, i) => GestureDetector(
                            onTap: () => _openImageGallery(
                              complaint.imageUrls,
                              i,
                              context,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.network(
                                complaint.imageUrls[i],
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ],

                      SizedBox(height: 32.h),
                      Text(
                        "Update Status",
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      ValueListenableBuilder<model.ComplaintStatus>(
                        valueListenable: newStatus,
                        builder: (context, status, _) {
                          return Column(
                            children: [
                              DropdownButtonFormField<model.ComplaintStatus>(
                                initialValue: status,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: context.colors.cardBackground,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                items: model.ComplaintStatus.values
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s,
                                        child: Text(s.name.toUpperCase()),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) newStatus.value = val;
                                },
                              ),
                              if (status == model.ComplaintStatus.resolved ||
                                  status == model.ComplaintStatus.rejected) ...[
                                SizedBox(height: 20.h),
                                TextField(
                                  controller: remarkController,
                                  decoration: InputDecoration(
                                    hintText:
                                        status == model.ComplaintStatus.resolved
                                        ? "Resolution remarks..."
                                        : "Reason for rejection...",
                                    filled: true,
                                    fillColor: context.colors.cardBackground,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(20),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                  maxLines: 4,
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                      SizedBox(height: 32.h),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            final statusStr =
                                newStatus.value.name == "inProgress"
                                ? "in_progress"
                                : newStatus.value.name;
                            final res = await context
                                .read<ComplaintProvider>()
                                .resolveComplaint(
                                  complaint.id,
                                  remarkController.text,
                                  statusStr,
                                );

                            if (res.status == Status.success) {
                              onUpdate();
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Complaint updated!"),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(res.message ?? "Update failed"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: context.colors.primaryColor,
                            padding: EdgeInsets.symmetric(vertical: 20.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Text(
                            "Save Changes",
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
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

  void _openImageGallery(List<String> images, int index, BuildContext context) {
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
              imageProvider: NetworkImage(images[i]),
              minScale: PhotoViewComputedScale.contained,
              maxScale: 4,
            ),
            pageController: PageController(initialPage: index),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color? color;

  const _DetailRow(this.label, this.value, this.icon, [this.color]);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: [
          Icon(icon, size: 24.sp, color: color ?? context.colors.textSecondary),
          SizedBox(width: 16.w),
          Text(
            "$label:",
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: context.colors.textSecondary,
            ),
          ),
          SizedBox(width: 16.w),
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

class SliverSearchHeader extends SliverPersistentHeaderDelegate {
  final TextEditingController controller;
  final String hintText;
  final String selectedFilter;
  final VoidCallback onFilterTap;

  SliverSearchHeader({
    required this.controller,
    required this.hintText,
    required this.selectedFilter,
    required this.onFilterTap,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      color: context.colors.scaffoldBackground,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 54.h,
              decoration: BoxDecoration(
                color: context.colors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: context.colors.primaryColor.withOpacity(0.2),
                ),
              ),
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: hintText,
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: context.colors.primaryColor,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 15.h),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          GestureDetector(
            onTap: onFilterTap,
            child: Container(
              height: 54.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: context.colors.primaryColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  selectedFilter,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.sp,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  double get maxExtent => 74.h;

  @override
  double get minExtent => 74.h;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}
