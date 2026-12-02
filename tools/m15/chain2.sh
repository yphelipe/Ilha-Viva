#!/bin/sh
cd /home/user/Ilha-Viva
python3 tools/pixellab_m15.py tools/m15/ui.json > /tmp/o/gen_ui2.log 2>&1
python3 tools/pixellab_m15.py tools/m15/flora.json > /tmp/o/gen_flora2.log 2>&1
sh tools/m15/fauna_plan.sh > /tmp/o/gen_fauna.log 2>&1
python3 tools/pixellab_m15.py tools/m15/flora2.json > /tmp/o/gen_flora3.log 2>&1
