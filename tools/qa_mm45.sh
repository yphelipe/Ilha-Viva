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

# MM53. A visita inclui a casa em dois formatos de tela, dois dias de
# rega, cancelamento do toque, independência dos vasos e gravações.
for avatar53 in masculino feminino; do
    export JANELA53="$out/janela/$avatar53"
    mkdir -p "$JANELA53"
    if [[ "$avatar53" = feminino ]]; then
        TELA_MM50=16x9 ROTA_AVATAR="$avatar53" provar janela_mm53 "JANELA_MM53_OK $avatar53" 960x540
    else
        ROTA_AVATAR="$avatar53" provar janela_mm53 "JANELA_MM53_OK $avatar53" 1170x540
    fi
    for quadro53 in 01_chegada 02_escolha 03_plantio 04_dois_ritmos 05_colher; do
        test -s "$JANELA53/$quadro53.png"
    done
done
export GERAR_HORTA="$out/gestos"
mkdir -p "$GERAR_HORTA"
for caso in janela_visual gesto_horta; do
    log="$out/$caso.log"
    XDG_DATA_HOME="$dados/$caso" timeout 120 "$GODOT" --path godot --resolution 1170x540 --rendering-driver opengl3 \
        --audio-driver Dummy --disable-vsync -s "res://scripts/tests/${caso}_tests.gd" 2>&1 | tee "$log"
    if grep -E 'SCRIPT ERROR|Parse Error|Compile Error|ERROR:' "$log"; then exit 1; fi
done
grep -q '^JANELA_VISUAL_OK pares=625' "$out/janela_visual.log"
grep -qx 'GESTO_HORTA falhas=0' "$out/gesto_horta.log"
unset GERAR_HORTA JANELA53

export DIARIO_ILHA="$out/diario"
mkdir -p "$DIARIO_ILHA"
provar diario_semana DIARIO_SEMANA_OK 1170x540
for largura in 960 1170; do
    for ficha in 01_vila 02_horta_0 02_horta_4 03_premio 04_lucia 05_oficios 06_prazo 07_prazo_passou; do
        test -s "$DIARIO_ILHA/${ficha}_$largura.png"
    done
done
unset DIARIO_ILHA

# Primeira semana sem fornecer insumos ou deslocar o avatar no teste.
export TROCA_VILA="$out/troca"
mkdir -p "$TROCA_VILA"
provar troca_vila TROCA_VILA_OK 1170x540
for caso in inicio_oficios inicio_pesca; do
    log="$out/$caso.log"
    XDG_DATA_HOME="$dados/$caso" timeout 120 "$GODOT" --headless --path godot -s "$PWD/tools/$caso.gd" 2>&1 | tee "$log"
    grep -q "^${caso^^}_OK partidas=6 " "$log"
    if grep -E 'SCRIPT ERROR|Parse Error|Compile Error|ERROR:' "$log"; then exit 1; fi
done
export OFICIOS51="$out/oficios51"
mkdir -p "$OFICIOS51"
provar oficios_mm51 OFICIOS_MM51_OK 1170x540
provar circuito_receitas_mm51 COZINHA_CIRCUITOS
for caso in convites_vila receitas_mm51 prosa_vila janela brisa prensa_movimento semana_prosa; do
    log="$out/$caso.log"
    XDG_DATA_HOME="$dados/$caso" timeout 120 "$GODOT" --headless --path godot -s "res://scripts/tests/${caso}_tests.gd" 2>&1 | tee "$log"
    grep -qx "${caso^^}_OK" "$log"
    if grep -E 'SCRIPT ERROR|Parse Error|Compile Error|ERROR:' "$log"; then exit 1; fi
done
for foto in 01_sem_rede 02_vazio 03_abastecido 04_lenha 05_montada 06_em_cura 07_retirada 08_carta 09_bento 10_mochila 11_omelete; do
    test -s "$OFICIOS51/$foto.png"
done
python3 -B tools/test_meta_expansao_mm50.py
export VISTA50="$out/secador"
mkdir -p "$VISTA50"
provar vistas_secador_mm50 VISTAS_SECADOR_MM50_OK
provar queijaria_mm50 QUEIJARIA_MM50_OK
provar semana_vila_mm50 SEMANA_VILA_MM50_OK
for nome in escolhas lucia bento; do test -s "$VISTA50/semana_$nome.png"; done
for caso in insumos_mm50; do
    log="$out/$caso.log"
    XDG_DATA_HOME="$dados/$caso" timeout 120 "$GODOT" --headless --path godot -s "$PWD/tools/$caso.gd" 2>&1 | tee "$log"
    grep -q "^${caso^^}_OK" "$log"
    if grep -E 'SCRIPT ERROR|Parse Error|Compile Error|ERROR:' "$log"; then exit 1; fi
