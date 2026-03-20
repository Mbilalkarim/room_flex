import 'package:dio/dio.dart';
import 'mock_data.dart';

class MockInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Artificial delay to simulate network latency
    await Future.delayed(const Duration(milliseconds: 600));

    // Bypass real API for Authentication unless it's a demo quick login
    if (options.path.contains('/auth/login')) {
      final data = options.data;
      if (data is Map<String, dynamic>) {
        final email = (data['email'] ?? data['identifier'] ?? '').toString();
        // If it's not a demo login, go to real API
        if (!email.contains('@demo.com')) {
          return handler.next(options);
        }
      } else {
        return handler.next(options);
      }
    } else if (options.path.contains('/auth/logout')) {
      // Always let logout hit the real API to invalidate real sessions.
      return handler.next(options);
    }

    // Get the mock response based on the request path
    final mockResponse = MockData.getMockResponse(
      options.path,
      options.method,
      options.data,
    );

    // Resolve the request with our mock data, preventing the real HTTP call
    handler.resolve(
      Response(
        requestOptions: options,
        data: mockResponse,
        statusCode: 200,
        statusMessage: 'OK',
      ),
    );
  }
}
