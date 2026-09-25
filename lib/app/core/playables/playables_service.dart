import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:tictacinfini/app/core/playables/ytgame.dart' as yt;
import 'package:tictacinfini/app/core/utils/background_music_controller.dart';
import 'package:tictacinfini/app/data/services/storage_service.dart';
import 'package:tictacinfini/app/modules/game/controllers/game_controller.dart';

/// Bridges the YouTube Playables SDK with app services (save, audio, pause).
class PlayablesService extends GetxService {
  static PlayablesService get to => Get.find<PlayablesService>();

  final isPlayables = false.obs;
  final youtubeAudioEnabled = true.obs;
  final isPausedByYoutube = false.obs;

  bool _cloudLoaded = false;
  bool _firstFrameSignaled = false;
  bool _gameReadySignaled = false;
  Timer? _saveDebounce;

  void Function()? _unsetAudio;
  void Function()? _unsetPause;
  void Function()? _unsetResume;

  bool get inPlayablesEnv => isPlayables.value;

  /// Call before binding other controllers so cloud data is ready.
  Future<PlayablesService> init() async {
    isPlayables.value = kIsWeb && yt.ytgameAvailable && yt.inPlayablesEnv;

    if (isPlayables.value) {
      youtubeAudioEnabled.value = yt.isAudioEnabled();
      await _hydrateFromCloud();
      _registerSystemCallbacks();
    } else if (kIsWeb && yt.ytgameAvailable) {
      // SDK present but not inside YouTube (local / test suite host).
      youtubeAudioEnabled.value = yt.isAudioEnabled();
      _registerSystemCallbacks();
    }

    return this;
  }

  Future<void> _hydrateFromCloud() async {
    try {
      final raw = await yt.loadData();
      _cloudLoaded = true;
      if (raw == null || raw.isEmpty) return;

      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;

      final map = Map<String, dynamic>.from(decoded);
      final box = GetStorage();

      if (map['user'] is Map) {
        box.write(StorageService.userKey, Map<String, dynamic>.from(map['user'] as Map));
      }
      if (map['highScores'] is List) {
        box.write(StorageService.streakKey, List<dynamic>.from(map['highScores'] as List));
      }
      if (map['musicEnabled'] is bool) {
        box.write(StorageService.musicEnabledKey, map['musicEnabled']);
      }
      if (map['musicVolume'] is num) {
        box.write(StorageService.musicVolumeKey, (map['musicVolume'] as num).toDouble());
      }
      if (map['sfxEnabled'] is bool) {
        box.write(StorageService.sfxEnabledKey, map['sfxEnabled']);
      }
      if (map['sfxVolume'] is num) {
        box.write(StorageService.sfxVolumeKey, (map['sfxVolume'] as num).toDouble());
      }
      if (map['activeTheme'] is String) {
        box.write('active_theme', map['activeTheme']);
      }
    } catch (_) {
      _cloudLoaded = true;
      yt.logWarning();
    }
  }

  void _registerSystemCallbacks() {
    _unsetAudio = yt.onAudioEnabledChange((enabled) {
      youtubeAudioEnabled.value = enabled;
      _applyAudioGate();
    });

    _unsetPause = yt.onPause(_handlePause);
    _unsetResume = yt.onResume(_handleResume);
  }

  void _handlePause() {
    isPausedByYoutube.value = true;
    _applyAudioGate();

    if (Get.isRegistered<GameController>()) {
      try {
        Get.find<GameController>().pauseForPlayables();
      } catch (_) {}
    }

    // Best-effort flush on pause (Playables final flush is limited).
    unawaited(flushSaveNow());
  }

  void _handleResume() {
    isPausedByYoutube.value = false;
    _applyAudioGate();

    if (Get.isRegistered<GameController>()) {
      try {
        Get.find<GameController>().resumeForPlayables();
      } catch (_) {}
    }
  }

  void _applyAudioGate() {
    if (!Get.isRegistered<BackgroundMusicController>()) return;
    try {
      Get.find<BackgroundMusicController>().applyExternalAudioGate(
        youtubeAllowsAudio: youtubeAudioEnabled.value && !isPausedByYoutube.value,
      );
    } catch (_) {}
  }

  /// Whether SFX / music may play right now.
  bool get canPlayAudio =>
      youtubeAudioEnabled.value && !isPausedByYoutube.value;

  void signalFirstFrameReady() {
    if (_firstFrameSignaled) return;
    _firstFrameSignaled = true;
    if (kIsWeb && yt.ytgameAvailable) {
      yt.firstFrameReady();
    }
  }

  void signalGameReady() {
    if (_gameReadySignaled) return;
    _gameReadySignaled = true;
    if (kIsWeb && yt.ytgameAvailable) {
      yt.gameReady();
    }
    // Re-apply audio after controllers exist.
    _applyAudioGate();
  }

  /// Persist progress to YouTube cloud save (debounced).
  void scheduleCloudSave() {
    if (!inPlayablesEnv) return;
    if (!_cloudLoaded) return;

    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 400), () {
      unawaited(flushSaveNow());
    });
  }

  Future<void> flushSaveNow() async {
    if (!inPlayablesEnv || !_cloudLoaded) return;

    try {
      final box = GetStorage();
      final payload = <String, dynamic>{
        'user': box.read(StorageService.userKey),
        'highScores': box.read(StorageService.streakKey),
        'musicEnabled': box.read(StorageService.musicEnabledKey),
        'musicVolume': box.read(StorageService.musicVolumeKey),
        'sfxEnabled': box.read(StorageService.sfxEnabledKey),
        'sfxVolume': box.read(StorageService.sfxVolumeKey),
        'activeTheme': box.read('active_theme'),
        'v': 1,
      };
      await yt.saveData(jsonEncode(payload));
    } catch (_) {
      yt.logWarning();
    }
  }

  Future<void> sendBestScore(int score) async {
    if (!inPlayablesEnv || score <= 0) return;
    try {
      await yt.sendScore(score);
    } catch (_) {
      yt.logWarning();
    }
  }

  @override
  void onClose() {
    _saveDebounce?.cancel();
    _unsetAudio?.call();
    _unsetPause?.call();
    _unsetResume?.call();
    super.onClose();
  }
}
