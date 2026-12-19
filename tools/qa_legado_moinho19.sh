#!/usr/bin/env bash
# Rodar na raiz com o projeto atual importado. Godot 4.6.3.
# GODOT=/caminho/godot BASE19=/copia/importada/e1fa21a5/godot bash tools/qa_legado_moinho19.sh
# GODOT=/caminho/godot bash tools/qa_legado_moinho19.sh --repetir /pasta/dos/saves
set -euo pipefail
: "${GODOT:?informe o executável Godot 4.6.3}"
unset M10_OUT M10_FILME M10_RETORNO M10_SLOTS FILME_M09
if [[ $# == 0 ]]; then
    pasta=$(mktemp -d)
    base=${BASE19:?informe o diretório importado do projeto anterior}
    # Conferir todos os scripts e dados da revisão usada para criar as partidas.
    arvore=$(git -c core.quotePath=false ls-tree -r e1fa21a5 -- godot/scripts godot/data)
    esperado=$(awk '{print $3}' <<< "$arvore")
    atual=$(cut -f2 <<< "$arvore" | cut -d/ -f2- | (cd "$base" && git hash-object --stdin-paths))
    if [[ "$esperado" != "$atual" ]]; then
        echo "A cópia de origem difere de e1fa21a5" >&2
        exit 1
    fi
    echo "LEGADO19_BASE e1fa21a5 $(wc -l <<< "$arvore")"
elif [[ $# == 2 && $1 == --repetir ]]; then
    pasta=$(realpath "$2")
    (cd "$pasta" && sha256sum -c e1fa21a5.sha256)
else
    echo "Use sem argumentos ou --repetir /pasta/dos/saves" >&2
    exit 2
fi
prova=$(mktemp -d "$pasta/prova.XXXXXX")
echo "LEGADO19 pasta=$pasta prova=$prova"
rodar() {
    local modo=$1 projeto=$2 nome=$3 controle=$4 alvo=$5
    local dir="$prova/$ROTA_AVATAR-$modo-$controle"
    mkdir "$dir"
    XDG_DATA_HOME="$dir" XDG_CACHE_HOME="$prova/cache" LEGADO19="$modo" ROTA_CONTROLE="$controle" \
        timeout 300 "$GODOT" --headless --resolution 585x270 --audio-driver Dummy --path "$projeto" \
        -s "$PWD/tools/$nome.gd" 2>&1 | tee "$dir/log"
    grep -q "^$alvo " "$dir/log"
    if grep -E 'SCRIPT ERROR|ERROR:' "$dir/log"; then exit 1; fi
}
if [[ $# == 0 ]]; then
    for ROTA_AVATAR in feminino masculino; do
        export ROTA_AVATAR SAVES19="$pasta/$ROTA_AVATAR"
        mkdir "$SAVES19"
        rodar carreira "$base" carreira_m10 toque M10_CARREIRA_OK
        cp "$prova/$ROTA_AVATAR-carreira-toque"/godot/app_userdata/*/carreira_m10_*.json "$SAVES19/casa.json"
        rodar gravar "$base" legado_moinho19 toque LEGADO19_OK
    done
    (cd "$pasta" && sha256sum {feminino,masculino}/{casa,rua,moega}.json > e1fa21a5.sha256)
fi
for ROTA_AVATAR in feminino masculino; do
    export ROTA_AVATAR SAVES19="$pasta/$ROTA_AVATAR"
    for controle in toque analogico; do
        rodar ler godot legado_moinho19 "$controle" LEGADO19_OK
    done
done
(cd "$pasta" && sha256sum -c e1fa21a5.sha256)
echo LEGADO19_QUATRO_ROTAS_OK
