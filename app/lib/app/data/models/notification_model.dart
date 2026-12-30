enum NotificationType {
  follow,
  streak,
  rankUp,
  topRank,
  general,
}

/// Maps directly to `notifications` (`notification_id`, `type`, `payload`,
/// `sent_at`, `read_at`) in `database/snaplingua_v2.sql`.
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.type,
    required this.title,
    this.message,
    this.dateLabel,
    this.imageAsset,
    this.isRead = false,
    this.isFollowingBack = false,
  });

  final int id;
  final NotificationType type;
  final String title;
  final String? message;
  final String? dateLabel;
  final String? imageAsset;
  final bool isRead;
  final bool isFollowingBack;

  NotificationItem copyWith({
    bool? isRead,
    bool? isFollowingBack,
  }) {
    return NotificationItem(
      id: id,
      type: type,
      title: title,
      message: message,
      dateLabel: dateLabel,
      imageAsset: imageAsset,
      isRead: isRead ?? this.isRead,
      isFollowingBack: isFollowingBack ?? this.isFollowingBack,
    );
  }

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    final String rawType = (json['type'] ?? 'general').toString();
    final NotificationType type = _parseType(rawType);
    final Map<String, dynamic> payload = json['payload'] is Map<String, dynamic>
        ? json['payload'] as Map<String, dynamic>
        : const {};

    return NotificationItem(
      id: _toInt(json['notification_id'] ?? json['id']),
      type: type,
      title: (json['title'] ?? payload['title'] ?? '').toString(),
      message: (json['message'] ?? payload['message'])?.toString(),
      dateLabel: (json['date_label'] ?? payload['date_label'])?.toString(),
      imageAsset: (json['image_asset'] ??
              payload['image_asset'] ??
              _defaultAssetForType(type))
          .toString(),
      isRead: json['read_at'] != null || json['is_read'] == true,
      isFollowingBack:
          json['is_following_back'] == true || payload['is_following_back'] == true,
    );
  }

  static NotificationType _parseType(String raw) {
    switch (raw) {
      case 'follow':
        return NotificationType.follow;
      case 'streak':
        return NotificationType.streak;
      case 'rank_up':
        return NotificationType.rankUp;
      case 'top_rank':
        return NotificationType.topRank;
      default:
        return NotificationType.general;
    }
  }

  static String _defaultAssetForType(NotificationType type) {
    switch (type) {
      case NotificationType.follow:
        return 'assets/images/mascot/notif_avatar.png';
      case NotificationType.streak:
        return 'assets/images/items/sticker_love.png';
      case NotificationType.rankUp:
        return 'assets/images/badges/rank_7_ice_island.png';
      case NotificationType.topRank:
        return 'assets/images/mascot/notif_medal.png';
      case NotificationType.general:
        return 'assets/images/mascot/notif_avatar.png';
    }
  }

  static const List<NotificationItem> sampleList = [
    NotificationItem(
      id: 1,
      type: NotificationType.follow,
      title: 'Đức Phúc',
      dateLabel: '27/08/2025',
      message: 'Đức Phúc đã theo dõi bạn! Các bạn đang cùng học Tiếng Anh.',
      imageAsset: 'assets/images/mascot/notif_avatar.png',
    ),
    NotificationItem(
      id: 2,
      type: NotificationType.streak,
      title: 'Chúc mừng bạn đã được\n14 ngày streak!',
      imageAsset: 'assets/images/items/sticker_love.png',
    ),
    NotificationItem(
      id: 3,
      type: NotificationType.rankUp,
      title: 'Chúc mừng thăng hạng\nRank 7: Đảo Băng Lam',
      imageAsset: 'assets/images/badges/rank_7_ice_island.png',
    ),
    NotificationItem(
      id: 4,
      type: NotificationType.topRank,
      title: 'Chúc mừng bạn đã đạt\nTop 1 Rank 6!',
      imageAsset: 'assets/images/mascot/notif_medal.png',
    ),
  ];
}

int _toInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}
