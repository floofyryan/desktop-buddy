extends Vehicle
## Walking along the taskbar.

const PILOT_WALK := preload("res://art/pilot_walk.png")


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
	return ["My feet hurt...", "A car would be nice.", "Walking is good exercise!"]


func draw() -> void:
	var legs: Texture2D = null
	var at := pilot_at
	if motion == Motion.MOVE:
		var step := int(buddy.anim_time * 8.0) % 2
		legs = PILOT_WALK if step == 0 else null
		at.y -= step
	elif buddy.is_dragged():
		legs = PILOT_WALK if int(buddy.anim_time * 12.0) % 2 == 0 else null  # kicking
	buddy.draw_pilot(at, legs)
