/// Web bindings for the YouTube Playables SDK (`ytgame` global).
library;

import 'dart:js_interop';

@JS('ytgame')
external YtGame? get _ytgame;

extension type YtGame._(JSObject _) implements JSObject {
  external String get SDK_VERSION;
  external bool get IN_PLAYABLES_ENV;
  external YtGameGame get game;
  external YtGameSystem get system;
  external YtGameEngagement get engagement;
  external YtGameHealth get health;
}

extension type YtGameGame._(JSObject _) implements JSObject {
  external void firstFrameReady();
  external void gameReady();
  @JS('loadData')
  external JSPromise<JSString?> _loadData();
  @JS('saveData')
  external JSPromise<JSAny?> _saveData(JSString data);
}

extension type YtGameSystem._(JSObject _) implements JSObject {
  external bool isAudioEnabled();
  @JS('onAudioEnabledChange')
  external JSFunction _onAudioEnabledChange(JSFunction callback);
  @JS('onPause')
  external JSFunction _onPause(JSFunction callback);
  @JS('onResume')
  external JSFunction _onResume(JSFunction callback);
  @JS('getLanguage')
  external JSPromise<JSString> _getLanguage();
}

extension type YtGameEngagement._(JSObject _) implements JSObject {
  @JS('sendScore')
  external JSPromise<JSAny?> _sendScore(JSObject score);
}

extension type YtGameHealth._(JSObject _) implements JSObject {
  external void logError();
  external void logWarning();
}

bool get ytgameAvailable => _ytgame != null;

bool get inPlayablesEnv {
  final api = _ytgame;
  if (api == null) return false;
  try {
    return api.IN_PLAYABLES_ENV;
  } catch (_) {
    return false;
  }
}

String get sdkVersion {
  final api = _ytgame;
  if (api == null) return '';
  try {
    return api.SDK_VERSION;
  } catch (_) {
    return '';
  }
}

void firstFrameReady() {
  _ytgame?.game.firstFrameReady();
}

void gameReady() {
  _ytgame?.game.gameReady();
}

Future<String?> loadData() async {
  final api = _ytgame;
  if (api == null) return null;
  try {
    final result = await api.game._loadData().toDart;
    return result?.toDart;
  } catch (_) {
    return null;
  }
}

Future<void> saveData(String data) async {
  final api = _ytgame;
  if (api == null) return;
  await api.game._saveData(data.toJS).toDart;
}

bool isAudioEnabled() {
  final api = _ytgame;
  if (api == null) return true;
  try {
    return api.system.isAudioEnabled();
  } catch (_) {
    return true;
  }
}

void Function() onAudioEnabledChange(void Function(bool enabled) callback) {
  final api = _ytgame;
  if (api == null) return () {};
  final unset = api.system._onAudioEnabledChange(
    ((JSBoolean enabled) {
      callback(enabled.toDart);
    }).toJS,
  );
  return () {
    unset.callAsFunction();
  };
}

void Function() onPause(void Function() callback) {
  final api = _ytgame;
  if (api == null) return () {};
  final unset = api.system._onPause((() {
    callback();
  }).toJS);
  return () {
    unset.callAsFunction();
  };
}

void Function() onResume(void Function() callback) {
  final api = _ytgame;
  if (api == null) return () {};
  final unset = api.system._onResume((() {
    callback();
  }).toJS);
  return () {
    unset.callAsFunction();
  };
}

Future<void> sendScore(int value) async {
  final api = _ytgame;
  if (api == null) return;
  final score = <String, Object>{'value': value}.jsify() as JSObject;
  await api.engagement._sendScore(score).toDart;
}

void logError() {
  _ytgame?.health.logError();
}

void logWarning() {
  _ytgame?.health.logWarning();
}

Future<String> getLanguage() async {
  final api = _ytgame;
  if (api == null) return 'en';
  try {
    final tag = await api.system._getLanguage().toDart;
    return tag.toDart;
  } catch (_) {
    return 'en';
  }
}
