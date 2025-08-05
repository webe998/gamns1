import '../models/economy_models.dart';

// Achievement model
class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int points;
  final AchievementCategory category;
  final AchievementTier tier;
  final Map<String, int> requirements;
  final DateTime? unlockedAt;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.points,
    required this.category,
    required this.tier,
    required this.requirements,
    this.unlockedAt,
  });

  Achievement copyWith({DateTime? unlockedAt}) {
    return Achievement(
      id: id,
      title: title,
      description: description,
      icon: icon,
      points: points,
      category: category,
      tier: tier,
      requirements: requirements,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon,
      'points': points,
      'category': category.toString(),
      'tier': tier.toString(),
      'requirements': requirements,
      'unlockedAt': unlockedAt?.millisecondsSinceEpoch,
    };
  }

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      points: json['points'] as int,
      category: AchievementCategory.values.firstWhere(
        (e) => e.toString() == json['category'],
        orElse: () => AchievementCategory.progression,
      ),
      tier: AchievementTier.values.firstWhere(
        (e) => e.toString() == json['tier'],
        orElse: () => AchievementTier.bronze,
      ),
      requirements: Map<String, int>.from(json['requirements'] as Map),
      unlockedAt: json['unlockedAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(json['unlockedAt'] as int)
          : null,
    );
  }

  String get categoryName {
    switch (category) {
      case AchievementCategory.progression:
        return 'Progression';
      case AchievementCategory.performance:
        return 'Performance';
      case AchievementCategory.engagement:
        return 'Engagement';
      case AchievementCategory.social:
        return 'Social';
      case AchievementCategory.special:
        return 'Special';
    }
  }

  String get tierName {
    switch (tier) {
      case AchievementTier.bronze:
        return 'Bronze';
      case AchievementTier.silver:
        return 'Silver';
      case AchievementTier.gold:
        return 'Gold';
      case AchievementTier.platinum:
        return 'Platinum';
    }
  }

  bool get isUnlocked => unlockedAt != null;
}

// Daily challenge model
class DailyChallenge {
  final String id;
  final String type;
  final String title;
  final String description;
  final int targetValue;
  final int currentProgress;
  final int pointsReward;
  final DateTime date;
  final bool isCompleted;

  const DailyChallenge({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.targetValue,
    required this.currentProgress,
    required this.pointsReward,
    required this.date,
    required this.isCompleted,
  });

  DailyChallenge copyWith({
    int? currentProgress,
    bool? isCompleted,
  }) {
    return DailyChallenge(
      id: id,
      type: type,
      title: title,
      description: description,
      targetValue: targetValue,
      currentProgress: currentProgress ?? this.currentProgress,
      pointsReward: pointsReward,
      date: date,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'description': description,
      'targetValue': targetValue,
      'currentProgress': currentProgress,
      'pointsReward': pointsReward,
      'date': date.millisecondsSinceEpoch,
      'isCompleted': isCompleted,
    };
  }

  factory DailyChallenge.fromJson(Map<String, dynamic> json) {
    return DailyChallenge(
      id: json['id'] as String,
      type: json['type'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      targetValue: json['targetValue'] as int,
      currentProgress: json['currentProgress'] as int,
      pointsReward: json['pointsReward'] as int,
      date: DateTime.fromMillisecondsSinceEpoch(json['date'] as int),
      isCompleted: json['isCompleted'] as bool,
    );
  }

  double get progressPercentage => 
      (currentProgress / targetValue).clamp(0.0, 1.0);

  String get progressText => '$currentProgress / $targetValue';

  bool get isExpiring {
    final now = DateTime.now();
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);
    return now.isAfter(endOfDay.subtract(const Duration(hours: 2)));
  }
}

// Weekly goal model
class WeeklyGoal {
  final String id;
  final String title;
  final String description;
  final int targetValue;
  final int currentProgress;
  final int pointsReward;
  final DateTime startDate;
  final DateTime endDate;
  final bool isCompleted;
  final String category;

  const WeeklyGoal({
    required this.id,
    required this.title,
    required this.description,
    required this.targetValue,
    required this.currentProgress,
    required this.pointsReward,
    required this.startDate,
    required this.endDate,
    required this.isCompleted,
    required this.category,
  });

  WeeklyGoal copyWith({
    int? currentProgress,
    bool? isCompleted,
  }) {
    return WeeklyGoal(
      id: id,
      title: title,
      description: description,
      targetValue: targetValue,
      currentProgress: currentProgress ?? this.currentProgress,
      pointsReward: pointsReward,
      startDate: startDate,
      endDate: endDate,
      isCompleted: isCompleted ?? this.isCompleted,
      category: category,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'targetValue': targetValue,
      'currentProgress': currentProgress,
      'pointsReward': pointsReward,
      'startDate': startDate.millisecondsSinceEpoch,
      'endDate': endDate.millisecondsSinceEpoch,
      'isCompleted': isCompleted,
      'category': category,
    };
  }

