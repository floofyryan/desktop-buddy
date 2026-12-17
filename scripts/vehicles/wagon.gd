extends "res://scripts/vehicles/car.gd"
## A covered wagon, the prairie schooner of the Pioneer Trail: a wooden box
## on big spoked wheels under a white canvas top, the buddy up front on the
## seat with the reins, and an ox plodding ahead in the yoke. Dust puffs up
## from the wheels instead of exhaust, and a lantern hangs at the front for
## the night. Double-click to crack on (a hop and a jingle).

const DUST := Color("c9ad82")

var _dust_timer := 0.0


func setup() -> void:
	super()
	back = load_frames("wagon", "back")
	front = load_frames("wagon", "front")
	pilot_at = Vector2(4, 22)
	hold_up = Vector2(1, -3)  # the front hand, over the side
	exhaust = Vector2(4, 39)
	headlight = Vector2(37.5, 22.5)
	speed = 55.0


## Decals are made for the car's side, so the wagon goes without.
func refresh() -> void:
	decal = null


func chatter() -> Array:
	return ["Westward ho!", "Gee! Haw!", "Two thousand miles to go!", "Mind the ruts!", "Is that Chimney Rock?",
			"Ford the river or float it?", "Good ox."]


func on_double_click() -> void:
	jump("bell")


func animate(delta: float) -> void:
	var driving := motion == Motion.MOVE
	if driving or buddy.is_dragged():
		# The ox's steady plod, two steps to a frame.
		_wheel_phase += delta * (current_speed() / 28.0 if driving else 10.0)
		frame = int(_wheel_phase) % 2
	if driving:
		_dust_timer -= delta
		if _dust_timer <= 0.0:
			_dust_timer = 0.3 / (1.0 + buddy.heat)
			buddy.spawn(exhaust, Vector2(-8, -3), DUST, 0.9, 1.2, 2.5)
