import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Session/SessionManager.dart';
import 'api_endpoints.dart';
import 'api_exceptions.dart';

class ApiClient {
  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
        headers: {
          'Content-Type': 'application/json',
          'accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('access_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          // A 401 on anything but login means the saved token is no longer
          // valid: forget it once, and let the app send the person back to
          // the login screen instead of failing on every screen.
          final isLogin = error.requestOptions.path.endsWith(ApiEndpoints.login);
          if (error.response?.statusCode == 401 && !isLogin && !_expiring) {
            _expiring = true;
            await SessionManager.clearSession();
            onSessionExpired?.call();
            _expiring = false;
          }
          handler.next(error);
        },
      ),
    );

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(requestBody: true, responseBody: true, error: true),
      );
    }
  }

  static final ApiClient _instance = ApiClient._internal();

  /// Set once in main(): what to do when the server says the login expired.
  static void Function()? onSessionExpired;
  static bool _expiring = false;

  factory ApiClient() => _instance;

  late final Dio _dio;

  Future<Response> post(String path, {dynamic data}) async {
    try {
      final isMultipart = data is FormData;
      return await _dio.post(
        path,
        data: data,
        options: isMultipart
            ? Options(
                contentType: 'multipart/form-data',
                // Uploads can be slow on weak networks — give more room.
                sendTimeout: const Duration(seconds: 45),
                receiveTimeout: const Duration(seconds: 45),
              )
            : null,
      );
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<Response> get(String path, {Map<String, dynamic>? query}) async {
    try {
      return await _dio.get(path, queryParameters: query);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<Response> put(String path, {dynamic data}) async {
    try {
      final isMultipart = data is FormData;
      return await _dio.put(
        path,
        data: data,
        options: isMultipart
            ? Options(
                contentType: 'multipart/form-data',
                sendTimeout: const Duration(seconds: 45),
                receiveTimeout: const Duration(seconds: 45),
              )
            : null,
      );
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<Response> delete(String path, {dynamic data}) async {
    try {
      return await _dio.delete(path, data: data);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<Response> getBytes(String path) async {
    return _dio.get(
      path,
      options: Options(
        responseType: ResponseType.bytes,
        headers: {'Accept': 'application/pdf'},
      ),
    );
  }

  Future<Response> patch(String path, {dynamic data}) async {
    return _dio.patch(path, data: data);
  }
}
