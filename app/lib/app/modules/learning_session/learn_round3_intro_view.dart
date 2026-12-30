import 'package:material_ui/material_ui.dart';

import 'quiz_view.dart';

class LearnRound3IntroView extends StatelessWidget {
  const LearnRound3IntroView({
    super.key,
    this.onContinue,
  });

  final VoidCallback? onContinue;

  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _darkText = Color(0xFF1F2937);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Material(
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
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Kiểm tra\nlần cuối nhé!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                        color: _darkText,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Image.asset(
                      'assets/images/mascot/onboarding_1.png',
                      width: 240,
                      height: 240,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (_, _, _) => const Text(
                        '🐧',
                        style: TextStyle(fontSize: 120),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      if (onContinue != null) {
                        onContinue!();
                        return;
                      }
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => const QuizView(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Tiếp tục'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
