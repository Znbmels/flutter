#!/bin/bash
# Script to clean extended attributes before building iOS app

set -e

echo "Cleaning extended attributes from Flutter framework..."

# Clean attributes from build directory
if [ -d "build/ios" ]; then
  find build/ios -name "Flutter.framework" -type d -exec xattr -cr {} \; 2>/dev/null || true
fi

# Clean attributes from Flutter SDK
if [ -d "/opt/homebrew/share/flutter" ]; then
  find /opt/homebrew/share/flutter -name "Flutter.framework" -type d -exec xattr -cr {} \; 2>/dev/null || true
fi

# Clean attributes from pub cache
if [ -d "$HOME/.pub-cache" ]; then
  find "$HOME/.pub-cache" -name "Flutter.framework" -type d -exec xattr -cr {} \; 2>/dev/null || true
fi

echo "Cleaning Flutter build..."
flutter clean

echo "Building iOS app for simulator..."
flutter build ios --simulator


