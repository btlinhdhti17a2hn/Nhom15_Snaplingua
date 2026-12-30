import 'package:material_ui/material_ui.dart';

import '../../data/services/vocabulary_service.dart';

/// Trang "Thêm từ vựng" theo thiết kế Figma (từ nút `+` trong chủ đề).
class AddWordView extends StatefulWidget {
  const AddWordView({
    super.key,
    required this.topicId,
    required this.topicName,
    this.onSaved,
  });

  final int topicId;
  final String topicName;
  final VoidCallback? onSaved;

  @override
  State<AddWordView> createState() => _AddWordViewState();
}

class _AddWordViewState extends State<AddWordView> {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _darkText = Color(0xFF1F2937);

  final TextEditingController _wordController = TextEditingController();
  final TextEditingController _meaningController = TextEditingController();
  final TextEditingController _ipaController = TextEditingController();
  final TextEditingController _exampleController = TextEditingController();
  bool _isSaving = false;
  String? _errorText;

  @override
  void dispose() {
    _wordController.dispose();
    _meaningController.dispose();
    _ipaController.dispose();
    _exampleController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    final String headword = _wordController.text.trim();
    final String meaningVi = _meaningController.text.trim();
    final String ipa = _ipaController.text.trim();
    final String exampleEn = _exampleController.text.trim();

    if (headword.isEmpty || meaningVi.isEmpty) {
      setState(() {
        _errorText = 'Vui lòng nhập đầy đủ Từ vựng Tiếng Anh và Nghĩa Tiếng Việt.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    try {
      await VocabularyService.addCustom(
        headword: headword,
        meaningVi: meaningVi,
        topicId: widget.topicId,
        ipa: ipa.isEmpty ? null : ipa,
        exampleEn: exampleEn.isEmpty ? null : exampleEn,
      );
      if (!mounted) return;
      widget.onSaved?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã thêm từ "$headword" vào ${widget.topicName}.')),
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRequiredField(
                      controller: _wordController,
                      hintLabel: 'Từ vựng Tiếng Anh',
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    _buildRequiredField(
                      controller: _meaningController,
                      hintLabel: 'Nghĩa Tiếng Việt',
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    _buildOptionalField(
                      controller: _ipaController,
                      hintLabel: 'Phiên âm IPA (vd: /ˈzebrə/)',
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    _buildOptionalField(
                      controller: _exampleController,
                      hintLabel: 'Ví dụ Tiếng Anh (không bắt buộc)',
                      maxLines: 3,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _handleSave(),
                    ),
                    if (_errorText != null) ...[
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Text(
                          _errorText!,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFD93025),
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
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              'Thêm từ vựng',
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

  Widget _buildRequiredField({
    required TextEditingController controller,
    required String hintLabel,
    TextInputAction? textInputAction,
    ValueChanged<String>? onSubmitted,
  }) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(27),
      ),
      alignment: Alignment.center,
      child: TextField(
        controller: controller,
        textInputAction: textInputAction,
        onSubmitted: onSubmitted,
        style: const TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w500,
          color: _darkText,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 16,
          ),
          hint: RichText(
            text: TextSpan(
              text: '$hintLabel ',
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF8E95A2),
                fontWeight: FontWeight.w500,
              ),
              children: const [
                TextSpan(
                  text: '*',
                  style: TextStyle(
                    color: Color(0xFFE05252),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionalField({
    required TextEditingController controller,
    required String hintLabel,
    int maxLines = 1,
    TextInputAction? textInputAction,
    ValueChanged<String>? onSubmitted,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(maxLines > 1 ? 22 : 27),
      ),
      alignment: Alignment.center,
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        textInputAction: textInputAction,
        onSubmitted: onSubmitted,
        style: const TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w500,
          color: _darkText,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hintLabel,
          hintStyle: const TextStyle(
            fontSize: 15,
            color: Color(0xFF8E95A2),
            fontWeight: FontWeight.w500,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 16,
          ),
        ),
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
