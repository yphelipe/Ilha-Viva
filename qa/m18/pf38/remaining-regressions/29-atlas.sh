timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/atlas_tests.gd 2>&1 | tee "$RUNNER_TEMP/atlas.log"
grep -q M17_ATLAS_OK "$RUNNER_TEMP/atlas.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/atlas.log"; then exit 1; fi
