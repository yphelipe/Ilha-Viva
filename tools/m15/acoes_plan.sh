#!/bin/sh
# Ações do protagonista (M15): ordenhar, carregar, beber, comer; 2 corpos x 3 direções. Retomável.
cd /home/user/Ilha-Viva
for act in ordenhar carregar beber comer; do
  for sex in masc fem; do
    d=godot/art_pixellab/hero/${sex}_acao_${act}_v1
    [ -f $d/east_00.png ] && [ -f $d/south_00.png ] && [ -f $d/north_00.png ] && continue
    python3 tools/pixellab_reconcile.py; python3 tools/pixellab_acoes.py $sex $act east,south,north v1
  done
done
python3 tools/pixellab_m15.py tools/m15/ui2.json
