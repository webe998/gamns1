
// Transaction model
class Transaction {
  final String id;
  final TransactionType type;
  final int amount;
  final String source;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;
  final List<PointsBonus> bonuses;

  const Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.source,
    required this.timestamp,
    required this.metadata,
    this.bonuses = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString(),
      'amount': amount,
      'source': source,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'metadata': metadata,
      'bonuses': bonuses.map((b) => b.toJson()).toList(),
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      type: TransactionType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => TransactionType.earn,
      ),
      amount: json['amount'] as int,
      source: json['source'] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
      metadata: Map<String, dynamic>.from(json['metadata'] as Map),
      bonuses: (json['bonuses'] as List? ?? [])
          .map((b) => PointsBonus.fromJson(b as Map<String, dynamic>))
          .toList(),
    );
  }

  String get displayAmount {
    return type == TransactionType.earn ? '+$amount' : '-${amount.abs()}';
  }

  String get displaySource {
    switch (source) {
      case 'EarningSource.levelCompletion':
        return 'Level Completed';
      case 'EarningSource.perfectScore':
        return 'Perfect Score';
      case 'EarningSource.speedBonus':
        return 'Speed Bonus';
      case 'EarningSource.streakBonus':
        return 'Streak Bonus';
      case 'EarningSource.dailyBonus':
        return 'Daily Bonus';
      case 'EarningSource.referralBonus':
        return 'Referral Bonus';
      case 'SpendingCategory.giftCard':
        return 'Gift Card';
      case 'SpendingCategory.powerUp':
        return 'Power-up';
      case 'SpendingCategory.cosmetic':
        return 'Cosmetic';
      default:
        return source;
    }
  }
}

// Points bonus model
class PointsBonus {
  final String reason;
  final int amount;

  const PointsBonus(this.reason, this.amount);

  Map<String, dynamic> toJson() {
    return {
      'reason': reason,
      'amount': amount,
    };
  }

  factory PointsBonus.fromJson(Map<String, dynamic> json) {
    return PointsBonus(
      json['reason'] as String,
      json['amount'] as int,
    );
  }
}

// Price adjustment model for dynamic pricing
class PriceAdjustment {
  final String itemId;
  final double multiplier;
  final DateTime lastUpdate;
  final String reason;

  const PriceAdjustment({
    required this.itemId,
    required this.multiplier,
    required this.lastUpdate,
    required this.reason,
  });

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'multiplier': multiplier,
      'lastUpdate': lastUpdate.millisecondsSinceEpoch,
      'reason': reason,
    };
  }

  factory PriceAdjustment.fromJson(Map<String, dynamic> json) {
    return PriceAdjustment(
      itemId: json['itemId'] as String,
      multiplier: (json['multiplier'] as num).toDouble(),
      lastUpdate: DateTime.fromMillisecondsSinceEpoch(json['lastUpdate'] as int),
      reason: json['reason'] as String,
    );
  }

  bool get isPriceIncreased => multiplier > 1.0;
  bool get isPriceDecreased => multiplier < 1.0;
  
  String get priceChangeDescription {
    if (multiplier > 1.1) {
      return 'High Demand (+${((multiplier - 1) * 100).toStringAsFixed(0)}%)';
    } else if (multiplier < 0.9) {
      return 'Sale Price (-${((1 - multiplier) * 100).toStringAsFixed(0)}%)';
    }
    return 'Regular Price';
  }
}

// Economy statistics model
class EconomyStats {
  final int totalEarned;
  final int totalSpent;
  final int currentBalance;
  final int netWorth;
  final double earningEfficiency; // Percentage of earned points still available
  final double spendingPower; // Current purchasing power
  final int totalEarned30Days;
  final int totalSpent30Days;
  final double avgDailyEarning;
  final int transactionCount;
  final List<TopPurchase> topPurchases;
  final DateTime lastCalculated;

  const EconomyStats({
    required this.totalEarned,
    required this.totalSpent,
    required this.currentBalance,
    required this.netWorth,
    required this.earningEfficiency,
    required this.spendingPower,
    required this.totalEarned30Days,
    required this.totalSpent30Days,
    required this.avgDailyEarning,
    required this.transactionCount,
    required this.topPurchases,
    required this.lastCalculated,
  });

