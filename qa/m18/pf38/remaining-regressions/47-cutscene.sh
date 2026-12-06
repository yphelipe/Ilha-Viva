timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/cutscene_tests.gd 2>&1 | tee "$RUNNER_TEMP/cutscene.log"
grep -q M07_CUTSCENES_OK "$RUNNER_TEMP/cutscene.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/cutscene.log"; then exit 1; fi
