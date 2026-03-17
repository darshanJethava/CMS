import 'package:dio/dio.dart';
import '../models/queue_model.dart';
import '../models/prescription_model.dart';
import '../models/report_model.dart';
import 'api_service.dart';

/// Handles all doctor-specific API calls
class DoctorService {
  final Dio _dio = ApiService().client;

  /// Gets today's patient queue for the logged-in doctor
  Future<List<QueueModel>> getTodayQueue() async {
    try {
      final response = await _dio.get('/doctor/queue');
      final list = response.data as List<dynamic>? ?? [];
      return list
          .map((item) => QueueModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiService.handleError(e);
    }
  }

  /// Adds a prescription for a given appointment
  Future<PrescriptionModel> addPrescription(
      String appointmentId, Map<String, dynamic> payload) async {
    try {
      final response =
          await _dio.post('/prescriptions/$appointmentId', data: payload);
      return PrescriptionModel.fromJson(
          response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiService.handleError(e);
    }
  }

  /// Adds a medical report for a given appointment
  Future<ReportModel> addReport(
      String appointmentId, Map<String, dynamic> payload) async {
    try {
      final response =
          await _dio.post('/reports/$appointmentId', data: payload);
      return ReportModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiService.handleError(e);
    }
  }
}

