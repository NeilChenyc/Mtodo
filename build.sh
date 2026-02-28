#!/bin/bash

# MTodo Build Script
# Usage: ./build.sh

# 1. Setup paths
SCHEME="MTodo"
CONFIGURATION="Release"
BUILD_DIR="./.build_cache"
OUTPUT_DIR="./Dist"
APP_NAME="MTodo.app"

echo "🚀 Starting build for $SCHEME..."

# 2. Clean and Build using xcodebuild
# We use a custom derived data path to easily locate the product
xcodebuild -scheme "$SCHEME" \
    -configuration "$CONFIGURATION" \
    -derivedDataPath "$BUILD_DIR" \
    -destination 'platform=macOS' \
    clean build \
    -quiet

# 3. Check status and copy app
if [ $? -eq 0 ]; then
    echo "✅ Build Successful!"
    
    # Create output directory
    mkdir -p "$OUTPUT_DIR"
    
    # Find the app in the build cache (Release folder)
    SOURCE_APP="$BUILD_DIR/Build/Products/$CONFIGURATION/$APP_NAME"
    
    if [ -d "$SOURCE_APP" ]; then
        # Remove old version if exists
        rm -rf "$OUTPUT_DIR/$APP_NAME"
        
        # Copy to output
        cp -R "$SOURCE_APP" "$OUTPUT_DIR/"
        
        echo "📦 App packaged successfully!"
        echo "📍 Location: $OUTPUT_DIR/$APP_NAME"
        echo "💡 Tip: Drag this app to your 'Applications' folder to enable 'Launch at Login' features correctly."
        
        # Open the folder in Finder
        open "$OUTPUT_DIR"
    else
        echo "❌ Error: App file not found at $SOURCE_APP"
    fi
else
    echo "❌ Build Failed. Please check the errors above."
    exit 1
fi
