import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ApiService {
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5000',
  );

  static final http.Client _client = http.Client();

  static int? currentUserId; static String? token;
  static String? currentEmail;
  static String? currentDisplayName;
  static String? currentAvatarUrl;

  static void clearSession() {
    currentUserId = null; token = null;
    currentEmail = null;
    currentDisplayName = null;
    currentAvatarUrl = null;
  }

  static Future<List<dynamic>> getWords() async {
    final res = await _client.get(Uri.parse('$baseUrl/api/words'));
    if (res.statusCode != 200) {
      throw ApiException('Lỗi API: ${res.statusCode}');
    }
    return jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
  }


  static Future<Map<String, dynamic>> getProfile(int userId) async {
    return _sendJson('GET', '/api/users/$userId/profile');
  }

  static Future<Map<String, dynamic>> updateProfile(
    int userId,
    String displayName,
  ) async {
    final data = await _sendJson(
      'PUT',
      '/api/users/$userId/profile',
      {'displayName': displayName},
    );
    if (currentUserId == userId) {
      currentDisplayName = data['display_name']?.toString() ?? displayName;
    }
    return data;
  }

  static Future<Map<String, dynamic>> updateDailyGoal(
    int userId,
    int dailyNewTarget,
  ) async {
    return _sendJson(
      'PUT',
      '/api/users/$userId/goal',
      {'dailyNewTarget': dailyNewTarget},
    );
  }

  static Future<Map<String, dynamic>> changePassword(
    int userId,
    String currentPassword,
    String newPassword,
  ) async {
    return _sendJson(
      'PUT',
      '/api/users/$userId/password',
      {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }

  static Future<Map<String, dynamic>> getHomeDashboard(int userId) async {
    return _sendJson('GET', '/api/users/$userId/home-dashboard');
  }

  static Future<Map<String, dynamic>> getStreak(
    int userId, {
    required int year,
    required int month,
  }) async {
    return _sendJson(
      'GET',
      '/api/users/$userId/streak?year=$year&month=$month',
    );
  }

  static Future<List<dynamic>> getNotifications(int userId) async {
    final data = await _sendJson('GET', '/api/users/$userId/notifications');
    return (data['items'] as List<dynamic>?) ?? const [];
  }

  static Future<Map<String, dynamic>> getShop(int userId) async {
    return _sendJson('GET', '/api/users/$userId/shop');
  }
  static Future<Map<String, dynamic>> send(String method, String path,
      [Map<String, dynamic>? body]) =>
      _sendJson(method, path, body);

  static Future<Map<String, dynamic>> _sendJson(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    http.Response res;
    try {
      res = await switch (method) {
        'GET' => _client.get(uri, headers: headers),
        'PUT' => _client.put(uri, headers: headers, body: jsonEncode(body)),
        'DELETE' => _client.delete(uri, headers: headers),
        _ => _client.post(uri, headers: headers, body: jsonEncode(body)),
      }
          .timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const ApiException('Kết nối máy chủ quá thời gian. Vui lòng thử lại.');
    } catch (_) {
      throw const ApiException('Không thể kết nối tới máy chủ API.');
    }

    final rawBody = utf8.decode(res.bodyBytes).trim();
    dynamic decoded;
    if (rawBody.isNotEmpty) {
      try {
        decoded = jsonDecode(rawBody);
      } catch (_) {}
    }

    if (res.statusCode < 200 || res.statusCode >= 300) {
      String message = 'Lỗi ${res.statusCode}';
      if (decoded is Map<String, dynamic> && decoded['message'] is String) {
        message = decoded['message'] as String;
      }
      throw ApiException(message);
    }

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return const <String, dynamic>{};
  }
}
