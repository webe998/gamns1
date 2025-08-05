import 'dart:math';
import '../models/economy_models.dart';
import '../utils/error_handler.dart';

/// Market regulator for controlling inflation, supply/demand, and economic balance
class MarketRegulator {
  static const double targetInflationRate = 0.02; // 2% target inflation
  static const double maxAllowedInflation = 0.05; // 5% maximum inflation
  static const double deflationThreshold = -0.01; // -1% deflation threshold
  
  static const double supplyDemandWeight = 0.4;
  static const double seasonalWeight = 0.2;
  static const double userBehaviorWeight = 0.3;
  static const double randomFactorWeight = 0.1;

  /// Calculate dynamic price for an item based on multiple economic factors
  static PriceAdjustment calculateDynamicPrice({
    required String itemId,
    required int basePrice,
    required int purchaseCount,
    required int totalUsers,
    required DateTime lastPurchase,
    required Map<String, int> globalPurchaseHistory,
    PriceAdjustment? currentAdjustment,
  }) {
    try {
      double finalMultiplier = 1.0;
      List<String> reasons = [];

      // 1. Supply and Demand Analysis
      final demandMultiplier = _calculateDemandMultiplier(
        purchaseCount: purchaseCount,
        totalUsers: totalUsers,
        itemId: itemId,
      );
      finalMultiplier += (demandMultiplier - 1.0) * supplyDemandWeight;
      if (demandMultiplier != 1.0) {
        reasons.add('Demand: ${((demandMultiplier - 1.0) * 100).toStringAsFixed(1)}%');
      }

      // 2. Seasonal and Time-based Factors
      final seasonalMultiplier = _calculateSeasonalMultiplier(itemId, DateTime.now());
      finalMultiplier += (seasonalMultiplier - 1.0) * seasonalWeight;
      if (seasonalMultiplier != 1.0) {
        reasons.add('Seasonal: ${((seasonalMultiplier - 1.0) * 100).toStringAsFixed(1)}%');
      }

      // 3. User Behavior Pattern Analysis
      final behaviorMultiplier = _calculateBehaviorMultiplier(
        lastPurchase: lastPurchase,
        globalHistory: globalPurchaseHistory,
        itemId: itemId,
      );
      finalMultiplier += (behaviorMultiplier - 1.0) * userBehaviorWeight;
      if (behaviorMultiplier != 1.0) {
        reasons.add('Behavior: ${((behaviorMultiplier - 1.0) * 100).toStringAsFixed(1)}%');
      }

      // 4. Random Market Volatility
      final random = Random();
      final volatility = (random.nextDouble() - 0.5) * 0.1; // ±5% random
      finalMultiplier += volatility * randomFactorWeight;
      if (volatility.abs() > 0.02) {
        reasons.add('Market: ${(volatility * 100).toStringAsFixed(1)}%');
      }

      // 5. Apply Anti-Inflation Measures
      finalMultiplier = _applyInflationControl(
        currentMultiplier: finalMultiplier,
        previousMultiplier: currentAdjustment?.multiplier ?? 1.0,
        itemId: itemId,
      );

      // 6. Clamp to reasonable bounds
      final clampedMultiplier = finalMultiplier.clamp(
        EconomicConfig.maxPriceDeflation,
        EconomicConfig.maxPriceInflation,
      );

      if (clampedMultiplier != finalMultiplier) {
        reasons.add('Clamped to bounds');
      }

      return PriceAdjustment(
        itemId: itemId,
        multiplier: clampedMultiplier,
        lastUpdate: DateTime.now(),
        reason: reasons.isEmpty ? 'Market update' : reasons.join(', '),
      );

    } catch (e, s) {
      ErrorHandler.handleError(e, s, 'MarketRegulator.calculateDynamicPrice');
      
      // Return safe default adjustment on error
      return PriceAdjustment(
        itemId: itemId,
        multiplier: currentAdjustment?.multiplier ?? 1.0,
        lastUpdate: DateTime.now(),
        reason: 'Error recovery - maintaining previous price',
      );
    }
  }

