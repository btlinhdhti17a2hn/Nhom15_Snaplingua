import '../models/streak_model.dart';
import '../services/api_service.dart';

/// Abstraction for loading monthly streak logs from SQL Server
/// (`daily_progress` + `user_inventory` freeze usage).
abstract class StreakRepository {
  Future<StreakMonthData> fetchMonth({
    required int userId,
    required int year,
    required int month,
  });
}

class ApiStreakRepository implements StreakRepository {
  const ApiStreakRepository();

  @override
  Future<StreakMonthData> fetchMonth({
    required int userId,
    required int year,
    required int month,
  }) async {
    final json = await ApiService.getStreak(
      userId,
      year: year,
      month: month,
    );
    return StreakMonthData.fromJson(json);
  }
}

class MockStreakRepository implements StreakRepository {
  const MockStreakRepository({
    this.sample = StreakMonthData.sampleAugust2025,
  });

  final StreakMonthData sample;

  @override
  Future<StreakMonthData> fetchMonth({
    required int userId,
    required int year,
    required int month,
  }) async {
    if (year == sample.year && month == sample.month) {
      return sample;
    }
    return StreakMonthData(
      year: year,
      month: month,
      currentStreak: sample.currentStreak,
      studiedDays: const {},
      frozenDays: const {},
    );
  }
}
