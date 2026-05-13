import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  // API Keys từ .env
  static String get weatherApiKey => dotenv.env['WEATHER_API_KEY'] ?? '';
  static String get claudeApiKey => dotenv.env['CLAUDE_API_KEY'] ?? '';

  // OpenWeatherMap
  static const String weatherBaseUrl =
      'https://api.openweathermap.org/data/2.5';
  static const String weatherIconBaseUrl =
      'https://openweathermap.org/img/wn';

  // Claude API
  static const String claudeBaseUrl = 'https://api.anthropic.com/v1/messages';
  static const String claudeModel = 'claude-sonnet-4-20250514';
  static const int claudeMaxTokens = 1024;

  // App settings
  static const String appName = 'Weather AI';
  static const String appVersion = '1.0.0';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String weatherHistoryCollection = 'weather_history';
  static const String adminCollection = 'admin_accounts';
}