timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/audio_tests.gd 2>&1 | tee "$RUNNER_TEMP/audio.log"
grep -q M12_AUDIO_OK "$RUNNER_TEMP/audio.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/audio.log"; then exit 1; fi
