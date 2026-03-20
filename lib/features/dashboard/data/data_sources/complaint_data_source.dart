import 'package:dio/dio.dart';
import 'package:room_flex/configs/networking/api_response.dart';
import 'package:room_flex/configs/networking/network_service.dart';
import 'package:room_flex/configs/resources/const/api_const.dart';
import '../models/complaint_model.dart';

class ComplaintDataSource {
  final NetworkService networkService;

  ComplaintDataSource({required this.networkService});

  Future<ApiResponse<PaginatedEntity<Complaint>>> getComplaints({
    int page = 1,
    String? status,
    String? category,
  }) async {
    final response = await networkService.get(
      ApiConfig.complaints,
      queryParameters: {
        'page': page,
        if (status != null) 'status': status,
        if (category != null) 'category': category,
      },
    );

    return ApiResponse(
      status: response.status,
      message: response.message,
      data: response.data != null
          ? PaginatedEntity.fromJson(
              response.data,
              (json) => Complaint.fromJson(json),
            )
          : null,
    );
  }

  Future<ApiResponse<Complaint>> resolveComplaint(
    int id,
    Map<String, dynamic> data,
  ) async {
    final response = await networkService.patch(
      ApiConfig.updateComplaintStatus(id.toString()),
      data: data,
    );

    return ApiResponse(
      status: response.status,
      message: response.message,
      data: response.data != null
          ? Complaint.fromJson(response.data['data'] ?? response.data)
          : null,
    );
  }

  Future<ApiResponse<Complaint>> fileComplaint(
    Map<String, dynamic> data,
  ) async {
    final response = await networkService.post(
      ApiConfig.complaints,
      data: FormData.fromMap(data),
    );

    return ApiResponse(
      status: response.status,
      message: response.message,
      data: response.data != null
          ? Complaint.fromJson(response.data['data'] ?? response.data)
          : null,
    );
  }
}
