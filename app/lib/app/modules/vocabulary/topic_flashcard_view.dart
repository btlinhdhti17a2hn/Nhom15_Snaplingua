import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'vocabulary_view.dart';

/// Màn hình Flashcard cho mục Từ vựng theo đúng thiết kế Figma:
/// - "Từ vựng: Flashcard" (mặt trước: từ, IPA, nút loa, nút Quay lại / Tiếp tục)
/// - "Học từ mới: vòng 5" (mặt sau: nghĩa, ví dụ, gợi ý vuốt trái/phải)
class TopicFlashcardView extends StatefulWidget {
  const TopicFlashcardView({
    super.key,
    required this.words,
    this.initialIndex = 0,
    this.onSpeakWord,
  });

  final List<VocabularyWordItem> words;
  final int initialIndex;
  final ValueChanged<VocabularyWordItem>? onSpeakWord;

  @override
  State<TopicFlashcardView> createState() => _TopicFlashcardViewState();
}

class _TopicFlashcardViewState extends State<TopicFlashcardView> {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _cardColor = Color(0xFFD0ECFF);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _subText = Color(0xFF6B7280);

  late final PageController _pageController;
  late int _currentIndex;
  final Set<int> _flippedIndices = <int>{};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.words.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, widget.words.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool get _isCurrentFlipped => _flippedIndices.contains(_currentIndex);

  void _toggleFlip(int index) {
    setState(() {
      if (_flippedIndices.contains(index)) {
        _flippedIndices.remove(index);
      } else {
        _flippedIndices.add(index);
      }
    });
  }

  void _goToPage(int index) {
    if (index < 0 || index >= widget.words.length) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final int total = widget.words.length;
    final String counter = total == 0 ? '0/0' : '${_currentIndex + 1}/$total';

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(context, counter),
            Expanded(
              child: total == 0
                  ? const Center(
                      child: Text(
                        'Chưa có từ vựng nào để ôn tập.',
                        style: TextStyle(fontSize: 15, color: _subText),
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 24,
                          child: AnimatedOpacity(
                            opacity: _isCurrentFlipped ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 180),
                            child: const Text(
                              'Vuốt sang phải hoặc trái để sang từ vựng khác',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontStyle: FontStyle.italic,
                                color: _subText,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 300,
                          child: PageView.builder(
                            controller: _pageController,
                            physics: const BouncingScrollPhysics(),
                            itemCount: total,
                            onPageChanged: (index) {
                              setState(() => _currentIndex = index);
                            },
                            itemBuilder: (context, index) {
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 24),
                                child: _FlippableWordCard(
                                  word: widget.words[index],
                                  isFlipped: _flippedIndices.contains(index),
                                  cardColor: _cardColor,
                                  primaryColor: _primary,
                                  darkText: _darkText,
                                  onTap: () => _toggleFlip(index),
                                  onSpeak: () =>
                                      widget.onSpeakWord?.call(
                                        widget.words[index],
                                      ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 22),
                        _buildNavButtons(total),
                      ],
                    ),
            ),
            _buildBottomBar(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String counter) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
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
          Text(
            counter,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _darkText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavButtons(int total) {
    final bool hasPrev = _currentIndex > 0;
    final bool hasNext = _currentIndex < total - 1;
    if (!hasPrev && !hasNext) {
      return const SizedBox(height: 42);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (hasPrev)
          _buildPillButton(
            label: 'Quay lại',
            onPressed: () => _goToPage(_currentIndex - 1),
          ),
        if (hasPrev && hasNext) const SizedBox(width: 14),
        if (hasNext)
          _buildPillButton(
            label: 'Tiếp tục',
            onPressed: () => _goToPage(_currentIndex + 1),
          ),
      ],
    );
  }

  Widget _buildPillButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _primary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () => Navigator.of(context).maybePop(),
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
            child: const Text('Hoàn thành'),
          ),
        ),
      ),
    );
  }
}

class _FlippableWordCard extends StatelessWidget {
  const _FlippableWordCard({
    required this.word,
    required this.isFlipped,
    required this.cardColor,
    required this.primaryColor,
    required this.darkText,
    required this.onTap,
    required this.onSpeak,
  });

  final VocabularyWordItem word;
  final bool isFlipped;
  final Color cardColor;
  final Color primaryColor;
  final Color darkText;
  final VoidCallback onTap;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: isFlipped ? math.pi : 0.0),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        builder: (context, angle, _) {
          final bool showBack = angle > math.pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle),
            child: showBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: _buildBackFace(),
                  )
                : _buildFrontFace(),
          );
        },
      ),
    );
  }

  Widget _buildFrontFace() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            word.headword,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: darkText,
            ),
          ),
          if (word.ipa != null && word.ipa!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              word.ipa!.trim(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w500,
                color: darkText.withValues(alpha: 0.78),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Material(
            color: primaryColor,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onSpeak,
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  Icons.volume_up_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackFace() {
    final String meaning = (word.meaningVi ?? '').trim();
    final String example = (word.exampleEn ?? '').trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            meaning.isEmpty ? 'Chưa có nghĩa' : meaning,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: darkText,
            ),
          ),
          if (example.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'VD: $example',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                height: 1.4,
                fontWeight: FontWeight.w500,
                color: darkText.withValues(alpha: 0.85),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
