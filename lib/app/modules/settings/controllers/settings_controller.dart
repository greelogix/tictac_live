import 'package:get/get.dart';
import 'package:tictacinfini/app/core/utils/feedback_utils.dart';
import 'package:tictacinfini/app/data/services/storage_service.dart';

class SettingsController extends GetxController {
  final StorageService _storage = StorageService();

  final isSfxEnabled = true.obs;
  final sfxVolume = 1.0.obs;

  @override
  void onInit() {
    super.onInit();
    isSfxEnabled.value = _storage.loadSfxEnabled();
    sfxVolume.value = _storage.loadSfxVolume();
  }

  void updateSfx(bool enabled, double volume) {
    isSfxEnabled.value = enabled;
    sfxVolume.value = volume;
    _storage.saveSfxSettings(enabled, volume);
  }

  void updateVolume(double volume) {
    sfxVolume.value = volume;
    // Play a preview sound when volume is adjusted
    if (isSfxEnabled.value) {
      playPreviewSound();
    }
  }

  void saveSettings() {
    _storage.saveSfxSettings(isSfxEnabled.value, sfxVolume.value);
  }

  void playPreviewSound() {
    if (!isSfxEnabled.value) return;
    // Use the pencil scratch sound from sketchbook as a default preview
    FeedbackUtils.playSound('sounds/wood_click.mp3');
  }

  void toggleSfx() {
    isSfxEnabled.value = !isSfxEnabled.value;
    saveSettings();
  }
}
