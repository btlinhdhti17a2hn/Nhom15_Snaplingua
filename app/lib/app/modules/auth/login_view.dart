import 'package:material_ui/material_ui.dart';

import 'register_view.dart';
import 'widgets/auth_widgets.dart';
import '../../data/services/api_service.dart';
import '../home/home_view.dart';
import '../../data/services/auth_service.dart';
class LoginView extends StatefulWidget {
  const LoginView({
    super.key,
    this.onLoginSuccess,
    this.onGoToRegister,
    this.onForgotPassword,
    this.onGoogleTap,
    this.onFacebookTap,
  });

  final void Function(String email, String password)? onLoginSuccess;
  final VoidCallback? onGoToRegister;
  final VoidCallback? onForgotPassword;
  final VoidCallback? onGoogleTap;
  final VoidCallback? onFacebookTap;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_isLoading) return;
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập đầy đủ Email và Mật khẩu.'),
        ),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      await AuthService.auth('login', email, password);
      if (!mounted) return;
      if (widget.onLoginSuccess != null) {
        widget.onLoginSuccess!(email, password);
        return;
      }
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => HomeView(userId: ApiService.currentUserId ?? 0),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _handleGoToRegister() {
    if (widget.onGoToRegister != null) {
      widget.onGoToRegister!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const RegisterView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double topPadding = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AuthColors.bgMint,
      body: Container(
        decoration: const BoxDecoration(gradient: AuthColors.headerGradient),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double headerHeight = topPadding + 168;
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Stack(
                    children: [
                      Column(
                        children: [
                          SizedBox(
                            height: headerHeight,
                            width: double.infinity,
                            child: Padding(
                              padding: EdgeInsets.only(
                                top: topPadding + 42,
                                left: 32,
                                right: 170,
                              ),
                              child: const Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Snaplingua',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              decoration: const BoxDecoration(
                                color: AuthColors.bgMint,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(32),
                                ),
                              ),
                              padding: const EdgeInsets.fromLTRB(26, 30, 26, 28),
                              child: SafeArea(
                                top: false,
                                child: Column(
                                  children: [
                                    const Text(
                                      'Đăng nhập',
                                      style: TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w800,
                                        color: AuthColors.darkText,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'để tiếp tục vươn tới mục tiêu!',
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: AuthColors.bodyText,
                                      ),
                                    ),
                                    const SizedBox(height: 28),
                                    AuthTextField(
                                      controller: _emailController,
                                      hintText: 'Email',
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                    ),
                                    const SizedBox(height: 18),
                                    AuthTextField(
                                      controller: _passwordController,
                                      hintText: 'Mật khẩu',
                                      isPassword: true,
                                      textInputAction: TextInputAction.done,
                                    ),
                                    const SizedBox(height: 10),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: GestureDetector(
                                        onTap: widget.onForgotPassword ?? () {},
                                        child: const Padding(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 4,
                                            horizontal: 4,
                                          ),
                                          child: Text(
                                            'Quên mật khẩu?',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: AuthColors.bodyText,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    AuthPrimaryButton(
                                      label: _isLoading
                                          ? 'Đang đăng nhập...'
                                          : 'Đăng nhập',
                                      onPressed:
                                          _isLoading ? null : _handleLogin,
                                    ),
                                    const SizedBox(height: 36),
                                    AuthSocialButtons(
                                      onGoogleTap: widget.onGoogleTap,
                                      onFacebookTap: widget.onFacebookTap,
                                    ),
                                    const Spacer(),
                                    const SizedBox(height: 28),
                                    Wrap(
                                      alignment: WrapAlignment.center,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        const Text(
                                          'Chưa có tài khoản? ',
                                          style: TextStyle(
                                            fontSize: 15,
                                            color: AuthColors.bodyText,
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: _handleGoToRegister,
                                          child: const Text(
                                            'Đăng ký ngay!',
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: AuthColors.linkGreen,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Positioned(
                        top: topPadding + 14,
                        right: 18,
                        child: IgnorePointer(
                          child: Image.asset(
                            'assets/images/mascot/login_hello.png',
                            height: 186,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const SizedBox(
                              height: 160,
                              child: Center(
                                child: Text('🐧', style: TextStyle(fontSize: 96)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
