#!/usr/bin/env bash
# Projeto importado. Executar em um display OpenGL ou xvfb-run -a.
set -euo pipefail
: "${GODOT:?informe o caminho de Godot 4.6.3}"
export M10_SLOTS="${M10_SLOTS:-$(mktemp -d)}"
mkdir -p "$M10_SLOTS"
tmp=$(mktemp -d)
rodar() {
  local nome=$1 alvo=$2
  shift 2
  export XDG_DATA_HOME="$(mktemp -d "$tmp/partida.XXXXXX")"
  local log="$XDG_DATA_HOME/godot.log"
  timeout 360 "$GODOT" --path godot --audio-driver Dummy "$@" -s "$PWD/tools/$nome.gd" 2>&1 | tee "$log"
  grep -q "^$alvo" "$log"
  if grep -E 'SCRIPT ERROR|ERROR:' "$log"; then exit 1; fi
}
unset M10_ESTRADA M10_BASE M10_RETORNO M10_FILME M10_OUT ANIMAIS_M10_OUT ANIMAIS_M10_FILME
rodar estado_animais_m10 ESTADO_ANIMAIS_M10_OK --headless
rodar corredor_m10 CORREDOR_M10_OK --headless
rodar otimiza_m10 OTIMIZA_M10_OK --resolution 1170x540 --rendering-driver opengl3 --disable-vsync
rodar marcha_zebu_m10 M10_MARCHA_OK --resolution 585x270 --rendering-driver opengl3 --disable-vsync
for avatar in feminino masculino; do
  export ROTA_AVATAR="$avatar"
  rodar animais_cena_m10 "M10_ANIMAIS $avatar .*falhas=0" --headless --resolution 585x270
  rodar carreira_m10 "M10_CARREIRA_OK $avatar .*inicio=menu" --headless --resolution 585x270
  test -s "$M10_SLOTS/$avatar.json"
  M10_RETORNO="$M10_SLOTS/$avatar.json" rodar recolher_m10 "M10_RECOLHER_OK $avatar " --resolution 585x270 --rendering-driver opengl3 --disable-vsync
  for estrada in 0 1; do
    M10_RETORNO="$M10_SLOTS/$avatar.json" M10_ESTRADA="$estrada" rodar celeiro_m10 "CELEIRO_M10_OK $avatar " --resolution 585x270 --rendering-driver opengl3 --disable-vsync
  done
  M10_RETORNO="$M10_SLOTS/$avatar.json" rodar rotina_rural_m10 "ROTINA_M10_OK $avatar " --headless --resolution 585x270
  M10_RETORNO="$M10_SLOTS/$avatar.json" rodar rotina_rural_m10_lotacao "LOTACAO_M10_OK $avatar " --headless --resolution 585x270
  for largura in 480 585; do
    M10_RETORNO="$M10_SLOTS/$avatar.json" rodar vitrine_m10 M10_VITRINE_OK --resolution "${largura}x270" --rendering-driver opengl3 --disable-vsync
  done
done
