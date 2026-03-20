// lib/features/properties/presentation/view/add_tenant_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';

import 'package:room_flex/features/properties/data/models/properties_models.dart';
import 'package:provider/provider.dart';
import 'package:room_flex/features/properties/presentation/provider/property_provider.dart';
import 'package:room_flex/features/tenant_management/data/models/tenant_management_models.dart';
import 'package:room_flex/features/tenant_management/presentation/provider/tenant_management_provider.dart';
import 'package:room_flex/l10n/app_localizations.dart';
// import '../../../properties/presentation/view/add_property_view.dart';

class FixedBill {
  final String name;
  final double amount;
  FixedBill({required this.name, required this.amount});
}

class UtilityInfo {
  final String utility;
  String? meterNo;
  String? startReading;

  UtilityInfo(this.utility, {this.meterNo, this.startReading});
}

class TenantInfo {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController personsCtrl = TextEditingController();
  final List<EmergencyContact> emergencyContacts = [];
}

class AddTenantScreen extends StatefulWidget {
  static String route = "/AddTenantScreen";

  final String? initialPropertyId;
  final String? initialFloorName;
  final String? initialRoomName;
  final String? initialBedName;

  const AddTenantScreen({
    super.key,
    this.initialPropertyId,
    this.initialFloorName,
    this.initialRoomName,
    this.initialBedName,
  });

  @override
  State<AddTenantScreen> createState() => _AddTenantScreenState();
}

