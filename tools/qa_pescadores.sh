#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
out="${PESCADORES_OUT:-$PWD/qa_out/pescadores}"
for avatar in "$@"; do
    export ROTA_AVATAR=$avatar COSTA_OUT="$out/$avatar" REDE_SLOT="$out/$avatar.json"
    mkdir -p "$COSTA_OUT"
    log="$out/$avatar.log"
    XDG_DATA_HOME="$(mktemp -d)" timeout 300 "${GODOT:-godot}" --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy --disable-vsync -s "$PWD/tools/rota_pescadores.gd" >"$log" 2>&1 || { tail -40 "$log"; exit 1; }
    if grep -E 'SCRIPT ERROR|ERROR:' "$log"; then exit 1; fi
    grep -Fx "PESCADORES_OK $avatar 45" "$log"
    test -s "$REDE_SLOT"
    python3 -B tools/auditar_pescadores.py "$out" "$avatar"
done
