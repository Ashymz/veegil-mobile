abstract final class ApiConfig {
  static const baseUrl = 'https://bankapi.veegil.com/api/v1';
  static const healthUrl = 'https://bankapi.veegil.com/health';
  /// Fail faster so the UI can recover instead of feeling stuck.
  static const connectTimeout = Duration(seconds: 12);
  static const receiveTimeout = Duration(seconds: 15);
}
