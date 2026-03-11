import 'package:dio/dio.dart';
import '../../../core/utils/api_client.dart';
import '../models/site_visit_model.dart';

class SiteVisitRepository {
  final ApiClient _apiClient;

  SiteVisitRepository(this._apiClient);

  // -------------------------------------------------------------------------
  // Fetch all site visits for a project
  // -------------------------------------------------------------------------

  Future<List<SiteVisitModel>> getSiteVisitsByProject(
      String projectId) async {
    try {
      final response =
          await _apiClient.get('/sitevisits/project/$projectId');
      final data = response.data as List<dynamic>;
      return data
          .map((json) =>
              SiteVisitModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  // -------------------------------------------------------------------------
  // Create a new site visit
  // -------------------------------------------------------------------------

  Future<SiteVisitModel> createSiteVisit({
    required String projectId,
    required String title,
  }) async {
    try {
      final response = await _apiClient.post(
        '/sitevisits',
        data: {'projectId': projectId, 'title': title},
      );
      return SiteVisitModel.fromJson(
          response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  // -------------------------------------------------------------------------
  // Delete a site visit
  // -------------------------------------------------------------------------

  Future<void> deleteSiteVisit(String id) async {
    try {
      await _apiClient.delete('/sitevisits/$id');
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
