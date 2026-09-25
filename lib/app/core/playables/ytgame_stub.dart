/// Stub ytgame bindings used on non-web platforms (Android / iOS).
library;

bool get ytgameAvailable => false;

bool get inPlayablesEnv => false;

String get sdkVersion => '';

void firstFrameReady() {}

void gameReady() {}

Future<String?> loadData() async => null;

Future<void> saveData(String data) async {}

bool isAudioEnabled() => true;

void Function() onAudioEnabledChange(void Function(bool enabled) callback) {
  return () {};
}

void Function() onPause(void Function() callback) {
  return () {};
}

void Function() onResume(void Function() callback) {
  return () {};
}

Future<void> sendScore(int value) async {}

void logError() {}

void logWarning() {}

Future<String> getLanguage() async => 'en';
