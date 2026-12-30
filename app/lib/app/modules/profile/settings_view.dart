import 'package:material_ui/material_ui.dart';

import '../../core/widgets/custom_app_bar.dart';
import '../../data/services/api_service.dart';
import '../home/notifications_view.dart';
import '../onboarding/onboarding_view.dart';
import 'change_password_view.dart';
import 'daily_goal_view.dart';
import 'edit_profile_view.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({
    super.key,
    this.userId,
    this.displayName = '',
    this.avatarAsset,
    this.avatarUrl,
    this.dailyNewGoal = 15,
    this.dailyReviewGoal = 30,
    this.onNotificationsTap,
    this.onGuideTap,
    this.onLogout,
  });

  final int? userId;
  final String displayName;
  final String? avatarAsset;
  final String? avatarUrl;
  final int dailyNewGoal;
  final int dailyReviewGoal;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onGuideTap;
  final VoidCallback? onLogout;

  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _borderColor = Color(0xFF1F95FF);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _logoutRed = Color(0xFFE55050);

  void _confirmLogout(BuildContext context) {
    showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Đăng xuất',
          style: TextStyle(fontWeight: FontWeight.w800, color: _darkText),
        ),
        content: const Text('Bạn có chắc muốn đăng xuất khỏi tài khoản không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _logoutRed,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    ).then((confirmed) {
      if (confirmed != true || !context.mounted) return;
      ApiService.clearSession();
      if (onLogout != null) {
        onLogout!();
        return;
      }
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const OnboardingView()),
        (route) => false,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          children: [
            const CustomAppBar(title: 'Cài đặt'),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  _buildSettingTile(
                    label: 'Mục tiêu',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DailyGoalView(
                          userId: userId,
                          initialNewGoal: dailyNewGoal,
                          initialReviewGoal: dailyReviewGoal,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    label: 'Cập nhật hồ sơ',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => EditProfileView(
                          userId: userId,
                          initialName: displayName,
                          avatarAsset: avatarAsset,
                          avatarUrl: avatarUrl,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    label: 'Đổi mật khẩu',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ChangePasswordView(userId: userId),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    label: 'Thông báo',
                    onTap: onNotificationsTap ??
                        () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    NotificationsView(userId: userId),
                              ),
                            ),
                  ),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    label: 'Hướng dẫn sử dụng',
                    onTap: onGuideTap ??
                        () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Hướng dẫn sử dụng sẽ được cập nhật sớm.',
                              ),
                            ),
                          );
                        },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => _confirmLogout(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _logoutRed,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                      child: const Text('ĐĂNG XUẤT'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _borderColor, width: 1.3),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFFF3FBFF),
                Color(0xFFE6F5FF),
              ],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: _darkText,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 24,
                color: _darkText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