  factory WeeklyGoal.fromJson(Map<String, dynamic> json) {
    return WeeklyGoal(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      targetValue: json['targetValue'] as int,
      currentProgress: json['currentProgress'] as int,
      pointsReward: json['pointsReward'] as int,
      startDate: DateTime.fromMillisecondsSinceEpoch(json['startDate'] as int),
      endDate: DateTime.fromMillisecondsSinceEpoch(json['endDate'] as int),
      isCompleted: json['isCompleted'] as bool,
      category: json['category'] as String,
    );
  }

  double get progressPercentage => 
      (currentProgress / targetValue).clamp(0.0, 1.0);

  String get progressText => '$currentProgress / $targetValue';

  int get daysRemaining {
    final now = DateTime.now();
    return endDate.difference(now).inDays.clamp(0, 7);
  }

  bool get isExpiring => daysRemaining <= 1;
}

// Reward milestone model (enhanced from economy_models.dart)
class RewardMilestone {
  final String id;
  final int pointsRequired;
  final String title;
  final String description;
  final MilestoneReward reward;
  final bool isCompleted;
  final DateTime? completedAt;

  const RewardMilestone({
    required this.id,
    required this.pointsRequired,
    required this.title,
    required this.description,
    required this.reward,
    this.isCompleted = false,
    this.completedAt,
  });

  RewardMilestone copyWith({
    bool? isCompleted,
    DateTime? completedAt,
  }) {
    return RewardMilestone(
      id: id,
      pointsRequired: pointsRequired,
      title: title,
      description: description,
      reward: reward,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pointsRequired': pointsRequired,
      'title': title,
      'description': description,
      'reward': reward.toJson(),
      'isCompleted': isCompleted,
      'completedAt': completedAt?.millisecondsSinceEpoch,
    };
  }

  factory RewardMilestone.fromJson(Map<String, dynamic> json) {
    return RewardMilestone(
      id: json['id'] as String,
      pointsRequired: json['pointsRequired'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      reward: MilestoneReward.fromJson(json['reward'] as Map<String, dynamic>),
      isCompleted: json['isCompleted'] as bool,
      completedAt: json['completedAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(json['completedAt'] as int)
          : null,
    );
  }

  double getProgress(int currentPoints) {
    return (currentPoints / pointsRequired).clamp(0.0, 1.0);
  }
}

// Enhanced milestone reward model
class MilestoneReward {
  final MilestoneRewardType type;
  final int value;
  final String description;
  final Map<String, dynamic> metadata;

  const MilestoneReward({
    required this.type,
    required this.value,
    required this.description,
    this.metadata = const {},
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type.toString(),
      'value': value,
      'description': description,
      'metadata': metadata,
    };
  }

  factory MilestoneReward.fromJson(Map<String, dynamic> json) {
    return MilestoneReward(
      type: MilestoneRewardType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => MilestoneRewardType.points,
      ),
      value: json['value'] as int,
      description: json['description'] as String,
      metadata: Map<String, dynamic>.from(json['metadata'] as Map),
    );
  }

  String get typeDisplayName {
    switch (type) {
      case MilestoneRewardType.points:
        return 'Bonus Points';
      case MilestoneRewardType.giftCard:
        return 'Gift Card';
      case MilestoneRewardType.powerUp:
        return 'Power-up';
      case MilestoneRewardType.cosmetic:
        return 'Cosmetic Item';
      case MilestoneRewardType.multiplier:
        return 'Point Multiplier';
      case MilestoneRewardType.unlock:
        return 'Feature Unlock';
    }
  }
}

// Daily reward result model
class DailyRewardResult {
  final bool success;
  final int pointsEarned;
  final int streakLength;
  final String message;
  final double? streakMultiplier;
  final double? tierMultiplier;

  const DailyRewardResult({
    required this.success,
    required this.pointsEarned,
    required this.streakLength,
    required this.message,
    this.streakMultiplier,
    this.tierMultiplier,
  });

  String get streakBadge {
    if (streakLength >= 30) return '🌟';
    if (streakLength >= 14) return '💎';
    if (streakLength >= 7) return '🔥';
    if (streakLength >= 3) return '⚡';
    return '🎯';
  }
}

// Tier update result model
class TierUpdateResult {
  final UserTier oldTier;
  final UserTier newTier;
  final List<TierReward> rewards;

  const TierUpdateResult({
    required this.oldTier,
    required this.newTier,
    required this.rewards,
  });
}

// Tier reward model
class TierReward {
  final String title;
  final String description;

  const TierReward(this.title, this.description);
}

// Reward recommendation model
class RewardRecommendation {
  final String title;
  final String description;
  final RecommendationPriority priority;
  final int estimatedReward;
  final String action;

  const RewardRecommendation({
    required this.title,
    required this.description,
    required this.priority,
    required this.estimatedReward,
    required this.action,
  });

  String get priorityText {
    switch (priority) {
      case RecommendationPriority.high:
        return 'High Priority';
      case RecommendationPriority.medium:
        return 'Medium Priority';
      case RecommendationPriority.low:
        return 'Low Priority';
    }
  }

