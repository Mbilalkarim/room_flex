// lib/features/auth/data/models/auth_models.dart

class User {
  final String? id;
  final String? name;
  final String? email;
  final String? phone;
  final String? role; // "admin", "tenant", or custom role name
  final UserRole? roleDetails; // Dynamic role with permissions
  final String? profileImage;
  final String? token;
  final String? refreshToken;
  final bool? isEmailVerified;
  final bool? isPhoneVerified;
  final List<String>? assignedPropertyIds;
  final String? tenantId;
  final String? tenantName;
  final String? tenantDomain;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  User({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.role,
    this.roleDetails,
    this.profileImage,
    this.token,
    this.refreshToken,
    this.isEmailVerified,
    this.isPhoneVerified,
    this.assignedPropertyIds,
    this.tenantId,
    this.tenantName,
    this.tenantDomain,
    this.createdAt,
    this.updatedAt,
  });

  // Helper getters
  bool get isAdmin =>
      role?.toLowerCase() == 'admin' ||
      role?.toLowerCase() == 'super_admin' ||
      role?.toLowerCase() == 'owner';
  bool get isOwner => role?.toLowerCase() == 'owner';
  bool get isTenant => role?.toLowerCase() == 'tenant';
  bool get isStaff => !isAdmin && !isOwner && !isTenant;

  // Get permissions (admin/owner has all, tenant has none, staff has role permissions)
  Permissions get permissions {
    if (isAdmin || isOwner) {
      return Permissions.adminPermissions();
    } else if (isTenant) {
      return Permissions.empty();
    } else if (roleDetails != null) {
      return roleDetails!.permissions;
    }
    return Permissions.empty();
  }

