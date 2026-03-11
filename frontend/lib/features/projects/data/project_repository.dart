import 'package:dio/dio.dart';
import '../../../core/utils/api_client.dart';

class ProjectRepository {
  final ApiClient _apiClient;

  ProjectRepository(this._apiClient);

  Future<Map<String, dynamic>> createProject({
    required String name,
    required String address,
    String? imageUrl,
  }) async {
    try {
      final response = await _apiClient.post(
        '/projects',
        data: {
          'name': name,
          'address': address,
          if (imageUrl != null && imageUrl.isNotEmpty) 'imageUrl': imageUrl,
        },
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to create project: ${e.message}');
    }
  }

  Future<List<Map<String, dynamic>>> getAllProjects() async {
    try {
      final response = await _apiClient.get('/projects');
      return List<Map<String, dynamic>>.from(response.data);
    } on DioException catch (e) {
      throw Exception('Failed to fetch projects: ${e.message}');
    }
  }

  Future<Map<String, dynamic>> getProjectById(String id) async {
    try {
      final response = await _apiClient.get('/projects/$id');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to fetch project: ${e.message}');
    }
  }

  Future<Map<String, dynamic>> updateProject({
    required String id,
    String? name,
    String? address,
    String? imageUrl,
  }) async {
    try {
      final response = await _apiClient.put(
        '/projects/$id',
        data: {
          if (name != null) 'name': name,
          if (address != null) 'address': address,
          if (imageUrl != null) 'imageUrl': imageUrl,
        },
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to update project: ${e.message}');
    }
  }

  Future<void> deleteProject(String id) async {
    try {
      await _apiClient.delete('/projects/$id');
    } on DioException catch (e) {
      throw Exception('Failed to delete project: ${e.message}');
    }
  }
}
