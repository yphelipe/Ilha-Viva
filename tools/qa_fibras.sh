#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
out="${FIBRAS_OUT:-$PWD/qa_out/fibras}"
mkdir -p "$out"
XDG_DATA_HOME="$(mktemp -d)" timeout 60 "${GODOT:-godot}" --headless --path godot -s "$PWD/tools/limites_fibras.gd" >"$out/limites-$1.log" 2>&1
grep -Fx 'FIBRAS_LIMITES_OK validos=14 invalidos=114 retomadas=8 passos=1200' "$out/limites-$1.log"
if grep -E 'SCRIPT ERROR|ERROR:' "$out/limites-$1.log"; then exit 1; fi
for avatar in "$@"; do
    export ROTA_AVATAR=$avatar COSTA_OUT="$out/$avatar" FIBRA_SLOT="$out/$avatar.json"
    mkdir -p "$COSTA_OUT"
    log="$out/$avatar.log"
    XDG_DATA_HOME="$(mktemp -d)" timeout 300 "${GODOT:-godot}" --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy --disable-vsync -s "$PWD/tools/rota_fibras.gd" >"$log" 2>&1 || { tail -40 "$log"; exit 1; }
    if grep -E 'SCRIPT ERROR|ERROR:' "$log"; then exit 1; fi
    grep -Fx "BAKO_OK $avatar poses=9 lados=2" "$log"
    grep -Fx "PONTE_OK $avatar" "$log"
    grep -Fx "FIBRAS_LIMITE_OK $avatar" "$log"
    grep -Fx "FIBRAS_OK $avatar 4 3" "$log"
    test -s "$FIBRA_SLOT"
    for foto in ponte bifurcacao vazio umido pronto kanto_0 bako_5 faixa kanto_8; do
        for n in 1 2; do test -s "$COSTA_OUT/${foto}_${n}x.png"; done
    done
done
