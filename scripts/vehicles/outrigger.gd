extends "res://scripts/vehicles/boat.gd"
## An outrigger canoe for the Road to Hana: a long slim hull with a float
## lashed on beside it, glides across the same little sea as the sailboat
## while the buddy paddles, the paddle sweeping through four frames and
## dripping as it lifts. Double-click to catch a wave (a surge and a spray).

var _stroke := 0.0
var _surf := 0.0


func setup() -> void:
	super()
	back = load_frames("outrigger", "back")
	front = load_frames("outrigger", "front")
	pilot_at = Vector2(22, 21)
	hold_up = Vector2.ZERO  # both hands on the paddle
	exhaust = Vector2(6, 40)
	speed = 60.0
	lamps = []
	lit_windows = []


func chatter() -> Array:
	return ["Hoe aku!", "Aloha!", "Paddle, paddle!", "Shaka!", "Mahalo!", "Smells like plumeria!", "Rainbow!", "Turtle!"]


func on_double_click() -> void:
	Sfx.play("splash")
	_surf = 0.8
	for i in 10:
		buddy.spawn(Vector2(randf_range(2, 14), 41), Vector2(randf_range(-40, -10), randf_range(-50, -20)),
				FOAM if i % 3 else WATER_LIGHT, 0.7, 1.0, 0.0, 120.0)


func animate(delta: float) -> void:
	super(delta)
	var going := motion == Motion.MOVE
	if going or buddy.is_dragged():
		var before := int(_stroke) % 4
		_stroke += delta * (current_speed() / 14.0 if going else 4.0)
		frame = int(_stroke) % 4
		# Drips off the blade as it lifts out of the water.
		if frame == 3 and before != 3:
			for i in 3:
				buddy.spawn(Vector2(randf_range(20, 26), 38), Vector2(randf_range(-10, 6), randf_range(-26, -12)),
						WATER_LIGHT, 0.5, 1.0, 0.0, 120.0)
	if _surf > 0.0:
		_surf = maxf(0.0, _surf - delta)
		rotation = -0.05 * sin(_surf / 0.8 * PI)
	else:
		rotation = 0.0
