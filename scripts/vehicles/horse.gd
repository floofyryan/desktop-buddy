extends "res://scripts/vehicles/car.gd"
## A horse, for Big Sky Country: a bay horse trotting along under a western
## saddle, the buddy up in it holding the reins. Its saddle blanket takes the
## paint. Dust kicks up from the hooves, and double-click to rear up and
## whinny (a hop).

const DUST := Color("c9ad82")

var _dust_timer := 0.0


func setup() -> void:
	super()
	back = load_frames("horse", "back")
	front = load_frames("horse", "front")
	# The horse is bigger than the car: 44x28 art px, standing on the same ground.
	origin = Vector2(2, 20)
	body = Rect2(4, 21, 40, 27)
	pivot = Vector2(24, 47)
	pilot_at = Vector2(13, 16)
	hold_up = Vector2(1, -5)  # the front hand, over the side
	exhaust = Vector2(12, 47)
	headlight = Vector2.ZERO
	speed = 60.0


## Decals are made for the car's side, so the horse goes without.
func refresh() -> void:
	decal = null


func chatter() -> Array:
	return ["Giddy-up!", "Yee-haw!", "Easy there.", "Look at that big sky!", "Mind the bison.", "Whoa, a geyser!",
			"Good horse."]


func on_double_click() -> void:
	jump("whee")


func animate(delta: float) -> void:
	var driving := motion == Motion.MOVE
	if driving or buddy.is_dragged():
		# A trot: four steps, the legs moving in diagonal pairs.
		_wheel_phase += delta * (current_speed() / 14.0 if driving else 8.0)
		frame = int(_wheel_phase) % 4
	if driving:
		_dust_timer -= delta
		if _dust_timer <= 0.0:
			_dust_timer = 0.35 / (1.0 + buddy.heat)
			buddy.spawn(exhaust, Vector2(-8, -3), DUST, 0.8, 1.0, 2.0)


func draw() -> void:
	# The rider rises a little with every other step of the trot.
	var bob := Vector2(0, frame % 2) if motion == Motion.MOVE else Vector2.ZERO
	draw_layer(back)
	buddy.draw_pilot(pilot_at + bob)
	draw_layer(front)
