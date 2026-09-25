import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:tictacinfini/app/data/models/game_state.dart';
import 'package:tictacinfini/app/data/models/tile_theme.dart';
import 'package:tictacinfini/app/core/theme/theme_controller.dart';
import 'package:tictacinfini/app/core/utils/feedback_utils.dart';
import '../controllers/game_controller.dart';
import 'widgets/game_tile.dart';
import 'package:sizer/sizer.dart';


class GameView extends StatefulWidget {
  const GameView({super.key});

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView> with TickerProviderStateMixin {
  late AnimationController _exitController;
  late AnimationController _snapController;
  late AnimationController _winLineController;
  
  // Position of the draggable button
  Offset _buttonOffset = const Offset(20, 100);

  @override
  void initState() {
    super.initState();
    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _winLineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _exitController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        HapticFeedback.heavyImpact();
        Get.find<GameController>().exitToMenu();
      }
    });

    // Animate winning line when detected
    final controller = Get.find<GameController>();
    ever(controller.winningPattern, (pattern) {
      if (pattern.isNotEmpty) {
        _winLineController.forward(from: 0);
      } else {
        _winLineController.reset();
      }
    });
  }

  @override
  void dispose() {
    _exitController.dispose();
    _snapController.dispose();
    _winLineController.dispose();
    super.dispose();
  }

  void _snapToSide(Size screenSize) {
    final centerX = screenSize.width / 2;
    final targetX = _buttonOffset.dx < centerX ? 20.0 : screenSize.width - 80.0;
    
    final animation = Tween<Offset>(
      begin: _buttonOffset,
      end: Offset(targetX, _buttonOffset.dy),
    ).animate(CurvedAnimation(parent: _snapController, curve: Curves.easeOut));

    animation.addListener(() {
      setState(() {
        _buttonOffset = animation.value;
      });
    });

    _snapController.reset();
    _snapController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GameController>();
    final themeController = Get.find<ThemeController>();
    final userStats = controller.userStats;
    final screenSize = MediaQuery.of(context).size;

    return Obx(() {
      final currentTheme = themeController.currentTileTheme;
      return Scaffold(
        extendBodyBehindAppBar: currentTheme.backgroundImage != null,
        backgroundColor: currentTheme.backgroundImage != null 
            ? Colors.transparent 
            : themeController.currentThemeData.scaffoldBackgroundColor,
        appBar: AppBar(
          toolbarHeight: 8.h,
          title: Text(
            'TIC-TAC-INFINITY',
            style: TextStyle(
              color: currentTheme.accentColor, 
              fontWeight: FontWeight.w900,
              fontSize: 18.sp,
              letterSpacing: 2,
              fontFamily: currentTheme.fontFamily,
            ),
          ),

          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: Container(),
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(0.5.h),
            child: LinearProgressIndicator(

              value: controller.timerProgress.value,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                controller.timerProgress.value < 0.3 ? Colors.redAccent : currentTheme.accentColor,
              ),
              minHeight: 4,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () {
                FeedbackUtils.playTapSound();
                themeController.toggleTheme();
              },
              icon: Icon(
                Icons.palette_outlined,
                color: currentTheme.accentColor,
              ),
            ),
            IconButton(
              onPressed: () {
                FeedbackUtils.playTapSound();
                controller.resetGame();
              },
              icon: Icon(Icons.refresh, color: currentTheme.accentColor),
            ),
          ],
        ),
        body: Stack(
          children: [
            if (currentTheme.backgroundImage != null)
              Positioned.fill(
                child: Image.asset(
                  currentTheme.backgroundImage!,
                  fit: BoxFit.cover,
                ),
              ),
            if (currentTheme.backgroundImage != null)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.2),
                ),
              ),
            Column(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  color: themeController.currentThemeData.colorScheme.surface.withOpacity(0.3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.account_balance_wallet_outlined, color: Colors.amber, size: 5.w),
                          SizedBox(width: 1.w),
                          Text('Bank: ${userStats.user.value.coins}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.sp)),
                        ],
                      ),
                      Row(
                        children: [
                          Icon(Icons.local_fire_department, color: currentTheme.accentColor, size: 5.w),
                          SizedBox(width: 1.w),
                          Text('Streak: ${userStats.user.value.winStreak}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.sp)),
                        ],
                      ),
                    ],
                  ),
                ),

                const Spacer(),
                Text(
                  controller.gameState.value == GameState.winner
                      ? 'Winner: ${controller.winner.value}'
                      : '${controller.isXTurn.value ? "X" : "O"}\'s Turn',
                  style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 22.sp,
                        color: controller.gameState.value == GameState.winner
                            ? (controller.winner.value == 'X' ? currentTheme.textColorX : currentTheme.textColorO)
                            : (controller.isXTurn.value ? currentTheme.textColorX : currentTheme.textColorO),
                      ),
                ),
                SizedBox(height: 4.h),

                AspectRatio(
                  aspectRatio: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Stack(
                      children: [
                        GridView.builder(
                          padding: EdgeInsets.zero,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 3.w,
                            mainAxisSpacing: 3.w,
                          ),

                          itemCount: 9,
                          itemBuilder: (context, index) {
                            final content = controller.board[index];
                            final isOldest = controller.isOldestForPlayer(index, content);
                            final isGameOver = controller.gameState.value != GameState.playing;

                            return GameTile(
                              content: content,
                              isOldest: isOldest,
                              isGameOver: isGameOver,
                              onTap: () {
                                if (controller.gameMode.value == GameMode.vsAI && !controller.isXTurn.value) {
                                  return;
                                }
                                controller.makeMove(index);
                              },
                              theme: currentTheme,
                            );
                          },
                        ),
                        if (controller.gameState.value == GameState.winner && controller.winningPattern.isNotEmpty)
                          IgnorePointer(
                            child: AnimatedBuilder(
                              animation: _winLineController,
                              builder: (context, child) {
                                return CustomPaint(
                                  size: Size.infinite,
                                  painter: WinningLinePainter(
                                    controller.winningPattern,
                                    controller.winner.value == 'X' ? currentTheme.textColorX : currentTheme.textColorO,
                                    _winLineController.value,
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),

            // Draggable Snapping Exit Button
            Positioned(
              left: _buttonOffset.dx,
              top: _buttonOffset.dy,
              child: Draggable(
                feedback: _buildExitButton(true, currentTheme),
                childWhenDragging: Container(),
                onDragUpdate: (details) {
                  setState(() {
                    _buttonOffset = details.localPosition;
                  });
                },
                onDragEnd: (details) {
                  _snapToSide(screenSize);
                },
                child: _buildExitButton(false, currentTheme),
      )
            )
      ],
        ),
      );
    });
  }

  Widget _buildExitButton(bool isDragging, TileTheme theme) {
    return GestureDetector(
      onLongPressStart: (_) => _exitController.forward(),
      onLongPressEnd: (_) => _exitController.reverse(),
      child: AnimatedBuilder(
        animation: _exitController,
        builder: (context, child) {
          final scale = 1.0 + (_exitController.value * 0.15);
          return Transform.scale(
            scale: scale,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 15.w,
                  height: 15.w,
                  child: CircularProgressIndicator(
                    value: _exitController.value,
                    strokeWidth: 1.2.w,
                    color: theme.accentColor,
                    backgroundColor: Colors.white10,
                  ),
                ),
                Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.accentColor.withOpacity(0.4 + (_exitController.value * 0.6)),
                      width: 2,
                    ),

                    boxShadow: [
                      if (_exitController.value > 0)
                        BoxShadow(
                          color: theme.accentColor.withOpacity(_exitController.value * 0.5),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                    ],
                  ),
                  child: const Icon(Icons.home_rounded, color: Colors.white, size: 28),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class WinningLinePainter extends CustomPainter {
  final List<int> pattern;
  final Color color;
  final double progress;

  WinningLinePainter(this.pattern, this.color, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (pattern.length < 3) return;

    final paint = Paint()
      ..color = color.withOpacity(0.8)
      ..strokeWidth = 2.5.w
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;


    final double cellSize = (size.width - 24) / 3;
    
    Offset getOffset(int index) {
      final row = index ~/ 3;
      final col = index % 3;
      return Offset(
        col * (cellSize + 12) + cellSize / 2,
        row * (cellSize + 12) + cellSize / 2,
      );
    }

    final start = getOffset(pattern[0]);
    final end = getOffset(pattern[2]);
    final currentEnd = Offset.lerp(start, end, progress)!;

    canvas.drawLine(start, currentEnd, paint);
  }

  @override
  bool shouldRepaint(covariant WinningLinePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.pattern != pattern;
  }
}
