extends "res://scripts/vehicles/car.gd"
## An open touring car from the early days of the Lincoln Highway: tall and
## boxy, brass lamps and radiator, wooden spoked wheels and the top folded
## back. It putters along a little slower than the car. Double-click for the
## bulb horn.


func setup() -> void:
	super()
	back = load_frames("touring", "back")
	front = load_frames("touring", "front")
	exhaust = Vector2(8, 41)
	headlight = Vector2(38.5, 37.0)
	taillight = Vector2(8.75, 37.0)
	speed = 70.0


## Decals are made for the car's side, so the touring car goes without.
func refresh() -> void:
	decal = null


func chatter() -> Array:
	return ["Ah-oo-gah!", "Mind the ruts!", "Coast to coast!", "Who needs a roof?", "Forty miles an hour, wow!",
			"Follow the red, white and blue!"]


func on_double_click() -> void:
	jump("horn")
