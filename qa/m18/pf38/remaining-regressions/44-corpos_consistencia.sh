timeout 200 "$GODOT" --headless --path godot -s res://scripts/tests/corpos_consistencia_tests.gd 2>&1 | tee "$RUNNER_TEMP/corpos_consistencia.log"
grep -q M18_CORPOS_CONSISTENCIA_OK "$RUNNER_TEMP/corpos_consistencia.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/corpos_consistencia.log"; then exit 1; fi
