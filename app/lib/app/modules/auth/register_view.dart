import 'package:material_ui/material_ui.dart';

import 'survey_view.dart';
import 'widgets/auth_widgets.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({
    super.key,
    this.onRegisterSuccess,
    this.onGoogleTap,
    this.onFacebookTap,
  });

  final void Function(String email, String password)? onRegisterSuccess;
  final VoidCallback? onGoogleTap;
  final VoidCallback? onFacebookTap;

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool get _canSubmit {
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;
    final String confirm = _confirmPasswordController.text;
    return email.isNotEmpty && password.isNotEmpty && password == confirm;
  }

  bool get _showPasswordMismatch {
    final String confirm = _confirmPasswordController.text;
    return confirm.isNotEmpty && confirm != _passwordController.text;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() {
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;
    if (widget.onRegisterSuccess != null) {
      widget.onRegisterSuccess!(email, password);
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const SurveyView()),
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
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      SizedBox(
                        height: topPadding + 114,
                        width: double.infinity,
                        child: Padding(
                          padding: EdgeInsets.only(top: topPadding + 12),
                          child: const Center(
                            child: Text(
                              'Snaplingua',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              top: -12,
                              left: 22,
                              right: 22,
                              height: 40,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.72),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(28),
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              width: double.infinity,
                              decoration: const BoxDecoration(
                                color: AuthColors.bgMint,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(32),
                                ),
                              ),
                              padding: const EdgeInsets.fromLTRB(26, 30, 26, 32),
                              child: SafeArea(
                                top: false,
                                child: Column(
                                  children: [
                                    const Text(
                                      'Tạo tài khoản',
                                      style: TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w800,
                                        color: AuthColors.darkText,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'và bắt đầu học tập ngay hôm nay!',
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
                                      onChanged: (_) => setState(() {}),
                                    ),
                                    const SizedBox(height: 18),
                                    AuthTextField(
                                      controller: _passwordController,
                                      hintText: 'Mật khẩu',
                                      isPassword: true,
                                      textInputAction: TextInputAction.next,
                                      onChanged: (_) => setState(() {}),
                                    ),
                                    const SizedBox(height: 18),
                                    AuthTextField(
                                      controller: _confirmPasswordController,
                                      hintText: 'Nhập lại mật khẩu',
                                      isPassword: true,
                                      textInputAction: TextInputAction.done,
                                      onChanged: (_) => setState(() {}),
                                    ),
                                    if (_showPasswordMismatch) ...[
                                      const SizedBox(height: 8),
                                      const Align(
                                        alignment: Alignment.centerLeft,
                                        child: Padding(
                                          padding: EdgeInsets.only(left: 16),
                                          child: Text(
                                            'Mật khẩu nhập lại chưa khớp.',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Color(0xFFD93025),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 28),
                                    AuthSocialButtons(
                                      onGoogleTap: widget.onGoogleTap,
                                      onFacebookTap: widget.onFacebookTap,
                                    ),
                                    const Spacer(),
                                    const SizedBox(height: 36),
                                    AuthPrimaryButton(
                                      label: 'Đăng ký',
                                      onPressed:
                                          _canSubmit ? _handleRegister : null,
                                    ),
                                  ],
                                ),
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
          },
        ),
      ),
    );
  }
}
