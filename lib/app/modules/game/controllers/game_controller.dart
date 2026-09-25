import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tictacinfini/app/data/models/game_state.dart';
import 'package:tictacinfini/app/core/theme/theme_controller.dart';
import 'package:tictacinfini/app/core/utils/feedback_utils.dart';
import 'package:tictacinfini/app/modules/game/controllers/user_stats_controller.dart';
import 'package:tictacinfini/app/modules/game/views/widgets/victory_dashboard_popup.dart';
import 'package:tictacinfini/app/modules/game/controllers/ai_controller.dart';

import 'package:tictacinfini/app/core/utils/background_music_controller.dart';
import '../../../routes/app_routes.dart';

class GameController extends GetxController {
  final playerXPositions = <int>[].obs;
  final playerOPositions = <int>[].obs;
  final board = RxList<String>.filled(9, '');
  final isXTurn = true.obs;
  final gameState = GameState.playing.obs;
  final winner = ''.obs;
  final winningPattern = <int>[].obs;
  final gameMode = GameMode.localPvP.obs;
  final aiDifficulty = AIDifficulty.medium.obs;
  final coinReward = 0.obs;

  // Timer logic
  Timer? _timer;
  final timerProgress = 1.0.obs;
  static const turnDuration = Duration(seconds: 15);
  static const refreshRate = Duration(milliseconds: 100);

