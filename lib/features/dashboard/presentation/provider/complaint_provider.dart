import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:room_flex/configs/networking/api_response.dart';
import '../../data/models/complaint_model.dart';
import '../../domain/repository/complaint_repository.dart';

class ComplaintProvider extends ChangeNotifier {
  final ComplaintRepository? repository;

  ComplaintProvider({this.repository});

  List<Complaint> _complaints = [];
  List<Complaint> get complaints => _complaints;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get errorMessage => _error; // Renamed from error to match UI
  String? get error => _error; // Keep for backward compatibility

  bool _hasMore = true;
  bool get hasMore => _hasMore;

  Future<void> fetchComplaints({bool refresh = false, String? status}) async {
    if (refresh) {
      _hasMore = true;
      _complaints = [];
    }

    if (!_hasMore || _isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // OVERRIDE FOR DUMMY DATA AS REQUESTED BY USER
      _complaints = [
        Complaint(
          id: 201,
          title: 'Leaking Tap in Kitchen',
          description: 'The kitchen tap is leaking since yesterday.',
          category: 'plumbing',
          status: 'pending',
          imageUrls: [],
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          tenantName: 'John Doe',
          propertyName: 'Sunset Apartments',
        ),
        Complaint(
          id: 202,
          title: 'AC not cooling',
          description: 'The AC in the living room is blowing warm air.',
          category: 'electrical',
          status: 'resolved',
          imageUrls: [],
          resolvedAt: DateTime.now().subtract(const Duration(hours: 5)),
          createdAt: DateTime.now().subtract(const Duration(days: 6)),
          tenantName: 'Jane Smith',
          propertyName: 'Green Valley Villa',
          assigneeName: 'Mike (Technician)',
        ),
        Complaint(
          id: 203,
          title: 'Wifi working slow',
          description: 'Getting very low speeds in room 102.',
          category: 'internet',
          status: 'in_progress',
          imageUrls: [],
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          tenantName: 'admin',
          propertyName: 'Sunset Apartments',
        ),
        Complaint(
          id: 204,
          title: 'Broken window latch',
          description: 'The latch in the master bedroom is broken.',
          category: 'carpentry',
          status: 'pending',
          imageUrls: [],
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
          tenantName: 'Alice Johnson',
          propertyName: 'Oceanview Heights',
        ),
      ];
      _hasMore = false;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<Complaint>> resolveComplaint(
    int id,
    String remarks,
    String status,
  ) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await repository!.resolveComplaint(id, {
        'admin_remarks': remarks,
        'status': status,
      });

      if (response.status == Status.success) {
        // Update local list
        final index = _complaints.indexWhere((c) => c.id == id);
        if (index != -1 && response.data != null) {
          _complaints[index] = response.data!;
        }
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> fileComplaint({
    required String title,
    required String category,
    required String description,
    required List<File> images,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final Map<String, dynamic> data = {
        'title': title,
        'category': category,
        'description': description,
      };

      if (images.isNotEmpty) {
        data['images[]'] = await Future.wait(
          images.map((file) => MultipartFile.fromFile(file.path)).toList(),
        );
      }

      final response = await repository!.fileComplaint(data);

      if (response.status == Status.success) {
        if (response.data != null) {
          _complaints.insert(0, response.data!);
        }
        return true;
      } else {
        _error = response.message ?? "Failed to file complaint";
        return false;
      }
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
