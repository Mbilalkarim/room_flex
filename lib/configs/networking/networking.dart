import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio_http_formatter/dio_http_formatter.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:room_flex/configs/resources/const/extensions.dart';
import '../../features/auth/presentation/view/sign_in_screen.dart';
import '../resources/app_context.dart';
import '../resources/const/shared_pref_keys.dart';
import '../resources/resources.dart';
import '../utils/aap_utils.dart';
import '../utils/shared_prefs.dart';
import 'internet_connection.dart';

class NetworkHelper {
  final String url;

  NetworkHelper({required this.url});

  InternetConnection internetConnection = InternetConnection();
  final GoRouter _router = GoRouter.of(appContext());

  Future<void> _handleUnauthorizedResponse() async {
    try {
      await SharedPrefs.clear();
      SharedPrefs.setBool(SharedPreferencesKey.hasCompletedOnboarding, true);
      _router.go(SignInScreen.route);
      Utils.showSnackBar(message: appContext().strings.sessionExpiredError.L());
    } catch (e) {
      if (kDebugMode) {
        // debug("Error clearing SharedPreferences: $e");
      }
    }
  }

  Future<Dio> _initDio({
    bool addAuthHeader = true,
    bool showLogs = true,
  }) async {
    String? token;
    if (addAuthHeader) {
      // token = '123';
      token = SharedPrefs.getString(SharedPreferencesKey.accessToken);
      // print(token);
    }

    BaseOptions options = BaseOptions(
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      connectTimeout: const Duration(minutes: 60),
      receiveTimeout: const Duration(minutes: 60),
    );

    if (addAuthHeader) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    Dio dio = Dio(options);

    // Add the HttpFormatter interceptor, ensuring only one filter is set
    if (kDebugMode && showLogs) {
      dio.interceptors.add(
        HttpFormatter(
          loggingFilter: (request, response, error) {
            // Log everything or customize the filter logic
            return true;
          },
        ),
      );
    }
    return dio;
  }