  final userStats = Get.find<UserStatsController>();

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      if (Get.arguments is GameMode) {
        gameMode.value = Get.arguments as GameMode;
      } else if (Get.arguments is Map) {
        gameMode.value = Get.arguments['mode'] as GameMode;
        aiDifficulty.value = Get.arguments['difficulty'] as AIDifficulty;
      }
    }
    _setupMusic();
    startTimer();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  void startTimer() {
    _timer?.cancel();
    if (_pausedByPlayables) return;
    timerProgress.value = 1.0;
    _timer = Timer.periodic(refreshRate, (timer) {
      if (_pausedByPlayables || gameState.value != GameState.playing) {
        timer.cancel();
        return;
      }
      
      final decrement = refreshRate.inMilliseconds / turnDuration.inMilliseconds;
      timerProgress.value -= decrement;

      if (timerProgress.value <= 0) {
        timer.cancel();
        _handleTimeout();
      }
    });
  }

  void _handleTimeout() {
    if (gameState.value != GameState.playing) return;
    
    final emptyIndices = <int>[];
    for (int i = 0; i < 9; i++) {
      if (board[i] == '') emptyIndices.add(i);
    }
    
    if (emptyIndices.isNotEmpty) {
      final randomIndex = emptyIndices[Random().nextInt(emptyIndices.length)];
      makeMove(randomIndex);
    } else {
      isXTurn.value = !isXTurn.value;
      startTimer();
    }
  }

  void _triggerAIMove() {
    if (_pausedByPlayables || gameState.value != GameState.playing || isXTurn.value) return;
    
    // Simple delay for realism
    Future.delayed(const Duration(milliseconds: 800), () {
      if (_pausedByPlayables || gameState.value != GameState.playing || isXTurn.value) return;
      
      final move = AiController.getBestMove(
        aiPositions: playerOPositions,
        playerPositions: playerXPositions,
        difficulty: aiDifficulty.value,
      );
      
      if (move != -1) {
        makeMove(move);
      }
    });
  }

  void _setupMusic() {
    try {
      if (Get.isRegistered<BackgroundMusicController>()) {
        BackgroundMusicController.to.setLowVolume();
      }
    } catch (_) {}
  }

  bool _pausedByPlayables = false;

  /// YouTube Playables SDK pause — freeze timer and turns.
  void pauseForPlayables() {
    _pausedByPlayables = true;
    _timer?.cancel();
  }

  /// YouTube Playables SDK resume.
  void resumeForPlayables() {
    if (!_pausedByPlayables) return;
    _pausedByPlayables = false;
    if (gameState.value == GameState.playing) {
      startTimer();
      if (gameMode.value == GameMode.vsAI && !isXTurn.value) {
        _triggerAIMove();
      }
    }
  }

  void makeMove(int index) {
    if (_pausedByPlayables) return;
    if (board[index] != '' || gameState.value != GameState.playing) return;

    FeedbackUtils.lightImpact();
    
    // Play sound from current theme
    final theme = Get.find<ThemeController>().currentTileTheme;
    FeedbackUtils.playSound(theme.soundPath);

    if (isXTurn.value) {
      playerXPositions.add(index);
      if (playerXPositions.length > 3) {
        playerXPositions.removeAt(0);
      }
    } else {
      playerOPositions.add(index);
      if (playerOPositions.length > 3) {
        playerOPositions.removeAt(0);
      }
    }

    _updateBoard();
    
    if (_checkWinner()) {
      _timer?.cancel();
      FeedbackUtils.vibrate();
      _handleGameOver();
      return;
    }

    isXTurn.value = !isXTurn.value;
    startTimer();

    if (gameMode.value == GameMode.vsAI && !isXTurn.value) {
      _triggerAIMove();
    }
  }

  void _handleGameOver() {
    if (gameState.value == GameState.winner) {
      Future.delayed(const Duration(seconds: 1), () {
        final theme = Get.find<ThemeController>().currentTileTheme;
        int coins = 0;
        int xp = 0;

        if (gameMode.value == GameMode.localPvP) {
          coins = 0;
          xp = 25;
          userStats.addWin(coins: 0, xp: 25);
          FeedbackUtils.playSound('sounds/winning_sound.mp3');
        } else {
          if (winner.value == 'X') {
            switch (aiDifficulty.value) {
              case AIDifficulty.easy:
                coins = 10;
                xp = 15;
                break;
              case AIDifficulty.medium:
                coins = 15;
                xp = 25;
                break;
              case AIDifficulty.expert:
                coins = 25;
                xp = 50;
                break;
            }
            userStats.addWin(coins: coins, xp: xp);
            FeedbackUtils.playSound('sounds/winning_sound.mp3');
          } else {
            coins = -5;
            xp = 0;
            userStats.updateCoins(-5);
            FeedbackUtils.playSound('sounds/loss_sound.mp3');
          }
        }

        coinReward.value = coins;

        if (Get.isDialogOpen == false) {
          Get.dialog(
            VictoryDashboardPopup(
              theme: theme,
              winner: winner.value,
              coinReward: coins,
              xpReward: xp,
            ),
            barrierColor: Colors.transparent,
            barrierDismissible: false,
            useSafeArea: false,
          );
        }
      });
    }
  }

  void _updateBoard() {
    final newBoard = List<String>.filled(9, '');
    for (var pos in playerXPositions) {
      newBoard[pos] = 'X';
    }
    for (var pos in playerOPositions) {
      newBoard[pos] = 'O';
    }
    board.assignAll(newBoard);
  }

  bool _checkWinner() {
    const winPatterns = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // Horizontal
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // Vertical
      [0, 4, 8], [2, 4, 6]             // Diagonal
    ];

    for (var pattern in winPatterns) {
      final a = pattern[0];
      final b = pattern[1];
      final c = pattern[2];

      if (board[a] != '' && board[a] == board[b] && board[a] == board[c]) {
        gameState.value = GameState.winner;
        winner.value = board[a];
        FeedbackUtils.playJingle('sounds/winner_line_sound.mp3');
        winningPattern.assignAll(pattern);
        return true;
      }
    }
    
    return false;
  }

  bool isOldestForPlayer(int index, String player) {
    if (player == 'X') {
      return playerXPositions.isNotEmpty && playerXPositions[0] == index && playerXPositions.length == 3;
    } else if (player == 'O') {
      return playerOPositions.isNotEmpty && playerOPositions[0] == index && playerOPositions.length == 3;
    }
    return false;
  }

  void resetGame() {
    // If resetting from a win, don't penalize. If resetting while playing, it's a loss.
    if (gameState.value == GameState.playing && board.any((e) => e != '')) {
      userStats.addLoss();
    }
    
    playerXPositions.clear();
    playerOPositions.clear();
    board.assignAll(List.filled(9, ''));
    isXTurn.value = true;
    gameState.value = GameState.playing;
    winner.value = '';
    winningPattern.clear();
    startTimer();
  }

  void exitToMenu() {
    _timer?.cancel();
    _timer = null;
    
    // Restore music volume
    try {
      if (Get.isRegistered<BackgroundMusicController>()) {
        BackgroundMusicController.to.setNormalVolume();
      }
    } catch (_) {}

    // Clear state
    playerXPositions.clear();
    playerOPositions.clear();
    board.assignAll(List.filled(9, ''));
    gameState.value = GameState.idle;
    winner.value = '';
    winningPattern.clear();

    Get.offAllNamed(Routes.HOME);
  }
}
