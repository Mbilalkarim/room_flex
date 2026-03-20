import 'dart:io';
import 'package:room_flex/configs/networking/api_response.dart';
import 'package:room_flex/configs/networking/network_service.dart';
import 'package:room_flex/configs/resources/const/api_const.dart';
import '../models/payment_model.dart';

class PaymentDataSource {
  final NetworkService networkService;

  PaymentDataSource({required this.networkService});

  Future<ApiResponse<PaginatedEntity<Payment>>> getPayments({
    int page = 1,
    String? status,
    String? type,
    int? tenantId,
  }) async {
    try {
      final queryParams = <String, dynamic>{'page': page};
      if (status != null && status != 'All') {
        queryParams['status'] = status.toLowerCase();
      }
      if (type != null) queryParams['type'] = type;
      if (tenantId != null) queryParams['tenant_id'] = tenantId;

      final response = await networkService.get<PaginatedEntity<Payment>>(
        ApiConfig.payments,
        queryParameters: queryParams,
        fromJson: (json) =>
            PaginatedEntity.fromJson(json, (item) => Payment.fromJson(item)),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<Payment>> markAsPaid(Map<String, dynamic> data) async {
    try {
      final response = await networkService.post<Payment>(
        ApiConfig.markPaymentPaid,
        data: data,
        fromJson: (json) => Payment.fromJson(json),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<Payment>> verifyPayment(
    int id,
    String action, {
    String? remarks,
  }) async {
    try {
      final response = await networkService.patch<Payment>(
        ApiConfig.verifyPayment(id.toString()),
        data: {'action': action, 'remarks': remarks},
        fromJson: (json) => Payment.fromJson(json),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<Payment>> uploadPaymentProof(
    int id,
    String filePath,
  ) async {
    try {
      final response = await networkService.upload<Payment>(
        '${ApiConfig.payments}/$id/proof',
        files: {'proof': File(filePath)},
        fromJson: (json) => Payment.fromJson(json),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }
}
