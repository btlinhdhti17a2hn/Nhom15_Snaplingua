import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/custom_app_bar.dart';
import '../../data/services/api_service.dart';

class DailyGoalView extends StatefulWidget {
  const DailyGoalView({
    super.key,
    this.userId,
    this.initialNewGoal = 15,
    this.initialReviewGoal = 30,
    this.onSave,
  });

  final int? userId;
  final int initialNewGoal;
  final int initialReviewGoal;
  final void Function(int newGoal, int reviewGoal)? onSave;

  @override
  State<DailyGoalView> createState() => _DailyGoalViewState();
}

class _DailyGoalViewState extends State<DailyGoalView> {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _borderColor = Color(0xFF1F95FF);
  static const Color _darkText = Color(0xFF1F2937);

  late final TextEditingController _newGoalController;
  late final TextEditingController _reviewGoalController;
  String? _errorText;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _newGoalController =
        TextEditingController(text: '${widget.initialNewGoal}');
    _reviewGoalController =
        TextEditingController(text: '${widget.initialReviewGoal}');
  }

  @override
  void dispose() {
    _newGoalController.dispose();
    _reviewGoalController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    final int? newGoal = int.tryParse(_newGoalController.text.trim());
    final int? reviewGoal = int.tryParse(_reviewGoalController.text.trim());
    if (newGoal == null || newGoal <= 0 || reviewGoal == null || reviewGoal <= 0) {
      setState(() => _errorText = 'Vui lòng nhập số từ lớn hơn 0.');
      return;
    }

    setState(() => _errorText = null);
    if (widget.onSave != null) {
      widget.onSave!(newGoal, reviewGoal);
      return;
    }

    final int? userId = widget.userId ?? ApiService.currentUserId;
    if (userId != null && userId > 0) {
      setState(() => _isSaving = true);
      try {
        await ApiService.updateDailyGoal(userId, newGoal);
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
      SnackBar(
        content: Text('Đã cập nhật mục tiêu: $newGoal mới, $reviewGoal ôn tập.'),
      ),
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
            const CustomAppBar(title: 'Mục tiêu'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Số từ vựng học mỗi ngày:',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: _darkText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildNumberField(_newGoalController),
                    const SizedBox(height: 20),
                    const Text(
                      'Số từ vựng ôn tập mỗi ngày:',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: _darkText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildNumberField(_reviewGoalController),
                    if (_errorText != null) ...[
                      const SizedBox(height: 12),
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

  Widget _buildNumberField(TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: _darkText,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFF3FBFF),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: _borderColor, width: 1.3),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: _primary, width: 1.8),
        ),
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
