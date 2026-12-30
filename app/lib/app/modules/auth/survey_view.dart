import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/api_service.dart';
import '../home/home_view.dart';
import 'widgets/auth_widgets.dart';

class SurveyResult {
  const SurveyResult({
    required this.name,
    this.birthDay,
    this.birthMonth,
    this.birthYear,
    required this.gender,
    required this.goal,
    required this.dailyTime,
  });

  final String name;
  final String? birthDay;
  final String? birthMonth;
  final String? birthYear;
  final String gender;
  final String goal;
  final String dailyTime;
}

class SurveyView extends StatefulWidget {
  const SurveyView({
    super.key,
    this.onComplete,
  });

  final ValueChanged<SurveyResult>? onComplete;

  @override
  State<SurveyView> createState() => _SurveyViewState();
}

class _SurveyViewState extends State<SurveyView> {
  static const int _totalSteps = 4;

  static const List<String> _goalOptions = [
    'Không gì cả',
    'Học tập',
    'Công việc',
    'Giao tiếp hàng ngày',
    'Kết bạn bốn phương',
    'Khác',
  ];

  static const List<String> _timeOptions = [
    '5 phút/ngày',
    '10 phút/ngày',
    '15 phút/ngày',
    '20 phút/ngày',
  ];

  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _dayController = TextEditingController();
  final TextEditingController _monthController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();

