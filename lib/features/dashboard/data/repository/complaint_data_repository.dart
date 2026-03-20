import 'package:room_flex/configs/networking/api_response.dart';
import '../../data/data_sources/complaint_data_source.dart';
import '../../data/models/complaint_model.dart';
import '../../domain/repository/complaint_repository.dart';

class ComplaintDataRepository implements ComplaintRepository {
  final ComplaintDataSource dataSource;

  ComplaintDataRepository({required this.dataSource});

  @override
  Future<ApiResponse<PaginatedEntity<Complaint>>> getComplaints({
    int page = 1,
    String? status,
    String? category,
  }) =>
      dataSource.getComplaints(page: page, status: status, category: category);

  @override
  Future<ApiResponse<Complaint>> resolveComplaint(
    int id,
    Map<String, dynamic> data,
  ) => dataSource.resolveComplaint(id, data);

  @override
  Future<ApiResponse<Complaint>> fileComplaint(Map<String, dynamic> data) =>
      dataSource.fileComplaint(data);
}
