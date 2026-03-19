class ApiConstants {
  static const String defaultBaseUrl = 'http://localhost:8000';

  static String get baseUrl {
    // In production, override via --dart-define=API_BASE_URL=https://...
    const url = String.fromEnvironment('API_BASE_URL');
    return url.isNotEmpty ? url : defaultBaseUrl;
  }

  static const Duration timeout = Duration(seconds: 60);
}
