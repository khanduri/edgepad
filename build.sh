#!/bin/sh
# Builds "build/EdgePad.app".
set -eu
cd "$(dirname "$0")"
swift build -c release
app="build/EdgePad.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Icon/AppIcon.icns "$app/Contents/Resources/AppIcon.icns"
cp .build/release/EdgePad "$app/Contents/MacOS/EdgePad"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key><string>EdgePad</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundleIdentifier</key><string>local.edgepad</string>
    <key>CFBundleName</key><string>EdgePad</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>0.1.0</string>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>LSUIElement</key><true/>
</dict>
</plist>
PLIST
# A lasting certificate keeps the Accessibility permission across rebuilds. "-" signs without one.
identity="Local App Signing"
security find-identity -p codesigning | grep -q "\"$identity\"" || identity=-
codesign --force --sign "$identity" "$app"
echo "Built $app"
