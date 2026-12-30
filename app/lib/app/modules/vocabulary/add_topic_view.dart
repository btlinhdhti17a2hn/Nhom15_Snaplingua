import 'package:material_ui/material_ui.dart';

import '../../data/services/vocabulary_service.dart';

class TopicIconOption {
  const TopicIconOption({
    required this.key,
    required this.label,
    required this.icon,
    required this.bgColor,
    required this.iconColor,
  });

  final String key;
  final String label;
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
}

const List<TopicIconOption> kTopicIconOptions = [
  TopicIconOption(
    key: 'person',
    label: 'Con người',
    icon: Icons.accessibility_new_rounded,
    bgColor: Color(0xFFDBEAFE),
    iconColor: Color(0xFF2563EB),
  ),
  TopicIconOption(
    key: 'pets',
    label: 'Động vật',
    icon: Icons.pets_rounded,
    bgColor: Color(0xFFDCFCE7),
    iconColor: Color(0xFF16A34A),
  ),
  TopicIconOption(
    key: 'apple',
    label: 'Trái cây',
    icon: Icons.eco_rounded,
    bgColor: Color(0xFFFEF3C7),
    iconColor: Color(0xFFD97706),
  ),
  TopicIconOption(
    key: 'chair',
    label: 'Nội thất',
    icon: Icons.weekend_rounded,
    bgColor: Color(0xFFE0E7FF),
    iconColor: Color(0xFF4F46E5),
  ),
  TopicIconOption(
    key: 'book',
    label: 'Học tập',
    icon: Icons.menu_book_rounded,
    bgColor: Color(0xFFCCF0FA),
    iconColor: Color(0xFF0088FF),
  ),
  TopicIconOption(
    key: 'work',
    label: 'Công việc',
    icon: Icons.work_rounded,
    bgColor: Color(0xFFF3E8FF),
    iconColor: Color(0xFF7C3AED),
  ),
  TopicIconOption(
    key: 'flight',
    label: 'Du lịch',
    icon: Icons.flight_rounded,
    bgColor: Color(0xFFCFFAFE),
    iconColor: Color(0xFF0891B2),
  ),
  TopicIconOption(
    key: 'restaurant',
    label: 'Ẩm thực',
    icon: Icons.restaurant_rounded,
    bgColor: Color(0xFFFFE4E6),
    iconColor: Color(0xFFE11D48),
  ),
  TopicIconOption(
    key: 'sports',
    label: 'Thể thao',
    icon: Icons.sports_soccer_rounded,
    bgColor: Color(0xFFD1FAE5),
    iconColor: Color(0xFF059669),
  ),
  TopicIconOption(
    key: 'music',
    label: 'Âm nhạc',
    icon: Icons.music_note_rounded,
    bgColor: Color(0xFFFCE7F3),
    iconColor: Color(0xFFDB2777),
  ),
  TopicIconOption(
    key: 'school',
    label: 'Trường học',
    icon: Icons.school_rounded,
    bgColor: Color(0xFFFEF9C3),
    iconColor: Color(0xFFCA8A04),
  ),
  TopicIconOption(
    key: 'camera',
    label: 'Ảnh chụp',
    icon: Icons.photo_camera_rounded,
    bgColor: Color(0xFFE2E8F0),
    iconColor: Color(0xFF334155),
  ),
];

/// Trang "Thêm chủ đề" theo thiết kế Figma.
class AddTopicView extends StatefulWidget {
  const AddTopicView({super.key});

  @override
  State<AddTopicView> createState() => _AddTopicViewState();
}

class _AddTopicViewState extends State<AddTopicView> {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _dangerRed = Color(0xFFE05252);

  final TextEditingController _nameController = TextEditingController();
  TopicIconOption? _selectedIcon;
  bool _isSaving = false;
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickIcon() async {
    final TopicIconOption? chosen =
        await showModalBottomSheet<TopicIconOption>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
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
              const Text(
                'Chọn icon chủ đề',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _darkText,
                ),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: kTopicIconOptions.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.9,
                ),
                itemBuilder: (context, index) {
                  final option = kTopicIconOptions[index];
                  final bool isSelected = _selectedIcon?.key == option.key;
                  return InkWell(
                    onTap: () => Navigator.of(sheetContext).pop(option),
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: option.bgColor,
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(color: _primary, width: 2.2)
                                : null,
                          ),
                          child: Icon(
                            option.icon,
                            color: option.iconColor,
                            size: 25,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          option.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: _darkText,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );

    if (chosen != null && mounted) {
      setState(() {
        _selectedIcon = chosen;
        _errorText = null;
      });
    }
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    final String name = _nameController.text.trim();
    if (_selectedIcon == null) {
      setState(() => _errorText = 'Vui lòng chọn icon cho chủ đề.');
      return;
    }
    if (name.isEmpty) {
      setState(() => _errorText = 'Vui lòng nhập tên chủ đề.');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    try {
      await VocabularyService.createTopic(
        name: name,
        icon: _selectedIcon!.key,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã thêm chủ đề "$name".')),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorText = '$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _RequiredBadge(
                          child: Material(
                            color: _selectedIcon?.bgColor ?? Colors.white,
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: _pickIcon,
                              customBorder: const CircleBorder(),
                              child: SizedBox(
                                width: 56,
                                height: 56,
                                child: Center(
                                  child: _selectedIcon != null
                                      ? Icon(
                                          _selectedIcon!.icon,
                                          color: _selectedIcon!.iconColor,
                                          size: 28,
                                        )
                                      : const Text(
                                          '+ Icon',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF4B5563),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _RequiredBadge(
                            child: Container(
                              height: 56,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(28),
                              ),
                              alignment: Alignment.center,
                              child: TextField(
                                controller: _nameController,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _handleSave(),
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w500,
                                  color: _darkText,
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'Tên chủ đề',
                                  hintStyle: TextStyle(
                                    fontSize: 15,
                                    color: Color(0xFF8E95A2),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 16,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_errorText != null) ...[
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          _errorText!,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: _dangerRed,
                          ),
                        ),
                      ),
                    ],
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

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 20, 12),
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
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              'Thêm chủ đề',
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
            onPressed: _isSaving ? null : _handleSave,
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
            child: Text(_isSaving ? 'Đang lưu...' : 'Lưu lại'),
          ),
        ),
      ),
    );
  }
}

class _RequiredBadge extends StatelessWidget {
  const _RequiredBadge({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        const Positioned(
          top: -6,
          left: 2,
          child: Text(
            '*',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFFE05252),
            ),
          ),
        ),
      ],
    );
  }
}
