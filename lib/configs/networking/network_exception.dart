import 'package:dio/dio.dart';

class NetworkException implements Exception {
  late String message;
  late int? statusCode;

  NetworkException({required this.message, this.statusCode});

  NetworkException.fromDioException(DioException dioError) {
    statusCode = dioError.response?.statusCode;
    switch (dioError.type) {
      case DioExceptionType.cancel:
        message = "Request to API server was cancelled";
        break;
      case DioExceptionType.connectionTimeout:
        message = "Connection timeout with API server";
        break;
      case DioExceptionType.receiveTimeout:
        message = "Receive timeout in connection with API server";
        break;
      case DioExceptionType.sendTimeout:
        message = "Send timeout in connection with API server";
        break;
      case DioExceptionType.badResponse:
        message = _handleBadResponse(
          dioError.response?.statusCode,
          dioError.response?.data,
        );
        break;
      case DioExceptionType.badCertificate:
        message = "Bad certificate";
        break;
      case DioExceptionType.connectionError:
        message = "Connection error";
        break;
      case DioExceptionType.unknown:
        message = "Connection to API server failed due to internet connection";
        break;
    }
  }

  String _handleBadResponse(int? statusCode, dynamic error) {
    switch (statusCode) {
      case 400:
        return error['message'] ?? "Bad request";
      case 401:
        return error['message'] ?? "Unauthorized";
      case 403:
        return error['message'] ?? "Forbidden";
      case 404:
        return error['message'] ?? "Not found";
      case 500:
        return error['message'] ?? "Internal server error";
      case 502:
        return error['message'] ?? "Bad gateway";
      default:
        return "Oops something went wrong";
    }
  }

  @override
  String toString() => message;
}
