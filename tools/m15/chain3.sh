#!/bin/sh
cd /home/user/Ilha-Viva
sh tools/m15/fauna_plan.sh > /tmp/o/gen_fauna3.log 2>&1
sh tools/m15/acoes_plan.sh > /tmp/o/gen_acoes.log 2>&1