  factory User.fromJson(Map<String, dynamic> json) {
    // Map backend assignments to property IDs
    List<String>? propertyIds;
    if (json['assignments'] != null) {
      propertyIds = (json['assignments'] as List)
          .map((e) => e['property_id'].toString())
          .toList();
    } else if (json['assigned_property_ids'] != null) {
      // Fallback/Legacy
      propertyIds = List<String>.from(json['assigned_property_ids'] as List);
    }

    // Parse roles array if present (new API format)
    String? assignedRole = json['role'] as String?;
    if (assignedRole == null &&
        json['roles'] is List &&
        (json['roles'] as List).isNotEmpty) {
      assignedRole = (json['roles'] as List).first.toString();
    }

    return User(
      id: json['id']?.toString(),
      name: json['name'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      role: assignedRole,
      // Backend doesn't send role_details object yet, but we might construct it or leave null
      roleDetails: json['role_details'] != null
          ? UserRole.fromJson(json['role_details'] as Map<String, dynamic>)
          : null,
      profileImage: json['profile_image'] as String?,
      token: json['token'] as String?,
      refreshToken: json['refresh_token'] as String?,
      isEmailVerified:
          json['is_active'] == true || json['is_email_verified'] == true,
      isPhoneVerified: json['is_phone_verified'] as bool?,
      assignedPropertyIds: propertyIds,
      tenantId: json['tenant_id']?.toString(),
      tenantName: json['tenant_name'] as String?,
      tenantDomain: json['tenant_domain'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      if (roleDetails != null) 'role_details': roleDetails!.toJson(),
      'profile_image': profileImage,
      'token': token,
      'refresh_token': refreshToken,
      'is_email_verified': isEmailVerified,
      'is_phone_verified': isPhoneVerified,
      if (assignedPropertyIds != null)
        'assigned_property_ids': assignedPropertyIds,
      'tenant_id': tenantId,
      'tenant_name': tenantName,
      'tenant_domain': tenantDomain,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? role,
    UserRole? roleDetails,
    String? profileImage,
    String? token,
    String? refreshToken,
    bool? isEmailVerified,
    bool? isPhoneVerified,
    List<String>? assignedPropertyIds,
    String? tenantId,
    String? tenantName,
    String? tenantDomain,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      roleDetails: roleDetails ?? this.roleDetails,
      profileImage: profileImage ?? this.profileImage,
      token: token ?? this.token,
      refreshToken: refreshToken ?? this.refreshToken,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      assignedPropertyIds: assignedPropertyIds ?? this.assignedPropertyIds,
      tenantId: tenantId ?? this.tenantId,
      tenantName: tenantName ?? this.tenantName,
      tenantDomain: tenantDomain ?? this.tenantDomain,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, name: $name, email: $email, role: $role)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id && other.email == email;
  }

  @override
  int get hashCode => id.hashCode ^ email.hashCode;
}

/// Dynamic role with permissions
class UserRole {
  final String id;
  final String name;
  final String? description;
  final Permissions permissions;

  UserRole({
    required this.id,
    required this.name,
    this.description,
    required this.permissions,
  });

  factory UserRole.fromJson(Map<String, dynamic> json) {
    return UserRole(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      permissions: Permissions.fromJson(
        json['permissions'] as Map<String, dynamic>,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (description != null) 'description': description,
      'permissions': permissions.toJson(),
    };
  }
}

/// Dynamic permissions - all boolean flags
class Permissions {
  // Properties
  final bool propertiesView;
  final bool propertiesAdd;
  final bool propertiesEdit;
  final bool propertiesDelete;

  // Tenants
  final bool tenantsView;
  final bool tenantsAdd;
  final bool tenantsEdit;
  final bool tenantsCheckout;

  // Payments
  final bool paymentsView;
  final bool paymentsMark;
  final bool paymentsApproveProof;
  final bool paymentsExport;

  // Complaints
  final bool complaintsView;
  final bool complaintsAssign;
  final bool complaintsUpdate;
  final bool complaintsClose;

  // Maintenance
  final bool maintenanceView;
  final bool maintenanceAdd;
  final bool maintenanceUpdate;
  final bool maintenanceComplete;

  // Utilities
  final bool utilitiesView;
  final bool utilitiesAddReading;
  final bool utilitiesApproveReading;

  // Warnings
  final bool warningsView;
  final bool warningsAdd;
  final bool warningsResolve;

  // Staff
  final bool staffView;
  final bool staffAdd;
  final bool staffEdit;
  final bool staffDelete;

  // Notifications
  final bool notificationsSend;

  // Dashboard & Reports
  final bool dashboardView;
  final bool reportsView;

  const Permissions({
    this.propertiesView = false,
    this.propertiesAdd = false,
    this.propertiesEdit = false,
    this.propertiesDelete = false,
    this.tenantsView = false,
    this.tenantsAdd = false,
    this.tenantsEdit = false,
    this.tenantsCheckout = false,
    this.paymentsView = false,
    this.paymentsMark = false,
    this.paymentsApproveProof = false,
    this.paymentsExport = false,
    this.complaintsView = false,
    this.complaintsAssign = false,
    this.complaintsUpdate = false,
    this.complaintsClose = false,
    this.maintenanceView = false,
    this.maintenanceAdd = false,
    this.maintenanceUpdate = false,
    this.maintenanceComplete = false,
    this.utilitiesView = false,
    this.utilitiesAddReading = false,
    this.utilitiesApproveReading = false,
    this.warningsView = false,
    this.warningsAdd = false,
    this.warningsResolve = false,
    this.staffView = false,
    this.staffAdd = false,
    this.staffEdit = false,
    this.staffDelete = false,
    this.notificationsSend = false,
    this.dashboardView = false,
    this.reportsView = false,
  });

  factory Permissions.adminPermissions() {
    return const Permissions(
      propertiesView: true,
      propertiesAdd: true,
      propertiesEdit: true,
      propertiesDelete: true,
      tenantsView: true,
      tenantsAdd: true,
      tenantsEdit: true,
      tenantsCheckout: true,
      paymentsView: true,
      paymentsMark: true,
      paymentsApproveProof: true,
      paymentsExport: true,
      complaintsView: true,
      complaintsAssign: true,
      complaintsUpdate: true,
      complaintsClose: true,
      maintenanceView: true,
      maintenanceAdd: true,
      maintenanceUpdate: true,
      maintenanceComplete: true,
      utilitiesView: true,
      utilitiesAddReading: true,
      utilitiesApproveReading: true,
      warningsView: true,
      warningsAdd: true,
      warningsResolve: true,
      staffView: true,
      staffAdd: true,
      staffEdit: true,
      staffDelete: true,
      notificationsSend: true,
      dashboardView: true,
      reportsView: true,
    );
  }

  factory Permissions.empty() {
    return const Permissions();
  }

  factory Permissions.fromJson(Map<String, dynamic> json) {
    return Permissions(
      propertiesView: json['properties_view'] as bool? ?? false,
      propertiesAdd: json['properties_add'] as bool? ?? false,
      propertiesEdit: json['properties_edit'] as bool? ?? false,
      propertiesDelete: json['properties_delete'] as bool? ?? false,
      tenantsView: json['tenants_view'] as bool? ?? false,
      tenantsAdd: json['tenants_add'] as bool? ?? false,
      tenantsEdit: json['tenants_edit'] as bool? ?? false,
      tenantsCheckout: json['tenants_checkout'] as bool? ?? false,
      paymentsView: json['payments_view'] as bool? ?? false,
      paymentsMark: json['payments_mark'] as bool? ?? false,
      paymentsApproveProof: json['payments_approve_proof'] as bool? ?? false,
      paymentsExport: json['payments_export'] as bool? ?? false,
      complaintsView: json['complaints_view'] as bool? ?? false,
      complaintsAssign: json['complaints_assign'] as bool? ?? false,
      complaintsUpdate: json['complaints_update'] as bool? ?? false,
      complaintsClose: json['complaints_close'] as bool? ?? false,
      maintenanceView: json['maintenance_view'] as bool? ?? false,
      maintenanceAdd: json['maintenance_add'] as bool? ?? false,
      maintenanceUpdate: json['maintenance_update'] as bool? ?? false,
      maintenanceComplete: json['maintenance_complete'] as bool? ?? false,
      utilitiesView: json['utilities_view'] as bool? ?? false,
      utilitiesAddReading: json['utilities_add_reading'] as bool? ?? false,
      utilitiesApproveReading:
          json['utilities_approve_reading'] as bool? ?? false,
      warningsView: json['warnings_view'] as bool? ?? false,
      warningsAdd: json['warnings_add'] as bool? ?? false,
      warningsResolve: json['warnings_resolve'] as bool? ?? false,
      staffView: json['staff_view'] as bool? ?? false,
      staffAdd: json['staff_add'] as bool? ?? false,
      staffEdit: json['staff_edit'] as bool? ?? false,
      staffDelete: json['staff_delete'] as bool? ?? false,
      notificationsSend: json['notifications_send'] as bool? ?? false,
      dashboardView: json['dashboard_view'] as bool? ?? false,
      reportsView: json['reports_view'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'properties_view': propertiesView,
      'properties_add': propertiesAdd,
      'properties_edit': propertiesEdit,
      'properties_delete': propertiesDelete,
      'tenants_view': tenantsView,
      'tenants_add': tenantsAdd,
      'tenants_edit': tenantsEdit,
      'tenants_checkout': tenantsCheckout,
      'payments_view': paymentsView,
      'payments_mark': paymentsMark,
      'payments_approve_proof': paymentsApproveProof,
      'payments_export': paymentsExport,
      'complaints_view': complaintsView,
      'complaints_assign': complaintsAssign,
      'complaints_update': complaintsUpdate,
      'complaints_close': complaintsClose,
      'maintenance_view': maintenanceView,
      'maintenance_add': maintenanceAdd,
      'maintenance_update': maintenanceUpdate,
      'maintenance_complete': maintenanceComplete,
      'utilities_view': utilitiesView,
      'utilities_add_reading': utilitiesAddReading,
      'utilities_approve_reading': utilitiesApproveReading,
      'warnings_view': warningsView,
      'warnings_add': warningsAdd,
      'warnings_resolve': warningsResolve,
      'staff_view': staffView,
      'staff_add': staffAdd,
      'staff_edit': staffEdit,
      'staff_delete': staffDelete,
      'notifications_send': notificationsSend,
      'dashboard_view': dashboardView,
      'reports_view': reportsView,
    };
  }

  // Check if user has any permission in a module
  bool get hasAnyPropertyPermission =>
      propertiesView || propertiesAdd || propertiesEdit || propertiesDelete;

  bool get hasAnyTenantPermission =>
      tenantsView || tenantsAdd || tenantsEdit || tenantsCheckout;

  bool get hasAnyPaymentPermission =>
      paymentsView || paymentsMark || paymentsApproveProof || paymentsExport;

  bool get hasAnyComplaintPermission =>
      complaintsView || complaintsAssign || complaintsUpdate || complaintsClose;

  bool get hasAnyMaintenancePermission =>
      maintenanceView ||
      maintenanceAdd ||
      maintenanceUpdate ||
      maintenanceComplete;

  bool get hasAnyUtilityPermission =>
      utilitiesView || utilitiesAddReading || utilitiesApproveReading;

  bool get hasAnyWarningPermission =>
      warningsView || warningsAdd || warningsResolve;

  bool get hasAnyStaffPermission =>
      staffView || staffAdd || staffEdit || staffDelete;
}
