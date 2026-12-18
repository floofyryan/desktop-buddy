extends "res://scripts/vehicles/car.gd"
## A little narrow-gauge steam engine, from the mountain railways: it runs on
## its own rails (the scenery lays track instead of the road), its drivers
## turning and smoke puffing from the stack. Double-click for the whistle.

const STEAM := Color("eef2f6")
const STACK := Vector2(32.75, 29.0)

var _smoke_timer := 0.0


func setup() -> void:
	super()
	back = load_frames("train", "back")
	front = load_frames("train", "front")
	pilot_at = Vector2(4, 22)
	hold_up = Vector2(1, -1.5)  # the front hand, over the side
	exhaust = STACK
	headlight = Vector2(37.5, 34.75)
	taillight = Vector2.ZERO
	speed = 60.0
	on_rails = true


## Decals are made for the car's side, so the engine goes without.
func refresh() -> void:
	decal = null


func chatter() -> Array:
	return ["All aboard!", "Choo choo!", "Full steam ahead!", "Next stop, the mountains!", "Mind the gap!",
			"Chugga chugga!"]


func on_double_click() -> void:
	Sfx.play("whistle")
	for i in 5:
		buddy.spawn(STACK + Vector2(-1, 0), Vector2(randf_range(-6, 6), randf_range(-40, -26)), STEAM, 0.8, 1.5, 3.0)


func animate(delta: float) -> void:
	super(delta)
	var going := motion == Motion.MOVE
	_smoke_timer -= delta
	if _smoke_timer <= 0.0:
		# Chuffs in time with the wheels, a lazy wisp standing still.
		_smoke_timer = (0.22 if going else 1.4) / (1.0 + buddy.heat)
		buddy.spawn(STACK, Vector2(randf_range(-18, -10) if going else randf_range(-3, 3), randf_range(-18, -12)),
				SMOKE.lightened(0.25), 1.3, 1.2, 2.5)
