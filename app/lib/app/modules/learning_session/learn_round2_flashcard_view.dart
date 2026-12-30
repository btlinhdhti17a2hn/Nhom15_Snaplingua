import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../data/models/learning_word_model.dart';
import 'learn_round3_intro_view.dart';

class LearnRound2FlashcardView extends StatefulWidget {
  const LearnRound2FlashcardView({
    super.key,
    this.words = LearningWord.sample15,
    this.onCompleted,
    this.onSpeakWord,
  });

  final List<LearningWord> words;
  final VoidCallback? onCompleted;
  final ValueChanged<LearningWord>? onSpeakWord;

  @override
  State<LearnRound2FlashcardView> createState() =>
      _LearnRound2FlashcardViewState();
}

class _LearnRound2FlashcardViewState extends State<LearnRound2FlashcardView>
    with SingleTickerProviderStateMixin {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _cardColor = Color(0xFFD0ECFF);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _amber = Color(0xFFF6B93B);
  static const Color _darkText = Color(0xFF1F2937);

  late final AnimationController _flipController;
  late List<LearningWord> _queue;
  int _completedCount = 0;
  bool _isBackVisible = false;

  int get _total => widget.words.length;

  @override
  void initState() {
    super.initState();
    _queue = List<LearningWord>.from(widget.words);
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    if (_isBackVisible) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() => _isBackVisible = !_isBackVisible);
  }

  void _resetFlip() {
    _flipController.value = 0;
    _isBackVisible = false;
  }

  void _handleRemembered() {
    if (_queue.isEmpty) return;
    _resetFlip();
    setState(() {
      _queue.removeAt(0);
      _completedCount++;
    });

    if (_queue.isEmpty) {
      if (widget.onCompleted != null) {
        widget.onCompleted!();
        return;
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => const LearnRound3IntroView(),
        ),
      );
    }
  }

  void _handleNotYet() {
    if (_queue.isEmpty) return;
    _resetFlip();
    setState(() {
      final LearningWord current = _queue.removeAt(0);
      _queue.add(current);
    });
  }

  @override
  Widget build(BuildContext context) {
    final LearningWord? current = _queue.isEmpty ? null : _queue.first;
    final int displayIndex =
        _total == 0 ? 0 : (_completedCount + 1).clamp(1, _total);

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader('$displayIndex/$_total'),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: current == null
                      ? const SizedBox.shrink()
                      : GestureDetector(
                          onTap: _toggleFlip,
                          child: AnimatedBuilder(
                            animation: _flipController,
                            builder: (context, _) {
                              final double angle =
                                  _flipController.value * math.pi;
                              final bool showBack = angle > math.pi / 2;
                              return Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, 0.001)
                                  ..rotateY(angle),
                                child: showBack
                                    ? Transform(
                                        alignment: Alignment.center,
                                        transform: Matrix4.identity()
                                          ..rotateY(math.pi),
                                        child: _buildBackCard(current),
                                      )
                                    : _buildFrontCard(current),
                              );
                            },
                          ),
                        ),
                ),
              ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String progressLabel) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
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
            progressLabel,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: _darkText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrontCard(LearningWord word) {
    return Container(
      width: double.infinity,
      height: 368,
      padding: const EdgeInsets.all(28),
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
              fontSize: 38,
              fontWeight: FontWeight.w900,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            word.ipa,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 20),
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
        ],
      ),
    );
  }

  Widget _buildBackCard(LearningWord word) {
    return Container(
      width: double.infinity,
      height: 368,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            word.meaningVi,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'VD: ${word.exampleEn}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 19,
              height: 1.4,
              color: _darkText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _handleNotYet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _amber,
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
                  child: const Text('Chưa nhớ'),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _handleRemembered,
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
                  child: const Text('Đã nhớ'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
