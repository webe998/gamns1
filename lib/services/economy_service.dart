import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:math';
import '../models/economy_models.dart';
import '../utils/error_handler.dart';

class EconomyService with ChangeNotifier {
  // Economy state
  int _totalEarnedPoints = 0;
  int _currentPoints = 0;
  int _totalSpentPoints = 0;
  Map<String, int> _purchaseHistory = {};
  List<Transaction> _transactionHistory = [];
  EconomyStats _stats = EconomyStats.empty();
  
  // Dynamic pricing state
  Map<String, PriceAdjustment> _priceAdjustments = {};
  DateTime _lastMarketUpdate = DateTime.now();
  
  // Storage keys
  static const String _totalEarnedKey = 'total_earned_points';
  static const String _currentPointsKey = 'current_points';
  static const String _totalSpentKey = 'total_spent_points';
  static const String _purchaseHistoryKey = 'purchase_history';
  static const String _transactionHistoryKey = 'transaction_history';
  static const String _priceAdjustmentsKey = 'price_adjustments';
  static const String _lastMarketUpdateKey = 'last_market_update';
  
  // Economy configuration
  static const double inflationRate = 0.02; // 2% monthly inflation
  static const double deflationRate = 0.01; // 1% monthly deflation for popular items
  static const int maxTransactionHistory = 1000;
  static const Duration marketUpdateInterval = Duration(hours: 6);
  
  // Balanced economy settings
  static const int dailyEarningCap = 1000; // Max points per day
  static const int levelCompletionBasePoints = 100;
  static const double perfectScoreMultiplier = 2.0;
  static const double speedBonusMultiplier = 1.5;
  static const int streakBonusIncrement = 10; // +10 points per streak day
  static const int maxStreakBonus = 200; // Max 200 bonus points
  
  // Anti-fraud settings
  static const int suspiciousTransactionThreshold = 5000; // Points
  static const Duration cooldownBetweenPurchases = Duration(minutes: 5);
  static const int maxPurchasesPerHour = 3;
  
  // Getters
  int get totalEarnedPoints => _totalEarnedPoints;
  int get currentPoints => _currentPoints;
  int get totalSpentPoints => _totalSpentPoints;
  int get netWorth => _totalEarnedPoints - _totalSpentPoints + _currentPoints;
  Map<String, int> get purchaseHistory => Map.unmodifiable(_purchaseHistory);
  List<Transaction> get transactionHistory => List.unmodifiable(_transactionHistory);
  EconomyStats get stats => _stats;
  
  EconomyService() {
    _initializeEconomyService();
  }
  
  Future<void> _initializeEconomyService() async {
    try {
      await _loadEconomyData();
      await _updateMarketPrices();
      _calculateStats();
      notifyListeners();
    } catch (e, s) {
      ErrorHandler.handleError(e, s, 'EconomyService._initializeEconomyService');
    }
  }
  
  // Load economy data from storage
  Future<void> _loadEconomyData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      _totalEarnedPoints = prefs.getInt(_totalEarnedKey) ?? 0;
      _currentPoints = prefs.getInt(_currentPointsKey) ?? 0;
      _totalSpentPoints = prefs.getInt(_totalSpentKey) ?? 0;
      
      // Load purchase history
      final purchaseHistoryJson = prefs.getString(_purchaseHistoryKey);
      if (purchaseHistoryJson != null) {
        final Map<String, dynamic> historyMap = json.decode(purchaseHistoryJson);
        _purchaseHistory = historyMap.map((key, value) => MapEntry(key, value as int));
      }
      
      // Load transaction history
      final transactionHistoryJson = prefs.getString(_transactionHistoryKey);
      if (transactionHistoryJson != null) {
        final List<dynamic> transactionList = json.decode(transactionHistoryJson);
        _transactionHistory = transactionList
            .map((item) => Transaction.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      
      // Load price adjustments
      final priceAdjustmentsJson = prefs.getString(_priceAdjustmentsKey);
      if (priceAdjustmentsJson != null) {
        final Map<String, dynamic> adjustmentsMap = json.decode(priceAdjustmentsJson);
        _priceAdjustments = adjustmentsMap.map((key, value) => 
            MapEntry(key, PriceAdjustment.fromJson(value as Map<String, dynamic>)));
      }
      
      // Load last market update
      final lastUpdateMillis = prefs.getInt(_lastMarketUpdateKey);
      if (lastUpdateMillis != null) {
        _lastMarketUpdate = DateTime.fromMillisecondsSinceEpoch(lastUpdateMillis);
      }
      
    } catch (e, s) {
      ErrorHandler.handleError(e, s, 'EconomyService._loadEconomyData');
      // Initialize with default values if loading fails
      _resetToDefaults();
    }
  }
  
