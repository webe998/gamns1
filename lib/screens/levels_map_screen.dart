import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth_service.dart';
import '../widgets/game_components.dart';
import '../services/game_service.dart';
import '../utils/error_handler.dart';
import 'quiz_screen.dart';

class LevelsMapScreen extends StatefulWidget {
  const LevelsMapScreen({super.key});

  @override
  State<LevelsMapScreen> createState() => _LevelsMapScreenState();
}

class _LevelsMapScreenState extends State<LevelsMapScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final gameService = Provider.of<GameService>(context);
    
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF87CEEB), // Sky blue
              Color(0xFF98FB98), // Pale green
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: _buildContent(context, authService, gameService),
          ),
        ),
      ),
    );
  }
  
  Widget _buildContent(BuildContext context, AuthService authService, GameService gameService) {
    // Handle loading state
    if (gameService.isLoading) {
      return ErrorHandler.buildLoadingWidget(message: 'Loading your progress...');
    }
    
    // Handle error state
    if (gameService.error != null) {
      return ErrorHandler.buildErrorWidget(
        gameService.error!,
        onRetry: () async {
          try {
            await gameService.retryInitialization();
          } catch (e) {
            if (context.mounted) {
              ErrorHandler.showErrorSnackBar(context, 'Failed to reload game data');
            }
          }
        },
      );
    }
    
    // Handle uninitialized state
    if (!gameService.isInitialized) {
      return ErrorHandler.buildLoadingWidget(message: 'Initializing game...');
    }
    
    return Column(
      children: [
        // Header
        _buildHeader(context, authService, gameService),
        
        // Levels Grid
        Expanded(
          child: _buildLevelsGrid(context, gameService),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, AuthService authService, GameService gameService) {
    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back!',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                      Text(
                        authService.isGuest 
                            ? 'Guest Player'
                            : authService.currentUser?.displayName ?? 'Player',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: 8),
                
                // Points display
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.stars, color: Colors.yellow, size: 20),
                      const SizedBox(width: 8),
                      PointsCounter(
                        points: gameService.totalPoints,
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Progress bar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Overall Progress',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '${gameService.completedLevels}/${GameService.totalLevels}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ProgressRing(
                    progress: gameService.overallProgress,
                    size: 40,
                    strokeWidth: 4,
                    progressColor: const Color(0xFFFFD700),
                    backgroundColor: Colors.white.withOpacity(0.3),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelsGrid(BuildContext context, GameService gameService) {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Choose Your Level',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          
          // Levels arranged in a path-like pattern
          ...List.generate(
            (GameService.totalLevels / 5).ceil(),
            (rowIndex) => _buildLevelRow(context, gameService, rowIndex),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelRow(BuildContext context, GameService gameService, int rowIndex) {
    final startLevel = rowIndex * 5 + 1;
    final isEvenRow = rowIndex % 2 == 0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 32),
      child: Row(
        mainAxisAlignment: isEvenRow 
            ? MainAxisAlignment.spaceEvenly 
            : MainAxisAlignment.spaceEvenly,
        children: List.generate(5, (index) {
          final levelNumber = startLevel + index;
          if (levelNumber > GameService.totalLevels) {
            return const SizedBox(width: 80, height: 80);
          }
          
          final levelData = gameService.getLevelData(levelNumber);
          
          return AnimatedContainer(
            duration: Duration(milliseconds: 200 + (index * 100)),
            child: Column(
              children: [
                LevelCard(
                  levelNumber: levelNumber,
                  isUnlocked: levelData.isUnlocked,
                  isCompleted: levelData.isCompleted,
                  isCurrent: levelData.isCurrent,
                  stars: levelData.stars,
                  onTap: () => _startLevel(context, levelNumber),
                ),
                const SizedBox(height: 8),
                
                // Level info
                if (levelData.isUnlocked) ...[
                  Text(
                    'Level $levelNumber',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '${levelData.pointsReward} pts',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
                
                // Connection line to next level
                if (index < 4 && levelNumber < GameService.totalLevels)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    height: 2,
                    width: 40,
                    color: levelData.isCompleted 
                        ? const Color(0xFFFFD700)
                        : Colors.white.withOpacity(0.3),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  void _startLevel(BuildContext context, int levelNumber) async {
    try {
      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => QuizScreen(levelNumber: levelNumber),
        ),
      );
      
      // Show success message if level was completed
      if (result == true && context.mounted) {
        ErrorHandler.showSuccessSnackBar(
          context, 
          'Level $levelNumber completed! 🎉'
        );
      }
    } catch (e) {
      if (context.mounted) {
        ErrorHandler.showErrorSnackBar(
          context,
          'Failed to start level $levelNumber'
        );
      }
    }
  }
}