import 'package:flutter/material.dart';

import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/features/auth/data/models/auth_models.dart';

class AddEditStaffScreen extends StatefulWidget {
  final User? staffToEdit;
  const AddEditStaffScreen({super.key, this.staffToEdit});

  @override
  State<AddEditStaffScreen> createState() => _AddEditStaffScreenState();
}

class _AddEditStaffScreenState extends State<AddEditStaffScreen> {
  // Basic Info Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _roleNameController = TextEditingController(text: "Property Manager");

  // Permission Map - Mutable for UI state
  late Map<String, bool> _permissions;

  @override
  void initState() {
    super.initState();
    _initializePermissions(widget.staffToEdit?.permissions);
    if (widget.staffToEdit != null) {
      _nameController.text = widget.staffToEdit!.name ?? "";
      _emailController.text = widget.staffToEdit!.email ?? "";
      _phoneController.text = widget.staffToEdit!.phone ?? "";
      _roleNameController.text =
          widget.staffToEdit!.roleDetails?.name ?? "Manager";
    }
  }

  void _initializePermissions(Permissions? existing) {
    // If editing existing, load values. Else default to all false.
    final p = existing ?? const Permissions();

    _permissions = {
      // Properties
      'propertiesView': p.propertiesView,
      'propertiesAdd': p.propertiesAdd,
      'propertiesEdit': p.propertiesEdit,
      'propertiesDelete': p.propertiesDelete,

      // Tenants
      'tenantsView': p.tenantsView,
      'tenantsAdd': p.tenantsAdd,
      'tenantsEdit': p.tenantsEdit,
      'tenantsCheckout': p.tenantsCheckout,

      // Payments
      'paymentsView': p.paymentsView,
      'paymentsMark': p.paymentsMark,
      'paymentsApproveProof': p.paymentsApproveProof,
      'paymentsExport': p.paymentsExport, // View Only vs Edit
      // Complaints
      'complaintsView': p.complaintsView,
      'complaintsAssign': p.complaintsAssign,
      'complaintsUpdate': p.complaintsUpdate,
      'complaintsClose': p.complaintsClose,

      // Maintenance
      'maintenanceView': p.maintenanceView,
      'maintenanceAdd': p.maintenanceAdd,
      'maintenanceUpdate': p.maintenanceUpdate,
      'maintenanceComplete': p.maintenanceComplete,

      // Notifications
      'notificationsSend': p.notificationsSend,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.scaffoldBackground,
      appBar: AppBar(
        title: Text(widget.staffToEdit == null ? "Add Staff" : "Edit Staff"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: context.colors.textPrimary,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader("Basic Information"),
            SizedBox(height: 16.h),
            _buildTextField("Full Name", _nameController),
            SizedBox(height: 12.h),
            _buildTextField("Email", _emailController),
            SizedBox(height: 12.h),
            _buildTextField("Phone", _phoneController),
            SizedBox(height: 12.h),
            _buildTextField("Role Name", _roleNameController),

            SizedBox(height: 32.h),
            _buildSectionHeader("Permissions"),
            SizedBox(height: 8.h),
            Text(
              "Toggle specific rights for this manager.",
              style: TextStyle(
                color: context.colors.textSecondary,
                fontSize: 13.sp,
              ),
            ),
            SizedBox(height: 16.h),

            _buildPermissionGroup("Properties", [
              _permTile("View Properties", 'propertiesView'),
              _permTile("Add Properties", 'propertiesAdd'),
              _permTile("Edit Properties", 'propertiesEdit'),
              _permTile("Delete Properties", 'propertiesDelete'),
            ]),

            _buildPermissionGroup("Tenants", [
              _permTile("View Tenants", 'tenantsView'),
              _permTile("Add Tenant", 'tenantsAdd'),
              _permTile("Edit Tenant", 'tenantsEdit'),
              _permTile("Check-out / Remove", 'tenantsCheckout'),
            ]),

            _buildPermissionGroup("Payments & Rent", [
              _permTile("View Payments/Rent", 'paymentsView'),
              _permTile("Mark Paid / Create", 'paymentsMark'),
              _permTile("Approve Proofs", 'paymentsApproveProof'),
              _permTile(
                "Export/Edit Financials",
                'paymentsExport',
              ), // Using export flag as a high-level admin right proxy
            ]),

            _buildPermissionGroup("Complaints", [
              _permTile("View Complaints", 'complaintsView'),
              _permTile("Assign Staff", 'complaintsAssign'),
              _permTile("Update Status", 'complaintsUpdate'),
              _permTile("Close/Resolve", 'complaintsClose'),
            ]),

            _buildPermissionGroup("Notifications", [
              _permTile("Send Reminders/Notifs", 'notificationsSend'),
            ]),

            SizedBox(height: 40.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // TODO: Save to backend
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("Staff Saved (Mock)")));
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colors.primaryColor,
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  "Save Staff Member",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18.sp,
        fontWeight: FontWeight.bold,
        color: context.colors.textPrimary,
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildPermissionGroup(String title, List<Widget> children) {
    return Container(
      margin: EdgeInsets.only(bottom: 20.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: context.colors.primaryColor,
            ),
          ),
          Divider(height: 20.h),
          ...children,
        ],
      ),
    );
  }

  Widget _permTile(String label, String key) {
    return SwitchListTile(
      title: Text(label, style: TextStyle(fontSize: 14.sp)),
      value: _permissions[key] ?? false,
      activeThumbColor: context.colors.primaryColor,
      onChanged: (val) {
        setState(() {
          _permissions[key] = val;
        });
      },
      contentPadding: EdgeInsets.zero,
      dense: true,
    );
  }
}
