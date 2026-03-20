import 'package:room_flex/configs/networking/api_response.dart';
import '../../data/data_sources/payment_data_source.dart';
import '../../data/models/payment_model.dart';
import '../../domain/repository/payment_repository.dart';

class PaymentDataRepository implements PaymentRepository {
  final PaymentDataSource dataSource;

  PaymentDataRepository({required this.dataSource});

  @override
  Future<ApiResponse<PaginatedEntity<Payment>>> getPayments({
    int page = 1,
    String? status,
    String? type,
    int? tenantId,
  }) => dataSource.getPayments(
    page: page,
    status: status,
    type: type,
    tenantId: tenantId,
  );

  @override
  Future<ApiResponse<Payment>> markAsPaid(Map<String, dynamic> data) =>
      dataSource.markAsPaid(data);

  @override
  Future<ApiResponse<Payment>> verifyPayment(
    int id,
    String action, {
    String? remarks,
  }) => dataSource.verifyPayment(id, action, remarks: remarks);

  @override
  Future<ApiResponse<Payment>> uploadPaymentProof(int id, String filePath) =>
      dataSource.uploadPaymentProof(id, filePath);
}