  factory EconomyStats.empty() {
    return EconomyStats(
      totalEarned: 0,
      totalSpent: 0,
      currentBalance: 0,
      netWorth: 0,
      earningEfficiency: 0.0,
      spendingPower: 0.0,
      totalEarned30Days: 0,
      totalSpent30Days: 0,
      avgDailyEarning: 0.0,
      transactionCount: 0,
      topPurchases: [],
      lastCalculated: DateTime.now(),
    );
  }

  String get earningTrend {
    if (avgDailyEarning > 100) return 'Excellent';
    if (avgDailyEarning > 50) return 'Good';
    if (avgDailyEarning > 20) return 'Average';
    return 'Slow';
  }

  String get spendingRatio {
    if (totalEarned == 0) return '0%';
    final ratio = (totalSpent / totalEarned * 100);
    return '${ratio.toStringAsFixed(1)}%';
  }

  bool get isHealthyEconomy {
    return earningEfficiency > 30.0 && avgDailyEarning > 20.0;
  }
}

// Top purchase model
class TopPurchase {
  final String itemId;
  final int count;

  const TopPurchase(this.itemId, this.count);
}

// Earning recommendation model
class EarningRecommendation {
  final String title;
  final String description;
  final int potentialPoints;
  final RecommendationDifficulty difficulty;
  final Duration estimatedTime;

  const EarningRecommendation({
    required this.title,
    required this.description,
    required this.potentialPoints,
    required this.difficulty,
    required this.estimatedTime,
  });

  String get difficultyText {
    switch (difficulty) {
      case RecommendationDifficulty.easy:
        return 'Easy';
      case RecommendationDifficulty.medium:
        return 'Medium';
      case RecommendationDifficulty.hard:
        return 'Hard';
    }
  }

  String get estimatedTimeText {
    if (estimatedTime.inHours > 0) {
      return '${estimatedTime.inHours}h ${estimatedTime.inMinutes % 60}m';
    } else if (estimatedTime.inMinutes > 0) {
      return '${estimatedTime.inMinutes}m';
    } else {
      return '${estimatedTime.inSeconds}s';
    }
  }
}

// Spending insights model
class SpendingInsights {
  final int totalSpent;
  final int avgTransactionSize;
  final Map<String, int> categoryBreakdown;
  final SpendingTrend spendingTrend;
  final String topCategory;
  final DateTime lastUpdated;

  const SpendingInsights({
    required this.totalSpent,
    required this.avgTransactionSize,
    required this.categoryBreakdown,
    required this.spendingTrend,
    required this.topCategory,
    required this.lastUpdated,
  });

  factory SpendingInsights.empty() {
    return SpendingInsights(
      totalSpent: 0,
      avgTransactionSize: 0,
      categoryBreakdown: {},
      spendingTrend: SpendingTrend.stable,
      topCategory: 'None',
      lastUpdated: DateTime.now(),
    );
  }

  String get trendDescription {
    switch (spendingTrend) {
      case SpendingTrend.increasing:
        return 'Spending is increasing';
      case SpendingTrend.decreasing:
        return 'Spending is decreasing';
      case SpendingTrend.stable:
        return 'Spending is stable';
    }
  }
}

// Market overview model
class MarketOverview {
  final List<String> trendingItems;
  final List<String> discountedItems;
  final DateTime lastUpdate;

  const MarketOverview({
    required this.trendingItems,
    required this.discountedItems,
    required this.lastUpdate,
  });

  bool get hasHotDeals => discountedItems.isNotEmpty;
  bool get hasTrendingItems => trendingItems.isNotEmpty;
}

// Enhanced gift card model with dynamic pricing
class DynamicGiftCard {
  final String id;
  final String name;
  final String brand;
  final int basePointsCost;
  final int valueInINR;
  final String description;
  final String imageUrl;
  final bool isActive;
  final String category;
  final GiftCardTier tier;
  final double popularityScore;
  final DateTime? discountExpiry;
  final List<String> tags;

  const DynamicGiftCard({
    required this.id,
    required this.name,
    required this.brand,
    required this.basePointsCost,
    required this.valueInINR,
    required this.description,
    required this.imageUrl,
    this.isActive = true,
    required this.category,
    this.tier = GiftCardTier.standard,
    this.popularityScore = 0.0,
    this.discountExpiry,
    this.tags = const [],
  });

