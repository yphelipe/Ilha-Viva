timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/chocar_tests.gd 2>&1 | tee "$RUNNER_TEMP/chocar.log"
grep -q M09_CHOCAR_OK "$RUNNER_TEMP/chocar.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/chocar.log"; then exit 1; fi
