#!/bin/sh
# Builds "build/EdgePad.app", signed for this Mac only.
set -eu
cd "$(dirname "$0")"
swift build -c release
app="build/EdgePad.app"
mkdir -p "$app/Contents/MacOS"
cp .build/release/EdgePad "$app/Contents/MacOS/EdgePad"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key><string>EdgePad</string>
    <key>CFBundleIdentifier</key><string>local.edgepad</string>
    <key>CFBundleName</key><string>EdgePad</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>0.1.0</string>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>LSUIElement</key><true/>
</dict>
</plist>
PLIST
codesign --force --sign - "$app"
echo "Built $app"
