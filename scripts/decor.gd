class_name Decor
extends RefCounted
## How you've done up your garage (GameState.decor): the walls, the floor,
## the lamps, curtains at the windows, a picture in a frame on the bench, and
## where each souvenir sits. Some looks are there from the start; others come
## from finishing trips (`trips`) or doing weekly challenges (`weeks`).

const WALLS := [
	{id = "planks", name = "Plank Wall", base = "5a3f2e", line = "4a3324"},
	{id = "brick", name = "Red Brick", base = "86473a", line = "5e3027"},
	{id = "pegboard", name = "Pegboard", base = "a8845a", line = "7d5f3d"},
	{id = "teal", name = "Diner Teal", base = "3d7a76", line = "2c5c59", weeks = 1},
	{id = "logs", name = "Log Cabin", base = "7a5030", line = "4f321d", trips = 5},
	{id = "stripes", name = "Striped Wallpaper", base = "5f4466", line = "4a3450", weeks = 4},
]
const FLOORS := [
	{id = "concrete", name = "Concrete", base = "6b7075", front = "80868b"},
	{id = "checker", name = "Checkerboard", base = "2e2c36", front = "e8e4da"},
	{id = "boards", name = "Floorboards", base = "6e4a2e", front = "8a5e3a"},
	{id = "redtile", name = "Red Tile", base = "8a3a32", front = "a9493e", trips = 10},
	{id = "epoxy", name = "Racing Blue", base = "29466e", front = "3a5f94", weeks = 8},
]
const LAMPS := [
	{id = "shop", name = "Shop Lamps"},
	{id = "lanterns", name = "Lanterns", trips = 3},
	{id = "bulbs", name = "String of Bulbs", weeks = 2},
]
const CURTAINS := [
	{id = "none", name = "No Curtains"},
	{id = "gingham", name = "Red Gingham", color = "c8463c"},
	{id = "sky", name = "Sky Blue", color = "6a9ed6", weeks = 6},
	{id = "sunflower", name = "Sunflower", color = "e5b030", trips = 15},
]
const DEFAULT := {wall = "planks", floor = "concrete", lamps = "shop", curtains = "none", frame = "", spots = {}}
## More than the garage will ever have spots for souvenirs (the room checks).
const MAX_SPOTS := 1000
const KINDS := {wall = WALLS, floor = FLOORS, lamps = LAMPS, curtains = CURTAINS}


## The look with id `id` from `list` (the first if there's none).
static func find(list: Array, id: String) -> Dictionary:
	for each in list:
		if each.id == id:
			return each
	return list[0]


## Whether `look` is yours, with `trips` trips finished and `weeks` weekly
## challenges done.
static func unlocked(look: Dictionary, trips: int, weeks: int) -> bool:
	return trips >= look.get("trips", 0) and weeks >= look.get("weeks", 0)


## What it takes to get `look`: "Finish 5 trips", "Do 4 weekly challenges".
static func hint(look: Dictionary) -> String:
	if look.has("trips"):
		return "Finish %d trips" % look.trips
	if look.has("weeks"):
		return "Do a weekly challenge" if look.weeks == 1 else "Do %d weekly challenges" % look.weeks
	return ""


## A saved decor, made safe: unknown looks go back to the default, and the
## souvenir spots kept only if each is a real, different spot.
static func cleaned(data, spot_count: int) -> Dictionary:
	var decor := DEFAULT.duplicate(true)
	if not data is Dictionary:
		return decor
	for kind in KINDS:
		var id := str(data.get(kind, decor[kind]))
		decor[kind] = find(KINDS[kind], id).id
	var frame := str(data.get("frame", ""))
	decor.frame = frame if frame.begins_with("postcard:") or frame.begins_with("photo:") else ""
	var spots = data.get("spots", {})
	if spots is Dictionary:
		var used := {}
		for id in spots:
			var spot := int(spots[id])
			if spot >= 0 and spot < spot_count and not used.has(spot):
				used[spot] = true
				decor.spots[str(id)] = spot
	return decor


## Where each souvenir in `list` sits: id -> spot index. `default_order` is
## the spot each would have in turn, and `chosen` (id -> spot) the ones
## you've moved, which win; the rest fill the spots left, in order.
static func arrange(list: Array, default_order: Array, chosen: Dictionary) -> Dictionary:
	var spots := {}
	var taken := {}
	for souvenir in list:
		if chosen.has(souvenir.id) and not taken.has(chosen[souvenir.id]):
			spots[souvenir.id] = chosen[souvenir.id]
			taken[chosen[souvenir.id]] = true
	var free := default_order.filter(func(spot): return not taken.has(spot))
	var next := 0
	for souvenir in list:
		if not spots.has(souvenir.id) and next < free.size():
			spots[souvenir.id] = free[next]
			next += 1
	return spots
