import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart';
import 'package:tictacinfini/app/modules/settings/controllers/settings_controller.dart';

class FeedbackUtils {
  static final AudioPlayer _audioPlayer = AudioPlayer(playerId: 'sfx_move_player');
  static final AudioPlayer _jinglePlayer = AudioPlayer(playerId: 'sfx_jingle_player');

  static Future<void> lightImpact() async {
    await HapticFeedback.lightImpact();
  }

  static Future<void> vibrate() async {
    await HapticFeedback.vibrate();
  }

  static Future<void> mediumImpact() async {
    await HapticFeedback.mediumImpact();
  }

  static Future<void> playSound(String assetPath) async {
    try {
      if (Get.isRegistered<SettingsController>()) {
        final settings = Get.find<SettingsController>();
        if (!settings.isSfxEnabled.value) return;
        await _audioPlayer.setVolume(settings.sfxVolume.value * 0.7);
      }

      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource(assetPath.replaceFirst('assets/', '')));
    } catch (e) {
      // Ignore audio errors in feedback
    }
  }

  static Future<void> playTapSound() async {
    await playSound('assets/sounds/tap_sound.mp3');
  }

  static Future<void> playJingle(String assetPath) async {
    try {
      if (Get.isRegistered<SettingsController>()) {
        final settings = Get.find<SettingsController>();
        if (!settings.isSfxEnabled.value) return;
        await _jinglePlayer.setVolume(settings.sfxVolume.value * 0.7);
      }

      await _jinglePlayer.stop();
      await _jinglePlayer.play(AssetSource(assetPath.replaceFirst('assets/', '')));
    } catch (e) {
      // Ignore
    }
  }
}
