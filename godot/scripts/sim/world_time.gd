extends RefCounted
## World time is measured in game minutes. At 1x, one real second is one
## minute; the player, menus and audio retain their own real-time clocks.
## Autonomous motion uses this fixed step at every multiplier. Substep
## remainders belong to the consumer and must never be silently discarded.
const STEP_MINUTES: float=1.0/60.0

static func minutes(real_seconds: float,scale: float,paused: bool=false) -> float:
	if paused or not is_finite(real_seconds) or not is_finite(scale):
		return 0.0
	return maxf(0.0,real_seconds)*maxf(0.0,scale)
