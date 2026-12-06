timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/pecuaria_tests.gd 2>&1 | tee "$RUNNER_TEMP/pecuaria.log"
grep -q M09_PECUARIA_OK "$RUNNER_TEMP/pecuaria.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/pecuaria.log"; then exit 1; fi
