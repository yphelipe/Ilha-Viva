#!/usr/bin/env bash
# Uso na raiz do repositório com Godot 4.6.3 e display ou xvfb-run.
set -eu
out=${1:?Informe a pasta de capturas}
tmp=$(mktemp -d)
mkdir -p "$out"/{base,ensaio}
cp -R godot "$tmp/projeto"
projeto="$tmp/projeto"
versao=${AMOSTRAS:-mm28}
for fase in base ensaio; do
    if [ "$fase" = ensaio ]; then
        cp art_candidatos/mm28/icone_queijo_fresco_mm28.png "$projeto/art/sprites/icone32_queijo_fresco.png"
        if [ "$versao" = mm30 ]; then
            cp art_candidatos/mm30/baoba_avenida_mm30.png "$projeto/art/sprites/baoba_f1.png"
            cp art_candidatos/mm30/semente_nabo_mm30.png "$projeto/art/sprites/icone32_semente_nabo.png"
        elif [ "$versao" = mm29 ]; then
            cp art_candidatos/mm29/baoba_barril_mm29.png "$projeto/art/sprites/baoba_f1.png"
        else
            cp art_candidatos/mm28/baoba_marco_mm28.png "$projeto/art/sprites/baoba_f1.png"
        fi
        cp art_candidatos/mm28/retrato_bento_mm28.png "$projeto/art/sprites/retrato_bento_mm28.png"
        python - "$projeto/data/retratos.json" <<'PY'
import json, pathlib, sys
p = pathlib.Path(sys.argv[1])
d = json.loads(p.read_text())
d['atores']['bento'] = {'neutro':'sprites/retrato_bento_mm28'}
p.write_text(json.dumps(d))
PY
    fi
    godot --headless --path "$projeto" --import >"$tmp/import_$fase.log" 2>&1
    MM28_OUT="$(realpath "$out/$fase")" godot --path "$projeto" --rendering-driver opengl3 --audio-driver Dummy -s "$PWD/tools/amostras_mm28.gd"
    for nome in baoba copa bento mochila; do test -s "$out/$fase/$nome.png"; done
done
