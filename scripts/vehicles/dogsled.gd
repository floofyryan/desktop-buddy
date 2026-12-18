extends "res://scripts/vehicles/car.gd"
## A dog sled for the Alaska Highway: the buddy rides the runners at the back
## holding the handlebar, two huskies run ahead on the gangline, and snow
## kicks up from the runners instead of exhaust. Paint colours the sled's
## basket. Double-click to call "Hike!" (a hop and a bark).

const SNOW := Color("eef3f8")

var _snow_timer := 0.0


func setup() -> void:
	super()
	back = load_frames("dogsled", "back")
	front = load_frames("dogsled", "front")
	pilot_at = Vector2(4, 23)
	hold_up = Vector2(1, -3)
	exhaust = Vector2(6, 39)
	headlight = Vector2.ZERO
	speed = 58.0


## Decals are made for the car's side, so the sled goes without.
func refresh() -> void:
	decal = null


func chatter() -> Array:
	return ["Mush!", "Hike! Hike!", "Gee! Haw!", "Good dogs!", "On by!", "Easy... whoa.",
			"North to Alaska!", "Is that the aurora?"]


func on_double_click() -> void:
	jump("bark")


func animate(delta: float) -> void:
	var driving := motion == Motion.MOVE
	if driving or buddy.is_dragged():
		# The huskies' lope, four frames to a stride.
		_wheel_phase += delta * (current_speed() / 12.0 if driving else 8.0)
		frame = int(_wheel_phase) % 4
	if driving:
		_snow_timer -= delta
		if _snow_timer <= 0.0:
			_snow_timer = 0.25 / (1.0 + buddy.heat)
			buddy.spawn(exhaust, Vector2(-10, -4), SNOW, 0.8, 1.0, 2.0)
