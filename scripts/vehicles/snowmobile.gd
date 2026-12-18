extends "res://scripts/vehicles/car.gd"
## A snowmobile: zips along the taskbar on its track and ski, throwing up
## snow behind. Double-click to rev and hop.

const SNOW := Color("f4f8ff")
const SNOW_BLUE := Color("c9dcf2")

var _snow_timer := 0.0


func setup() -> void:
	super()
	back = load_frames("snowmobile", "back")
	front = load_frames("snowmobile", "front")
	exhaust = Vector2(9, 44)
	headlight = Vector2(37.5, 39.5)
	taillight = Vector2(9.25, 40.0)
	speed = 95.0


## Decals are made for the car's side, so the snowmobile goes without.
func refresh() -> void:
	decal = null


func chatter() -> Array:
	return ["Brrr!", "Fresh powder!", "Let it snow!", "Zoom zoom!", "Snow way!"]


func on_double_click() -> void:
	jump("engine")


func animate(delta: float) -> void:
	super(delta)
	if motion == Motion.MOVE:
		_snow_timer -= delta
		if _snow_timer <= 0.0:
			_snow_timer = 0.05 / (1.0 + buddy.heat)
			buddy.spawn(Vector2(randf_range(9, 12), 47), Vector2(randf_range(-40, -18), randf_range(-30, -12)),
					SNOW if randf() < 0.7 else SNOW_BLUE, 0.6, 1.0, 0.0, 90.0)
