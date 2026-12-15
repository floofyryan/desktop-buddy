extends "res://scripts/vehicles/boat.gd"
## A Puget Sound car ferry: double-ended, white decks with green trim and
## little cars parked on the car deck, crossing the same little sea as the
## sailboat. Smoke drifts from the stack. Double-click for the horn: one
## long blast, the way they leave the dock.

const STACK_SMOKE := Color("b8b6c4")
const STACK := Vector2(30, 8)

var _smoke_timer := 0.0


func setup() -> void:
	super()
	back = load_frames("ferry", "back")
	front = load_frames("ferry", "front")
	pilot_at = Vector2(22, 22)
	exhaust = STACK
	speed = 62.0


func chatter() -> Array:
	return ["Next sailing in ten minutes!", "Look, an orca!", "Mind the car deck!", "Smell that salt air!",
			"Clam chowder on the upper deck!", "There's the mountain!"]


func on_double_click() -> void:
	Sfx.play("horn")
	for i in 4:
		buddy.spawn(STACK, Vector2(randf_range(-6, 6), randf_range(-30, -20)), STACK_SMOKE, 1.0, 1.5, 3.0)


func animate(delta: float) -> void:
	super(delta)
	_smoke_timer -= delta
	if _smoke_timer <= 0.0:
		_smoke_timer = (0.35 if motion == Motion.MOVE else 1.2) / (1.0 + buddy.heat)
		buddy.spawn(STACK, Vector2(randf_range(-14, -6) if motion == Motion.MOVE else randf_range(-3, 3), randf_range(-14, -8)),
				STACK_SMOKE, 1.4, 1.2, 2.5, -4.0)
