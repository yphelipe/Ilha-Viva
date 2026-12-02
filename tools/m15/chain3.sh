#!/bin/sh
cd /home/user/Ilha-Viva
for step in "python3 tools/pixellab_m15.py tools/m15/flora2.json" "sh tools/m15/fauna_plan.sh" "sh tools/m15/acoes_plan.sh"; do
  python3 tools/pixellab_reconcile.py
  sh -c "$step" >> /tmp/o/gen_chain3.log 2>&1
done
python3 tools/pixellab_reconcile.py
echo "CHAIN3_FIM" >> /tmp/o/gen_chain3.log
