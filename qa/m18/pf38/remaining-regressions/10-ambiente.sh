timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/ambiente_tests.gd 2>&1 | tee "$RUNNER_TEMP/ambiente.log"
grep -q M12_AMBIENTE_OK "$RUNNER_TEMP/ambiente.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/ambiente.log"; then exit 1; fi
