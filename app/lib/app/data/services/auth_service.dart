import 'api_service.dart';

class AuthService {
  static Future<void> auth(String action, String email, String password) async {
    final data = await ApiService.send(
        'POST', '/api/auth/$action', {'email': email, 'password': password});
    ApiService.currentUserId = data['userId'] as int?;
    ApiService.currentEmail = data['email']?.toString();
    ApiService.currentDisplayName = data['displayName']?.toString();
    ApiService.currentAvatarUrl = data['avatarUrl']?.toString();
    ApiService.token = data['token']?.toString();
  }
}
