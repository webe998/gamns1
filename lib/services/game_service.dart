import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/game_models.dart';
import '../utils/error_handler.dart';
import '../constants/app_constants.dart';

class GameService with ChangeNotifier {
  // Game state
  int _totalPoints = 0;
  int _currentLevel = 1;
  Map<int, LevelData> _levels = {};
  bool _isInitialized = false;
  bool _isLoading = false;
  String? _error;
  
  // Game configuration - using centralized constants
  static const int totalLevels = AppConstants.totalLevels;
  static const int basePointsPerLevel = AppConstants.basePointsPerLevel;
  static const double difficultyIncrease = AppConstants.difficultyIncrease;
  
  // Storage keys - using centralized constants
  static const String _totalPointsKey = AppConstants.totalPointsKey;
  static const String _currentLevelKey = AppConstants.currentLevelKey;
  static const String _levelsDataKey = AppConstants.levelsDataKey;
  
  // Getters
  int get totalPoints => _totalPoints;
  int get currentLevel => _currentLevel;
  int get completedLevels => _levels.values.where((level) => level.isCompleted).length;
  double get overallProgress => completedLevels / totalLevels;
  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  GameService() {
    _initializeGameService();
  }
  
  Future<void> _initializeGameService() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();
      
      await _loadGameData();
      if (_levels.isEmpty) {
        _initializeLevels();
      }
      
      _isInitialized = true;
      _isLoading = false;
      notifyListeners();
    } catch (e, s) {
      _error = 'Failed to initialize game: ${e.toString()}';
      _isLoading = false;
      ErrorHandler.handleError(e, s, 'GameService._initializeGameService');
      notifyListeners();
    }
  }
  
  void _initializeLevels() {
    for (int i = 1; i <= totalLevels; i++) {
      _levels[i] = LevelData(
        levelNumber: i,
        isUnlocked: i == 1, // Only first level unlocked initially
        isCompleted: false,
        isCurrent: i == 1,
        stars: 0,
        pointsReward: _calculatePointsReward(i),
        difficulty: _calculateDifficulty(i),
      );
    }
    notifyListeners();
  }
  
  LevelData getLevelData(int levelNumber) {
    return _levels[levelNumber] ?? LevelData(
      levelNumber: levelNumber,
      isUnlocked: false,
      isCompleted: false,
      isCurrent: false,
      stars: 0,
      pointsReward: 0,
      difficulty: 1.0,
    );
  }
  
  int _calculatePointsReward(int levelNumber) {
    // Points increase every 5 levels
    final levelGroup = ((levelNumber - 1) / 5).floor();
    final multiplier = 1 + (levelGroup * difficultyIncrease);
    return (basePointsPerLevel * multiplier).round();
  }
  
  double _calculateDifficulty(int levelNumber) {
    // Difficulty increases every 5 levels
    final levelGroup = ((levelNumber - 1) / 5).floor();
    return 1.0 + (levelGroup * difficultyIncrease);
  }
  
  // Load game data from local storage
  Future<void> _loadGameData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      _totalPoints = prefs.getInt(_totalPointsKey) ?? 0;
      _currentLevel = prefs.getInt(_currentLevelKey) ?? 1;
      
      final levelsJson = prefs.getString(_levelsDataKey);
      if (levelsJson != null) {
        final levelsMap = json.decode(levelsJson) as Map<String, dynamic>;
        _levels = levelsMap.map((key, value) => MapEntry(
          int.parse(key),
          LevelData.fromJson(value as Map<String, dynamic>),
        ));
      }
    } catch (e, s) {
      ErrorHandler.handleError(e, s, 'GameService._loadGameData');
      // Initialize with default values if loading fails
      _totalPoints = 0;
      _currentLevel = 1;
      _levels = {};
      rethrow;
    }
  }
  
  // Save game data to local storage
  Future<void> _saveGameData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setInt(_totalPointsKey, _totalPoints);
      await prefs.setInt(_currentLevelKey, _currentLevel);
      
      final levelsMap = _levels.map((key, value) => MapEntry(
        key.toString(),
        value.toJson(),
      ));
      await prefs.setString(_levelsDataKey, json.encode(levelsMap));
    } catch (e, s) {
      ErrorHandler.handleError(e, s, 'GameService._saveGameData');
      rethrow;
    }
  }
  
  // Complete a level and award points
  Future<void> completeLevel(int levelNumber, int stars, int pointsEarned) async {
    try {
      if (_levels.containsKey(levelNumber)) {
        final level = _levels[levelNumber]!;
        
        // Update level data
        _levels[levelNumber] = level.copyWith(
          isCompleted: true,
          isCurrent: false,
          stars: stars,
        );
        
        // Award points
        _totalPoints += pointsEarned;
        
        // Unlock next level
        if (levelNumber < totalLevels) {
          final nextLevel = _levels[levelNumber + 1]!;
          _levels[levelNumber + 1] = nextLevel.copyWith(
            isUnlocked: true,
            isCurrent: true,
          );
          _currentLevel = levelNumber + 1;
        }
        
        // Save to local storage
        await _saveGameData();
        notifyListeners();
      }
    } catch (e, s) {
      ErrorHandler.handleError(e, s, 'GameService.completeLevel');
      rethrow;
    }
  }
  
  // Add bonus points (daily bonus, referral, etc.)
  Future<void> addBonusPoints(int points, String reason) async {
    try {
      _totalPoints += points;
      await _saveGameData();
      notifyListeners();
      
      // Log the bonus for analytics
      debugPrint('Bonus points awarded: $points for $reason');
    } catch (e, s) {
      ErrorHandler.handleError(e, s, 'GameService.addBonusPoints');
      rethrow;
    }
  }
  
  // Spend points (for shop purchases)
  Future<bool> spendPoints(int points) async {
    try {
      if (_totalPoints >= points) {
        _totalPoints -= points;
        await _saveGameData();
        notifyListeners();
        return true;
      }
      return false;
    } catch (e, s) {
      ErrorHandler.handleError(e, s, 'GameService.spendPoints');
      rethrow;
    }
  }
  
  // Reset progress (for testing)
  Future<void> resetProgress() async {
    try {
      _totalPoints = 0;
      _currentLevel = 1;
      _initializeLevels();
      await _saveGameData();
      notifyListeners();
    } catch (e, s) {
      ErrorHandler.handleError(e, s, 'GameService.resetProgress');
      rethrow;
    }
  }
  
  // Retry initialization
  Future<void> retryInitialization() async {
    _isInitialized = false;
    await _initializeGameService();
  }
  
  // Get level statistics
  Map<String, dynamic> getLevelStats(int levelNumber) {
    final level = getLevelData(levelNumber);
    return {
      'levelNumber': levelNumber,
      'pointsReward': level.pointsReward,
      'difficulty': level.difficulty,
      'isUnlocked': level.isUnlocked,
      'isCompleted': level.isCompleted,
      'stars': level.stars,
      'difficultyMultiplier': '${((level.difficulty - 1) * 100).toStringAsFixed(0)}%',
    };
  }
  
  // Get overall game statistics
  Map<String, dynamic> getGameStats() {
    final completedCount = completedLevels;
    final averageStars = completedCount > 0 
        ? _levels.values
            .where((level) => level.isCompleted)
            .map((level) => level.stars)
            .reduce((a, b) => a + b) / completedCount
        : 0.0;
    
    return {
      'totalPoints': _totalPoints,
      'completedLevels': completedCount,
      'totalLevels': totalLevels,
      'overallProgress': overallProgress,
      'averageStars': averageStars,
      'currentLevel': _currentLevel,
    };
  }
}

