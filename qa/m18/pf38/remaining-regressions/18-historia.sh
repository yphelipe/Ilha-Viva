timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/historia_tests.gd 2>&1 | tee "$RUNNER_TEMP/historia.log"
grep -q M14_HISTORIA_OK "$RUNNER_TEMP/historia.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/historia.log"; then exit 1; fi
