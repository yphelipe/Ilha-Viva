#!/usr/bin/env bash
# Reproduz as vistas sem credenciais nem rede. Godot gráfico, DISPLAY ou xvfb.
set -euo pipefail
cd "$(dirname "$0")/.."
export GODOT_SILENCE_ROOT_WARNING=1
gd="${GODOT:-godot}"
out="${OUT58:-$PWD/qa_out/mm58}"
perfis=$(mktemp -d)
export COSTA_OUT="$out/passeio" VISTA49="$out/vistas"
mkdir -p "$out/log" "$COSTA_OUT" "$VISTA49"
prova() {
    local nome=$1 marco=$2
    shift 2
    local log="$out/log/$nome.log"
    XDG_DATA_HOME="$perfis/$nome" timeout 100 "$gd" --path godot "$@" >"$log" 2>&1 || { tail -30 "$log"; exit 1; }
    if grep -E 'SCRIPT ERROR|Parse Error|ERROR:' "$log" || ! grep -E "^$marco( |$)" "$log"; then
        tail -30 "$log"
        exit 1
    fi
}
for teste in ponta_costa memorias_lugar regioes_visuais sala_save flow_touch estacoes_mundo agenda_povoado mm12 mm12_id lucia_rotina correio memoria_presentes; do
    marco="${teste^^}_OK"
    if [[ $teste == flow_touch ]]; then marco=FLUXO_CONTROLES_OK; fi
    prova "$teste" "$marco" --headless -s "res://scripts/tests/${teste}_tests.gd"
done
prova hud_placas HUD_PLACAS_OK --headless -s "$PWD/tools/hud_placas_mm58.gd"
prova hud_mm36 HUD_MM36_OK --headless -s res://scripts/tests/hud_mm36_tests.gd
prova hud_leitura "HUD_LEITURA checks=[0-9]+ falhas=0" --headless -s res://scripts/tests/hud_leitura_tests.gd
args=(--rendering-driver opengl3 --audio-driver Dummy --disable-vsync)
for ROTA_AVATAR in masculino feminino; do
    export ROTA_AVATAR
    prova "passeio_$ROTA_AVATAR" "PASSEIO_MM58_OK $ROTA_AVATAR" "${args[@]}" --resolution 1170x540 -s "$PWD/tools/passeio_ponta_mm58.gd"
    for modo in base piloto; do
        export PLACA58=""
        if [[ $modo == piloto ]]; then PLACA58="$PWD/art_rejeitados/mm58/placa_ponta_mm58.png"; fi
        prova "placa_${ROTA_AVATAR}_$modo" PONTA58_OK "${args[@]}" --resolution 1152x648 -s "$PWD/tools/vistas_ponta_mm58.gd"
    done
done
export RINDO58="$PWD/art_candidatos/mm32/retrato_lucia_rindo_mm32.png"
for AMOSTRA58 in "$PWD"/art_*/mm58/*_mm58.png; do
    export AMOSTRA58
    nome=$(basename "$AMOSTRA58" .png)
    if [[ $nome == placa_ponta_mm58 ]]; then continue; fi
    prova "$nome" ENSAIO58_OK "${args[@]}" --resolution 1152x648 -s "$PWD/tools/ensaio_costa_mm58.gd"
done
test "$(find "$COSTA_OUT" -name '*.png' | wc -l)" -eq 12
test "$(find "$VISTA49" -name '*.png' | wc -l)" -eq 94
echo MM58_CENAS_OK
