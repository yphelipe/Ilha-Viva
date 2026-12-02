#!/bin/sh
cd /home/user/Ilha-Viva
F="python3 tools/pixellab_fauna_m15.py"
R="python3 tools/pixellab_reconcile.py"
$R
[ -f godot/art_pixellab/m15/fauna/opossum/char_id.txt ] || $F char opossum
$R; $F anim opossum walk south-east,south-west,north-east
$R; $F anim opossum forage south-east
$R; $F anim opossum rest south-east
[ -f godot/art_pixellab/m15/fauna/hummingbird/char_id.txt ] || $F char hummingbird
$R; $F anim hummingbird fly south-east,south-west,north-east
$R
echo CHAIN5_FIM >> /tmp/o/gen_chain5.log
