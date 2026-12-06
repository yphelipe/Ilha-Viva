timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/previsao_tests.gd 2>&1 | tee "$RUNNER_TEMP/previsao.log"
grep -q M17_PREVISAO_OK "$RUNNER_TEMP/previsao.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/previsao.log"; then exit 1; fi
