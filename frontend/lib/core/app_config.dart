import 'dart:io';

class AppConfig {
  static String baseUrl = _baseUrlFromDefine() ?? _defaultBaseUrl();

  static String? _baseUrlFromDefine() {
    const defined = String.fromEnvironment('BASE_URL', defaultValue: '');
    if (defined.trim().isEmpty) return null;
    return defined.trim();
  }

  static String _defaultBaseUrl() {
    if (Platform.isAndroid) {
      // return 'http://10.0.2.2:5000';
      // return 'http://10.163.80.56:5000';
      return 'https://musket-skater-hacker.ngrok-free.dev';
    }
    return 'http://127.0.0.1:5000';
  }
}
