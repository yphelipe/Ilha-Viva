timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/povoado_tests.gd 2>&1 | tee "$RUNNER_TEMP/povoado.log"
grep -q M16_POVOADO_OK "$RUNNER_TEMP/povoado.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/povoado.log"; then exit 1; fi
