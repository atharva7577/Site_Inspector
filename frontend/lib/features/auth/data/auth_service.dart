import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../core/constants/app_constants.dart';
import '../data/auth_repository.dart';

class AuthService {
  final SharedPreferences _prefs;

  AuthService(this._prefs);

  // Save authentication data
  Future<void> saveAuthData(String token, User user) async {
    await _prefs.setString(AppConstants.authTokenKey, token);
    await _prefs.setString(AppConstants.userIdKey, user.id);
    await _prefs.setString('user_data', jsonEncode(user.toJson()));
  }

  // Get stored token
  String? getToken() {
    return _prefs.getString(AppConstants.authTokenKey);
  }

  // Get stored user
  User? getUser() {
    final userData = _prefs.getString('user_data');
    if (userData != null) {
      return User.fromJson(jsonDecode(userData) as Map<String, dynamic>);
    }
    return null;
  }

  // Check if user is logged in
  bool isLoggedIn() {
    return getToken() != null;
  }

  // Clear authentication data
  Future<void> clearAuthData() async {
    await _prefs.remove(AppConstants.authTokenKey);
    await _prefs.remove(AppConstants.userIdKey);
    await _prefs.remove('user_data');
  }
}
