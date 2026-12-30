import 'package:material_ui/material_ui.dart';

/// Letter-scramble word builder quiz matching the Figma mockup:
/// placed tiles sit on the dashed baseline while bank slots leave empty gaps.
class LetterScrambleWidget extends StatelessWidget {
  const LetterScrambleWidget({
    super.key,
    required this.hintVi,
    required this.targetLength,
    required this.letters,
    required this.selectedIndices,
    required this.onPickLetter,
    required this.onRemovePlacedAt,
    this.locked = false,
  });

  final String hintVi;
  final int targetLength;
  final List<String> letters;

  /// Indices into [letters] in the order placed by the user.
  final List<int> selectedIndices;

  final ValueChanged<int> onPickLetter;
  final ValueChanged<int> onRemovePlacedAt;
  final bool locked;

  static const Color _tileBg = Color(0xFFD0ECFF);
  static const Color _darkText = Color(0xFF33313F);
  static const Color _lineColor = Color(0xFFB5BDC7);

  @override
  Widget build(BuildContext context) {
    final Set<int> usedIndices = selectedIndices.toSet();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 22),
          const Text(
            'Sắp xếp lại thành từ có nghĩa',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 26),
          Text(
            hintVi,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 36),
          // Answer slots baseline
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 5,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: List.generate(targetLength, (slotIndex) {
              final bool hasLetter = slotIndex < selectedIndices.length;
              if (hasLetter) {
                final int letterIdx = selectedIndices[slotIndex];
                return GestureDetector(
                  onTap: locked ? null : () => onRemovePlacedAt(slotIndex),
                  child: Container(
                    width: 34,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _tileBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      letters[letterIdx],
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _darkText,
                      ),
                    ),
                  ),
                );
              }
              return Container(
                width: 20,
                height: 24,
                alignment: Alignment.bottomCenter,
                child: Container(
                  height: 2,
                  width: 18,
                  color: _lineColor,
                ),
              );
            }),
          ),
          const SizedBox(height: 44),
          // Shuffled letter bank preserving empty slot gaps when picked.
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 12,
            children: List.generate(letters.length, (index) {
              final bool isUsed = usedIndices.contains(index);
              if (isUsed) {
                return const SizedBox(width: 36, height: 48);
              }
              return Material(
                color: _tileBg,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: locked ? null : () => onPickLetter(index),
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 36,
                    height: 48,
                    child: Center(
                      child: Text(
                        letters[index],
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: _darkText,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
