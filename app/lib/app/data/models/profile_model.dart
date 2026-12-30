/// User profile data mapping to `users`, `posts`, `daily_progress`,
/// `league_tiers`, `groups`, and `xp_transactions` in `database/snaplingua_v2.sql`.
class UserProfileData {
  const UserProfileData({
    required this.userId,
    required this.displayName,
    this.avatarAsset,
    this.avatarUrl,
    required this.postsCount,
    required this.followersCount,
    required this.followingCount,
    required this.rankName,
    required this.streak,
    required this.groupName,
    required this.xp,
    this.recentPostImages = const [],
    this.isFollowing = false,
  });

  final int userId;
  final String displayName;
  final String? avatarAsset;
  final String? avatarUrl;
  final int postsCount;
  final int followersCount;
  final int followingCount;
  final String rankName;
  final int streak;
  final String groupName;
  final int xp;
  final List<String> recentPostImages;
  final bool isFollowing;

  UserProfileData copyWith({
    bool? isFollowing,
    int? followersCount,
  }) {
    return UserProfileData(
      userId: userId,
      displayName: displayName,
      avatarAsset: avatarAsset,
      avatarUrl: avatarUrl,
      postsCount: postsCount,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount,
      rankName: rankName,
      streak: streak,
      groupName: groupName,
      xp: xp,
      recentPostImages: recentPostImages,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }

  factory UserProfileData.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawPosts =
        (json['recent_posts'] as List<dynamic>?) ?? const [];
    return UserProfileData(
      userId: _toInt(json['user_id']),
      displayName: (json['display_name'] ?? '').toString(),
      avatarAsset: json['avatar_asset']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      postsCount: _toInt(json['posts_count']),
      followersCount: _toInt(json['followers_count']),
      followingCount: _toInt(json['following_count']),
      rankName: (json['rank_name'] ?? 'Chưa xếp hạng').toString(),
      streak: _toInt(json['streak']),
      groupName: (json['group_name'] ?? 'Chưa tham gia').toString(),
      xp: _toInt(json['xp']),
      recentPostImages: rawPosts.map((e) => e.toString()).toList(),
      isFollowing: json['is_following'] == true,
    );
  }

  static const UserProfileData sample = UserProfileData(
    userId: 2,
    displayName: 'Khánh Huyền',
    avatarAsset: 'assets/images/profile_avatar_sample.jpg',
    postsCount: 5,
    followersCount: 400,
    followingCount: 981,
    rankName: 'Igloo Vàng',
    streak: 17,
    groupName: 'Câu lạc bộ từ vựng',
    xp: 426,
    recentPostImages: [
      'assets/images/sample_detection_zoo.jpg',
      'assets/images/sample_detection_zoo.jpg',
      'assets/images/sample_detection_zoo.jpg',
      'assets/images/sample_detection_zoo.jpg',
      'assets/images/sample_detection_zoo.jpg',
    ],
  );
}

int _toInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}