  String get priorityIcon {
    switch (priority) {
      case RecommendationPriority.high:
        return '🔥';
      case RecommendationPriority.medium:
        return '⭐';
      case RecommendationPriority.low:
        return '💡';
    }
  }
}

// Enums
enum AchievementCategory {
  progression,
  performance,
  engagement,
  social,
  special,
}

enum AchievementTier {
  bronze,
  silver,
  gold,
  platinum,
}

enum UserTier {
  bronze,
  silver,
  gold,
  platinum,
}

enum RecommendationPriority {
  low,
  medium,
  high,
}

// Achievement progress model
class AchievementProgress {
  final String achievementId;
  final Map<String, int> currentValues;
  final Map<String, int> requiredValues;
  final double overallProgress;
  final List<String> completedRequirements;
  final List<String> pendingRequirements;

  const AchievementProgress({
    required this.achievementId,
    required this.currentValues,
    required this.requiredValues,
    required this.overallProgress,
    required this.completedRequirements,
    required this.pendingRequirements,
  });

  factory AchievementProgress.calculate(
    Achievement achievement,
    Map<String, dynamic> userStats,
  ) {
    final currentValues = <String, int>{};
    final completed = <String>[];
    final pending = <String>[];
    double totalProgress = 0.0;

    for (final requirement in achievement.requirements.entries) {
      final key = requirement.key;
      final required = requirement.value;
      final current = (userStats[key] as num?)?.toInt() ?? 0;
      
      currentValues[key] = current;
      
      if (current >= required) {
        completed.add(key);
        totalProgress += 1.0;
      } else {
        pending.add(key);
        totalProgress += (current / required);
      }
    }

    final overallProgress = totalProgress / achievement.requirements.length;

    return AchievementProgress(
      achievementId: achievement.id,
      currentValues: currentValues,
      requiredValues: achievement.requirements,
      overallProgress: overallProgress,
      completedRequirements: completed,
      pendingRequirements: pending,
    );
  }

  bool get isComplete => pendingRequirements.isEmpty;
  
  String get progressText => 
      '${completedRequirements.length}/${requiredValues.length} requirements met';
}

// User statistics model for reward calculations
class UserRewardStats {
  final int totalPoints;
  final int levelsCompleted;
  final int perfectScores;
  final int fastCompletions;
  final int consecutiveAccuracy;
  final int dailyStreak;
  final int pointsSpent;
  final int earlyMorningPlay;
  final int lateNightPlay;
  final int weekendLevels;
  final DateTime lastPlayDate;
  final Map<String, int> categoryStats;

  const UserRewardStats({
    required this.totalPoints,
    required this.levelsCompleted,
    required this.perfectScores,
    required this.fastCompletions,
    required this.consecutiveAccuracy,
    required this.dailyStreak,
    required this.pointsSpent,
    required this.earlyMorningPlay,
    required this.lateNightPlay,
    required this.weekendLevels,
    required this.lastPlayDate,
    required this.categoryStats,
  });

  Map<String, dynamic> toMap() {
    return {
      'total_points': totalPoints,
      'levels_completed': levelsCompleted,
      'perfect_accuracy': perfectScores,
      'fast_completion': fastCompletions,
      'consistent_accuracy': consecutiveAccuracy,
      'daily_streak': dailyStreak,
      'points_spent': pointsSpent,
      'early_morning_play': earlyMorningPlay,
      'late_night_play': lateNightPlay,
      'weekend_levels': weekendLevels,
      // Daily challenge specific stats
      'complete_levels': levelsCompleted,
      'earn_points': totalPoints,
      'answer_correctly': perfectScores * 5, // Estimate
      'play_consecutive': dailyStreak > 0 ? 1 : 0,
      'speed_run': fastCompletions,
      // Weekly goal specific stats
      'completion': levelsCompleted,
      'points': totalPoints,
    };
  }

  UserRewardStats copyWith({
    int? totalPoints,
    int? levelsCompleted,
    int? perfectScores,
    int? fastCompletions,
    int? consecutiveAccuracy,
    int? dailyStreak,
    int? pointsSpent,
    int? earlyMorningPlay,
    int? lateNightPlay,
    int? weekendLevels,
    DateTime? lastPlayDate,
    Map<String, int>? categoryStats,
  }) {
    return UserRewardStats(
      totalPoints: totalPoints ?? this.totalPoints,
      levelsCompleted: levelsCompleted ?? this.levelsCompleted,
      perfectScores: perfectScores ?? this.perfectScores,
      fastCompletions: fastCompletions ?? this.fastCompletions,
      consecutiveAccuracy: consecutiveAccuracy ?? this.consecutiveAccuracy,
      dailyStreak: dailyStreak ?? this.dailyStreak,
      pointsSpent: pointsSpent ?? this.pointsSpent,
      earlyMorningPlay: earlyMorningPlay ?? this.earlyMorningPlay,
      lateNightPlay: lateNightPlay ?? this.lateNightPlay,
      weekendLevels: weekendLevels ?? this.weekendLevels,
      lastPlayDate: lastPlayDate ?? this.lastPlayDate,
      categoryStats: categoryStats ?? this.categoryStats,
    );
  }
}