timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/gelo_tests.gd 2>&1 | tee "$RUNNER_TEMP/gelo.log"
grep -q M15_GELO_OK "$RUNNER_TEMP/gelo.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/gelo.log"; then exit 1; fi
