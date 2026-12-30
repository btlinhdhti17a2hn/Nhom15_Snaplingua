import 'package:material_ui/material_ui.dart';

class AuthColors {
  const AuthColors._();

  static const Color bgMint = Color(0xFFE5FFFD);
  static const Color primary = Color(0xFF0088FF);
  static const Color softBlue = Color(0xFFCCEDFF);
  static const Color darkText = Color(0xFF33313F);
  static const Color bodyText = Color(0xFF5D6470);
  static const Color hintText = Color(0xFF7B7E85);
  static const Color inputFill = Color(0xFFFAF8F8);
  static const Color disabledBtn = Color(0xFFCDCCD1);
  static const Color disabledText = Color(0xFF6B6A72);
  static const Color socialBg = Color(0xFFF0F0F0);
  static const Color linkGreen = Color(0xFF42A86B);
  static const Color trackBg = Color(0xFFF4F6F8);
  static const Color stepBadgeInactive = Color(0xFFEEEEEE);
  static const Color facebookBlue = Color(0xFF1877F2);

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFF0B7CFF),
      Color(0xFF2FA5DE),
      Color(0xFF83D99C),
      Color(0xFF1E97E8),
    ],
    stops: [0.0, 0.28, 0.54, 1.0],
  );
}

class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: AuthColors.inputFill,
        borderRadius: BorderRadius.circular(27),
      ),
      alignment: Alignment.center,
      child: TextField(
        controller: widget.controller,
        obscureText: widget.isPassword && _obscureText,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        onChanged: widget.onChanged,
        style: const TextStyle(
          fontSize: 15.5,
          color: AuthColors.darkText,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: const TextStyle(
            fontSize: 15,
            color: AuthColors.hintText,
            fontWeight: FontWeight.w500,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          suffixIcon: widget.isPassword
              ? IconButton(
                  splashRadius: 20,
                  onPressed: () => setState(() => _obscureText = !_obscureText),
                  icon: Icon(
                    _obscureText
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AuthColors.bodyText,
                    size: 22,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = onPressed != null;
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AuthColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AuthColors.disabledBtn,
          disabledForegroundColor: AuthColors.disabledText,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(27),
          ),
          textStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: isEnabled ? Colors.white : AuthColors.disabledText,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

class AuthSocialButtons extends StatelessWidget {
  const AuthSocialButtons({
    super.key,
    this.onGoogleTap,
    this.onFacebookTap,
  });

  final VoidCallback? onGoogleTap;
  final VoidCallback? onFacebookTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'hoặc tiếp tục với',
          style: TextStyle(
            fontSize: 15,
            color: AuthColors.bodyText,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SocialTile(
              onTap: onGoogleTap ?? () {},
              child: Image.asset(
                'assets/icons/google.png',
                width: 26,
                height: 26,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Text(
                  'G',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AuthColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 56),
            _SocialTile(
              onTap: onFacebookTap ?? () {},
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AuthColors.facebookBlue,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.bottomCenter,
                child: const Text(
                  'f',
                  style: TextStyle(
                    fontSize: 25,
                    height: 1.02,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SocialTile extends StatelessWidget {
  const _SocialTile({
    required this.onTap,
    required this.child,
  });

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AuthColors.socialBg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 56,
          height: 56,
          child: Center(child: child),
        ),
      ),
    );
  }
}

class SurveyBubbleHeader extends StatelessWidget {
  const SurveyBubbleHeader({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          'assets/images/mascot/survey_avatar.png',
          width: 72,
          height: 72,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => const Text(
            '🐧',
            style: TextStyle(fontSize: 48),
          ),
        ),
        const SizedBox(width: 4),
        CustomPaint(
          size: const Size(10, 16),
          painter: _BubbleTailPainter(color: AuthColors.primary),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: AuthColors.primary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 15.5,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  const _BubbleTailPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width, 0)
      ..lineTo(0, size.height / 2)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _BubbleTailPainter oldDelegate) =>
      oldDelegate.color != color;
}

class SurveyOptionTile extends StatelessWidget {
  const SurveyOptionTile({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(27),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          height: 54,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AuthColors.softBlue : AuthColors.inputFill,
            borderRadius: BorderRadius.circular(27),
            border: Border.all(
              color: isSelected ? AuthColors.primary : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: isSelected ? AuthColors.primary : AuthColors.bodyText,
            ),
          ),
        ),
      ),
    );
  }
}
