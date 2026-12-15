extends "res://scripts/vehicles/boat.gd"
## A big black inner tube floating lazily down its own little river, the way
## everyone floats the Comal and the Guadalupe on a hot day, with a cooler
## bobbing along behind in a tube of its own. Double-click to kick up a
## splash.

const SPLASH := Color("eaf8ff")


func setup() -> void:
	super()
	back = load_frames("tube", "back")
	front = load_frames("tube", "front")
	pilot_at = Vector2(14, 22)
	exhaust = Vector2(40, 40)
	speed = 34.0


func chatter() -> Array:
	return ["Just floating along...", "The water's so cold!", "Pass the sunscreen!", "Don't lose the cooler!",
			"Tubing is the only way to travel.", "Ahh, shade under the cypress trees."]


func on_double_click() -> void:
	Sfx.play("land")
	buddy.squash(0.1)
	for i in 10:
		var dir := -1.0 if i % 2 == 0 else 1.0
		buddy.spawn(Vector2(14 + dir * randf_range(4, 14), 40), Vector2(dir * randf_range(5, 22), randf_range(-45, -25)),
				SPLASH if i % 3 else WATER_LIGHT, 0.7, 1.0, 0.0, 120.0)


func animate(delta: float) -> void:
	super(delta)
	# A lazy spin now and then: the tube turns round as the river takes it.
	if motion == Motion.MOVE and randf() < delta * 0.05:
		buddy.facing = -buddy.facing