// Question difficulty levels - using centralized constants
enum QuestionDifficulty {
  easy(
    points: AppConstants.easyQuestionPoints, 
    timeLimit: AppConstants.easyQuestionTimeLimit
  ),
  medium(
    points: AppConstants.mediumQuestionPoints, 
    timeLimit: AppConstants.mediumQuestionTimeLimit
  ),
  hard(
    points: AppConstants.hardQuestionPoints, 
    timeLimit: AppConstants.hardQuestionTimeLimit
  );
  
  const QuestionDifficulty({
    required this.points,
    required this.timeLimit,
  });
  
  final int points;
  final int timeLimit;
}

// Sample question data (in real app, this would come from backend)
class QuestionBank {
  static List<Question> getQuestionsForLevel(int levelNumber) {
    // This is sample data - in production, fetch from API
    return [
      Question(
        id: 'l${levelNumber}_q1',
        text: 'What is the capital of India?',
        options: ['Mumbai', 'New Delhi', 'Kolkata', 'Chennai'],
        correctAnswerIndex: 1,
        difficulty: QuestionDifficulty.easy,
        category: 'Geography',
      ),
      Question(
        id: 'l${levelNumber}_q2',
        text: 'Which planet is known as the Red Planet?',
        options: ['Venus', 'Mars', 'Jupiter', 'Saturn'],
        correctAnswerIndex: 1,
        difficulty: QuestionDifficulty.medium,
        category: 'Science',
      ),
      Question(
        id: 'l${levelNumber}_q3',
        text: 'Who wrote the Indian national anthem?',
        options: ['Rabindranath Tagore', 'Mahatma Gandhi', 'Jawaharlal Nehru', 'Subhash Chandra Bose'],
        correctAnswerIndex: 0,
        difficulty: QuestionDifficulty.hard,
        category: 'History',
      ),
      Question(
        id: 'l${levelNumber}_q4',
        text: 'What is 15 × 8?',
        options: ['110', '120', '125', '130'],
        correctAnswerIndex: 1,
        difficulty: QuestionDifficulty.easy,
        category: 'Mathematics',
      ),
      Question(
        id: 'l${levelNumber}_q5',
        text: 'Which Bollywood actor is known as the "King of Bollywood"?',
        options: ['Amitabh Bachchan', 'Shah Rukh Khan', 'Salman Khan', 'Aamir Khan'],
        correctAnswerIndex: 1,
        difficulty: QuestionDifficulty.medium,
        category: 'Entertainment',
      ),
    ];
  }
}