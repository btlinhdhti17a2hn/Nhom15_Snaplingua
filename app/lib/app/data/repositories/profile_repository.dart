import '../models/profile_model.dart';
import '../services/api_service.dart';

/// Abstraction for loading user profile stats and recent posts from SQL Server.
abstract class ProfileRepository {
  Future<UserProfileData> fetchProfile({required int userId});
}

class ApiProfileRepository implements ProfileRepository {
  const ApiProfileRepository();

  @override
  Future<UserProfileData> fetchProfile({required int userId}) async {
    final json = await ApiService.getProfile(userId);
    return UserProfileData.fromJson(json);
  }
}

class MockProfileRepository implements ProfileRepository {
  const MockProfileRepository({
    this.data = UserProfileData.sample,
  });

  final UserProfileData data;

  @override
  Future<UserProfileData> fetchProfile({required int userId}) async => data;
}
