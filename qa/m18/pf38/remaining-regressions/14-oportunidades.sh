timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/oportunidades_tests.gd 2>&1 | tee "$RUNNER_TEMP/oportunidades.log"
grep -q M13_OPORTUNIDADES_OK "$RUNNER_TEMP/oportunidades.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/oportunidades.log"; then exit 1; fi
