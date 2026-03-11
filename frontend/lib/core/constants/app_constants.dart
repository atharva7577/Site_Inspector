class AppConstants {
  AppConstants._();
  
  // API
  // Use 10.0.2.2 for Android emulator to access host machine
  // For Windows desktop, use localhost
  // For iOS simulator, use localhost or your machine's IP
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'http://10.0.2.2:5000/api',
  );
  
  // Storage Keys
  static const String authTokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  
  // Routing
  static const String loginRoute = '/login';
  static const String signupRoute = '/signup';
  static const String homeRoute = '/';
  static const String projectsRoute = '/projects';
  static const String visitLogRoute = '/visit-log';
  static const String profileRoute = '/profile';
}
