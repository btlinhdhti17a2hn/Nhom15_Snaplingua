import '../models/home_dashboard_model.dart';

/// Abstraction between [HomeView] and the data layer.
///
/// When your backend API (connected to SQL Server `SnapLingua`) is ready,
/// implement `ApiHomeRepository implements HomeRepository`, call your endpoint
/// (e.g. `GET /users/{userId}/home-dashboard`), and return
/// `HomeDashboardData.fromJson(responseJson)`.
///
/// Suggested SQL fields (matching `database/snaplingua_v2.sql`):
/// - `daily_progress`: `new_learned`, `new_target`, `review_done`, `review_due`, `streak`
/// - `personal_words` (today, `source = 'camera'`): camera words quest progress
/// - `posts` (today): community post quest progress
abstract class HomeRepository {
  Future<HomeDashboardData> fetchDashboard({required int userId});
}

class MockHomeRepository implements HomeRepository {
  const MockHomeRepository({
    this.data = HomeDashboardData.sample,
    this.delay = Duration.zero,
  });

  final HomeDashboardData data;
  final Duration delay;

  @override
  Future<HomeDashboardData> fetchDashboard({required int userId}) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    return data;
  }
}
