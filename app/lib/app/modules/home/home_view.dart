import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_bottom_nav.dart';
import '../../data/models/home_dashboard_model.dart';
import '../../data/repositories/home_repository.dart';
import '../../data/services/api_service.dart';
import '../camera_detection/camera_view.dart';
import '../learning_session/learn_round1_preview_view.dart';
import '../learning_session/quiz_view.dart';
import '../profile/profile_view.dart';
import 'notifications_view.dart';
import 'shop_view.dart';
import 'streak_view.dart';
import '../vocabulary/vocabulary_view.dart';

export '../../data/models/home_dashboard_model.dart';
export '../../data/repositories/home_repository.dart';

class HomeView extends StatefulWidget {
  const HomeView({
    super.key,
    this.userId = 0,
    this.repository,
    this.initialData,
    this.onNotificationsTap,
    this.onShopTap,
    this.onStreakTap,
    this.onSendPhotoTap,
    this.onLearnNewTap,
    this.onReviewTap,
    this.onTabSelected,
    this.onCameraTap,
  });

  /// Defaults to seed user `2` (`an@example.com` in `database/snaplingua_data.sql`).
  final int userId;

  /// Inject an API-backed [HomeRepository] once your backend is connected.
  /// Falls back to [MockHomeRepository] during UI development.
  final HomeRepository? repository;

  /// Optional preloaded snapshot so the screen renders immediately with no spinner.
  final HomeDashboardData? initialData;

  final VoidCallback? onNotificationsTap;
  final VoidCallback? onShopTap;
  final VoidCallback? onStreakTap;
  final VoidCallback? onSendPhotoTap;
  final VoidCallback? onLearnNewTap;
  final VoidCallback? onReviewTap;
  final ValueChanged<int>? onTabSelected;
  final VoidCallback? onCameraTap;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _completedColor = Color(0xFF22C55E);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _subText = Color(0xFF6B7280);
  static const Color _cardBorder = Color(0xFF68B6EE);
  static const Color _trackColor = Color(0xFFE5EEF5);

  int _currentTab = 0;
  HomeDashboardData? _data;
  bool _isLoading = false;
  Object? _error;

  HomeRepository get _repository =>
      widget.repository ?? const ApiHomeRepository();

