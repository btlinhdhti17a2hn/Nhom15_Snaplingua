import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_bottom_nav.dart';
import '../../data/services/vocabulary_service.dart';
import '../camera_detection/camera_view.dart';
import '../profile/profile_view.dart';
import 'add_topic_view.dart';
import 'topic_words_view.dart';

class VocabularyTopicItem {
  const VocabularyTopicItem({
    required this.topicId,
    required this.name,
    this.icon,
    required this.isSystem,
    required this.wordCount,
    required this.learnedCount,
    required this.progressPercent,
  });

  final int topicId;
  final String name;
  final String? icon;
  final bool isSystem;
  final int wordCount;
  final int learnedCount;
  final int progressPercent;

  factory VocabularyTopicItem.fromJson(Map<String, dynamic> json) {
    return VocabularyTopicItem(
      topicId: _toInt(json['topicId'] ?? json['topic_id']),
      name: (json['name'] ?? '').toString(),
      icon: json['icon']?.toString(),
      isSystem: json['isSystem'] == true,
      wordCount: _toInt(json['wordCount'] ?? json['word_count']),
      learnedCount: _toInt(json['learnedCount'] ?? json['learned_count']),
      progressPercent: _toInt(json['progressPercent'] ?? json['progress_percent']),
    );
  }
}

class VocabularyWordItem {
  const VocabularyWordItem({
    required this.personalWordId,
    this.wordId,
    required this.headword,
    this.ipa,
    this.meaningVi,
    this.exampleEn,
    this.audioUrl,
    required this.status,
    this.topicId,
  });

  final int personalWordId;
  final int? wordId;
  final String headword;
  final String? ipa;
  final String? meaningVi;
  final String? exampleEn;
  final String? audioUrl;
  final String status;
  final int? topicId;

  bool get isLearned => status == 'learned';

  factory VocabularyWordItem.fromJson(Map<String, dynamic> json) {
    return VocabularyWordItem(
      personalWordId: _toInt(json['personalWordId'] ?? json['personal_word_id']),
      wordId: json['wordId'] == null ? null : _toInt(json['wordId']),
      headword: (json['headword'] ?? '').toString(),
      ipa: json['ipa']?.toString(),
      meaningVi: (json['meaningVi'] ?? json['meaning_vi'])?.toString(),
      exampleEn: (json['exampleEn'] ?? json['example_en'])?.toString(),
      audioUrl: (json['audioUrl'] ?? json['audio_url'])?.toString(),
      status: (json['status'] ?? 'learning').toString(),
      topicId: json['topicId'] == null ? null : _toInt(json['topicId']),
    );
  }
}

int _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

/// Trang 1 của mục Từ vựng: "Thư viện từ vựng" (theo thiết kế Figma).
class VocabularyView extends StatefulWidget {
  const VocabularyView({
    super.key,
    this.onTopicTap,
    this.onAddTopicTap,
    this.onTabSelected,
    this.onCameraTap,
  });

  final ValueChanged<VocabularyTopicItem>? onTopicTap;
  final VoidCallback? onAddTopicTap;
  final ValueChanged<int>? onTabSelected;
  final VoidCallback? onCameraTap;

  @override
  State<VocabularyView> createState() => _VocabularyViewState();
}

class _VocabularyViewState extends State<VocabularyView> {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _headerStart = Color(0xFFB3F3EC);
  static const Color _headerEnd = Color(0xFFCFFAF5);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _subText = Color(0xFF6B7280);
  static const Color _amber = Color(0xFFF5A623);
  static const Color _cardBorder = Color(0xFF339DFF);

  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  List<VocabularyTopicItem> _topics = const [];
  List<VocabularyWordItem> _searchResults = const [];
  bool _isLoadingTopics = true;
  bool _isSearching = false;
  String? _error;

