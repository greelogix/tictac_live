import 'package:get/get.dart';
import 'package:tictacinfini/app/core/theme/theme_controller.dart';
import 'package:tictacinfini/app/core/utils/background_music_controller.dart';
import 'package:tictacinfini/app/core/utils/feedback_utils.dart';
import 'package:tictacinfini/app/modules/game/controllers/user_stats_controller.dart';
import 'package:tictacinfini/app/modules/settings/controllers/settings_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(UserStatsController(), permanent: true);
    Get.put(ThemeController(), permanent: true);
    Get.put(BackgroundMusicController(), permanent: true);
    Get.put(SettingsController(), permanent: true);
  }
}
