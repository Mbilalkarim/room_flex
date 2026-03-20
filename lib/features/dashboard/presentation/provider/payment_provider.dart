import 'package:flutter/material.dart';
import 'package:room_flex/configs/networking/api_response.dart';
import '../../data/models/payment_model.dart' as payment_model;
import '../../domain/repository/payment_repository.dart';

class PaymentProvider extends ChangeNotifier {
  final PaymentRepository? repository;

  PaymentProvider({this.repository});

  List<payment_model.Payment> _payments = [];
  List<payment_model.Payment> get payments => _payments;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _hasMore = true;

  Future<void> fetchPayments({
    bool refresh = false,
    String? status,
    String? type,
    int? tenantId,
  }) async {
    if (refresh) {
      _payments = [];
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
      _payments = [
        payment_model.Payment(
          id: 101,
          amount: 1500.0,
          status: 'approved',
          type: 'rent',
          dueDate: DateTime.now().subtract(const Duration(days: 5)),
          paymentDate: DateTime.now().subtract(const Duration(days: 4)),
          transactionId: 'TXN123456',
          isOverdue: false,
          tenantName: 'John Doe',
          propertyName: 'Sunset Apartments',
          propertyId: 'prop-1',
          createdAt: DateTime.now().subtract(const Duration(days: 4)),
        ),
        payment_model.Payment(
          id: 102,
          amount: 2500.0,
          status: 'pending',
          type: 'rent',
          dueDate: DateTime.now().subtract(const Duration(days: 10)),
          isOverdue: true,
          tenantName: 'Jane Smith',
          propertyName: 'Green Valley Villa',
          propertyId: 'prop-2',
          createdAt: DateTime.now().subtract(const Duration(days: 10)),
        ),
        payment_model.Payment(
          id: 103,
          amount: 1200.0,
          status: 'pending',
          type: 'rent',
          dueDate: DateTime.now().add(const Duration(days: 5)),
          isOverdue: false,
          tenantName: 'admin',
          propertyName: 'Sunset Apartments',
          propertyId: 'prop-1',
          createdAt: DateTime.now(),
        ),
        payment_model.Payment(
          id: 104,
          amount: 3000.0,
          status: 'approved',
          type: 'rent',
          dueDate: DateTime.now().subtract(const Duration(days: 20)),
          paymentDate: DateTime.now().subtract(const Duration(days: 19)),
          transactionId: 'TXN789012',
          isOverdue: false,
          tenantName: 'Alice Johnson',
          propertyName: 'Oceanview Heights',
          propertyId: 'prop-3',
          createdAt: DateTime.now().subtract(const Duration(days: 20)),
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

  Future<ApiResponse<payment_model.Payment>> markAsPaid(
    Map<String, dynamic> data,
  ) async {
    if (repository == null) {
      return ApiResponse(
        status: Status.error,
        message: "Repository not initialized",
      );
    }

    _isLoading = true;
    notifyListeners();

    try {
      final response = await repository!.markAsPaid(data);
      if (response.status == Status.success && response.data != null) {
        _payments.insert(0, response.data!);
        notifyListeners();
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<payment_model.Payment>> verifyPayment(
    int id,
    String action, {
    String? remarks,
  }) async {
    if (repository == null) {
      return ApiResponse(
        status: Status.error,
        message: "Repository not initialized",
      );
    }

    _isLoading = true;
    notifyListeners();

    try {
      final response = await repository!.verifyPayment(
        id,
        action,
        remarks: remarks,
      );
      if (response.status == Status.success && response.data != null) {
        final index = _payments.indexWhere((p) => p.id == id);
        if (index != -1) {
          _payments[index] = response.data!;
          notifyListeners();
        }
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<payment_model.Payment>> uploadPaymentProof(
    int id,
    String filePath,
  ) async {
    if (repository == null) {
      return ApiResponse(
        status: Status.error,
        message: "Repository not initialized",
      );
    }

    _isLoading = true;
    notifyListeners();

    try {
      final response = await repository!.uploadPaymentProof(id, filePath);
      if (response.status == Status.success && response.data != null) {
        final index = _payments.indexWhere((p) => p.id == id);
        if (index != -1) {
          _payments[index] = response.data!;
          notifyListeners();
        }
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
