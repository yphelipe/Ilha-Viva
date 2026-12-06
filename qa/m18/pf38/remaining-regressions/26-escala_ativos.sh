timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/escala_ativos_tests.gd 2>&1 | tee "$RUNNER_TEMP/escala_ativos.log"
grep -q M15_ESCALA_OK "$RUNNER_TEMP/escala_ativos.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/escala_ativos.log"; then exit 1; fi
