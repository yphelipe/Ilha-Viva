timeout 200 "$GODOT" --headless --path godot -s res://scripts/tests/acoes_tests.gd 2>&1 | tee "$RUNNER_TEMP/acoes.log"
grep -q M08_ACOES_OK "$RUNNER_TEMP/acoes.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/acoes.log"; then exit 1; fi
