timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/social_tests.gd 2>&1 | tee "$RUNNER_TEMP/social.log"
grep -q M10_SOCIAL_OK "$RUNNER_TEMP/social.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/social.log"; then exit 1; fi
