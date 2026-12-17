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


func chatter() -> Array:
	return ["A thousand feet of boat!", "Next stop, the Soo Locks.", "Full load of taconite!", "The lake's like glass today.",
			"Watch for the lighthouse!", "Gitche Gumee, the shining big-sea water!"]
