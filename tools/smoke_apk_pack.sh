#!/usr/bin/env bash
# Executa os recursos reais do APK em diretório isolado, com o Godot Linux.
# Não prova o driver Android; detecta dependencias excluidas antes de liberar o pacote.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APK="$(realpath "$1")"
OUT="$(realpath -m "$2")"
mkdir -p "$OUT"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
python "$ROOT/tools/check_apk_boot.py" "$APK" --pack "$TMP/game.zip" | tee "$OUT/apk-assets.json"
mkdir -p "$TMP/empty" "$TMP/data" "$TMP/config" "$TMP/cache"
cd "$TMP/empty"
export XDG_DATA_HOME="$TMP/data" XDG_CONFIG_HOME="$TMP/config" XDG_CACHE_HOME="$TMP/cache"
timeout 90 xvfb-run -a -s "-screen 0 1170x540x24" "$GODOT" --main-pack "$TMP/game.zip" --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -- --boot-smoke "--boot-smoke-out=$OUT/boot.png" 2>&1 | tee "$OUT/boot.log"
grep -F 'ILHA_VIVA_BOOT_READY|criacao' "$OUT/boot.log"
grep -F 'ILHA_VIVA_BOOT_FRAME' "$OUT/boot.log"
if grep -E 'SCRIPT ERROR|Parse Error|Compile Error|^ERROR:' "$OUT/boot.log"; then exit 1; fi
test -s "$OUT/boot.png"
python "$ROOT/tools/check_boot_imagem.py" "$OUT/boot.png"
echo APK_PACK_BOOT_OK
