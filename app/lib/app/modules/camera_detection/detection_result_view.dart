import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../core/widgets/audio_button.dart';
import '../../data/models/detection_model.dart';

class DetectionResultView extends StatefulWidget {
  const DetectionResultView({
    super.key,
    this.result = DetectionResult.sample,
    this.availableTopics = defaultTopics,
    this.onSaveWords,
    this.onSaveAndPost,
    this.onSpeakWord,
  });

  static const List<String> defaultTopics = [
    'động vật',
    'đồ dùng hằng ngày',
    'học tập',
    'ẩm thực',
    'giao thông',
    'thiên nhiên',
    'công nghệ',
  ];

  final DetectionResult result;
  final List<String> availableTopics;
  final ValueChanged<List<DetectedObject>>? onSaveWords;
  final ValueChanged<List<DetectedObject>>? onSaveAndPost;
  final ValueChanged<DetectedObject>? onSpeakWord;

  @override
  State<DetectionResultView> createState() => _DetectionResultViewState();
}

class _DetectionResultViewState extends State<DetectionResultView> {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _subText = Color(0xFF374151);
  static const Color _cardBorder = Color(0xFF2D9CFF);

  late List<DetectedObject> _objects;
  String? _bulkTopic;

  @override
  void initState() {
    super.initState();
    _objects = List<DetectedObject>.from(widget.result.objects);
  }

  List<DetectedObject> get _selectedObjects =>
      _objects.where((obj) => obj.selected).toList();

  void _toggleObjectSelection(int index) {
    setState(() {
      final DetectedObject obj = _objects[index];
      _objects[index] = obj.copyWith(selected: !obj.selected);
    });
  }

