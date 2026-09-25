/// Conditional export: real ytgame bindings on web, stubs elsewhere.
library;

export 'ytgame_stub.dart' if (dart.library.html) 'ytgame_web.dart';
