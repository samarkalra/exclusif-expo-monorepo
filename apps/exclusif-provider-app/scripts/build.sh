#!/bin/bash
# ─────────────────────────────────────────────────────────────
# Usage:
#   bash scripts/build.sh <flavor> <platform> [build_type]
#
# flavor     : dev | qa | stage | prod
# platform   : android | ios
# build_type : debug | release | bundle  (Android only, default: debug)
#
# Examples:
#   bash scripts/build.sh dev android debug
#   bash scripts/build.sh prod android bundle
#   bash scripts/build.sh qa ios
# ─────────────────────────────────────────────────────────────
set -e

FLAVOR=${1:-dev}
PLATFORM=${2:-android}
BUILD_TYPE=${3:-debug}

# ── Validate flavor ───────────────────────────────────────────
if [[ ! "$FLAVOR" =~ ^(dev|qa|stage|prod)$ ]]; then
  echo "❌ Invalid flavor: '$FLAVOR'. Use: dev | qa | stage | prod"
  exit 1
fi

# ── Validate platform ─────────────────────────────────────────
if [[ ! "$PLATFORM" =~ ^(android|ios)$ ]]; then
  echo "❌ Invalid platform: '$PLATFORM'. Use: android | ios"
  exit 1
fi

echo ""
echo "╔══════════════════════════════════════╗"
echo "  Flavor   : $FLAVOR"
echo "  Platform : $PLATFORM"
if [ "$PLATFORM" = "android" ]; then
echo "  Type     : $BUILD_TYPE"
fi
echo "╚══════════════════════════════════════╝"
echo ""

# ── Step 1: Prebuild ──────────────────────────────────────────
echo "▶ [1/2] Running expo prebuild for flavor: $FLAVOR ..."
APP_ENV=$FLAVOR npx expo prebuild --clean --platform $PLATFORM
echo "✅ Prebuild complete."
echo ""

# ── Step 2: Android build ─────────────────────────────────────
if [ "$PLATFORM" = "android" ]; then
  echo "▶ [2/2] Building Android ($BUILD_TYPE)..."
  cd android

  case $BUILD_TYPE in
    debug)
      ./gradlew assembleDebug
      echo ""
      echo "✅ Debug APK ready:"
      echo "   app/build/outputs/apk/debug/app-debug.apk"
      ;;
    release)
      ./gradlew assembleRelease
      echo ""
      echo "✅ Release APK ready:"
      echo "   app/build/outputs/apk/release/app-release.apk"
      ;;
    bundle)
      ./gradlew bundleRelease
      echo ""
      echo "✅ Release AAB ready:"
      echo "   app/build/outputs/bundle/release/app-release.aab"
      ;;
    *)
      echo "❌ Invalid build type: '$BUILD_TYPE'. Use: debug | release | bundle"
      exit 1
      ;;
  esac
fi

# ── Step 2: iOS build ─────────────────────────────────────────
if [ "$PLATFORM" = "ios" ]; then
  echo "▶ [2/2] Building iOS..."

  # Detect workspace name
  WORKSPACE_PATH=$(find ios -name "*.xcworkspace" -maxdepth 2 | head -1)
  if [ -z "$WORKSPACE_PATH" ]; then
    echo "▶ No .xcworkspace found. Running pod install first..."
    cd ios && pod install && cd ..
    WORKSPACE_PATH=$(find ios -name "*.xcworkspace" -maxdepth 2 | head -1)
  fi

  APP_NAME=$(basename "$WORKSPACE_PATH" .xcworkspace)
  ARCHIVE_PATH="ios/build/${APP_NAME}-${FLAVOR}.xcarchive"
  EXPORT_PATH="ios/build/output-${FLAVOR}"
  EXPORT_PLIST="ios/ExportOptions.plist"

  if [ ! -f "$EXPORT_PLIST" ]; then
    echo "❌ Missing: $EXPORT_PLIST"
    echo "   Please create ios/ExportOptions.plist with your team ID and export method."
    exit 1
  fi

  echo "   Workspace : $WORKSPACE_PATH"
  echo "   Scheme    : $APP_NAME"
  echo "   Archive   : $ARCHIVE_PATH"
  echo ""

  # Archive
  echo "▶ Archiving..."
  xcodebuild \
    -workspace "$WORKSPACE_PATH" \
    -scheme "$APP_NAME" \
    -configuration Release \
    -sdk iphoneos \
    -archivePath "$ARCHIVE_PATH" \
    archive | xcpretty 2>/dev/null || xcodebuild \
    -workspace "$WORKSPACE_PATH" \
    -scheme "$APP_NAME" \
    -configuration Release \
    -sdk iphoneos \
    -archivePath "$ARCHIVE_PATH" \
    archive

  # Export IPA
  echo "▶ Exporting IPA..."
  xcodebuild \
    -exportArchive \
    -archivePath "$ARCHIVE_PATH" \
    -exportOptionsPlist "$EXPORT_PLIST" \
    -exportPath "$EXPORT_PATH" | xcpretty 2>/dev/null || xcodebuild \
    -exportArchive \
    -archivePath "$ARCHIVE_PATH" \
    -exportOptionsPlist "$EXPORT_PLIST" \
    -exportPath "$EXPORT_PATH"

  echo ""
  echo "✅ IPA ready:"
  echo "   $EXPORT_PATH/${APP_NAME}.ipa"
fi

echo ""
echo "🎉 Build complete! Flavor: $FLAVOR | Platform: $PLATFORM"
