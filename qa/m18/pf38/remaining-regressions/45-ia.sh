timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/ia_tests.gd 2>&1 | tee "$RUNNER_TEMP/ia.log"
grep -q M08_IA_OK "$RUNNER_TEMP/ia.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/ia.log"; then exit 1; fi
