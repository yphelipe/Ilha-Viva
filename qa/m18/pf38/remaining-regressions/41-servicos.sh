timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/servicos_tests.gd 2>&1 | tee "$RUNNER_TEMP/servicos.log"
grep -q M08_SERVICOS_OK "$RUNNER_TEMP/servicos.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/servicos.log"; then exit 1; fi
