#!/bin/bash
# Clean build script for Sleep Machine
# Usage: ./quick-clean.sh

PROJECT_PATH="SleepMachine.xcodeproj"
SCHEME="SleepMachine"
BUILD_DIR="build"

echo "🧹 Cleaning build directory..."
rm -rf "$BUILD_DIR"

echo "🔨 Performing clean build..."
xcodebuild clean build \
  -project "$PROJECT_PATH" \
  -scheme "$SCHEME" \
  -configuration Debug \
  -sdk iphonesimulator \
  -derivedDataPath "$BUILD_DIR"

if [ $? -eq 0 ]; then
    echo "✅ Clean build complete!"
    echo "💡 Run ./quick-build.sh to install and launch"
else
    echo "❌ Clean build failed"
    exit 1
fi
