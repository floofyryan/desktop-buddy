extends Vehicle
## Rolls along the taskbar. Double-click for an ollie.

var _wheel_phase := 0.0


func setup() -> void:
	front = load_frames("skateboard", "front")
	origin = Vector2(11, 42)
	pilot_at = Vector2(16, 22)
	body = Rect2(13, 23, 24, 25)
	pivot = Vector2(24, 44)
	exhaust = Vector2(12, 45)
	speed = 60.0


## Engine upgrades don't make your legs push harder.
func current_speed() -> float:
	return speed * (1.0 + buddy.heat * 0.6)


func chatter() -> Array:
	return ["Radical!", "Kickflip time!", "Watch this!", "Faster than walking!"]


func on_double_click() -> void:
	jump()


## Kicking along: now and then a foot goes down to push, quicker the
## faster you type, and the board dips under the push.
const PUSH_LEGS := [preload("res://art/pilot_walk.png"), preload("res://art/pilot_walk2.png")]
const PUSH_TIME := 0.45
var _push := 0.0  # seconds left of a push
var _coast := 0.6  # seconds till the next one


func animate(delta: float) -> void:
	if motion == Motion.MOVE or buddy.is_dragged():
		_wheel_phase += delta * (current_speed() / 12.0 if motion == Motion.MOVE else 10.0)
		frame = int(_wheel_phase) % 2
	if motion == Motion.MOVE:
		_coast -= delta
		if _coast <= 0.0 and _push <= 0.0:
			_push = PUSH_TIME
			_coast = lerpf(1.6, 0.7, clampf((buddy.typing_rate - GO_RATE) / 6.0, 0.0, 1.0))
	_push = maxf(_push - delta, 0.0)
	offset.y = 1.0 if _push > PUSH_TIME * 0.5 else 0.0


func draw() -> void:
	var legs: Texture2D = null
	if _push > 0.0:
		legs = PUSH_LEGS[0 if _push > PUSH_TIME * 0.5 else 1]
	elif buddy.is_dragged():
		legs = PUSH_LEGS[int(_wheel_phase) % 2]
	buddy.draw_pilot(pilot_at, legs)
	draw_layer(front)
