#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
clang -fobjc-arc -c Sources/Global.m -o build/Global.o
swiftc -D DEMO -import-objc-header Sources/Global.h build/Global.o Sources/*.swift Tests/Demo.swift -o build/demo
cp Example.json site/themes.json build/
build/demo
ffmpeg -loglevel error -y -framerate 12 -i build/frame%d.png -filter_complex 'trim=end_frame=88,scale=1506:45:flags=lanczos,split[a][b];[a]palettegen[p];[b][p]paletteuse=dither=bayer' -loop 0 docs/flight.gif
cp build/frame88.png docs/widgets.png
