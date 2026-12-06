timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/reimplantacao_tests.gd 2>&1 | tee "$RUNNER_TEMP/reimplantacao.log"
grep -q M17_REIMPLANTACAO_OK "$RUNNER_TEMP/reimplantacao.log"
