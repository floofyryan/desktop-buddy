extends Vehicle
## Pedals along the taskbar. Double-click to ring the bell and hop.

## The pilot's legs follow the pedals.
const LEGS := [preload("res://art/pilot_walk.png"), preload("res://art/pilot_walk2.png")]

var _pedal_phase := 0.0


func setup() -> void:
	back = load_frames("bike", "back")
	front = load_frames("bike", "front")
	origin = Vector2(8, 30)
	pilot_at = Vector2(16, 21)
	body = Rect2(9, 22, 33, 26)
	pivot = Vector2(24, 42)
	exhaust = Vector2(9, 44)
	headlight = Vector2(32.5, 37.5)
	speed = 70.0


## Engine upgrades don't make your legs pedal harder.
func current_speed() -> float:
	return speed * (1.0 + buddy.heat * 0.6)


func chatter() -> Array:
	return ["Ring ring!", "Look, no hands! Just kidding.", "Wind in my hair!", "Pedal power!"]


func on_double_click() -> void:
	jump("bell")


func animate(delta: float) -> void:
	if motion == Motion.MOVE or buddy.is_dragged():
		_pedal_phase += delta * (current_speed() / 25.0 if motion == Motion.MOVE else 8.0)
		frame = int(_pedal_phase) % 2


func draw() -> void:
	draw_layer(back)
	buddy.draw_pilot(pilot_at, LEGS[frame % LEGS.size()])
	draw_layer(front)
