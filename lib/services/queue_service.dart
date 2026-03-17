import 'package:dio/dio.dart';
import '../models/queue_model.dart';
import 'api_service.dart';

/// Handles queue viewing and status updates (Receptionist)
class QueueService {
  final Dio _dio = ApiService().client;

  /// Fetches queue entries for a specific date (YYYY-MM-DD)
  Future<List<QueueModel>> getQueueByDate(String date) async {
    try {
      final response = await _dio.get('/queue', queryParameters: {'date': date});
      final list = response.data as List<dynamic>? ?? [];
      return list
          .map((item) => QueueModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiService.handleError(e);
    }
  }

  /// Updates the status of a queue entry by ID
  Future<QueueModel> updateQueueStatus(String id, String newStatus) async {
    try {
      final response = await _dio.patch(
        '/queue/$id',
        data: {'status': newStatus},
      );
      return QueueModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiService.handleError(e);
    }
  }
}

