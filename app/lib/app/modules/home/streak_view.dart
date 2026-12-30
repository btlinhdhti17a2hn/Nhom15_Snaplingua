import 'package:material_ui/material_ui.dart';

import '../../data/models/streak_model.dart';
import '../../data/repositories/streak_repository.dart';
import '../../data/services/api_service.dart';

export '../../data/models/streak_model.dart';
export '../../data/repositories/streak_repository.dart';

class StreakView extends StatefulWidget {
  const StreakView({
    super.key,
    this.userId,
    this.initialYear,
    this.initialMonth,
    this.repository,
    this.initialData,
  });

  final int? userId;
  final int? initialYear;
  final int? initialMonth;
  final StreakRepository? repository;
  final StreakMonthData? initialData;

  @override
  State<StreakView> createState() => _StreakViewState();
}

class _StreakViewState extends State<StreakView> {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _indigoText = Color(0xFF4347A6);
  static const Color _cardBorder = Color(0xFF5DAEF2);
  static const Color _studiedColor = Color(0xFFFEB724);
  static const Color _frozenColor = Color(0xFF98ECF8);
  static const Color _calendarDayBlue = Color(0xFF1E5EE2);
  static const Color _weekdayGray = Color(0xFF6B7280);

  static const List<String> _weekdays = ['S', 'M', 'T', 'W', 'TH', 'F', 'S'];

  late final StreakRepository _repository;
  late int _year;
  late int _month;
  StreakMonthData? _data;
  bool _isLoading = false;
  Object? _error;

  int? get _effectiveUserId {
    final id = widget.userId ?? ApiService.currentUserId;
    if (id == null || id <= 0) return null;
    return id;
  }

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? const ApiStreakRepository();
    final DateTime now = DateTime.now();
    _year = widget.initialData?.year ?? widget.initialYear ?? now.year;
    _month = widget.initialData?.month ?? widget.initialMonth ?? now.month;

    if (widget.initialData != null) {
      _data = widget.initialData;
    } else {
      _loadMonth();
    }
  }

  Future<void> _loadMonth() async {
    final int? userId = _effectiveUserId;
    if (userId == null) {
      setState(() {
        _isLoading = false;
        _error = 'Chưa đăng nhập tài khoản.';
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final StreakMonthData result = await _repository.fetchMonth(
        userId: userId,
        year: _year,
        month: _month,
      );
      if (!mounted) return;
      setState(() {
        _data = result;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _isLoading = false;
      });
    }
  }

  void _changeMonth(int delta) {
    final DateTime next = DateTime(_year, _month + delta, 1);
    setState(() {
      _year = next.year;
      _month = next.month;
    });
    _loadMonth();
  }

  @override
  Widget build(BuildContext context) {
    final StreakMonthData data = _data ??
        StreakMonthData(
          year: _year,
          month: _month,
          currentStreak: 0,
          studiedDays: const {},
          frozenDays: const {},
        );

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: RefreshIndicator(
                color: _primary,
                onRefresh: _loadMonth,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                  child: Column(
                    children: [
                      _buildHeroSection(data.currentStreak),
                      const SizedBox(height: 20),
                      _buildMonthSelector(),
                      const SizedBox(height: 14),
                      _buildStatsRow(data),
                      const SizedBox(height: 20),
                      if (_isLoading && _data == null)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: CircularProgressIndicator(color: _primary),
                        )
                      else if (_error != null && _data == null)
                        _buildErrorState()
                      else
                        _buildCalendarCard(data),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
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
          const Text(
            'Streak',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: _darkText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSection(int streakCount) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/icons/streak_flame.png',
            width: 112,
            height: 112,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, _, _) => const Icon(
              Icons.local_fire_department_rounded,
              size: 96,
              color: _primary,
            ),
          ),
          const SizedBox(width: 20),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$streakCount',
                  style: const TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.w900,
                    height: 0.98,
                    color: _indigoText,
                  ),
                ),
                const SizedBox(height: 6),
                const FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'ngày streak!',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: _indigoText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'tháng $_month năm $_year',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _darkText,
            ),
          ),
        ),
        IconButton(
          onPressed: () => _changeMonth(-1),
          icon: const Icon(
            Icons.chevron_left_rounded,
            size: 28,
            color: Color(0xFF8E95A2),
          ),
          tooltip: 'Tháng trước',
        ),
        IconButton(
          onPressed: () => _changeMonth(1),
          icon: const Icon(
            Icons.chevron_right_rounded,
            size: 28,
            color: Color(0xFF8E95A2),
          ),
          tooltip: 'Tháng sau',
        ),
      ],
    );
  }

  Widget _buildStatsRow(StreakMonthData data) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            imageAsset: 'assets/icons/streak_flame.png',
            value: '${data.studiedCount}',
            label: 'ngày học',
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _buildStatCard(
            imageAsset: 'assets/images/items/streak_freeze.png',
            value: '${data.frozenCount}',
            label: 'số đá băng\nđã dùng',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String imageAsset,
    required String value,
    required String label,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 100),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorder, width: 1.4),
      ),
      child: Row(
        children: [
          Image.asset(
            imageAsset,
            width: 54,
            height: 58,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, _, _) => const Icon(
              Icons.local_fire_department_rounded,
              size: 44,
              color: _primary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    height: 1.0,
                    color: _indigoText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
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

  Widget _buildCalendarCard(StreakMonthData data) {
    final DateTime firstDay = DateTime(_year, _month, 1);
    final int daysInMonth = DateTime(_year, _month + 1, 0).day;
    // Sunday-first offset: Sun=0, Mon=1, ..., Sat=6
    final int leadingEmpty = firstDay.weekday % 7;
    final int totalCells = leadingEmpty + daysInMonth;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: _weekdays
                  .map(
                    (label) => Expanded(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: _weekdayGray,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFEFF2F6)),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 4,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              if (index < leadingEmpty) {
                return const SizedBox.shrink();
              }
              final int day = index - leadingEmpty + 1;
              final StreakDayStatus status = data.statusForDay(day);

              Color? circleColor;
              if (status == StreakDayStatus.studied) {
                circleColor = _studiedColor;
              } else if (status == StreakDayStatus.frozen) {
                circleColor = _frozenColor;
              }

              return Center(
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: circleColor,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$day',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _calendarDayBlue,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const Text(
            'Không tải được lịch streak',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _loadMonth,
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }
}
