#!/usr/bin/env bash
# M05 local equivalent of .github/workflows/godot-native.yml (used when CI is unavailable).
# Requires: GODOT (4.6.3 binary), CHROMIUM_PATH, xvfb-run, ffmpeg; for APK also the
# Android SDK/JDK configured in Godot editor settings and the debug keystore env vars.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
OUT="${OUT:-$ROOT/dist}"; mkdir -p "$OUT/capturas" "$OUT/video" "$OUT/logs"
export GODOT_SILENCE_ROOT_WARNING=1
python tools/import_campo20_godot.py
python tools/export_m04_fixtures.py
python tools/animal_rig.py
python tools/animal_sets.py
python tools/world_art.py
python tools/paisagem_props.py
python tools/paisagem_ground.py
"$GODOT" --headless --editor --path godot --import --quit > "$OUT/logs/import.log" 2>&1 || true
! grep -E 'SCRIPT ERROR|Parse Error' "$OUT/logs/import.log"
timeout 900 "$GODOT" --headless --path godot -s res://scripts/tests/run_tests.gd > "$OUT/logs/tests.log" 2>&1
grep -q M04_TESTS_OK "$OUT/logs/tests.log"
timeout 120 "$GODOT" --headless --path godot -- --smoke > "$OUT/logs/smoke.log" 2>&1
grep -q M04_SMOKE_OK "$OUT/logs/smoke.log"
! grep -E 'SCRIPT ERROR|Parse Error' "$OUT/logs/smoke.log"
timeout 400 "$GODOT" --headless --fixed-fps 60 --path godot -s res://scripts/tests/gait_tests.gd > "$OUT/logs/gait.log" 2>&1
grep -q M05_GAIT_OK "$OUT/logs/gait.log"
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/campaign_tests.gd > "$OUT/logs/campaign.log" 2>&1
grep -q M06_CAMPAIGN_OK "$OUT/logs/campaign.log"
timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/appearance_tests.gd > "$OUT/logs/appearance.log" 2>&1
grep -q M06_APPEARANCE_OK "$OUT/logs/appearance.log"
timeout 400 "$GODOT" --headless --fixed-fps 60 --path godot -s res://scripts/tests/hero_tests.gd > "$OUT/logs/hero.log" 2>&1
grep -q M06_HERO_OK "$OUT/logs/hero.log"
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/progress_tests.gd > "$OUT/logs/progress.log" 2>&1
grep -q M06_PROGRESS_OK "$OUT/logs/progress.log"
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/pesca_tests.gd > "$OUT/logs/pesca.log" 2>&1
grep -q M09_PESCA_OK "$OUT/logs/pesca.log"
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/pecuaria_tests.gd > "$OUT/logs/pecuaria.log" 2>&1
grep -q M09_PECUARIA_OK "$OUT/logs/pecuaria.log"
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/chocar_tests.gd > "$OUT/logs/chocar.log" 2>&1
grep -q M09_CHOCAR_OK "$OUT/logs/chocar.log"
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/escala_tests.gd > "$OUT/logs/escala.log" 2>&1
grep -q M09_ESCALA_OK "$OUT/logs/escala.log"
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/social_tests.gd > "$OUT/logs/social.log" 2>&1
grep -q M10_SOCIAL_OK "$OUT/logs/social.log"
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/agua_tests.gd > "$OUT/logs/agua.log" 2>&1
grep -q M10_AGUA_OK "$OUT/logs/agua.log"
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/encomendas_tests.gd > "$OUT/logs/encomendas.log" 2>&1
grep -q M11_ENCOMENDAS_OK "$OUT/logs/encomendas.log"
timeout 900 "$GODOT" --headless --path godot -s res://scripts/tests/longa_tests.gd > "$OUT/logs/longa.log" 2>&1
grep -q M11_LONGA_OK "$OUT/logs/longa.log"
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/solo_tests.gd > "$OUT/logs/solo.log" 2>&1
grep -q M12_SOLO_OK "$OUT/logs/solo.log"
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/ambiente_tests.gd > "$OUT/logs/ambiente.log" 2>&1
grep -q M12_AMBIENTE_OK "$OUT/logs/ambiente.log"
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/audio_tests.gd > "$OUT/logs/audio.log" 2>&1
grep -q M12_AUDIO_OK "$OUT/logs/audio.log"
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/fogo_tests.gd > "$OUT/logs/fogo.log" 2>&1
grep -q M13_FOGO_OK "$OUT/logs/fogo.log"
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/oportunidades_tests.gd > "$OUT/logs/oportunidades.log" 2>&1
grep -q M13_OPORTUNIDADES_OK "$OUT/logs/oportunidades.log"
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/mundo_vivo_tests.gd > "$OUT/logs/mundo_vivo.log" 2>&1
grep -q M09_MUNDO_VIVO_OK "$OUT/logs/mundo_vivo.log"
timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/servicos_tests.gd > "$OUT/logs/servicos.log" 2>&1
grep -q M08_SERVICOS_OK "$OUT/logs/servicos.log"
timeout 200 "$GODOT" --headless --path godot -s res://scripts/tests/acoes_tests.gd > "$OUT/logs/acoes.log" 2>&1
grep -q M08_ACOES_OK "$OUT/logs/acoes.log"
timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/ia_tests.gd > "$OUT/logs/ia.log" 2>&1
grep -q M08_IA_OK "$OUT/logs/ia.log"
timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/estados_tests.gd > "$OUT/logs/estados.log" 2>&1
grep -q M07_ESTADOS_OK "$OUT/logs/estados.log"
timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/cutscene_tests.gd > "$OUT/logs/cutscene.log" 2>&1
grep -q M07_CUTSCENES_OK "$OUT/logs/cutscene.log"
timeout 180 "$GODOT" --headless --path godot -- --smoke --campaign > "$OUT/logs/smoke_m06.log" 2>&1
grep -q M06_SMOKE_OK "$OUT/logs/smoke_m06.log"
rm -f "$OUT"/capturas/*.png
LIBGL_ALWAYS_SOFTWARE=1 timeout 400 xvfb-run -a "$GODOT" --path godot --rendering-method gl_compatibility -- --capture-dir="$OUT/capturas" > "$OUT/logs/capture.log" 2>&1
grep -q M04_CAPTURE_OK "$OUT/logs/capture.log"
LIBGL_ALWAYS_SOFTWARE=1 timeout 1200 xvfb-run -a "$GODOT" --path godot --rendering-method gl_compatibility --write-movie "$OUT/video/m04.avi" --fixed-fps 30 -- --video > "$OUT/logs/video.log" 2>&1
grep -q M04_VIDEO_OK "$OUT/logs/video.log"
ffmpeg -y -loglevel error -i "$OUT/video/m04.avi" -vf "scale=960:-2:flags=neighbor" -c:v libx264 -pix_fmt yuv420p -crf 23 "$OUT/video/Ilha_Viva_M05_demo.mp4"
rm -f "$OUT/video/m04.avi"
if [ -n "${GODOT_ANDROID_KEYSTORE_DEBUG_PATH:-}" ]; then
  timeout 900 "$GODOT" --headless --path godot --export-debug Android "$OUT/Ilha_Viva_M05.apk" > "$OUT/logs/export.log" 2>&1
  test -s "$OUT/Ilha_Viva_M05.apk"
fi
OUT="$OUT/video" tools/record_locomotion.sh
(cd "$ROOT" && rm -f "$OUT/Ilha_Viva_Godot_M05.zip" && zip -qr "$OUT/Ilha_Viva_Godot_M05.zip" godot -x 'godot/.godot/*' 'godot/build/*' 'godot/data/*')
echo M05_PIPELINE_OK
