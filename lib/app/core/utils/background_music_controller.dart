import 'package:flutter/widgets.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart';
import 'package:tictacinfini/app/data/services/storage_service.dart';

class BackgroundMusicController extends GetxController with WidgetsBindingObserver {
  final AudioPlayer _audioPlayer = AudioPlayer(playerId: 'bgm_player');
  final StorageService _storage = StorageService();
  final _isPlaying = false.obs;
  bool _isAppPaused = false;
  
  // Settings
  final isMusicEnabled = true.obs;
  final musicVolume = 1.0.obs;
  
  static BackgroundMusicController get to => Get.find<BackgroundMusicController>();
  
  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    
    // Load settings
    isMusicEnabled.value = _storage.loadMusicEnabled();
    musicVolume.value = _storage.loadMusicVolume();
    
    if (isMusicEnabled.value) {
      _startMusic();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive || state == AppLifecycleState.hidden) {
      // App minimized or in background - SILENCE
      _isAppPaused = true;
      if (isMusicEnabled.value && _isPlaying.value) {
        _audioPlayer.pause();
      }
    } else if (state == AppLifecycleState.resumed) {
      // App returned to foreground - RESUME
      _isAppPaused = false;
      if (isMusicEnabled.value && _isPlaying.value) {
        _audioPlayer.resume();
      }
    }
  }

  void resumeIfNeeded() {
    if (!isMusicEnabled.value || _isAppPaused) return;
    if (!_isPlaying.value || _audioPlayer.state != PlayerState.playing) {
      _startMusic();
    }
  }

  Future<void> setVolume(double vol) async {
    try {
      // Use the settings volume as the base multiplier, capped at 70% overall
      final actualVolume = isMusicEnabled.value ? (vol * musicVolume.value * 0.7) : 0.0;
      await _audioPlayer.setVolume(actualVolume);
    } catch (_) {}
  }

  void setLowVolume() => setVolume(0.35);
  void setNormalVolume() => setVolume(1.0);

  Future<void> _startMusic() async {
    if (!isMusicEnabled.value || _isAppPaused) return;

    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.setVolume(musicVolume.value * 0.5);
      await _audioPlayer.setPlaybackRate(1); // Reduce pitch/speed slightly
      await _audioPlayer.play(AssetSource('sounds/background_music.mp3'));
      _isPlaying.value = true;
      
      _audioPlayer.onPlayerStateChanged.listen((state) {
        // Only auto-restart if the app is actually in the foreground
        if (!_isAppPaused && _isPlaying.value && isMusicEnabled.value && (state == PlayerState.stopped || state == PlayerState.completed)) {
          _audioPlayer.setPlaybackRate(1);
          _audioPlayer.play(AssetSource('sounds/background_music.mp3'));
        }
      });
    } catch (e) {
      // Audio errors ignored in feedback
    }
  }

  void updateSettings(bool enabled, double volume) {
    isMusicEnabled.value = enabled;
    musicVolume.value = volume;
    _storage.saveMusicSettings(enabled, volume);
    
    _applyMusicSettings();
  }

  void updateVolume(double volume) {
    musicVolume.value = volume;
    if (isMusicEnabled.value) {
      _audioPlayer.setVolume(volume * 0.7);
    }
  }

  void saveSettings() {
    _storage.saveMusicSettings(isMusicEnabled.value, musicVolume.value);
  }

  void _applyMusicSettings() {
    if (isMusicEnabled.value) {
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
