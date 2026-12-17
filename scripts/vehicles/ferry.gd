extends "res://scripts/vehicles/boat.gd"
## A Puget Sound car ferry: double-ended, white decks with green trim and
## little cars parked on the car deck, crossing the same little sea as the
## sailboat. Smoke drifts from the stack. It sounds its horn as it leaves
## the dock (setting off after a proper stop, not every little pause), and
## double-click for the horn any time.

const STACK_SMOKE := Color("b8b6c4")
const STACK := Vector2(30, 8)
const HORN_AFTER_STOP := 3.5  ## seconds stopped that count as being at the dock
const HORN_EVERY := 90.0  ## seconds at least between horns on leaving

var _smoke_timer := 0.0
var _last_horn := -INF


func setup() -> void:
	super()
	back = load_frames("ferry", "back")
	front = load_frames("ferry", "front")
	pilot_at = Vector2(22, 22)
	hold_up = Vector2(1, -5)  # the front hand, over the side
	exhaust = STACK
	speed = 62.0
	lamps = [[Vector2(38.5, 37.5), Color(0.45, 1.0, 0.5), 1.4, STEADY], [Vector2(11.0, 37.0), Color(1.0, 0.3, 0.3), 1.4, STEADY]]
	# The cabin windows the pilot doesn't sit in front of, and the portholes.
	lit_windows = []
	for k in 5:
		lit_windows.append(Rect2(12.5 + 2.5 * k, 31.75, 1.5, 1.25))
	for k in 9:
		lit_windows.append(Rect2(11.5 + 3.0 * k, 39.5, 1.0, 0.5))


func chatter() -> Array:
	return ["Next sailing in ten minutes!", "Look, an orca!", "Mind the car deck!", "Smell that salt air!",
			"Clam chowder on the upper deck!", "There's the mountain!"]


func on_double_click() -> void:
	_horn()


## Leaving the dock: a blast on the horn, if it's been stopped a while.
func set_motion(new_motion: Motion) -> void:
	if new_motion == Motion.MOVE and should_horn(motion == Motion.IDLE, motion_time, _now() - _last_horn):
		_horn()
	super(new_motion)


## Whether to sound the horn setting off, after `stopped_for` seconds still
## and `since_horn` seconds since the last one.
static func should_horn(was_idle: bool, stopped_for: float, since_horn: float) -> bool:
	return was_idle and stopped_for >= HORN_AFTER_STOP and since_horn >= HORN_EVERY


func _horn() -> void:
	_last_horn = _now()
	Sfx.play("horn")
	for i in 4:
		buddy.spawn(STACK, Vector2(randf_range(-6, 6), randf_range(-30, -20)), STACK_SMOKE, 1.0, 1.5, 3.0)


func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


func animate(delta: float) -> void:
	super(delta)
	_smoke_timer -= delta
	if _smoke_timer <= 0.0:
		_smoke_timer = (0.35 if motion == Motion.MOVE else 1.2) / (1.0 + buddy.heat)
		buddy.spawn(STACK, Vector2(randf_range(-14, -6) if motion == Motion.MOVE else randf_range(-3, 3), randf_range(-14, -8)),
				STACK_SMOKE, 1.4, 1.2, 2.5, -4.0)
