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


func draw() -> void:
	var legs: Texture2D = null
	var at := pilot_at
	if motion == Motion.MOVE:
		var step := int(buddy.anim_time * 10.0) % WALK.size()
		legs = WALK[step]
		if legs == null:
			legs = Buddy.PILOT_IDLE
			at.y -= 1.0 / Buddy.ART_RES  # bob up while passing
	elif buddy.is_dragged():
		legs = WALK[int(buddy.anim_time * 12.0) % WALK.size()]  # kicking
		if legs == null:
			legs = Buddy.PILOT_IDLE
	buddy.draw_pilot(at, legs)
