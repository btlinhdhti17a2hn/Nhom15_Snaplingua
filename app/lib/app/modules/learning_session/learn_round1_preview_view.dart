import 'package:material_ui/material_ui.dart';

import '../../data/models/learning_word_model.dart';
import 'learn_round2_flashcard_view.dart';

class LearnRound1PreviewView extends StatefulWidget {
  const LearnRound1PreviewView({
    super.key,
    this.words = LearningWord.sample15,
    this.onStartRound2,
    this.onSpeakWord,
  });

  final List<LearningWord> words;
  final VoidCallback? onStartRound2;
  final ValueChanged<LearningWord>? onSpeakWord;

  @override
  State<LearnRound1PreviewView> createState() => _LearnRound1PreviewViewState();
}

class _LearnRound1PreviewViewState extends State<LearnRound1PreviewView> {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _cardColor = Color(0xFFD0ECFF);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _disabledBg = Color(0xFFD1CFD6);
  static const Color _disabledText = Color(0xFF6B7280);
  static const Color _darkText = Color(0xFF1F2937);

  final PageController _pageController = PageController();
  int _currentIndex = 0;
  bool _reachedEnd = false;

  @override
  void initState() {
    super.initState();
    _reachedEnd = widget.words.length <= 1;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    if (index < 0 || index >= widget.words.length) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void _openRound2() {
    if (widget.onStartRound2 != null) {
      widget.onStartRound2!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LearnRound2FlashcardView(
          words: widget.words,
          onSpeakWord: widget.onSpeakWord,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int total = widget.words.length;

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${total == 0 ? 0 : _currentIndex + 1}/$total',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: _darkText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 368,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        PageView.builder(
                          controller: _pageController,
                          physics: const BouncingScrollPhysics(),
                          itemCount: total,
                          onPageChanged: (index) {
                            setState(() {
                              _currentIndex = index;
                              if (index == total - 1) {
                                _reachedEnd = true;
                              }
                            });
                          },
                          itemBuilder: (context, index) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 28),
                            child: _buildWordCard(widget.words[index]),
                          ),
                        ),
                        if (_currentIndex > 0)
                          Positioned(
                            left: 10,
                            child: _buildNavArrow(
                              icon: Icons.chevron_left_rounded,
                              onTap: () => _goToPage(_currentIndex - 1),
                              tooltip: 'Từ trước',
                            ),
                          ),
                        if (_currentIndex < total - 1)
                          Positioned(
                            right: 10,
                            child: _buildNavArrow(
                              icon: Icons.chevron_right_rounded,
                              onTap: () => _goToPage(_currentIndex + 1),
                              tooltip: 'Từ tiếp theo',
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
      child: Row(
        children: [
          Material(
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
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Học từ mới',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: _darkText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordCard(LearningWord word) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            word.word,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 14),
          Material(
            color: _primary,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: () {
                if (widget.onSpeakWord != null) {
                  widget.onSpeakWord!(word);
                  return;
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Phát âm: ${word.word} ${word.ipa}')),
                );
              },
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 42,
                height: 42,
                child: Icon(
                  Icons.volume_up_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            word.ipa,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: _darkText),
          ),
          const SizedBox(height: 4),
          Text(
            word.meaningVi,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: _darkText),
          ),
          const SizedBox(height: 6),
          Text(
            'VD: ${word.exampleEn}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              height: 1.4,
              color: _darkText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavArrow({
    required IconData icon,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 1.5,
      shadowColor: Colors.black12,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 28, color: _darkText),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _reachedEnd ? _openRound2 : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              disabledBackgroundColor: _disabledBg,
              foregroundColor: Colors.white,
              disabledForegroundColor: _disabledText,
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
            child: const Text('Kiểm tra lại bằng Flashcard'),
          ),
        ),
      ),
    );
  }
}
