timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/solo_tests.gd 2>&1 | tee "$RUNNER_TEMP/solo.log"
grep -q M12_SOLO_OK "$RUNNER_TEMP/solo.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/solo.log"; then exit 1; fi
