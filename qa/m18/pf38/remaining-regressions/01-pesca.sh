timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/pesca_tests.gd 2>&1 | tee "$RUNNER_TEMP/pesca.log"
grep -q M09_PESCA_OK "$RUNNER_TEMP/pesca.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/pesca.log"; then exit 1; fi
