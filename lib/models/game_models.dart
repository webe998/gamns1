import '../services/game_service.dart' show QuestionDifficulty;

// Level data model
class LevelData {
  final int levelNumber;
  final bool isUnlocked;
  final bool isCompleted;
  final bool isCurrent;
  final int stars; // 0-3 stars based on performance
  final int pointsReward;
  final double difficulty; // Multiplier for question difficulty

  const LevelData({
    required this.levelNumber,
    required this.isUnlocked,
    required this.isCompleted,
    required this.isCurrent,
    required this.stars,
    required this.pointsReward,
    required this.difficulty,
  });

  LevelData copyWith({
    int? levelNumber,
    bool? isUnlocked,
    bool? isCompleted,
    bool? isCurrent,
    int? stars,
    int? pointsReward,
    double? difficulty,
  }) {
    return LevelData(
      levelNumber: levelNumber ?? this.levelNumber,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      isCompleted: isCompleted ?? this.isCompleted,
      isCurrent: isCurrent ?? this.isCurrent,
      stars: stars ?? this.stars,
      pointsReward: pointsReward ?? this.pointsReward,
      difficulty: difficulty ?? this.difficulty,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'levelNumber': levelNumber,
      'isUnlocked': isUnlocked,
      'isCompleted': isCompleted,
      'isCurrent': isCurrent,
      'stars': stars,
      'pointsReward': pointsReward,
      'difficulty': difficulty,
    };
  }
  
  factory LevelData.fromJson(Map<String, dynamic> json) {
    return LevelData(
      levelNumber: json['levelNumber'] as int,
      isUnlocked: json['isUnlocked'] as bool,
      isCompleted: json['isCompleted'] as bool,
      isCurrent: json['isCurrent'] as bool,
      stars: json['stars'] as int,
      pointsReward: json['pointsReward'] as int,
      difficulty: (json['difficulty'] as num).toDouble(),
    );
  }
}

// Question model
class Question {
  final String id;
  final String text;
  final List<String> options;
  final int correctAnswerIndex;
  final QuestionDifficulty difficulty;
  final String category;
  final String? explanation;
  final String? imageUrl;

  const Question({
    required this.id,
    required this.text,
    required this.options,
    required this.correctAnswerIndex,
    required this.difficulty,
    required this.category,
    this.explanation,
    this.imageUrl,
  });

  bool isCorrect(int selectedIndex) => selectedIndex == correctAnswerIndex;
  
  String get correctAnswer => options[correctAnswerIndex];
  
  int get points => difficulty.points;
  
  int get timeLimit => difficulty.timeLimit;
}

// Question difficulty is now imported from game_service.dart

// Quiz session model
class QuizSession {
  final int levelNumber;
  final List<Question> questions;
  final DateTime startTime;
  int currentQuestionIndex;
  List<int?> userAnswers;
  List<int> timeSpentPerQuestion;
  int totalPoints;
  bool isCompleted;

  QuizSession({
    required this.levelNumber,
    required this.questions,
    required this.startTime,
    this.currentQuestionIndex = 0,
    List<int?>? userAnswers,
    List<int>? timeSpentPerQuestion,
    this.totalPoints = 0,
    this.isCompleted = false,
  }) : 
    userAnswers = userAnswers ?? List.filled(questions.length, null),
    timeSpentPerQuestion = timeSpentPerQuestion ?? List.filled(questions.length, 0);

  Question get currentQuestion => questions[currentQuestionIndex];
  
  bool get hasNextQuestion => currentQuestionIndex < questions.length - 1;
  
  bool get isLastQuestion => currentQuestionIndex == questions.length - 1;
  
  int get correctAnswers => userAnswers
      .asMap()
      .entries
      .where((entry) => 
          entry.value != null && 
          questions[entry.key].isCorrect(entry.value!))
      .length;
  
  int get totalQuestions => questions.length;
  
  double get accuracy => totalQuestions > 0 ? correctAnswers / totalQuestions : 0.0;
  
  // Calculate stars based on performance (0-3 stars)
  int get stars {
    if (accuracy >= 0.9) return 3;
    if (accuracy >= 0.7) return 2;
    if (accuracy >= 0.5) return 1;
    return 0;
  }
  
