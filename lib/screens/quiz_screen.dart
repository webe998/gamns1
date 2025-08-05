import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/game_service.dart';
import '../widgets/game_components.dart';
import '../models/game_models.dart';
import '../utils/error_handler.dart';
import 'dart:async';

class QuizScreen extends StatefulWidget {
  final int levelNumber;

  const QuizScreen({super.key, required this.levelNumber});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  late QuizSession _quizSession;
  late AnimationController _timerController;
  late AnimationController _questionController;
  late Animation<double> _slideAnimation;
  
  Timer? _timer;
  int _timeRemaining = 0;
  int? _selectedAnswer;
  bool _showCorrectAnswer = false;
  
  @override
  void initState() {
    super.initState();
    _initializeQuiz();
    _setupAnimations();
    _startQuestion();
  }
  
  void _initializeQuiz() {
    final questions = QuestionBank.getQuestionsForLevel(widget.levelNumber);
    _quizSession = QuizSession(
      levelNumber: widget.levelNumber,
      questions: questions,
      startTime: DateTime.now(),
    );
  }
  
  void _setupAnimations() {
    _timerController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    
    _questionController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _slideAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _questionController,
      curve: Curves.easeInOut,
    ));
  }
  
  void _startQuestion() {
    _selectedAnswer = null;
    _showCorrectAnswer = false;
    _timeRemaining = _quizSession.currentQuestion.timeLimit;
    
    _questionController.forward();
    _startTimer();
  }
  
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _timeRemaining--;
        if (_timeRemaining <= 0) {
          _handleTimeout();
        }
      });
    });
  }
  
  void _handleTimeout() {
    _timer?.cancel();
    _handleAnswer(null); // No answer selected
  }
  
  void _handleAnswer(int? selectedIndex) {
    if (_showCorrectAnswer) return;
    
    // Add haptic feedback for answer selection
    if (selectedIndex != null) {
      HapticFeedback.lightImpact();
    }
    
    setState(() {
      _selectedAnswer = selectedIndex;
      _showCorrectAnswer = true;
    });
    
    _timer?.cancel();
    
    final timeSpent = _quizSession.currentQuestion.timeLimit - _timeRemaining;
    _quizSession.answerCurrentQuestion(selectedIndex ?? -1, timeSpent);
    
    // Add haptic feedback for correct/incorrect answer
    Future.delayed(const Duration(milliseconds: 100), () {
      if (selectedIndex != null && selectedIndex == _quizSession.currentQuestion.correctAnswerIndex) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.heavyImpact();
      }
    });
    
    // Show result for 2 seconds, then move to next question
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _nextQuestion();
      }
    });
  }
  
  void _nextQuestion() {
    if (_quizSession.hasNextQuestion) {
      _questionController.reverse().then((_) {
        setState(() {
          _quizSession.moveToNextQuestion();
        });
        _startQuestion();
      });
    } else {
      _finishQuiz();
    }
  }
  
  void _finishQuiz() async {
    _timer?.cancel();
    final result = _quizSession.getResult();
    
    try {
      // Update game service
      final gameService = Provider.of<GameService>(context, listen: false);
      await gameService.completeLevel(widget.levelNumber, result.stars, result.totalPoints);
      
      // Show result dialog
      _showResultDialog(result);
    } catch (e) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(
          context,
          'Failed to save level progress. Please try again.'
        );
        // Still show result dialog even if save failed
        _showResultDialog(result);
      }
    }
  }
  
  void _showResultDialog(QuizResult result) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => RewardPopup(
        title: result.performanceMessage,
        message: 'You got ${result.correctAnswers}/${result.totalQuestions} questions correct!',
        points: result.totalPoints,
        onContinue: () {
          Navigator.pop(context); // Close dialog
          Navigator.pop(context, true); // Return to levels map with success flag
        },
      ),
    );
  }
  
  @override
  void dispose() {
    _timer?.cancel();
    _timerController.dispose();
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF004CFF),
              Color(0xFF0D47A1),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildProgressBar(),
              Expanded(
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _slideAnimation,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(_slideAnimation.value * MediaQuery.of(context).size.width, 0),
                        child: _buildQuestionCard(),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildHeader() {
    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: () => _showExitDialog(),
              icon: const Icon(Icons.close, color: Colors.white, size: 28),
            ),
            Column(
              children: [
                Text(
                  'Level ${widget.levelNumber}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Question ${_quizSession.currentQuestionIndex + 1}/${_quizSession.totalQuestions}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
            RepaintBoundary(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _timeRemaining <= 5 ? Colors.red : Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.timer,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$_timeRemaining',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildProgressBar() {
    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        child: ProgressRing(
          progress: (_quizSession.currentQuestionIndex + 1) / _quizSession.totalQuestions,
          size: 40,
          strokeWidth: 4,
          progressColor: const Color(0xFFFFD700),
          backgroundColor: Colors.white.withOpacity(0.3),
        ),
      ),
    );
  }
  
  Widget _buildQuestionCard() {
    final question = _quizSession.currentQuestion;
    
    return Container(
      margin: const EdgeInsets.all(16),
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Question difficulty and points
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getDifficultyColor(question.difficulty),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      question.difficulty.name.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.stars, color: Color(0xFFFFD700), size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '+${question.points}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFFD700),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // Question text
              Text(
                question.text,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Answer options
              Expanded(
                child: ListView.builder(
                  itemCount: question.options.length,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: _buildAnswerOption(question, index),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildAnswerOption(Question question, int index) {
    final isSelected = _selectedAnswer == index;
    final isCorrect = question.correctAnswerIndex == index;
    final showResult = _showCorrectAnswer;
    
    Color backgroundColor;
    Color textColor = Colors.black;
    
    if (showResult) {
      if (isCorrect) {
        backgroundColor = const Color(0xFF4CAF50);
        textColor = Colors.white;
      } else if (isSelected) {
        backgroundColor = const Color(0xFFFF5252);
        textColor = Colors.white;
      } else {
        backgroundColor = Colors.grey[200]!;
      }
    } else {
      backgroundColor = isSelected 
          ? const Color(0xFFFF6B35).withOpacity(0.2)
          : Colors.grey[100]!;
    }
    
    return RepaintBoundary(
      child: GameButton(
        text: '${String.fromCharCode(65 + index)}. ${question.options[index]}',
        backgroundColor: backgroundColor,
        textColor: textColor,
        onPressed: showResult ? null : () => _handleAnswer(index),
        isDisabled: showResult,
      ),
    );
  }
  
  Color _getDifficultyColor(QuestionDifficulty difficulty) {
    if (difficulty == QuestionDifficulty.easy) {
      return const Color(0xFF4CAF50);
    } else if (difficulty == QuestionDifficulty.medium) {
      return const Color(0xFFFF9800);
    } else {
      return const Color(0xFFFF5252);
    }
  }
  
  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit Quiz'),
        content: const Text('Are you sure you want to exit? Your progress will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continue Playing'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Exit quiz
            },
            child: const Text('Exit', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}