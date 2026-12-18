extends "res://scripts/vehicles/boat.gd"
## An airboat: skims across the same little sea as the sailboat, pushed by a
## big caged fan that roars and blows spray off the stern. Double-click to
## spin it round.

var _fan := 0.0
var _spin := 0.0


func setup() -> void:
	super()
	hold_up = Vector2.ZERO  # stands up, hands in view
	back = load_frames("airboat", "back")
	front = load_frames("airboat", "front")
	pilot_at = Vector2(26, 20)
	exhaust = Vector2(8, 32)
	lamps = [[Vector2(14.5, 27.0), Color(1.0, 0.97, 0.85), 1.6, BLINK], [Vector2(39.5, 41.0), Color(0.45, 1.0, 0.5), 1.4, STEADY]]
	lit_windows = []
	speed = 85.0


func chatter() -> Array:
	return ["Watch out, gator!", "Hold on tight!", "Swamp ahoy!", "Wheee!", "Faster than a pelican!"]


func on_double_click() -> void:
	Sfx.play("engine")
	_spin = 0.6
	buddy.facing = -buddy.facing


func animate(delta: float) -> void:
	super(delta)
	var going := motion == Motion.MOVE
	_fan += delta * (18.0 if going else 4.0) * (1.0 + buddy.heat)
	frame = int(_fan) % 3
	if going or _spin > 0.0:
		_spin = maxf(0.0, _spin - delta)
		if randf() < 0.5:
			buddy.spawn(Vector2(randf_range(4, 10), randf_range(38, 42)), Vector2(randf_range(-30, -14), randf_range(-12, -2)),
					FOAM, 0.5, 1.0, 0.3, 30.0)
	rotation = -0.06 * _spin / 0.6 * sin(_spin * 20.0)
