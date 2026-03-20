import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/l10n/app_localizations.dart';
import '../provider/announcement_provider.dart';
import '../../data/models/announcement_model.dart';

class CommunityBoardScreen extends StatefulWidget {
  static String route = "/CommunityBoardScreen";
  final bool isOwnerView;

  const CommunityBoardScreen({super.key, this.isOwnerView = false});

  @override
  State<CommunityBoardScreen> createState() => _CommunityBoardScreenState();
}

class _CommunityBoardScreenState extends State<CommunityBoardScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<AnnouncementProvider>(
      builder: (context, provider, _) {
        final announcements = widget.isOwnerView
            ? provider.announcements
            : provider.activeAnnouncements;

        return Scaffold(
          backgroundColor: context.colors.scaffoldBackground,
          floatingActionButton: widget.isOwnerView
              ? FloatingActionButton.extended(
                  heroTag: "community_board_fab",
                  onPressed: () => _showAddEditDialog(context, provider),
                  backgroundColor: context.colors.primaryColor,
                  icon: Icon(Icons.add_rounded, color: Colors.white),
                  label: Text(
                    AppLocalizations.of(context)!.newAnnouncement,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : null,
          body: RefreshIndicator(
            onRefresh: () async {
              // Refresh logic - in real app, fetch from API
              await Future.delayed(Duration(milliseconds: 500));
            },
            color: context.colors.primaryColor,
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  expandedHeight: 120.h,
                  backgroundColor: context.colors.primaryColor,
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(
                      AppLocalizations.of(context)!.communityBoard,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            context.colors.primaryColor,
                            context.colors.secondary,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(20.w),
                    child: Row(
                      children: [
                        Icon(
                          Icons.campaign_rounded,
                          color: context.colors.primaryColor,
                          size: 24.sp,
                        ),
                        SizedBox(width: 12.w),
                        Text(
                          "${announcements.length} ${AppLocalizations.of(context)!.announcements}",
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: context.colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                announcements.isEmpty
                    ? SliverFillRemaining(child: _buildEmptyState())
                    : SliverPadding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 100.h),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            return _AnnouncementCard(
                              announcement: announcements[index],
                              isOwnerView: widget.isOwnerView,
                              onEdit: () => _showAddEditDialog(
                                context,
                                provider,
                                announcement: announcements[index],
                              ),
                              onDelete: () {
                                provider.deleteAnnouncement(
                                  announcements[index].id,
                                );
                              },
                              onToggle: () {
                                provider.toggleActive(announcements[index].id);
                              },
                            );
                          }, childCount: announcements.length),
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
            Icons.announcement_outlined,
            size: 80.sp,
            color: context.colors.textSecondary.withOpacity(0.3),
          ),
          SizedBox(height: 16.h),
          Text(
            "No Announcements",
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: context.colors.textSecondary,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            widget.isOwnerView
                ? "Tap + to create your first announcement"
                : "Check back later for updates",
            style: TextStyle(
              fontSize: 14.sp,
              color: context.colors.textSecondary.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddEditDialog(
    BuildContext context,
    AnnouncementProvider provider, {
    Announcement? announcement,
  }) {
    final isEdit = announcement != null;
    final titleController = TextEditingController(
      text: announcement?.title ?? '',
    );
    final bodyController = TextEditingController(
      text: announcement?.body ?? '',
    );
    String priority = announcement?.priority ?? 'Normal';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: BoxDecoration(
            color: context.colors.scaffoldBackground,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                Text(
                  isEdit ? "Edit Announcement" : "New Announcement",
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                    color: context.colors.textPrimary,
                  ),
                ),
                SizedBox(height: 24.h),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: "Title",
                    hintText: "e.g., WiFi Maintenance",
                    filled: true,
                    fillColor: context.colors.cardBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: bodyController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: "Message",
                    hintText: "Write your announcement...",
                    alignLabelWithHint: true,
                    filled: true,
                    fillColor: context.colors.cardBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 60.h),
                      child: Icon(Icons.message_rounded),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  "Priority",
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: context.colors.textSecondary,
                  ),
                ),
                SizedBox(height: 8.h),
                Row(
                  children: ['Normal', 'Important', 'Urgent'].map((p) {
                    final isSelected = priority == p;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: p != 'Urgent' ? 8.w : 0,
                        ),
                        child: GestureDetector(
                          onTap: () => setState(() => priority = p),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? _getPriorityColor(p)
                                  : context.colors.cardBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _getPriorityColor(p).withOpacity(0.5),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                p,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? Colors.white
                                      : _getPriorityColor(p),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (titleController.text.isEmpty ||
                          bodyController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Please fill all fields")),
                        );
                        return;
                      }

                      if (isEdit) {
                        provider.updateAnnouncement(
                          announcement.copyWith(
                            title: titleController.text,
                            body: bodyController.text,
                            priority: priority,
                          ),
                        );
                      } else {
                        provider.addAnnouncement(
                          Announcement(
                            id: 'A${DateTime.now().millisecondsSinceEpoch}',
                            title: titleController.text,
                            body: bodyController.text,
                            priority: priority,
                            createdBy: 'Owner',
                          ),
                        );
                      }
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.colors.primaryColor,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      isEdit ? "Update" : "Post Announcement",
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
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
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'Urgent':
        return Colors.red;
      case 'Important':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }
}

class _AnnouncementCard extends StatelessWidget {
  final Announcement announcement;
  final bool isOwnerView;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggle;

  const _AnnouncementCard({
    required this.announcement,
    required this.isOwnerView,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('dd MMM yyyy • hh:mm a');

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _getPriorityColor().withOpacity(0.3),
          width: 2,
        ),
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
          // Header
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: _getPriorityColor().withOpacity(0.1),
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    announcement.priority.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                if (!announcement.isActive && isOwnerView) ...[
                  SizedBox(width: 8.w),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "INACTIVE",
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
                Spacer(),
                if (isOwnerView)
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert,
                      color: context.colors.textSecondary,
                    ),
                    onSelected: (value) {
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                      if (value == 'toggle') onToggle();
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text(
                          announcement.isActive ? 'Deactivate' : 'Activate',
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Delete',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          // Body
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  announcement.title,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: context.colors.textPrimary,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  announcement.body,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: context.colors.textSecondary,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 14.sp,
                      color: context.colors.textSecondary.withOpacity(0.6),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      dateFormatter.format(announcement.createdAt),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: context.colors.textSecondary.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor() {
    switch (announcement.priority) {
      case 'Urgent':
        return Colors.red;
      case 'Important':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }
}
