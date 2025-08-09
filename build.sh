#!/bin/bash

# Build script for Flutter mobile app
set -e

echo "Building Flutter Mobile Application..."

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter is not installed. Please install Flutter first."
    exit 1
fi

# Install dependencies
echo "Getting Flutter dependencies..."
flutter pub get

# Generate protobuf code
echo "Generating protobuf code..."
buf generate

# Analyze code
echo "Analyzing Dart code..."
flutter analyze

echo "Build setup completed successfully!"
echo ""
echo "Development commands:"
echo "  flutter run                    # Run on connected device"
echo "  flutter run -d chrome          # Run in web browser"
echo "  flutter build apk              # Build Android APK"
echo "  flutter build ios              # Build iOS app (requires Xcode)"
