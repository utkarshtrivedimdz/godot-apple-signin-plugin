#!/bin/bash

# Build script for Godot Apple Sign-In Plugin
# Usage: ./build.sh [release|debug] [ios|macos]

set -e

BUILD_TYPE=${1:-release}
PLATFORM=${2:-ios}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SWIFT_DIR="$SCRIPT_DIR/Swift"
OUTPUT_DIR="$SCRIPT_DIR/Godot/addons/iosplugins/ios"

echo "Building AppleSignIn plugin..."
echo "Build type: $BUILD_TYPE"
echo "Platform: $PLATFORM"

cd "$SWIFT_DIR"

if [ "$PLATFORM" = "ios" ]; then
    echo "Building for iOS..."

    # Build for iOS
    swift build -c $BUILD_TYPE \
        --triple arm64-apple-ios17.0 \
        -Xswiftc "-sdk" \
        -Xswiftc "$(xcrun --sdk iphoneos --show-sdk-path)"

    # Create output directory
    mkdir -p "$OUTPUT_DIR"

    # Create AppleSignIn.framework
    FRAMEWORK_DIR="$OUTPUT_DIR/AppleSignIn.framework"
    rm -rf "$FRAMEWORK_DIR"
    mkdir -p "$FRAMEWORK_DIR"

    # Copy the built library
    cp ".build/arm64-apple-ios17.0/$BUILD_TYPE/libAppleSignIn.dylib" "$FRAMEWORK_DIR/AppleSignIn"

    # Create Info.plist
    cat > "$FRAMEWORK_DIR/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>AppleSignIn</string>
    <key>CFBundleIdentifier</key>
    <string>com.swiftgodot.applesignin</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>AppleSignIn</string>
    <key>CFBundlePackageType</key>
    <string>FMWK</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>MinimumOSVersion</key>
    <string>17.0</string>
    <key>CFBundleSupportedPlatforms</key>
    <array>
        <string>iPhoneOS</string>
    </array>
</dict>
</plist>
PLIST

    # Copy SwiftGodot framework if it exists in .build
    SWIFTGODOT_SRC=".build/arm64-apple-ios17.0/$BUILD_TYPE/SwiftGodot.framework"
    if [ -d "$SWIFTGODOT_SRC" ]; then
        echo "Copying SwiftGodot.framework..."
        cp -R "$SWIFTGODOT_SRC" "$OUTPUT_DIR/"
    else
        echo "Warning: SwiftGodot.framework not found at $SWIFTGODOT_SRC"
        echo "You may need to copy it manually from your SwiftGodot build."
    fi

    echo "iOS build complete!"
    echo "Output: $OUTPUT_DIR"

elif [ "$PLATFORM" = "macos" ]; then
    echo "Building for macOS..."

    swift build -c $BUILD_TYPE

    echo "macOS build complete!"
    echo "Output: .build/arm64-apple-macosx/$BUILD_TYPE/"
fi

echo "Done!"