class _AddTenantScreenState extends State<AddTenantScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final _formKey = GlobalKey<FormState>();
  int _currentStep = 0;

  // Properties from Provider
  List<Property> get _properties =>
      context.watch<PropertyProvider>().properties;

  Property? _selectedProperty;
  PropertyFloor? _selectedFloor;
  PropertyRoom? _selectedRoom;
  PropertyBed? _selectedBed;

  final _rentCtrl = TextEditingController();
  final _depositCtrl = TextEditingController();
  final _increaseAfterCtrl = TextEditingController();
  final _increasePercentCtrl = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  bool _prorateFirstMonth = false;

  final List<String> _availableUtilities = [
    'Electricity',
    'Water',
    'Gas',
    'Internet',
    'Cable TV',
  ];
  final List<UtilityInfo> _selectedUtilities = [];
  final List<FixedBill> _fixedBills = [];
  final List<String> _documents = [];

  final List<TenantInfo> _tenants = [TenantInfo()];
  bool _isMultiTenant = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeIn));
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );
    _animController.forward();

    // Pre-fill selection if arguments provided
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialPropertyId != null) {
        final props = context.read<PropertyProvider>().properties;
        try {
          final prop = props.firstWhere(
            (p) => p.id == widget.initialPropertyId,
          );
          setState(() {
            _selectedProperty = prop;
            if (widget.initialFloorName != null) {
              _selectedFloor = prop.floors.firstWhere(
                (f) => f.floorName == widget.initialFloorName,
              );
              if (widget.initialRoomName != null && _selectedFloor != null) {
                _selectedRoom = _selectedFloor!.rooms.firstWhere(
                  (r) =>
                      r.name == widget.initialRoomName ||
                      r.roomNumber.toString() == widget.initialRoomName,
                );
                if (widget.initialBedName != null && _selectedRoom != null) {
                  _selectedBed = _selectedRoom!.beds.firstWhere(
                    (b) =>
                        b.name == widget.initialBedName ||
                        b.bedNumber.toString() == widget.initialBedName,
                  );
                }
              }
            }
          });
        } catch (e) {
          // Property not found or mismatch, ignore
          print("Error pre-filling tenant form: $e");
        }
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    _rentCtrl.dispose();
    _depositCtrl.dispose();
    _increaseAfterCtrl.dispose();
    _increasePercentCtrl.dispose();
    for (var t in _tenants) {
      t.nameCtrl.dispose();
      t.phoneCtrl.dispose();
      t.personsCtrl.dispose();
    }
    super.dispose();
  }

  void _nextStep() {
    if (_formKey.currentState?.validate() ?? false) {
      bool canProceed = true;
      switch (_currentStep) {
        case 0:
          if (_selectedProperty == null) {
            canProceed = false;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(context)!.selectPropertyError,
                ),
              ),
            );
          }
          break;
        case 1:
          for (var t in _tenants) {
            if (t.nameCtrl.text.isEmpty || t.phoneCtrl.text.length != 10) {
              canProceed = false;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(context)!.fillTenantDetailsError,
                  ),
                ),
              );
              break;
            }
          }
          break;
        case 2:
          if (_rentCtrl.text.isEmpty) {
            canProceed = false;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(context)!.enterRentDetailsError,
                ),
              ),
            );
          }
          break;
        case 3:
          // Optional, but can add if needed
          break;
        case 4:
          if (_startDate == null) {
            canProceed = false;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(context)!.selectStartDateError,
                ),
              ),
            );
          }
          break;
      }
      if (canProceed && _currentStep < 4) {
        setState(() {
          _currentStep++;
          _animController.reset();
          _animController.forward();
        });
      } else if (canProceed && _currentStep == 4) {
        // Save logic
        final tenantProvider = context.read<TenantProvider>();
        final propertyProvider = context.read<PropertyProvider>();

        // 1. Create Tenant Object
        // Using the first tenant info for single tenant creation for now.
        // If supporting multi-tenants, iterate _tenants list.
        final tInfo = _tenants.first;

        final newTenant = Tenant(
          id: DateTime.now().millisecondsSinceEpoch.toString(), // Simple ID gen
          propertyId: _selectedProperty!.id,
          propertyName: _selectedProperty!.name,
          name: tInfo.nameCtrl.text,
          phone: tInfo.phoneCtrl.text,
          rentAmount: double.tryParse(_rentCtrl.text) ?? 0,
          securityDeposit: double.tryParse(_depositCtrl.text) ?? 0,
          startDate: _startDate ?? DateTime.now(),
          status: 'Active',
          floorName: _selectedFloor?.floorName,
          roomName: _selectedRoom?.name ?? _selectedRoom?.roomNumber.toString(),
          bedName: _selectedBed?.name ?? _selectedBed?.bedNumber.toString(),
          paidAmount: 0,
          image: null, // Image upload logic can be added later
          documents: _documents,
          emergencyContacts: tInfo.emergencyContacts,
        );

        // 2. Add Tenant to Provider
        tenantProvider.addTenant(newTenant.toJson());

        // 3. Mark Bed as Occupied
        if (_selectedBed != null &&
            _selectedRoom != null &&
            _selectedFloor != null) {
          propertyProvider.occupyBed(
            _selectedProperty!.id,
            _selectedFloor!.floorName,
            _selectedRoom!.name ?? _selectedRoom!.roomNumber.toString(),
            _selectedBed!.name ?? _selectedBed!.bedNumber.toString(),
            newTenant.id,
          );
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.tenantAddedSuccess),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
        _animController.reset();
        _animController.forward();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.scaffoldBackground,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(child: _buildStepIndicator()),
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Form(key: _formKey, child: _buildCurrentStep()),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 120.h,
      floating: false,
      pinned: true,
      backgroundColor: context.colors.primaryColor,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => context.pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          AppLocalizations.of(context)!.titleAddTenant,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                context.colors.primaryColor,
                context.colors.primaryColor.withValues(alpha: 0.7),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    final steps = [
      {
        'title': AppLocalizations.of(context)!.stepProperty,
        'icon': Icons.home_work,
      },
      {
        'title': AppLocalizations.of(context)!.stepTenants,
        'icon': Icons.people,
      },
      {'title': AppLocalizations.of(context)!.stepRent, 'icon': Icons.payments},
      {
        'title': AppLocalizations.of(context)!.stepUtilities,
        'icon': Icons.lightbulb,
      },
      {
        'title': AppLocalizations.of(context)!.stepAgreement,
        'icon': Icons.check_circle,
      },
    ];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      child: Row(
        children: List.generate(steps.length, (i) {
          final active = i == _currentStep;
          final done = i < _currentStep;
          return Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    if (i > 0)
                      Expanded(
                        child: Container(
                          height: 2.h,
                          color: done
                              ? context.colors.primaryColor
                              : context.colors.divider,
                        ),
                      ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 44.w,
                      height: 44.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done || active
                            ? context.colors.primaryColor
                            : context.colors.cardBackground,
                        border: Border.all(
                          color: active
                              ? context.colors.primaryColor
                              : context.colors.divider,
                          width: 2,
                        ),
                        boxShadow: active
                            ? [
                                BoxShadow(
                                  color: context.colors.primaryColor.withValues(
                                    alpha: 0.3,
                                  ),
                                  blurRadius: 12,
                                  spreadRadius: 3,
                                ),
                              ]
                            : null,
                      ),
                      child: Icon(
                        done ? Icons.check : steps[i]['icon'] as IconData,
                        size: 22.sp,
                        color: Colors.white,
                      ),
                    ),
                    if (i < steps.length - 1)
                      Expanded(
                        child: Container(
                          height: 2.h,
                          color: (done || (i == _currentStep - 1 && active))
                              ? context.colors.primaryColor
                              : context.colors.divider,
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  steps[i]['title'] as String,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    color: active
                        ? context.colors.primaryColor
                        : context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildPropertyUnitStep();
      case 1:
        return _buildTenantsStep();
      case 2:
        return _buildRentStep();
      case 3:
        return _buildUtilitiesStep();
      case 4:
        return _buildFinalStep();
      default:
        return const SizedBox();
    }
  }

  Widget _buildPropertyUnitStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(
          AppLocalizations.of(context)!.selectPropertyUnit,
          AppLocalizations.of(context)!.chooseWhereTenantStays,
        ),

        // Breadcrumb – Shows current selection beautifully
        if (_selectedProperty != null)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
            margin: EdgeInsets.only(bottom: 20.h),
            decoration: BoxDecoration(
              color: context.colors.primaryColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: context.colors.primaryColor.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.location_on,
                  color: context.colors.primaryColor,
                  size: 22.sp,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    [
                      _selectedProperty!.name,
                      if (_selectedFloor != null) _selectedFloor!.floorName,
                      if (_selectedRoom != null)
                        (_selectedRoom!.name ??
                            "Room ${_selectedRoom!.roomNumber}"),
                      if (_selectedBed != null)
                        (_selectedBed!.name ??
                            "Bed ${_selectedBed!.bedNumber}"),
                    ].join("  →  "),
                    style: TextStyle(
                      fontSize: 15.5.sp,
                      fontWeight: FontWeight.w700,
                      color: context.colors.primaryColor,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.clear, size: 20.sp),
                  onPressed: () => setState(() {
                    _selectedProperty = null;
                    _selectedFloor = _selectedRoom = _selectedBed = null;
                  }),
                ),
              ],
            ),
          ),

        // Property Selection (Scrollable + Searchable feel)
        Card(
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ExpansionTile(
            initiallyExpanded: _selectedProperty != null,
            leading: Icon(
              Icons.home_work_rounded,
              color: context.colors.primaryColor,
              size: 26.sp,
            ),
            title: Text(
              _selectedProperty?.name ??
                  AppLocalizations.of(context)!.chooseProperty,
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
            ),
            subtitle: _selectedProperty == null
                ? Text(
                    "${_properties.length} ${AppLocalizations.of(context)!.propertiesAvailable}",
                    style: TextStyle(fontSize: 13.sp),
                  )
                : null,
            childrenPadding: EdgeInsets.zero,
            children: [
              Container(
                height: 320.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(16),
                  ),
                  color: context.colors.cardBackground.withValues(alpha: 0.5),
                ),
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  itemCount: _properties.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, indent: 16.w, endIndent: 16.w),
                  itemBuilder: (context, i) {
                    final p = _properties[i];
                    final isSelected = _selectedProperty?.id == p.id;
                    return ListTile(
                      leading: Icon(
                        Icons.apartment_rounded,
                        color: isSelected
                            ? context.colors.primaryColor
                            : context.colors.textSecondary,
                      ),
                      title: Text(
                        p.name,
                        style: TextStyle(
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(
                              Icons.check_circle,
                              color: context.colors.primaryColor,
                              size: 22.sp,
                            )
                          : null,
                      onTap: () => setState(() {
                        _selectedProperty = p;
                        _selectedFloor = _selectedRoom = _selectedBed = null;
                      }),
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        // Floor Chips
        if (_selectedProperty != null) ...[
          SizedBox(height: 24.h),
          Text(
            AppLocalizations.of(context)!.floorOptional,
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: _selectedProperty!.floors.map((floor) {
              final selected = _selectedFloor == floor;
              return GestureDetector(
                onTap: () => setState(() {
                  _selectedFloor = selected ? null : floor;
                  if (!selected) {
                    _selectedRoom = _selectedBed = null;
                  }
                }),
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    gradient: selected
                        ? LinearGradient(
                            colors: [
                              context.colors.primaryColor,
                              context.colors.primaryColor.withValues(
                                alpha: 0.8,
                              ),
                            ],
                          )
                        : null,
                    color: selected ? null : context.colors.cardBackground,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: selected
                          ? context.colors.primaryColor
                          : context.colors.divider,
                      width: 1.5,
                    ),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: context.colors.primaryColor.withValues(
                                alpha: 0.4,
                              ),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 6,
                            ),
                          ],
                  ),
                  child: Text(
                    floor.floorName,
                    style: TextStyle(
                      color: selected
                          ? Colors.white
                          : context.colors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],

        // Room Chips
        if (_selectedFloor != null) ...[
          SizedBox(height: 24.h),
          Text(
            AppLocalizations.of(context)!.roomOptional,
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: _selectedFloor!.rooms.map((room) {
              final selected = _selectedRoom == room;
              return GestureDetector(
                onTap: () => setState(() {
                  _selectedRoom = selected ? null : room;
                  if (!selected) _selectedBed = null;
                }),
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  padding: EdgeInsets.symmetric(
                    horizontal: 18.w,
                    vertical: 11.h,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? context.colors.primaryColor
                        : context.colors.cardBackground,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: selected
                          ? context.colors.primaryColor
                          : context.colors.divider,
                    ),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: context.colors.primaryColor.withValues(
                                alpha: 0.35,
                              ),
                              blurRadius: 8,
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    room.name ?? "Room ${room.roomNumber}",
                    style: TextStyle(
                      color: selected
                          ? Colors.white
                          : context.colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],

        // Bed Chips – NOW FULLY VISIBLE & GORGEOUS
        if (_selectedRoom != null && _selectedRoom!.beds.isNotEmpty) ...[
          SizedBox(height: 24.h),
          Text(
            AppLocalizations.of(context)!.bedOptional,
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: _selectedRoom!.beds.map((bed) {
              final selected = _selectedBed == bed;
              return GestureDetector(
                onTap: () =>
                    setState(() => _selectedBed = selected ? null : bed),
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    gradient: selected
                        ? LinearGradient(
                            colors: [
                              Colors.green.shade600,
                              Colors.green.shade400,
                            ],
                          )
                        : null,
                    color: selected ? null : context.colors.cardBackground,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: selected ? Colors.green : context.colors.divider,
                      width: 1.5,
                    ),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: Colors.green.withValues(alpha: 0.4),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 6,
                            ),
                          ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (selected)
                        Icon(Icons.check, color: Colors.white, size: 18.sp),
                      if (selected) SizedBox(width: 6.w),
                      Text(
                        bed.name ?? "Bed ${bed.bedNumber}",
                        style: TextStyle(
                          color: selected
                              ? Colors.white
                              : context.colors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],

        SizedBox(height: 40.h),
        _buttons(),
      ],
    );
  }

  Widget _buildTenantsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(
          AppLocalizations.of(context)!.tenantDetails,
          AppLocalizations.of(context)!.addMultipleTenantsDesc,
        ),
        SizedBox(height: 16.h),
        SwitchListTile(
          title: Text(AppLocalizations.of(context)!.multipleTenants),
          value: _isMultiTenant,
          onChanged: (v) {
            if (!v && _tenants.length > 1) {
              // Show warning if switching off with multiple tenants
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(AppLocalizations.of(context)!.removeTenantsTitle),
                  content: Text(
                    AppLocalizations.of(context)!.removeTenantsBody,
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(AppLocalizations.of(context)!.cancel),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        setState(() {
                          // Keep only first tenant
                          _tenants.removeRange(1, _tenants.length);
                          _isMultiTenant = false;
                        });
                      },
                      child: Text(
                        AppLocalizations.of(context)!.remove,
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
            } else {
              setState(() => _isMultiTenant = v);
            }
          },
        ),
        ..._tenants.asMap().entries.map((e) => _tenantCard(e.value, e.key)),
        if (_isMultiTenant)
          Padding(
            padding: EdgeInsets.only(top: 12.h),
            child: OutlinedButton.icon(
              onPressed: () => setState(() => _tenants.add(TenantInfo())),
              icon: const Icon(Icons.add),
              label: Text(AppLocalizations.of(context)!.titleAddTenant),
            ),
          ),
        SizedBox(height: 40.h),
        _buttons(),
      ],
    );
  }

  Widget _tenantCard(TenantInfo tenant, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${AppLocalizations.of(context)!.tenantIndex} ${index + 1}",
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
              ),
              if (_isMultiTenant && index > 0)
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => setState(() => _tenants.removeAt(index)),
                ),
            ],
          ),
          SizedBox(height: 12.h),
          _field(
            tenant.nameCtrl,
            AppLocalizations.of(context)!.name,
            Icons.person,
            validator: (v) =>
                v!.isEmpty ? AppLocalizations.of(context)!.requiredField : null,
          ),
          SizedBox(height: 12.h),
          _field(
            tenant.phoneCtrl,
            AppLocalizations.of(context)!.phone,
            Icons.phone,
            keyboardType: TextInputType.phone,
            formatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            validator: (v) => v!.length != 10
                ? AppLocalizations.of(context)!.invalidPhone
                : null,
          ),
          if (_selectedBed == null) ...[
            SizedBox(height: 12.h),
            _field(
              tenant.personsCtrl,
              AppLocalizations.of(context)!.numberOfPersons,
              Icons.group,
              keyboardType: TextInputType.number,
              validator: (v) => v!.isEmpty
                  ? AppLocalizations.of(context)!.requiredField
                  : null,
            ),
          ],
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)!.emergencyContacts),
              IconButton(
                icon: Icon(
                  Icons.add_circle,
                  color: context.colors.primaryColor,
                ),
                onPressed: () => _addEmergencyContact(tenant),
              ),
            ],
          ),
          ...tenant.emergencyContacts.map(
            (c) => ListTile(
              leading: const Icon(Icons.person_pin, size: 20),
              title: Text(c.name),
              subtitle: Text("${c.relation} • ${c.number}"),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () =>
                    setState(() => tenant.emergencyContacts.remove(c)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _addEmergencyContact(TenantInfo tenant) {
    final nameCtrl = TextEditingController();
    final relationCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.addEmergencyContact),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.name,
              ),
              validator: (v) => v!.isEmpty
                  ? AppLocalizations.of(context)!.requiredField
                  : null,
            ),
            TextFormField(
              controller: relationCtrl,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.relation,
              ),
            ),
            TextFormField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.phone,
              ),
              validator: (v) => v!.length != 10 ? "Invalid" : null,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty && phoneCtrl.text.length == 10) {
                setState(
                  () => tenant.emergencyContacts.add(
                    EmergencyContact(
                      name: nameCtrl.text,
                      relation: relationCtrl.text,
                      number: phoneCtrl.text,
                    ),
                  ),
                );
                Navigator.pop(context);
              }
            },
            child: Text(AppLocalizations.of(context)!.add),
          ),
        ],
      ),
    );
  }

  Widget _buildRentStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(
          AppLocalizations.of(context)!.stepRent,
          AppLocalizations.of(context)!.enterRentDetailsError,
        ),
        SizedBox(height: 24.h),
        _field(
          _rentCtrl,
          AppLocalizations.of(context)!.monthlyRent,
          Icons.currency_rupee,
          keyboardType: TextInputType.number,
          validator: (v) =>
              v!.isEmpty || double.tryParse(v) == null || double.parse(v) <= 0
              ? "Enter valid rent amount"
              : null,
        ),
        SizedBox(height: 16.h),
        _field(
          _depositCtrl,
          AppLocalizations.of(context)!.securityDeposit,
          Icons.security,
          keyboardType: TextInputType.number,
          validator: (v) => double.tryParse(v ?? "0") == null
              ? AppLocalizations.of(context)!.enterValidDeposit
              : null,
        ),
        SizedBox(height: 24.h),
        SwitchListTile(
          title: Text(AppLocalizations.of(context)!.enableRentIncrease),
          value: _increaseAfterCtrl.text.isNotEmpty,
          onChanged: (v) => setState(
            () =>
                v ? _increaseAfterCtrl.text = "12" : _increaseAfterCtrl.clear(),
          ),
        ),
        if (_increaseAfterCtrl.text.isNotEmpty)
          Row(
            children: [
              Expanded(
                child: _field(
                  _increaseAfterCtrl,
                  AppLocalizations.of(context)!.afterMonths,
                  Icons.timer,
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      v!.isEmpty || int.tryParse(v) == null || int.parse(v) <= 0
                      ? AppLocalizations.of(context)!.invalidMonths
                      : null,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _field(
                  _increasePercentCtrl,
                  AppLocalizations.of(context)!.increasePercent,
                  Icons.percent,
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      v!.isEmpty ||
                          double.tryParse(v) == null ||
                          double.parse(v) <= 0
                      ? AppLocalizations.of(context)!.invalidPercent
                      : null,
                ),
              ),
            ],
          ),
        SizedBox(height: 40.h),
        _buttons(),
      ],
    );
  }

  Widget _buildUtilitiesStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(
          AppLocalizations.of(context)!.utilitiesAndBills,
          AppLocalizations.of(context)!.utilitiesDesc,
        ),
        SizedBox(height: 24.h),
        Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: _availableUtilities.map((u) => _utilityChip(u)).toList(),
        ),
        SizedBox(height: 24.h),
        ..._selectedUtilities.map((u) => _utilityDetailCard(u)),
        SizedBox(height: 24.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppLocalizations.of(context)!.fixedBills),
            IconButton(
              icon: Icon(Icons.add_circle, color: context.colors.primaryColor),
              onPressed: _addFixedBill,
            ),
          ],
        ),
        ..._fixedBills.map(
          (b) => ListTile(
            leading: Icon(Icons.receipt, color: context.colors.primaryColor),
            title: Text(b.name),
            subtitle: Text(
              "${AppLocalizations.of(context)!.amount}: ${b.amount}",
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => setState(() => _fixedBills.remove(b)),
            ),
          ),
        ),
        SizedBox(height: 40.h),
        _buttons(),
      ],
    );
  }

  void _addFixedBill() {
    final nameCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.addFixedBill),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.billName,
              ),
              validator: (v) => v!.isEmpty
                  ? AppLocalizations.of(context)!.requiredField
                  : null,
            ),
            TextFormField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.amount,
              ),
              validator: (v) => v!.isEmpty || double.tryParse(v) == null
                  ? AppLocalizations.of(context)!.invalidAmount
                  : null,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty &&
                  double.tryParse(amountCtrl.text) != null) {
                setState(
                  () => _fixedBills.add(
                    FixedBill(
                      name: nameCtrl.text,
                      amount: double.parse(amountCtrl.text),
                    ),
                  ),
                );
                Navigator.pop(context);
              }
            },
            child: Text(AppLocalizations.of(context)!.add),
          ),
        ],
      ),
    );
  }

  Widget _utilityChip(String utility) {
    final selected = _selectedUtilities.any((u) => u.utility == utility);
    return GestureDetector(
      onTap: () => setState(
        () => selected
            ? _selectedUtilities.removeWhere((u) => u.utility == utility)
            : _selectedUtilities.add(UtilityInfo(utility)),
      ),
      onLongPress: selected
          ? () => _editUtility(
              _selectedUtilities.firstWhere((u) => u.utility == utility),
            )
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: selected
              ? context.colors.primaryColor
              : context.colors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? context.colors.primaryColor
                : context.colors.divider,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: context.colors.primaryColor.withValues(alpha: 0.2),
                    blurRadius: 8,
                  ),
                ]
              : null,
        ),
        child: Text(
          utility,
          style: TextStyle(
            color: selected ? Colors.white : context.colors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  void _editUtility(UtilityInfo info) {
    final meterCtrl = TextEditingController(text: info.meterNo);
    final readingCtrl = TextEditingController(text: info.startReading);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("${info.utility} Details"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: meterCtrl,
              decoration: const InputDecoration(labelText: "Meter Number"),
            ),
            TextField(
              controller: readingCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Starting Reading"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                info.meterNo = meterCtrl.text.isEmpty ? null : meterCtrl.text;
                info.startReading = readingCtrl.text.isEmpty
                    ? null
                    : readingCtrl.text;
              });
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Widget _utilityDetailCard(UtilityInfo info) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(
          Icons.electrical_services,
          color: context.colors.primaryColor,
        ),
        title: Text(
          info.utility,
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          info.meterNo != null
              ? "Meter: ${info.meterNo} • Start: ${info.startReading ?? 'N/A'}"
              : "No details added",
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () => _editUtility(info),
        ),
      ),
    );
  }

  Widget _buildFinalStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(
          AppLocalizations.of(context)!.agreementAndDocs,
          AppLocalizations.of(context)!.agreementDesc,
        ),

        // Start Date
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            leading: Icon(
              Icons.calendar_today_rounded,
              color: context.colors.primaryColor,
            ),
            title: Text(
              _startDate == null
                  ? AppLocalizations.of(context)!.selectStartDate
                  : "Start Date: ${_startDate!.toString().split(' ')[0]}",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: _startDate != null && _startDate!.day != 1
                ? Text(
                    AppLocalizations.of(context)!.proratedMessage,
                    style: TextStyle(color: Colors.orange, fontSize: 12.sp),
                  )
                : null,
            trailing: Icon(Icons.arrow_forward_ios, size: 18.sp),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime.now().subtract(Duration(days: 30)),
                lastDate: DateTime.now().add(Duration(days: 3650)),
              );
              if (d != null) {
                setState(() {
                  _startDate = d;
                  _prorateFirstMonth = d.day != 1;
                });
              }
            },
          ),
        ),

        SizedBox(height: 16.h),

        // End Date (Optional)
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            leading: Icon(
              Icons.calendar_month_rounded,
              color: Colors.grey.shade600,
            ),
            title: Text(
              _endDate == null
                  ? AppLocalizations.of(context)!.endDateOptional
                  : "End Date: ${_endDate!.toString().split(' ')[0]}",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: _endDate == null ? Colors.grey.shade600 : null,
              ),
            ),
            trailing: _endDate != null
                ? IconButton(
                    icon: Icon(Icons.clear, size: 20.sp),
                    onPressed: () => setState(() => _endDate = null),
                  )
                : Icon(
                    Icons.arrow_forward_ios,
                    size: 18.sp,
                    color: Colors.grey,
                  ),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _startDate ?? DateTime.now(),
                firstDate: _startDate ?? DateTime.now(),
                lastDate: DateTime.now().add(Duration(days: 3650)),
              );
              if (d != null) setState(() => _endDate = d);
            },
          ),
        ),

        SizedBox(height: 28.h),

        // Documents Section – Compact & Gorgeous
        Text(
          AppLocalizations.of(context)!.supportingDocuments,
          style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 12.h),

        // Uploaded Documents Grid
        if (_documents.isNotEmpty)
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.only(bottom: 12.h),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 1,
            ),
            itemCount: _documents.length,
            itemBuilder: (context, i) {
              final isImage =
                  _documents[i].endsWith('.png') ||
                  _documents[i].endsWith('.jpg') ||
                  _documents[i].endsWith('.jpeg');
              return Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: context.colors.cardBackground,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 8,
                        ),
                      ],
                      image: isImage
                          ? DecorationImage(
                              image: AssetImage(_documents[i]),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: !isImage
                        ? Center(
                            child: Icon(
                              _documents[i].endsWith('.pdf')
                                  ? Icons.picture_as_pdf
                                  : Icons.description,
                              size: 36.sp,
                              color: context.colors.primaryColor.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          )
                        : null,
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: () => setState(() => _documents.removeAt(i)),
                      child: Container(
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red.withValues(alpha: 0.9),
                        ),
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 16.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

        // Add Document Button
        Container(
          color: context.colors.primaryColor.withValues(alpha: 0.6),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: _pickDocuments,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 20.h),
              decoration: BoxDecoration(
                color: context.colors.primaryColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.cloud_upload_rounded,
                    size: 42.sp,
                    color: context.colors.primaryColor,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    AppLocalizations.of(context)!.tapToUpload,
                    style: TextStyle(
                      color: context.colors.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context)!.documentExamples,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        if (_documents.isEmpty)
          Padding(
            padding: EdgeInsets.only(top: 12.h),
            child: Text(
              AppLocalizations.of(context)!.noDocuments,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13.sp,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ),

        SizedBox(height: 40.h),

        // Final Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _startDate == null
                ? null
                : () {
                    if (_selectedProperty == null ||
                        _selectedFloor == null ||
                        _selectedRoom == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppLocalizations.of(context)!.selectValidRoomError,
                          ),
                        ),
                      );
                      return;
                    }

                    final tenantProvider = Provider.of<TenantProvider>(
                      context,
                      listen: false,
                    );

                    for (var i = 0; i < _tenants.length; i++) {
                      final tInfo = _tenants[i];
                      final newTenant = Tenant(
                        id: "${DateTime.now().millisecondsSinceEpoch}_$i",
                        propertyId: _selectedProperty!.id,
                        propertyName: _selectedProperty!.name,
                        floorName: _selectedFloor!.floorName,
                        roomName: _selectedRoom!.name,
                        bedName: _selectedBed?.name,
                        name: tInfo.nameCtrl.text,
                        phone: tInfo.phoneCtrl.text,
                        emergencyContacts: tInfo.emergencyContacts,
                        documents: _documents,
                        numberOfPersons:
                            int.tryParse(tInfo.personsCtrl.text) ?? 1,
                        rentAmount: double.tryParse(_rentCtrl.text) ?? 0,
                        securityDeposit:
                            double.tryParse(_depositCtrl.text) ?? 0,
                        startDate: _startDate!,
                        endDate: _endDate,
                        status: 'Active',
                      );
                      tenantProvider.addTenant(newTenant.toJson());
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(context)!.tenantAddedSuccess,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        backgroundColor: Colors.green.shade600,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                    Navigator.pop(context);
                  },
            icon: Icon(Icons.check_circle_rounded, size: 26.sp),
            label: Text(
              AppLocalizations.of(context)!.completeAndSave,
              style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _startDate == null
                  ? Colors.grey.shade400
                  : Colors.green.shade600,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 18.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 8,
              shadowColor: Colors.green.withValues(alpha: 0.4),
            ),
          ),
        ),
      ],
    );
  }

  // Simulate document picker (replace with image_picker or file_picker in real app)
  void _pickDocuments() {
    // In real app: use file_picker or image_picker
    // For demo, adding dummy assets
    setState(() {
      _documents.addAll([
        "assets/documents/sample_aadhaar.png",
        "assets/documents/rental_agreement.pdf",
        "assets/documents/tenant_photo.jpg",
      ]);
    });
  }

  Widget _header(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: context.colors.textPrimary,
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(
            color: context.colors.textSecondary,
            fontSize: 13.sp,
          ),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }

  InputDecoration _inputDec(String label) => InputDecoration(
    labelText: label,
    filled: true,
    fillColor: context.colors.cardBackground,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: context.colors.divider),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: context.colors.primaryColor, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.red, width: 2),
    ),
  );

  Widget _field(
    TextEditingController c,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
    List<TextInputFormatter>? formatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: c,
      keyboardType: keyboardType,
      inputFormatters: formatters,
      validator: validator,
      decoration: _inputDec(
        label,
      ).copyWith(prefixIcon: Icon(icon, color: context.colors.primaryColor)),
    );
  }

  Widget _buttons({String? finalText}) {
    return Row(
      children: [
        if (_currentStep > 0)
          Expanded(
            child: OutlinedButton(
              onPressed: _prevStep,
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(AppLocalizations.of(context)!.back),
            ),
          ),
        if (_currentStep > 0) SizedBox(width: 12.w),
        Expanded(
          child: ElevatedButton(
            onPressed: _nextStep,
            style: ElevatedButton.styleFrom(
              backgroundColor: context.colors.primaryColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 14.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              _currentStep == 4
                  ? (finalText ?? AppLocalizations.of(context)!.save)
                  : AppLocalizations.of(context)!.next,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
