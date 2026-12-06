timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/customizacao_matriz_tests.gd 2>&1 | tee "$RUNNER_TEMP/custom_matriz.log"
grep -q M18_CUSTOMIZACAO_MATRIZ_OK "$RUNNER_TEMP/custom_matriz.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/custom_matriz.log"; then exit 1; fi
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/reimplantacao.log"; then exit 1; fi
