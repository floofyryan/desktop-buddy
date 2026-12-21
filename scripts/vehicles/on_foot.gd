extends Vehicle
## Walking along the taskbar.

## Walk cycle: stride, pass, other stride, pass.
const WALK := [preload("res://art/pilot_walk.png"), null, preload("res://art/pilot_walk2.png"), null]


func setup() -> void:
	pilot_at = Vector2(16, 26)
	body = Rect2(18, 27, 12, 21)
	pivot = Vector2(24, 40)
	exhaust = Vector2(19, 46)
	speed = 45.0


## Engine upgrades don't make your legs faster.
func current_speed() -> float:
	return speed * (1.0 + buddy.heat * 0.6)


func chatter() -> Array:
	return ["My feet hurt...", "A skateboard would be nice.", "Walking is good exercise!"]


## Where the walk cycle is (a step a whole number), and its pace: quicker
## steps the harder you type.
var _step := 0.0
const SLOW_STEPS := 5.0
const FAST_STEPS := 11.0
const DUST := Color(0.78, 0.7, 0.58, 0.7)


func animate(delta: float) -> void:
	if motion == Motion.MOVE:
		var before := int(_step)
		_step += delta * lerpf(SLOW_STEPS, FAST_STEPS, clampf((buddy.typing_rate - GO_RATE) / 8.0, 0.0, 1.0))
		# A puff of dust as each foot comes down.
		if int(_step) != before and int(_step) % 2 == 0 and buddy.on_floor():
			var foot := Vector2(20.0 if int(_step) % 4 == 0 else 26.0, 47.5)
			buddy.spawn(foot, Vector2(-8.0, -3.0), DUST, 0.35, 0.6, 0.8)
	elif buddy.is_dragged():
		_step += delta * 12.0  # kicking
	else:
		_step = 0.0


func draw() -> void:
	var legs: Texture2D = null
	var at := pilot_at
	if motion == Motion.MOVE or buddy.is_dragged():
		legs = WALK[int(_step) % WALK.size()]
		if legs == null:
			legs = Buddy.PILOT_IDLE
			if motion == Motion.MOVE:
				at.y -= 1.0 / Buddy.ART_RES  # bob up while passing
	buddy.draw_pilot(at, legs)
