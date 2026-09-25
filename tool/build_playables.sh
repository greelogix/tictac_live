#!/usr/bin/env bash
# Build a YouTube Playables–ready web bundle.
# Output: build/web  →  zip as build/playables/tic-tac-infini.zip
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "==> flutter pub get"
flutter pub get

echo "==> flutter build web (no CDN — required for Playables CSP)"
flutter build web --release --no-web-resources-cdn --base-href ./

OUT_DIR="$ROOT/build/playables"
mkdir -p "$OUT_DIR"
ZIP="$OUT_DIR/tic-tac-infini.zip"
rm -f "$ZIP"

echo "==> packaging ZIP (relative paths, no base href)"
(
  cd "$ROOT/build/web"
  # Playables prefer a clean zip of the web root with index.html at top level.
  zip -r "$ZIP" . -x "*.DS_Store" -x "**/.* "
)

echo ""
echo "Done."
echo "  Bundle: $ZIP"
echo "  Size:   $(du -h "$ZIP" | cut -f1)"
echo ""
echo "Next steps:"
echo "  1. Fill the Playables interest form if you have not already"
echo "  2. Validate with the SDK Test Suite"
echo "  3. Upload the ZIP in the Playables Developer Portal"
echo ""
echo "Docs: https://developers.google.com/youtube/gaming/playables"
