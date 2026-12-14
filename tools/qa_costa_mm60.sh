#!/usr/bin/env bash
# Reproduz as vistas sem credenciais nem rede. Godot gráfico, DISPLAY ou xvfb.
set -euo pipefail
cd "$(dirname "$0")/.."
export GODOT_SILENCE_ROOT_WARNING=1
gd="${GODOT:-godot}"
out="${OUT60:-$PWD/qa_out/mm60}"
perfis=$(mktemp -d)
export COSTA_OUT="$out/passeio" VISTA49="$out/vistas"
mkdir -p "$out/log" "$COSTA_OUT" "$VISTA49"
prova() {
    local nome=$1 marco=$2
    shift 2
    local log="$out/log/$nome.log"
    XDG_DATA_HOME="$perfis/$nome" timeout 210 "$gd" --path godot "$@" >"$log" 2>&1 || { tail -30 "$log"; exit 1; }
    if grep -E 'SCRIPT ERROR|Parse Error|ERROR:' "$log" || ! grep -E "^$marco( |$)" "$log"; then
        tail -30 "$log"
        exit 1
    fi
}
for teste in apoio_cenario vigia ui mata_baobas ponta_costa memorias_lugar regioes_visuais sala_save flow_touch estacoes_mundo agenda_povoado mm12 mm12_id lucia_rotina correio memoria_presentes; do
    marco="${teste^^}_OK"
    if [[ $teste == ui ]]; then marco=UI_TESTES_OK; fi
    if [[ $teste == flow_touch ]]; then marco=FLUXO_CONTROLES_OK; fi
    prova "$teste" "$marco" --headless -s "res://scripts/tests/${teste}_tests.gd"
done
prova restinga_g1 RESTINGA_G1_OK --headless -s "$PWD/tools/restinga_g1.gd"
prova placas_restinga_g1 PLACAS_RESTINGA_G1_OK --headless -s "$PWD/tools/placas_restinga_g1.gd"
prova hud_placas HUD_PLACAS_OK --headless -s "$PWD/tools/hud_placas_mm58.gd"
prova hud_mm36 HUD_MM36_OK --headless -s res://scripts/tests/hud_mm36_tests.gd
prova hud_leitura "HUD_LEITURA checks=[0-9]+ falhas=0" --headless -s res://scripts/tests/hud_leitura_tests.gd
args=(--rendering-driver opengl3 --audio-driver Dummy --disable-vsync --resolution 1170x540)
for ROTA_AVATAR in masculino feminino; do
    export ROTA_AVATAR
    prova "vigia_$ROTA_AVATAR" "ROTA60_OK $ROTA_AVATAR" "${args[@]}" -s "$PWD/tools/rota_costa_mm60.gd"
    prova "passeio_$ROTA_AVATAR" "PASSEIO_MM58_OK $ROTA_AVATAR" "${args[@]}" -s "$PWD/tools/passeio_ponta_mm58.gd"
    prova "portoes_$ROTA_AVATAR" PORTOES_OK "${args[@]}" -s "$PWD/tools/passagens_mm60.gd"
done
prova gestos GESTOS60_OK "${args[@]}" -s "$PWD/tools/gestos_mm60.gd"
prova vistas COSTA60_OK "${args[@]}" -s "$PWD/tools/vistas_costa_mm60.gd"
prova habitats HABITATS_OK "${args[@]}" -s "$PWD/tools/habitats_mm60.gd"
echo COSTA_VIVA_OK