  bool get _hasQuery => _searchController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadTopics();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTopics() async {
    setState(() {
      _isLoadingTopics = true;
      _error = null;
    });
    try {
      final raw = await VocabularyService.getTopics();
      final topics = raw
          .whereType<Map<String, dynamic>>()
          .map(VocabularyTopicItem.fromJson)
          .toList();
      if (!mounted) return;
      setState(() {
        _topics = topics;
        _isLoadingTopics = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _isLoadingTopics = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    final q = value.trim();
    if (q.isEmpty) {
      setState(() {
        _searchResults = const [];
        _isSearching = false;
        _error = null;
      });
      return;
    }
    setState(() => _isSearching = true);
    _debounce = Timer(const Duration(milliseconds: 250), () => _runSearch(q));
  }

  Future<void> _runSearch(String query) async {
    try {
      final raw = await VocabularyService.getMyWords(query: query);
      final words = raw
          .whereType<Map<String, dynamic>>()
          .map(VocabularyWordItem.fromJson)
          .toList();
      if (!mounted || _searchController.text.trim() != query) return;
      setState(() {
        _searchResults = words;
        _isSearching = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted || _searchController.text.trim() != query) return;
      setState(() {
        _error = '$e';
        _isSearching = false;
      });
    }
  }

  void _handleTopicTap(VocabularyTopicItem topic) {
    if (widget.onTopicTap != null) {
      widget.onTopicTap!(topic);
      return;
    }
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => TopicWordsView(
              topicId: topic.topicId,
              topicName: topic.name,
            ),
          ),
        )
        .then((_) {
      if (mounted) _loadTopics();
    });
  }

  Future<void> _handleAddTopicTap() async {
    if (widget.onAddTopicTap != null) {
      widget.onAddTopicTap!();
      return;
    }
    final bool? added = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const AddTopicView()),
    );
    if (added == true && mounted) {
      _loadTopics();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: Stack(
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                      child: _buildSearchBar(),
                    ),
                    Expanded(child: _buildContent()),
                  ],
                ),
                Positioned(
                  right: 20,
                  bottom: 18,
                  child: _buildAddFab(),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 1,
        onTabSelected: (index) {
          if (widget.onTabSelected != null) {
            widget.onTabSelected!(index);
            return;
          }
          if (index == 0) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          } else if (index == 3) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProfileView()),
            );
          }
        },
        onCameraTap: widget.onCameraTap ??
            () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const CameraView()),
                ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final double topInset = MediaQuery.paddingOf(context).top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(18, topInset + 14, 18, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [_headerStart, _headerEnd],
        ),
      ),
      child: const Text(
        'Thư viện từ vựng',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w800,
          color: _darkText,
          letterSpacing: -0.2,
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0088FF).withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontSize: 15, color: _darkText),
        decoration: InputDecoration(
          hintText: 'Tìm kiếm nhanh từ vựng',
          hintStyle: const TextStyle(
            fontSize: 14.5,
            color: Color(0xFF9CA3AF),
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFF6B7280),
            size: 22,
          ),
          suffixIcon: _hasQuery
              ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: _subText,
                  ),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_hasQuery) {
      return _buildSearchResults();
    }
    return _buildTopicsList();
  }

  Widget _buildTopicsList() {
    if (_isLoadingTopics) {
      return const Center(child: CircularProgressIndicator(color: _primary));
    }

    if (_error != null && _topics.isEmpty) {
      return _buildErrorState(_error!, onRetry: _loadTopics);
    }

    if (_topics.isEmpty) {
      return RefreshIndicator(
        color: _primary,
        onRefresh: _loadTopics,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
          children: const [
            Center(
              child: Text(
                'Chưa có chủ đề nào.\nNhấn nút + để thêm chủ đề mới!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: _subText, height: 1.5),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: _primary,
      onRefresh: _loadTopics,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 92),
        itemCount: _topics.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _buildTopicCard(_topics[index]),
      ),
    );
  }

  Widget _buildTopicCard(VocabularyTopicItem topic) {
    final _TopicVisual visual = _topicVisualFor(topic.icon, topic.name);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 0,
      child: InkWell(
        onTap: () => _handleTopicTap(topic),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFE6F4F7),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0088FF).withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: visual.bgColor,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  visual.icon,
                  color: visual.iconColor,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _darkText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${topic.wordCount} từ vựng',
                      style: const TextStyle(
                        fontSize: 13,
                        color: _subText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _TopicProgressRing(
                percent: topic.progressPercent,
                activeColor: _amber,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_isSearching) {
      return const Center(child: CircularProgressIndicator(color: _primary));
    }

    if (_error != null) {
      return _buildErrorState(
        _error!,
        onRetry: () => _runSearch(_searchController.text.trim()),
      );
    }

    if (_searchResults.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            'Không tìm thấy từ vựng phù hợp.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: _subText),
          ),
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 92),
      itemCount: _searchResults.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) => _buildWordCard(_searchResults[index]),
    );
  }

  Widget _buildWordCard(VocabularyWordItem word) {
    final String ipaAndMeaning = [
      if (word.ipa != null && word.ipa!.trim().isNotEmpty) word.ipa!.trim(),
      if (word.meaningVi != null && word.meaningVi!.trim().isNotEmpty)
        word.meaningVi!.trim(),
    ].join(': ');

    return GestureDetector(
      onTap: word.topicId == null
          ? null
          : () {
              final topic = _topics
                  .where((t) => t.topicId == word.topicId)
                  .firstOrNull;
              if (topic != null) {
                _handleTopicTap(topic);
              }
            },
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _cardBorder, width: 1.2),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFFF3FBFF),
              Color(0xFFE3F5FF),
            ],
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          word.headword,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: _darkText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.volume_up_outlined,
                        size: 18,
                        color: _cardBorder,
                      ),
                    ],
                  ),
                  if (ipaAndMeaning.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      ipaAndMeaning,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, color: _subText),
                    ),
                  ],
                  if (word.exampleEn != null &&
                      word.exampleEn!.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      'VD: ${word.exampleEn!.trim()}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: _subText,
                        height: 1.3,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Icon(Icons.more_vert_rounded, size: 20, color: _darkText),
                const SizedBox(height: 8),
                Text(
                  word.isLearned ? 'đã học' : 'đang học',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: word.isLearned ? _primary : _amber,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message, {required VoidCallback onRetry}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Không tải được thư viện từ vựng',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _darkText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13.5, color: _subText),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddFab() {
    return Material(
      color: _primary,
      shape: const CircleBorder(),
      elevation: 4,
      shadowColor: _primary.withValues(alpha: 0.35),
      child: InkWell(
        onTap: _handleAddTopicTap,
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: 56,
          height: 56,
          child: Icon(Icons.add_rounded, color: Colors.white, size: 32),
        ),
      ),
    );
  }

  _TopicVisual _topicVisualFor(String? iconKey, String name) {
    final key = (iconKey ?? name).toLowerCase();
    for (final option in kTopicIconOptions) {
      if (key == option.key) {
        return _TopicVisual(
          icon: option.icon,
          bgColor: option.bgColor,
          iconColor: option.iconColor,
        );
      }
    }
    if (key.contains('person') || key.contains('người')) {
      return const _TopicVisual(
        icon: Icons.accessibility_new_rounded,
        bgColor: Color(0xFFDBEAFE),
        iconColor: Color(0xFF2563EB),
      );
    }
    if (key.contains('pet') || key.contains('động vật') || key.contains('animal')) {
      return const _TopicVisual(
        icon: Icons.pets_rounded,
        bgColor: Color(0xFFDCFCE7),
        iconColor: Color(0xFF16A34A),
      );
    }
    if (key.contains('apple') || key.contains('fruit') || key.contains('trái cây')) {
      return const _TopicVisual(
        icon: Icons.eco_rounded,
        bgColor: Color(0xFFFEF3C7),
        iconColor: Color(0xFFD97706),
      );
    }
    if (key.contains('chair') || key.contains('nội thất') || key.contains('gia dụng')) {
      return const _TopicVisual(
        icon: Icons.weekend_rounded,
        bgColor: Color(0xFFE0E7FF),
        iconColor: Color(0xFF4F46E5),
      );
    }
    return const _TopicVisual(
      icon: Icons.menu_book_rounded,
      bgColor: Color(0xFFCCF0FA),
      iconColor: _primary,
    );
  }
}

class _TopicVisual {
  const _TopicVisual({
    required this.icon,
    required this.bgColor,
    required this.iconColor,
  });

  final IconData icon;
  final Color bgColor;
  final Color iconColor;
}

class _TopicProgressRing extends StatelessWidget {
  const _TopicProgressRing({
    required this.percent,
    required this.activeColor,
  });

  final int percent;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    final int clamped = percent.clamp(0, 100);
    return SizedBox(
      width: 44,
      height: 44,
      child: CustomPaint(
        painter: _RingPainter(
          progress: clamped / 100.0,
          activeColor: activeColor,
          trackColor: const Color(0xFFE5E7EB),
        ),
        child: Center(
          child: Text(
            '$clamped%',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: clamped > 0 ? activeColor : const Color(0xFF9CA3AF),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const double stroke = 3.6;
    final Rect rect = Offset(stroke / 2, stroke / 2) &
        Size(size.width - stroke, size.height - stroke);

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawOval(rect, trackPaint);

    if (progress <= 0) return;
    final Paint activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.trackColor != trackColor;
}
