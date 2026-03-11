import 'package:dio/dio.dart';
import '../../../core/utils/api_client.dart';
import '../models/pin_model.dart';

class PinRepository {
  final ApiClient _apiClient;

  PinRepository(this._apiClient);

  // -------------------------------------------------------------------------
  // Create a new pin on a site visit
  // -------------------------------------------------------------------------

  Future<PinModel> createPin({
    required double x,
    required double y,
    double angle = 0,
    required String title,
    required String trade,
    required String observationType,
    String status = 'Open',
    String? assignedTo,
    String? notes,
    required String siteVisitId,
  }) async {
    try {
      final response = await _apiClient.post(
        '/pins',
        data: {
          'x': x,
          'y': y,
          'angle': angle,
          'title': title,
          'trade': trade,
          'observationType': observationType,
          'status': status,
          if (assignedTo != null) 'assignedTo': assignedTo,
          if (notes != null) 'notes': notes,
          'siteVisitId': siteVisitId,
        },
      );
      return PinModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  // -------------------------------------------------------------------------
  // Fetch all pins for a given site visit
  // -------------------------------------------------------------------------

  Future<List<PinModel>> getPinsBySiteVisit(String siteVisitId) async {
    try {
      final response = await _apiClient.get('/pins/sitevisit/$siteVisitId');
      final data = response.data as List<dynamic>;
      return data
          .map((json) => PinModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  // -------------------------------------------------------------------------
  // Update an existing pin
  // -------------------------------------------------------------------------

  Future<PinModel> updatePin(
    String id, {
    double? x,
    double? y,
    double? angle,
    String? title,
    String? trade,
    String? observationType,
    String? status,
    String? assignedTo,
    String? notes,
  }) async {
    try {
      final Map<String, dynamic> data = {
        if (x != null) 'x': x,
        if (y != null) 'y': y,
        if (angle != null) 'angle': angle,
        if (title != null) 'title': title,
        if (trade != null) 'trade': trade,
        if (observationType != null) 'observationType': observationType,
        if (status != null) 'status': status,
        if (assignedTo != null) 'assignedTo': assignedTo,
        if (notes != null) 'notes': notes,
      };

      final response = await _apiClient.put('/pins/$id', data: data);
      return PinModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  // -------------------------------------------------------------------------
  // Delete a pin
  // -------------------------------------------------------------------------

  Future<void> deletePin(String id) async {
    try {
      await _apiClient.delete('/pins/$id');
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  // -------------------------------------------------------------------------
  // Error mapping
  // -------------------------------------------------------------------------

  Exception _mapError(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      final message = data['error'] ?? data['message'];
      if (message != null) return Exception(message.toString());
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return Exception('Connection timed out. Please try again.');
      case DioExceptionType.connectionError:
        return Exception('No network connection.');
      default:
        return Exception('An unexpected error occurred.');
    }
  }
}
