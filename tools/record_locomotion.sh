#!/usr/bin/env bash
# Records one real-engine locomotion video per species (stage scene, Movie Maker).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
OUT="${OUT:-$ROOT/dist/video}"; mkdir -p "$OUT"
export GODOT_SILENCE_ROOT_WARNING=1
"$GODOT" --headless --editor --path godot --import --quit >/dev/null 2>&1 || true
for kind in fox rabbit cow hen rooster squirrel; do
  LIBGL_ALWAYS_SOFTWARE=1 timeout 400 xvfb-run -a "$GODOT" --path godot res://scenes/stage.tscn --rendering-method gl_compatibility \
    --write-movie "$OUT/stage_$kind.avi" --fixed-fps 30 -- --kind=$kind > "$OUT/stage_$kind.log" 2>&1
  grep -q STAGE_OK "$OUT/stage_$kind.log"
  ffmpeg -y -loglevel error -i "$OUT/stage_$kind.avi" -vf "scale=640:-2:flags=neighbor" -c:v libx264 -pix_fmt yuv420p -crf 24 "$OUT/locomocao_$kind.mp4"
  rm -f "$OUT/stage_$kind.avi"
done
echo LOCOMOTION_VIDEOS_OK
