extends "res://scripts/vehicles/car.gd"
## An open-top off-roader: bounces along the taskbar on big knobbly tyres,
## kicking up red dust behind. Double-click to hop a rock.

const DUST := Color("d9905c")
const DUST_PALE := Color("ebc29a")

var _dust_timer := 0.0
var _bounce := 0.0


func setup() -> void:
	super()
	back = load_frames("offroad", "back")
	front = load_frames("offroad", "front")
	exhaust = Vector2(8, 41)
	headlight = Vector2(37.5, 37.5)
	taillight = Vector2(9.75, 37.5)
	speed = 90.0


## Decals are made for the car's side, so the off-roader goes without.
func refresh() -> void:
	decal = null


func chatter() -> Array:
	return ["Off the beaten path!", "Bumpy!", "Red dust everywhere!", "Four-wheel drive!", "Hold on to your hat!"]


func on_double_click() -> void:
	jump("engine")


func animate(delta: float) -> void:
	super(delta)
	if motion == Motion.MOVE:
		# A little jolt now and then, as the tyres find a rock.
		_bounce += delta * (7.0 + current_speed() / 30.0)
		frame = 1 if sin(_bounce) > 0.6 else 0
		_dust_timer -= delta
		if _dust_timer <= 0.0:
			_dust_timer = 0.06 / (1.0 + buddy.heat)
			buddy.spawn(Vector2(randf_range(10, 14), 47), Vector2(randf_range(-36, -14), randf_range(-18, -6)),
					DUST if randf() < 0.6 else DUST_PALE, 0.9, 1.0, 1.5, 30.0)
