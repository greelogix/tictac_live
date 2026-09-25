import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tictacinfini/app/core/theme/theme_controller.dart';
import 'package:tictacinfini/app/core/utils/feedback_utils.dart';
import 'package:tictacinfini/app/data/models/tile_theme.dart';
import 'package:tictacinfini/app/core/widgets/neon_flicker.dart';
import 'package:tictacinfini/app/modules/game/controllers/user_stats_controller.dart';
import 'package:tictacinfini/app/modules/home/views/widgets/daily_reward_popup.dart';
import 'package:tictacinfini/app/routes/app_routes.dart';
import 'package:sizer/sizer.dart';


import '../../../data/models/game_state.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with SingleTickerProviderStateMixin {
  late AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final userStats = Get.find<UserStatsController>();

    return Obx(() {
      final currentTheme = themeController.currentTileTheme;
      return Scaffold(
        backgroundColor: currentTheme.backgroundImage != null 
            ? Colors.transparent 
            : themeController.currentThemeData.scaffoldBackgroundColor,
        body: AnimatedSwitcher(
          duration: const Duration(seconds: 1),
          child: Stack(
            key: ValueKey(themeController.themeType.value),
            children: [
              if (currentTheme.homeBackgroundImage != null || currentTheme.backgroundImage != null)
                Positioned.fill(
                  child: Image.asset(
                    currentTheme.homeBackgroundImage ?? currentTheme.backgroundImage!,
                    fit: BoxFit.cover,
                  ),
                ),
              if (currentTheme.backgroundImage != null)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.2),
                  ),
                ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      currentTheme.backgroundImage != null
                          ? Colors.transparent
                          : themeController.currentThemeData.scaffoldBackgroundColor,
                      currentTheme.backgroundImage != null
                          ? Colors.black.withOpacity(0.1)
                          : themeController.currentThemeData.scaffoldBackgroundColor.withOpacity(0.8),
                      currentTheme.accentColor.withOpacity(0.1),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: constraints.maxHeight),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildHeader(context, userStats, themeController),
                              _buildHero(themeController),
                              _buildThemeGallery(themeController, userStats),
                              _buildHighLevelHubs(context, themeController),
                              Padding(
                                padding: EdgeInsets.only(bottom: 2.h),
                                child: _buildMainActions(context, userStats, themeController),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          mini: true,
          onPressed: () {
            FeedbackUtils.playTapSound();
            _showHowToPlay(context);
          },
          backgroundColor: currentTheme.accentColor,
          foregroundColor: Colors.black,
          shape: const CircleBorder(),
          child: Icon(Icons.question_mark_rounded, size: 16.sp,color: Colors.white,),
        ),
      );
    });
  }

  Widget _buildHeader(BuildContext context, UserStatsController userStats, ThemeController themeController) {
    final canClaim = userStats.canClaimReward();
    return Padding(
      padding: EdgeInsets.all(5.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Level badge with Progress Bar
          Row(
            children: [
              Icon(Icons.star, color: themeController.currentTileTheme.accentColor, size: 8.w),
              SizedBox(width: 2.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Level ${userStats.currentLevel}',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      fontFamily: themeController.currentTileTheme.fontFamily,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  // Progress Bar
                  Container(
                    width: 20.w,
                    height: 0.8.h,
                    decoration: BoxDecoration(
                      color: themeController.currentTileTheme.accentColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Stack(
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) {
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeOutCubic,
                              width: constraints.maxWidth * userStats.levelProgress,
                              height: constraints.maxHeight,
                              decoration: BoxDecoration(
                                color: themeController.currentTileTheme.accentColor,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: themeController.currentTileTheme.accentColor.withOpacity(0.5),
                                    blurRadius: 4,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          //           child: Stack(
          //             children: [
          //               LayoutBuilder(
          //                 builder: (context, constraints) {
          //                   return AnimatedContainer(
          //                     duration: const Duration(milliseconds: 500),
          //                     curve: Curves.easeOutCubic,
          //                     width: constraints.maxWidth * userStats.levelProgress,
          //                     height: constraints.maxHeight,
          //                     decoration: BoxDecoration(
          //                       color: themeController.currentTileTheme.accentColor,
          //                       borderRadius: BorderRadius.circular(10),
          //                       boxShadow: [
          //                         BoxShadow(
          //                           color: themeController.currentTileTheme.accentColor.withOpacity(0.5),
          //                           blurRadius: 4,
          //                           spreadRadius: 1,
          //                         ),
          //                       ],
          //                     ),
          //                   );
          //                 },
          //               ),
          //             ],
          //           ),
          //         ),
          //       ],
          //     ),
          //   ],
          // ),
          // Right side: Gift icon + Coin counter
          Row(
            children: [
              // Gift icon with red dot badge
              GestureDetector(
                onTap: () {
                  FeedbackUtils.playTapSound();
                  Get.dialog(
                    const DailyRewardPopup(),
                    barrierColor: Colors.black87,
                    barrierDismissible: false,
                    useSafeArea: false,
                  );
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.95, end: 1.05),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeInOut,
                      builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
                      child: themeController.currentTileTheme.rewardIconAsset != null
                          ? Image.asset(
                              themeController.currentTileTheme.rewardIconAsset!,
                              height: 9.w,
                              width: 9.w,
                              fit: BoxFit.contain,
                              color: canClaim ? null : Colors.white.withOpacity(0.3),
                              colorBlendMode: canClaim ? null : BlendMode.modulate,
                            )
                          : Icon(
                              Icons.card_giftcard_rounded,
                              color: canClaim
                                  ? themeController.currentTileTheme.accentColor
                                  : Colors.white38,
                              size: 8.w,
                            ),
                    ),
                    if (canClaim)
                      Positioned(
                        top: -0.5.h,
                        right: -0.5.w,
                        child: CircleAvatar(
                          radius: 1.w,
                          backgroundColor: Colors.redAccent,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: 3.w),
              // Coin counter
              Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                decoration: themeController.currentTileTheme.coinImageAsset != null
                    ? BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(themeController.currentTileTheme.coinImageAsset!),
                          fit: BoxFit.contain,
                        ),
                      )
                    : BoxDecoration(
                        color: themeController.currentThemeData.colorScheme.surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                child: Row(
                  children: [
                    if (themeController.currentTileTheme.coinIconAsset != null)
                      Image.asset(themeController.currentTileTheme.coinIconAsset!, width: 5.w, height: 5.w),
                    SizedBox(width: 2.w),
                    Text(
                      '${userStats.user.value.coins}',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 2.w),
              // Settings Icon
              IconButton(
                onPressed: () {
                  FeedbackUtils.playTapSound();
                  Get.toNamed(Routes.SETTINGS);
                },
                icon: Icon(
                  Icons.settings_rounded,
                  color: themeController.currentTileTheme.accentColor,
                  size: 7.w,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  Widget _buildHero(ThemeController themeController) {
    final theme = themeController.currentTileTheme;
    final isNeon = theme.soundPath.contains('neon');

    Widget titleContent = Column(
      children: [
        Text(
          'TIC-TAC',
          style: TextStyle(
            fontFamily: theme.fontFamily,
            fontSize: 28.sp,
            fontWeight: FontWeight.w300,
            letterSpacing: 2.w,
            color: themeController.currentThemeData.primaryColor,
          ),
        ),
        Text(
          'INFINITY',
          style: TextStyle(
            fontFamily: theme.fontFamily,
            fontSize: 28.sp,
            fontWeight: FontWeight.w300,
            letterSpacing: 3.w,
            color: themeController.currentThemeData.colorScheme.secondary,
          ),
        ),
      ],

    );

    if (isNeon) {
      titleContent = NeonFlicker(child: titleContent, repeat: true);
    }

    return AnimatedBuilder(
      animation: _floatController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatController.value * -20),
          child: child,
        );
      },
      child: titleContent,
    );
  }

  Widget _buildThemeGallery(ThemeController themeController, UserStatsController userStats) {
    // Only show unlocked themes in the Home gallery
    final unlockedTypes = ThemeType.values.where((t) {
      final isAvailable = t == ThemeType.classicWood || t == ThemeType.neonOLED || t == ThemeType.sketchbook;
      return isAvailable && userStats.isThemeUnlocked(t);
    }).toList();

    return Column(
      children: [
        Text('UNLOCKED ENVIRONMENTS', style: TextStyle( letterSpacing: 2, fontSize: 12.sp, color: themeController.currentThemeData.colorScheme.secondary)),
        SizedBox(height: 2.h),
        SizedBox(
          height: 15.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 5.w),

            itemCount: unlockedTypes.length,
            itemBuilder: (context, index) {
              final type = unlockedTypes[index];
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
              final isSelected = themeController.themeType.value == type;
              return _buildThemeCard(type.name, theme, isSelected, () {
                FeedbackUtils.playTapSound();
                themeController.setTheme(type);
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildThemeCard(String rawName, TileTheme theme, bool isSelected, VoidCallback onTap) {
    final label = rawName.capitalizeFirst!.replaceAll('Theme', '').replaceAll('OLED', '').replaceAll('Arcade', '').replaceAll('Temple', '').replaceAll('Jelly', '').trim();
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: EdgeInsets.only(right: 4.w),
        width: 25.w,
        decoration: BoxDecoration(
          color: theme.boardColor,
          image: theme.homeBackgroundImage != null || theme.backgroundImage != null
              ? DecorationImage(
                  image: AssetImage(theme.homeBackgroundImage ?? theme.backgroundImage!),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.2), BlendMode.darken),
                )
              : null,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? theme.accentColor : Colors.transparent,
            width: 3,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: theme.accentColor.withOpacity(0.3), blurRadius: 10, spreadRadius: 2)]
              : [],
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildCardPiece(theme, 'X'),
                const SizedBox(width: 4),
                _buildCardPiece(theme, 'O'),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12, 
                color: (theme.homeBackgroundImage != null || theme.backgroundImage != null) 
                    ? Colors.black 
                    : (isSelected ? theme.accentColor : Colors.grey), 
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardPiece(TileTheme theme, String piece) {
    final iconData = piece == 'X' ? theme.pieceXIcon : theme.pieceOIcon;
    final color = piece == 'X' ? theme.textColorX : theme.textColorO;
    final isNeon = theme.soundPath.contains('neon');

    Widget widget = iconData is String
        ? Image.asset(iconData, height: 6.w, width: 6.w)
        : Icon(iconData as IconData, color: color, size: 6.w);

    if (isNeon) {
      widget = NeonFlicker(child: widget, repeat: true);
    }

    return widget;
  }

  Widget _buildHighLevelHubs(BuildContext context, ThemeController themeController) {
    final theme = themeController.currentTileTheme;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: Row(
        children: [
          Expanded(
            child: _buildHubCard(
              'Theme Shop',
              Icons.shopping_bag_outlined,
              themeController.currentThemeData.colorScheme.secondary,
              () {
                FeedbackUtils.playTapSound();
                Get.toNamed(Routes.STORE);
              },
              imageAsset: theme.shopIconAsset,
            ),
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: _buildHubCard(
              'Leaderboard',
              Icons.leaderboard_rounded,
              Colors.amber,
              () {
                FeedbackUtils.playTapSound();
                // Get.toNamed(Routes.LEADERBOARD); // Navigation disabled for Coming Soon
              },
              imageAsset: theme.leaderboardIconAsset,
              isComingSoon: true,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildHubCard(String title, IconData icon, Color color, VoidCallback onTap, {String? imageAsset, bool isComingSoon = false}) {
    final isWood = imageAsset != null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        children: [
          InkWell(
            onTap: onTap,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 1.h),
              decoration: BoxDecoration(
                color: isWood ? Colors.transparent : color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(24),
                border: isWood ? null : Border.all(color: color.withOpacity(isComingSoon ? 0.2 : 0.5), width: 2),
              ),
              child: Opacity(
                opacity: isComingSoon ? 0.5 : 1.0,
                child: Column(
                  children: [
                    isWood
                        ? Image.asset(imageAsset, height: 12.w, width: 12.w)
                        : Icon(icon, color: color, size: 8.w),
                    SizedBox(height: 0.5.h),
                    Text(
                      title,
                      style: TextStyle(
                        color: isWood ? Colors.black : color,
                        fontWeight: FontWeight.bold,
                        fontSize: 15.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isComingSoon)
            Positioned(
              top: 1.h,
              right: -5.w,
              child: Transform.rotate(
                angle: 0.78, // 45 degrees
                child: Container(
                  width: 20.w,
                  color: Colors.amber,
                  padding: EdgeInsets.symmetric(vertical: 0.2.h),
                  child: Text(
                    'SOON',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 6.sp,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ),

        ],
      ),
    );
  }

  Widget _buildMainActions(BuildContext context, UserStatsController userStats, ThemeController themeController) {
    return Column(
      children: [
        _buildPlayButton(
          'LOCAL PvP',
          Icons.people_alt_rounded,
          themeController.currentThemeData.primaryColor,
          () {
            FeedbackUtils.playTapSound();
            Get.toNamed(Routes.GAME, arguments: GameMode.localPvP);
          },
        ),
        _buildPlayButton(
          'vs AI',
          Icons.smart_toy_rounded,
          themeController.currentTileTheme.accentColor,
          () {
            FeedbackUtils.playTapSound();
            _showDifficultyDialog(context);
          },
        ),
      ],
    );
  }

  Widget _buildPlayButton(String label, IconData icon, Color color, VoidCallback onTap) {
    final theme = Get.find<ThemeController>().currentTileTheme;
    final buttonImage = theme.buttonImageAsset;

    if (buttonImage != null) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 2.w),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: double.infinity,
            height: 9.h,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(buttonImage),
                fit: BoxFit.fitHeight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(icon, size: 8.w, color: Colors.white),
                SizedBox(width: 3.w),
                Padding(
                  padding: const EdgeInsets.only(top: 2), // Visual adjustment for baseline
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 17.sp,
                      letterSpacing: 2,
                      color: Colors.white,
                      fontFamily: theme.fontFamily,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: SizedBox(
        width: double.infinity,
        height: 8.h,
        child: ElevatedButton.icon(
          onPressed: onTap,
          icon: Icon(icon, size: 8.w),
          label: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 17.sp, 
                fontWeight: FontWeight.bold, 
                letterSpacing: 2,
                fontFamily: theme.fontFamily,
              ),
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 8,
            shadowColor: color.withOpacity(0.5),
          ),
        ),
      ),
    );
  }


  void _showHowToPlay(BuildContext context) {
    final theme = Get.find<ThemeController>().currentTileTheme;

    Get.dialog(
      Center(
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            width: 85.w,
            padding: EdgeInsets.all(5.w),
            decoration: BoxDecoration(
              color: Color.lerp(theme.backgroundColor, Colors.black, 0.5),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: theme.accentColor.withOpacity(0.3), width: 2),
              boxShadow: [
                BoxShadow(
                  color: theme.accentColor.withOpacity(0.2),
                  blurRadius: 20,
                  spreadRadius: 2,
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.help_outline_rounded, color: theme.accentColor, size: 10.w),
                SizedBox(height: 2.h),
                Text(
                  'HOW TO PLAY',
                  style: TextStyle(
                    fontFamily: theme.fontFamily,
                    fontSize: 20.sp,
                    letterSpacing: 4,
                    color: theme.accentColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3.h),
                _buildRuleItem('1. Standard Tic-Tac-Toe 3x3 grid.', theme),
                _buildRuleItem('2. Max 3 pieces per player on board.', theme),
                _buildRuleItem('3. 4th piece removes your oldest.', theme),
                _buildRuleItem('4. Oldest piece fades to warn you.', theme),
                _buildRuleItem('5. Hold floating "X" icon to EXIT.', theme),
                SizedBox(height: 4.h),
                SizedBox(
                  width: double.infinity,
                  height: 6.h,
                  child: ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.accentColor,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 4,
                    ),
                    child: Text(
                      'GOT IT',
                      style: TextStyle(
                        fontFamily: theme.fontFamily,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        color: Colors.white,
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

        ),
      ),
      barrierColor: Colors.black54,
    );
  }

  Widget _buildRuleItem(String text, TileTheme theme) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_outline_rounded, color: theme.accentColor, size: 5.w),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 16.sp,
                fontFamily: theme.fontFamily,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRuleItem2(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.greenAccent, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  void _showDifficultyDialog(BuildContext context) {
    final theme = Get.find<ThemeController>().currentTileTheme;
    
    showDialog(
      context: context,
      builder: (context) => Center(
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            width: 85.w,
            padding: EdgeInsets.all(5.w),
            decoration: BoxDecoration(
              color: Color.lerp(theme.backgroundColor, Colors.black, 0.4),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: theme.accentColor.withOpacity(0.3), width: 2),
              boxShadow: [
                BoxShadow(
                  color: theme.accentColor.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 5,
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'CHOOSE DIFFICULTY',
                  style: TextStyle(
                    fontFamily: theme.fontFamily,
                    fontSize: 18.sp,
                    letterSpacing: 4,
                    color: theme.accentColor,
                  ),
                ),
                SizedBox(height: 3.h),
                _buildDifficultyButton('EASY', AIDifficulty.easy, theme, Icons.sentiment_satisfied_alt_rounded),
                SizedBox(height: 1.5.h),
                _buildDifficultyButton('MEDIUM', AIDifficulty.medium, theme, Icons.sentiment_neutral_rounded),
                SizedBox(height: 1.5.h),
                _buildDifficultyButton('EXPERT', AIDifficulty.expert, theme, Icons.sentiment_very_dissatisfied_rounded),
              ],
            ),
          ),

        ),
      ),
    );
  }

  Widget _buildDifficultyButton(String label, AIDifficulty diff, TileTheme theme, IconData icon) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          FeedbackUtils.playTapSound();
          Get.back();
          Get.toNamed(Routes.GAME, arguments: {
            'mode': GameMode.vsAI,
            'difficulty': diff,
          });
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 5.w),
          decoration: BoxDecoration(
            color: theme.accentColor.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.accentColor.withOpacity(0.1)),
          ),
          child: Row(
            children: [
              Icon(icon, color: theme.accentColor, size: 6.w),
              SizedBox(width: 4.w),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: theme.fontFamily,
                  fontSize: 14.sp,
                  letterSpacing: 2,
                ),
              ),
              const Spacer(),
              Icon(Icons.chevron_right_rounded, color: Colors.white24, size: 5.w),
            ],
          ),
        ),

      ),
    );
  }
}
