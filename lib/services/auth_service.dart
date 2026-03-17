import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';
import 'api_service.dart';

/// Handles login, logout, and session persistence
class AuthService {
  final Dio _dio = ApiService().client;

  /// Sends credentials to /auth/login and stores session data locally
  Future<UserModel> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'email': email.trim(), 'password': password},
      );

      final body = response.data as Map<String, dynamic>;
      final token = body['token']?.toString() ?? '';
      final userData = body['user'] as Map<String, dynamic>? ?? {};
      final user = UserModel.fromJson(userData);

      // Persist session to local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.tokenKey, token);
      await prefs.setString(AppConstants.roleKey, user.role);
      await prefs.setString(AppConstants.userIdKey, user.id);
      await prefs.setString(AppConstants.userNameKey, user.name);
      await prefs.setString(AppConstants.userEmailKey, user.email);
      if (user.clinicId != null) {
        await prefs.setString(AppConstants.clinicIdKey, user.clinicId!);
      }

      return user;
    } on DioException catch (e) {
      throw ApiService.handleError(e);
    }
  }

  /// Clears session data only — intentionally keeps the doctor cache
  /// so patients can still see doctors after admin logs out on the same device.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.roleKey);
    await prefs.remove(AppConstants.userIdKey);
    await prefs.remove(AppConstants.userNameKey);
    await prefs.remove(AppConstants.userEmailKey);
    await prefs.remove(AppConstants.clinicIdKey);
  }

  /// Tries to restore a saved session. Returns null if not found.
  Future<UserModel?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);
    if (token == null || token.isEmpty) return null;

    final id = prefs.getString(AppConstants.userIdKey) ?? '';
    final name = prefs.getString(AppConstants.userNameKey) ?? '';
    final email = prefs.getString(AppConstants.userEmailKey) ?? '';
    final role = prefs.getString(AppConstants.roleKey) ?? '';
    final clinicId = prefs.getString(AppConstants.clinicIdKey);

    if (id.isEmpty || role.isEmpty) return null;

    return UserModel(
      id: id,
      name: name,
      email: email,
      role: role,
      clinicId: clinicId,
    );
  }
}

