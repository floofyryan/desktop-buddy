class_name Ledges
## Other windows' top edges, as places for the buddy to land and sit.
##
## The key counter (tools/key_counter.py) says where the edges of other
## programs' windows can be seen (Windows only): KeyCounter.ledges, each
## {id (the window), left, right, y} in screen pixels. Drop or throw your
## buddy onto one and they land on it and stay there; move the window and
## they ride along; close it, minimise it, cover that edge with another
## window or slide them off its end, and they drop back down to the road.
## Only where they are is used: never what the window is or what's in it.

## How far below an edge (screen px) the buddy's feet may already be when
## they start falling, and still land on it (dropped just a touch too low).
const GRAB := 6.0
## Things to say now and then on landing on a window.
const CHATTER := ["Nice view from up here!", "Mind if I sit here?", "Ooh, a window!", "I'll just perch here a bit.",
		"Comfy!", "What are you working on in there?"]


## The stretch of window `id`'s edge that's under `x`, or {} if there's none
## (the window's gone, moved away, or that bit is covered).
static func find(ledges: Array, id: int, x: float) -> Dictionary:
	for ledge: Dictionary in ledges:
		if ledge.id == id and ledge.left <= x and x <= ledge.right:
			return ledge
	return {}


## The edge the buddy lands on, falling with its feet at `x` from `from_y`
## down to `to_y` (screen px), or {} if it passes none. Only edges between
## `highest` (room above for the buddy) and `lowest` (above the road) count;
## if it passes more than one, the top one catches it.
static func caught(ledges: Array, x: float, from_y: float, to_y: float, highest: float, lowest: float) -> Dictionary:
	var best := {}
	for ledge: Dictionary in ledges:
		if ledge.left <= x and x <= ledge.right and from_y <= ledge.y + GRAB and to_y >= ledge.y \
				and ledge.y >= highest and ledge.y < lowest and (best.is_empty() or ledge.y < best.y):
			best = ledge
	return best


## How far the window moved, from `old` to `new` (the same edge, read
## again): up and down always, and sideways only if both ends moved together
## (an end that moves on its own is another window covering or uncovering it).
static func shift(old: Dictionary, new: Dictionary) -> Vector2:
	var dx: float = new.left - old.left
	if absf(dx - (new.right - old.right)) > 0.5:
		dx = 0.0
	return Vector2(dx, new.y - old.y)
