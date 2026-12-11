import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  late final Dio dio;

  // Base URL configured for Android emulator (10.0.2.2), Windows desktop/web (localhost)
  static String get baseUrl {
    if (kIsWeb) return 'http://127.0.0.1:5000/api/v1';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://127.0.0.1:5000/api/v1';
    }
    return 'http://127.0.0.1:5000/api/v1';
  }

  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 4),
        receiveTimeout: const Duration(seconds: 4),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          debugPrint('🌐 [HTTP Request] ${options.method} ${options.uri}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          debugPrint('✅ [HTTP Response] ${response.statusCode} ${response.requestOptions.uri}');
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          debugPrint('⚠️ [HTTP Error / Fallback] ${e.type} for ${e.requestOptions.uri}');
          return handler.next(e);
        },
      ),
    );
  }
}
