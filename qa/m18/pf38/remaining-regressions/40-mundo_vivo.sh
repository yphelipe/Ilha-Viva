timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/mundo_vivo_tests.gd 2>&1 | tee "$RUNNER_TEMP/mundo_vivo.log"
grep -q M09_MUNDO_VIVO_OK "$RUNNER_TEMP/mundo_vivo.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/mundo_vivo.log"; then exit 1; fi
