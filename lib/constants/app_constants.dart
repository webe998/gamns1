import 'package:flutter/material.dart';

class AppConstants {
  // App Information
  static const String appName = 'GAMNS Quiz';
  static const String appDescription = 'Test your knowledge, win rewards!';
  static const String appVersion = '1.0.0';

  // Game Configuration
  static const int totalLevels = 50;
  static const int basePointsPerLevel = 50;
  static const double difficultyIncrease = 0.2; // 20% increase per level group
  static const int questionsPerLevel = 5;
  static const int maxStars = 3;

  // UI Constants
  static const double borderRadius = 16.0;
  static const double cardElevation = 8.0;
  static const double buttonHeight = 56.0;
  static const double iconSize = 24.0;
  static const double avatarSize = 40.0;

  // Animation Durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 400);
  static const Duration longAnimationDuration = Duration(milliseconds: 800);
  static const Duration pageTransitionDuration = Duration(milliseconds: 300);

  // Timeouts and Delays
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration debounceDelay = Duration(milliseconds: 300);
  static const Duration splashScreenDelay = Duration(seconds: 2);
  static const Duration snackBarDuration = Duration(seconds: 4);

  // Question Time Limits (in seconds)
  static const int easyQuestionTimeLimit = 15;
  static const int mediumQuestionTimeLimit = 12;
  static const int hardQuestionTimeLimit = 10;

  // Points System
  static const int easyQuestionPoints = 10;
  static const int mediumQuestionPoints = 20;
  static const int hardQuestionPoints = 30;
  static const int fastAnswerBonus = 5;
  static const int goodAnswerBonus = 2;

  // Performance Thresholds
  static const double excellentAccuracy = 0.9; // 90%
  static const double goodAccuracy = 0.7; // 70%
  static const double passAccuracy = 0.5; // 50%

  // Local Storage Keys
  static const String totalPointsKey = 'total_points';
  static const String currentLevelKey = 'current_level';
  static const String levelsDataKey = 'levels_data';
  static const String userPreferencesKey = 'user_preferences';
  static const String gameStatsKey = 'game_stats';

  // Error Messages
  static const String genericErrorMessage =
      'Something went wrong. Please try again.';
  static const String networkErrorMessage =
      'Please check your internet connection.';
  static const String loadingGameDataMessage = 'Loading your game progress...';
  static const String savingProgressMessage = 'Saving your progress...';

  // Validation Patterns
  static const String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
  static const int minPasswordLength = 6;
  static const int maxNameLength = 50;

  // Feature Flags (for future development)
  static const bool enableAnalytics = true;
  static const bool enableCrashReporting = true;
  static const bool enablePerformanceMonitoring = true;
  static const bool enableOfflineMode = true;

  // Level Categories (for future expansion)
  static const List<String> questionCategories = [
    'Geography',
    'Science',
    'History',
    'Mathematics',
    'Entertainment',
    'Sports',
    'Technology',
    'Literature',
    'Art',
    'Music',
  ];

  // Indian Market Specific
  static const List<String> supportedLanguages = ['en', 'hi', 'ta', 'te', 'bn'];
  static const String defaultCurrency = 'INR';
  static const String defaultRegion = 'IN';

  // Gift Card Categories (for shop implementation)
  static const List<String> giftCardCategories = [
    'ecommerce',
    'mobile',
    'entertainment',
    'food',
    'travel',
    'shopping',
  ];

  // Popular Indian Gift Cards
  static const List<Map<String, dynamic>> popularGiftCards = [
    {'name': 'Amazon India', 'category': 'ecommerce', 'minValue': 50},
    {'name': 'Flipkart', 'category': 'ecommerce', 'minValue': 50},
    {'name': 'Paytm', 'category': 'mobile', 'minValue': 10},
    {'name': 'Swiggy', 'category': 'food', 'minValue': 100},
    {'name': 'Zomato', 'category': 'food', 'minValue': 100},
    {'name': 'BookMyShow', 'category': 'entertainment', 'minValue': 150},
  ];

  // Social Features (for future development)
  static const int maxLeaderboardEntries = 100;
  static const int dailyBonusPoints = 10;
  static const int referralBonusPoints = 100;
  static const int streakBonusMultiplier = 2;

  // Performance Optimization
  static const int maxCacheSize = 50; // Number of cached items
  static const Duration cacheExpiration = Duration(hours: 24);
  static const int imageCompressionQuality = 85;
  static const double imageMaxWidth = 800.0;
  static const double imageMaxHeight = 600.0;
}

class AppColors {
  // Primary Colors
  static const primaryOrange = Color(0xFFFF6B35);
  static const primaryBlue = Color(0xFF004CFF);
  static const primaryGreen = Color(0xFF4CAF50);
  static const primaryRed = Color(0xFFFF5252);

  // Secondary Colors
  static const secondaryOrange = Color(0xFFE65100);
  static const secondaryBlue = Color(0xFF0D47A1);
  static const secondaryGreen = Color(0xFF2E7D32);
  static const secondaryRed = Color(0xFFD32F2F);

  // Gradient Colors
  static const skyBlue = Color(0xFF87CEEB);
  static const paleGreen = Color(0xFF98FB98);
  static const goldYellow = Color(0xFFFFD700);

  // Neutral Colors
  static const backgroundLight = Color(0xFFF5F5F5);
  static const backgroundDark = Color(0xFF121212);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const surfaceDark = Color(0xFF1E1E1E);

  // Text Colors
  static const textPrimary = Color(0xFF212121);
  static const textSecondary = Color(0xFF757575);
  static const textDisabled = Color(0xFFBDBDBD);
  static const textOnPrimary = Color(0xFFFFFFFF);

  // Status Colors
  static const success = Color(0xFF4CAF50);
  static const warning = Color(0xFFFF9800);
  static const error = Color(0xFFFF5252);
  static const info = Color(0xFF2196F3);

  // Difficulty Colors
  static const easyDifficulty = Color(0xFF4CAF50);
  static const mediumDifficulty = Color(0xFFFF9800);
  static const hardDifficulty = Color(0xFFFF5252);
}

class AppDimensions {
  // Padding and Margins
  static const double paddingXXS = 2.0;
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;
  static const double paddingXXL = 48.0;

  // Font Sizes
  static const double fontSizeXXS = 10.0;
  static const double fontSizeXS = 12.0;
  static const double fontSizeS = 14.0;
  static const double fontSizeM = 16.0;
  static const double fontSizeL = 18.0;
  static const double fontSizeXL = 20.0;
  static const double fontSizeXXL = 24.0;
  static const double fontSizeHeading = 28.0;
  static const double fontSizeTitle = 32.0;

  // Border Radius
  static const double radiusXS = 4.0;
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusCircle = 50.0;

  // Component Sizes
  static const double buttonHeight = 48.0;
  static const double buttonHeightLarge = 56.0;
  static const double buttonHeightSmall = 40.0;
  static const double iconSizeS = 16.0;
  static const double iconSizeM = 24.0;
  static const double iconSizeL = 32.0;
  static const double iconSizeXL = 48.0;
  static const double iconSizeXXL = 64.0;

  // Screen Breakpoints
  static const double mobileMaxWidth = 600.0;
  static const double tabletMaxWidth = 1024.0;
  static const double desktopMinWidth = 1025.0;

  // Elevation
  static const double elevationS = 2.0;
  static const double elevationM = 4.0;
  static const double elevationL = 8.0;
  static const double elevationXL = 16.0;
}
