class AppConfig {
  // رابط السيرفر الفعلي المرفوع أونلاين
  static const String baseUrl = 'https://bus1reservations.pythonanywhere.com/api';

  static const String registerEndpoint = '$baseUrl/register/';
  static const String loginEndpoint    = '$baseUrl/login/';
  static const String predictEndpoint  = '$baseUrl/predict/';
  static const String historyEndpoint  = '$baseUrl/history/';
  static const String profileEndpoint  = '$baseUrl/profile/';

  // الرابط الجديد لجلب معالم مصر (المربوط بالداتا بيز)
  static const String landmarksEndpoint = '$baseUrl/landmarks/';

  static const String tokenKey    = 'auth_token';
  static const String usernameKey = 'username';

  static const Duration requestTimeout = Duration(seconds: 20);
}