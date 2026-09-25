import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:tictacinfini/app/core/playables/playables_service.dart';
import 'package:tictacinfini/app/data/models/tile_theme.dart';
import 'package:tictacinfini/app/modules/game/controllers/user_stats_controller.dart';

class ThemeController extends GetxController {
  final _storage = GetStorage();
  static const _themeKey = 'active_theme';
  
  final themeType = ThemeType.classicWood.obs; // Default
  final userStats = Get.find<UserStatsController>();
  
  @override
  void onInit() {
    super.onInit();
    final savedTheme = _storage.read(_themeKey);
    if (savedTheme != null) {
      try {
        themeType.value = ThemeType.values.byName(savedTheme);
      } catch (_) {}
    }
    
    // Precache assets after layout
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _precacheThemeAssets();
    });
  }

  void _precacheThemeAssets() {
    final context = Get.context;
    if (context == null) return;

    final theme = currentTileTheme;
    if (theme.backgroundImage != null) precacheImage(AssetImage(theme.backgroundImage!), context);
    if (theme.homeBackgroundImage != null) precacheImage(AssetImage(theme.homeBackgroundImage!), context);
    if (theme.buttonImageAsset != null) precacheImage(AssetImage(theme.buttonImageAsset!), context);
    if (theme.coinImageAsset != null) precacheImage(AssetImage(theme.coinImageAsset!), context);
    if (theme.coinIconAsset != null) precacheImage(AssetImage(theme.coinIconAsset!), context);
    if (theme.leaderboardIconAsset != null) precacheImage(AssetImage(theme.leaderboardIconAsset!), context);
    if (theme.shopIconAsset != null) precacheImage(AssetImage(theme.shopIconAsset!), context);
    
    if (theme.pieceXIcon is String) precacheImage(AssetImage(theme.pieceXIcon as String), context);
    if (theme.pieceOIcon is String) precacheImage(AssetImage(theme.pieceOIcon as String), context);
  }

  void _saveTheme() {
    _storage.write(_themeKey, themeType.value.name);
    if (Get.isRegistered<PlayablesService>()) {
      PlayablesService.to.scheduleCloudSave();
    }
  }

  TileTheme get currentTileTheme {
    switch (themeType.value) {
      case ThemeType.classicWood: return TileTheme.wood();
      case ThemeType.neonOLED: return TileTheme.neon();
      case ThemeType.sketchbook: return TileTheme.sketchbook();
      case ThemeType.space: return TileTheme.space();
      case ThemeType.retroArcade: return TileTheme.retro();
      case ThemeType.stoneTemple: return TileTheme.stone();
      case ThemeType.liquidJelly: return TileTheme.jelly();
    }
  }

  void setTheme(ThemeType type) {
    if (type != ThemeType.classicWood && !userStats.isThemeUnlocked(type)) {
      Get.snackbar('Theme Locked', 'Purchase in store!');
      return;
    }
    
    themeType.value = type;
    _saveTheme();
    
    // Switch between Light/Dark at system level based on theme brightness
    final isDark = themeType.value != ThemeType.classicWood && themeType.value != ThemeType.sketchbook && themeType.value != ThemeType.liquidJelly;
    Get.changeThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);
    
    _precacheThemeAssets();
  }

  void toggleTheme() {
    // Only cycle through unlocked AND available themes
    final unlockedThemes = ThemeType.values.where((t) {
      final isAvailable = t == ThemeType.classicWood || t == ThemeType.neonOLED || t == ThemeType.sketchbook;
      return isAvailable && userStats.isThemeUnlocked(t);
    }).toList();
    if (unlockedThemes.isEmpty) return;

    final currentIndex = unlockedThemes.indexOf(themeType.value);
    final nextIndex = (currentIndex + 1) % unlockedThemes.length;
    
    setTheme(unlockedThemes[nextIndex]);
  }

  ThemeData get currentThemeData {
    final theme = currentTileTheme;
    final isDark = themeType.value != ThemeType.classicWood && themeType.value != ThemeType.sketchbook && themeType.value != ThemeType.liquidJelly;

    return ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: theme.backgroundColor,
      primaryColor: theme.accentColor,
      fontFamily: theme.fontFamily,
      colorScheme: isDark 
          ? ColorScheme.dark(primary: theme.accentColor, secondary: theme.textColorO, surface: Colors.grey[900]!)
          : ColorScheme.light(primary: theme.accentColor, secondary: theme.textColorO, surface: Colors.white),
    );
  }
}
