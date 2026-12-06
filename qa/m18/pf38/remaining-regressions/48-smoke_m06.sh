timeout 180 "$GODOT" --headless --path godot -- --smoke --campaign 2>&1 | tee "$RUNNER_TEMP/smoke_m06.log"
grep -q M06_SMOKE_OK "$RUNNER_TEMP/smoke_m06.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/smoke_m06.log"; then exit 1; fi
