#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
swiftc Sources/Settings.swift Tests/SettingsTests.swift -o build/settings-tests
build/settings-tests
scripts/build.sh
build/GlowKeys.app/Contents/MacOS/GlowKeys --check
python3 Tests/SiteTests.py
