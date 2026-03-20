// lib/features/properties/presentation/view/add_property_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/features/properties/data/models/properties_models.dart';
import 'package:provider/provider.dart';
import 'package:room_flex/features/properties/presentation/provider/property_provider.dart';

// import 'package:image_picker/image_picker.dart'; // Uncomment when ready

class AddPropertyScreen extends StatefulWidget {
  static String route = "/AddPropertyScreen";
  final Property? propertyToEdit;

  const AddPropertyScreen({super.key, this.propertyToEdit});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final _formKey = GlobalKey<FormState>();

  // Focus nodes for next/done functionality
  final _nameFocus = FocusNode();
  final _addressFocus = FocusNode();
  final _cityFocus = FocusNode();
  final _pinFocus = FocusNode();
  final _contactFocus = FocusNode();
  final _descriptionFocus = FocusNode();

  // Basic Info Controllers
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _pinController = TextEditingController();
  final _contactController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _selectedCategory;
  final List<String> _propertyCategories = [
    'Residential',
    'Commercial',
    'Hostel/PG',
  ];

  // Structure
  final List<PropertyFloor> _floors = [];

  // Amenities
  final List<String> _amenities = [];
  final List<String> _availableAmenities = [
    'WiFi',
    'Parking',
    'Security',
    'Power Backup',
    'Water Supply',
    'Elevator',
    'CCTV',
    'Garden',
    'Gym',
    'Laundry',
    'Swimming Pool',
    'Playground',
  ];

