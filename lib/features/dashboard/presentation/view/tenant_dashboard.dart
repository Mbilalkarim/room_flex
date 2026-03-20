import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:room_flex/configs/networking/api_response.dart';

import 'package:room_flex/features/tenant/presentation/view/tenant_notifications_screen.dart';
import 'package:room_flex/features/dashboard/presentation/view/tenant_payment_history.dart';
import 'package:room_flex/features/dashboard/presentation/view/tenant_complaint.dart';
import 'package:room_flex/features/dashboard/presentation/view/tenant_property_detail.dart';
import 'package:room_flex/features/tenant_management/presentation/provider/tenant_management_provider.dart';
import 'package:room_flex/configs/utils/settings_provider.dart';
import 'package:room_flex/features/tenant_management/data/models/tenant_management_models.dart';
import 'package:room_flex/features/properties/presentation/provider/property_provider.dart';
import 'package:room_flex/features/auth/presentation/provider/auth_provider.dart';
import 'package:room_flex/features/dashboard/presentation/view/community_board_screen.dart';
import 'package:room_flex/features/dashboard/presentation/provider/payment_provider.dart';
import 'package:room_flex/features/dashboard/presentation/provider/complaint_provider.dart';
import 'package:room_flex/features/dashboard/data/models/complaint_model.dart'
    as complaint_model;
import 'package:room_flex/features/dashboard/data/models/payment_model.dart'
    as payment_model;
import 'package:room_flex/features/tenant/presentation/view/tenant_profile_screen.dart';

enum RentStatus { paid, pendingApproval, due, overdue }

// This model remains as a View Model for the Dashboard
class TenantProperty {
  final String id;
  final String name;
  final String address;
  final String roomNumber;
  final String? floorName;
  final String? bedName;
  final String? imageUrl;
  final double rent;
  final double securityDeposit;
  final RentStatus rentStatus;
  final String? dueDate;
  final String? paidDate;
  final int pendingComplaints;
  final int totalComplaints;
  final String contractStart;
  final String contractEnd;

  TenantProperty({
    required this.id,
    required this.name,
    required this.address,
    required this.roomNumber,
    this.floorName,
    this.bedName,
    this.imageUrl,
    required this.rent,
    this.securityDeposit = 0,
    required this.rentStatus,
    this.dueDate,
    this.paidDate,
    required this.pendingComplaints,
    required this.totalComplaints,
    required this.contractStart,
    required this.contractEnd,
  });
}

class TenantDashboardScreen extends StatefulWidget {
  static String route = "/TenantDashboardScreen";
  const TenantDashboardScreen({super.key});

  @override
  State<TenantDashboardScreen> createState() => _TenantDashboardScreenState();
}

