timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/estacoes_tests.gd 2>&1 | tee "$RUNNER_TEMP/estacoes.log"
grep -q ESTACOES_OK "$RUNNER_TEMP/estacoes.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/estacoes.log"; then exit 1; fi