  void answerCurrentQuestion(int selectedIndex, int timeSpent) {
    if (currentQuestionIndex < questions.length) {
      userAnswers[currentQuestionIndex] = selectedIndex;
      timeSpentPerQuestion[currentQuestionIndex] = timeSpent;
      
      // Award points for correct answer
      if (questions[currentQuestionIndex].isCorrect(selectedIndex)) {
        // Bonus points for quick answers
        final timeBonus = _calculateTimeBonus(timeSpent, questions[currentQuestionIndex].timeLimit);
        totalPoints += questions[currentQuestionIndex].points + timeBonus;
      }
    }
  }
  
  int _calculateTimeBonus(int timeSpent, int timeLimit) {
    // Award bonus points for answering quickly
    final remainingTime = timeLimit - timeSpent;
    if (remainingTime > timeLimit * 0.5) {
      return 5; // Fast answer bonus
    } else if (remainingTime > 0) {
      return 2; // Good answer bonus
    }
    return 0; // No bonus for slow/timeout
  }
  
  void moveToNextQuestion() {
    if (hasNextQuestion) {
      currentQuestionIndex++;
    } else {
      isCompleted = true;
    }
  }
  
  QuizResult getResult() {
    return QuizResult(
      levelNumber: levelNumber,
      totalQuestions: totalQuestions,
      correctAnswers: correctAnswers,
      totalPoints: totalPoints,
      stars: stars,
      accuracy: accuracy,
      totalTimeSpent: timeSpentPerQuestion.reduce((a, b) => a + b),
      startTime: startTime,
      endTime: DateTime.now(),
    );
  }
}

// Quiz result model
class QuizResult {
  final int levelNumber;
  final int totalQuestions;
  final int correctAnswers;
  final int totalPoints;
  final int stars;
  final double accuracy;
  final int totalTimeSpent; // in seconds
  final DateTime startTime;
  final DateTime endTime;

  const QuizResult({
    required this.levelNumber,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.totalPoints,
    required this.stars,
    required this.accuracy,
    required this.totalTimeSpent,
    required this.startTime,
    required this.endTime,
  });

  Duration get duration => endTime.difference(startTime);
  
  String get performanceMessage {
    switch (stars) {
      case 3:
        return "Outstanding! Perfect performance! 🌟";
      case 2:
        return "Great job! Well done! 👏";
      case 1:
        return "Good effort! Keep practicing! 💪";
      default:
        return "Don't give up! Try again! 🚀";
    }
  }
  
  String get accuracyPercentage => "${(accuracy * 100).toStringAsFixed(1)}%";
}

// Gift card model for shop
class GiftCard {
  final String id;
  final String name;
  final String brand;
  final int pointsCost;
  final int valueInINR;
  final String description;
  final String imageUrl;
  final bool isActive;
  final String category; // 'ecommerce', 'mobile', 'entertainment', etc.

  const GiftCard({
    required this.id,
    required this.name,
    required this.brand,
    required this.pointsCost,
    required this.valueInINR,
    required this.description,
    required this.imageUrl,
    this.isActive = true,
    required this.category,
  });

  double get pointsPerRupee => pointsCost / valueInINR;
}

// User profile model
class UserProfile {
  final String uid;
  final String displayName;
  final String email;
  final bool isGuest;
  final int totalPoints;
  final int currentPoints;
  final int levelsCompleted;
  final int totalStars;
  final DateTime createdAt;
  final DateTime lastPlayedAt;
  final Map<String, dynamic> preferences;

  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.isGuest,
    required this.totalPoints,
    required this.currentPoints,
    required this.levelsCompleted,
    required this.totalStars,
    required this.createdAt,
    required this.lastPlayedAt,
    required this.preferences,
  });

  int get averageStars => levelsCompleted > 0 ? (totalStars / levelsCompleted).round() : 0;
  
  String get playerLevel {
    if (levelsCompleted >= 40) return "Master";
    if (levelsCompleted >= 30) return "Expert";
    if (levelsCompleted >= 20) return "Advanced";
    if (levelsCompleted >= 10) return "Intermediate";
    return "Beginner";
  }
}

// Leaderboard entry model
class LeaderboardEntry {
  final String userId;
  final String displayName;
  final int totalPoints;
  final int levelsCompleted;
  final int totalStars;
  final bool isGuest;
  final int rank;

  const LeaderboardEntry({
    required this.userId,
    required this.displayName,
    required this.totalPoints,
    required this.levelsCompleted,
    required this.totalStars,
    required this.isGuest,
    required this.rank,
  });

  String get playerLevel {
    if (levelsCompleted >= 40) return "Master";
    if (levelsCompleted >= 30) return "Expert";
    if (levelsCompleted >= 20) return "Advanced";
    if (levelsCompleted >= 10) return "Intermediate";
    return "Beginner";
  }
}