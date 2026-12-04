import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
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
          final token = await SessionManager.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          // A 401 means the access token ran out or was refused. Renew it
          // quietly and repeat the request; only when renewal is refused
          // does the person go back to the login screen.
          final path = error.requestOptions.path;
          final isAuthCall = path.endsWith(ApiEndpoints.login) || path.endsWith(ApiEndpoints.refresh);
          final alreadyRetried = error.requestOptions.extra['retried'] == true;
          if (error.response?.statusCode != 401 || isAuthCall || alreadyRetried) {
            return handler.next(error);
          }
          final renewed = await _renewOnce();
          if (renewed == _Renewal.renewed) {
            try {
              final retry = error.requestOptions;
              retry.extra['retried'] = true;
              retry.headers['Authorization'] = 'Bearer ${await SessionManager.getAccessToken()}';
              if (retry.data is FormData) retry.data = (retry.data as FormData).clone();
              return handler.resolve(await _dio.fetch(retry));
            } on DioException catch (e) {
              return handler.next(e);
            }
          }
          if (renewed == _Renewal.refused && !_expiring) {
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

  // Several requests can fail at once when the token runs out; they all wait
  // on the same renewal instead of each sending its own.
  static Future<_Renewal>? _renewal;

  Future<_Renewal> _renewOnce() {
    return _renewal ??= _renew().whenComplete(() => _renewal = null);
  }

  Future<_Renewal> _renew() async {
    final refreshToken = await SessionManager.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return _Renewal.refused;
    try {
      // A bare Dio, so this call never runs through the interceptor above.
      final res = await Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl, connectTimeout: const Duration(seconds: 15)))
          .post(ApiEndpoints.refresh, data: {'refreshToken': refreshToken});
      final data = res.data is Map ? res.data['data'] : null;
      if (data is Map && data['accessToken'] is String && data['refreshToken'] is String) {
        await SessionManager.saveTokens(data['accessToken'] as String, data['refreshToken'] as String);
        return _Renewal.renewed;
      }
      return _Renewal.refused;
    } on DioException catch (e) {
      // No signal is not a refusal: keep the session for when it's back.
      final code = e.response?.statusCode;
      return code == 401 || code == 403 ? _Renewal.refused : _Renewal.unreachable;
    }
  }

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

enum _Renewal { renewed, refused, unreachable }