  double get pointsPerRupee => basePointsCost / valueInINR;
  
  bool get isOnSale => discountExpiry != null && 
      DateTime.now().isBefore(discountExpiry!);
      
  String get tierDisplayName {
    switch (tier) {
      case GiftCardTier.basic:
        return 'Basic';
      case GiftCardTier.standard:
        return 'Standard';
      case GiftCardTier.premium:
        return 'Premium';
      case GiftCardTier.exclusive:
        return 'Exclusive';
    }
  }
}

// Reward milestone model
class RewardMilestone {
  final int pointsRequired;
  final String title;
  final String description;
  final MilestoneReward reward;
  final bool isCompleted;
  final DateTime? completedAt;

  const RewardMilestone({
    required this.pointsRequired,
    required this.title,
    required this.description,
    required this.reward,
    this.isCompleted = false,
    this.completedAt,
  });

  double getProgress(int currentPoints) {
    return (currentPoints / pointsRequired).clamp(0.0, 1.0);
  }
}

// Milestone reward model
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
}

// Enums
enum TransactionType { earn, spend }

enum EarningSource {
  levelCompletion,
  perfectScore,
  speedBonus,
  streakBonus,
  dailyBonus,
  referralBonus,
  achievement,
  event,
}

enum SpendingCategory {
  giftCard,
  powerUp,
  cosmetic,
  boost,
  unlock,
}

enum RecommendationDifficulty { easy, medium, hard }

enum SpendingTrend { increasing, decreasing, stable }

enum GiftCardTier { basic, standard, premium, exclusive }

enum MilestoneRewardType {
  points,
  giftCard,
  powerUp,
  cosmetic,
  multiplier,
  unlock,
}

// Economic constants and configurations
class EconomicConfig {
  // Earning multipliers
  static const Map<String, double> difficultyMultipliers = {
    'easy': 1.0,
    'medium': 1.5,
    'hard': 2.0,
  };

  // Streak bonuses
  static const Map<int, double> streakBonuses = {
    3: 1.1,  // 10% bonus for 3-day streak
    5: 1.2,  // 20% bonus for 5-day streak
    7: 1.3,  // 30% bonus for 7-day streak
    14: 1.5, // 50% bonus for 14-day streak
    30: 2.0, // 100% bonus for 30-day streak
  };

  // Gift card pricing tiers (points per rupee)
  static const Map<GiftCardTier, double> tierPricing = {
    GiftCardTier.basic: 1.0,
    GiftCardTier.standard: 1.2,
    GiftCardTier.premium: 1.5,
    GiftCardTier.exclusive: 2.0,
  };

  // Time-based bonuses
  static const Map<String, double> timeBonuses = {
    'lightning': 2.0,  // Answer in <3 seconds
    'quick': 1.5,      // Answer in <7 seconds
    'steady': 1.2,     // Answer in <12 seconds
  };

  // Achievement point values
  static const Map<String, int> achievementPoints = {
    'first_level': 100,
    'perfect_week': 500,
    'speed_demon': 200,
    'knowledge_master': 1000,
    'streak_keeper': 300,
  };

  // Market dynamics
  static const double maxPriceInflation = 2.0;
  static const double maxPriceDeflation = 0.5;
  static const double volatilityFactor = 0.1;
  static const Duration priceUpdateCycle = Duration(hours: 6);

  // User tier benefits
  static const Map<String, Map<String, dynamic>> userTierBenefits = {
    'bronze': {
      'earningMultiplier': 1.0,
      'dailyBonusMultiplier': 1.0,
      'maxDailyEarning': 1000,
    },
    'silver': {
      'earningMultiplier': 1.1,
      'dailyBonusMultiplier': 1.2,
      'maxDailyEarning': 1500,
    },
    'gold': {
      'earningMultiplier': 1.25,
      'dailyBonusMultiplier': 1.5,
      'maxDailyEarning': 2500,
    },
    'platinum': {
      'earningMultiplier': 1.5,
      'dailyBonusMultiplier': 2.0,
      'maxDailyEarning': 5000,
    },
  };
}