# Protobuf Multi-Git Flutter Mobile Application

A Flutter-based mobile application that provides a user interface for the protobuf-multigit-poc project.

## Features

- Video selection and streaming
- Stream format selection (HLS, WebRTC, DASH)
- Like/Unlike functionality
- Real-time statistics display
- Timestamp integration
- Native mobile UI/UX

## Dependencies

- Flutter 3.10+
- Dart 3.0+
- gRPC for Dart
- Protocol buffer definitions from `protobuf-multigit-central-registry`
- Integration with `protobuf-multigit-media` and `protobuf-multigit-timestamp` services

## Development

```bash
# Install Flutter dependencies
flutter pub get

# Generate protobuf code
buf generate

# Run on device/emulator
flutter run
```

## Building

```bash
# Build APK for Android
flutter build apk

# Build for iOS (requires Xcode)
flutter build ios
```

## Configuration

The application connects to:
- Media service: `http://localhost:50052` (gRPC)
- Timestamp service: `http://localhost:50051` (gRPC)

Make sure both backend services are running before testing the mobile app.

## Code Generation

This repository uses buf to generate Dart code from the shared proto definitions in the `protobuf-multigit-central-registry` repository.