  // Save economy data to storage
  Future<void> _saveEconomyData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setInt(_totalEarnedKey, _totalEarnedPoints);
      await prefs.setInt(_currentPointsKey, _currentPoints);
      await prefs.setInt(_totalSpentKey, _totalSpentPoints);
      await prefs.setString(_purchaseHistoryKey, json.encode(_purchaseHistory));
      await prefs.setString(_lastMarketUpdateKey, _lastMarketUpdate.millisecondsSinceEpoch.toString());
      
      // Save transaction history (limit to recent transactions)
      final recentTransactions = _transactionHistory
          .take(maxTransactionHistory)
          .map((t) => t.toJson())
          .toList();
      await prefs.setString(_transactionHistoryKey, json.encode(recentTransactions));
      
      // Save price adjustments
      final adjustmentsJson = _priceAdjustments.map((key, value) => 
          MapEntry(key, value.toJson()));
      await prefs.setString(_priceAdjustmentsKey, json.encode(adjustmentsJson));
      
    } catch (e, s) {
      ErrorHandler.handleError(e, s, 'EconomyService._saveEconomyData');
      rethrow;
    }
  }
  
  void _resetToDefaults() {
    _totalEarnedPoints = 0;
    _currentPoints = 0;
    _totalSpentPoints = 0;
    _purchaseHistory = {};
    _transactionHistory = [];
    _priceAdjustments = {};
    _lastMarketUpdate = DateTime.now();
    _stats = EconomyStats.empty();
  }
  
  // Enhanced points earning with balance controls
  Future<bool> awardPoints(int points, EarningSource source, {
    Map<String, dynamic>? metadata,
    bool bypassDailyLimit = false,
  }) async {
    try {
      // Check daily earning limit
      if (!bypassDailyLimit && !_canEarnMoreToday(points)) {
        return false;
      }
      
      // Apply earning multipliers based on source
      final adjustedPoints = _calculateAdjustedPoints(points, source);
      
      // Create transaction record
      final transaction = Transaction(
        id: _generateTransactionId(),
        type: TransactionType.earn,
        amount: adjustedPoints,
        source: source.toString(),
        timestamp: DateTime.now(),
        metadata: metadata ?? {},
        bonuses: _calculateBonuses(points, source),
      );
      
      // Update balances
      _currentPoints += adjustedPoints;
      _totalEarnedPoints += adjustedPoints;
      
      // Add to transaction history
      _transactionHistory.insert(0, transaction);
      _trimTransactionHistory();
      
      // Save and notify
      await _saveEconomyData();
      _calculateStats();
      notifyListeners();
      
      return true;
    } catch (e, s) {
      ErrorHandler.handleError(e, s, 'EconomyService.awardPoints');
      return false;
    }
  }
  
  // Enhanced points spending with fraud protection
  Future<bool> spendPoints(int points, String itemId, SpendingCategory category, {
    Map<String, dynamic>? metadata,
    bool bypassFraudCheck = false,
  }) async {
    try {
      // Check if user has enough points
      if (_currentPoints < points) {
        return false;
      }
      
      // Fraud protection checks
      if (!bypassFraudCheck && !_isTransactionSafe(points, itemId)) {
        return false;
      }
      
      // Create transaction record
      final transaction = Transaction(
        id: _generateTransactionId(),
        type: TransactionType.spend,
        amount: points,
        source: category.toString(),
        timestamp: DateTime.now(),
        metadata: {
          'itemId': itemId,
          ...?metadata,
        },
      );
      
      // Update balances
      _currentPoints -= points;
      _totalSpentPoints += points;
      
      // Update purchase history
      _purchaseHistory[itemId] = (_purchaseHistory[itemId] ?? 0) + 1;
      
      // Add to transaction history
      _transactionHistory.insert(0, transaction);
      _trimTransactionHistory();
      
      // Save and notify
      await _saveEconomyData();
      _calculateStats();
      notifyListeners();
      
      return true;
    } catch (e, s) {
      ErrorHandler.handleError(e, s, 'EconomyService.spendPoints');
      return false;
    }
  }
  
  // Calculate adjusted points with multipliers and bonuses
  int _calculateAdjustedPoints(int basePoints, EarningSource source) {
    double multiplier = 1.0;
    
    switch (source) {
      case EarningSource.perfectScore:
        multiplier = perfectScoreMultiplier;
        break;
      case EarningSource.speedBonus:
        multiplier = speedBonusMultiplier;
        break;
      case EarningSource.streakBonus:
        // Streak bonus is handled separately in bonuses
        break;
      default:
        multiplier = 1.0;
    }
    
    return (basePoints * multiplier).round();
  }
  
  // Calculate bonus points
  List<PointsBonus> _calculateBonuses(int basePoints, EarningSource source) {
    final bonuses = <PointsBonus>[];
    
    // Daily streak bonus
    final streakDays = _getCurrentStreak();
    if (streakDays > 0) {
      final streakBonus = min(streakDays * streakBonusIncrement, maxStreakBonus);
      bonuses.add(PointsBonus('$streakDays-day streak', streakBonus));
    }
    
    // Time-based bonuses for quick answers
    if (source == EarningSource.speedBonus) {
      bonuses.add(PointsBonus('Lightning speed', (basePoints * 0.5).round()));
    }
    
    return bonuses;
  }
  
  // Check if user can earn more points today
  bool _canEarnMoreToday(int pointsToEarn) {
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    
    final todayEarnings = _transactionHistory
        .where((t) => 
            t.type == TransactionType.earn &&
            t.timestamp.isAfter(todayStart) &&
            t.timestamp.isBefore(todayStart.add(const Duration(days: 1))))
        .fold<int>(0, (sum, t) => sum + t.amount);
    
    return (todayEarnings + pointsToEarn) <= dailyEarningCap;
  }
  
  // Get current streak days
  int _getCurrentStreak() {
    // Simple implementation - can be enhanced with proper streak tracking
    final recentEarnings = _transactionHistory
        .where((t) => t.type == TransactionType.earn)
        .take(30);
    
    int streak = 0;
    DateTime? lastDate;
    
    for (final transaction in recentEarnings) {
      final transactionDate = DateTime(
        transaction.timestamp.year,
        transaction.timestamp.month,
        transaction.timestamp.day,
      );
      
      if (lastDate == null) {
        lastDate = transactionDate;
        streak = 1;
      } else {
        final difference = lastDate.difference(transactionDate).inDays;
        if (difference == 1) {
          streak++;
          lastDate = transactionDate;
        } else {
          break;
        }
      }
    }
    
    return streak;
  }
  
  // Fraud protection check
  bool _isTransactionSafe(int points, String itemId) {
    final now = DateTime.now();
    
    // Check suspicious transaction amount
    if (points > suspiciousTransactionThreshold) {
      return false;
    }
    
    // Check purchase cooldown
    final recentPurchases = _transactionHistory
        .where((t) => 
            t.type == TransactionType.spend &&
            now.difference(t.timestamp) < cooldownBetweenPurchases)
        .length;
    
    if (recentPurchases > 0) {
      return false;
    }
    
    // Check hourly purchase limit
    final hourlyPurchases = _transactionHistory
        .where((t) => 
            t.type == TransactionType.spend &&
            now.difference(t.timestamp) < const Duration(hours: 1))
        .length;
    
    if (hourlyPurchases >= maxPurchasesPerHour) {
      return false;
    }
    
    return true;
  }
  
  String _generateTransactionId() {
    return 'txn_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';
  }
  
  void _trimTransactionHistory() {
    if (_transactionHistory.length > maxTransactionHistory) {
      _transactionHistory = _transactionHistory.take(maxTransactionHistory).toList();
    }
  }
  
  Future<void> _updateMarketPrices() async {
    // Placeholder for market price updates
    // This would normally update _priceAdjustments based on demand/supply
  }
  
  void _calculateStats() {
    // Calculate economy statistics
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    
    final earned30Days = _transactionHistory
        .where((t) => 
            t.type == TransactionType.earn &&
            t.timestamp.isAfter(thirtyDaysAgo))
        .fold<int>(0, (sum, t) => sum + t.amount);
    
    final spent30Days = _transactionHistory
        .where((t) => 
            t.type == TransactionType.spend &&
            t.timestamp.isAfter(thirtyDaysAgo))
        .fold<int>(0, (sum, t) => sum + t.amount);
    
    _stats = EconomyStats(
      totalEarned: _totalEarnedPoints,
      totalSpent: _totalSpentPoints,
      currentBalance: _currentPoints,
      netWorth: netWorth,
      earningEfficiency: _totalEarnedPoints > 0 ? (_currentPoints / _totalEarnedPoints) * 100 : 0,
      spendingPower: _currentPoints.toDouble(),
      totalEarned30Days: earned30Days,
      totalSpent30Days: spent30Days,
      avgDailyEarning: earned30Days / 30.0,
      transactionCount: _transactionHistory.length,
      topPurchases: _purchaseHistory.entries
          .map((e) => TopPurchase(e.key, e.value))
          .toList()
          ..sort((a, b) => b.count.compareTo(a.count)),
      lastCalculated: now,
    );
  }
}