done
provar guia_queijaria_mm50 GUIA_QUEIJARIA_MM50_OK
for pessoa in feminino masculino; do
    tela=16x9
    if [ "$pessoa" = masculino ]; then tela=alongada; fi
    log="$out/partida_sete_dias-$pessoa.log"
    ROTA_AVATAR="$pessoa" TELA_MM50="$tela" XDG_DATA_HOME="$dados/semana-$pessoa" timeout 110 "$GODOT" --headless --path godot -s "$PWD/tools/partida_sete_dias.gd" 2>&1 | tee "$log"
    grep -q "^PARTIDA_SETE_DIAS_OK avatar=$pessoa dia=5 " "$log"
    if grep -E 'SCRIPT ERROR|Parse Error|Compile Error|ERROR:' "$log"; then exit 1; fi
    for oficina in queijaria secador; do
        caso="percurso_${oficina}_mm50"
        log="$out/$caso-$pessoa.log"
        tela=16x9
        if [ "$pessoa" = masculino ]; then tela=alongada; fi
        ROTA_AVATAR="$pessoa" TELA_MM50="$tela" XDG_DATA_HOME="$dados/$caso-$pessoa" timeout 110 "$GODOT" --headless --path godot -s "$PWD/tools/$caso.gd" 2>&1 | tee "$log"
        grep -q "^PERCURSO_${oficina^^}_MM50_OK .*avatar=$pessoa " "$log"
        if grep -E 'SCRIPT ERROR|Parse Error|Compile Error|ERROR:' "$log"; then exit 1; fi
    done
done

provar derivar_pomar1_mm45 DERIVADOS_POMAR1_OK
provar patio_mm45 PATIO_MM45_OK
provar viveiro_estado_mm45 VIVEIRO_ESTADO_MM45_OK
provar rota_mm45j ROTA_MM45J_OK
provar horta_mm45 HORTA_MM45_OK
grep -qx EMENDA_MM45_OK "$out/horta_mm45-ilha.log"
provar lagoa_mm45 LAGOA_MM45_OK
provar guia_mm45 GUIA_MM45_OK
export PLANTA_88="$dados/planta88.json"
python3 -B tools/planta_88.py "$PLANTA_88"
provar alas_broa "ALAS_RESULTADO .*falhas=0"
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
export REDES_OUT="$out/redes" VISTA48="$out/vista48" GUIA_MM48_OUT="$out/guia48"
mkdir -p "$REDES_OUT" "$VISTA48" "$GUIA_MM48_OUT"
provar legado_mm48 LEGADO_MM48_OK
provar redes_estado_mm48 REDES_ESTADO_MM48_OK
provar guia_mm48 GUIA_MM48_OK
provar fibra_redes_mm48 FIBRA_REDES_MM48_OK
provar vistas_redes_mm48 VISTAS_REDES_MM48_OK
export PASSAGEM_REDES="$out/cais"
mkdir -p "$PASSAGEM_REDES"
provar passagem_redes_mm48 PASSAGEM_REDES_MM48_OK
for avatar in feminino masculino; do
    grep -qx "PASSAGEM_REDES $avatar passos=28 amostras=224" "$out/passagem_redes_mm48-ilha.log"
done
export VISTA49="$out/vista49" FEIRA49_OUT="$out/feira49"
mkdir -p "$VISTA49" "$FEIRA49_OUT"
provar estado_frutos_mm49 ESTADO_FRUTOS_MM49_OK
provar cafe_feira_mm49 CAFE_FEIRA_MM49_OK
provar cafe_vitrine_mm49 CAFE_VITRINE_MM49_OK
provar cafe_ano_mm49 "PERSISTENCIA_OK 24"
for modo in vida_livre historia legado; do
    grep -qx "SEQUENCIA_OK $modo dias=112" "$out/cafe_ano_mm49-ilha.log"
done
provar terreiro_mm49 TERREIRO_MM49_OK
for personagem in feminino masculino; do grep -qx "RESPIGA_MM49_OK $personagem" "$out/terreiro_mm49-ilha.log"; done
provar feira_vila_mm49 FEIRA_VILA_MM49_OK
provar vistas_fazenda_mm49 VISTAS_FAZENDA_MM49_OK
for pessoa in feminino masculino; do
    export ROTA_AVATAR="$pessoa"
    export CAFE49_OUT="$out/cafe"
    mkdir -p "$CAFE49_OUT"
    provar rota_cafe_mm49 "ROTA_CAFE_MM49_OK $pessoa " 1170x540
    provar capim_mm49 "CAPIM_MM49_OK $pessoa " 1170x540
    provar rota_feira_mm49 "ROTA_FEIRA_MM49_OK $pessoa " 1170x540
    export COSTA_OUT="$out/rotas/$pessoa"
    mkdir -p "$COSTA_OUT"
    provar rota_mangue "MANGUE_OK $pessoa " 1170x540
    provar rota_mel "SERRA_OK $pessoa " 1170x540
    export COSTA_OUT="$out/baunilha/$pessoa"
    mkdir -p "$COSTA_OUT"
    provar rota36 "ROTA36_OK " 1170x540
    provar rota_baunilha "BAUNILHA_OK $pessoa " 1170x540
    grep -q "^MEL_VENDIDO $pessoa " "$out/rota_baunilha-$pessoa.log"
    export COSTA_OUT="$out/costa"
    provar rota_mm48 "ROTA_MM48_OK $pessoa " 1170x540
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
