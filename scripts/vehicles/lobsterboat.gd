extends "res://scripts/vehicles/boat.gd"
## A lobster boat: chugs across the same little sea as the sailboat, with a
## wheelhouse up front and traps stacked on the stern. A little diesel smoke
## puffs from the stern as it goes. Double-click to toss out a buoy.

const DIESEL := Color("9a98a8")
const BUOY_COLORS := [Color("f2c12e"), Color("d6404c"), Color("eaf8ff")]

var _smoke_timer := 0.0


func setup() -> void:
	super()
	back = load_frames("lobsterboat", "back")
	front = load_frames("lobsterboat", "front")
	pilot_at = Vector2(22, 22)
	hold_up = Vector2(1, -4.5)  # the front hand, over the side
	exhaust = Vector2(26, 6)
	lamps = [[Vector2(31.25, 24.25), Color(1.0, 0.97, 0.85), 1.6, STEADY], [Vector2(9.0, 38.5), Color(1.0, 0.3, 0.3), 1.4, STEADY]]
	lit_windows = []
	speed = 70.0


func chatter() -> Array:
	return ["Hauling traps!", "Ayuh.", "Wicked good!", "Fog's rolling in.", "Lobstah!", "Smells like the sea!"]


func on_double_click() -> void:
	Sfx.play("horn")
	# A buoy, tossed off the stern in an arc, and the splash where it lands.
	buddy.spawn(Vector2(10, 22), Vector2(-50, -70), BUOY_COLORS[randi() % 2], 0.9, 2.0, 0.0, 220.0)
	for i in 6:
		buddy.spawn(Vector2(randf_range(4, 10), 42), Vector2(randf_range(-20, 10), randf_range(-36, -16)),
				FOAM, 0.6, 1.0, 0.2, 110.0)


func animate(delta: float) -> void:
	super(delta)
	if motion == Motion.MOVE:
		_smoke_timer -= delta
		if _smoke_timer <= 0.0:
			_smoke_timer = 0.25 / (1.0 + buddy.heat)
			buddy.spawn(Vector2(28, 9), Vector2(randf_range(-14, -6), randf_range(-14, -8)), DIESEL, 1.2, 1.0, 2.0, -4.0)
