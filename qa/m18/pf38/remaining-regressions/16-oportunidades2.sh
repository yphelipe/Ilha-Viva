timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/oportunidades2_tests.gd 2>&1 | tee "$RUNNER_TEMP/oportunidades2.log"
grep -q M14_OPORTUNIDADES_OK "$RUNNER_TEMP/oportunidades2.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/oportunidades2.log"; then exit 1; fi
