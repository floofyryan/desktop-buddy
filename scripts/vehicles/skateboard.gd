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


func animate(delta: float) -> void:
	if motion == Motion.MOVE or buddy.is_dragged():
		_wheel_phase += delta * (current_speed() / 12.0 if motion == Motion.MOVE else 10.0)
		frame = int(_wheel_phase) % 2


func draw() -> void:
	buddy.draw_pilot(pilot_at)
	draw_layer(front)
