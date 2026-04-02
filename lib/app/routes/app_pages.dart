import 'package:get/get.dart';
import 'package:tictacinfini/app/modules/game/bindings/game_binding.dart';
import 'package:tictacinfini/app/modules/game/views/game_view.dart';
import 'package:tictacinfini/app/modules/home/bindings/home_binding.dart';
import 'package:tictacinfini/app/modules/home/views/home_view.dart';
import 'package:tictacinfini/app/modules/store/views/store_view.dart';
import 'package:tictacinfini/app/modules/leaderboard/views/leaderboard_view.dart';
import 'package:tictacinfini/app/modules/settings/views/settings_view.dart';
import 'app_routes.dart';

class AppPages {
  static const INITIAL = Routes.HOME;

  static final routes = [
    GetPage(
      name: Routes.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: Routes.GAME,
      page: () => const GameView(),
      binding: GameBinding(),
    ),
    GetPage(
      name: Routes.STORE,
      page: () => const StoreView(),
    ),
    GetPage(
      name: Routes.LEADERBOARD,
      page: () => const LeaderboardView(),
    ),
    GetPage(
      name: Routes.SETTINGS,
      page: () => const SettingsView(),
    ),
  ];
}
