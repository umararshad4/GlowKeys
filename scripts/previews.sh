#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
scripts/demo.sh
mkdir -p site/previews
rm -f site/previews/*.png site/previews/*.mp4
count=$(python3 -c 'import json; print(len(json.load(open("site/themes.json"))))')
for ((i = 0; i < count; i++)); do
  build/demo preview "$i"
  cp build/frame40.png "site/previews/$i.png"
  ffmpeg -y -loglevel error -framerate 24 -i build/frame%d.png -frames:v 144 -pix_fmt yuv420p -crf 19 -movflags +faststart "site/previews/$i.mp4"
done
echo "Rendered $count previews at 24 fps."
