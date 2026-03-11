import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/api_client.dart';
import '../data/project_repository.dart';

// Repository Provider
final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ProjectRepository(apiClient);
});

// Project List State
class ProjectListState {
  final List<Map<String, dynamic>> projects;
  final bool isLoading;
  final String? error;

  ProjectListState({
    this.projects = const [],
    this.isLoading = false,
    this.error,
  });

  ProjectListState copyWith({
    List<Map<String, dynamic>>? projects,
    bool? isLoading,
    String? error,
  }) {
    return ProjectListState(
      projects: projects ?? this.projects,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Project List Notifier
class ProjectListNotifier extends StateNotifier<ProjectListState> {
  final ProjectRepository _repository;

  ProjectListNotifier(this._repository) : super(ProjectListState()) {
    loadProjects();
  }

  Future<void> loadProjects() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final projects = await _repository.getAllProjects();
      state = state.copyWith(projects: projects, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<bool> createProject({
    required String name,
    required String address,
    String? imageUrl,
  }) async {
    try {
      await _repository.createProject(
        name: name,
        address: address,
        imageUrl: imageUrl,
      );
      await loadProjects(); // Reload the list
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> deleteProject(String id) async {
    try {
      await _repository.deleteProject(id);
      await loadProjects(); // Reload the list
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }
}

// Project List Provider
final projectListProvider =
    StateNotifierProvider<ProjectListNotifier, ProjectListState>((ref) {
  final repository = ref.watch(projectRepositoryProvider);
  return ProjectListNotifier(repository);
});
