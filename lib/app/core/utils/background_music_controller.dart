import 'package:flutter/widgets.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart';
import 'package:tictacinfini/app/core/playables/playables_service.dart';
import 'package:tictacinfini/app/data/services/storage_service.dart';

class BackgroundMusicController extends GetxController with WidgetsBindingObserver {
  final AudioPlayer _audioPlayer = AudioPlayer(playerId: 'bgm_player');
  final StorageService _storage = StorageService();
  final _isPlaying = false.obs;
  bool _isAppPaused = false;
  bool _youtubeAllowsAudio = true;

  // Settings
  final isMusicEnabled = true.obs;
  final musicVolume = 1.0.obs;

  static BackgroundMusicController get to => Get.find<BackgroundMusicController>();

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);

    isMusicEnabled.value = _storage.loadMusicEnabled();
    musicVolume.value = _storage.loadMusicVolume();

    if (Get.isRegistered<PlayablesService>()) {
      final playables = PlayablesService.to;
      _youtubeAllowsAudio =
          playables.youtubeAudioEnabled.value && !playables.isPausedByYoutube.value;
    }

    if (isMusicEnabled.value && _youtubeAllowsAudio) {
      _startMusic();
    }
  }

  /// Called by [PlayablesService] when YouTube mute / pause changes.
  void applyExternalAudioGate({required bool youtubeAllowsAudio}) {
    _youtubeAllowsAudio = youtubeAllowsAudio;
    if (!_youtubeAllowsAudio) {
      _audioPlayer.pause();
    } else if (isMusicEnabled.value && !_isAppPaused) {
      if (_isPlaying.value) {
        _audioPlayer.resume();
      } else {
        _startMusic();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // On YouTube Playables, pause/resume MUST come from the SDK only.
    if (Get.isRegistered<PlayablesService>() && PlayablesService.to.inPlayablesEnv) {
      return;
    }

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _isAppPaused = true;
      if (isMusicEnabled.value && _isPlaying.value) {
        _audioPlayer.pause();
      }
    } else if (state == AppLifecycleState.resumed) {
      _isAppPaused = false;
      if (isMusicEnabled.value && _isPlaying.value && _youtubeAllowsAudio) {
        _audioPlayer.resume();
      }
    }
  }

  void resumeIfNeeded() {
    if (!isMusicEnabled.value || _isAppPaused || !_youtubeAllowsAudio) return;
    if (!_isPlaying.value || _audioPlayer.state != PlayerState.playing) {
      _startMusic();
    }
  }

  Future<void> setVolume(double vol) async {
    try {
      final actualVolume =
          (isMusicEnabled.value && _youtubeAllowsAudio) ? (vol * musicVolume.value * 0.7) : 0.0;
      await _audioPlayer.setVolume(actualVolume);
    } catch (_) {}
  }

  void setLowVolume() => setVolume(0.35);
  void setNormalVolume() => setVolume(1.0);

  Future<void> _startMusic() async {
    if (!isMusicEnabled.value || _isAppPaused || !_youtubeAllowsAudio) return;

    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.setVolume(musicVolume.value * 0.5);
      await _audioPlayer.setPlaybackRate(1);
      await _audioPlayer.play(AssetSource('sounds/background_music.mp3'));
      _isPlaying.value = true;

      _audioPlayer.onPlayerStateChanged.listen((state) {
        if (!_isAppPaused &&
            _youtubeAllowsAudio &&
            _isPlaying.value &&
            isMusicEnabled.value &&
            (state == PlayerState.stopped || state == PlayerState.completed)) {
          _audioPlayer.setPlaybackRate(1);
          _audioPlayer.play(AssetSource('sounds/background_music.mp3'));
        }
      });
    } catch (_) {}
  }

  void updateSettings(bool enabled, double volume) {
    isMusicEnabled.value = enabled;
    musicVolume.value = volume;
    _storage.saveMusicSettings(enabled, volume);
    _applyMusicSettings();
  }

  void updateVolume(double volume) {
    musicVolume.value = volume;
    if (isMusicEnabled.value && _youtubeAllowsAudio) {
      _audioPlayer.setVolume(volume * 0.7);
    }
  }

  void saveSettings() {
    _storage.saveMusicSettings(isMusicEnabled.value, musicVolume.value);
  }

  void _applyMusicSettings() {
    if (isMusicEnabled.value && _youtubeAllowsAudio) {
      if (!_isPlaying.value) {
        _startMusic();
      } else {
        setNormalVolume();
        _audioPlayer.setPlaybackRate(0.9);
        _audioPlayer.resume();
      }
    } else {
      _audioPlayer.stop();
      _isPlaying.value = false;
    }
  }

  void toggleMusic() {
    isMusicEnabled.value = !isMusicEnabled.value;
    saveSettings();
    _applyMusicSettings();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _audioPlayer.dispose();
    super.onClose();
  }
}
