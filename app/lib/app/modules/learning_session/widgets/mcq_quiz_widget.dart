import 'package:material_ui/material_ui.dart';

import '../../../data/models/learning_word_model.dart';

class McqQuizWidget extends StatelessWidget {
  const McqQuizWidget({
    super.key,
    required this.question,
    required this.selectedIndex,
    required this.onOptionSelected,
    this.onSpeak,
    this.answered = false,
  });

  final QuizQuestion question;
  final int? selectedIndex;
  final ValueChanged<int> onOptionSelected;
  final VoidCallback? onSpeak;
  final bool answered;

  static const Color _primary = Color(0xFF0088FF);
  static const Color _tileBg = Color(0xFFD0ECFF);
  static const Color _darkText = Color(0xFF33313F);
  static const Color _correctColor = Color(0xFF22C55E);
  static const Color _wrongColor = Color(0xFFEF4444);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const Spacer(flex: 2),
          Text(
            question.word,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            question.ipa,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              color: Color(0xFF5A5B6B),
            ),
          ),
          const SizedBox(height: 20),
          Material(
            color: _primary,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onSpeak ?? () {},
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 56,
                height: 56,
                child: Icon(
                  Icons.volume_up_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
          ),
          const Spacer(flex: 2),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: question.options.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.55,
            ),
            itemBuilder: (context, index) {
              final bool isSelected = selectedIndex == index;
              Color bgColor = isSelected ? _primary : _tileBg;
              Color textColor = isSelected ? Colors.white : _darkText;

              if (answered) {
                if (index == question.correctIndex) {
                  bgColor = _correctColor;
                  textColor = Colors.white;
                } else if (isSelected) {
                  bgColor = _wrongColor;
                  textColor = Colors.white;
                }
              }

              return Material(
                color: bgColor,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  onTap: answered ? null : () => onOptionSelected(index),
                  borderRadius: BorderRadius.circular(18),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        question.options[index],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const Spacer(flex: 1),
        ],
      ),
    );
  }
}
