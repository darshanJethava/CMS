import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

/// Base API client using Dio with auth interceptor.
/// All other services extend or use this singleton.
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio _dio;

  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Attach the stored JWT token to every request automatically
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString(AppConstants.tokenKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (DioException error, handler) {
          // Convert Dio error to a readable message
          handler.next(error);
        },
      ),
    );

    // In debug builds, log every request and response — helps catch body/header mismatches
    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,      // prints exact JSON sent
        responseBody: true,     // prints exact server response
        requestHeader: true,    // shows Authorization + Content-Type headers
        responseHeader: false,  // response headers rarely needed
        logPrint: (obj) => debugPrint('[API] $obj'),
      ));
    }
  }

  Dio get client => _dio;

  /// Extracts a user-friendly message from a Dio error
  static String handleError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Connection timed out. Check your network.';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'No internet connection.';
    }
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    String serverMsg = '';
    if (data is Map) {
      // Check common backend error key names in priority order
      serverMsg = data['message']?.toString() ??
          data['error']?.toString() ??
          data['msg']?.toString() ??
          data['detail']?.toString() ??
          data['details']?.toString() ??
          '';
    }
    if (statusCode == 400) return serverMsg.isNotEmpty ? serverMsg : 'Invalid request. Check your input.';
    if (statusCode == 401) return 'Invalid credentials. Please log in again.';
    if (statusCode == 403) return 'You do not have permission for this action.';
    if (statusCode == 404) return 'Resource not found.';
    if (statusCode == 422) return serverMsg.isNotEmpty ? serverMsg : 'Validation error.';
    if (statusCode != null && statusCode >= 500) return 'Server error. Try again later.';
    return serverMsg.isNotEmpty ? serverMsg : 'Something went wrong.';
  }
}