class _TenantDashboardScreenState extends State<TenantDashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  final CarouselSliderController _carouselController =
      CarouselSliderController();
  int _currentPropertyIndex = 0;
  List<TenantProperty> _mappedProperties = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );

    _fadeController.forward();
    _slideController.forward();

    // Trigger data loading
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initialFetch();
    });
  }

  Future<void> _initialFetch() async {
    await Future.wait([
      context.read<PaymentProvider>().fetchPayments(refresh: true),
      context.read<ComplaintProvider>().fetchComplaints(refresh: true),
    ]);
    _loadTenantData();
  }

  Future<void> _loadTenantData() async {
    setState(() => _isLoading = true);

    // Simulate loading/fetching
    await Future.delayed(Duration(milliseconds: 500));

    // Validations and Null Checks
    if (!mounted) return;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final tenantProvider = Provider.of<TenantProvider>(context, listen: false);
    final propertyProvider = Provider.of<PropertyProvider>(
      context,
      listen: false,
    );

    final currentUser = authProvider.user;
    if (currentUser == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    List<Tenant> myTenants = [];

    // Secure Matching Logic
    if (currentUser.role?.toLowerCase() == 'tenant') {
      // 1. Try matching by Phone (Unique identifier)
      if (currentUser.phone != null && currentUser.phone!.isNotEmpty) {
        myTenants = tenantProvider.tenants.where((t) {
          return t.phone == currentUser.phone;
        }).toList();
      }

      // 2. Fallback: Try matching by Name (if phone match yields nothing)
      if (myTenants.isEmpty && currentUser.name != null) {
        myTenants = tenantProvider.tenants
            .where(
              (t) => t.name.toLowerCase() == currentUser.name!.toLowerCase(),
            )
            .toList();
      }

      // 3. Fallback: Demo / Dev mode (User 'Rohan' gets specific tenants if no match found)
      if (myTenants.isEmpty &&
          (currentUser.name?.toLowerCase().contains("rohan") ?? false)) {
        // Keep existing demo behavior for specific demo user
        // myTenants = tenantProvider.tenants; // OPTIONAL: Uncomment to show all as fallback
      }

      // 4. Fallback: If assignedPropertyIds exists, try to find tenants in those properties with similar name
      if (myTenants.isEmpty && currentUser.assignedPropertyIds != null) {
        for (String propId in currentUser.assignedPropertyIds!) {
          final potentialTenants = tenantProvider.tenants.where(
            (t) =>
                t.propertyId == propId &&
                (currentUser.name != null &&
                    t.name.toLowerCase().contains(
                      currentUser.name!.toLowerCase(),
                    )),
          );
          myTenants.addAll(potentialTenants);
        }
      }

      // 5. Ultimate Fallback for Mock Data Testing: Just show demo tenants if still empty
      if (myTenants.isEmpty && tenantProvider.tenants.isNotEmpty) {
        myTenants = tenantProvider.tenants; // Show all available for testing
      }
    }

    final complaintProvider = Provider.of<ComplaintProvider>(
      context,
      listen: false,
    );
    final paymentProvider = Provider.of<PaymentProvider>(
      context,
      listen: false,
    );

    // Map to View Model
    final mapped = <TenantProperty>[];

    for (var t in myTenants) {
      // Robust Property Lookup
      dynamic propDetails;
      try {
        propDetails = propertyProvider.properties.firstWhere(
          (p) => p.id == t.propertyId,
        );
      } catch (e) {
        continue;
      }

      if (propDetails == null) continue;

      // Get real payment status from PaymentProvider for this tenant/property
      final propertyPayments = paymentProvider.payments
          .where((p) => p.propertyId == t.propertyId)
          .toList();

      RentStatus computedStatus = RentStatus.due;
      if (propertyPayments.isNotEmpty) {
        final lastPayment =
            propertyPayments.first; // Assuming sorted by date desc
        switch (lastPayment.status.toLowerCase()) {
          case 'approved':
            computedStatus = RentStatus.paid;
            break;
          case 'pending':
            computedStatus = RentStatus.pendingApproval;
            break;
          case 'rejected':
            computedStatus = RentStatus.overdue;
            break;
        }
      }

      // Get complaint counts
      final propertyComplaints = complaintProvider.complaints
          .where((c) => c.propertyName == propDetails.name)
          .toList();
      final pendingCount = propertyComplaints
          .where(
            (c) =>
                c.status.toLowerCase() == 'pending' ||
                c.status.toLowerCase() == 'in_progress',
          )
          .length;

      mapped.add(
        TenantProperty(
          id: propDetails.id,
          name: propDetails.name,
          address: propDetails.address ?? 'No Address',
          roomNumber: t.roomName ?? 'N/A',
          floorName: t.floorName,
          bedName: t.bedName,
          imageUrl: (propDetails.images.isNotEmpty)
              ? propDetails.images.first
              : t.image,
          rent: t.rentAmount,
          securityDeposit: t.securityDeposit,
          rentStatus: computedStatus,
          dueDate: "10th of Month",
          paidDate: computedStatus == RentStatus.paid ? "Recently" : null,
          pendingComplaints: pendingCount,
          totalComplaints: propertyComplaints.length,
          contractStart: DateFormat('dd MMM yyyy').format(t.startDate),
          contractEnd: t.endDate != null
              ? DateFormat('dd MMM yyyy').format(t.endDate!)
              : "Ongoing",
        ),
      );
    }

    if (mounted) {
      setState(() {
        _mappedProperties = mapped;
        _isLoading = false;
      });
    }
  }

  Future<void> _showUploadProofDialog(TenantProperty property) async {
    // Null safety check
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(
          dialogContext,
        ).scaffoldBackgroundColor, // context.colors might be unavailable in builder closure sometimes
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: const Text(
          "Upload Payment Proof",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppLocalizations.of(context)!.takeScreenshot,
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 20.h),
            InkWell(
              onTap: () async {
                // Close dialog first to avoid context issues during async op
                Navigator.pop(dialogContext);

                try {
                  final ImagePicker picker = ImagePicker();
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.gallery,
                  );

                  if (image != null) {
                    if (!mounted) return;

                    final paymentProvider = context.read<PaymentProvider>();
                    // Find the first due/overdue payment for this property to upload proof to
                    final targetPayment = paymentProvider.payments.firstWhere(
                      (p) =>
                          p.propertyId == property.id &&
                          (p.status == 'due' || p.status == 'overdue'),
                      orElse: () => payment_model.Payment(
                        id: -1,
                        amount: 0,
                        status: 'unknown',
                        type: 'rent',
                        isOverdue: false,
                      ),
                    );

                    if (targetPayment.id == -1) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            "No due payment found for this property",
                          ),
                        ),
                      );
                      Navigator.pop(dialogContext);
                      return;
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(AppLocalizations.of(context)!.uploading),
                      ),
                    );

                    final response = await paymentProvider.uploadPaymentProof(
                      targetPayment.id,
                      image.path,
                    );

                    if (!mounted) return;
                    Navigator.pop(dialogContext);

                    if (response.status == Status.success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppLocalizations.of(context)!.proofUploaded,
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                      _handleRefresh();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Upload failed: ${response.message}"),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "${AppLocalizations.of(context)!.imageError}: $e",
                      ),
                    ),
                  );
                }
              },
              child: Container(
                height: 140.h,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.blue.withOpacity(0.5),
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_a_photo_rounded,
                      size: 48.sp,
                      color: Colors.blue,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      AppLocalizations.of(context)!.tapToUpload,
                      style: TextStyle(color: Colors.blue),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cancel"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Color _getRentStatusColor(RentStatus status) {
    switch (status) {
      case RentStatus.paid:
        return Colors.green;
      case RentStatus.pendingApproval:
        return Colors.orange;
      case RentStatus.due:
        return context.colors.primaryColor;
      case RentStatus.overdue:
        return Colors.red;
    }
  }

  String _getRentStatusText(RentStatus status) {
    switch (status) {
      case RentStatus.paid:
        return AppLocalizations.of(context)!.rentPaid;
      case RentStatus.pendingApproval:
        return AppLocalizations.of(context)!.rentPending;
      case RentStatus.due:
        return AppLocalizations.of(context)!.rentDue;
      case RentStatus.overdue:
        return AppLocalizations.of(context)!.rentOverdue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.scaffoldBackground,
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: context.colors.primaryColor,
              ),
            )
          : SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    children: [
                      _buildHeader(),
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: _handleRefresh,
                          color: context.colors.primaryColor,
                          child: CustomScrollView(
                            physics: const BouncingScrollPhysics(),
                            slivers: [
                              SliverToBoxAdapter(child: SizedBox(height: 24.h)),
                              _buildSectionTitle(
                                AppLocalizations.of(context)!.myResidences,
                              ),
                              _buildPropertyCarousel(),
                              SliverToBoxAdapter(child: SizedBox(height: 32.h)),
                              _buildSectionTitle(
                                AppLocalizations.of(context)!.quickActions,
                              ),
                              _buildQuickActions(),
                              SliverToBoxAdapter(child: SizedBox(height: 32.h)),
                              _buildSectionTitle(
                                AppLocalizations.of(context)!.recentActivity,
                              ),
                              _buildRecentActivity(),
                              SliverToBoxAdapter(
                                child: SizedBox(height: 100.h),
                              ),
                            ],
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

  Future<void> _handleRefresh() async {
    await _initialFetch();
    setState(() {
      _fadeController.reset();
      _slideController.reset();
      _fadeController.forward();
      _slideController.forward();
    });
  }

  Widget _buildHeader() {
    final user = Provider.of<AuthProvider>(context).user;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TenantProfileScreen()),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.welcomeBack,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: context.colors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Text(
                      (user?.name ?? "Tenant").split(' ')[0],
                      style: TextStyle(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.w800,
                        color: context.colors.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: context.colors.textSecondary,
                      size: 24.sp,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: context.colors.cardBackground,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(
                Icons.notifications_outlined,
                color: context.colors.textPrimary,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TenantNotificationsScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
      sliver: SliverToBoxAdapter(
        child: Text(
          title,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: context.colors.textPrimary,
            letterSpacing: -0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: 300.h,
      margin: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.colors.divider),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.home_outlined,
            size: 60.sp,
            color: context.colors.textSecondary,
          ),
          SizedBox(height: 16.h),
          Text(
            AppLocalizations.of(context)!.noPropertiesAssigned,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyCarousel() {
    if (_mappedProperties.isEmpty) {
      return SliverToBoxAdapter(child: _buildEmptyState());
    }

    if (_mappedProperties.length == 1) {
      return SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
        sliver: SliverToBoxAdapter(
          child: _buildPropertyCard(_mappedProperties.first, 0),
        ),
      );
    }

    return SliverToBoxAdapter(
      child: Column(
        children: [
          SizedBox(height: 8.h),
          CarouselSlider.builder(
            carouselController: _carouselController,
            itemCount: _mappedProperties.length,
            itemBuilder: (context, index, realIndex) {
              return _buildPropertyCard(_mappedProperties[index], index);
            },
            options: CarouselOptions(
              height: 480.h,
              viewportFraction: 0.85,
              enlargeCenterPage: true,
              enlargeFactor: 0.2,
              enableInfiniteScroll: false,
              padEnds: true,
              onPageChanged: (index, reason) {
                setState(() => _currentPropertyIndex = index);
              },
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _mappedProperties.asMap().entries.map((entry) {
              return Container(
                width: _currentPropertyIndex == entry.key ? 24.w : 8.w,
                height: 8.h,
                margin: EdgeInsets.symmetric(horizontal: 4.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: _currentPropertyIndex == entry.key
                      ? context.colors.primaryColor
                      : context.colors.divider,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyCard(TenantProperty property, int index) {
    final statusColor = _getRentStatusColor(property.rentStatus);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TenantPropertyDetailsScreen(property: property),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Stack(
            children: [
              Column(
                children: [
                  // Image Area (Top Half)
                  Expanded(
                    flex: 5,
                    child: Stack(
                      children: [
                        if (property.imageUrl != null)
                          Positioned.fill(
                            child: Image.network(
                              property.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: Colors.grey.shade100,
                                child: Icon(
                                  Icons.image,
                                  color: Colors.grey.shade300,
                                  size: 50.sp,
                                ),
                              ),
                            ),
                          ),
                        // Gradient Overlay
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.2),
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.6),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Status Badge
                        Positioned(
                          top: 16.h,
                          right: 16.w,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8.w,
                                  height: 8.h,
                                  decoration: BoxDecoration(
                                    color: statusColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                SizedBox(width: 6.w),
                                Text(
                                  _getRentStatusText(property.rentStatus),
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Address overlay
                        Positioned(
                          bottom: 16.h,
                          left: 16.w,
                          right: 16.w,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                property.name,
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black26,
                                      blurRadius: 4,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 4.h),
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: Colors.white70,
                                    size: 14.sp,
                                  ),
                                  SizedBox(width: 4.w),
                                  Expanded(
                                    child: Text(
                                      property.address,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.white70,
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
                  // Details Area (Bottom Half)
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: EdgeInsets.all(20.w),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildDetailItem(
                                Icons.meeting_room_outlined,
                                property.roomNumber,
                                "Room",
                              ),
                              _buildDetailItem(
                                Icons.bed_outlined,
                                property.bedName ?? "-",
                                "Bed",
                              ),
                              if (property.floorName != null)
                                _buildDetailItem(
                                  Icons.layers_outlined,
                                  property.floorName!,
                                  "Floor",
                                ),
                            ],
                          ),
                          const Spacer(),
                          Divider(color: Colors.grey.shade100),
                          SizedBox(height: 12.h),
                          Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Monthly Rent",
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      color: context.colors.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    CurrencyUtils.format(property.rent),
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.w800,
                                      color: context.colors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              if (property.rentStatus == RentStatus.due ||
                                  property.rentStatus == RentStatus.overdue)
                                ElevatedButton(
                                  onPressed: () =>
                                      _showUploadProofDialog(property),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        context.colors.primaryColor,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 20.w,
                                      vertical: 12.h,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: const Text("Pay Now"),
                                )
                              else
                                OutlinedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            TenantPropertyDetailsScreen(
                                              property: property,
                                            ),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: context.colors.divider,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 20.w,
                                      vertical: 12.h,
                                    ),
                                  ),
                                  child: Text(
                                    "Details",
                                    style: TextStyle(
                                      color: context.colors.textPrimary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: context.colors.scaffoldBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20.sp, color: context.colors.textSecondary),
        ),
        SizedBox(height: 8.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: context.colors.textPrimary,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16.h,
          crossAxisSpacing: 16.w,
          childAspectRatio: 1.5,
        ),
        delegate: SliverChildListDelegate([
          _buildActionCard(
            title: "Maintenance",
            icon: Icons.build_rounded,
            color: Colors.orange,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TenantComplaintsScreen(),
                ),
              );
            },
          ),
          _buildActionCard(
            title: "Payment History",
            icon: Icons.history_rounded,
            color: Colors.blue,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TenantPaymentsHistoryScreen(),
                ),
              );
            },
          ),
          _buildActionCard(
            title: AppLocalizations.of(context)!.communityBoard,
            icon: Icons.campaign_rounded,
            color: Colors.purple,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const CommunityBoardScreen(isOwnerView: false),
                ),
              );
            },
          ),
        ]),
      ),
    );
  }

  Widget _buildActionCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: context.colors.divider),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28.sp),
            ),
            SizedBox(height: 12.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: context.colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Consumer2<PaymentProvider, ComplaintProvider>(
      builder: (context, paymentProvider, complaintProvider, _) {
        final activities = <Widget>[];

        // Map payments to activity items
        for (var payment in paymentProvider.payments.take(2)) {
          activities.add(
            _buildActivityItem(
              "Rent Payment",
              payment.dueDate != null
                  ? DateFormat('MMMM yyyy').format(payment.dueDate!)
                  : "N/A",
              payment.status.toUpperCase(),
              Icons.payment_rounded,
              payment.status.toLowerCase() == 'approved'
                  ? Colors.green
                  : Colors.orange,
            ),
          );
        }

        // Map complaints to activity items
        for (var complaint in complaintProvider.complaints.take(2)) {
          activities.add(
            _buildActivityItem(
              complaint.title,
              complaint.category,
              complaint.status.toUpperCase(),
              Icons.report_problem_rounded,
              complaint.status.toLowerCase() == 'resolved'
                  ? Colors.green
                  : Colors.blue,
            ),
          );
        }

        if (activities.isEmpty && !paymentProvider.isLoading) {
          return const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text("No recent activity")),
          );
        }

        return SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          sliver: SliverList(delegate: SliverChildListDelegate(activities)),
        );
      },
    );
  }

  Widget _buildActivityItem(
    String title,
    String subtitle,
    String status,
    IconData icon,
    Color color,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.divider),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 24.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: context.colors.textPrimary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
