import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tictacinfini/app/core/theme/theme_controller.dart';
import 'package:tictacinfini/app/core/utils/background_music_controller.dart';
import 'package:tictacinfini/app/core/utils/feedback_utils.dart';
import 'package:tictacinfini/app/modules/settings/controllers/settings_controller.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final musicController = Get.find<BackgroundMusicController>();
    // Ensure controller is initialized
    if (!Get.isRegistered<SettingsController>()) {
      Get.put(SettingsController());
    }
    final sfxController = Get.find<SettingsController>();

    return Obx(() {
      final theme = themeController.currentTileTheme;
      
      return Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            image: theme.homeBackgroundImage != null
                ? DecorationImage(
                    image: AssetImage(theme.homeBackgroundImage!),
                    fit: BoxFit.cover,
                  )
                : null,
            color: theme.homeBackgroundImage == null ? theme.backgroundColor : null,
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.7),
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.8),
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                          onPressed: () {
                            FeedbackUtils.playTapSound();
                            Get.back();
                          },
                        ),
                        Expanded(
                          child: Text(
                            'SETTINGS',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              fontFamily: theme.fontFamily,
                              letterSpacing: 2,
                              shadows: [
                                Shadow(
                                  color: theme.accentColor.withOpacity(0.5),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 48), // Spacer for balance
                      ],
                    ),
                  ),

                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        _buildSettingCard(
                          theme,
                          title: 'Background Music',
                          icon: Icons.music_note,
                          isEnabled: musicController.isMusicEnabled.value,
                          volume: musicController.musicVolume.value,
                          onToggle: (val) {
                            FeedbackUtils.playTapSound();
                            musicController.updateSettings(val, musicController.musicVolume.value);
                          },
                          onVolumeChanged: (val) => musicController.updateVolume(val),
                          onVolumeEnd: (val) => musicController.saveSettings(),
                        ),
                        const SizedBox(height: 20),
                        _buildSettingCard(
                          theme,
                          title: 'Sound Effects',
                          icon: Icons.volume_up,
                          isEnabled: sfxController.isSfxEnabled.value,
                          volume: sfxController.sfxVolume.value,
                          onToggle: (val) {
                            FeedbackUtils.playTapSound();
                            sfxController.updateSfx(val, sfxController.sfxVolume.value);
                          },
                          onVolumeChanged: (val) => sfxController.updateVolume(val),
                          onVolumeEnd: (val) => sfxController.saveSettings(),
                        ),
                        
                        const SizedBox(height: 40),
                        Center(
                          child: Text(
                            'Tic-Tac-Infinity v1.0',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 12,
                              fontFamily: theme.fontFamily,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildSettingCard(
    dynamic theme, {
    required String title,
    required IconData icon,
    required bool isEnabled,
    required double volume,
    required Function(bool) onToggle,
    required Function(double) onVolumeChanged,
    required Function(double) onVolumeEnd,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.accentColor.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.accentColor.withOpacity(0.1),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: theme.accentColor, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    fontFamily: theme.fontFamily,
                  ),
                ),
              ),
              Switch.adaptive(
                value: isEnabled,
                activeColor: theme.accentColor,
                activeTrackColor: theme.accentColor.withOpacity(0.4),
                onChanged: onToggle,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Icon(
                volume == 0 ? Icons.volume_mute : Icons.volume_down,
                color: Colors.white.withOpacity(0.7),
                size: 20,
              ),
              Expanded(
                child: Slider(
                  value: volume,
                  min: 0.0,
                  max: 1.0,
                  activeColor: theme.accentColor,
                  inactiveColor: Colors.white12,
                  onChanged: isEnabled ? onVolumeChanged : null,
                  onChangeEnd: isEnabled ? onVolumeEnd : null,
                ),
              ),
              Icon(
                Icons.volume_up,
                color: Colors.white.withOpacity(0.7),
                size: 20,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 35),
            child: Text(
              '${(volume * 100).toInt()}%',
              style: TextStyle(
                color: theme.accentColor.withOpacity(0.8),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
