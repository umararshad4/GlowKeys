#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
scripts/demo.sh
mkdir -p site/previews
for i in {0..23}; do
  build/demo "$i"
  cp build/frame28.png "site/previews/$i.png"
  ffmpeg -y -loglevel error -framerate 12 -i build/frame%d.png -frames:v 72 -pix_fmt yuv420p -crf 19 -movflags +faststart "site/previews/$i.mp4"
done
