import 'package:flutter/material.dart';
import 'package:room_flex/features/tenant_management/data/models/tenant_management_models.dart';
import 'package:room_flex/features/tenant_management/domain/repository/tenant_management_repository.dart';
import '../../../../configs/networking/api_response.dart';

class TenantProvider extends ChangeNotifier {
  final TenantRepository? repository;

  TenantProvider({this.repository});

  List<Tenant> _tenants = [];
  List<Tenant> get tenants => _tenants;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _hasMore = true;

  Future<void> fetchTenants({
    bool refresh = false,
    String? search,
    String? status,
  }) async {
    if (refresh) {
      _tenants = [];
      _hasMore = true;
      notifyListeners();
    }

    if (!_hasMore && !refresh) return;
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // OVERRIDE FOR DUMMY DATA AS REQUESTED BY USER
      _tenants = [
        Tenant(
          id: 't-1',
          propertyId: 'prop-1',
          propertyName: 'Sunset Apartments',
          roomName: '101',
          name: 'John Doe',
          phone: '+1234567890',
          email: 'john@example.com',
          rentAmount: 1500.0,
          securityDeposit: 1500.0,
          startDate: DateTime.now().subtract(const Duration(days: 60)),
          status: 'Active',
          paymentStatus: 'Paid',
        ),
        Tenant(
          id: 't-2',
          propertyId: 'prop-2',
          propertyName: 'Green Valley Villa',
          roomName: 'Master Bedroom',
          name: 'Jane Smith',
          phone: '+1987654321',
          email: 'jane@example.com',
          rentAmount: 2500.0,
          securityDeposit: 2500.0,
          startDate: DateTime.now().subtract(const Duration(days: 120)),
          status: 'Active',
          paymentStatus: 'Due',
        ),
        Tenant(
          id: 't-3',
          propertyId: 'prop-1',
          propertyName: 'Sunset Apartments',
          roomName: '102',
          name: 'admin',
          phone: '123123123',
          email: 'admin@admin.com',
          rentAmount: 1200.0,
          securityDeposit: 1200.0,
          startDate: DateTime.now().subtract(const Duration(days: 10)),
          status: 'Active',
          paymentStatus: 'Due',
        ),
        Tenant(
          id: 't-4',
          propertyId: 'prop-3',
          propertyName: 'Oceanview Heights',
          roomName: '101',
          name: 'Alice Johnson',
          phone: '+1122334455',
          email: 'alice@example.com',
          rentAmount: 3000.0,
          securityDeposit: 3000.0,
          startDate: DateTime.now().subtract(const Duration(days: 15)),
          status: 'Active',
          paymentStatus: 'Paid',
        ),
      ];
      _hasMore = false;

      if (repository == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<Tenant>> addTenant(Map<String, dynamic> tenantData) async {
    if (repository == null) {
      return ApiResponse(
        status: Status.error,
        message: "Repository not initialized",
      );
    }

    _isLoading = true;
    notifyListeners();

    try {
      final response = await repository!.onboardTenant(tenantData);
      if (response.status == Status.success && response.data != null) {
        _tenants.insert(0, response.data!);
        notifyListeners();
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<Tenant>> checkoutTenant(String id) async {
    if (repository == null) {
      return ApiResponse(status: Status.error, message: "Repo not initialized");
    }

    _isLoading = true;
    notifyListeners();

    try {
      final response = await repository!.checkoutTenant(id);
      if (response.status == Status.success) {
        // Remove locally or update status
        final index = _tenants.indexWhere((t) => t.id == id);
        if (index != -1) {
          // We could remove it if we only show active tenants by default
          _tenants.removeAt(index);
          notifyListeners();
        }
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Placeholder for deposit update if needed later
  Future<void> updateDepositStatus(
    String tenantId,
    String depositId,
    bool isReturned,
  ) async {
    // TODO: Implement API call when backend supports it.
    // For now, local optimistic update logic if we had deep nested state,
    // but since we rely on API, we might skip or just log.
    debugPrint(
      "Update Deposit: $tenantId, $depositId, $isReturned - API Not Implemented",
    );
  }

  void removeTenantLocally(String id) {
    _tenants.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  // Payment Actions for Owner
  Future<ApiResponse<void>> approvePayment(String tenantId) async {
    _isLoading = true;
    notifyListeners();
    try {
      // In a real app, this would be: await repository!.approvePayment(tenantId);
      await Future.delayed(const Duration(seconds: 1)); // Simulate API call
      await fetchTenants(refresh: true);
      return ApiResponse(status: Status.success, message: "Payment approved");
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<void>> rejectPayment(String tenantId) async {
    _isLoading = true;
    notifyListeners();
    try {
      // In a real app, this would be: await repository!.rejectPayment(tenantId);
      await Future.delayed(const Duration(seconds: 1)); // Simulate API call
      await fetchTenants(refresh: true);
      return ApiResponse(status: Status.success, message: "Payment rejected");
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<Tenant>> getTenant(String id) async {
    if (repository == null) {
      return ApiResponse(status: Status.error, message: "Repo not initialized");
    }
    // We don't necessarily need to set global loading for single fetch if UI handles it separate
    // But let's be consistent.
    // Actually, usually we fetch single tenant for details screen.
    // We might not want to clear list.

    try {
      final response = await repository!.getTenant(id);
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<Tenant>> updateTenant(
    String id,
    Map<String, dynamic> data,
  ) async {
    if (repository == null) {
      return ApiResponse(status: Status.error, message: "Repo not initialized");
    }
    _isLoading = true;
    notifyListeners();
    try {
      final response = await repository!.updateTenant(id, data);
      if (response.status == Status.success && response.data != null) {
        final index = _tenants.indexWhere((t) => t.id == id);
        if (index != -1) {
          _tenants[index] = response.data!;
          notifyListeners();
        }
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<void>> deleteTenant(String id) async {
    if (repository == null) {
      return ApiResponse(status: Status.error, message: "Repo not initialized");
    }

    _isLoading = true;
    notifyListeners();
    try {
      final response = await repository!.deleteTenant(id);
      if (response.status == Status.success) {
        removeTenantLocally(id);
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
