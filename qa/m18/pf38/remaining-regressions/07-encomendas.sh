timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/encomendas_tests.gd 2>&1 | tee "$RUNNER_TEMP/encomendas.log"
grep -q M11_ENCOMENDAS_OK "$RUNNER_TEMP/encomendas.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/encomendas.log"; then exit 1; fi
