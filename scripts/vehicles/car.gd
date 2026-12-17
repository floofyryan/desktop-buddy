extends Vehicle
## Drives along the taskbar. Double-click to honk and hop.

var decal: Texture2D
var _wheel_phase := 0.0
var _puff_timer := 0.0


func setup() -> void:
	back = load_frames("car", "back")
	front = load_frames("car", "front")
	origin = Vector2(8, 28)
	pilot_at = Vector2(11, 24)
	hold_up = Vector2(1, -5)  # the front hand, over the side
	body = Rect2(8, 27, 32, 21)
	pivot = Vector2(24, 38)
	exhaust = Vector2(8, 42)
	headlight = Vector2(38.5, 39.5)
	taillight = Vector2(8.75, 38.25)
	speed = 80.0
	refresh()


func refresh() -> void:
	var decal_path: String = GameState.equipped("decal").texture
	decal = load(decal_path) if decal_path else null


func chatter() -> Array:
	return ["Vroom vroom!", "Beep beep!", "Need for speed!", "Fill 'er up!"]


func on_double_click() -> void:
	jump("honk")


func animate(delta: float) -> void:
	var driving := motion == Motion.MOVE
	if driving or buddy.is_dragged():
		_wheel_phase += delta * (current_speed() / 20.0 if driving else 15.0)
		frame = int(_wheel_phase) % 2
		_puff_timer -= delta
		if _puff_timer <= 0.0:
			_puff_timer = 0.18 / (1.0 + buddy.heat)
			buddy.spawn(exhaust, Vector2(-10, -4), SMOKE, 0.8, 1.0, 2.0)


func draw() -> void:
	var bob := Vector2(0, frame) if motion == Motion.MOVE else Vector2.ZERO
	draw_layer(back)
	buddy.draw_pilot(pilot_at + bob)
	draw_layer(front)
	if decal:
		buddy.draw_art(decal, origin)
