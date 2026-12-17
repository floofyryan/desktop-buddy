class_name Camp
extends RefCounted
## Camping for the night: when the buddy nods off after dark (and it's on
## the ground, not afloat), it pulls over and pitches a little tent behind
## its ride, lights a campfire in front and sits up by it for a while, then
## turns in and zips the tent shut. Typing again packs it all away.

## How dark it must be (Scenery.darkness) to camp rather than nap in the seat.
const DARK := 0.5
## Seconds by the fire before turning in for the night.
const TURN_IN_AFTER := 90.0

const TENT_OPEN := preload("res://art/camp/tent_open.png")
const TENT_SHUT := preload("res://art/camp/tent_shut.png")
const LOGS := preload("res://art/camp/logs.png")
## The pilot's canvas, in art px.
const PILOT_SIZE := Vector2(16, 22)

## Fire colours, from the core out.
const FLAME := [Color("fff3b0"), Color("ffc94a"), Color("f2792c"), Color("c8402a")]
const GLOW := Color("ff9a3c")

## What it says, setting up camp and packing it away.
const SETTLE := ["Let's camp here for the night.", "Time to pitch the tent!", "Campfire time!",
		"I'll get a fire going.", "Under the stars tonight."]
const PACK_UP := ["Packing up camp!", "Morning already? Let's roll!", "Fire's out, back on the road!",
		"Rolling up the tent!"]


## Whether it camps: asleep, after dark, on the ground and not on the water.
static func wanted(asleep: bool, darkness: float, afloat: bool, on_ground: bool) -> bool:
	return asleep and darkness >= DARK and not afloat and on_ground


## Where everything goes, in the buddy's window (art px), from the back and
## front of its ride at ground level, the way it faces (1 right, -1 left),
## the companion's width behind the ride (0 for none) and the window's width:
## {tent = Rect2, fire = Vector2 (the middle of its base), pilot = Rect2}.
static func layout(back_x: float, front_x: float, ground: float, side: float, companion_width: float,
		window_width: float) -> Dictionary:
	var tent_size: Vector2 = TENT_OPEN.get_size() / 2.0
	var tent_x := back_x - side * (companion_width + 2.0) - (tent_size.x if side > 0.0 else 0.0)
	tent_x = clampf(tent_x, 0.0, window_width - tent_size.x)
	var pilot_x := front_x + 1.0 if side > 0.0 else front_x - 1.0 - PILOT_SIZE.x
	pilot_x = clampf(pilot_x, 0.0, window_width - PILOT_SIZE.x)
	var fire_x := clampf(pilot_x + PILOT_SIZE.x / 2.0 + side * 13.0, 5.0, window_width - 5.0)
	return {
		tent = Rect2(Vector2(tent_x, ground - tent_size.y), tent_size),
		fire = Vector2(fire_x, ground),
		pilot = Rect2(Vector2(pilot_x, ground - PILOT_SIZE.y), PILOT_SIZE),
	}


## The flames at time `t`: [polygon, colour] pairs, outermost first, round
## `base` (art px), flickering.
static func flames(base: Vector2, t: float) -> Array:
	var out := []
	for i in FLAME.size():
		var layer := FLAME.size() - 1 - i  # 3 = outer, 0 = core
		var width := 1.2 + layer * 0.9
		var height := 3.0 + layer * 1.6 + sin(t * (7.0 + layer) + layer) * 0.8 + sin(t * 13.0 + layer * 2.0) * 0.4
		var lean := sin(t * 5.0 + layer) * 0.6
		var y := base.y - 2.6
		out.append([PackedVector2Array([Vector2(base.x - width, y), Vector2(base.x - width * 0.5, y - height * 0.5),
				Vector2(base.x + lean, y - height), Vector2(base.x + width * 0.5, y - height * 0.45),
				Vector2(base.x + width, y)]), FLAME[layer]])
	return out
