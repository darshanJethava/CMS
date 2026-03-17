import 'package:dio/dio.dart';
import '../models/clinic_model.dart';
import '../models/user_model.dart';
import './doctor_storage_service.dart';
import 'api_service.dart';

/// Handles admin-only API operations
class AdminService {
  final Dio _dio = ApiService().client;

  /// Retrieves clinic/organization details
  Future<ClinicModel> getClinicInfo() async {
    try {
      final response = await _dio.get('/admin/clinic');
      return ClinicModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiService.handleError(e);
    }
  }

  /// Lists all users in the system
  Future<List<UserModel>> listUsers() async {
    try {
      final response = await _dio.get('/admin/users');
      final list = response.data as List<dynamic>? ?? [];
      return list
          .map((item) => UserModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiService.handleError(e);
    }
  }

  /// Creates a new user.
  /// We keep role validation here so UI mistakes do not break API calls.
  Future<UserModel> createUser({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String? phone,
  }) async {
    if (!UserRoleX.creatableRoles.contains(role)) {
      throw Exception('Only patient, doctor, or receptionist accounts can be created.');
    }

    final payload = <String, dynamic>{
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
      // Send exact lowercase enum value expected by backend
      'role': role.apiValue,
      if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
    };

    try {
      final response = await _dio.post('/admin/users', data: payload);
      final createdUser = UserModel.fromJson(response.data as Map<String, dynamic>);
      
      // If doctor was created, cache locally so patients can select without API access.
      if (role == UserRole.doctor) {
        await DoctorStorageService().addDoctor(createdUser.id, createdUser.name);
      }
      
      return createdUser;
    } on DioException catch (e) {
      throw ApiService.handleError(e);
    }
  }
}

