import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tictacinfini/app/core/theme/theme_controller.dart';
import 'package:tictacinfini/app/core/utils/background_music_controller.dart';
import 'package:tictacinfini/app/core/utils/feedback_utils.dart';
import 'package:tictacinfini/app/modules/settings/controllers/settings_controller.dart';
import 'package:sizer/sizer.dart';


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
                    padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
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
                              fontSize: 22.sp,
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
                        SizedBox(width: 12.w), // Spacer for balance
                      ],
                    ),
                  ),


                        Expanded(
                    child: ListView(
                      padding: EdgeInsets.all(5.w),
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
                        SizedBox(height: 2.h),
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
                        
                        SizedBox(height: 4.h),
                        Center(
                          child: Text(
                            'Tic-Tac-Infinity v1.0',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 16.sp,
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
      padding: EdgeInsets.all(5.w),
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
              Icon(icon, color: theme.accentColor, size: 7.w),
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15.sp,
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
          SizedBox(height: 2.h),
          Row(
            children: [
              Icon(
                volume == 0 ? Icons.volume_mute : Icons.volume_down,
                color: Colors.white.withOpacity(0.7),
                size: 5.w,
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
                size: 5.w,
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(left: 8.w),
            child: Text(
              '${(volume * 100).toInt()}%',
              style: TextStyle(
                color: theme.accentColor.withOpacity(0.8),
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

        ],
      ),
    );
  }
}
