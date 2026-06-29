class AppConstants {
  
  static const String baseUrl = 'https://affirm-dining-linguist.ngrok-free.dev'; // Android Emulator
  // static const String baseUrl = 'http://localhost:8000'; // iOS Simulator
  // static const String baseUrl = 'https://your-production-url.com'; // Production

  static const String diagnoseEndpoint = '/diagnose';
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;

  // SharedPreferences Keys
  static const String historyKey = 'diagnosis_history';
  static const String themeKey = 'dark_mode';

  // App Info
  static const String appName = 'AutoAssist AI';
  static const String appVersion = '1.0.0';
  static const String appDescription =
      'AI-Powered Automotive Diagnosis System';

  // Severity Levels
  static const String severityLow = 'Low';
  static const String severityMedium = 'Medium';
  static const String severityHigh = 'High';
  static const String severityCritical = 'Critical';
}
