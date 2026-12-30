import '../models/home_dashboard_model.dart';
import '../services/api_service.dart';

/// Abstraction between [HomeView] and the data layer.
abstract class HomeRepository {
  Future<HomeDashboardData> fetchDashboard({required int userId});
}

class ApiHomeRepository implements HomeRepository {
  const ApiHomeRepository();

  @override
  Future<HomeDashboardData> fetchDashboard({required int userId}) async {
    final json = await ApiService.getHomeDashboard(userId);
    return HomeDashboardData.fromJson(json);
  }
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
