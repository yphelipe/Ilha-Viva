#!/usr/bin/env bash
# Godot importado. No Linux sem tela, executar sob xvfb-run -a.
set -euo pipefail
: "${GODOT:=godot}"
out="${SAFRA_OUT:-$(mktemp -d)}"
echo "Provas em $out"
for pessoa in feminino masculino; do
  dest="$out/$pessoa"
  mkdir -p "$dest"
  export XDG_DATA_HOME="$(mktemp -d)" COSTA_OUT="$dest" ROTA_AVATAR="$pessoa"
  timeout 400 "$GODOT" --path godot --resolution 1170x540 --rendering-driver opengl3 \
    --audio-driver Dummy --disable-vsync -s "$PWD/tools/safra_m14.gd" 2>&1 | tee "$dest/percurso.log"
  if grep -E 'SCRIPT ERROR|ERROR:' "$dest/percurso.log"; then exit 1; fi
  for marco in M14_SEMENTES M14_VENDA_SIMPLES MEL_VENDIDO M14_SAFRA_OK; do
    grep -q "^$marco $pessoa " "$dest/percurso.log"
  done
  test -s "$dest/simples_1x.png"
  test -s "$dest/venda_mel_1x.png"
done
