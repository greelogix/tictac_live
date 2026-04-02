import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tictacinfini/app/core/theme/theme_controller.dart';
import 'package:tictacinfini/app/core/utils/feedback_utils.dart';
import 'package:tictacinfini/app/modules/game/controllers/user_stats_controller.dart';
import 'package:flutter/material.dart';

class LeaderboardView extends GetView<UserStatsController> {
  const LeaderboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final theme = themeController.currentTileTheme;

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
                      'LOCAL HIGH SCORES',
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        color: currentTheme.accentColor,
                      ),
                    ),
                    centerTitle: true,
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                  ),
                  Expanded(
                    child: Obx(() => ListView.builder(
                          padding: const EdgeInsets.all(20),
                          itemCount: controller.highScores.length,
                          itemBuilder: (context, index) {
                            final streak = controller.highScores[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.4),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: currentTheme.accentColor.withOpacity(0.3),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: currentTheme.accentColor.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                leading: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: currentTheme.accentColor.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '#${index + 1}',
                                    style: TextStyle(
                                      color: currentTheme.accentColor,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 18,
                                      fontFamily: currentTheme.fontFamily,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  'WIN STREAK',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 10,
                                    letterSpacing: 1.5,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: currentTheme.fontFamily,
                                  ),
                                ),
                                subtitle: Text(
                                  '$streak GAMES',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    fontFamily: currentTheme.fontFamily,
                                  ),
                                ),
                                trailing: Icon(
                                  Icons.emoji_events_rounded,
                                  color: index == 0 ? Colors.amber : (index == 1 ? Colors.grey : Colors.brown),
                                  size: 32,
                                ),
                              ),
                            );
                          },
                        )),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
