import 'package:material_ui/material_ui.dart';

import '../../core/widgets/custom_app_bar.dart';
import '../../data/services/api_service.dart';

class EditProfileView extends StatefulWidget {
  const EditProfileView({
    super.key,
    this.userId,
    this.initialName = '',
    this.avatarAsset,
    this.avatarUrl,
    this.onPickAvatar,
    this.onSave,
  });

  final int? userId;
  final String initialName;
  final String? avatarAsset;
  final String? avatarUrl;
  final VoidCallback? onPickAvatar;
  final ValueChanged<String>? onSave;

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _borderColor = Color(0xFF1F95FF);
  static const Color _darkText = Color(0xFF1F2937);

  late final TextEditingController _nameController;
  String? _errorText;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Tên không được để trống.');
      return;
    }

    setState(() => _errorText = null);
    if (widget.onSave != null) {
      widget.onSave!(name);
      return;
    }

    final int? userId = widget.userId ?? ApiService.currentUserId;
    if (userId != null && userId > 0) {
      setState(() => _isSaving = true);
      try {
        await ApiService.updateProfile(userId, name);
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _isSaving = false;
          _errorText = '$e';
        });
        return;
      }
      if (!mounted) return;
      setState(() => _isSaving = false);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã cập nhật hồ sơ: $name')),
    );
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const CustomAppBar(title: 'Cập nhật hồ sơ'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: _buildAvatar(),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: widget.onPickAvatar ??
                                () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Sẵn sàng gắn thư viện chọn ảnh đại diện.',
                                      ),
                                    ),
                                  );
                                },
                            child: const Text(
                              'THAY ẢNH ĐẠI DIỆN',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: _primary,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tên',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _darkText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _nameController,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: _darkText,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF3FBFF),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: _borderColor,
                            width: 1.3,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: _primary,
                            width: 1.8,
                          ),
                        ),
                      ),
                    ),
                    if (_errorText != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _errorText!,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFD93025),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final String? avatarUrl = widget.avatarUrl?.trim();
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      return Image.network(
        avatarUrl,
        width: 112,
        height: 112,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, _, _) => _avatarFallback(),
      );
    }
    if (widget.avatarAsset != null && widget.avatarAsset!.isNotEmpty) {
      return Image.asset(
        widget.avatarAsset!,
        width: 112,
        height: 112,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, _, _) => _avatarFallback(),
      );
    }
    return _avatarFallback();
  }

  Widget _avatarFallback() {
    return Container(
      width: 112,
      height: 112,
      color: const Color(0xFFCCF0FA),
      alignment: Alignment.center,
      child: const Icon(
        Icons.person_rounded,
        size: 56,
        color: _primary,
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
            child: Text(_isSaving ? 'Đang cập nhật...' : 'Cập nhật'),
          ),
        ),
      ),
    );
  }
}
