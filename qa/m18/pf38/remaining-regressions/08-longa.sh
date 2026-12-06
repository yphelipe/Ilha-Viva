timeout 900 "$GODOT" --headless --path godot -s res://scripts/tests/longa_tests.gd 2>&1 | tee "$RUNNER_TEMP/longa.log"
grep -q M11_LONGA_OK "$RUNNER_TEMP/longa.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/longa.log"; then exit 1; fi