  /// Calculate demand-based price multiplier
  static double _calculateDemandMultiplier({
    required int purchaseCount,
    required int totalUsers,
    required String itemId,
  }) {
    if (totalUsers == 0) return 1.0;

    // Calculate demand ratio (what percentage of users purchased this item)
    final demandRatio = purchaseCount / totalUsers;
    
    // Define demand thresholds
    if (demandRatio > 0.7) {
      // Very high demand - significant price increase
      return 1.3 + (demandRatio - 0.7) * 2; // 30% + up to 60% more
    } else if (demandRatio > 0.4) {
      // High demand - moderate price increase
      return 1.1 + (demandRatio - 0.4) * 0.67; // 10% + up to 20% more
    } else if (demandRatio > 0.2) {
      // Normal demand - slight price increase
      return 1.0 + (demandRatio - 0.2) * 0.5; // 0% + up to 10% more
    } else if (demandRatio > 0.05) {
      // Low demand - stable pricing
      return 1.0;
    } else {
      // Very low demand - price reduction to stimulate purchases
      return 0.8 + demandRatio * 4; // 80% + up to 20% based on minimal demand
    }
  }

  /// Calculate seasonal and time-based multipliers
  static double _calculateSeasonalMultiplier(String itemId, DateTime now) {
    // Different items have different seasonal patterns
    
    // Festival and holiday effects (Indian market focus)
    if (_isIndianFestivalSeason(now)) {
      if (itemId.contains('amazon') || itemId.contains('flipkart')) {
        return 0.9; // E-commerce discounts during festivals
      } else if (itemId.contains('food') || itemId.contains('entertainment')) {
        return 1.1; // Higher demand for food and entertainment
      }
    }

    // Monthly patterns
    final dayOfMonth = now.day;
    if (dayOfMonth >= 25 || dayOfMonth <= 5) {
      // End/start of month - payday effect
      return 1.05; // Slight increase in purchasing power
    }

    // Weekend effects
    final weekday = now.weekday;
    if (weekday >= 6) { // Saturday or Sunday
      if (itemId.contains('entertainment') || itemId.contains('game')) {
        return 1.1; // Higher demand for entertainment on weekends
      }
    }

    return 1.0; // No seasonal adjustment
  }

  /// Check if current date falls within major Indian festival seasons
  static bool _isIndianFestivalSeason(DateTime date) {
    final month = date.month;
    
    // Major festival periods in India
    return (month == 10 || month == 11) || // Diwali season
           (month == 3 || month == 4) ||   // Holi season
           (month == 8 || month == 9);     // Ganesh Chaturthi, Navratri
  }

  /// Calculate multiplier based on user behavior patterns
  static double _calculateBehaviorMultiplier({
    required DateTime lastPurchase,
    required Map<String, int> globalHistory,
    required String itemId,
  }) {
    final now = DateTime.now();
    final daysSinceLastPurchase = now.difference(lastPurchase).inDays;
    
    // If item hasn't been purchased recently, reduce price to stimulate demand
    if (daysSinceLastPurchase > 30) {
      return 0.85; // 15% discount for stale items
    } else if (daysSinceLastPurchase > 14) {
      return 0.95; // 5% discount for less popular items
    } else if (daysSinceLastPurchase < 1) {
      return 1.15; // 15% premium for hot items
    } else if (daysSinceLastPurchase < 3) {
      return 1.05; // 5% premium for popular items
    }

    return 1.0; // Normal pricing
  }

  /// Apply inflation control measures to prevent runaway price increases
  static double _applyInflationControl({
    required double currentMultiplier,
    required double previousMultiplier,
    required String itemId,
  }) {
    // Calculate the change rate
    final changeRate = (currentMultiplier - previousMultiplier) / previousMultiplier;
    
    // If inflation is too high, dampen the increase
    if (changeRate > maxAllowedInflation) {
      final dampedMultiplier = previousMultiplier + (previousMultiplier * maxAllowedInflation);
      return dampedMultiplier;
    }
    
    // If deflation is too severe, dampen the decrease
    if (changeRate < deflationThreshold) {
      final dampedMultiplier = previousMultiplier + (previousMultiplier * deflationThreshold);
      return dampedMultiplier;
    }
    
    return currentMultiplier;
  }

  /// Generate market analysis report
  static MarketAnalysis analyzeMarket({
    required Map<String, PriceAdjustment> priceAdjustments,
    required Map<String, int> purchaseHistory,
    required List<Transaction> recentTransactions,
  }) {
    try {
      // Calculate overall inflation rate
      final inflationRate = _calculateOverallInflation(priceAdjustments);
      
      // Identify trending items
      final trendingItems = _identifyTrendingItems(
        priceAdjustments,
        purchaseHistory,
        recentTransactions,
      );
      
      // Identify bargain items
      final bargainItems = _identifyBargainItems(priceAdjustments);
      
      // Calculate market health score
      final healthScore = _calculateMarketHealthScore(
        inflationRate,
        priceAdjustments,
        recentTransactions,
      );
      
      // Generate recommendations
      final recommendations = _generateMarketRecommendations(
        inflationRate,
        healthScore,
        trendingItems,
        bargainItems,
      );

      return MarketAnalysis(
        inflationRate: inflationRate,
        trendingItems: trendingItems,
        bargainItems: bargainItems,
        marketHealthScore: healthScore,
        recommendations: recommendations,
        lastAnalysis: DateTime.now(),
      );

    } catch (e, s) {
      ErrorHandler.handleError(e, s, 'MarketRegulator.analyzeMarket');
      return MarketAnalysis.empty();
    }
  }

