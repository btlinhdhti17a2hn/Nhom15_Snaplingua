import 'package:material_ui/material_ui.dart';

import '../auth/login_view.dart';
import '../auth/register_view.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({
    super.key,
    this.onLogin,
    this.onRegister,
  });

  final VoidCallback? onLogin;
  final VoidCallback? onRegister;

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _dotInactive = Color(0xFFCDCCD1);
  static const Color _darkText = Color(0xFF33313F);
  static const Color _loginBtnBg = Color(0xFFD0EBFC);

  static const List<_OnboardingPageData> _pages = [
    _OnboardingPageData(
      imagePath: 'assets/images/mascot/onboarding_1.png',
      firstLine: 'Chụp ảnh',
      secondLine: 'học từ vựng',
      firstLineIsPrimary: false,
      description:
          'Chụp hoặc chọn ảnh, SnapLingua tự phát hiện vật thể và gợi ý từ, '
          'phát âm, nghĩa, ví dụ. Chọn từ muốn lưu và gán chủ đề.',
    ),
    _OnboardingPageData(
      imagePath: 'assets/images/mascot/onboarding_2.png',
      firstLine: 'Học tập',
      secondLine: 'mọi lúc, mọi nơi',
      firstLineIsPrimary: false,
      description:
          'Không tiện học phát âm ở nơi đông người? Không có thời gian để '
          'hoàn thành bài học dài? Chúng tôi luôn có lựa chọn khác cho bạn!',
    ),
    _OnboardingPageData(
      imagePath: 'assets/images/mascot/onboarding_3.png',
      firstLine: 'Học cùng nhau',
      secondLine: 'để bền bỉ mỗi ngày',
      firstLineIsPrimary: true,
      description:
          'Tham gia nhóm để cùng đặt mục tiêu, chia sẻ ảnh nhận diện và học '
          'từ vựng với bạn bè.',
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),
            _buildIndicatorBar(),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  return _buildPage(
                    _pages[index],
                    isLastPage: index == _pages.length - 1,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicatorBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (index) {
        final bool isActive = index == _currentPage;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _goToPage(index),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              width: isActive ? 54 : 10,
              height: 10,
              decoration: BoxDecoration(
                color: isActive ? _primary : _dotInactive,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildPage(_OnboardingPageData page, {required bool isLastPage}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Expanded(
            flex: 6,
            child: Center(
              child: Image.asset(
                page.imagePath,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Text('🐧', style: TextStyle(fontSize: 120)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            page.firstLine,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              height: 1.25,
              color: page.firstLineIsPrimary ? _primary : _darkText,
            ),
          ),
          Text(
            page.secondLine,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              height: 1.25,
              color: page.firstLineIsPrimary ? _darkText : _primary,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 92,
            child: Text(
              page.description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14.5,
                height: 1.55,
                color: _darkText,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 52,
            child: isLastPage ? _buildAuthButtons() : null,
          ),
          const SizedBox(height: 36),
        ],
      ),
    );
  }

  Widget _buildAuthButtons() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: widget.onLogin ??
                  () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const LoginView(),
                        ),
                      ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _loginBtnBg,
                foregroundColor: _primary,
                elevation: 0,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Đăng nhập'),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: widget.onRegister ??
                  () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const RegisterView(),
                        ),
                      ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Đăng ký'),
            ),
          ),
        ),
      ],
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.imagePath,
    required this.firstLine,
    required this.secondLine,
    required this.firstLineIsPrimary,
    required this.description,
  });

  final String imagePath;
  final String firstLine;
  final String secondLine;
  final bool firstLineIsPrimary;
  final String description;
}
