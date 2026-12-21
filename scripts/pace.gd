class_name Pace
## How often things happen along the road: the setting (GameState.settings.pace)
## that stretches every "now and then" in the game, so it lasts. Calm (the
## default) has things about three times rarer than Lively.
##
## Things worked out from the road (hitchhikers, yard sales, car washes,
## drive-ins, animals, shells) come one slot in one_in(n) instead of n.
## Things on a timer (planes, I Spy, stray kites) wait gap() instead, and
## also take turns: none in the first WARM_UP seconds, and none until
## spacing() after the last, or while another is going on (Buddy.road_quiet).

const PACES := ["calm", "normal", "lively"]
const NAMES := {calm = "Calm", normal = "Normal", lively = "Lively"}
const FACTORS := {calm = 3.0, normal = 1.75, lively = 1.0}
## Nothing on a timer this long after the game starts.
const WARM_UP := 300.0
## And at least this long (times the pace) between two of them.
const SPACING := 120.0


static func factor() -> float:
	return FACTORS.get(GameState.settings.get("pace", "calm"), FACTORS.calm)


## One in this many slots of the road, for something that's one in `n` on Lively.
static func one_in(n: int) -> int:
	return maxi(1, roundi(n * factor()))


## A wait picked in `range` (seconds), stretched to the pace.
static func gap(range: Vector2, rng: RandomNumberGenerator) -> float:
	return rng.randf_range(range.x, range.y) * factor()


## How long the road stays quiet after something on a timer.
static func spacing() -> float:
	return SPACING * factor()
