import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:tictacinfini/app/core/playables/playables_service.dart';
import 'package:tictacinfini/app/data/models/tile_theme.dart';
import 'package:tictacinfini/app/data/models/user_model.dart';
import 'package:tictacinfini/app/data/services/storage_service.dart';

// Reward amounts for each day (index 0 = Day 1)
const kDailyRewards = [50, 100, 150, 200, 300, 500, 1000];

class UserStatsController extends GetxController {
  final StorageService _storage = StorageService();
  final user = UserModel().obs;
  final highScores = <int>[].obs;

  @override
  void onInit() {
    super.onInit();
    user.value = _storage.loadUser();
    highScores.assignAll(_storage.loadHighScores());
  }

  int get currentLevel => user.value.currentXP ~/ 50;
  double get levelProgress => (user.value.currentXP % 50) / 50.0;

  void _saveStats() {
    _storage.saveUser(user.value);
    _updateHighScores(user.value.winStreak);
    _sendPlayablesScore();
  }

  void _sendPlayablesScore() {
    if (!Get.isRegistered<PlayablesService>()) return;
    // Best win streak is the single progress dimension shown on YouTube.
    final best = highScores.isNotEmpty
        ? highScores.first
        : user.value.winStreak;
    if (best > 0) {
      PlayablesService.to.sendBestScore(best);
    }
  }

  void addWin({int coins = 20, int xp = 50}) {
    user.value = user.value.copyWith(
      totalWins: user.value.totalWins + 1,
      coins: user.value.coins + coins,
      currentXP: user.value.currentXP + xp,
      winStreak: user.value.winStreak + 1,
    );
    _saveStats();
  }

  void addLoss({int coins = 2, int xp = 10}) {
    user.value = user.value.copyWith(
      coins: user.value.coins + coins,
      currentXP: user.value.currentXP + xp,
      winStreak: 0,
    );
    _saveStats();
  }

  void updateCoins(int amount) {
    final currentCoins = user.value.coins;
    final newCoins = (currentCoins + amount).clamp(0, 999999);
    user.value = user.value.copyWith(coins: newCoins);
    _saveStats();
  }

  /// Returns true if user can claim today's reward (hasn't claimed today)
  bool canClaimReward() {
    final last = user.value.lastClaimedReward;
    if (last == null) return true;
    final now = DateTime.now();
    final lastDate = DateTime(last.year, last.month, last.day);
    final today = DateTime(now.year, now.month, now.day);
    return today.isAfter(lastDate);
  }

  /// Returns the NEXT reward day index (0-6) to be claimed
  int get nextRewardDayIndex {
    final streak = user.value.dailyStreak;
    return streak.clamp(0, 6);
  }

  /// The coin amount for the next claimable day
  int get nextRewardAmount => kDailyRewards[nextRewardDayIndex];

  void claimDailyReward() {
    if (!canClaimReward()) return;

    final now = DateTime.now();
    final last = user.value.lastClaimedReward;
    int newStreak;

    if (last == null) {
      newStreak = 1;
    } else {
      final lastDate = DateTime(last.year, last.month, last.day);
      final today = DateTime(now.year, now.month, now.day);
      final dayGap = today.difference(lastDate).inDays;

      if (dayGap == 1) {
        // Consecutive day — advance streak
        newStreak = (user.value.dailyStreak + 1).clamp(1, 7);
      } else {
        // Missed a day (gap > 1) — reset streak
        newStreak = 1;
      }
    }

    // After day 7, cycle back to 0 so the journey repeats
    final rewardIndex = (newStreak - 1).clamp(0, 6);
    final coins = kDailyRewards[rewardIndex];

    user.value = user.value.copyWith(
      coins: user.value.coins + coins,
      lastClaimedReward: now,
      dailyStreak: newStreak >= 7 ? 0 : newStreak,
    );
    _saveStats();
    HapticFeedback.heavyImpact();
  }

  void _updateHighScores(int streak) {
    if (!highScores.contains(streak)) {
      highScores.add(streak);
      highScores.sort((a, b) => b.compareTo(a));
      if (highScores.length > 5) highScores.removeLast();
      _storage.saveHighScores(highScores);
    }
  }

  bool isThemeUnlocked(ThemeType type) {
    return user.value.unlockedThemes.contains(type.name);
  }

  void purchaseTheme(ThemeType type) {
    TileTheme theme;
    switch (type) {
      case ThemeType.classicWood: theme = TileTheme.wood(); break;
      case ThemeType.neonOLED: theme = TileTheme.neon(); break;
      case ThemeType.sketchbook: theme = TileTheme.sketchbook(); break;
      case ThemeType.space: theme = TileTheme.space(); break;
      case ThemeType.retroArcade: theme = TileTheme.retro(); break;
      case ThemeType.stoneTemple: theme = TileTheme.stone(); break;
      case ThemeType.liquidJelly: theme = TileTheme.jelly(); break;
    }

    if (user.value.coins >= theme.price) {
      final newUnlocked = List<String>.from(user.value.unlockedThemes);
      newUnlocked.add(type.name);

      user.value = user.value.copyWith(
        coins: user.value.coins - theme.price,
        unlockedThemes: newUnlocked,
      );
      _saveStats();
      HapticFeedback.heavyImpact();
      Get.snackbar(
        'Success!',
        '${type.name.capitalizeFirst} Theme Unlocked!',
        backgroundColor: Colors.greenAccent,
        colorText: Colors.black,
      );
    } else {
      Get.snackbar(
        'Insufficient Coins',
        'You need ${theme.price - user.value.coins} more coins.',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }
}
