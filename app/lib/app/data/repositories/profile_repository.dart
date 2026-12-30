import '../models/profile_model.dart';

/// Abstraction for loading user profile stats and recent posts from SQL Server.
abstract class ProfileRepository {
  Future<UserProfileData> fetchProfile({required int userId});
}

class MockProfileRepository implements ProfileRepository {
  const MockProfileRepository({
    this.data = UserProfileData.sample,
  });

  final UserProfileData data;

  @override
  Future<UserProfileData> fetchProfile({required int userId}) async => data;
}
