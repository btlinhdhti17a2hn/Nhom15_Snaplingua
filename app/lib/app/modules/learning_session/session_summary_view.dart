import 'package:material_ui/material_ui.dart';

import '../../data/models/learning_word_model.dart';

/// Walks through Round 4 completion, Monthly Reward, and Daily Reward.
class SessionSummaryView extends StatefulWidget {
  const SessionSummaryView({
    super.key,
    this.rewards = const SessionRewardsData(accuracyPercent: 85),
    this.onDone,
  });

  final SessionRewardsData rewards;
  final VoidCallback? onDone;

  @override
  State<SessionSummaryView> createState() => _SessionSummaryViewState();
}

class _SessionSummaryViewState extends State<SessionSummaryView> {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _indigoText = Color(0xFF4347A6);
  static const Color _cardBorder = Color(0xFF4BA3F2);

  int _step = 0;

  void _nextStep() {
    if (_step < 2) {
      setState(() => _step++);
      return;
    }
    if (widget.onDone != null) {
      widget.onDone!();
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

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
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: _buildCurrentStep(),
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
                    onPressed: _nextStep,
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

  Widget _buildCurrentStep() {
    switch (_step) {
      case 0:
        return _buildCompletionStep();
      case 1:
        return _buildRewardsStep(widget.rewards.monthlyRewards);
      default:
        return _buildRewardsStep(widget.rewards.dailyRewards);
    }
  }

  Widget _buildCompletionStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Chúc mừng bạn đã\nhoàn thành bài học!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w800,
            height: 1.28,
            color: _darkText,
          ),
        ),
        const SizedBox(height: 24),
        Image.asset(
          'assets/images/items/sticker_love.png',
          width: 220,
          height: 220,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          errorBuilder: (_, _, _) =>
              const Text('🎉', style: TextStyle(fontSize: 96)),
        ),
        const SizedBox(height: 18),
        Text(
          'Bạn đã trả lời đúng ${widget.rewards.accuracyPercent}%',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF374151),
          ),
        ),
      ],
    );
  }

  Widget _buildRewardsStep(List<RewardItem> items) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Chúc mừng\nbạn đã nhận được',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w800,
            height: 1.28,
            color: _darkText,
          ),
        ),
        const SizedBox(height: 26),
        if (items.length == 1)
          SizedBox(
            width: 196,
            child: _buildRewardCard(items.first),
          )
        else
          Row(
            children: List.generate(items.length, (index) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: index == 0 ? 0 : 7,
                    right: index == items.length - 1 ? 0 : 7,
                  ),
                  child: _buildRewardCard(items[index]),
                ),
              );
            }),
          ),
      ],
    );
  }

  Widget _buildRewardCard(RewardItem item) {
    return Container(
      constraints: const BoxConstraints(minHeight: 108),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder, width: 1.3),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFF3FBFF),
            Color(0xFFD9F3FF),
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            item.imageAsset,
            width: 62,
            height: 62,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, _, _) =>
                const Icon(Icons.card_giftcard_rounded, size: 48),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.amountLabel,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    height: 1.0,
                    color: _indigoText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                    color: _indigoText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
