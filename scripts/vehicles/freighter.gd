extends "res://scripts/vehicles/ferry.gd"
## A Great Lakes freighter: a long ore boat with its pilothouse right up at
## the bow and its engine house and stack at the stern, hatch covers all
## along the deck between. It steams across the same little sea as the
## sailboat, smoke trailing from the stack, and blows its whistle leaving
## port (or any time you double-click), like the ferry.


func setup() -> void:
	super()
	back = load_frames("freighter", "back")
	front = load_frames("freighter", "front")
	pilot_at = Vector2(22, 22)
	hold_up = Vector2(1, -5)  # the front hand, over the side
	speed = 40.0
	lamps = [[Vector2(11.75, 25.75), Color(1.0, 0.97, 0.85), 1.6, BLINK], [Vector2(38.5, 38.0), Color(0.45, 1.0, 0.5), 1.4, STEADY]]
	lit_windows = [Rect2(9.75, 31.25, 3.5, 1.25)]


func chatter() -> Array:
	return ["A thousand feet of boat!", "Next stop, the Soo Locks.", "Full load of taconite!", "The lake's like glass today.",
			"Watch for the lighthouse!", "Gitche Gumee, the shining big-sea water!"]
