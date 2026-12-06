node tools/pixellab_budget_m06.mjs --self-test | tee "$RUNNER_TEMP/guard.log"
grep -q '"failures": \[\]' "$RUNNER_TEMP/guard.log"
