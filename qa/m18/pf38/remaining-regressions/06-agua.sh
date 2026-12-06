timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/agua_tests.gd 2>&1 | tee "$RUNNER_TEMP/agua.log"
grep -q M10_AGUA_OK "$RUNNER_TEMP/agua.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/agua.log"; then exit 1; fi
