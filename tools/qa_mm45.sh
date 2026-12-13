#!/usr/bin/env bash
# Godot 4.6.3 com DISPLAY disponível. Cada cena usa um save independente.
set -euo pipefail
: "${GODOT:=godot}"
out="${QA45_OUT:-$PWD/qa_out/mm45}"
dados="$(mktemp -d)"
mkdir -p "$out"/{costa,guia,vistas}
export GUIA_MM45_OUT="$out/guia" COSTA_OUT="$out/costa" VISTA45="$out/vistas"

provar() {
    local caso="$1" marca="$2" tamanho="${3:-1152x648}"
    local log="$out/$caso-${ROTA_AVATAR:-ilha}.log"
    export XDG_DATA_HOME="$dados/$caso-${ROTA_AVATAR:-ilha}"
    mkdir -p "$XDG_DATA_HOME"
    timeout 190 "$GODOT" --path godot --resolution "$tamanho" --rendering-driver opengl3 \
        --audio-driver Dummy --disable-vsync -s "$PWD/tools/$caso.gd" 2>&1 | tee "$log"
    if grep -E 'SCRIPT ERROR|Parse Error|Compile Error|ERROR:' "$log"; then exit 1; fi
    grep -q "^$marca" "$log"
}

provar derivar_pomar1_mm45 DERIVADOS_POMAR1_OK
provar patio_mm45 PATIO_MM45_OK
provar viveiro_estado_mm45 VIVEIRO_ESTADO_MM45_OK
provar rota_mm45j ROTA_MM45J_OK
provar horta_mm45 HORTA_MM45_OK
grep -qx EMENDA_MM45_OK "$out/horta_mm45-ilha.log"
provar lagoa_mm45 LAGOA_MM45_OK
provar guia_mm45 GUIA_MM45_OK
provar base_costa_mm39 'BASE_COSTA_FIM falhas=0'
provar ilhas_guia_mm39 'ILHAS_GUIA total=5'
provar vistas_mm45 VISTAS_MM45_OK
export MARCO45="$out/marco"
mkdir -p "$MARCO45"
provar comparar_costa_mm45 MARCO_MM45_OK
for cena in entrada horta lagoa chuva noite gelo volta; do
    for zoom in 1 2; do test -s "$VISTA45/${cena}_${zoom}x.png"; done
done
export MARES_OUT="$out/mares" VISTA47="$out/vista47" GUIA_MM47_OUT="$out/guia47"
mkdir -p "$MARES_OUT" "$VISTA47" "$GUIA_MM47_OUT"
provar legado_mm47 LEGADO_MM47_OK
provar rotina_mares_mm47 ROTINA_MARES_MM47_OK
provar mares_estado_mm47 MARES_ESTADO_MM47_OK
provar guia_mm47 GUIA_MM47_OK
grep -qx PANELA_MM47_OK "$out/guia_mm47-ilha.log"
provar vistas_mm47 VISTAS_MM47_OK
grep -qx GUIA_SECADOR_OK "$out/guia_mm47-ilha.log"
export VISTA48="$out/secador"
mkdir -p "$VISTA48"
provar vistas_mm48 VISTAS_MM48_OK
for cena in inicio base livre milho noite racao laranja adubo depois; do
    for zoom in 1 2; do test -s "$VISTA48/${cena}_${zoom}x.png"; done
done
for caso in secador seroes; do
    export XDG_DATA_HOME="$dados/$caso"
    mkdir -p "$XDG_DATA_HOME"
    timeout 100 "$GODOT" --headless --path godot -s "res://scripts/tests/${caso}_tests.gd" 2>&1 | tee "$out/$caso.log"
    grep -Eq "^${caso^^}_MM48 .+ falhas=0$" "$out/$caso.log"
    if grep -E 'SCRIPT ERROR|ERROR:' "$out/$caso.log"; then exit 1; fi
done
for pessoa in feminino masculino; do
    export ROTA_AVATAR="$pessoa"
    provar rota_mm47 "ROTA_MM47_OK $pessoa " 1170x540
    grep -q '^MARES_PESCA_OK ' "$out/rota_mm47-$pessoa.log"
    provar volta_mm45 "PESCA_MM45_OK $pessoa " 1170x540
    grep -qx "AMANHECER_MM42_OK $pessoa dia=69 ovos=2" "$out/volta_mm45-$pessoa.log"
    provar costa_mm45 "COSTA_MM45_OK $pessoa " 1170x540
    grep -q '^BARRA_OK ' "$out/costa_mm45-$pessoa.log"
done

# Uma abertura controlada do Diário, seis registros e retomada das canções.
export XDG_DATA_HOME="$dados/cancoes"
mkdir -p "$XDG_DATA_HOME"
timeout 90 "$GODOT" --headless --path godot -s res://scripts/tests/cancoes_mm46_tests.gd 2>&1 | tee "$out/cancoes.log"
grep -qx CANCOES_MM46_OK "$out/cancoes.log"
if grep -E 'SCRIPT ERROR|Parse Error|Compile Error|ERROR:' "$out/cancoes.log"; then exit 1; fi
