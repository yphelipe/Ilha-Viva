#!/bin/sh
# Piloto (deer) -> valida técnica -> série. Roda em fila (guard bloqueia chamadas paralelas).
cd /home/user/Ilha-Viva
F="python3 tools/pixellab_fauna_m15.py"
for sp in deer raccoon turkey; do
  $F char $sp
  $F anim $sp walk east,south,north
  $F anim $sp $( [ $sp = deer ] && echo graze || ([ $sp = raccoon ] && echo forage || echo peck) ) east
  $F anim $sp rest east
done
