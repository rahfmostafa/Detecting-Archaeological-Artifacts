import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class ApiResult {
  final bool success;
  final Map<String, dynamic>? data;
  final String message;
  const ApiResult({required this.success, this.data, this.message = ''});
}

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  static const Map<String, String> _jsonHeaders = {'Content-Type': 'application/json'};

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConfig.tokenKey);
  }

  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConfig.usernameKey);
  }

  Future<bool> isLoggedIn() async => (await getToken()) != null;

  Future<void> _saveSession(String token, String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConfig.tokenKey, token);
    await prefs.setString(AppConfig.usernameKey, username);
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConfig.tokenKey);
    await prefs.remove(AppConfig.usernameKey);
  }

  // ── 1. تسجيل مستخدم جديد ───────────────────────────────────
  Future<ApiResult> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final res = await http.post(
        Uri.parse(AppConfig.registerEndpoint),
        headers: _jsonHeaders,
        body: jsonEncode({'username': username, 'email': email, 'password': password}),
      ).timeout(AppConfig.requestTimeout);
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      if (res.statusCode == 201 || res.statusCode == 200) {
        if (data['token'] != null) await _saveSession(data['token'], username);
        return ApiResult(success: true, data: data);
      }
      return ApiResult(success: false, message: _extractError(data));
    } on SocketException {
      return const ApiResult(success: false, message: 'لا يوجد اتصال بالإنترنت');
    } catch (e) {
      return ApiResult(success: false, message: 'خطأ: $e');
    }
  }

  // ── 2. تسجيل الدخول ──────────────────────────────────────────
  Future<ApiResult> login({required String username, required String password}) async {
    try {
      final res = await http.post(
        Uri.parse(AppConfig.loginEndpoint),
        headers: _jsonHeaders,
        body: jsonEncode({'username': username, 'password': password}),
      ).timeout(AppConfig.requestTimeout);
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      if (res.statusCode == 200) {
        if (data['token'] != null) await _saveSession(data['token'], username);
        return ApiResult(success: true, data: data);
      }
      if (res.statusCode == 401) {
        return const ApiResult(success: false, message: 'اسم المستخدم أو كلمة المرور غير صحيحة');
      }
      return ApiResult(success: false, message: _extractError(data));
    } on SocketException {
      return const ApiResult(success: false, message: 'لا يوجد اتصال بالإنترنت');
    } catch (e) {
      return ApiResult(success: false, message: 'خطأ: $e');
    }
  }

  // ── 3. تحليل صورة (محدث للتأمين مع الباك إند الجديد) ──────────
  Future<ApiResult> predictStatue(File imageFile) async {
    try {
      final token = await getToken();
      final request = http.MultipartRequest('POST', Uri.parse(AppConfig.predictEndpoint));
      if (token != null) request.headers['Authorization'] = 'Token $token';
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));

      final streamed = await request.send().timeout(AppConfig.requestTimeout);
      final res = await http.Response.fromStream(streamed);
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;

      if (res.statusCode == 200) {
        return ApiResult(
            success: data['success'] == true,
            data: data,
            message: data['message'] ?? ''
        );
      }
      if (res.statusCode == 401) {
        return const ApiResult(success: false, message: 'انتهت الجلسة، سجّل دخولك مجدداً');
      }
      return ApiResult(success: false, message: _extractError(data));
    } on SocketException {
      return const ApiResult(success: false, message: 'لا يوجد اتصال بالإنترنت');
    } catch (e) {
      return ApiResult(success: false, message: 'خطأ: $e');
    }
  }

  // ── 4. سجل البحث الخاص بالمستخدم (مربوط بالـ UI) ───────────
  Future<Map<String, dynamic>> getSearchHistory() async {
    try {
      final token = await getToken();
      final res = await http.get(
        Uri.parse(AppConfig.historyEndpoint),
        headers: token != null ? {'Authorization': 'Token $token'} : _jsonHeaders,
      ).timeout(AppConfig.requestTimeout);

      if (res.statusCode == 200) {
        // نستخدم utf8.decode لضمان ظهور اللغة العربية بشكل صحيح
        return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      }
      return {'success': false, 'message': 'فشل في جلب السجل'};
    } catch (e) {
      return {'success': false, 'message': 'خطأ في الاتصال: $e'};
    }
  }

  // ── 5. جلب معلومات معالم مصر المتعددة الصور ──────────────────
  Future<Map<String, dynamic>> getLandmarks() async {
    try {
      final token = await getToken();
      final res = await http.get(
        Uri.parse(AppConfig.landmarksEndpoint), // تأكد من إضافتها في app_config.dart
        headers: token != null ? {'Authorization': 'Token $token'} : _jsonHeaders,
      ).timeout(AppConfig.requestTimeout);

      if (res.statusCode == 200) {
        return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      }
      return {'success': false, 'message': 'فشل في جلب المعالم'};
    } catch (e) {
      return {'success': false, 'message': 'خطأ في الاتصال: $e'};
    }
  }

  // ── 6. بروفايل المستخدم ─────────────────────────────────────
  Future<ApiResult> getProfile() async {
    try {
      final token = await getToken();
      final res = await http.get(
        Uri.parse(AppConfig.profileEndpoint),
        headers: {'Authorization': 'Token $token'},
      ).timeout(AppConfig.requestTimeout);
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      if (res.statusCode == 200) return ApiResult(success: true, data: data);
      return ApiResult(success: false, message: _extractError(data));
    } catch (e) {
      return ApiResult(success: false, message: 'خطأ: $e');
    }
  }

  String _extractError(Map<String, dynamic> data) {
    for (final key in ['non_field_errors', 'username', 'email', 'password', 'message', 'detail']) {
      if (data.containsKey(key)) {
        final val = data[key];
        if (val is List && val.isNotEmpty) return val.first.toString();
        if (val is String) return val;
      }
    }
    return 'حدث خطأ، يرجى المحاولة مجدداً';
  }
}