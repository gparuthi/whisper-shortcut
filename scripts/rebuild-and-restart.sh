#!/bin/bash

# WhisperShortcut Rebuild and Restart Script
# This script builds the project, kills any running instances, and restarts the app

set -e  # Exit on any error

echo "🔨 Building WhisperShortcut project..."
xcodebuild -project WhisperShortcut.xcodeproj -scheme WhisperShortcut -configuration Debug build

if [ $? -eq 0 ]; then
    echo "✅ Build successful!"
    
    echo "🔄 Killing any running WhisperShortcut instances..."
    pkill -f WhisperShortcut || true
    
    echo "⏳ Waiting for app to fully close..."
    sleep 1
    
    echo "🚀 Starting WhisperShortcut application..."
    # Find the actual build path dynamically
    BUILD_PATH=$(find ~/Library/Developer/Xcode/DerivedData -name "WhisperShortcut.app" -path "*/Debug/*" 2>/dev/null | head -1)
    if [ -n "$BUILD_PATH" ]; then
        open "$BUILD_PATH"
    else
        echo "❌ Could not find WhisperShortcut.app in DerivedData. Please check the build output."
        exit 1
    fi
    
    echo "🎉 WhisperShortcut has been rebuilt and restarted!"
else
    echo "❌ Build failed! Please check the error messages above."
    exit 1
fi
