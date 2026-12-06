timeout 200 "$GODOT" --headless --path godot -s res://scripts/tests/melhorias_tests.gd 2>&1 | tee "$RUNNER_TEMP/melhorias.log"
grep -q M18_MELHORIAS_OK "$RUNNER_TEMP/melhorias.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/melhorias.log"; then exit 1; fi
