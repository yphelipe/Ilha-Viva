extends RefCounted
## Display-only correction for floating-point residue near a whole game minute.
## Keep the simulation clock and calendar unchanged, including the day rollover.
const MINUTE_EPSILON: float=1e-7

static func format_minute(minute: float) -> String:
	if not is_finite(minute):
		return "--:--"
	var whole: int=clampi(floori(minute+MINUTE_EPSILON),0,1439)
	return "%02d:%02d" % [whole/60,whole%60]
