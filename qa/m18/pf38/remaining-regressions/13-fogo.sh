timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/fogo_tests.gd 2>&1 | tee "$RUNNER_TEMP/fogo.log"
grep -q M13_FOGO_OK "$RUNNER_TEMP/fogo.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/fogo.log"; then exit 1; fi