  int? get _effectiveUserId {
    final id = widget.userId > 0 ? widget.userId : ApiService.currentUserId;
    if (id == null || id <= 0) return null;
    return id;
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _data = widget.initialData;
    } else {
      _loadDashboard();
    }
  }

  @override
  void didUpdateWidget(covariant HomeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialData != null && widget.initialData != oldWidget.initialData) {
      setState(() {
        _data = widget.initialData;
        _error = null;
        _isLoading = false;
      });
      return;
    }
    if (widget.userId != oldWidget.userId ||
        widget.repository != oldWidget.repository) {
      _loadDashboard();
    }
  }

  Future<void> _loadDashboard() async {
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
      final HomeDashboardData result =
          await _repository.fetchDashboard(userId: userId);
      if (!mounted) return;
      setState(() {
        _data = result;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: Column(
        children: [
          _buildTopStatsBar(_data),
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentTab,
        onTabSelected: (index) {
          if (widget.onTabSelected != null) {
            setState(() => _currentTab = index);
            widget.onTabSelected!(index);
            return;
          }
          if (index == 1) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const VocabularyView()),
            );
            return;
          }
          if (index == 3) {
            Navigator.of(context)
                .push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProfileView(userId: _effectiveUserId),
                  ),
                )
                .then((_) {
              if (mounted) _loadDashboard();
            });
            return;
          }
          setState(() => _currentTab = index);
        },
        onCameraTap: widget.onCameraTap ?? _openCamera,
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _data == null) {
      return const Center(
        child: CircularProgressIndicator(color: _primary),
      );
    }

    if (_error != null && _data == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 48,
                color: Color(0xFF64748B),
              ),
              const SizedBox(height: 12),
              const Text(
                'Không tải được tiến độ học tập',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _darkText,
                ),
              ),
              const SizedBox(height: 16),
              _buildPillButton(
                label: 'Thử lại',
                onPressed: _loadDashboard,
                horizontalPadding: 28,
              ),
            ],
          ),
        ),
      );
    }

    final HomeDashboardData data = _data ?? HomeDashboardData.sample;
    return RefreshIndicator(
      color: _primary,
      onRefresh: _loadDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          children: [
            _buildHeroBanner(),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  _buildLearnCard(data),
                  const SizedBox(height: 16),
                  _buildReviewCard(data),
                  const SizedBox(height: 20),
                  const Text(
                    'Nhiệm vụ',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: _darkText,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildMonthlyQuestCard(data.monthlyQuest),
                  const SizedBox(height: 16),
                  _buildDailyQuestsCard(data.dailyQuests),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopStatsBar(HomeDashboardData? data) {
    final int coins = data?.coins ?? 0;
    final int gems = data?.gems ?? 0;
    final int streak = data?.streak ?? 0;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFC8FFEF), _bgColor],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 14, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: _openShop,
                behavior: HitTestBehavior.opaque,
                child: _buildStatBadge(
                  icon: Image.asset(
                    'assets/icons/scale_coin.png',
                    width: 26,
                    height: 26,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                  value: '$coins',
                  valueColor: const Color(0xFF94A3B8),
                ),
              ),
              GestureDetector(
                onTap: _openShop,
                behavior: HitTestBehavior.opaque,
                child: _buildStatBadge(
                  icon: Image.asset(
                    'assets/icons/gem.png',
                    width: 26,
                    height: 26,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                  value: '$gems',
                  valueColor: _primary,
                ),
              ),
              GestureDetector(
                onTap: _openStreak,
                behavior: HitTestBehavior.opaque,
                child: _buildStatBadge(
                  icon: Image.asset(
                    'assets/icons/streak_flame.png',
                    width: 26,
                    height: 26,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                  value: '$streak',
                  valueColor: _primary,
                ),
              ),
              IconButton(
                onPressed: _openNotifications,
                icon: const Icon(
                  Icons.notifications_rounded,
                  color: _primary,
                  size: 26,
                ),
                tooltip: 'Thông báo',
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openLearnNew() {
    if (widget.onLearnNewTap != null) {
      widget.onLearnNewTap!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LearnRound1PreviewView(),
      ),
    );
  }

  void _openReview() {
    if (widget.onReviewTap != null) {
      widget.onReviewTap!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const QuizView(),
      ),
    );
  }

  void _openCamera() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CameraView(),
      ),
    );
  }

  void _openNotifications() {
    if (widget.onNotificationsTap != null) {
      widget.onNotificationsTap!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsView(userId: _effectiveUserId),
      ),
    );
  }

  void _openStreak() {
    if (widget.onStreakTap != null) {
      widget.onStreakTap!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StreakView(userId: _effectiveUserId),
      ),
    );
  }

  void _openShop() {
    if (widget.onShopTap != null) {
      widget.onShopTap!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShopView(userId: _effectiveUserId),
      ),
    );
  }

  Widget _buildStatBadge({
    required Widget icon,
    required String value,
    required Color valueColor,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      height: 158,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          stops: [0.0, 0.56, 1.0],
          colors: [
            Color(0xFF1989DF),
            Color(0xFFCBF7EE),
            Color(0xFF2ADAAC),
          ],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: 6,
            bottom: -10,
            top: 4,
            width: 175,
            child: Image.asset(
              'assets/images/mascot/home_camera.png',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              errorBuilder: (_, _, _) =>
                  const Center(child: Text('🐧', style: TextStyle(fontSize: 72))),
            ),
          ),
          Positioned(
            left: 166,
            right: 16,
            top: 0,
            bottom: 0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Gửi ảnh\nhọc ngay từ mới!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                    color: Color(0xFF1E3A5F),
                  ),
                ),
                const SizedBox(height: 12),
                _buildPillButton(
                  label: 'Gửi ảnh',
                  onPressed: widget.onSendPhotoTap ?? _openCamera,
                  horizontalPadding: 30,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLearnCard(HomeDashboardData data) {
    final bool isDone =
        data.newWordsGoal > 0 && data.newWordsDone >= data.newWordsGoal;

    return Container(
      height: 146,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          stops: [0.0, 0.55, 1.0],
          colors: [
            Color(0xFFF3FFFE),
            Color(0xFFD6F4FA),
            Color(0xFF188DD0),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0088FF).withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned(
              right: 8,
              bottom: -12,
              top: 6,
              width: 148,
              child: Image.asset(
                'assets/images/mascot/home_learn.png',
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, _, _) => const Center(
                  child: Text('🐧', style: TextStyle(fontSize: 64)),
                ),
              ),
            ),
            Positioned(
              left: 22,
              top: 0,
              bottom: 0,
              width: 162,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildCircularProgress(
                    label: '${data.newWordsDone}/${data.newWordsGoal}',
                    progress: data.newWordsProgress,
                    isCompleted: isDone,
                  ),
                  const SizedBox(height: 10),
                  _buildPillButton(
                    label: 'Học từ mới',
                    onPressed: _openLearnNew,
                    horizontalPadding: 22,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewCard(HomeDashboardData data) {
    final bool isDone =
        data.reviewGoal > 0 && data.reviewDone >= data.reviewGoal;

    return Container(
      height: 146,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          stops: [0.0, 0.45, 1.0],
          colors: [
            Color(0xFF188DD0),
            Color(0xFFD6F4FA),
            Color(0xFFF3FFFE),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0088FF).withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned(
              left: 6,
              bottom: -12,
              top: 6,
              width: 148,
              child: Image.asset(
                'assets/images/mascot/home_review.png',
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, _, _) => const Center(
                  child: Text('🐧', style: TextStyle(fontSize: 64)),
                ),
              ),
            ),
            Positioned(
              right: 22,
              top: 0,
              bottom: 0,
              width: 162,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildCircularProgress(
                    label: '${data.reviewDone}/${data.reviewGoal}',
                    progress: data.reviewProgress,
                    isCompleted: isDone,
                  ),
                  const SizedBox(height: 10),
                  _buildPillButton(
                    label: 'Ôn tập ngay',
                    onPressed: _openReview,
                    horizontalPadding: 20,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircularProgress({
    required String label,
    required double progress,
    required bool isCompleted,
  }) {
    final Color activeColor = isCompleted ? _completedColor : _primary;

    return SizedBox(
      width: 68,
      height: 68,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: progress),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        builder: (context, animatedValue, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 68,
                height: 68,
                child: CircularProgressIndicator(
                  value: animatedValue,
                  strokeWidth: 4.5,
                  backgroundColor: Colors.white.withValues(alpha: 0.8),
                  valueColor: AlwaysStoppedAnimation<Color>(activeColor),
                  strokeCap: StrokeCap.round,
                ),
              ),
              child!,
            ],
          );
        },
        child: Text(
          label,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: isCompleted ? _completedColor : const Color(0xFF0E74C9),
          ),
        ),
      ),
    );
  }

  Widget _buildPillButton({
    required String label,
    required VoidCallback? onPressed,
    required double horizontalPadding,
  }) {
    return SizedBox(
      height: 36,
      child: ElevatedButton(
        onPressed: onPressed ?? () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Text(label),
      ),
    );
  }

  Widget _buildMonthlyQuestCard(QuestItem quest) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: quest.isCompleted ? _completedColor : _cardBorder,
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        quest.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          height: 1.28,
                          color: _darkText,
                        ),
                      ),
                    ),
                    if (quest.isCompleted) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.check_circle_rounded,
                        color: _completedColor,
                        size: 22,
                      ),
                    ],
                  ],
                ),
              ),
              Image.asset(
                quest.mascotAsset,
                width: 72,
                height: 72,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, _, _) =>
                    const Text('🎁', style: TextStyle(fontSize: 42)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildLinearProgress(quest.progress, isCompleted: quest.isCompleted),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${quest.current}/${quest.target}',
                style: const TextStyle(fontSize: 12.5, color: _subText),
              ),
              Text(
                '${quest.percent}%',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight:
                      quest.isCompleted ? FontWeight.w700 : FontWeight.w400,
                  color: quest.isCompleted ? _completedColor : _subText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDailyQuestsCard(List<QuestItem> dailyQuests) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nhiệm vụ hằng ngày',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 14),
          if (dailyQuests.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Hôm nay chưa có nhiệm vụ nào.',
                style: TextStyle(fontSize: 14, color: _subText),
              ),
            )
          else
            ...List.generate(dailyQuests.length, (index) {
              final QuestItem quest = dailyQuests[index];
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == dailyQuests.length - 1 ? 0 : 16,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  quest.title,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: _subText,
                                  ),
                                ),
                              ),
                              if (quest.isCompleted)
                                const Padding(
                                  padding: EdgeInsets.only(left: 6),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    color: _completedColor,
                                    size: 18,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _buildLinearProgress(
                            quest.progress,
                            isCompleted: quest.isCompleted,
                          ),
                          const SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${quest.current}/${quest.target}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: _subText,
                                ),
                              ),
                              Text(
                                '${quest.percent}%',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: quest.isCompleted
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                  color: quest.isCompleted
                                      ? _completedColor
                                      : _subText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Image.asset(
                      quest.mascotAsset,
                      width: 54,
                      height: 54,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (_, _, _) =>
                          const Text('🎁', style: TextStyle(fontSize: 32)),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildLinearProgress(double value, {required bool isCompleted}) {
    final Color activeColor = isCompleted ? _completedColor : _primary;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: animatedValue,
            minHeight: 8,
            backgroundColor: _trackColor,
            valueColor: AlwaysStoppedAnimation<Color>(activeColor),
          ),
        );
      },
    );
  }
}
