# YouTube Playables

This project can ship as a [YouTube Playable](https://developers.google.com/youtube/gaming/playables) (Flutter Web + ytgame SDK).

## What was integrated

- `web/index.html` loads `https://www.youtube.com/game_api/v1` **before** Flutter
- No `<base href>` (Playables need relative asset paths)
- `PlayablesService` + `ytgame` Dart bridge:
  - `firstFrameReady` / `gameReady`
  - cloud `loadData` / `saveData` (coins, XP, themes, audio prefs)
  - YouTube mute via `isAudioEnabled` / `onAudioEnabledChange`
  - pause/resume via `onPause` / `onResume` (timer + AI + audio)
  - `sendScore` (best win streak)
- Fonts bundled locally (`Outfit` + theme fonts) — no `google_fonts` network fetch
- Build uses `--no-web-resources-cdn` (CanvasKit must be local for CSP)

## Build

```bash
chmod +x tool/build_playables.sh
./tool/build_playables.sh
```

Upload `build/playables/tic-tac-infini.zip` in the Developer Portal after you are accepted.

## Local / mobile

Android and iOS builds are unchanged. The ytgame bridge is a no-op stub off web.

## Access

Playables publishing is early-access. Apply via the
[interest form](https://docs.google.com/forms/d/e/1FAIpQLSdvdQ0lgIq2369aemj1O6w8R8FwGn9O5ARRGODDDUbVINCRJQ/viewform).
