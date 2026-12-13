#!/bin/bash
set -eu
cd "$(dirname "$0")"
export HOME="$PWD/home" DISPLAY="${DISPLAY:-:93}"
mkdir -p "$HOME"
for rodada in "$@";do
    versao="${rodada:0:4}"
    export XDG_DATA_HOME="$PWD/dados/$rodada"
    mkdir -p "$XDG_DATA_HOME"
    if [[ "$rodada" = *gl* ]];then
        modo=(--rendering-driver opengl3)
    else
        modo=(--headless)
    fi
    echo "$rodada"
    timeout 50 nice -n 5 "${GODOT:-/tmp/mm28/godot}" --path "$PWD/$versao" --resolution 1170x540 "${modo[@]}" --audio-driver Dummy --disable-vsync -s "$PWD/custo.gd" >"$rodada.log" 2>&1
    grep -q '^MEDICAO_OK' "$rodada.log"
    if grep -E 'SCRIPT ERROR|Parse Error|Compile Error|ERROR:' "$rodada.log";then exit 1;fi
done
