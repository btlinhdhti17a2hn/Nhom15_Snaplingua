import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_bottom_nav.dart';
import '../../data/models/profile_model.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/services/api_service.dart';
import '../camera_detection/camera_view.dart';
import '../home/streak_view.dart';
import 'settings_view.dart';

export '../../data/models/profile_model.dart';
export '../../data/repositories/profile_repository.dart';

/// Profile screen supporting both the current user and other users' profiles.
class ProfileView extends StatefulWidget {
  const ProfileView({
    super.key,
    this.userId,
    this.isOwnProfile = true,
    this.showBottomNav = true,
    this.repository,
    this.initialData,
    this.onSettingsTap,
    this.onTabSelected,
    this.onCameraTap,
    this.onPostTap,
  });

  final int? userId;
  final bool isOwnProfile;
  final bool showBottomNav;
  final ProfileRepository? repository;
  final UserProfileData? initialData;
  final VoidCallback? onSettingsTap;
  final ValueChanged<int>? onTabSelected;
  final VoidCallback? onCameraTap;
  final ValueChanged<int>? onPostTap;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _subText = Color(0xFF6B7280);
  static const Color _cardBorder = Color(0xFF339DFF);

  late final ProfileRepository _repository;
  UserProfileData? _profile;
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
    _repository = widget.repository ?? const ApiProfileRepository();
    if (widget.initialData != null) {
      _profile = widget.initialData;
    } else {
      _loadProfile();
    }
  }

  Future<void> _loadProfile() async {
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
      final UserProfileData result =
          await _repository.fetchProfile(userId: userId);
      if (!mounted) return;
      setState(() {
        _profile = result;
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

  void _toggleFollow() {
    final UserProfileData? current = _profile;
    if (current == null) return;
    final bool nextFollow = !current.isFollowing;
    setState(() {
      _profile = current.copyWith(
        isFollowing: nextFollow,
        followersCount: current.followersCount + (nextFollow ? 1 : -1),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        bottom: !widget.showBottomNav,
        child: _buildBody(),
      ),
      bottomNavigationBar: widget.showBottomNav
          ? AppBottomNav(
              currentIndex: 3,
              onTabSelected: (index) {
                if (widget.onTabSelected != null) {
                  widget.onTabSelected!(index);
                  return;
                }
                if (index == 0) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              },
              onCameraTap: widget.onCameraTap ??
                  () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const CameraView(),
                        ),
                      ),
            )
          : null,
    );
  }

  Widget _buildBody() {
    if (_isLoading && _profile == null) {
      return const Center(child: CircularProgressIndicator(color: _primary));
    }

    if (_error != null && _profile == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Không tải được trang cá nhân',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _darkText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$_error',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13.5, color: _subText),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                ),
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    final UserProfileData? loadedProfile = _profile;
    if (loadedProfile == null) {
      return const Center(child: CircularProgressIndicator(color: _primary));
    }
    final UserProfileData profile = loadedProfile;

    return RefreshIndicator(
      color: _primary,
      onRefresh: _loadProfile,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.isOwnProfile)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: () => Navigator.of(context).maybePop(),
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 42,
                      height: 42,
                      child: Icon(
                        Icons.chevron_left_rounded,
                        size: 26,
                        color: _darkText,
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
              child: _buildProfileHeader(profile),
            ),
            if (!widget.isOwnProfile)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                child: SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: profile.isFollowing
                      ? OutlinedButton(
                          onPressed: _toggleFollow,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _primary,
                            side: const BorderSide(color: _primary, width: 1.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(21),
                            ),
                          ),
                          child: const Text(
                            'Đang theo dõi',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        )
                      : ElevatedButton(
                          onPressed: _toggleFollow,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(21),
                            ),
                          ),
                          child: const Text(
                            'Theo dõi',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                ),
              ),
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 18, 18, 12),
              child: Text(
                'Tổng quan',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: _darkText,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: _buildOverviewGrid(profile),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 20, 18, 12),
              child: Text(
                'Các bài đăng gần đây',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: _darkText,
                ),
              ),
            ),
            _buildPostsGrid(profile.recentPostImages),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(UserProfileData profile) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            width: 102,
            height: 102,
            child: _buildAvatar(profile),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      profile.displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: _darkText,
                      ),
                    ),
                  ),
                  if (widget.isOwnProfile)
                    IconButton(
                      onPressed: widget.onSettingsTap ??
                          () => Navigator.of(context)
                                  .push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => SettingsView(
                                        userId: profile.userId,
                                        displayName: profile.displayTitle,
                                        avatarAsset: profile.avatarAsset,
                                        avatarUrl: profile.avatarUrl,
                                        dailyNewGoal: profile.dailyNewTarget,
                                      ),
                                    ),
                                  )
                                  .then((_) {
                                if (mounted) _loadProfile();
                              }),
                      icon: const Icon(
                        Icons.settings_outlined,
                        color: _darkText,
                        size: 28,
                      ),
                      tooltip: 'Cài đặt',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    _buildHeaderStat('${profile.postsCount}', 'Ảnh\nđăng'),
                    _buildHeaderStat(
                      '${profile.followersCount}',
                      'Người\ntheo dõi',
                    ),
                    _buildHeaderStat(
                      '${profile.followingCount}',
                      'Đang\ntheo dõi',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvatar(UserProfileData profile) {
    final String? avatarUrl = profile.avatarUrl?.trim();
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      return Image.network(
        avatarUrl,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, _, _) => _avatarFallback(),
      );
    }
    if (profile.avatarAsset != null && profile.avatarAsset!.isNotEmpty) {
      return Image.asset(
        profile.avatarAsset!,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, _, _) => _avatarFallback(),
      );
    }
    return _avatarFallback();
  }

  Widget _avatarFallback() {
    return Container(
      color: const Color(0xFFCCF0FA),
      alignment: Alignment.center,
      child: const Icon(Icons.person_rounded, size: 52, color: _primary),
    );
  }

  Widget _buildHeaderStat(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11.5,
              height: 1.15,
              color: _subText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewGrid(UserProfileData profile) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildOverviewCard(
                imageAsset: 'assets/images/badges/igloo_gold.png',
                label: 'Rank hiện tại',
                value: profile.rankName,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildOverviewCard(
                imageAsset: 'assets/icons/streak_flame.png',
                label: 'Streak',
                value: '${profile.streak}',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => StreakView(userId: profile.userId),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildOverviewCard(
                imageAsset: 'assets/images/mascot/onboarding_3.png',
                label: 'Nhóm',
                value: profile.groupName,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildOverviewCard(
                imageAsset: 'assets/icons/xp_fish.png',
                label: 'Kinh nghiệm',
                value: '${profile.xp}',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOverviewCard({
    required String imageAsset,
    required String label,
    required String value,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _cardBorder, width: 1.3),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFFF3FBFF),
                Color(0xFFE3F5FF),
              ],
            ),
          ),
          child: Row(
            children: [
              Image.asset(
                imageAsset,
                width: 36,
                height: 36,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.star_rounded,
                  size: 32,
                  color: _primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: _subText,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: _darkText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPostsGrid(List<String> postImages) {
    if (postImages.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28, horizontal: 18),
        child: Center(
          child: Text(
            'Chưa có bài đăng nào.',
            style: TextStyle(fontSize: 14.5, color: _subText),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: postImages.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        final String imagePath = postImages[index];
        final bool isNetwork =
            imagePath.startsWith('http://') || imagePath.startsWith('https://');
        return GestureDetector(
          onTap: () => widget.onPostTap?.call(index),
          child: isNetwork
              ? Image.network(
                  imagePath,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, _, _) => Container(
                    color: const Color(0xFFD0ECFF),
                    alignment: Alignment.center,
                    child: const Icon(Icons.image_outlined, color: _primary),
                  ),
                )
              : Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, _, _) => Container(
                    color: const Color(0xFFD0ECFF),
                    alignment: Alignment.center,
                    child: const Icon(Icons.image_outlined, color: _primary),
                  ),
                ),
        );
      },
    );
  }
}