  int _currentStep = 0;
  String _selectedGender = 'Nam';
  String? _selectedGoal;
  String? _selectedTime;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  void _goBack() {
    if (_currentStep > 0) {
      FocusScope.of(context).unfocus();
      _pageController.previousPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _goNext() {
    FocusScope.of(context).unfocus();
    if (_currentStep < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  bool _isSaving = false;

  Future<void> _handleComplete() async {
    if (_isSaving) return;
    final result = SurveyResult(
      name: _nameController.text.trim(),
      birthDay: _dayController.text.trim().isEmpty
          ? null
          : _dayController.text.trim(),
      birthMonth: _monthController.text.trim().isEmpty
          ? null
          : _monthController.text.trim(),
      birthYear: _yearController.text.trim().isEmpty
          ? null
          : _yearController.text.trim(),
      gender: _selectedGender,
      goal: _selectedGoal ?? '',
      dailyTime: _selectedTime ?? '',
    );

    if (widget.onComplete != null) {
      widget.onComplete!(result);
      return;
    }

    final int? userId = ApiService.currentUserId;
    if (userId != null && result.name.isNotEmpty) {
      setState(() => _isSaving = true);
      try {
        await ApiService.updateProfile(userId, result.name);
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      } finally {
        if (mounted) {
          setState(() => _isSaving = false);
        }
      }
    }

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => HomeView(userId: userId ?? 0),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthColors.bgMint,
      body: Column(
        children: [
          _buildTopProgressHeader(),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (index) => setState(() => _currentStep = index),
              children: [
                _buildStep1PersonalInfo(),
                _buildStep2Goal(),
                _buildStep3DailyTime(),
                _buildStep4Ready(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopProgressHeader() {
    return Container(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 24, 18),
          child: Row(
            children: [
              Material(
                color: AuthColors.inputFill,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: _goBack,
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      Icons.chevron_left_rounded,
                      color: AuthColors.darkText,
                      size: 28,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _StepProgressBar(
                  currentStep: _currentStep + 1,
                  totalSteps: _totalSteps,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep1PersonalInfo() {
    final bool canContinue = _nameController.text.trim().isNotEmpty;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 52),
            child: IntrinsicHeight(
              child: SafeArea(
                top: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SurveyBubbleHeader(
                      message:
                          'Điền thêm thông tin để\nchúng tôi hiểu hơn về bạn!',
                    ),
                    const SizedBox(height: 28),
                    const _FieldLabel('Chúng tôi có thể gọi bạn là gì?'),
                    const SizedBox(height: 10),
                    AuthTextField(
                      controller: _nameController,
                      hintText: 'Tên của bạn',
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 22),
                    const _FieldLabel('Ngày sinh của bạn:'),
                    const SizedBox(height: 10),
                    _buildBirthdayField(),
                    const SizedBox(height: 22),
                    const _FieldLabel('Giới tính:'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: SurveyOptionTile(
                            label: 'Nam',
                            isSelected: _selectedGender == 'Nam',
                            onTap: () =>
                                setState(() => _selectedGender = 'Nam'),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: SurveyOptionTile(
                            label: 'Nữ',
                            isSelected: _selectedGender == 'Nữ',
                            onTap: () => setState(() => _selectedGender = 'Nữ'),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const SizedBox(height: 28),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: AuthColors.softBlue,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.sentiment_satisfied_alt_rounded,
                            color: AuthColors.primary,
                            size: 30,
                          ),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Đăng ký thành công!',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AuthColors.primary,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Trả lời thêm một số câu hỏi cơ bản '
                                  'để hoàn thành cài đặt tài khoản.',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    height: 1.4,
                                    color: AuthColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    AuthPrimaryButton(
                      label: 'Tiếp tục',
                      onPressed: canContinue ? _goNext : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBirthdayField() {
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: AuthColors.inputFill,
        borderRadius: BorderRadius.circular(27),
      ),
      child: Row(
        children: [
          Expanded(
            child: _DateSegmentInput(
              controller: _dayController,
              hint: 'ngày',
              maxLength: 2,
            ),
          ),
          const Text(
            '/',
            style: TextStyle(
              fontSize: 16,
              color: AuthColors.bodyText,
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: _DateSegmentInput(
              controller: _monthController,
              hint: 'tháng',
              maxLength: 2,
            ),
          ),
          const Text(
            '/',
            style: TextStyle(
              fontSize: 16,
              color: AuthColors.bodyText,
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: _DateSegmentInput(
              controller: _yearController,
              hint: 'năm',
              maxLength: 4,
              isLast: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2Goal() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
        child: Column(
          children: [
            const SurveyBubbleHeader(
              message: 'Bạn học tiếng Anh để phục\nvụ cho điều gì?',
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                itemCount: _goalOptions.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final String option = _goalOptions[index];
                  return SurveyOptionTile(
                    label: option,
                    isSelected: _selectedGoal == option,
                    onTap: () => setState(() => _selectedGoal = option),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            AuthPrimaryButton(
              label: 'Tiếp tục',
              onPressed: _selectedGoal != null ? _goNext : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep3DailyTime() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
        child: Column(
          children: [
            const SurveyBubbleHeader(
              message: 'Thời gian học tập hàng\nngày của bạn là:',
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                itemCount: _timeOptions.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final String option = _timeOptions[index];
                  return SurveyOptionTile(
                    label: option,
                    isSelected: _selectedTime == option,
                    onTap: () => setState(() => _selectedTime = option),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            AuthPrimaryButton(
              label: 'Tiếp tục',
              onPressed: _selectedTime != null ? _goNext : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep4Ready() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 36, 28, 32),
        child: Column(
          children: [
            const Spacer(flex: 1),
            const Text(
              'Học thôi nào!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: AuthColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              flex: 5,
              child: Center(
                child: Image.asset(
                  'assets/images/mascot/onboarding_1.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Text('🐧', style: TextStyle(fontSize: 120)),
                  ),
                ),
              ),
            ),
            const Spacer(flex: 1),
            AuthPrimaryButton(
              label: _isSaving ? 'Đang lưu...' : 'Bắt đầu',
              onPressed: _isSaving ? null : _handleComplete,
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15.5,
        fontWeight: FontWeight.w700,
        color: AuthColors.darkText,
      ),
    );
  }
}

class _DateSegmentInput extends StatelessWidget {
  const _DateSegmentInput({
    required this.controller,
    required this.hint,
    required this.maxLength,
    this.isLast = false,
  });

  final TextEditingController controller;
  final String hint;
  final int maxLength;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textAlign: TextAlign.center,
      keyboardType: TextInputType.number,
      textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(maxLength),
      ],
      style: const TextStyle(
        fontSize: 15.5,
        color: AuthColors.darkText,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontSize: 15,
          color: AuthColors.hintText,
          fontWeight: FontWeight.w500,
        ),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }
}

class _StepProgressBar extends StatelessWidget {
  const _StepProgressBar({
    required this.currentStep,
    required this.totalSteps,
  });

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    const double badgeSize = 26;
    const double trackHeight = 14;

    return SizedBox(
      height: badgeSize,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double maxWidth = constraints.maxWidth;
          final double usableWidth = maxWidth - badgeSize;
          final double progressRatio = switch (currentStep) {
            1 => 0.0,
            2 => 0.34,
            3 => 0.67,
            _ => 1.0,
          };
          final double badgeLeft = usableWidth * progressRatio;

          return Stack(
            alignment: Alignment.centerLeft,
            children: [
              // Track background
              Container(
                width: maxWidth,
                height: trackHeight,
                decoration: BoxDecoration(
                  color: AuthColors.trackBg,
                  borderRadius: BorderRadius.circular(trackHeight / 2),
                ),
              ),
              // Active fill
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                width: badgeLeft + badgeSize / 2 + 4,
                height: trackHeight,
                decoration: BoxDecoration(
                  color: AuthColors.primary,
                  borderRadius: BorderRadius.circular(trackHeight / 2),
                ),
              ),
              // Right-end total step badge
              if (currentStep < totalSteps)
                Positioned(
                  right: 0,
                  child: Container(
                    width: badgeSize,
                    height: badgeSize,
                    decoration: const BoxDecoration(
                      color: AuthColors.stepBadgeInactive,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$totalSteps',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AuthColors.bodyText,
                      ),
                    ),
                  ),
                ),
              // Current step badge
              AnimatedPositioned(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                left: badgeLeft,
                child: Container(
                  width: badgeSize,
                  height: badgeSize,
                  decoration: const BoxDecoration(
                    color: AuthColors.primary,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$currentStep',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
