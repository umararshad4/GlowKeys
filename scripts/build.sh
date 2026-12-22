#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export MACOSX_DEPLOYMENT_TARGET=14.0
app=build/GlowKeys.app
mkdir -p "$app/Contents/"{MacOS,Resources}
cp Info.plist "$app/Contents/"
plutil -insert CFBundleShortVersionString -string "$(cat VERSION)" "$app/Contents/Info.plist"
plutil -replace CFBundleVersion -string "$(cat VERSION)" "$app/Contents/Info.plist"
cp Example.json site/themes.json "$app/Contents/Resources/"
cp site/previews/*.png "$app/Contents/Resources/"
clang -fobjc-arc -c Sources/Global.m -o build/Global.o
swiftc -O -import-objc-header Sources/Global.h build/Global.o Sources/*.swift -o "$app/Contents/MacOS/GlowKeys"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
