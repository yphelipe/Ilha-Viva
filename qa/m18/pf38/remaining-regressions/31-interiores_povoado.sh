timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/interiores_povoado_tests.gd 2>&1 | tee "$RUNNER_TEMP/interiores_povoado.log"
grep -q M18_INTERIORES_POVOADO_OK "$RUNNER_TEMP/interiores_povoado.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/interiores_povoado.log"; then exit 1; fi
