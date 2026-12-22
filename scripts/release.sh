#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(cat VERSION)
number='(0|[1-9][0-9]*)'
pattern="^${number}\\.${number}\\.${number}$"
[[ $version =~ $pattern && ${1:-} == "v$version" ]] || { echo "Expected tag v$version and a valid SemVer VERSION" >&2; exit 1; }
mkdir -p build
awk -v v="$version" '
  /^## / { printing=($2==v); if(printing) matches++; next }
  printing { print; if (/^- /) bullets++ }
  END { if (matches!=1 || !bullets) exit 1 }
' CHANGELOG.md > build/notes.md || { echo "Add one changelog section for $version with bullet points" >&2; exit 1; }
[[ ${2:-} == --check ]] && exit 0
[[ $(uname -m) == arm64 ]] || { echo "Package on an Apple silicon Mac"; exit 1; }
scripts/test.sh
cd build
archive="GlowKeys-$version-arm64.zip"
ditto -c -k --keepParent GlowKeys.app "$archive"
shasum -a 256 "$archive" > "$archive.sha256"
shasum -a 256 -c "$archive.sha256"
