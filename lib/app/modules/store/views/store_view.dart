import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tictacinfini/app/core/theme/app_fonts.dart';
import 'package:tictacinfini/app/core/theme/theme_controller.dart';
import 'package:tictacinfini/app/core/utils/feedback_utils.dart';
import 'package:tictacinfini/app/data/models/tile_theme.dart';
import 'package:tictacinfini/app/modules/game/controllers/user_stats_controller.dart';
import 'package:sizer/sizer.dart';


class StoreView extends GetView<UserStatsController> {
  const StoreView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(() {
      final currentTheme = themeController.currentTileTheme;
      return Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            image: currentTheme.homeBackgroundImage != null
                ? DecorationImage(
                    image: AssetImage(currentTheme.homeBackgroundImage!),
                    fit: BoxFit.cover,
                  )
                : null,
            color: currentTheme.homeBackgroundImage == null ? currentTheme.backgroundColor : null,
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.8),
                  Colors.black.withOpacity(0.4),
                  Colors.black.withOpacity(0.8),
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  AppBar(
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                      onPressed: () {
                        FeedbackUtils.playTapSound();
                        Get.back();
                      },
                    ),
                    title: Text(
                      'THEME SHOP',
                      style: AppFonts.outfit(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        color: Colors.white,
                        fontSize: 18.sp,
                      ),
                    ),

                    centerTitle: true,
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    actions: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: Center(
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.6.h),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.amber.withOpacity(0.5)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (currentTheme.coinIconAsset != null)
                                  Image.asset(currentTheme.coinIconAsset!, width: 4.5.w, height: 4.5.w)
                                else
                                  Icon(Icons.monetization_on, color: Colors.amber, size: 4.5.w),
                                SizedBox(width: 1.5.w),
                                Text(
                                  '${controller.user.value.coins}',
                                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber, fontSize: 12.sp),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    ],
                  ),
                  Expanded(
                    child: GridView.builder(
                      padding: EdgeInsets.all(5.w),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 4.w,
                        crossAxisSpacing: 4.w,
                        childAspectRatio: 0.75,
                      ),

                      itemCount: ThemeType.values.length,
                      itemBuilder: (context, index) {
                        final type = ThemeType.values[index];
                        TileTheme themeData;
                        switch (type) {
                          case ThemeType.classicWood: themeData = TileTheme.wood(); break;
                          case ThemeType.neonOLED: themeData = TileTheme.neon(); break;
                          case ThemeType.sketchbook: themeData = TileTheme.sketchbook(); break;
                          case ThemeType.space: themeData = TileTheme.space(); break;
                          case ThemeType.retroArcade: themeData = TileTheme.retro(); break;
                          case ThemeType.stoneTemple: themeData = TileTheme.stone(); break;
                          case ThemeType.liquidJelly: themeData = TileTheme.jelly(); break;
                        }
                        
                        final isUnlocked = controller.isThemeUnlocked(type);
                        final isSelected = themeController.themeType.value == type;
                        final canAfford = controller.user.value.coins >= themeData.price;
                        
                        // Coming Soon Logic
                        final bool isComingSoon = type != ThemeType.classicWood && 
                                               type != ThemeType.neonOLED && 
                                               type != ThemeType.sketchbook;

                        return _buildThemeShopCard(type, themeData, isUnlocked, isSelected, canAfford, themeController, isComingSoon);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildThemeShopCard(
    ThemeType type, 
    TileTheme theme, 
    bool isUnlocked, 
    bool isSelected, 
    bool canAfford,
    ThemeController themeController,
    bool isComingSoon,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: theme.boardColor,
        image: theme.homeBackgroundImage != null || theme.backgroundImage != null
            ? DecorationImage(
                image: AssetImage(theme.homeBackgroundImage ?? theme.backgroundImage!),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.35), BlendMode.darken),
              )
            : null,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isSelected ? theme.accentColor : Colors.white10,
          width: 2,
        ),
        boxShadow: isSelected ? [BoxShadow(color: theme.accentColor.withOpacity(0.2), blurRadius: 10)] : [],
      ),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Preview Grid
                Padding(
                  padding: EdgeInsets.all(3.w),
                  child: GridView.count(
                    crossAxisCount: 3,
                    crossAxisSpacing: 1.w,
                    mainAxisSpacing: 1.w,
                    physics: const NeverScrollableScrollPhysics(),
                    children: List.generate(9, (index) {
                      if (index == 4 || index == 2) {
                        final piece = index == 4 ? 'X' : 'O';
                        final iconData = piece == 'X' ? theme.pieceXIcon : theme.pieceOIcon;
                        final color = piece == 'X' ? theme.textColorX : theme.textColorO;
                        
                        return iconData is String 
                            ? Padding(
                                padding: EdgeInsets.all(0.5.w),
                                child: Image.asset(iconData),
                              )
                            : Icon(iconData as IconData, color: color, size: 5.w);
                      }
                      return Container(decoration: BoxDecoration(color: theme.backgroundColor.withOpacity(0.3), borderRadius: BorderRadius.circular(4)));
                    }),
                  ),
                ),

                if (!isUnlocked)
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(isComingSoon ? 0.75 : 0.54),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Icon(
                      isComingSoon ? Icons.access_time_filled_rounded : Icons.lock_outline, 
                      color: Colors.white, 
                      size: 10.w
                    ),
                  ),

                if (isComingSoon)
                  Positioned(
                    top: 1.h,
                    right: -6.w,
                    child: Transform.rotate(
                      angle: 0.78, // 45 degrees
                      child: Container(
                        width: 25.w,
                        padding: EdgeInsets.symmetric(vertical: 0.5.h),
                        color: Colors.amber,
                        child: Text(
                          'SOON',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ),

              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(3.w),
            child: Column(
              children: [
                Text(
                  type.name.capitalizeFirst!.replaceAll('Theme', '').replaceAll('OLED', '').replaceAll('Arcade', '').replaceAll('Temple', '').replaceAll('Jelly', '').trim().toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    fontSize: 14.sp,
                    fontFamily: theme.fontFamily,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 1.h),

                if (!isUnlocked && !isComingSoon)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (theme.coinIconAsset != null)
                        Image.asset(theme.coinIconAsset!, width: 3.5.w, height: 3.5.w)
                      else
                        Icon(Icons.monetization_on, color: Colors.amber, size: 3.5.w),
                      SizedBox(width: 1.w),
                      Text(
                        '${theme.price}', 
                        style: TextStyle(
                          fontWeight: FontWeight.bold, 
                          color: Colors.amber,
                          fontSize: 9.sp,
                        ),
                      ),
                    ],
                  )

                else if (isComingSoon)
                  Text(
                    'DEVELOPING...',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                SizedBox(height: 1.5.h),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isComingSoon 
                        ? null 
                        : (isUnlocked 
                            ? (isSelected ? null : () {
                                FeedbackUtils.playTapSound();
                                themeController.setTheme(type);
                              })
                            : (canAfford ? () {
                                FeedbackUtils.playTapSound();
                                controller.purchaseTheme(type);
                              } : null)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isComingSoon 
                          ? Colors.grey.withOpacity(0.2) 
                          : (isUnlocked ? theme.accentColor : (canAfford ? Colors.white : Colors.grey)),
                      foregroundColor: Colors.black,
                      padding: EdgeInsets.symmetric(vertical: 0.8.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      isComingSoon
                          ? 'COMING SOON'
                          : (isUnlocked 
                             ? (isSelected ? 'EQUIPPED' : 'EQUIP') 
                             : (canAfford ? 'BUY NOW' : 'LOCKED')),
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold,color: Colors.white),
                    ),

                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
