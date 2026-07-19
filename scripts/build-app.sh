#!/bin/bash
# Builds MinimaxUsageBar.app — a proper double-clickable bundle — from the
# Swift package. Run this on macOS (needs sips/iconutil, which are macOS-only).
set -euo pipefail

APP_NAME="MinimaxUsageBar"
BUNDLE_ID="com.samyin.minimax-usage-bar"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/.build/app"
APP_DIR="$BUILD_DIR/$APP_NAME.app"
VERSION="${1:-1.0.0}"

echo "==> Building release binary"
cd "$ROOT_DIR"
swift build -c release

echo "==> Assembling $APP_NAME.app"
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"

cp ".build/release/$APP_NAME" "$APP_DIR/Contents/MacOS/$APP_NAME"

echo "==> Copying app icon resource"
# Plain file directly under Contents/Resources — standard bundle layout that
# both Bundle.main.url(forResource:) and codesign are happy with. (A loose
# .bundle folder at the .app root, which SwiftPM's own Bundle.module accessor
# expects, makes codesign fail with "unsealed contents present in the bundle
# root" — see AppIcon.swift for why we don't use Bundle.module.)
cp ".build/release/${APP_NAME}_${APP_NAME}.bundle/MenuBarIcon.png" "$APP_DIR/Contents/Resources/MenuBarIcon.png"

echo "==> Generating AppIcon.icns"
ICONSET="$BUILD_DIR/AppIcon.iconset"
rm -rf "$ICONSET"
mkdir -p "$ICONSET"
SRC="$ROOT_DIR/assets/icon-1024.png"
sips -z 16 16     "$SRC" --out "$ICONSET/icon_16x16.png"      > /dev/null
sips -z 32 32     "$SRC" --out "$ICONSET/icon_16x16@2x.png"   > /dev/null
sips -z 32 32     "$SRC" --out "$ICONSET/icon_32x32.png"      > /dev/null
sips -z 64 64     "$SRC" --out "$ICONSET/icon_32x32@2x.png"   > /dev/null
sips -z 128 128   "$SRC" --out "$ICONSET/icon_128x128.png"    > /dev/null
sips -z 256 256   "$SRC" --out "$ICONSET/icon_128x128@2x.png" > /dev/null
sips -z 256 256   "$SRC" --out "$ICONSET/icon_256x256.png"    > /dev/null
sips -z 512 512   "$SRC" --out "$ICONSET/icon_256x256@2x.png" > /dev/null
sips -z 512 512   "$SRC" --out "$ICONSET/icon_512x512.png"    > /dev/null
cp "$SRC"                        "$ICONSET/icon_512x512@2x.png"
iconutil -c icns "$ICONSET" -o "$APP_DIR/Contents/Resources/AppIcon.icns"

echo "==> Writing Info.plist"
sed "s/__VERSION__/$VERSION/g" "$ROOT_DIR/scripts/Info.plist.template" \
  > "$APP_DIR/Contents/Info.plist"

echo "==> Ad-hoc signing (no Apple Developer account required)"
codesign --force --deep --sign - "$APP_DIR"

echo "==> Zipping for distribution"
cd "$BUILD_DIR"
DIST_ZIP="$ROOT_DIR/$APP_NAME-$VERSION.zip"
rm -f "$DIST_ZIP"
zip -r "$DIST_ZIP" "$APP_NAME.app" > /dev/null

echo ""
echo "Done: $APP_DIR"
echo "Distributable zip: $DIST_ZIP"
