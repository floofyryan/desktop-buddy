extends "res://scripts/vehicles/spaceship.gd"
## Drifts slowly around the screen on the breeze, sometimes floating over to
## your mouse. The burner flickers now and then. Double-click to fire it.

const FLAME := Color("ffb347")
const FLAME_CORE := Color("fff1a8")

var _burn := 0.0
var _next_burn := 2.0


func setup() -> void:
	back = load_frames("balloon", "back")
	front = load_frames("balloon", "front")
	origin = Vector2(12, 4)
	pilot_at = Vector2(16, 22)
	body = Rect2(12, 4, 24, 40)
	pivot = Vector2(24, 24)
	exhaust = Vector2(24, 25)
	speed = 55.0


func chatter() -> Array:
	return ["Up, up and away!", "What a view.", "Hold on to your hat!", "Just going where the wind goes.",
		"Hello down there!"]


func on_double_click() -> void:
	Sfx.play("burner")
	_burn = 1.2
	buddy.velocity.y -= 60.0


func animate(delta: float) -> void:
	frame = 0
	var flying := phase != Phase.LANDED
	offset.y = roundf(sin(buddy.anim_time * 1.3) * 1.2) if flying else 0.0
	if not flying:
		return
	_next_burn -= delta
	if _next_burn <= 0.0:
		_next_burn = randf_range(3.0, 7.0)
		_burn = 0.5
	if _burn > 0.0:
		_burn -= delta
		for i in 2:
			var color := FLAME_CORE if randf() < 0.4 else FLAME
			buddy.spawn(Vector2(randf_range(23, 25), 25), Vector2(randf_range(-4, 4), -30), color, 0.3, 1.0, 0.0, 0.0, true)


func draw_lights(strength: float) -> void:
	# The envelope glows when the burner fires after dark.
	if _burn > 0.0:
		draw_light(Vector2(24, 16), FLAME, strength, 3.0)
