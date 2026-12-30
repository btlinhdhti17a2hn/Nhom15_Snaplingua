enum StreakDayStatus {
  none,
  studied,
  frozen,
}

/// Monthly streak snapshot mapping to `daily_progress` and `STREAK_FREEZE`
/// usage in `database/snaplingua_v2.sql`.
class StreakMonthData {
  const StreakMonthData({
    required this.year,
    required this.month,
    required this.currentStreak,
    required this.studiedDays,
    required this.frozenDays,
  });

  final int year;
  final int month;
  final int currentStreak;

  /// Day-of-month integers (1..31) where the user completed learning.
  final Set<int> studiedDays;

  /// Day-of-month integers (1..31) where a streak freeze item was consumed.
  final Set<int> frozenDays;

  int get studiedCount => studiedDays.length;
  int get frozenCount => frozenDays.length;

  StreakDayStatus statusForDay(int day) {
    if (studiedDays.contains(day)) return StreakDayStatus.studied;
    if (frozenDays.contains(day)) return StreakDayStatus.frozen;
    return StreakDayStatus.none;
  }

  factory StreakMonthData.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawStudied =
        (json['studied_days'] as List<dynamic>?) ?? const [];
    final List<dynamic> rawFrozen =
        (json['frozen_days'] as List<dynamic>?) ?? const [];

    return StreakMonthData(
      year: _toInt(json['year'], fallback: 2025),
      month: _toInt(json['month'], fallback: 8),
      currentStreak: _toInt(json['current_streak']),
      studiedDays: rawStudied.map((e) => _toInt(e)).where((d) => d > 0).toSet(),
      frozenDays: rawFrozen.map((e) => _toInt(e)).where((d) => d > 0).toSet(),
    );
  }

  static const StreakMonthData sampleAugust2025 = StreakMonthData(
    year: 2025,
    month: 8,
    currentStreak: 15,
    studiedDays: {
      6,
      8,
      9,
      10,
      11,
      14,
      16,
      18,
      19,
      20,
      21,
      22,
      23,
      25,
      26,
    },
    frozenDays: {7, 12, 13, 15, 24},
  );
}

int _toInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}
