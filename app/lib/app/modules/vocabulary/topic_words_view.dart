import 'package:material_ui/material_ui.dart';

import '../../data/services/vocabulary_service.dart';
import 'add_word_view.dart';
import 'topic_flashcard_view.dart';
import 'vocabulary_view.dart';

/// Trang chi tiết chủ đề ("Động vật", ...) gồm:
/// - Danh sách từ vựng + nút `Flashcard` + nút `+` mở `AddWordView`
/// - Bottom sheet menu (`⋮`) -> `Sửa từ vựng` / `Xoá từ vựng` (đặt chung file cho gọn).
class TopicWordsView extends StatefulWidget {
  const TopicWordsView({
    super.key,
    required this.topicId,
    required this.topicName,
  });

  final int topicId;
  final String topicName;

  @override
  State<TopicWordsView> createState() => _TopicWordsViewState();
}

class _TopicWordsViewState extends State<TopicWordsView> {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _cardBorder = Color(0xFF339DFF);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _subText = Color(0xFF6B7280);
  static const Color _amber = Color(0xFFF5A623);
  static const Color _dangerRed = Color(0xFFE05252);

  List<VocabularyWordItem> _words = const [];
  int? _selectedWordId;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadWords();
  }

  Future<void> _loadWords() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final raw = await VocabularyService.getMyWords(topicId: widget.topicId);
      final items = raw
          .whereType<Map<String, dynamic>>()
          .map(VocabularyWordItem.fromJson)
          .toList();
      if (!mounted) return;
      setState(() {
        _words = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _isLoading = false;
      });
    }
  }

  Future<void> _openAddWord() async {
    final bool? added = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddWordView(
          topicId: widget.topicId,
          topicName: widget.topicName,
        ),
      ),
    );
    if (added == true && mounted) {
      _loadWords();
    }
  }

  void _openFlashcard() {
    if (_words.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chủ đề này chưa có từ vựng để ôn tập.')),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TopicFlashcardView(words: _words),
      ),
    );
  }

  Future<void> _showWordMenuSheet(VocabularyWordItem word) async {
    setState(() => _selectedWordId = word.personalWordId);
    final String? action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                leading: const Icon(
                  Icons.heart_broken_rounded,
                  color: _amber,
                  size: 26,
                ),
                title: const Text(
                  'Sửa từ vựng',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: _amber,
                  ),
                ),
                onTap: () => Navigator.of(sheetContext).pop('edit'),
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: _dangerRed,
                  size: 26,
                ),
                title: const Text(
                  'Xoá từ vựng',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: _dangerRed,
                  ),
                ),
                onTap: () => Navigator.of(sheetContext).pop('delete'),
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted) return;
    if (action == 'edit') {
      await _showEditWordSheet(word);
    } else if (action == 'delete') {
      await _showDeleteWordSheet(word);
    }
    if (mounted) {
      setState(() => _selectedWordId = null);
    }
  }

  Future<void> _showEditWordSheet(VocabularyWordItem word) async {
    final wordCtrl = TextEditingController(text: word.headword);
    final meaningCtrl = TextEditingController(text: word.meaningVi ?? '');
    final ipaCtrl = TextEditingController(text: word.ipa ?? '');
    final exampleCtrl = TextEditingController(text: word.exampleEn ?? '');
    String? errorText;
    bool isSaving = false;

    final bool? updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          Future<void> submit() async {
            if (isSaving) return;
            final newWord = wordCtrl.text.trim();
            final newMeaning = meaningCtrl.text.trim();
            final newIpa = ipaCtrl.text.trim();
            final newExample = exampleCtrl.text.trim();
            if (newWord.isEmpty || newMeaning.isEmpty) {
              setSheetState(() {
                errorText = 'Vui lòng nhập đầy đủ từ vựng và nghĩa.';
              });
              return;
            }
            setSheetState(() {
              isSaving = true;
              errorText = null;
            });
            try {
              await VocabularyService.update(
                personalWordId: word.personalWordId,
                headword: newWord,
                meaningVi: newMeaning,
                ipa: newIpa,
                exampleEn: newExample,
              );
              if (sheetContext.mounted) {
                Navigator.of(sheetContext).pop(true);
              }
            } catch (e) {
              setSheetState(() {
                isSaving = false;
                errorText = '$e';
              });
            }
          }

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              22,
              20,
              22,
              MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    'Sửa từ vựng',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: _darkText,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Từ vựng',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: _darkText,
                  ),
                ),
                const SizedBox(height: 6),
                _buildSheetInput(wordCtrl),
                const SizedBox(height: 12),
                const Text(
                  'Nghĩa',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: _darkText,
                  ),
                ),
                const SizedBox(height: 6),
                _buildSheetInput(meaningCtrl),
                const SizedBox(height: 12),
                const Text(
                  'Phiên âm IPA',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: _darkText,
                  ),
                ),
                const SizedBox(height: 6),
                _buildSheetInput(ipaCtrl, hintText: '/ˈzebrə/'),
                const SizedBox(height: 12),
                const Text(
                  'Ví dụ Tiếng Anh',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: _darkText,
                  ),
                ),
                const SizedBox(height: 6),
                _buildSheetInput(exampleCtrl, hintText: 'The zebra...'),
                if (errorText != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    errorText!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _dangerRed,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: Text(isSaving ? 'Đang cập nhật...' : 'Cập nhật'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    wordCtrl.dispose();
    meaningCtrl.dispose();
    ipaCtrl.dispose();
    exampleCtrl.dispose();

    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã cập nhật từ vựng.')),
      );
      _loadWords();
    }
  }

  Future<void> _showDeleteWordSheet(VocabularyWordItem word) async {
    bool isDeleting = false;
    final bool? deleted = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          Future<void> confirmDelete() async {
            if (isDeleting) return;
            setSheetState(() => isDeleting = true);
            try {
              await VocabularyService.remove(word.personalWordId);
              if (sheetContext.mounted) {
                Navigator.of(sheetContext).pop(true);
              }
            } catch (e) {
              setSheetState(() => isDeleting = false);
              if (mounted) {
                ScaffoldMessenger.of(this.context)
                    .showSnackBar(SnackBar(content: Text('$e')));
              }
            }
          }

          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/mascot/mascot_sad.png',
                    height: 118,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Image.asset(
                      'assets/images/mascot/survey_avatar.png',
                      height: 100,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Text(
                        '🐧',
                        style: TextStyle(fontSize: 72),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Xoá từ vựng',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: _darkText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 14.5,
                        height: 1.45,
                        color: _subText,
                      ),
                      children: [
                        const TextSpan(
                          text: 'Từ vựng này sẽ bị xoá vĩnh viễn khỏi chủ đề\n',
                        ),
                        TextSpan(
                          text: '"${widget.topicName}"',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF16A34A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isDeleting ? null : confirmDelete,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _dangerRed,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: Text(isDeleting ? 'Đang xoá...' : 'Xoá'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    if (deleted == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã xoá "${word.headword}".')),
      );
      _loadWords();
    }
  }

  Widget _buildSheetInput(
    TextEditingController controller, {
    String? hintText,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(
        fontSize: 15.5,
        fontWeight: FontWeight.w500,
        color: _darkText,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(fontSize: 14.5, color: Color(0xFF9CA3AF)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: _cardBorder, width: 1.3),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: _primary, width: 1.8),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildHeader(context),
                Expanded(child: _buildBody()),
              ],
            ),
            Positioned(
              right: 20,
              bottom: 20,
              child: Material(
                color: _primary,
                shape: const CircleBorder(),
                elevation: 4,
                shadowColor: _primary.withValues(alpha: 0.35),
                child: InkWell(
                  onTap: _openAddWord,
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 58,
                    height: 58,
                    child: Icon(Icons.add_rounded, color: Colors.white, size: 32),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 18, 12),
      child: Row(
        children: [
          Material(
            color: Colors.white,
            shape: const CircleBorder(),
            elevation: 0,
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
          Expanded(
            child: Text(
              widget.topicName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: _darkText,
              ),
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: _openFlashcard,
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              textStyle: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: const Text('Flashcard'),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: _primary));
    }

    if (_error != null && _words.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Không tải được danh sách từ vựng',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _darkText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13.5, color: _subText),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadWords,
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

    if (_words.isEmpty) {
      return RefreshIndicator(
        color: _primary,
        onRefresh: _loadWords,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
          children: const [
            Center(
              child: Text(
                'Chủ đề này chưa có từ vựng nào.\nNhấn nút + để thêm từ mới!',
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
      onRefresh: _loadWords,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 96),
        itemCount: _words.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _buildWordCard(_words[index]),
      ),
    );
  }

  Widget _buildWordCard(VocabularyWordItem word) {
    final bool isSelected = _selectedWordId == word.personalWordId;
    final String ipaAndMeaning = [
      if (word.ipa != null && word.ipa!.trim().isNotEmpty) word.ipa!.trim(),
      if (word.meaningVi != null && word.meaningVi!.trim().isNotEmpty)
        word.meaningVi!.trim(),
    ].join(': ');

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isSelected ? _primary : _cardBorder,
          width: isSelected ? 2.4 : 1.2,
        ),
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
        crossAxisAlignment: CrossAxisAlignment.start,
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
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: _darkText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.volume_up_outlined,
                      size: 19,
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
                    style: const TextStyle(fontSize: 12.5, color: _subText),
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
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                width: 30,
                height: 28,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    size: 21,
                    color: _darkText,
                  ),
                  onPressed: () => _showWordMenuSheet(word),
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(
                  word.isLearned ? 'đã học' : 'đang học',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: word.isLearned ? _primary : _amber,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
