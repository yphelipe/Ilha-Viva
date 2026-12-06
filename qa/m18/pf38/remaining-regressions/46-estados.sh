timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/estados_tests.gd 2>&1 | tee "$RUNNER_TEMP/estados.log"
grep -q M07_ESTADOS_OK "$RUNNER_TEMP/estados.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/estados.log"; then exit 1; fi
