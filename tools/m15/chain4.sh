#!/bin/sh
cd /home/user/Ilha-Viva
python3 tools/pixellab_reconcile.py
sh tools/m15/acoes_plan.sh >> /tmp/o/gen_chain4.log 2>&1
python3 tools/pixellab_reconcile.py
echo CHAIN4_FIM >> /tmp/o/gen_chain4.log