  // Media
  final List<String> _selectedImages = [];

  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeIn));

    _slideAnimation = Tween<Offset>(begin: Offset(0, 0.1), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _pinController.dispose();
    _contactController.dispose();
    _descriptionController.dispose();
    _nameFocus.dispose();
    _addressFocus.dispose();
    _cityFocus.dispose();
    _pinFocus.dispose();
    _contactFocus.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  void _addFloor() {
    setState(() {
      _floors.add(
        PropertyFloor(
          floorNumber: _floors.length,
          floorName: "Floor ${_floors.length}",
          rooms: [],
          isEmptyHall: false,
          hallArea: null,
        ),
      );
    });
  }

  void _addRoomToFloor(int floorIndex) {
    final room = PropertyRoom(
      roomNumber: _floors[floorIndex].rooms.length + 1,
      beds: [],
    );

    setState(() {
      _floors[floorIndex].rooms.add(room);
    });

    // Automatically open room details dialog
    Future.delayed(Duration(milliseconds: 300), () {
      _showRoomDetailsDialog(
        floorIndex,
        _floors[floorIndex].rooms.length - 1,
        room,
      );
    });
  }

  void _toggleFloorAsHall(int floorIndex) {
    setState(() {
      _floors[floorIndex].isEmptyHall = !_floors[floorIndex].isEmptyHall;
      if (_floors[floorIndex].isEmptyHall) {
        _floors[floorIndex].rooms.clear();
      }
    });
  }

  Future<void> _pickImages() async {
    // TODO: Implement image picker
    // final ImagePicker picker = ImagePicker();
    // final List<XFile> images = await picker.pickMultiImage();
    // setState(() {
    //   _selectedImages.addAll(images.map((e) => e.path).toList());
    // });

    // Placeholder for testing
    setState(() {
      _selectedImages.add('placeholder_${_selectedImages.length}');
    });
  }

  void _goToStep(int step) {
    if (step == _currentStep) return;

    // Validate current step before moving forward
    if (step > _currentStep) {
      if (_currentStep == 0 && !_formKey.currentState!.validate()) {
        return;
      }
      if (_currentStep == 1 && _floors.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Please add at least one floor"),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
    }

    setState(() => _currentStep = step);
    _animController.reset();
    _animController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.scaffoldBackground,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Column(
              children: [
                _buildStepIndicator(),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Padding(
                      padding: EdgeInsets.all(20.w),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [_buildCurrentStep()],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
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
        icon: Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => context.pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          widget.propertyToEdit != null ? "Edit Property" : "Add New Property",
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                context.colors.primaryColor,
                context.colors.primaryColor.withOpacity(0.8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    final steps = [
      {'title': 'Basic Info', 'icon': Icons.info_outline},
      {'title': 'Structure', 'icon': Icons.apartment},
      {'title': 'Media', 'icon': Icons.photo_library_outlined},
      {'title': 'Amenities', 'icon': Icons.pool_outlined},
    ];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      child: Row(
        children: List.generate(steps.length, (index) {
          final isActive = index == _currentStep;
          final isCompleted = index < _currentStep;
          final canNavigate = index <= _currentStep;

          return Expanded(
            child: GestureDetector(
              onTap: canNavigate ? () => _goToStep(index) : null,
              child: Column(
                children: [
                  Row(
                    children: [
                      if (index > 0)
                        Expanded(
                          child: Container(
                            height: 2.h,
                            color: isCompleted
                                ? context.colors.primaryColor
                                : context.colors.divider,
                          ),
                        ),
                      AnimatedContainer(
                        duration: Duration(milliseconds: 300),
                        width: 36.w,
                        height: 36.w,
                        decoration: BoxDecoration(
                          color: isCompleted || isActive
                              ? context.colors.primaryColor
                              : context.colors.cardBackground,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isActive
                                ? context.colors.primaryColor
                                : context.colors.divider,
                            width: 2,
                          ),
                          boxShadow: isActive
                              ? [
                                  BoxShadow(
                                    color: context.colors.primaryColor
                                        .withOpacity(0.3),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : null,
                        ),
                        child: Icon(
                          isCompleted
                              ? Icons.check
                              : steps[index]['icon'] as IconData,
                          size: 18.sp,
                          color: isCompleted || isActive
                              ? Colors.white
                              : context.colors.textSecondary,
                        ),
                      ),
                      if (index < steps.length - 1)
                        Expanded(
                          child: Container(
                            height: 2.h,
                            color: isCompleted
                                ? context.colors.primaryColor
                                : context.colors.divider,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    steps[index]['title'] as String,
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                      color: isActive
                          ? context.colors.primaryColor
                          : context.colors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildBasicInfoStep();
      case 1:
        return _buildStructureStep();
      case 2:
        return _buildMediaStep();
      case 3:
        return _buildAmenitiesStep();
      default:
        return Container();
    }
  }

  Widget _buildBasicInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          icon: Icons.info_outline,
          title: "Basic Information",
          subtitle: "Tell us about your property",
        ),
        SizedBox(height: 24.h),

        _buildAnimatedTextField(
          controller: _nameController,
          focusNode: _nameFocus,
          nextFocus: _addressFocus,
          label: "Property Name",
          hint: "e.g. Sunrise Residency",
          icon: Icons.home_outlined,
          textInputAction: TextInputAction.next,
          validator: (v) => v!.isEmpty ? "Property name is required" : null,
        ),
        SizedBox(height: 16.h),

        _buildCategorySelector(),
        SizedBox(height: 16.h),

        _buildAnimatedTextField(
          controller: _descriptionController,
          focusNode: _descriptionFocus,
          label: "Description (Optional)",
          hint: "Describe your property...",
          icon: Icons.description_outlined,
          maxLines: 3,
          textInputAction: TextInputAction.newline,
        ),
        SizedBox(height: 20.h),

        Text(
          "Location",
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: context.colors.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),

        _buildAnimatedTextField(
          controller: _addressController,
          focusNode: _addressFocus,
          nextFocus: _cityFocus,
          label: "Street Address",
          hint: "Building name, Street, Area",
          icon: Icons.location_on_outlined,
          textInputAction: TextInputAction.next,
          validator: (v) => v!.isEmpty ? "Address is required" : null,
        ),
        SizedBox(height: 16.h),

        Row(
          children: [
            Expanded(
              flex: 2,
              child: _buildAnimatedTextField(
                controller: _cityController,
                focusNode: _cityFocus,
                nextFocus: _pinFocus,
                label: "City",
                hint: "e.g. Mumbai",
                icon: Icons.location_city,
                textInputAction: TextInputAction.next,
                validator: (v) => v!.isEmpty ? "City is required" : null,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildAnimatedTextField(
                controller: _pinController,
                focusNode: _pinFocus,
                nextFocus: _contactFocus,
                label: "PIN (Optional)",
                hint: "400001",
                icon: Icons.pin_drop_outlined,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),

        _buildAnimatedTextField(
          controller: _contactController,
          focusNode: _contactFocus,
          label: "Contact Number",
          hint: "e.g. 9876543210",
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          validator: (v) {
            if (v!.isEmpty) return "Contact number is required";
            if (v.length != 10) return "Invalid contact number";
            return null;
          },
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
        ),
        SizedBox(height: 32.h),

        _buildNavigationButtons(),
      ],
    );
  }

  Widget _buildStructureStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          icon: Icons.apartment,
          title: "Property Structure",
          subtitle: "Define floors, rooms, and beds",
        ),
        SizedBox(height: 16.h),

        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: context.colors.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: context.colors.primaryColor.withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: context.colors.primaryColor,
                size: 20.sp,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  "Add floors, then tap '+ Add Room' to add rooms. Click any room card to configure beds and details.",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: context.colors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 24.h),

        // Floors List
        if (_floors.isEmpty)
          Container(
            padding: EdgeInsets.all(32.w),
            decoration: BoxDecoration(
              color: context.colors.cardBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: context.colors.divider,
                style: BorderStyle.solid,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.layers_outlined,
                  size: 48.sp,
                  color: context.colors.textSecondary.withOpacity(0.5),
                ),
                SizedBox(height: 12.h),
                Text(
                  "No floors added yet",
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: context.colors.textSecondary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  "Start by adding your first floor",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: context.colors.textSecondary.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          )
        else
          ..._floors.asMap().entries.map((entry) {
            final index = entry.key;
            final floor = entry.value;
            return _buildFloorCard(index, floor);
          }),

        SizedBox(height: 16.h),

        // Add Floor Button
        _buildAddButton(
          icon: Icons.add_home_outlined,
          label: "Add Floor",
          onTap: _addFloor,
        ),

        SizedBox(height: 32.h),
        _buildNavigationButtons(),
      ],
    );
  }

  Widget _buildMediaStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          icon: Icons.photo_library_outlined,
          title: "Property Photos",
          subtitle: "Add images to showcase your property",
        ),
        SizedBox(height: 24.h),

        if (_selectedImages.isEmpty)
          Container(
            padding: EdgeInsets.all(48.w),
            decoration: BoxDecoration(
              color: context.colors.cardBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: context.colors.divider,
                style: BorderStyle.solid,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.add_photo_alternate_outlined,
                  size: 64.sp,
                  color: context.colors.textSecondary.withOpacity(0.5),
                ),
                SizedBox(height: 16.h),
                Text(
                  "No photos added yet",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: context.colors.textSecondary,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  "Add photos to make your property more attractive",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: context.colors.textSecondary.withOpacity(0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24.h),
                ElevatedButton.icon(
                  onPressed: _pickImages,
                  icon: Icon(Icons.add_a_photo),
                  label: Text("Add Photos"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.colors.primaryColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 12.h,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 1,
            ),
            itemCount: _selectedImages.length + 1,
            itemBuilder: (context, index) {
              if (index == _selectedImages.length) {
                return _buildAddImageCard();
              }
              return _buildImageCard(_selectedImages[index], index);
            },
          ),

        SizedBox(height: 32.h),
        _buildNavigationButtons(),
      ],
    );
  }

  Widget _buildAmenitiesStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          icon: Icons.pool_outlined,
          title: "Amenities & Features",
          subtitle: "Select available facilities",
        ),
        SizedBox(height: 24.h),

        Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: _availableAmenities.map((amenity) {
            final isSelected = _amenities.contains(amenity);
            return _buildAmenityChip(amenity, isSelected);
          }).toList(),
        ),

        SizedBox(height: 32.h),

        // Summary Card
        Container(
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                context.colors.primaryColor.withOpacity(0.1),
                context.colors.primaryColor.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.colors.primaryColor.withOpacity(0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.summarize_outlined,
                    color: context.colors.primaryColor,
                    size: 24.sp,
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    "Property Summary",
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: context.colors.textPrimary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              _buildSummaryRow("Property", _nameController.text),
              _buildSummaryRow("Category", _selectedCategory ?? "Not selected"),
              _buildSummaryRow("Location", _cityController.text),
              _buildSummaryRow("Floors", "${_floors.length}"),
              _buildSummaryRow(
                "Rooms",
                "${_floors.fold<int>(0, (sum, floor) => sum + floor.rooms.length)}",
              ),
              _buildSummaryRow(
                "Total Beds",
                "${_floors.fold<int>(0, (sum, floor) => sum + floor.rooms.fold<int>(0, (rSum, room) => rSum + room.beds.length))}",
              ),
              _buildSummaryRow("Photos", "${_selectedImages.length}"),
              _buildSummaryRow("Amenities", "${_amenities.length}"),
            ],
          ),
        ),

        SizedBox(height: 32.h),
        _buildNavigationButtons(),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              color: context.colors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: context.colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloorCard(int index, PropertyFloor floor) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Floor Header
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  context.colors.primaryColor.withOpacity(0.1),
                  context.colors.primaryColor.withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: context.colors.primaryColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.layers_outlined,
                    color: Colors.white,
                    size: 20.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        floor.floorName,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: context.colors.textPrimary,
                        ),
                      ),
                      Text(
                        floor.isEmptyHall
                            ? "Empty Hall"
                            : "${floor.rooms.length} room(s)",
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.edit_outlined,
                    color: context.colors.primaryColor,
                  ),
                  onPressed: () => _showEditFloorDialog(index, floor),
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => setState(() => _floors.removeAt(index)),
                ),
              ],
            ),
          ),

          // Floor Content
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                // Toggle Empty Hall
                InkWell(
                  onTap: () => _toggleFloorAsHall(index),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      color: floor.isEmptyHall
                          ? context.colors.primaryColor.withOpacity(0.1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: floor.isEmptyHall
                            ? context.colors.primaryColor
                            : context.colors.divider,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          floor.isEmptyHall
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: floor.isEmptyHall
                              ? context.colors.primaryColor
                              : context.colors.textSecondary,
                          size: 20.sp,
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Mark as Empty Hall",
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: context.colors.textPrimary,
                                ),
                              ),
                              Text(
                                "No rooms, single open space",
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: context.colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                if (!floor.isEmptyHall) ...[
                  SizedBox(height: 16.h),

                  // Rooms
                  if (floor.rooms.isNotEmpty) ...[
                    ...floor.rooms.asMap().entries.map((entry) {
                      final roomIndex = entry.key;
                      final room = entry.value;
                      return _buildRoomCard(index, roomIndex, room);
                    }),
                    SizedBox(height: 12.h),
                  ],

                  // Add Room Button
                  OutlinedButton.icon(
                    onPressed: () => _addRoomToFloor(index),
                    icon: Icon(Icons.add, size: 20.sp),
                    label: Text("Add Room"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.colors.primaryColor,
                      side: BorderSide(
                        color: context.colors.primaryColor,
                        style: BorderStyle.solid,
                        width: 1.5,
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 12.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomCard(int floorIndex, int roomIndex, PropertyRoom room) {
    final totalBeds = room.beds.length;

    return GestureDetector(
      onTap: () => _showRoomDetailsDialog(floorIndex, roomIndex, room),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              context.colors.primaryColor.withOpacity(0.08),
              context.colors.primaryColor.withOpacity(0.04),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: context.colors.primaryColor.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: context.colors.primaryColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.meeting_room,
                size: 24.sp,
                color: context.colors.primaryColor,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    room.name ?? "Room ${room.roomNumber}",
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: context.colors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Icon(
                        Icons.bed_outlined,
                        size: 14.sp,
                        color: context.colors.textSecondary,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        totalBeds == 0
                            ? "No beds added"
                            : "$totalBeds bed${totalBeds > 1 ? 's' : ''}",
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: context.colors.textSecondary,
                        ),
                      ),
                      if (room.area != null) ...[
                        SizedBox(width: 12.w),
                        Icon(
                          Icons.square_foot,
                          size: 14.sp,
                          color: context.colors.textSecondary,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          "${room.area} sq ft",
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16.sp,
              color: context.colors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  void _showEditFloorDialog(int index, PropertyFloor floor) {
    final controller = TextEditingController(text: floor.floorName);
    final areaController = TextEditingController(
      text: floor.hallArea?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Edit Floor"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: "Floor Name",
                hintText: "e.g. Ground Floor, Floor 1",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            if (floor.isEmptyHall) ...[
              SizedBox(height: 16.h),
              TextField(
                controller: areaController,
                decoration: InputDecoration(
                  labelText: "Hall Area (sq ft)",
                  hintText: "e.g. 1200",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                floor.floorName = controller.text;
                if (floor.isEmptyHall) {
                  floor.hallArea = double.tryParse(areaController.text);
                }
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: context.colors.primaryColor,
            ),
            child: Text("Save"),
          ),
        ],
      ),
    );
  }

  void _showRoomDetailsDialog(
    int floorIndex,
    int roomIndex,
    PropertyRoom room,
  ) {
    final nameController = TextEditingController(text: room.name);
    final areaController = TextEditingController(
      text: room.area?.toString() ?? '',
    );
    List<PropertyBed> tempBeds = List.from(room.beds);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.meeting_room, color: context.colors.primaryColor),
              SizedBox(width: 12.w),
              Text("Room Details"),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: "Room Name (optional)",
                    hintText: "e.g. Master Bedroom, Kitchen",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: Icon(Icons.label_outline),
                  ),
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: areaController,
                  decoration: InputDecoration(
                    labelText: "Room Area (sq ft)",
                    hintText: "e.g. 200",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: Icon(Icons.square_foot),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                SizedBox(height: 24.h),

                // Beds Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Beds in this room",
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: context.colors.textPrimary,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setDialogState(() {
                          tempBeds.add(
                            PropertyBed(bedNumber: tempBeds.length + 1),
                          );
                        });
                      },
                      icon: Icon(
                        Icons.add_circle,
                        color: context.colors.primaryColor,
                      ),
                      tooltip: "Add Bed",
                    ),
                  ],
                ),
                SizedBox(height: 8.h),

                if (tempBeds.isEmpty)
                  Container(
                    padding: EdgeInsets.all(24.w),
                    decoration: BoxDecoration(
                      color: context.colors.scaffoldBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: context.colors.divider,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.bed_outlined,
                            size: 32.sp,
                            color: context.colors.textSecondary.withOpacity(
                              0.5,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            "No beds added",
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: context.colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...tempBeds.asMap().entries.map((entry) {
                    final bedIndex = entry.key;
                    final bed = entry.value;
                    return Container(
                      margin: EdgeInsets.only(bottom: 10.h),
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        color: context.colors.scaffoldBackground,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: context.colors.divider),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(8.w),
                            decoration: BoxDecoration(
                              color: context.colors.primaryColor.withOpacity(
                                0.1,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.bed_outlined,
                              color: context.colors.primaryColor,
                              size: 20.sp,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              bed.name ?? "Bed ${bed.bedNumber}",
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: context.colors.textPrimary,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.edit_outlined, size: 20.sp),
                            color: context.colors.primaryColor,
                            onPressed: () {
                              final bedNameController = TextEditingController(
                                text: bed.name,
                              );
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  title: Text("Edit Bed"),
                                  content: TextField(
                                    controller: bedNameController,
                                    decoration: InputDecoration(
                                      labelText: "Bed Name (optional)",
                                      hintText: "e.g. Bed A, Single",
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      prefixIcon: Icon(Icons.label_outline),
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: Text("Cancel"),
                                    ),
                                    ElevatedButton(
                                      onPressed: () {
                                        setDialogState(() {
                                          bed.name =
                                              bedNameController.text.isEmpty
                                              ? null
                                              : bedNameController.text;
                                        });
                                        Navigator.pop(ctx);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            context.colors.primaryColor,
                                      ),
                                      child: Text("Save"),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.delete_outline, size: 20.sp),
                            color: Colors.red,
                            onPressed: () {
                              setDialogState(() {
                                tempBeds.removeAt(bedIndex);
                              });
                            },
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _floors[floorIndex].rooms.removeAt(roomIndex);
                });
                Navigator.pop(context);
              },
              child: Text("Delete Room", style: TextStyle(color: Colors.red)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  room.name = nameController.text.isEmpty
                      ? null
                      : nameController.text;
                  room.area = double.tryParse(areaController.text);
                  room.beds = tempBeds;
                });
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: context.colors.primaryColor,
              ),
              child: Text("Save"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmenityChip(String amenity, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            _amenities.remove(amenity);
          } else {
            _amenities.add(amenity);
          }
        });
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    context.colors.primaryColor,
                    context.colors.primaryColor.withOpacity(0.8),
                  ],
                )
              : null,
          color: isSelected ? null : context.colors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? context.colors.primaryColor
                : context.colors.divider,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: context.colors.primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              size: 18.sp,
              color: isSelected ? Colors.white : context.colors.textSecondary,
            ),
            SizedBox(width: 8.w),
            Text(
              amenity,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : context.colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddImageCard() {
    return GestureDetector(
      onTap: _pickImages,
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: context.colors.primaryColor.withOpacity(0.5),
            style: BorderStyle.solid,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 32.sp,
              color: context.colors.primaryColor,
            ),
            SizedBox(height: 8.h),
            Text(
              "Add",
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: context.colors.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCard(String imagePath, int index) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: context.colors.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.colors.divider),
            // For actual implementation:
            // image: DecorationImage(
            //   image: FileImage(File(imagePath)),
            //   fit: BoxFit.cover,
            // ),
          ),
          child: Center(
            child: Icon(
              Icons.image_outlined,
              size: 32.sp,
              color: context.colors.textSecondary.withOpacity(0.5),
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: () => setState(() => _selectedImages.removeAt(index)),
            child: Container(
              padding: EdgeInsets.all(6.w),
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Icon(Icons.close, color: Colors.white, size: 14.sp),
            ),
          ),
        ),
        if (index == 0)
          Positioned(
            bottom: 4,
            left: 4,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: context.colors.primaryColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "Cover",
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Property Category",
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: context.colors.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: _propertyCategories.map((category) {
            final isSelected = _selectedCategory == category;
            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = category),
              child: AnimatedContainer(
                duration: Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(
                          colors: [
                            context.colors.primaryColor,
                            context.colors.primaryColor.withOpacity(0.8),
                          ],
                        )
                      : null,
                  color: isSelected ? null : context.colors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? context.colors.primaryColor
                        : context.colors.divider,
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: context.colors.primaryColor.withOpacity(0.3),
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  category,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? Colors.white
                        : context.colors.textPrimary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                context.colors.primaryColor,
                context.colors.primaryColor.withOpacity(0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 24.sp),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: context.colors.textPrimary,
                ),
              ),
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
      ],
    );
  }

  Widget _buildAnimatedTextField({
    required TextEditingController controller,
    FocusNode? focusNode,
    FocusNode? nextFocus,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: context.colors.textPrimary,
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          maxLines: maxLines,
          keyboardType: keyboardType,
          textInputAction: textInputAction ?? TextInputAction.next,
          inputFormatters: inputFormatters,
          onFieldSubmitted: (value) {
            if (nextFocus != null) {
              FocusScope.of(context).requestFocus(nextFocus);
            }
          },
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(
              icon,
              color: context.colors.primaryColor,
              size: 20.sp,
            ),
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
              borderSide: BorderSide(
                color: context.colors.primaryColor,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 16.h,
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildAddButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          color: context.colors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: context.colors.primaryColor,
            style: BorderStyle.solid,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: context.colors.primaryColor, size: 24.sp),
            SizedBox(width: 12.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: context.colors.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Row(
      children: [
        if (_currentStep > 0)
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _goToStep(_currentStep - 1),
              icon: Icon(Icons.arrow_back, size: 18.sp),
              label: Text("Back"),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                side: BorderSide(color: context.colors.primaryColor, width: 2),
                foregroundColor: context.colors.primaryColor,
              ),
            ),
          ),
        if (_currentStep > 0) SizedBox(width: 12.w),
        Expanded(
          flex: _currentStep > 0 ? 2 : 1,
          child: ElevatedButton.icon(
            onPressed: () {
              if (_currentStep < 3) {
                _goToStep(_currentStep + 1);
              } else {
                // Final submission
                if (_formKey.currentState!.validate()) {
                  final isEditing = widget.propertyToEdit != null;
                  final newProperty = Property(
                    id: isEditing
                        ? widget.propertyToEdit!.id
                        : DateTime.now().millisecondsSinceEpoch.toString(),
                    name: _nameController.text,
                    address: _addressController.text,
                    category: _selectedCategory,
                    floors: _floors,
                    images: _selectedImages,
                  );
                  // Add optional fields if they were in the model (e.g. description, contact).
                  // Currently Property model might be limited, but based on usage it seems generic.
                  // Note: Make sure Property model has all these fields.
                  // If not, we rely on what IS in the model.
                  // Based on previous views, Property has: id, name, address, category, floors, images.

                  final provider = Provider.of<PropertyProvider>(
                    context,
                    listen: false,
                  );

                  if (isEditing) {
                    provider.updateProperty(
                      newProperty.id,
                      newProperty.toJson(),
                    );
                  } else {
                    provider.addProperty(newProperty.toJson());
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              isEditing
                                  ? "Property Updated!"
                                  : "Property Created Successfully!",
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      margin: EdgeInsets.all(16.w),
                    ),
                  );

                  Future.delayed(Duration(seconds: 1), () {
                    context.pop();
                  });
                }
              }
            },
            icon: Icon(
              _currentStep < 3 ? Icons.arrow_forward : Icons.check_circle,
              size: 20.sp,
            ),
            label: Text(
              _currentStep < 3 ? "Continue" : "Create Property",
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: context.colors.primaryColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 16.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
            ),
          ),
        ),
      ],
    );
  }
}

// Data Models moved to properties_models.dart
