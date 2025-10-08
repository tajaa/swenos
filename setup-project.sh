#!/bin/bash
# Regenerate Xcode project from project.yml
# Usage: ./setup-project.sh

echo "🔧 Generating Xcode project from project.yml..."

if ! command -v xcodegen &> /dev/null; then
    echo "❌ XcodeGen not found!"
    echo "Install with: brew install xcodegen"
    exit 1
fi

xcodegen generate

if [ $? -eq 0 ]; then
    echo "✅ Project generated: SleepMachine.xcodeproj"
    echo ""
    echo "Next steps:"
    echo "  • Run: ./quick-build.sh"
    echo "  • Or open: SleepMachine.xcodeproj in Xcode"
else
    echo "❌ Failed to generate project"
    exit 1
fi
