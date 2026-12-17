extends "res://scripts/vehicles/car.gd"
## A glacier snowcoach from the Icefields Parkway: a tall coach on huge
## balloon tyres, painted in your paint colour, with a white roof over the
## buddy's head and big windows. It rumbles along slow and steady, throwing
## up a little snow. Double-click to sound the horn.

const SNOW := Color("f2f8fc")
const SNOW_SHADE := Color("c8dcea")

var _snow_timer := 0.0


func setup() -> void:
	super()
	back = load_frames("snowcoach", "back")
	front = load_frames("snowcoach", "front")
	origin = Vector2(8, 16)
	body = Rect2(8, 16, 32, 32)
	pilot_at = Vector2(11, 22)
	exhaust = Vector2(8, 41)
	headlight = Vector2(38.25, 37.5)
	taillight = Vector2(9.0, 37.5)
	speed = 60.0


## Decals are made for the car's side, so the snowcoach goes without.
func refresh() -> void:
	decal = null


func chatter() -> Array:
	return ["Next stop, the glacier!", "Look at those tyres!", "Ten thousand years of ice!", "Mind the crevasses!",
			"Everybody on the left, look up!"]


func on_double_click() -> void:
	jump("honk")


func animate(delta: float) -> void:
	super(delta)
	if motion == Motion.MOVE:
		_snow_timer -= delta
		if _snow_timer <= 0.0:
			_snow_timer = 0.09 / (1.0 + buddy.heat)
			buddy.spawn(Vector2(randf_range(10, 14), 47), Vector2(randf_range(-30, -12), randf_range(-14, -4)),
					SNOW if randf() < 0.6 else SNOW_SHADE, 0.8, 1.0, 1.4, 24.0)
