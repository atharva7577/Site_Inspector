import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/utils/api_client.dart';
import '../data/auth_repository.dart';
import '../data/auth_service.dart';

class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final String? error;
  final User? user;

  const AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.error,
    this.user,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    String? error,
    User? user,
    bool clearError = false,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      user: user ?? this.user,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;
  final AuthService _authService;
  final ApiClient _apiClient;

  AuthNotifier(this._authRepository, this._authService, this._apiClient)
      : super(const AuthState()) {
    _initAuth();
  }

  // Initialize authentication state from storage
  void _initAuth() {
    if (_authService.isLoggedIn()) {
      final token = _authService.getToken();
      final user = _authService.getUser();
      
      if (token != null && user != null) {
        _apiClient.setAuthToken(token);
        state = AuthState(
          isAuthenticated: true,
          user: user,
        );
      }
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    
    try {
      final response = await _authRepository.login(email, password);
      
      // Save auth data
      await _authService.saveAuthData(response.token, response.user);
      
      // Set token in API client
      _apiClient.setAuthToken(response.token);
      
      state = AuthState(
        isAuthenticated: true,
        isLoading: false,
        user: response.user,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> signup({
    required String name,
    required String email,
    required String password,
    String? companyName,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    
    try {
      final response = await _authRepository.signup(
        name: name,
        email: email,
        password: password,
        companyName: companyName,
      );
      
      // Save auth data
      await _authService.saveAuthData(response.token, response.user);
      
      // Set token in API client
      _apiClient.setAuthToken(response.token);
      
      state = AuthState(
        isAuthenticated: true,
        isLoading: false,
        user: response.user,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> logout() async {
    await _authService.clearAuthData();
    _apiClient.removeAuthToken();
    state = const AuthState();
  }
}

// Providers
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});

final authServiceProvider = Provider<AuthService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider).value;
  if (prefs == null) {
    throw Exception('SharedPreferences not initialized');
  }
  return AuthService(prefs);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthRepository(apiClient);
});

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final authService = ref.watch(authServiceProvider);
  final apiClient = ref.watch(apiClientProvider);
  
  return AuthNotifier(authRepository, authService, apiClient);
});

