class UserModel {
  final int totalWins;
  final int coins;
  final int currentXP;
  final int winStreak;
  final DateTime? lastClaimedReward;
  final List<String> unlockedThemes;
  final int dailyStreak; // 1-7, resets if gap > 2 days

  UserModel({
    this.totalWins = 0,
    this.coins = 0,
    this.currentXP = 0,
    this.winStreak = 0,
    this.lastClaimedReward,
    this.unlockedThemes = const ['classicWood'],
    this.dailyStreak = 0,
  });

  UserModel copyWith({
    int? totalWins,
    int? coins,
    int? currentXP,
    int? winStreak,
    DateTime? lastClaimedReward,
    List<String>? unlockedThemes,
    int? dailyStreak,
  }) {
    return UserModel(
      totalWins: totalWins ?? this.totalWins,
      coins: coins ?? this.coins,
      currentXP: currentXP ?? this.currentXP,
      winStreak: winStreak ?? this.winStreak,
      lastClaimedReward: lastClaimedReward ?? this.lastClaimedReward,
      unlockedThemes: unlockedThemes ?? this.unlockedThemes,
      dailyStreak: dailyStreak ?? this.dailyStreak,
    );
  }

  Map<String, dynamic> toJson() => {
        'totalWins': totalWins,
        'coins': coins,
        'currentXP': currentXP,
        'winStreak': winStreak,
        'lastClaimedReward': lastClaimedReward?.toIso8601String(),
        'unlockedThemes': unlockedThemes,
        'dailyStreak': dailyStreak,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        totalWins: json['totalWins'] ?? 0,
        coins: json['coins'] ?? 0,
        currentXP: json['currentXP'] ?? 0,
        winStreak: json['winStreak'] ?? 0,
        lastClaimedReward: json['lastClaimedReward'] != null
            ? DateTime.parse(json['lastClaimedReward'])
            : null,
        unlockedThemes:
            List<String>.from(json['unlockedThemes'] ?? ['classicWood']),
        dailyStreak: json['dailyStreak'] ?? 0,
      );
}
