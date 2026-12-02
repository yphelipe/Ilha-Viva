#!/bin/sh
# Rótulos corrigidos (south-east/south-west/north-east). Retomável: pula o que já existe.
cd /home/user/Ilha-Viva
F="python3 tools/pixellab_fauna_m15.py"
for sp in deer raccoon turkey; do
  [ -f godot/art_pixellab/m15/fauna/$sp/char_id.txt ] || $F char $sp
  python3 tools/pixellab_reconcile.py; $F anim $sp walk south-east,south-west,north-east
  act=peck; [ $sp = deer ] && act=graze; [ $sp = raccoon ] && act=forage
  python3 tools/pixellab_reconcile.py; $F anim $sp $act south-east
  python3 tools/pixellab_reconcile.py; $F anim $sp rest south-east
done

