#!/usr/bin/env bash
# Renders Design/AppIcon.svg into the asset catalog. Needs rsvg-convert (brew install librsvg).
set -euo pipefail
cd "$(dirname "$0")/.."

iconset=App/Assets.xcassets/AppIcon.appiconset
mkdir -p "$iconset"
for size in 16 32 64 128 256 512 1024; do
  rsvg-convert -w "$size" -h "$size" Design/AppIcon.svg -o "$iconset/icon-$size.png"
done
