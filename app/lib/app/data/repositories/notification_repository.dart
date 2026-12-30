import '../models/notification_model.dart';
import '../services/api_service.dart';

/// Abstraction for loading and updating user notifications from SQL Server
/// (`notifications` table in `database/snaplingua_v2.sql`).
abstract class NotificationRepository {
  Future<List<NotificationItem>> fetchNotifications({required int userId});

  Future<void> toggleFollowBack({
    required int userId,
    required int notificationId,
    required bool follow,
  });
}

class ApiNotificationRepository implements NotificationRepository {
  const ApiNotificationRepository();

  @override
  Future<List<NotificationItem>> fetchNotifications({
    required int userId,
  }) async {
    final raw = await ApiService.getNotifications(userId);
    return raw
        .whereType<Map<String, dynamic>>()
        .map(NotificationItem.fromJson)
        .toList();
  }

  @override
  Future<void> toggleFollowBack({
    required int userId,
    required int notificationId,
    required bool follow,
  }) async {
    throw const ApiException('Chức năng theo dõi lại chưa được hỗ trợ trong CSDL.');
  }
}

class MockNotificationRepository implements NotificationRepository {
  MockNotificationRepository({
    List<NotificationItem> initialItems = NotificationItem.sampleList,
  }) : _items = List<NotificationItem>.from(initialItems);

  List<NotificationItem> _items;

  @override
  Future<List<NotificationItem>> fetchNotifications({
    required int userId,
  }) async {
    return List<NotificationItem>.unmodifiable(_items);
  }

  @override
  Future<void> toggleFollowBack({
    required int userId,
    required int notificationId,
    required bool follow,
  }) async {
    _items = _items
        .map((item) => item.id == notificationId
            ? item.copyWith(isFollowingBack: follow)
            : item)
        .toList();
  }
}
