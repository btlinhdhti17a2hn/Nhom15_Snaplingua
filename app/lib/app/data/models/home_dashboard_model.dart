class QuestItem {
  const QuestItem({
    required this.id,
    required this.title,
    required this.current,
    required this.target,
    required this.mascotAsset,
  });

  final String id;
  final String title;
  final int current;
  final int target;
  final String mascotAsset;

  double get progress => target <= 0 ? 0 : (current / target).clamp(0.0, 1.0);
  int get percent => (progress * 100).round();
  bool get isCompleted => target > 0 && current >= target;

  factory QuestItem.fromJson(Map<String, dynamic> json) {
    return QuestItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      current: _toInt(json['current']),
      target: _toInt(json['target']),
      mascotAsset: (json['mascot_asset'] ??
              'assets/images/mascot/home_quest_chest.png')
          .toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'current': current,
      'target': target,
      'mascot_asset': mascotAsset,
    };
  }

  QuestItem copyWith({
    String? id,
    String? title,
    int? current,
    int? target,
    String? mascotAsset,
  }) {
    return QuestItem(
      id: id ?? this.id,
      title: title ?? this.title,
      current: current ?? this.current,
      target: target ?? this.target,
      mascotAsset: mascotAsset ?? this.mascotAsset,
    );
  }
}

/// Maps directly to SnapLingua's SQL Server schema (`daily_progress`,
/// `user_goals`, `personal_words`, `posts`, and gamification balances).
class HomeDashboardData {
  const HomeDashboardData({
    required this.coins,
    required this.gems,
    required this.streak,
    required this.newWordsDone,
    required this.newWordsGoal,
    required this.reviewDone,
    required this.reviewGoal,
    required this.monthlyQuest,
    required this.dailyQuests,
  });

  final int coins;
  final int gems;
  final int streak;

  /// From `daily_progress.new_learned`
  final int newWordsDone;

  /// From `daily_progress.new_target` (or `user_goals.daily_new_target`)
  final int newWordsGoal;

  /// From `daily_progress.review_done`
  final int reviewDone;

  /// From `daily_progress.review_due`
  final int reviewGoal;

  final QuestItem monthlyQuest;
  final List<QuestItem> dailyQuests;

  double get newWordsProgress =>
      newWordsGoal <= 0 ? 0 : (newWordsDone / newWordsGoal).clamp(0.0, 1.0);

  double get reviewProgress =>
      reviewGoal <= 0 ? 0 : (reviewDone / reviewGoal).clamp(0.0, 1.0);

  factory HomeDashboardData.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawDaily =
        (json['daily_quests'] as List<dynamic>?) ?? const [];
    return HomeDashboardData(
      coins: _toInt(json['coins']),
      gems: _toInt(json['gems']),
      streak: _toInt(json['streak']),
      newWordsDone: _toInt(json['new_learned']),
      newWordsGoal: _toInt(json['new_target'], fallback: 15),
      reviewDone: _toInt(json['review_done']),
      reviewGoal: _toInt(json['review_due']),
      monthlyQuest: json['monthly_quest'] is Map<String, dynamic>
          ? QuestItem.fromJson(json['monthly_quest'] as Map<String, dynamic>)
          : const QuestItem(
              id: 'monthly',
              title: 'Nhiệm vụ\ntháng Chín',
              current: 0,
              target: 20,
              mascotAsset: 'assets/images/mascot/home_quest_chest.png',
            ),
      dailyQuests: rawDaily
          .whereType<Map<String, dynamic>>()
          .map(QuestItem.fromJson)
          .toList(),
    );
  }

  HomeDashboardData copyWith({
    int? coins,
    int? gems,
    int? streak,
    int? newWordsDone,
    int? newWordsGoal,
    int? reviewDone,
    int? reviewGoal,
    QuestItem? monthlyQuest,
    List<QuestItem>? dailyQuests,
  }) {
    return HomeDashboardData(
      coins: coins ?? this.coins,
      gems: gems ?? this.gems,
      streak: streak ?? this.streak,
      newWordsDone: newWordsDone ?? this.newWordsDone,
      newWordsGoal: newWordsGoal ?? this.newWordsGoal,
      reviewDone: reviewDone ?? this.reviewDone,
      reviewGoal: reviewGoal ?? this.reviewGoal,
      monthlyQuest: monthlyQuest ?? this.monthlyQuest,
      dailyQuests: dailyQuests ?? this.dailyQuests,
    );
  }

  static const HomeDashboardData sample = HomeDashboardData(
    coins: 160,
    gems: 2,
    streak: 15,
    newWordsDone: 9,
    newWordsGoal: 15,
    reviewDone: 1,
    reviewGoal: 30,
    monthlyQuest: QuestItem(
      id: 'monthly_sept',
      title: 'Nhiệm vụ\ntháng Chín',
      current: 3,
      target: 20,
      mascotAsset: 'assets/images/mascot/sticker_september.png',
    ),
    dailyQuests: [
      QuestItem(
        id: 'daily_camera_words',
        title: 'Lưu 5 từ mới qua hình ảnh',
        current: 3,
        target: 5,
        mascotAsset: 'assets/images/mascot/home_quest_chest.png',
      ),
      QuestItem(
        id: 'daily_review_words',
        title: 'Ôn tập 30 từ vựng',
        current: 1,
        target: 30,
        mascotAsset: 'assets/images/mascot/home_quest_chest.png',
      ),
      QuestItem(
        id: 'daily_community_post',
        title: 'Đăng hình ảnh lên cộng đồng 1 lần',
        current: 0,
        target: 1,
        mascotAsset: 'assets/images/mascot/home_quest_chest.png',
      ),
    ],
  );
}

int _toInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}
