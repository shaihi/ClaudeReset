#!/bin/bash

set -e

APP_NAME="ClaudeReset"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$SCRIPT_DIR/.build/release"
APP_BUNDLE="$SCRIPT_DIR/$APP_NAME.app"

echo "Building $APP_NAME..."

# Build release version
swift build -c release

echo "Creating app bundle..."

# Remove old bundle if exists
rm -rf "$APP_BUNDLE"

# Create app bundle structure
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

# Copy executable
cp "$BUILD_DIR/$APP_NAME" "$APP_BUNDLE/Contents/MacOS/"

# Copy Info.plist
cp "$SCRIPT_DIR/Resources/Info.plist" "$APP_BUNDLE/Contents/"

# Create app icon
echo "Creating app icon..."
ICONSET_DIR="$SCRIPT_DIR/Resources/Assets.xcassets/AppIcon.appiconset"
ICNS_FILE="$APP_BUNDLE/Contents/Resources/AppIcon.icns"

# Create temporary iconset directory with .iconset extension (required by iconutil)
TEMP_ICONSET="/tmp/AppIcon.iconset"
rm -rf "$TEMP_ICONSET"
mkdir -p "$TEMP_ICONSET"

# Copy icons with the naming convention iconutil expects
cp "$ICONSET_DIR/icon_16x16.png" "$TEMP_ICONSET/icon_16x16.png"
cp "$ICONSET_DIR/icon_16x16@2x.png" "$TEMP_ICONSET/icon_16x16@2x.png"
cp "$ICONSET_DIR/icon_32x32.png" "$TEMP_ICONSET/icon_32x32.png"
cp "$ICONSET_DIR/icon_32x32@2x.png" "$TEMP_ICONSET/icon_32x32@2x.png"
cp "$ICONSET_DIR/icon_128x128.png" "$TEMP_ICONSET/icon_128x128.png"
cp "$ICONSET_DIR/icon_128x128@2x.png" "$TEMP_ICONSET/icon_128x128@2x.png"
cp "$ICONSET_DIR/icon_256x256.png" "$TEMP_ICONSET/icon_256x256.png"
cp "$ICONSET_DIR/icon_256x256@2x.png" "$TEMP_ICONSET/icon_256x256@2x.png"
cp "$ICONSET_DIR/icon_512x512.png" "$TEMP_ICONSET/icon_512x512.png"
cp "$ICONSET_DIR/icon_512x512@2x.png" "$TEMP_ICONSET/icon_512x512@2x.png"

# Convert iconset to icns
iconutil -c icns "$TEMP_ICONSET" -o "$ICNS_FILE"
rm -rf "$TEMP_ICONSET"

# Copy menu bar icon (both 1x and 2x for retina)
echo "Copying menu bar icon..."
cp "$SCRIPT_DIR/Resources/Assets.xcassets/MenuBarIcon.imageset/icon.png" "$APP_BUNDLE/Contents/Resources/MenuBarIcon.png"
cp "$SCRIPT_DIR/Resources/Assets.xcassets/MenuBarIcon.imageset/icon@2x.png" "$APP_BUNDLE/Contents/Resources/MenuBarIcon@2x.png"

# Create PkgInfo
echo -n "APPL????" > "$APP_BUNDLE/Contents/PkgInfo"

# Ad-hoc sign the app (required for running on modern macOS)
echo "Signing app bundle..."
codesign --force --deep --sign - "$APP_BUNDLE"

echo ""
echo "Build complete!"
echo "App bundle created at: $APP_BUNDLE"
echo ""
echo "To install, drag $APP_NAME.app to your Applications folder."
echo "To run now: open \"$APP_BUNDLE\""
