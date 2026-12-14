#!/usr/bin/env bash
# Godot importado. Um perfil por processo e um marcador por ensaio.
set -euo pipefail
cd "$(dirname "$0")/.."
export GODOT_SILENCE_ROOT_WARNING=1
gd="${GODOT:-godot}"
out="${OUT_G2B:-$PWD/qa_out/g2b}"
perfis=$(mktemp -d)
mkdir -p "$out"
prova() {
    local nome=$1 marco=$2
    shift 2
    local log="$out/$nome.log"
    if ! XDG_DATA_HOME="$perfis/$nome" timeout 360 "$gd" --path godot "$@" >"$log" 2>&1 ||
        grep -E 'SCRIPT ERROR|ERROR:' "$log" || ! grep -E "^$marco( |$)" "$log"; then
        tail -45 "$log"
        exit 1
    fi
}
args=(--resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy --disable-vsync)
rota() {
    export ROTA_AVATAR=$1 COSTA_OUT="$out/$1"
    mkdir -p "$COSTA_OUT"
    prova "rota_$1" "QUADRA_G2B_OK $1" "${args[@]}" -s "$PWD/tools/rota_quadra_g2b.gd"
}
cabo() {
    export ROTA_AVATAR=$1 COSTA_OUT="$out/cabo_$1"
    mkdir -p "$COSTA_OUT"
    prova "cabo_$1" "CABO_OK $1" "${args[@]}" -s "$PWD/tools/rota_cabo.gd"
}
if [[ -n "${CABO_SLOT:-}" ]]; then
    cabo feminino
    test -s "$CABO_SLOT"
    exit 0
fi
oficio() {
    export ROTA_AVATAR=$1 COSTA_OUT="$out/oficio_$1"
    mkdir -p "$COSTA_OUT"
    prova "oficio_$1" "OFICIO_OK $1" "${args[@]}" -s "$PWD/tools/rota_oficio.gd"
}
if [[ -n "${OFICIO_SLOT:-}" ]]; then
    oficio feminino
    test -s "$OFICIO_SLOT"
    exit 0
fi
tinturaria() {
    export ROTA_AVATAR=$1 COSTA_OUT="$out/tinturaria_$1${TINTA_MODO:+_$TINTA_MODO}"
    mkdir -p "$COSTA_OUT"
    prova "tinturaria_$1${TINTA_MODO:+_$TINTA_MODO}" "TINTURA_OK $1" "${args[@]}" -s "$PWD/tools/rota_tinturaria.gd"
}
if [[ -n "${TINTURA_SLOT:-}" ]]; then
    tinturaria feminino
    test -s "$TINTURA_SLOT"
    exit 0
fi
if [[ -n "${G2B_SLOT:-}" ]]; then
    # A prova Android recebe a própria partida de desktop, sem editar o JSON.
    rota feminino
    test -s "$G2B_SLOT"
    exit 0
fi
for teste in circulacao_vila vigia; do
    prova "$teste" "${teste^^}_OK" --headless -s "res://scripts/tests/${teste}_tests.gd"
done
rota feminino
rota masculino
cabo feminino
cabo masculino
oficio feminino
oficio masculino
TINTURA_SLOT="$(realpath "$out")/faixa.json" tinturaria feminino
tinturaria masculino
TINTA_MODO=historia tinturaria masculino
SLOT_FAIXA="$(realpath "$out")/faixa.json" prova marcha_tinta MARCHA_KANTO_OK "${args[@]}" -s "$PWD/tools/marcha_tinturaria.gd"
for avatar in feminino masculino; do
    ROTA_AVATAR="$avatar" COSTA_OUT="$out/$avatar" prova "tramas_$avatar" "TRAMAS_OK $avatar" "${args[@]}" -s "$PWD/tools/rota_tramas.gd"
done
mkdir -p "$out/restinga"
COSTA_OUT="$out/restinga" prova restinga RESTINGA_OK "${args[@]}" -s "$PWD/tools/rota_restinga.gd"
prova sombras SOMBRAS_CABO_OK "${args[@]}" -s "$PWD/tools/sombras_cabo.gd"
prova limites LIMITES_TRAMAS_OK --headless -s "$PWD/tools/limites_tramas.gd"
G2B_ENCOMENDA=1 ROTA_AVATAR=feminino COSTA_OUT="" prova encomenda "QUADRA_G2B_OK feminino" "${args[@]}" -s "$PWD/tools/rota_quadra_g2b.gd"
export VISTA49="$out/vistas"
mkdir -p "$VISTA49"
prova vistas VISTAS_G2B_OK "${args[@]}" -s "$PWD/tools/vistas_quadra_g2b.gd"
export COSTA_OUT="$out/hud"
mkdir -p "$COSTA_OUT"
prova hud VILA_HUD_OK "${args[@]}" -s "$PWD/tools/vila_hud.gd"
echo QUADRA_COMPLETA_OK
