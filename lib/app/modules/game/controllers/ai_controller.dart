import 'dart:math';
import 'package:tictacinfini/app/data/models/game_state.dart';

class AiController {
  static const List<List<int>> _winPatterns = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
    [0, 3, 6], [1, 4, 7], [2, 5, 8], // Cols
    [0, 4, 8], [2, 4, 6]             // Diagonals
  ];

  /// Returns the index (0-8) for the AI's next move.
  static int getBestMove({
    required List<int> aiPositions,
    required List<int> playerPositions,
    required AIDifficulty difficulty,
  }) {
    final availableMoves = _getAvailableMoves(aiPositions, playerPositions);
    if (availableMoves.isEmpty) return -1;

    switch (difficulty) {
      case AIDifficulty.easy:
        // 70% random, 30% basic win/block
        if (Random().nextDouble() > 0.3) {
          return availableMoves[Random().nextInt(availableMoves.length)];
        }
        return _getBasicMove(aiPositions, playerPositions) ?? 
               availableMoves[Random().nextInt(availableMoves.length)];

      case AIDifficulty.medium:
        // Win > Block > Center > Corners > Random
        final winMove = _findWinningMove(aiPositions, playerPositions);
        if (winMove != null) return winMove;

        final blockMove = _findWinningMove(playerPositions, aiPositions);
        if (blockMove != null) return blockMove;

        return _getPositionalMove(aiPositions, playerPositions);

      case AIDifficulty.expert:
        // Full Minimax depth with Infinity logic
        return _getMinimaxMove(aiPositions, playerPositions);
    }
  }

  static List<int> _getAvailableMoves(List<int> p1, List<int> p2) {
    final occupied = {...p1, ...p2};
    return List.generate(9, (i) => i).where((i) => !occupied.contains(i)).toList();
  }

  static int? _findWinningMove(List<int> current, List<int> opponent) {
    final available = _getAvailableMoves(current, opponent);
    for (final move in available) {
      final nextPositions = [...current, move];
      if (nextPositions.length > 3) nextPositions.removeAt(0);
      if (_isWinner(nextPositions)) return move;
    }
    return null;
  }

  static bool _isWinner(List<int> positions) {
    if (positions.length < 3) return false;
    final posSet = positions.toSet();
    for (final pattern in _winPatterns) {
      if (pattern.every((pos) => posSet.contains(pos))) return true;
    }
    return false;
  }

  static int? _getBasicMove(List<int> current, List<int> opponent) {
    return _findWinningMove(current, opponent) ?? _findWinningMove(opponent, current);
  }

  static int _getPositionalMove(List<int> current, List<int> opponent) {
    final available = _getAvailableMoves(current, opponent);
    
    // 1. Center
    if (available.contains(4)) return 4;

    // 2. Corners
    final corners = [0, 2, 6, 8].where((c) => available.contains(c)).toList();
    if (corners.isNotEmpty) return corners[Random().nextInt(corners.length)];

    // 3. Sides
    return available[Random().nextInt(available.length)];
  }

  // --- Expert: Minimax Logic ---

  static int _getMinimaxMove(List<int> aiPositions, List<int> playerPositions) {
    int bestScore = -1000;
    int move = -1;

    final availableMoves = _getAvailableMoves(aiPositions, playerPositions);
    
    // Heuristic Shuffling/Ordering to improve alpha-beta (though not strictly needed for 3x3)
    availableMoves.shuffle();

    for (final m in availableMoves) {
      final nextAI = [...aiPositions, m];
      if (nextAI.length > 3) nextAI.removeAt(0);
      
      final score = _minimax(nextAI, playerPositions, 0, false, -1000, 1000);
      if (score > bestScore) {
        bestScore = score;
        move = m;
      }
    }
    return move;
  }

  static int _minimax(List<int> aiPos, List<int> playerPos, int depth, bool isMax, int alpha, int beta) {
    // Terminal states
    if (_isWinner(aiPos)) return 10 - depth;
    if (_isWinner(playerPos)) return depth - 10;
    
    // Tic-Tac-Infinity practically never draws, but we limit depth 
    // to prevent infinite loops in theoretical ties or long cycles.
    if (depth >= 6) return 0; 

    final available = _getAvailableMoves(aiPos, playerPos);
    if (available.isEmpty) return 0;

    if (isMax) {
      int score = -1000;
      for (final move in available) {
        final nextAI = [...aiPos, move];
        if (nextAI.length > 3) nextAI.removeAt(0);
        
        score = max(score, _minimax(nextAI, playerPos, depth + 1, false, alpha, beta));
        alpha = max(alpha, score);
        if (beta <= alpha) break;
      }
      return score;
    } else {
      int score = 1000;
      for (final move in available) {
        final nextPlayer = [...playerPos, move];
        if (nextPlayer.length > 3) nextPlayer.removeAt(0);
        
        score = min(score, _minimax(aiPos, nextPlayer, depth + 1, true, alpha, beta));
        beta = min(beta, score);
        if (beta <= alpha) break;
      }
      return score;
    }
  }
}
