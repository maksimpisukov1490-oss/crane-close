#!/usr/bin/env bash
# Делает спрайт-лист взрыва из зелёного видео (chroma key).
# Использование: tools/make_boom.sh /путь/к/взрыв.mov
# Ожидается ролик 3840x2160; при другом размере поправь crop ниже.
set -euo pipefail

video="${1:?укажи видео}"
here="$(cd "$(dirname "$0")" && pwd)"
out="$here/../assets/boom.png"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

ffmpeg -v error -ss 0.3 -t 1.8 -i "$video" \
    -vf "fps=20,crop=2400:2000:720:80,scale=400:333,chromakey=0x00ff00:0.10:0.02,despill" \
    -pix_fmt rgba "$tmp/f%03d.png"

montage "$tmp"/f*.png -tile 6x6 -geometry 400x333+0+0 -background none "$out"
echo "готово: $out"
