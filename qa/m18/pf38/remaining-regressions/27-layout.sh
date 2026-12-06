timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/layout_tests.gd 2>&1 | tee "$RUNNER_TEMP/layout.log"
grep -q M15_LAYOUT_OK "$RUNNER_TEMP/layout.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/layout.log"; then exit 1; fi
