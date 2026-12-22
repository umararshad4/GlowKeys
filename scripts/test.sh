#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
swiftc Sources/Settings.swift Tests/SettingsTests.swift -o build/settings-tests
build/settings-tests
swiftc Sources/IdleRefresh.swift Tests/IdleTests.swift -o build/idle-tests
build/idle-tests
clang -fobjc-arc -framework AppKit Tests/KeyboardTests.m -o build/keyboard-tests
build/keyboard-tests
scripts/build.sh
build/GlowKeys.app/Contents/MacOS/GlowKeys --check
python3 Tests/SiteTests.py
