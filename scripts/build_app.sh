#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

APP_NAME="DiskCleaner"
APP_DIR="$ROOT/build/$APP_NAME.app"
ICONSET_DIR="$ROOT/.build/AppIcon.iconset"
SOURCE_ICON="$ROOT/Resources/AppIcon.png"
BIN="$ROOT/.build/release/$APP_NAME"

echo "Building $APP_NAME…"
swift build -c release

rm -rf "$APP_DIR" "$ICONSET_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources" "$ICONSET_DIR"
cp "$BIN" "$APP_DIR/Contents/MacOS/$APP_NAME"

for size in 16 32 128 256 512; do
    double=$((size * 2))
    sips -z "$size" "$size" "$SOURCE_ICON" --out "$ICONSET_DIR/icon_${size}x${size}.png" >/dev/null
    sips -z "$double" "$double" "$SOURCE_ICON" --out "$ICONSET_DIR/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET_DIR" -o "$APP_DIR/Contents/Resources/AppIcon.icns"

RESOURCE_BUNDLE_PATH="$(find "$ROOT/.build" -path "*/${APP_NAME}_${APP_NAME}.bundle" -type d -print -quit)"
if [[ -n "$RESOURCE_BUNDLE_PATH" ]]; then
    cp -R "$RESOURCE_BUNDLE_PATH" "$APP_DIR/Contents/Resources/"
fi

cat > "$APP_DIR/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleDisplayName</key>
	<string>DiskCleaner</string>
	<key>CFBundleExecutable</key>
	<string>DiskCleaner</string>
	<key>CFBundleIconFile</key>
	<string>AppIcon.icns</string>
	<key>CFBundleIdentifier</key>
	<string>com.example.DiskCleaner</string>
	<key>CFBundleName</key>
	<string>DiskCleaner</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>LSApplicationCategoryType</key>
	<string>public.app-category.utilities</string>
	<key>NSHumanReadableCopyright</key>
	<string>Copyright © 2026 Your Name</string>
	<key>CFBundleShortVersionString</key>
	<string>1.0.0</string>
	<key>CFBundleVersion</key>
	<string>1</string>
	<key>LSMinimumSystemVersion</key>
	<string>13.0</string>
	<key>NSHighResolutionCapable</key>
	<true/>
</dict>
</plist>
PLIST

chmod +x "$APP_DIR/Contents/MacOS/$APP_NAME"

if [[ -n "${CODESIGN_IDENTITY:-}" ]]; then
    codesign --force --deep --options runtime --sign "$CODESIGN_IDENTITY" "$APP_DIR"
    echo "Signed with: $CODESIGN_IDENTITY"
else
    echo "Unsigned app created: $APP_DIR"
    echo "For distribution, set CODESIGN_IDENTITY to your Apple signing identity."
fi

echo "App bundle: $APP_DIR"