  /// Calculate overall market inflation rate
  static double _calculateOverallInflation(Map<String, PriceAdjustment> adjustments) {
    if (adjustments.isEmpty) return 0.0;
    
    final totalInflation = adjustments.values
        .map((adj) => adj.multiplier - 1.0)
        .reduce((a, b) => a + b);
    
    return totalInflation / adjustments.length;
  }

  /// Identify trending (high-priced, popular) items
  static List<TrendingItem> _identifyTrendingItems(
    Map<String, PriceAdjustment> adjustments,
    Map<String, int> purchaseHistory,
    List<Transaction> recentTransactions,
  ) {
    final trending = <TrendingItem>[];
    
    for (final entry in adjustments.entries) {
      final itemId = entry.key;
      final adjustment = entry.value;
      final purchases = purchaseHistory[itemId] ?? 0;
      
      // Consider an item trending if it has high purchases and increased price
      if (purchases >= 5 && adjustment.multiplier > 1.1) {
        final recentPurchases = recentTransactions
            .where((t) => t.metadata['itemId'] == itemId)
            .length;
        
        trending.add(TrendingItem(
          itemId: itemId,
          priceMultiplier: adjustment.multiplier,
          purchaseCount: purchases,
          recentPurchases: recentPurchases,
          trendScore: _calculateTrendScore(adjustment.multiplier, purchases, recentPurchases),
        ));
      }
    }
    
    // Sort by trend score and return top items
    trending.sort((a, b) => b.trendScore.compareTo(a.trendScore));
    return trending.take(5).toList();
  }

  /// Identify bargain (low-priced) items
  static List<BargainItem> _identifyBargainItems(Map<String, PriceAdjustment> adjustments) {
    final bargains = <BargainItem>[];
    
    for (final entry in adjustments.entries) {
      final itemId = entry.key;
      final adjustment = entry.value;
      
      // Consider an item a bargain if price is significantly reduced
      if (adjustment.multiplier < 0.9) {
        final discountPercent = (1.0 - adjustment.multiplier) * 100;
        
        bargains.add(BargainItem(
          itemId: itemId,
          discountPercent: discountPercent,
          priceMultiplier: adjustment.multiplier,
          expiryDate: adjustment.lastUpdate.add(const Duration(days: 7)),
        ));
      }
    }
    
    // Sort by discount percentage
    bargains.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
    return bargains.take(5).toList();
  }

  /// Calculate trend score for an item
  static double _calculateTrendScore(double priceMultiplier, int totalPurchases, int recentPurchases) {
    final priceScore = (priceMultiplier - 1.0) * 10; // Higher price = higher trend
    final volumeScore = totalPurchases * 0.1; // Total volume
    final recentScore = recentPurchases * 0.5; // Recent activity
    
    return priceScore + volumeScore + recentScore;
  }

  /// Calculate market health score (0-100)
  static double _calculateMarketHealthScore(
    double inflationRate,
    Map<String, PriceAdjustment> adjustments,
    List<Transaction> recentTransactions,
  ) {
    double healthScore = 100.0;
    
    // Penalize high inflation
    if (inflationRate > targetInflationRate) {
      final inflationPenalty = (inflationRate - targetInflationRate) * 1000;
      healthScore -= inflationPenalty.clamp(0.0, 50.0);
    }
    
    // Penalize price volatility
    if (adjustments.isNotEmpty) {
      final volatility = _calculatePriceVolatility(adjustments);
      healthScore -= (volatility * 25).clamp(0.0, 25.0);
    }
    
    // Reward transaction activity
    final recentActivity = recentTransactions.length;
    if (recentActivity > 10) {
      healthScore += 10.0;
    } else if (recentActivity < 3) {
      healthScore -= 15.0;
    }
    
    return healthScore.clamp(0.0, 100.0);
  }

  /// Calculate price volatility across all items
  static double _calculatePriceVolatility(Map<String, PriceAdjustment> adjustments) {
    if (adjustments.isEmpty) return 0.0;
    
    final multipliers = adjustments.values.map((adj) => adj.multiplier).toList();
    final mean = multipliers.reduce((a, b) => a + b) / multipliers.length;
    
    final variance = multipliers
        .map((m) => pow(m - mean, 2))
        .reduce((a, b) => a + b) / multipliers.length;
    
    return sqrt(variance);
  }

