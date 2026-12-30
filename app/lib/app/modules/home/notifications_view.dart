import 'package:material_ui/material_ui.dart';

import '../../data/models/notification_model.dart';
import '../../data/repositories/notification_repository.dart';
import '../../data/services/api_service.dart';

export '../../data/models/notification_model.dart';
export '../../data/repositories/notification_repository.dart';

class NotificationsView extends StatefulWidget {
  const NotificationsView({
    super.key,
    this.userId,
    this.repository,
    this.initialItems,
  });

  final int? userId;
  final NotificationRepository? repository;
  final List<NotificationItem>? initialItems;

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _subText = Color(0xFF4B5563);
  static const Color _cardBorder = Color(0xFF339DFF);

  late final NotificationRepository _repository;
  List<NotificationItem> _items = const [];
  bool _isLoading = false;
  Object? _error;

  int? get _effectiveUserId {
    final id = widget.userId ?? ApiService.currentUserId;
    if (id == null || id <= 0) return null;
    return id;
  }

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? const ApiNotificationRepository();
    if (widget.initialItems != null) {
      _items = List<NotificationItem>.from(widget.initialItems!);
    } else {
      _loadNotifications();
    }
  }

  Future<void> _loadNotifications() async {
    final int? userId = _effectiveUserId;
    if (userId == null) {
      setState(() {
        _isLoading = false;
        _error = 'Chưa đăng nhập tài khoản.';
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final List<NotificationItem> result =
          await _repository.fetchNotifications(userId: userId);
      if (!mounted) return;
      setState(() {
        _items = result;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFollow(NotificationItem item) async {
    final int? userId = _effectiveUserId;
    if (userId == null) return;
    final bool nextValue = !item.isFollowingBack;
    setState(() {
      _items = _items
          .map((e) => e.id == item.id
              ? e.copyWith(isFollowingBack: nextValue)
              : e)
          .toList();
    });
    try {
      await _repository.toggleFollowBack(
        userId: userId,
        notificationId: item.id,
        follow: nextValue,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _items = _items
            .map((e) => e.id == item.id
                ? e.copyWith(isFollowingBack: !nextValue)
                : e)
            .toList();
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
      child: Row(
        children: [
          Material(
            color: Colors.white,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: () => Navigator.of(context).maybePop(),
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 28,
                  color: _darkText,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Thông báo',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: _darkText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _items.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: _primary));
    }

    if (_error != null && _items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Không tải được thông báo',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _darkText,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadNotifications,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    if (_items.isEmpty) {
      return const Center(
        child: Text(
          'Bạn chưa có thông báo nào.',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: _subText,
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: _primary,
      onRefresh: _loadNotifications,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        itemCount: _items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final NotificationItem item = _items[index];
          if (item.type == NotificationType.follow) {
            return _buildFollowCard(item);
          }
          return _buildHighlightCard(item);
        },
      ),
    );
  }

  Widget _buildFollowCard(NotificationItem item) {
    final bool isFollowing = item.isFollowingBack;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: Image.asset(
                  item.imageAsset ?? 'assets/images/mascot/notif_avatar.png',
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.person_rounded,
                    size: 36,
                    color: _primary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: _darkText,
                      ),
                    ),
                    if (item.dateLabel != null &&
                        item.dateLabel!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.dateLabel!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: _subText,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 36,
                child: isFollowing
                    ? OutlinedButton(
                        onPressed: () => _toggleFollow(item),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _primary,
                          side: const BorderSide(color: _primary, width: 1.3),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('Đang theo dõi'),
                      )
                    : ElevatedButton(
                        onPressed: () => _toggleFollow(item),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('Theo dõi lại'),
                      ),
              ),
            ],
          ),
          if (item.message != null && item.message!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              item.message!,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.35,
                color: _darkText,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHighlightCard(NotificationItem item) {
    return Container(
      constraints: const BoxConstraints(minHeight: 104),
      padding: const EdgeInsets.fromLTRB(18, 12, 14, 12),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Expanded(
            child: Text(
              item.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                height: 1.35,
                color: _darkText,
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 82,
            height: 82,
            child: Image.asset(
              item.imageAsset ?? 'assets/images/mascot/notif_avatar.png',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              errorBuilder: (_, _, _) => const Icon(
                Icons.notifications_active_rounded,
                size: 46,
                color: _primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: _cardBorder, width: 1.4),
      gradient: const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Color(0xFFF3FBFF),
          Color(0xFFD6F1FF),
        ],
      ),
    );
  }
}
