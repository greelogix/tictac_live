import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tictacinfini/app/core/theme/app_fonts.dart';
import 'package:tictacinfini/app/core/theme/theme_controller.dart';
import 'package:tictacinfini/app/core/utils/feedback_utils.dart';
import 'package:tictacinfini/app/data/models/tile_theme.dart';
import 'package:tictacinfini/app/modules/game/controllers/user_stats_controller.dart';
import 'package:tictacinfini/app/modules/game/views/widgets/confetti_system.dart';
import 'package:sizer/sizer.dart';


const _rewards = [50, 100, 150, 200, 300, 500, 1000];

class DailyRewardPopup extends StatefulWidget {
  const DailyRewardPopup({super.key});

  @override
  State<DailyRewardPopup> createState() => _DailyRewardPopupState();
}

class _DailyRewardPopupState extends State<DailyRewardPopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _cardController;
  late Animation<double> _cardScale;

  bool _claimed = false;
  bool _showConfetti = false;

  @override
  void initState() {
    super.initState();
    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _cardScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _cardController, curve: Curves.easeOutBack),
    );
    _cardController.forward();
  }

  @override
  void dispose() {
    _cardController.dispose();
    super.dispose();
  }

  void _onClaim() {
    FeedbackUtils.playTapSound();
    final stats = Get.find<UserStatsController>();
    stats.claimDailyReward();
    setState(() {
      _claimed = true;
      _showConfetti = true;
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final stats = Get.find<UserStatsController>();
    final theme = themeController.currentTileTheme;

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          // Backdrop blur
          // Positioned.fill(
          //   child: BackdropFilter(
          //     filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          //     child: Container(color: Colors.black.withOpacity(0.6)),
          //   ),
          // ),

          // Confetti burst on claim
          if (_showConfetti && theme.confettiSpriteSheet != null)
            Positioned.fill(
              child: IgnorePointer(
                child: ConfettiWidget(spriteSheetPath: theme.confettiSpriteSheet!),
              ),
            ),

          // Card
          Center(
            child: AnimatedBuilder(
              animation: _cardScale,
              builder: (_, child) => Transform.scale(scale: _cardScale.value, child: child),
              child: Container(
                width: 85.w,
                padding: EdgeInsets.fromLTRB(5.w, 3.h, 5.w, 2.h),
                decoration: _cardDecoration(theme),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHeader(theme),
                    SizedBox(height: 2.h),
                    _buildGrid(theme, stats),
                    SizedBox(height: 2.5.h),
                    _buildClaimButton(theme, stats),
                    SizedBox(height: 1.h),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        'Come Back Tomorrow',
                        style: TextStyle(color: theme.textColorO, fontSize: 15.sp, fontFamily: theme.fontFamily),
                      ),
                    ),
                  ],
                ),
              ),

            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration(TileTheme theme) {
    return BoxDecoration(
      color: theme.backgroundColor == Colors.transparent
          ? Colors.grey.shade900
          : theme.backgroundColor,
      borderRadius: theme.borderRadius,
      border: theme.border ?? Border.all(color: theme.accentColor.withOpacity(0.6), width: 2),
      boxShadow: theme.boxShadow ??
          [BoxShadow(color: theme.accentColor.withOpacity(0.35), blurRadius: 30, spreadRadius: 5)],
      image: theme.homeBackgroundImage != null
          ? DecorationImage(
              image: AssetImage(theme.homeBackgroundImage!),
              fit: BoxFit.cover,
             // colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.72), BlendMode.darken),
            )
          : null,
    );
  }

  Widget _buildHeader(TileTheme theme) {
    return Column(
      children: [
        theme.rewardIconAsset != null
            ? Image.asset(theme.rewardIconAsset!, height: 15.w, width: 15.w, fit: BoxFit.contain)
            : Icon(Icons.card_giftcard_rounded, color: theme.accentColor, size: 9.w),
        SizedBox(height: 1.h),
        Text(
          'DAILY REWARDS',
          style: TextStyle(
            fontFamily: theme.fontFamily,
            fontSize: 20.sp,
            color: theme.accentColor,
            letterSpacing: 3,
          ),
        ),
        SizedBox(height: 0.5.h),
        Text(
          '7-Day Journey',
          style: AppFonts.outfit(fontSize: 14.sp, color: Colors.white54),
        ),
      ],
    );

  }

  Widget _buildGrid(TileTheme theme, UserStatsController stats) {
    final currentStreak = stats.user.value.dailyStreak; // 0-based: how many claimed
    final claimable = stats.canClaimReward();

    return Column(
      children: [
        // Row 1: Days 1-4
        Row(
          children: List.generate(4, (i) => Expanded(
            child: Padding(
              padding: EdgeInsets.all(1.w),
              child: _buildDayTile(i, currentStreak, claimable, theme),
            ),
          )),
        ),
        SizedBox(height: 0.5.h),

        // Row 2: Days 5, 6, and Day 7 (mega — 2x width)
        Row(
          children: [
            Expanded(child: Padding(padding: EdgeInsets.all(1.w), child: _buildDayTile(4, currentStreak, claimable, theme))),
            Expanded(child: Padding(padding: EdgeInsets.all(1.w), child: _buildDayTile(5, currentStreak, claimable, theme))),
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(1.w),
                child: _buildDayTile(6, currentStreak, claimable, theme, isMega: true),
              ),
            ),
          ],
        ),

      ],
    );
  }

  Widget _buildDayTile(int dayIndex, int streak, bool claimable, TileTheme theme, {bool isMega = false}) {
    final isClaimed = dayIndex < streak;
    final isAvailable = dayIndex == streak && claimable;
    final isLocked = !isClaimed && !isAvailable;

    Color tileColor;
    if (isClaimed) tileColor = Colors.grey.withOpacity(0.3);
    else if (isAvailable) tileColor = theme.accentColor.withOpacity(0.2);
    else tileColor = Colors.black26;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: isMega ? 10.h : 8.5.h,

      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: theme.borderRadius,
        border: Border.all(
          color: isClaimed
              ? Colors.green.withOpacity(0.5)
              : isAvailable
                  ? theme.accentColor
                  : Colors.white12,
          width: isAvailable ? 2 : 1,
        ),
        boxShadow: isAvailable
            ? [BoxShadow(color: theme.accentColor.withOpacity(0.4), blurRadius: 12, spreadRadius: 2)]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isClaimed)
            Icon(Icons.check_circle, color: Colors.greenAccent, size: 5.w)
          else if (isLocked)
            Icon(Icons.lock, color: Colors.white24, size: 4.w)
          else if (isMega)
            Icon(Icons.auto_awesome, color: Colors.amber, size: 7.w)
          else
            Icon(Icons.monetization_on, color: theme.accentColor, size: isMega ? 6.w : 4.5.w),
          SizedBox(height: 0.5.h),

          Text(
            isMega ? '×${_rewards[dayIndex]}' : '+${_rewards[dayIndex]}',
            style: TextStyle(
              fontFamily: theme.fontFamily,
              color: isClaimed ? Colors.white38 : isAvailable ? theme.accentColor : theme.accentColor,
              fontSize: isMega ? 16.sp : 14.sp,
              fontWeight: isMega ? FontWeight.w300 : FontWeight.normal,
            ),
          ),
          Text(
            'Day ${dayIndex + 1}',
            style: TextStyle(fontSize: 12.sp, color: isClaimed ? Colors.white38 : isAvailable ? theme.textColorO : theme.textColorO, fontFamily: theme.fontFamily),
          ),
        ],
      ),
    );

  }

  Widget _buildClaimButton(TileTheme theme, UserStatsController stats) {
    final claimable = stats.canClaimReward() && !_claimed;
    return SizedBox(
      width: double.infinity,
      height: 6.h,
      child: ElevatedButton.icon(
        onPressed: claimable ? _onClaim : null,
        icon: Icon(
          _claimed ? Icons.check_circle : Icons.redeem_rounded,
          size: 5.w,
        ),
        label: Text(
          _claimed
              ? 'Claimed! +${_rewards[(stats.user.value.dailyStreak).clamp(0, 6)]} Coins'
              : 'CLAIM COINS',
          style: TextStyle(
            fontFamily: theme.fontFamily,
            fontWeight: FontWeight.bold,
            fontSize: 16.sp,
            letterSpacing: 0.5,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: claimable ? theme.accentColor : Colors.grey.shade700,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: claimable ? 6 : 0,
        ),
      ),
    );

  }
}

/// Proxy widget used from UserStatsController to avoid circular import.
/// The actual popup is DailyRewardPopup.
class _DailyRewardDialogProxy extends StatelessWidget {
  const _DailyRewardDialogProxy();
  @override
  Widget build(BuildContext context) => const DailyRewardPopup();
}
