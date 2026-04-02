import 'package:get_storage/get_storage.dart';
import 'package:tictacinfini/app/data/models/user_model.dart';

class StorageService {
  final _storage = GetStorage();
  static const _userKey = 'user_data';
  static const _streakKey = 'high_scores';
  static const _musicEnabledKey = 'music_enabled';
  static const _musicVolumeKey = 'music_volume';
  static const _sfxEnabledKey = 'sfx_enabled';
  static const _sfxVolumeKey = 'sfx_volume';

  void saveUser(UserModel user) {
    _storage.write(_userKey, user.toJson());
  }

  UserModel loadUser() {
    final data = _storage.read(_userKey);
    if (data != null) {
      return UserModel.fromJson(data);
    }
    return UserModel(); // Uses defaults
  }

  void saveHighScores(List<int> scores) {
    _storage.write(_streakKey, scores);
  }

  List<int> loadHighScores() {
    final List<dynamic>? data = _storage.read(_streakKey);
    return data?.cast<int>() ?? [];
  }

  // Audio Settings
  void saveMusicSettings(bool enabled, double volume) {
    _storage.write(_musicEnabledKey, enabled);
    _storage.write(_musicVolumeKey, volume);
  }

  bool loadMusicEnabled() => _storage.read(_musicEnabledKey) ?? true;
  double loadMusicVolume() => _storage.read(_musicVolumeKey) ?? 1.0;

  void saveSfxSettings(bool enabled, double volume) {
    _storage.write(_sfxEnabledKey, enabled);
    _storage.write(_sfxVolumeKey, volume);
  }

  bool loadSfxEnabled() => _storage.read(_sfxEnabledKey) ?? true;
  double loadSfxVolume() => _storage.read(_sfxVolumeKey) ?? 1.0;
}