  Future<void> _pickTopic({int? targetIndex}) async {
    final String? picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1D5DB),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  targetIndex == null
                      ? 'Chọn chủ đề cho tất cả'
                      : 'Chọn chủ đề cho "${_objects[targetIndex].label}"',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _darkText,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: widget.availableTopics.map((topic) {
                    return ActionChip(
                      label: Text(
                        topic,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _primary,
                        ),
                      ),
                      backgroundColor: const Color(0xFFE6F4FF),
                      side: const BorderSide(color: Color(0xFF90CAF9)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      onPressed: () => Navigator.of(sheetContext).pop(topic),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (picked == null || !mounted) return;
    setState(() {
      if (targetIndex == null) {
        _bulkTopic = picked;
        _objects = _objects.map((e) => e.copyWith(topic: picked)).toList();
      } else {
        _objects[targetIndex] = _objects[targetIndex].copyWith(topic: picked);
      }
    });
  }

  void _handleSave({required bool alsoPost}) {
    final List<DetectedObject> selected = _selectedObjects;
    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hãy chọn ít nhất 1 từ vựng để lưu.')),
      );
      return;
    }

    if (alsoPost && widget.onSaveAndPost != null) {
      widget.onSaveAndPost!(selected);
      return;
    }
    if (!alsoPost && widget.onSaveWords != null) {
      widget.onSaveWords!(selected);
      return;
    }

    final String words = selected.map((e) => e.label).join(', ');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          alsoPost
              ? 'Đã lưu & đăng tải ${selected.length} từ: $words'
              : 'Đã lưu ${selected.length} từ vựng: $words',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAnnotatedPhoto(),
                    const SizedBox(height: 18),
                    _buildBulkTopicRow(),
                    const SizedBox(height: 14),
                    if (_objects.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Center(
                          child: Text(
                            'AI chưa phát hiện được vật thể nào.',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: _subText,
                            ),
                          ),
                        ),
                      )
                    else
                      ...List.generate(_objects.length, (index) {
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == _objects.length - 1 ? 0 : 14,
                          ),
                          child: _buildWordCard(index, _objects[index]),
                        );
                      }),
                  ],
                ),
              ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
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
              'Kết quả nhận diện',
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

  Widget _buildAnnotatedPhoto() {
    return AspectRatio(
      aspectRatio: 1.0,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final Size size = Size(constraints.maxWidth, constraints.maxHeight);
            return Stack(
              fit: StackFit.expand,
              children: [
                _buildPhotoContent(),
                // Interactive YOLOv10 bounding boxes synced with word cards below.
                ...List.generate(_objects.length, (index) {
                  final DetectedObject obj = _objects[index];
                  final Rect rect = obj.bbox.toPixelRect(size);
                  final Color boxColor = obj.selected
                      ? (obj.boxColor ?? _primary)
                      : (obj.boxColor ?? const Color(0xFF2DD4BF));
                  return Positioned(
                    left: rect.left,
                    top: rect.top,
                    width: rect.width,
                    height: rect.height,
                    child: GestureDetector(
                      onTap: () => _toggleObjectSelection(index),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: boxColor,
                                width: obj.selected ? 3.5 : 2.5,
                              ),
                              color: obj.selected
                                  ? boxColor.withValues(alpha: 0.14)
                                  : Colors.transparent,
                            ),
                          ),
                          Positioned(
                            top: -2,
                            left: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              color: boxColor,
                              child: Text(
                                '${obj.label} ${obj.confidenceLabel}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPhotoContent() {
    final String? path = widget.result.imagePath;
    if (path != null && path.isNotEmpty) {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildFallbackPreview(),
      );
    }
    final String? asset = widget.result.imageAsset;
    if (asset != null && asset.isNotEmpty) {
      return Image.asset(
        asset,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, _, _) => _buildFallbackPreview(),
      );
    }
    return _buildFallbackPreview();
  }

  Widget _buildFallbackPreview() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF91A38A),
            Color(0xFF5D7057),
            Color(0xFF8B7355),
          ],
        ),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text(
            'Ảnh mẫu xem trước YOLOv10',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBulkTopicRow() {
    return Row(
      children: [
        const Flexible(
          child: Text(
            'Chọn chủ đề cho tất cả:',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: _darkText,
            ),
          ),
        ),
        const SizedBox(width: 10),
        _buildTopicChip(
          label: _bulkTopic ?? 'chọn chủ đề',
          onTap: () => _pickTopic(targetIndex: null),
        ),
      ],
    );
  }

  Widget _buildWordCard(int index, DetectedObject obj) {
    final bool isSelected = obj.selected;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _toggleObjectSelection(index),
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected ? _primary : _cardBorder,
              width: isSelected ? 1.6 : 1.3,
            ),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: isSelected
                  ? const [Color(0xFFB5E6FF), Color(0xFFD6F2FF)]
                  : const [Color(0xFFF3FBFF), Color(0xFFE7F7FF)],
            ),
          ),
          child: Row(
            children: [
              _buildSelectionCircle(isSelected),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      obj.label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _darkText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${obj.ipa}: ${obj.meaningVi}',
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: _subText,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        const Text(
                          'Chủ đề:',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: _subText,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: _buildTopicChip(
                            label: obj.topic ?? 'chọn chủ đề',
                            onTap: () => _pickTopic(targetIndex: index),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AudioButton(
                onPressed: () {
                  if (widget.onSpeakWord != null) {
                    widget.onSpeakWord!(obj);
                    return;
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Phát âm: ${obj.label} ${obj.ipa}')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionCircle(bool isSelected) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? const Color(0xFF3366D6) : const Color(0xFF3B6FD8),
          width: 1.8,
        ),
      ),
      alignment: Alignment.center,
      child: isSelected
          ? Container(
              width: 18,
              height: 18,
              decoration: const BoxDecoration(
                color: Color(0xFF2D65DA),
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }

  Widget _buildTopicChip({
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: _primary,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: () => _handleSave(alsoPost: false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('Lưu từ vựng'),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: () => _handleSave(alsoPost: true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('Lưu và đăng tải'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
