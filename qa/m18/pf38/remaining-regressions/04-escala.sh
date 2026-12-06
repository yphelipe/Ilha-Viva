timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/escala_tests.gd 2>&1 | tee "$RUNNER_TEMP/escala.log"
grep -q M09_ESCALA_OK "$RUNNER_TEMP/escala.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/escala.log"; then exit 1; fi
