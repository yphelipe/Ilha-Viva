#!/usr/bin/env bash
# Godot 4.6.3 em projeto importado. Cada combinação usa dados isolados.
set -euo pipefail
: "${GODOT:?informe o caminho do Godot}"
unset M10_RETORNO M10_OUT M10_SLOTS M10_FILME FILME_M09 COSTA_OUT
case "${ROTA_AVATAR:-}" in
  masculino|feminino) pessoas=("$ROTA_AVATAR") ;;
  "") pessoas=(feminino masculino) ;;
  *) echo "ROTA_AVATAR deve ser feminino ou masculino" >&2; exit 2 ;;
esac

provar_rota() {
  local arquivo="$1" controle="$2" prova="$3" partida
  partida=$(mktemp -d)
  XDG_DATA_HOME="$partida" ROTA_AVATAR="$pessoa" ROTA_CONTROLE="$controle" \
    timeout 240 "$GODOT" --headless --path godot --audio-driver Dummy --resolution 585x270 \
      -s "$PWD/tools/$arquivo.gd" 2>&1 | tee "$partida/rotas.log"
  grep -q "^$prova " "$partida/rotas.log"
  if grep -E 'SCRIPT ERROR|ERROR:' "$partida/rotas.log"; then exit 1; fi
}

for pessoa in "${pessoas[@]}"; do
  for controle in analogico toque; do
    provar_rota rotas_oito_ilha "$controle" "ROTAS_OITO_OK $pessoa $controle sentidos=20"
  done
  provar_rota percurso_sul_ilha misto "SUL_ILHA_OK $pessoa"
done
