import 'package:room_flex/configs/networking/api_response.dart';
import '../../data/models/payment_model.dart';

abstract class PaymentRepository {
  Future<ApiResponse<PaginatedEntity<Payment>>> getPayments({
    int page = 1,
    String? status,
    String? type,
    int? tenantId,
  });

  Future<ApiResponse<Payment>> markAsPaid(Map<String, dynamic> data);

  Future<ApiResponse<Payment>> verifyPayment(
    int id,
    String action, {
    String? remarks,
  });

  Future<ApiResponse<Payment>> uploadPaymentProof(int id, String filePath);
}
