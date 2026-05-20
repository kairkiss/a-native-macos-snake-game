#!/bin/bash
set -e

# Get project root directory
PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_ROOT"

echo "Building project in release mode..."
swift build -c release

echo "Creating dist folder..."
rm -rf dist
mkdir -p dist

APP_DIR="dist/WindowSnake.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

echo "Copying binary..."
cp .build/release/WindowSnake "$MACOS_DIR/WindowSnake"
chmod +x "$MACOS_DIR/WindowSnake"

echo "Writing Info.plist..."
cat <<EOF > "$CONTENTS_DIR/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key>
    <string>com.kairkiss.WindowSnake</string>
    <key>CFBundleName</key>
    <string>WindowSnake</string>
    <key>CFBundleDisplayName</key>
    <string>Window Snake</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleExecutable</key>
    <string>WindowSnake</string>
    <key>CFBundleShortVersionString</key>
    <string>1.1.1</string>
    <key>CFBundleVersion</key>
    <string>1.1.1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF

# Copy app icon if it exists in the workspace
if [ -f "../AppIcon.icns" ]; then
    echo "Copying AppIcon.icns from parent directory..."
    cp "../AppIcon.icns" "$RESOURCES_DIR/AppIcon.icns"
    sed -i '' '/<\/dict>/i\
\    <key>CFBundleIconFile<\/key>\
\    <string>AppIcon<\/string>' "$CONTENTS_DIR/Info.plist"
elif [ -f "AppIcon.icns" ]; then
    echo "Copying AppIcon.icns..."
    cp "AppIcon.icns" "$RESOURCES_DIR/AppIcon.icns"
    sed -i '' '/<\/dict>/i\
\    <key>CFBundleIconFile<\/key>\
\    <string>AppIcon<\/string>' "$CONTENTS_DIR/Info.plist"
fi

echo "Signing WindowSnake.app..."
codesign --force --deep --sign - "$APP_DIR"

echo "Zipping WindowSnake.app..."
cd dist
zip -r WindowSnake-v1.1.1.zip WindowSnake.app

echo "Build complete! App and ZIP are located in: $PROJECT_ROOT/dist"
