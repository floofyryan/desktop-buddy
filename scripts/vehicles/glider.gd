extends "res://scripts/vehicles/plane.gd"
## A biplane glider for the Atlantic coast, like the first ones flown off
## the dunes at Kitty Hawk: no engine, so no smoke and no engine noise, just
## wind streaking past the wings. It flies like the plane (laps of the
## screen, the odd loop), more gently. Double-click to loop the loop.

var _wind_timer := 0.0


func setup() -> void:
	front = load_frames("glider", "front")
	# 40x26 art px, its skids on the ground; the pilot sits on the lower
	# wing between the middle struts.
	origin = Vector2(4, 22)
	pilot_at = Vector2(17, 22)
	body = Rect2(4, 22, 40, 26)
	pivot = Vector2(24, 34)
	exhaust = Vector2(6, 34)
	speed = 120.0


## No lights on a glider.
func draw_lights(_strength: float) -> void:
	pass


func chatter() -> Array:
	return ["Look, no engine!", "Riding the sea breeze!", "Just like the first flights!", "Feel that updraft?",
			"So quiet up here."]


func draw() -> void:
	buddy.draw_pilot(pilot_at)
	draw_layer(front)


func animate(delta: float) -> void:
	if phase != Phase.PARKED or buddy.is_dragged():
		# The wingtips flex in the wind, and it streaks past.
		frame = int(motion_time * 3.0) % 2
		_wind_timer -= delta
		if phase != Phase.ROLLOUT and _wind_timer <= 0.0:
			_wind_timer = 0.22
			buddy.spawn(Vector2(randf_range(8, 40), randf_range(24, 44)), Vector2(-30, 0), Color(1, 1, 1, 0.45), 0.5, 0.6, 0.2)
	else:
		frame = 0
