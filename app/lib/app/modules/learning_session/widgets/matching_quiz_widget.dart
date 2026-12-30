import 'package:material_ui/material_ui.dart';

import '../../../data/models/learning_word_model.dart';

/// Two-column word matching quiz matching the Figma mockup:
/// matched pairs disappear leaving empty spaces in place.
class MatchingQuizWidget extends StatefulWidget {
  const MatchingQuizWidget({
    super.key,
    required this.pairs,
    required this.onAllMatched,
    this.onMistake,
  });

  final List<MatchingPair> pairs;
  final VoidCallback onAllMatched;
  final VoidCallback? onMistake;

  @override
  State<MatchingQuizWidget> createState() => _MatchingQuizWidgetState();
}

class _MatchingQuizWidgetState extends State<MatchingQuizWidget> {
  static const Color _primary = Color(0xFF0088FF);
  static const Color _tileBg = Color(0xFFD0ECFF);
  static const Color _wrongBg = Color(0xFFFCA5A5);
  static const Color _darkText = Color(0xFF33313F);

  late List<_MatchTile> _leftTiles;
  late List<_MatchTile> _rightTiles;
  final Set<String> _matchedIds = {};
  int? _selectedLeftIndex;
  int? _selectedRightIndex;
  bool _isShowingWrong = false;

  @override
  void initState() {
    super.initState();
    _initTiles();
  }

  @override
  void didUpdateWidget(covariant MatchingQuizWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pairs != widget.pairs) {
      _initTiles();
    }
  }

  void _initTiles() {
    _matchedIds.clear();
    _selectedLeftIndex = null;
    _selectedRightIndex = null;
    _isShowingWrong = false;
    _leftTiles = widget.pairs
        .map((p) => _MatchTile(pairId: p.id, label: p.leftText))
        .toList();
    // Shuffle deterministically so matching stays clear & predictable.
    final List<_MatchTile> rights = widget.pairs
        .map((p) => _MatchTile(pairId: p.id, label: p.rightText))
        .toList();
    if (rights.length > 1) {
      _rightTiles = [
        ...rights.sublist(1),
        rights.first,
      ];
    } else {
      _rightTiles = rights;
    }
  }

  void _onTapLeft(int index) {
    if (_isShowingWrong || _matchedIds.contains(_leftTiles[index].pairId)) {
      return;
    }
    setState(() {
      _selectedLeftIndex = _selectedLeftIndex == index ? null : index;
    });
    _checkMatch();
  }

  void _onTapRight(int index) {
    if (_isShowingWrong || _matchedIds.contains(_rightTiles[index].pairId)) {
      return;
    }
    setState(() {
      _selectedRightIndex = _selectedRightIndex == index ? null : index;
    });
    _checkMatch();
  }

  Future<void> _checkMatch() async {
    if (_selectedLeftIndex == null || _selectedRightIndex == null) return;
    final _MatchTile left = _leftTiles[_selectedLeftIndex!];
    final _MatchTile right = _rightTiles[_selectedRightIndex!];

    if (left.pairId == right.pairId) {
      setState(() {
        _matchedIds.add(left.pairId);
        _selectedLeftIndex = null;
        _selectedRightIndex = null;
      });
      if (_matchedIds.length == widget.pairs.length) {
        widget.onAllMatched();
      }
      return;
    }

    widget.onMistake?.call();
    setState(() => _isShowingWrong = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    setState(() {
      _isShowingWrong = false;
      _selectedLeftIndex = null;
      _selectedRightIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 16),
        itemCount: _leftTiles.length,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final _MatchTile left = _leftTiles[index];
          final _MatchTile right = _rightTiles[index];
          return Row(
            children: [
              Expanded(
                child: _buildTile(
                  tile: left,
                  isSelected: _selectedLeftIndex == index,
                  isMatched: _matchedIds.contains(left.pairId),
                  isWrong: _isShowingWrong && _selectedLeftIndex == index,
                  onTap: () => _onTapLeft(index),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTile(
                  tile: right,
                  isSelected: _selectedRightIndex == index,
                  isMatched: _matchedIds.contains(right.pairId),
                  isWrong: _isShowingWrong && _selectedRightIndex == index,
                  onTap: () => _onTapRight(index),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTile({
    required _MatchTile tile,
    required bool isSelected,
    required bool isMatched,
    required bool isWrong,
    required VoidCallback onTap,
  }) {
    if (isMatched) {
      return const SizedBox(height: 82);
    }

    Color bgColor = _tileBg;
    Color textColor = _darkText;
    if (isWrong) {
      bgColor = _wrongBg;
      textColor = Colors.white;
    } else if (isSelected) {
      bgColor = _primary;
      textColor = Colors.white;
    }

    return SizedBox(
      height: 82,
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                tile.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MatchTile {
  const _MatchTile({
    required this.pairId,
    required this.label,
  });

  final String pairId;
  final String label;
}
