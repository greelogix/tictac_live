import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tictacinfini/app/data/models/tile_theme.dart';
import 'package:tictacinfini/app/modules/game/controllers/game_controller.dart';

class WinnerCardPopup extends StatefulWidget {
  final TileTheme theme;

  const WinnerCardPopup({super.key, required this.theme});

  @override
  State<WinnerCardPopup> createState() => _WinnerCardPopupState();
}

class _WinnerCardPopupState extends State<WinnerCardPopup> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  bool _isExiting = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 10.0, end: 30.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _handleTap() {
    setState(() {
      _isExiting = true;
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        Navigator.of(context).pop();
        Get.find<GameController>().resetGame();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.theme.winnerCardImage == null) return const SizedBox.shrink();

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: _isExiting ? 0.0 : 1.0,
      child: Dialog(
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 800),
          curve: Curves.bounceOut,
          builder: (context, value, child) {
            return Transform.scale(
              scale: value,
              child: Opacity(
                opacity: value.clamp(0.0, 1.0),
                child: child,
              ),
            );
          },
          child: Material(
            type: MaterialType.transparency,
            child: AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.amberAccent.withOpacity(0.3),
                        spreadRadius: _pulseAnimation.value / 2,
                        blurRadius: _pulseAnimation.value,
                      ),
                      BoxShadow(
                        color: Colors.blueAccent.withOpacity(0.3),
                        spreadRadius: _pulseAnimation.value / 3,
                        blurRadius: _pulseAnimation.value * 1.5,
                      ),
                    ],
                  ),
                  child: child,
                );
              },
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image.asset(
                    widget.theme.winnerCardImage!,
                    fit: BoxFit.contain,
                  ),
                  Positioned.fill(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _handleTap,
                        highlightColor: Colors.transparent,
                        splashColor: Colors.white24,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
