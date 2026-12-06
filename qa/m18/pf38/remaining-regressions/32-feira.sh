timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/feira_tests.gd 2>&1 | tee "$RUNNER_TEMP/feira.log"
grep -q M18_FEIRA_OK "$RUNNER_TEMP/feira.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/feira.log"; then exit 1; fi
