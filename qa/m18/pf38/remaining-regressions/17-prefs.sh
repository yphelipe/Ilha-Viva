timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/prefs_tests.gd 2>&1 | tee "$RUNNER_TEMP/prefs.log"
grep -q M14_PREFS_OK "$RUNNER_TEMP/prefs.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/prefs.log"; then exit 1; fi