  /// Generate market recommendations based on analysis
  static List<MarketRecommendation> _generateMarketRecommendations(
    double inflationRate,
    double healthScore,
    List<TrendingItem> trending,
    List<BargainItem> bargains,
  ) {
    final recommendations = <MarketRecommendation>[];
    
    // Inflation-based recommendations
    if (inflationRate > maxAllowedInflation) {
      recommendations.add(MarketRecommendation(
        title: 'High Inflation Alert',
        description: 'Market inflation at ${(inflationRate * 100).toStringAsFixed(1)}%. Consider implementing price controls.',
        priority: RecommendationPriority.high,
        category: RecommendationCategory.economic,
      ));
    } else if (inflationRate < deflationThreshold) {
      recommendations.add(MarketRecommendation(
        title: 'Deflation Warning',
        description: 'Prices are falling too quickly. Consider stimulating demand.',
        priority: RecommendationPriority.medium,
        category: RecommendationCategory.economic,
      ));
    }
    
    // Health-based recommendations
    if (healthScore < 50) {
      recommendations.add(MarketRecommendation(
        title: 'Market Health Low',
        description: 'Market health score: ${healthScore.toStringAsFixed(1)}. Review pricing strategy.',
        priority: RecommendationPriority.high,
        category: RecommendationCategory.health,
      ));
    }
    
    // Opportunity-based recommendations
    if (bargains.isNotEmpty) {
      recommendations.add(MarketRecommendation(
        title: 'Great Deals Available',
        description: '${bargains.length} items are on sale. Perfect time to make purchases!',
        priority: RecommendationPriority.low,
        category: RecommendationCategory.opportunity,
      ));
    }
    
    if (trending.isNotEmpty) {
      recommendations.add(MarketRecommendation(
        title: 'Hot Items Alert',
        description: '${trending.length} items are trending. Prices may continue rising.',
        priority: RecommendationPriority.medium,
        category: RecommendationCategory.opportunity,
      ));
    }
    
    return recommendations;
  }
}

/// Market analysis result model
class MarketAnalysis {
  final double inflationRate;
  final List<TrendingItem> trendingItems;
  final List<BargainItem> bargainItems;
  final double marketHealthScore;
  final List<MarketRecommendation> recommendations;
  final DateTime lastAnalysis;

  const MarketAnalysis({
    required this.inflationRate,
    required this.trendingItems,
    required this.bargainItems,
    required this.marketHealthScore,
    required this.recommendations,
    required this.lastAnalysis,
  });

  factory MarketAnalysis.empty() {
    return MarketAnalysis(
      inflationRate: 0.0,
      trendingItems: [],
      bargainItems: [],
      marketHealthScore: 100.0,
      recommendations: [],
      lastAnalysis: DateTime.now(),
    );
  }

  String get inflationStatus {
    if (inflationRate > 0.05) return 'High';
    if (inflationRate > 0.02) return 'Normal';
    if (inflationRate > -0.01) return 'Low';
    return 'Deflation';
  }

  String get healthStatus {
    if (marketHealthScore >= 80) return 'Excellent';
    if (marketHealthScore >= 60) return 'Good';
    if (marketHealthScore >= 40) return 'Fair';
    return 'Poor';
  }
}

/// Trending item model
class TrendingItem {
  final String itemId;
  final double priceMultiplier;
  final int purchaseCount;
  final int recentPurchases;
  final double trendScore;

  const TrendingItem({
    required this.itemId,
    required this.priceMultiplier,
    required this.purchaseCount,
    required this.recentPurchases,
    required this.trendScore,
  });
}

/// Bargain item model
class BargainItem {
  final String itemId;
  final double discountPercent;
  final double priceMultiplier;
  final DateTime expiryDate;

  const BargainItem({
    required this.itemId,
    required this.discountPercent,
    required this.priceMultiplier,
    required this.expiryDate,
  });

  bool get isExpiringSoon {
    return DateTime.now().add(const Duration(days: 2)).isAfter(expiryDate);
  }
}

/// Market recommendation model
class MarketRecommendation {
  final String title;
  final String description;
  final RecommendationPriority priority;
  final RecommendationCategory category;

  const MarketRecommendation({
    required this.title,
    required this.description,
    required this.priority,
    required this.category,
  });
}

enum RecommendationPriority { low, medium, high }
enum RecommendationCategory { economic, health, opportunity }