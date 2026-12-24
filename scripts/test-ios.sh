#!/bin/bash
set -euo pipefail

# Use the built XCFramework the way apps do: from a Swift package and from a Flutter app, in an iOS simulator.
# Run scripts/build-xcframework.sh first.
#
# Usage: ./scripts/test-ios.sh swift|flutter

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
XCFRAMEWORK="$ROOT_DIR/artifacts/ios/TagDataTranslation.xcframework"
WORK_DIR="$(mktemp -d)"
SIMULATOR="$(xcrun simctl list devices available --json | python3 -c '
import json, sys
devices = json.load(sys.stdin)["devices"]
phones = [d["udid"] for runtime in sorted(devices) if "iOS" in runtime for d in devices[runtime] if d["name"].startswith("iPhone")]
print(phones[-1])')"

case "$1" in
swift)
    cp -R "$ROOT_DIR/sdk/swift/." "$WORK_DIR"
    cp -R "$XCFRAMEWORK" "$WORK_DIR/"
    cd "$WORK_DIR"
    # use the library that was just built instead of the released one
    python3 "$SCRIPT_DIR/use-local-xcframework.py" Package.swift
    xcodebuild test -scheme TagDataTranslation -destination "platform=iOS Simulator,id=$SIMULATOR"
    # a release build for a device cannot run here, but it must link
    xcodebuild build -scheme TagDataTranslation -configuration Release -destination "generic/platform=iOS"
    ;;
flutter)
    cp -R "$ROOT_DIR/sdk/flutter/tag_data_translation/." "$WORK_DIR"
    rm -rf "$WORK_DIR/ios/Frameworks"
    mkdir -p "$WORK_DIR/ios/Frameworks"
    cp -R "$XCFRAMEWORK" "$WORK_DIR/ios/Frameworks/"
    cd "$WORK_DIR/example"
    flutter create --platforms=ios --org nl.mimasu --project-name tag_data_translation_example .
    xcrun simctl bootstatus "$SIMULATOR" -b
    # start the app directly: "flutter test" waits forever when it misses the simulator's connection message
    APP_ID="nl.mimasu.tagDataTranslationExample"
    # flutter also builds for intel simulators here, which the engine does not support
    FLUTTER_XCODE_ARCHS=arm64 flutter build ios --simulator --debug -t engine_check/main.dart
    xcrun simctl install "$SIMULATOR" build/ios/iphonesimulator/Runner.app
    DATA="$(xcrun simctl get_app_container "$SIMULATOR" "$APP_ID" data)"
    xcrun simctl launch "$SIMULATOR" "$APP_ID"
    for _ in $(seq 1 90); do
        RESULT="$(find "$DATA" -name engine_check.txt)"
        [ -n "$RESULT" ] && break
        sleep 2
    done
    if [ -z "$RESULT" ]; then
        echo "ERROR: the app gave no result within 3 minutes"
        xcrun simctl spawn "$SIMULATOR" log show --last 5m --predicate 'process == "Runner"' | tail -40
        exit 1
    fi
    cat "$RESULT"
    grep -q "^RESULT passed$" "$RESULT"
    # release builds strip symbols, but dart:ffi still has to find these functions
    flutter build ios --release --no-codesign
    LIBRARY="build/ios/iphoneos/Runner.app/Frameworks/tag_data_translation.framework/tag_data_translation"
    [ "$(nm -gU "$LIBRARY" | grep -c ' _tdt_')" = 5 ]
    echo "The release build exports all engine functions"
    ;;
*)
    echo "Usage: $0 swift|flutter"
    exit 1
    ;;
esac
