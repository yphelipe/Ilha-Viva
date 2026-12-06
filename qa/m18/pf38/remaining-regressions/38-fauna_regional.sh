timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/fauna_regional_tests.gd 2>&1 | tee "$RUNNER_TEMP/fauna_regional.log"
grep -q M15_FAUNA_REGIONAL_OK "$RUNNER_TEMP/fauna_regional.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/fauna_regional.log"; then exit 1; fi
