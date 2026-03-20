import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:dio_http_formatter/dio_http_formatter.dart';
import 'network_exception.dart';
import 'api_response.dart';
import 'mock_interceptor.dart';

/// A robust, reusable network service handling API communication.
class NetworkService {
  late final Dio _dio;

  // Configuration
  final String baseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final bool enableLogging;

  /// Callback to get the current access token`
  final Future<String?> Function()? getToken;

  /// Callback when 401 Unauthorized occurs (e.g., logout user)
  final Function()? onUnauthenticated;

  NetworkService({
    required this.baseUrl,
    this.getToken,
    this.onUnauthenticated,
    this.connectTimeout = const Duration(seconds: 30),
    this.receiveTimeout = const Duration(seconds: 30),
    this.enableLogging = kDebugMode,
  }) {
    _initDio();
  }

  void _initDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    // Mock Interceptor (Intercepts all requests and returns dummy data)
    // Comment this line out to use real APIs!
    _dio.interceptors.add(MockInterceptor());

    // Authentication Interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (getToken != null) {
            final token = await getToken!();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401 && onUnauthenticated != null) {
            onUnauthenticated!();
          }
          return handler.next(e);
        },
      ),
    );

    // Logging Interceptor
    if (enableLogging) {
      _dio.interceptors.add(
        HttpFormatter(
          loggingFilter: (request, response, error) {
            return true;
          },
        ),
      );
    }
  }

  /// Generic GET Request
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
    bool requiresAuth = true,
  }) async {
    return _request<T>(
      () => _dio.get(endpoint, queryParameters: queryParameters),
      fromJson: fromJson,
    );
  }

  /// Generic POST Request
  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
    bool requiresAuth = true,
  }) async {
    return _request<T>(
      () => _dio.post(endpoint, data: data, queryParameters: queryParameters),
      fromJson: fromJson,
    );
  }

  /// Raw POST Request (returns direct JSON)
  Future<dynamic> postRaw(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
      );
      return response.data;
    } on DioException catch (e) {
      throw NetworkException.fromDioException(e);
    }
  }

  /// Generic PUT Request
  Future<ApiResponse<T>> put<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    return _request<T>(
      () => _dio.put(endpoint, data: data, queryParameters: queryParameters),
      fromJson: fromJson,
    );
  }

  /// Generic DELETE Request
  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    return _request<T>(
      () => _dio.delete(endpoint, data: data, queryParameters: queryParameters),
      fromJson: fromJson,
    );
  }

  /// Generic PATCH Request
  Future<ApiResponse<T>> patch<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    return _request<T>(
      () => _dio.patch(endpoint, data: data, queryParameters: queryParameters),
      fromJson: fromJson,
    );
  }

  /// File Upload (Multipart)
  /// [files] is a map of keys to File objects
  Future<ApiResponse<T>> upload<T>(
    String endpoint, {
    required Map<String, File> files,
    Map<String, dynamic>? data,
    Function(int sent, int total)? onSendProgress,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final formDataMap = <String, dynamic>{};

      if (data != null) {
        formDataMap.addAll(data);
      }

      for (var entry in files.entries) {
        String fileName = entry.value.path.split('/').last;
        formDataMap[entry.key] = await MultipartFile.fromFile(
          entry.value.path,
          filename: fileName,
        );
      }

      final formData = FormData.fromMap(formDataMap);

      final response = await _dio.post(
        endpoint,
        data: formData,
        onSendProgress: onSendProgress,
      );

      return _parseResponse<T>(response, fromJson);
    } on DioException catch (e) {
      throw NetworkException.fromDioException(e);
    } catch (e) {
      throw NetworkException(message: e.toString());
    }
  }

  /// File Download
  Future<void> download(
    String url,
    String savePath, {
    Function(int received, int total)? onReceiveProgress,
  }) async {
    try {
      await _dio.download(url, savePath, onReceiveProgress: onReceiveProgress);
    } on DioException catch (e) {
      throw NetworkException.fromDioException(e);
    }
  }

  /// Internal request handler with error mapping
  Future<ApiResponse<T>> _request<T>(
    Future<Response> Function() requestFunc, {
    T Function(dynamic)? fromJson,
    int retryCount = 0,
  }) async {
    try {
      final response = await requestFunc();
      return _parseResponse<T>(response, fromJson);
    } on DioException catch (e) {
      // Retry logic (ONLY for safe methods or specific errors)
      if (retryCount > 0 && _shouldRetry(e)) {
        await Future.delayed(const Duration(milliseconds: 1000));
        return _request(
          requestFunc,
          fromJson: fromJson,
          retryCount: retryCount - 1,
        );
      }
      throw NetworkException.fromDioException(e);
    } catch (e) {
      throw NetworkException(message: e.toString());
    }
  }

  bool _shouldRetry(DioException e) {
    return e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.connectionError;
  }

  /// Standardized Response Parsing
  ApiResponse<T> _parseResponse<T>(
    Response response,
    T Function(dynamic)? fromJson,
  ) {
    // Determine status from code
    Status status =
        (response.statusCode != null &&
            response.statusCode! >= 200 &&
            response.statusCode! < 300)
        ? Status.success
        : Status.error;

    final responseBody = response.data;
    String? message;
    T? data;

    if (responseBody is Map<String, dynamic>) {
      message = responseBody['message'] as String?;

      // Handle pagination wrapper
      if (responseBody.containsKey('meta') &&
          responseBody.containsKey('links')) {
        // This is a paginated response.
        // If T is PaginatedEntity, we pass the whole body.
        // Otherwise, we try to extract 'data'.
        if (T.toString().contains('PaginatedEntity')) {
          if (fromJson != null) {
            data = fromJson(responseBody);
          }
        } else if (responseBody.containsKey('data')) {
          // Standard resource
          if (fromJson != null) {
            data = fromJson(responseBody['data']);
          } else {
            data = responseBody['data'] as T?;
          }
        }
      } else if (responseBody.containsKey('data')) {
        // Standard Laravel single resource response: { data: {...} }
        if (fromJson != null) {
          data = fromJson(responseBody['data']);
        } else {
          data = responseBody['data'] as T?;
        }
      } else {
        // Raw response or flat structure
        if (fromJson != null) {
          data = fromJson(responseBody);
        } else {
          data = responseBody as T?;
        }
      }
    } else {
      data = responseBody as T?;
    }

    return ApiResponse<T>(
      status: status,
      data: data,
      message: message ?? response.statusMessage,
    );
  }
}
