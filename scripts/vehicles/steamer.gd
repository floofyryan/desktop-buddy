extends "res://scripts/vehicles/boat.gd"
## A paddle steamer: sails the same little sea as the sailboat, with its
## stern wheel turning and smoke puffing from its stacks. Double-click for
## the whistle.

const STACKS := [Vector2(20.5, 24), Vector2(23.75, 24)]

var _wheel := 0.0
var _smoke_timer := 0.0
var _stack := 0


func setup() -> void:
	super()
	back = load_frames("steamer", "back")
	front = load_frames("steamer", "front")
	pilot_at = Vector2(29, 22)
	exhaust = Vector2(6, 42)
	speed = 50.0


## The cabin and pilot-house windows glow after dark.
func draw_lights(strength: float) -> void:
	var lamp := Color(1.0, 0.86, 0.45)
	var at := offset
	for k in 6:
		buddy.draw_rect(Rect2(at + Vector2(8.0 + (9 + 5 * k) / 2.0, 32.75), Vector2(1.25, 2.0)), Color(lamp, 0.85 * strength))
	buddy.draw_rect(Rect2(at + Vector2(13.5, 28.75), Vector2(3.5, 1.0)), Color(lamp, 0.85 * strength))


func chatter() -> Array:
	return ["Mark twain!", "Full steam ahead!", "Rollin' on the river!", "All aboard!", "Toot toot!"]


func animate(delta: float) -> void:
	super(delta)
	var going := motion == Motion.MOVE
	_wheel += delta * (current_speed() / 12.0 if going else 1.5)
	frame = int(_wheel) % 3
	_smoke_timer -= delta
	if _smoke_timer <= 0.0:
		_smoke_timer = (0.35 if going else 1.2) / (1.0 + buddy.heat)
		_stack = 1 - _stack
		buddy.spawn(STACKS[_stack] + offset, Vector2(randf_range(-14, -6), -16), SMOKE, 1.2, 1.0, 2.5)
