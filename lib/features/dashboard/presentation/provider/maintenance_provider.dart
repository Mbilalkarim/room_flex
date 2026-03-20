import 'package:flutter/material.dart';
import 'package:room_flex/configs/networking/api_response.dart';
import '../../data/models/maintenance_model.dart';
import '../../domain/repository/maintenance_repository.dart';

class MaintenanceProvider extends ChangeNotifier {
  final MaintenanceRepository? repository;

  MaintenanceProvider({this.repository});

  List<MaintenanceRequest> _requests = [];
  List<MaintenanceRequest> get requests => _requests;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchRequests({bool refresh = false, String? status}) async {
    if (repository == null) return;

    if (refresh) {
      _requests = [];
      notifyListeners();
    }

    _isLoading = true;
    notifyListeners();

    try {
      final response = await repository!.getMaintenanceRequests(status: status);
      if (response.status == Status.success) {
        _requests = response.data ?? [];
      }
    } catch (e) {
      debugPrint("Error fetching maintenance: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<MaintenanceRequest>> scheduleRequest(
    Map<String, dynamic> data,
  ) async {
    if (repository == null)
      return ApiResponse(status: Status.error, message: "No repo");
    _isLoading = true;
    notifyListeners();
    try {
      final response = await repository!.scheduleMaintenance(data);
      if (response.status == Status.success && response.data != null) {
        _requests.insert(0, response.data!);
        notifyListeners();
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<MaintenanceRequest>> updateRequest(
    String id,
    Map<String, dynamic> data,
  ) async {
    if (repository == null)
      return ApiResponse(status: Status.error, message: "No repo");
    _isLoading = true;
    notifyListeners();
    try {
      final response = await repository!.updateMaintenance(id, data);
      if (response.status == Status.success && response.data != null) {
        final index = _requests.indexWhere((r) => r.id == id);
        if (index != -1) {
          _requests[index] = response.data!;
          notifyListeners();
        }
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<void>> deleteRequest(String id) async {
    if (repository == null)
      return ApiResponse(status: Status.error, message: "No repo");
    _isLoading = true;
    notifyListeners();
    try {
      final response = await repository!.deleteMaintenance(id);
      if (response.status == Status.success) {
        _requests.removeWhere((r) => r.id == id);
        notifyListeners();
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
