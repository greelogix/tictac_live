import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:tictacinfini/app/core/playables/playables_service.dart';
import 'package:tictacinfini/app/data/models/user_model.dart';

class StorageService {
  final _storage = GetStorage();

  static const userKey = 'user_data';
  static const streakKey = 'high_scores';
  static const musicEnabledKey = 'music_enabled';
  static const musicVolumeKey = 'music_volume';
  static const sfxEnabledKey = 'sfx_enabled';
  static const sfxVolumeKey = 'sfx_volume';

  void saveUser(UserModel user) {
    _storage.write(userKey, user.toJson());
    _syncCloud();
  }

  UserModel loadUser() {
    final data = _storage.read(userKey);
    if (data != null) {
      return UserModel.fromJson(Map<String, dynamic>.from(data as Map));
    }
    return UserModel();
  }

  void saveHighScores(List<int> scores) {
    _storage.write(streakKey, scores);
    _syncCloud();
  }

  List<int> loadHighScores() {
    final List<dynamic>? data = _storage.read(streakKey);
    return data?.cast<int>() ?? [];
  }

  void saveMusicSettings(bool enabled, double volume) {
    _storage.write(musicEnabledKey, enabled);
    _storage.write(musicVolumeKey, volume);
    _syncCloud();
  }

  bool loadMusicEnabled() => _storage.read(musicEnabledKey) ?? true;
  double loadMusicVolume() => _storage.read(musicVolumeKey) ?? 1.0;

  void saveSfxSettings(bool enabled, double volume) {
    _storage.write(sfxEnabledKey, enabled);
    _storage.write(sfxVolumeKey, volume);
    _syncCloud();
  }

  bool loadSfxEnabled() => _storage.read(sfxEnabledKey) ?? true;
  double loadSfxVolume() => _storage.read(sfxVolumeKey) ?? 1.0;

  void _syncCloud() {
    if (Get.isRegistered<PlayablesService>()) {
      PlayablesService.to.scheduleCloudSave();
    }
  }
}
