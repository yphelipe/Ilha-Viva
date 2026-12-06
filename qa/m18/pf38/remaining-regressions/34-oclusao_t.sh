timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/oclusao_tests.gd 2>&1 | tee "$RUNNER_TEMP/oclusao_t.log"
grep -q M18_OCLUSAO_TESTS_OK "$RUNNER_TEMP/oclusao_t.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/oclusao_t.log"; then exit 1; fi
