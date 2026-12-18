extends "res://scripts/vehicles/car.gd"
## A dune buggy from Death Valley: a little fibreglass tub on fat sand tyres,
## the engine out in the open behind and a flag on a whip aerial. It skips
## over the ground, throwing up pale sand. Double-click to jump a dune.

const SAND := Color("e6cf9c")
const SAND_PALE := Color("f3e6c4")

var _sand_timer := 0.0
var _bounce := 0.0


func setup() -> void:
	super()
	back = load_frames("buggy", "back")
	front = load_frames("buggy", "front")
	exhaust = Vector2(8, 43)
	headlight = Vector2(36.5, 37.4)
	taillight = Vector2(12.6, 38.6)
	speed = 95.0


## Decals are made for the car's side, so the buggy goes without.
func refresh() -> void:
	decal = null


func chatter() -> Array:
	return ["Sand in my teeth!", "Over the dunes!", "Hottest place on Earth!", "Wheee!", "Don't forget the water!"]


func on_double_click() -> void:
	jump("engine")


func animate(delta: float) -> void:
	super(delta)
	if motion == Motion.MOVE:
		_bounce += delta * (8.0 + current_speed() / 30.0)
		frame = 1 if sin(_bounce) > 0.5 else 0
		_sand_timer -= delta
		if _sand_timer <= 0.0:
			_sand_timer = 0.06 / (1.0 + buddy.heat)
			buddy.spawn(Vector2(randf_range(9, 13), 47), Vector2(randf_range(-40, -16), randf_range(-20, -6)),
					SAND if randf() < 0.6 else SAND_PALE, 0.9, 1.0, 1.5, 30.0)
