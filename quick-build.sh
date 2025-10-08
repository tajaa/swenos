#!/bin/bash
# Quick incremental build and simulator reload script for Sleep Machine
# Usage: ./quick-build.sh

PROJECT_PATH="SleepMachine.xcodeproj"
SCHEME="SleepMachine"
BUNDLE_ID="com.sleepmachine.app"
BUILD_DIR="build"

echo "🔨 Building Sleep Machine (incremental)..."

# Incremental build - only recompiles changed files
xcodebuild build \
  -project "$PROJECT_PATH" \
  -scheme "$SCHEME" \
  -configuration Debug \
  -sdk iphonesimulator \
  -derivedDataPath "$BUILD_DIR" \
  -quiet

if [ $? -ne 0 ]; then
    echo "❌ Build failed"
    exit 1
fi

echo "✅ Build complete"

# Check for booted simulators
echo "Checking for booted simulators..."
BOOTED=$(xcrun simctl list devices | grep "Booted" | head -1)

if [ -z "$BOOTED" ]; then
    echo "No simulator booted. Booting iPhone 16..."
    # Get the first iPhone 16 device UUID
    DEVICE_ID=$(xcrun simctl list devices | grep "iPhone 16" | head -1 | sed -n 's/.*(\([A-F0-9\-]*\)).*/\1/p')

    if [ -z "$DEVICE_ID" ]; then
        echo "❌ No iPhone 16 simulator found"
        exit 1
    fi

    echo "Booting device: $DEVICE_ID"
    xcrun simctl boot "$DEVICE_ID"

    # Wait for boot
    echo "Waiting for simulator to boot..."
    for i in {1..20}; do
        if xcrun simctl list devices | grep "$DEVICE_ID" | grep -q "Booted"; then
            echo "✅ Simulator booted successfully!"
            break
        fi
        echo -n "."
        sleep 1
    done
    echo ""
else
    echo "✅ Simulator already booted"
fi

# Find the built app
APP_PATH=$(find build -name "SleepMachine.app" -type d 2>/dev/null | grep Debug-iphonesimulator | head -1)

if [ -z "$APP_PATH" ]; then
    echo "❌ Error: SleepMachine.app not found in build directory!"
    exit 1
fi

echo "Found app at: $APP_PATH"

# Check if app is already installed
APP_INSTALLED=$(xcrun simctl get_app_container booted "$BUNDLE_ID" 2>/dev/null)

if [ -n "$APP_INSTALLED" ]; then
    echo "📱 App already installed, terminating..."
    xcrun simctl terminate booted "$BUNDLE_ID" 2>/dev/null || true

    echo "🔄 Updating app binary (preserving data)..."
    # Install will update if already exists
    xcrun simctl install booted "$APP_PATH"
else
    echo "📱 Installing app for first time..."
    xcrun simctl install booted "$APP_PATH"
fi

if [ $? -eq 0 ]; then
    echo "✅ App ready!"

    # Launch the app with console output
    echo "🚀 Launching app..."
    xcrun simctl launch --console booted "$BUNDLE_ID"

    echo ""
    echo "✨ Done! Sleep Machine is running with console output."
    echo "💡 Tip: Premium status and settings persist between rebuilds"
else
    echo "❌ Failed to install/update app"
    exit 1
fi
