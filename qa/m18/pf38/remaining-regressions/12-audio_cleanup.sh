timeout 60 "$GODOT" --headless --audio-driver Dummy --path godot -s res://scripts/tests/audio_cleanup_tests.gd 2>&1 | tee "$RUNNER_TEMP/audio_cleanup.log"
grep -q PF36_AUDIO_CLEANUP_OK "$RUNNER_TEMP/audio_cleanup.log"
if grep -E 'SCRIPT ERROR|Parse Error|ERROR:|ObjectDB.*leaked|resources still in use' "$RUNNER_TEMP/audio_cleanup.log"; then exit 1; fi
