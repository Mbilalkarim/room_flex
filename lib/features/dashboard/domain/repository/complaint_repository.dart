import 'package:room_flex/configs/networking/api_response.dart';
import '../../data/models/complaint_model.dart';

abstract class ComplaintRepository {
  Future<ApiResponse<PaginatedEntity<Complaint>>> getComplaints({
    int page = 1,
    String? status,
    String? category,
  });

  Future<ApiResponse<Complaint>> resolveComplaint(
    int id,
    Map<String, dynamic> data,
  );

  Future<ApiResponse<Complaint>> fileComplaint(Map<String, dynamic> data);
}
