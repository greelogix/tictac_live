import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tictacinfini/app/modules/game/controllers/user_stats_controller.dart';
import 'package:tictacinfini/app/modules/home/views/widgets/daily_reward_popup.dart';

import '../../../core/utils/background_music_controller.dart';

class HomeController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    
    // Ensure music is playing and at normal volume when we return here
    try {
      if (Get.isRegistered<BackgroundMusicController>()) {
        BackgroundMusicController.to.setNormalVolume();
        BackgroundMusicController.to.resumeIfNeeded();
      }
    } catch (_) {}

    // Auto-show the daily reward popup 600ms after the home screen is ready
    final stats = Get.find<UserStatsController>();
    if (stats.canClaimReward()) {
      Future.delayed(const Duration(milliseconds: 600), () {
        Get.dialog(
          const DailyRewardPopup(),
          barrierColor: Colors.black87,
          barrierDismissible: false,
          useSafeArea: false,
        );
      });
    }
  }
}