  dynamic _checkTimeOutError(
    DioException error, {
    bool isAuthCall = true,
  }) async {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      Response<dynamic> response = Response<dynamic>(
        requestOptions: RequestOptions(path: ''),
        statusCode: 11,
      );
      return response;
    } else if (error.type == DioExceptionType.unknown) {
      if (error.response?.data == null) {
        Response<dynamic> response = Response<dynamic>(
          requestOptions: RequestOptions(path: ''),
          statusCode: 12029,
        );
        return response;
      } else {
        Response<dynamic> response = Response<dynamic>(
          requestOptions: RequestOptions(path: ''),
          statusCode: 11,
        );
        return response;
      }
    } else if (error.type == DioExceptionType.badResponse) {
      if (error.response?.statusCode == 401 && isAuthCall) {
        // Handle unauthorized response
        await _handleUnauthorizedResponse();
      } else if (error.response?.statusCode == 404) {
        if (error.response?.data is String) {
          dynamic errorMessage = jsonDecode(error.response?.data);
          if (errorMessage['message'] == "User Not Found!") {}
        } else {
          if (error.response?.data['message'] == "User Not Found!") {}
        }
      }
      // ✅ Added check for 500–599 errors
      else if (error.response?.statusCode != null &&
          error.response!.statusCode! >= 500 &&
          error.response!.statusCode! <= 599) {
        Utils.showSnackBar(
          message:
              "Un problème est survenu avec votre demande. Veuillez réessayer ultérieurement.",
        );
        // English: "A problem occurred with the server. Please try again later."
      }

      return error.response;
    } else {
      Response<dynamic> response = Response<dynamic>(
        requestOptions: RequestOptions(path: ''),
        statusCode: 500,
      );
      return response;
    }
  }

  Future<dynamic> postData({
    bool wantQuery = true,
    FormData? formData,
    var rawData,
    Map<String, dynamic>? queryParameters,
    bool addAuthHeader = true,
    bool showLogs = true,
  }) async {
    if (await internetConnection.checkInternetConnection()) {
      try {
        Dio dio = await _initDio(
          addAuthHeader: addAuthHeader,
          showLogs: showLogs,
        );

        Response response;
        response = await dio.post(
          url.toString(),
          data: formData ?? rawData,
          queryParameters: wantQuery ? queryParameters : null,
        );

        return response;
      } on DioException catch (error, stacktrace) {
        if (kDebugMode) {
          print("Exception occured: $error stackTrace: $stacktrace");
        }

        return _checkTimeOutError(error, isAuthCall: addAuthHeader);
      } on SocketException catch (e) {
        if (kDebugMode) {
          print(e);
        }

        Response<dynamic> response = Response<dynamic>(
          requestOptions: RequestOptions(path: ''),
          statusCode: 12029,
        );
        return response;
      } catch (e) {
        if (kDebugMode) {
          print(e);
        }
        Response<dynamic> response = Response<dynamic>(
          requestOptions: RequestOptions(path: ''),
          statusCode: 3,
        );
        return response;
      } finally {
        internetConnection.checkInternetConnection();
      }
    } else {
      Response<dynamic> response = Response<dynamic>(
        data: {'message': 'Veuillez vérifier votre connexion Internet.'},
        requestOptions: RequestOptions(path: ''),
        statusCode: 12029,
      ); //its internet gone status code
      return response;
    }
  }

  Future<dynamic> uploadFiles({
    required FormData formData, // Changed from List<File> to FormData
    String fieldName = "file", // default but configurable
    Map<String, dynamic>? extraFields, // extra form fields
    bool addAuthHeader = true,
    bool showLogs = true,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    if (await internetConnection.checkInternetConnection()) {
      try {
        Dio dio = await _initDio(
          addAuthHeader: addAuthHeader,
          showLogs: showLogs,
        );

        // Add type and extraFields to formData if provided
        final formDataMap = {if (extraFields != null) ...extraFields};

        // Merge extra fields into existing formData
        formData.fields.addAll(
          formDataMap.entries.map((e) => MapEntry(e.key, e.value.toString())),
        );

        Response response = await dio.post(
          url.toString(),
          data: formData,
          onSendProgress: onSendProgress,
        );

        if (kDebugMode) {
          print("Response: ${response.statusCode}, ${response.data}");
        }
        return response;
      } catch (error, stacktrace) {
        if (kDebugMode) {
          print("Upload failed: $error, stack: $stacktrace");
        }
        if (error is DioException)
          return _checkTimeOutError(error, isAuthCall: addAuthHeader);
        return Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 500,
        );
      }
    } else {
      return Response(
        data: {'message': 'Veuillez vérifier votre connexion Internet.'},
        requestOptions: RequestOptions(path: ''),
        statusCode: 12029,
      );
    }
  }

  Future<dynamic> downloadFile({
    required String url, // Added explicit url parameter
    required String savePath,
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? extraHeaders,
    bool addAuthHeader = true,
    bool showLogs = true,
    void Function(int received, int total)? onReceiveProgress,
  }) async {
    if (await internetConnection.checkInternetConnection()) {
      try {
        Dio dio = await _initDio(
          addAuthHeader: addAuthHeader,
          showLogs: showLogs,
        );

        // Merge any extra headers
        if (extraHeaders != null) {
          dio.options.headers.addAll(extraHeaders);
        }

        Response response = await dio.download(
          url,
          savePath,
          queryParameters: queryParams,
          onReceiveProgress: onReceiveProgress,
        );

        return {'file': File(savePath), 'response': response};
      } catch (error, stacktrace) {
        if (kDebugMode && showLogs) {
          print("Download failed: $error, stack: $stacktrace");
        }

        if (error is DioException) {
          return _checkTimeOutError(error, isAuthCall: addAuthHeader);
        }

        return {
          'file': null,
          'response': Response(
            requestOptions: RequestOptions(path: url),
            statusCode: 500,
            data: {'message': 'Download failed: $error'},
          ),
        };
      }
    } else {
      if (kDebugMode && showLogs) {
        print("No internet connection for download");
      }

      return {
        'file': null,
        'response': Response(
          requestOptions: RequestOptions(path: url),
          statusCode: 12029,
          data: {'message': 'Veuillez vérifier votre connexion Internet.'},
        ),
      };
    }
  }

  Future<dynamic> getData({
    Map<String, dynamic>? queryParameters,
    bool addAuthHeader = true,
    bool showLogs = true,
  }) async {
    if (await internetConnection.checkInternetConnection()) {
      try {
        Response response;
        Dio dio = await _initDio(
          addAuthHeader: addAuthHeader,
          showLogs: showLogs,
        );
        response = await dio.get(
          url.toString(),
          queryParameters: queryParameters,
        );
        return response;
      } on DioException catch (error, stacktrace) {
        if (kDebugMode) {
          print("Exception occured: $error stackTrace: $stacktrace");
        }
        return _checkTimeOutError(error, isAuthCall: addAuthHeader);
      } on SocketException catch (_) {
        Response<dynamic> response = Response<dynamic>(
          requestOptions: RequestOptions(path: ''),
          statusCode: 12029,
        );
        return response;
      } catch (e) {
        if (kDebugMode) {
          print('object');
          print(e);
        }
        Response<dynamic> response = Response<dynamic>(
          requestOptions: RequestOptions(path: ''),
          statusCode: 3,
        );
        return response;
      } finally {
        internetConnection.checkInternetConnection();
      }
    } else {
      Response<dynamic> response = Response<dynamic>(
        data: {'message': 'Veuillez vérifier votre connexion Internet.'},
        requestOptions: RequestOptions(path: ''),
        statusCode: 12029,
      );
      return response;
    }
  }

  Future<dynamic> putData({
    dynamic rawData,
    FormData? formData,
    Map<String, dynamic>? queryParams,
    bool addAuthHeader = true,
    bool showLogs = true,
  }) async {
    if (kDebugMode) {
      print(formData?.fields);
    }
    if (await internetConnection.checkInternetConnection()) {
      try {
        Response response;
        Dio dio = await _initDio(
          addAuthHeader: addAuthHeader,
          showLogs: showLogs,
        );
        response = await dio.put(
          url.toString(),
          data: formData ?? rawData,
          queryParameters: queryParams,
        );

        return response;
      } on DioException catch (error, stacktrace) {
        if (kDebugMode) {
          print(
            "-----------Exception occured-------------: $error stackTrace: $stacktrace",
          );
        }
        return _checkTimeOutError(error, isAuthCall: addAuthHeader);
      } on SocketException catch (_) {
        Response<dynamic> response = Response<dynamic>(
          requestOptions: RequestOptions(path: ''),
          statusCode: 12029,
        );
        return response;
      } catch (e) {
        if (kDebugMode) {
          print(e);
        }
        Response<dynamic> response = Response<dynamic>(
          requestOptions: RequestOptions(path: ''),
          statusCode: 3,
        );
        return response;
      } finally {
        internetConnection.checkInternetConnection();
      }
    } else {
      Response<dynamic> response = Response<dynamic>(
        data: {'message': 'Veuillez vérifier votre connexion Internet.'},
        requestOptions: RequestOptions(path: ''),
        statusCode: 12029,
      );
      return response;
    }
  }

  Future<dynamic> patchData({
    dynamic rawData,
    FormData? formData,
    Map<String, dynamic>? queryParams,
    bool addAuthHeader = true,
    bool showLogs = true,
  }) async {
    if (kDebugMode) {
      print(formData?.fields);
    }
    if (await internetConnection.checkInternetConnection()) {
      try {
        Response response;
        Dio dio = await _initDio(
          addAuthHeader: addAuthHeader,
          showLogs: showLogs,
        );
        response = await dio.patch(
          url.toString(),
          data: formData ?? rawData,
          queryParameters: queryParams,
        );

        return response;
      } on DioException catch (error, stacktrace) {
        if (kDebugMode) {
          print(
            "-----------Exception occured-------------: $error stackTrace: $stacktrace",
          );
        }
        return _checkTimeOutError(error, isAuthCall: addAuthHeader);
      } on SocketException catch (_) {
        Response<dynamic> response = Response<dynamic>(
          requestOptions: RequestOptions(path: ''),
          statusCode: 12029,
        );
        return response;
      } catch (e) {
        if (kDebugMode) {
          print(e);
        }
        Response<dynamic> response = Response<dynamic>(
          requestOptions: RequestOptions(path: ''),
          statusCode: 3,
        );
        return response;
      } finally {
        internetConnection.checkInternetConnection();
      }
    } else {
      Response<dynamic> response = Response<dynamic>(
        data: {'message': 'Veuillez vérifier votre connexion Internet.'},
        requestOptions: RequestOptions(path: ''),
        statusCode: 12029,
      );
      return response;
    }
  }

  Future<dynamic> deleteData({
    bool addAuthHeader = true,
    bool showLogs = true,
    var rawData,
  }) async {
    if (await internetConnection.checkInternetConnection()) {
      try {
        Response response;
        Dio dio = await _initDio(
          addAuthHeader: addAuthHeader,
          showLogs: showLogs,
        );
        response = await dio.delete(data: rawData, url.toString());
        return response;
      } on DioException catch (error, stacktrace) {
        if (kDebugMode) {
          print("Exception occured: $error stackTrace: $stacktrace");
        }
        return _checkTimeOutError(error, isAuthCall: addAuthHeader);
      } on SocketException catch (_) {
        Response<dynamic> response = Response<dynamic>(
          requestOptions: RequestOptions(path: ''),
          statusCode: 12029,
        );
        return response;
      } catch (e) {
        if (kDebugMode) {
          print(e);
        }
        Response<dynamic> response = Response<dynamic>(
          requestOptions: RequestOptions(path: ''),
          statusCode: 3,
        );
        return response;
      } finally {
        internetConnection.checkInternetConnection();
      }
    } else {
      Response<dynamic> response = Response<dynamic>(
        data: {'message': 'Veuillez vérifier votre connexion Internet.'},
        requestOptions: RequestOptions(path: ''),
        statusCode: 12029,
      );
      return response;
    }
  }
}
