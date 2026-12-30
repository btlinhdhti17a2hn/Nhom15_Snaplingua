import 'package:material_ui/material_ui.dart';

import '../../data/models/learning_word_model.dart';
import 'session_summary_view.dart';
import 'widgets/letter_scramble_widget.dart';
import 'widgets/matching_quiz_widget.dart';
import 'widgets/mcq_quiz_widget.dart';

/// Shared quiz flow used by both **Round 3** and **Review (Ôn tập ngay)**.
class QuizView extends StatefulWidget {
  const QuizView({
    super.key,
    this.questions = QuizQuestion.sampleRound3,
    this.initialStepOffset = 0,
    this.displayTotalSteps,
    this.onFinish,
  });

  final List<QuizQuestion> questions;

  /// Optional offset for displaying progress in longer sessions (e.g. `4/10`).
  final int initialStepOffset;
  final int? displayTotalSteps;

  final ValueChanged<int>? onFinish;

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _disabledBg = Color(0xFFD1CFD6);
  static const Color _disabledText = Color(0xFF6B7280);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _correctColor = Color(0xFF22C55E);
  static const Color _wrongColor = Color(0xFFEF4444);

  int _index = 0;
  int _correctCount = 0;

  // Per-question state
  int? _mcqSelected;
  bool _matchingDone = false;
  bool _matchingHadMistake = false;
  List<int> _scrambleSelected = [];
  bool _checked = false;
  bool _lastAnswerCorrect = false;

  QuizQuestion get _current => widget.questions[_index];

  bool get _canPressBottomButton {
    if (_checked) return true;
    switch (_current.type) {
      case QuizType.mcq:
        return _mcqSelected != null;
      case QuizType.matching:
        return _matchingDone;
      case QuizType.letterScramble:
        return _scrambleSelected.length == (_current.answerWord?.length ?? 0);
    }
  }

  String get _bottomButtonLabel {
    if (_current.type == QuizType.matching) return 'Tiếp tục';
    return _checked ? 'Tiếp tục' : 'Kiểm tra';
  }

  void _resetQuestionState() {
    _mcqSelected = null;
    _matchingDone = false;
    _matchingHadMistake = false;
    _scrambleSelected = [];
    _checked = false;
    _lastAnswerCorrect = false;
  }

  void _handleBottomAction() {
    if (_current.type == QuizType.matching) {
      if (!_matchingHadMistake) _correctCount++;
      _goNext();
      return;
    }

    if (!_checked) {
      bool isCorrect = false;
      if (_current.type == QuizType.mcq) {
        isCorrect = _mcqSelected == _current.correctIndex;
      } else if (_current.type == QuizType.letterScramble) {
        final String built = _scrambleSelected
            .map((i) => _current.scrambledLetters[i])
            .join();
        isCorrect =
            built.toUpperCase() == (_current.answerWord ?? '').toUpperCase();
      }
      setState(() {
        _checked = true;
        _lastAnswerCorrect = isCorrect;
        if (isCorrect) _correctCount++;
      });
      return;
    }

    _goNext();
  }

  void _goNext() {
    if (_index < widget.questions.length - 1) {
      setState(() {
        _index++;
        _resetQuestionState();
      });
      return;
    }

    final int accuracy = widget.questions.isEmpty
        ? 100
        : ((_correctCount / widget.questions.length) * 100).round();

    if (widget.onFinish != null) {
      widget.onFinish!(accuracy);
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SessionSummaryView(
          rewards: SessionRewardsData(accuracyPercent: accuracy),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int currentStep = _index + 1 + widget.initialStepOffset;
    final int totalSteps = widget.displayTotalSteps ?? widget.questions.length;

    return Scaffold(
      backgroundColor: _bgColor,
      body: Column(
        children: [
          _buildProgressHeader(currentStep, totalSteps),
          Expanded(child: _buildCurrentQuiz()),
          if (_checked && _current.type != QuizType.matching)
            _buildFeedbackBanner(),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildProgressHeader(int currentStep, int totalSteps) {
    final double ratio =
        totalSteps <= 0 ? 0 : (currentStep / totalSteps).clamp(0.0, 1.0);

    return Container(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 22, 14),
          child: Row(
            children: [
              Material(
                color: const Color(0xFFF6F6F9),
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
              const SizedBox(width: 14),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final double width = constraints.maxWidth;
                    const double badgeSize = 26;
                    final double fillWidth =
                        (width * ratio).clamp(badgeSize, width);

                    return SizedBox(
                      height: badgeSize,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Container(
                            height: 12,
                            width: width,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            child: Container(
                              width: badgeSize,
                              height: badgeSize,
                              decoration: const BoxDecoration(
                                color: Color(0xFFECEEF2),
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '$totalSteps',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            height: 12,
                            width: fillWidth,
                            decoration: BoxDecoration(
                              color: _primary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          Positioned(
                            left: fillWidth - badgeSize,
                            child: Container(
                              width: badgeSize,
                              height: badgeSize,
                              decoration: const BoxDecoration(
                                color: _primary,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '$currentStep',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentQuiz() {
    switch (_current.type) {
      case QuizType.mcq:
        return McqQuizWidget(
          question: _current,
          selectedIndex: _mcqSelected,
          answered: _checked,
          onOptionSelected: (i) => setState(() => _mcqSelected = i),
          onSpeak: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Phát âm: ${_current.word} ${_current.ipa}'),
              ),
            );
          },
        );
      case QuizType.matching:
        return MatchingQuizWidget(
          pairs: _current.pairs,
          onMistake: () => _matchingHadMistake = true,
          onAllMatched: () => setState(() => _matchingDone = true),
        );
      case QuizType.letterScramble:
        return LetterScrambleWidget(
          hintVi: _current.hintVi ?? '',
          targetLength: _current.answerWord?.length ?? 0,
          letters: _current.scrambledLetters,
          selectedIndices: _scrambleSelected,
          locked: _checked,
          onPickLetter: (i) {
            if (_scrambleSelected.length >= (_current.answerWord?.length ?? 0)) {
              return;
            }
            setState(() {
              _scrambleSelected = [..._scrambleSelected, i];
            });
          },
          onRemovePlacedAt: (slotIdx) {
            setState(() {
              _scrambleSelected = List<int>.from(_scrambleSelected)
                ..removeAt(slotIdx);
            });
          },
        );
    }
  }

  Widget _buildFeedbackBanner() {
    final Color color = _lastAnswerCorrect ? _correctColor : _wrongColor;
    final String text = _lastAnswerCorrect
        ? 'Chính xác!'
        : _current.type == QuizType.mcq
            ? 'Đáp án đúng: ${_current.options[_current.correctIndex]}'
            : 'Đáp án đúng: ${_current.answerWord}';

    return Container(
      width: double.infinity,
      color: color.withValues(alpha: 0.14),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
      child: Row(
        children: [
          Icon(
            _lastAnswerCorrect
                ? Icons.check_circle_rounded
                : Icons.cancel_rounded,
            color: color,
            size: 22,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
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
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _canPressBottomButton ? _handleBottomAction : null,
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
            child: Text(_bottomButtonLabel),
          ),
        ),
      ),
    );
  }
}
