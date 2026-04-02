import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tictacinfini/app/core/theme/theme_controller.dart';
import 'package:tictacinfini/app/core/utils/feedback_utils.dart';
import 'package:tictacinfini/app/data/models/tile_theme.dart';
import 'package:tictacinfini/app/modules/game/controllers/game_controller.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tictacinfini/app/modules/game/views/widgets/confetti_system.dart';
import 'package:sizer/sizer.dart';


class VictoryDashboardPopup extends StatefulWidget {
  final TileTheme theme;
  final String winner;
  final int coinReward;
  final int xpReward;

  const VictoryDashboardPopup({
    super.key,
    required this.theme,
    required this.winner,
    required this.coinReward,
    required this.xpReward,
  });

  @override
  State<VictoryDashboardPopup> createState() => _VictoryDashboardPopupState();
}

class _VictoryDashboardPopupState extends State<VictoryDashboardPopup> with TickerProviderStateMixin {
  late AnimationController _staggerController;
  late Animation<double> _cardScale;
  late Animation<double> _iconScale;
  late Animation<int> _coinRoll;
  late Animation<Offset> _buttonSlide;

  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500));

    _pulseController = AnimationController(
        vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);

    _cardScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _staggerController,
        curve: const Interval(0.0, 0.2, curve: Curves.easeOutBack), // 0-300ms
      ),
    );

    _iconScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _staggerController,
        curve: const Interval(0.2, 0.33, curve: Curves.elasticOut), // 300-500ms
      ),
    );

    _coinRoll = IntTween(begin: 0, end: widget.coinReward).animate(
      CurvedAnimation(
        parent: _staggerController,
        curve: const Interval(0.33, 1.0, curve: Curves.easeOut), // 500-1500ms
      ),
    );

    _buttonSlide = Tween<Offset>(begin: const Offset(0, 1.5), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _staggerController,
        curve: const Interval(0.65, 1.0, curve: Curves.elasticOut), // 1000ms-1500ms
      ),
    );

    _staggerController.forward();
  }

  @override
  void dispose() {
    _staggerController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _playAgain() {
    FeedbackUtils.playTapSound();
    Navigator.of(context).pop();
    Get.find<GameController>().resetGame();
  }

  void _mainMenu() {
    FeedbackUtils.playTapSound();
    Navigator.of(context).pop();
    Get.find<GameController>().exitToMenu();
  }

  Widget _buildPiece(dynamic pieceData, Color color) {
    if (pieceData is IconData) {
      return Icon(pieceData, size: 20.w, color: color);
    } else if (pieceData is String) {
      return Image.asset(pieceData, width: 20.w, height: 20.w, color: widget.theme.vanishingType == VanishingType.desaturate ? color : null);
    }
    return const SizedBox.shrink();
  }


  TextStyle? _getThemeTextStyle(double fontSize, FontWeight weight, Color color) {
    TextStyle style = TextStyle(fontSize: fontSize.sp, fontWeight: weight, color: color, fontFamily: widget.theme.fontFamily);
    if (widget.theme.fontFamily == null) {
      style = GoogleFonts.inter(fontSize: fontSize.sp, fontWeight: weight, color: color);
    }
    return style;
  }


  @override
  Widget build(BuildContext context) {
    final isTie = widget.winner == 'Tie' || widget.winner.isEmpty;
    final titleText = isTie ? 'TIE GAME' : 'VICTORY';
    final winnerColor = widget.winner == 'X' ? widget.theme.textColorX : widget.theme.textColorO;
    final winnerPiece = widget.winner == 'X' ? widget.theme.pieceXIcon : widget.theme.pieceOIcon;

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          // 1. Bottom layer is BackdropFilter
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(color: Colors.black.withOpacity(0.5)),
            ),
          ),
  
          // 2. Confetti layer — flies BEHIND the card for 3D depth effect
          if (!isTie && widget.theme.confettiSpriteSheet != null)
            Positioned.fill(
              child: IgnorePointer(
                child: ConfettiWidget(
                  spriteSheetPath: widget.theme.confettiSpriteSheet!,
                ),
              ),
            ),
  
          // Modal content
          Center(
            child: AnimatedBuilder(
              animation: _staggerController,
              builder: (context, child) {
                return Transform.scale(
                  scale: _cardScale.value,
                  child: Container(
                    width: 80.w,
                    height: 55.h,
                    padding: EdgeInsets.all(5.w),
                    decoration: BoxDecoration(

                      color: widget.theme.backgroundColor == Colors.transparent 
                            ? Colors.grey.shade900 
                            : widget.theme.backgroundColor,
                      borderRadius: widget.theme.borderRadius.resolve(Directionality.of(context)) == BorderRadius.zero 
                            ? BorderRadius.circular(20) 
                            : widget.theme.borderRadius,
                      border: widget.theme.border ?? Border.all(color: widget.theme.accentColor.withOpacity(0.5), width: 2),
                      boxShadow: widget.theme.boxShadow ?? [
                        BoxShadow(color: widget.theme.accentColor.withOpacity(0.3), blurRadius: 20, spreadRadius: 5)
                      ],
                      image: widget.theme.homeBackgroundImage != null
                          ? DecorationImage(
                              image: AssetImage(widget.theme.homeBackgroundImage!),
                              fit: BoxFit.cover,
                              //colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.7), BlendMode.darken)
                            ) 
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Header
                        Text(
                          titleText,
                          style: _getThemeTextStyle(28, FontWeight.bold, widget.theme.accentColor),
                        ),

                        
                        // Winner Info
                        if (!isTie)
                          Transform.scale(
                            scale: _iconScale.value,
                            child: AnimatedBuilder(
                              animation: _pulseController,
                              builder: (context, child) {
                                return Container(
                                  padding: EdgeInsets.all(4.w),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,

                                    boxShadow: [
                                      BoxShadow(
                                        color: winnerColor.withOpacity(0.2 + (_pulseController.value * 0.3)),
                                        blurRadius: 15 + (_pulseController.value * 15),
                                        spreadRadius: 5 + (_pulseController.value * 5),
                                      )
                                    ],
                                  ),
                                  child: _buildPiece(winnerPiece, winnerColor),
                                );
                              },
                            ),
                          ),
                        
                        // Reward Section
                        if (widget.coinReward > 0 || widget.coinReward < 0 || widget.xpReward > 0) ...[
                          SizedBox(height: 1.h),
                          Column(
                            children: [

                              if (widget.coinReward != 0)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Coins: ',
                                      style: _getThemeTextStyle(18, FontWeight.w500, widget.theme.textColorX),
                                    ),

                                    Text(
                                      widget.coinReward > 0 ? '+${_coinRoll.value}' : '${_coinRoll.value}',
                                      style: _getThemeTextStyle(22, FontWeight.bold, widget.coinReward > 0 ? Colors.greenAccent : Colors.redAccent),
                                    ),
                                    SizedBox(width: 2.w),

                                    // Simulated animated Coin
                                    AnimatedBuilder(
                                      animation: _pulseController,
                                      builder: (context, child) {
                                        return Transform.rotate(
                                          angle: _pulseController.value * 0.2,
                                          child: child,
                                        );
                                      },
                                      child: widget.theme.coinIconAsset != null 
                                          ? Image.asset(widget.theme.coinIconAsset!, width: 6.w, height: 6.w)
                                          : Icon(Icons.monetization_on, color: Colors.amber, size: 7.w),
                                    ),

                                  ],
                                ),
                               if (widget.xpReward > 0) ...[
                                SizedBox(height: 1.h),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,

                                  children: [
                                    Text(
                                      'XP: ',
                                      style: _getThemeTextStyle(18, FontWeight.w500, widget.theme.textColorX),
                                    ),

                                    Text(
                                      ' +${widget.xpReward}',
                                      style: _getThemeTextStyle(22, FontWeight.bold, widget.theme.accentColor),
                                    ),
                                  ],
                                ),

                              ],
                            ],
                          ),
                        ],
                        if (widget.coinReward == 0 && widget.xpReward == 0) ...[
                          Text('Friendly Match', style: _getThemeTextStyle(16, FontWeight.normal, Colors.white54)),
                        ],

  
                        const Spacer(),
  
                        // Navigation Buttons
                        SlideTransition(
                          position: _buttonSlide,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Primary Bounce Button
                              TweenAnimationBuilder<double>(
                                tween: Tween<double>(begin: 0.8, end: 1.0),
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.elasticOut,
                                builder: (context, scale, child) {
                                  return Transform.scale(
                                    scale: scale,
                                    child: child,
                                  );
                                },
                                child: ElevatedButton(
                                  onPressed: _playAgain,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: widget.theme.accentColor,
                                    foregroundColor: widget.theme.backgroundColor == Colors.transparent ? Colors.white : Colors.black,
                                    minimumSize: Size(double.infinity, 6.h),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    elevation: 5,
                                  ),
                                  child: Text('PLAY AGAIN', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w300, letterSpacing: 1.2,color: widget.theme.textColorO)),
                                ),
                              ),
                              SizedBox(height: 1.5.h),

                              // Secondary Button
                              OutlinedButton(
                                onPressed: _mainMenu,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  minimumSize: Size(double.infinity, 5.5.h),
                                  side: const BorderSide(color: Colors.white38),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: Text('MAIN MENU', style: TextStyle(fontSize: 18.sp)),
                              ),

                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
