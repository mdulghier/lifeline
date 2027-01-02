#!/bin/bash
set -euo pipefail

export PATH="$HOME/.local/bin:$HOME/.blood/bin:/opt/homebrew/bin:$PATH"
# Blood's test runner links every exported callback, including on macOS.
# Stage one source set so UIKit exports only belong to the mobile target.
sources=$(mktemp -d "${DERIVED_FILE_DIR:-${TMPDIR:-/tmp}}/lifeline.XXXXXX")
trap 'rm -rf "$sources"' EXIT
cd "$(dirname "$0")/.."
mkdir "$sources/src"
cp package.blood package.lock "$sources/"
cp src/*.blood ios/src/*.blood "$sources/src/"
cd "$sources"
if [[ "${1:-}" == check ]]; then
    blood check
    blood lint --dead
    exit 0
fi

case "$PLATFORM_NAME" in
    iphoneos) target=ios-arm64 ;;
    iphonesimulator) target=ios-sim-arm64 ;;
    *) echo "error: Unsupported platform $PLATFORM_NAME"; exit 1 ;;
esac
mode=--dev
if [[ "$CONFIGURATION" == Release ]]; then mode=--release; fi
blood build lifeline "$mode" --emit staticlib --target "$target" \
    --emit-header "$DERIVED_FILE_DIR/lifeline.h" -o "$DERIVED_FILE_DIR/libLifeline.a"
# Make only the UIKit callback entry points visible to the Objective-C runtime.
{
    echo _main
    sed -nE 's/^extern [^ ]+ (lifeline_[a-z_]+)\(.*/_\1/p' "$DERIVED_FILE_DIR/lifeline.h"
} > "$DERIVED_FILE_DIR/exports.txt"

# A target with no C or Swift compile phase needs its own link step.
triple="arm64-apple-ios${IPHONEOS_DEPLOYMENT_TARGET}"
set --
if [[ "$PLATFORM_NAME" == iphonesimulator ]]; then
    triple+="-simulator"
    # Simulator Keychain checks the application identifier embedded by ld.
    if [[ -n "${LD_ENTITLEMENTS_SECTION:-}" ]]; then
        set -- "-Wl,-sectcreate,__TEXT,__entitlements,$LD_ENTITLEMENTS_SECTION" \
               "-Wl,-sectcreate,__TEXT,__ents_der,$LD_ENTITLEMENTS_SECTION_DER"
    fi
fi
xcrun clang "$@" -target "$triple" -isysroot "$SDKROOT" \
    -Wl,-alias,_lifeline_main,_main -Wl,-u,_lifeline_main -Wl,-dead_strip \
    -Wl,-force_load,"$DERIVED_FILE_DIR/libLifeline.a" \
    -Wl,-exported_symbols_list,"$DERIVED_FILE_DIR/exports.txt" \
    -framework UIKit -framework Foundation -framework CoreFoundation -framework Security \
    -framework QuartzCore -framework CoreGraphics -framework ImageIO -framework Vision \
    -framework AVFoundation -framework CoreMedia -framework CFNetwork \
    -o "$TARGET_BUILD_DIR/$EXECUTABLE_PATH"
