import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/appointment_model.dart';
import '../utils/constants.dart';
import 'api_service.dart';

/// Handles all appointment-related API interactions
class AppointmentService {
  final Dio _dio = ApiService().client;

  /// Books a new appointment (Patient).
  /// patientId and clinicId are read from the active session and injected here
  /// because the backend validates them in the request body (not just the JWT).
  Future<AppointmentModel> bookAppointment(Map<String, dynamic> payload) async {
    try {
      // Read session values stored at login — backend requires these in the body
      final prefs = await SharedPreferences.getInstance();
      final patientId = prefs.getString(AppConstants.userIdKey) ?? '';
      final clinicId = prefs.getString(AppConstants.clinicIdKey) ?? '';

      // Merge session fields into the payload before sending
      final fullPayload = {
        ...payload,
        'patientId': patientId,
        if (clinicId.isNotEmpty) 'clinicId': clinicId,
      };

      // Log exact JSON to confirm all required fields are present
      debugPrint('[AppointmentService] POST /appointments body: ${jsonEncode(fullPayload)}');

      final response = await _dio.post('/appointments', data: fullPayload);
      return AppointmentModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw Exception(ApiService.handleError(e));
    }
  }

  /// Fetches all appointments for the logged-in patient
  Future<List<AppointmentModel>> getMyAppointments() async {
    try {
      final response = await _dio.get('/appointments/my');
      final list = response.data as List<dynamic>? ?? [];
      return list
          .map((item) =>
              AppointmentModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiService.handleError(e);
    }
  }

  /// Fetches a single appointment by ID
  Future<AppointmentModel> getAppointmentById(String id) async {
    try {
      final response = await _dio.get('/appointments/$id');
      return AppointmentModel.fromJson(
          response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiService.handleError(e);
    }
  }
}


