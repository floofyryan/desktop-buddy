class_name Decor
extends RefCounted
## How you've done up your garage (GameState.decor): the walls, the floor,
## the bench and shelves, the rug, what stands either side of the parking
## spot, the lamps,
## curtains at the windows, your companion's bed, a picture in a frame on
## the bench, and
## where each souvenir sits. Some looks are there from the start; others come
## from finishing trips (`trips`) or doing weekly challenges (`weeks`).

## A new garage is a wreck (the first look of each kind), and doing it up
## takes a long while: the nicer looks need many trips or weekly challenges.
const WALLS := [
	{id = "rusty", name = "Rusty Tin", base = "7a7a70", line = "4a4a44"},
	{id = "planks", name = "Plank Wall", base = "74503a", line = "4f3527", trips = 3},
	{id = "brick", name = "Red Brick", base = "86473a", line = "5e3027", trips = 6},
	{id = "pegboard", name = "Pegboard", base = "a8845a", line = "7d5f3d", trips = 10},
	{id = "teal", name = "Diner Teal", base = "3d7a76", line = "2c5c59", weeks = 3},
	{id = "tin", name = "Painted Tin", base = "c84a3a", line = "8a2e24", trips = 15},
	{id = "logs", name = "Log Cabin", base = "7a5030", line = "4f321d", trips = 20},
	{id = "stripes", name = "Striped Wallpaper", base = "5f4466", line = "4a3450", weeks = 8},
	{id = "floral", name = "Rose Wallpaper", base = "f0d8b8", line = "c8a888", trips = 30},
	{id = "stone", name = "Stone Wall", base = "9a8a78", line = "5a4a3e", trips = 40},
]
const FLOORS := [
	{id = "cracked", name = "Cracked Concrete", base = "5e5650", front = "766c64"},
	{id = "concrete", name = "Swept Concrete", base = "6e6763", front = "8a817a", trips = 4},
	{id = "boards", name = "Floorboards", base = "6e4a2e", front = "8a5e3a", trips = 8},
	{id = "checker", name = "Checkerboard", base = "2e2c36", front = "e8e4da", weeks = 4},
	{id = "herringbone", name = "Herringbone", base = "7a4a28", front = "a8703c", trips = 14},
	{id = "diamond", name = "Diamond Plate", base = "707688", front = "9aa0b4", weeks = 6},
	{id = "redtile", name = "Red Tile", base = "8a3a32", front = "a9493e", trips = 22},
	{id = "epoxy", name = "Racing Blue", base = "29466e", front = "3a5f94", weeks = 12},
	{id = "terrazzo", name = "Terrazzo", base = "d8cfc0", front = "ece4d6", trips = 35},
]
const RUGS := [
	{id = "mat", name = "Frayed Old Mat"},
	{id = "classic", name = "Red Runner", trips = 2},
	{id = "kilim", name = "Kilim", trips = 9},
	{id = "road", name = "Road Rug", weeks = 5},
	{id = "rainbow", name = "Rainbow Stripes", trips = 18},
	{id = "checker", name = "Finish Line", weeks = 10},
]
const LEFT := [
	{id = "junk", name = "Junk Pile"},
	{id = "workshop", name = "Workshop", trips = 5},
	{id = "camping", name = "Campsite", trips = 12},
	{id = "garden", name = "Potting Corner", weeks = 7},
	{id = "gym", name = "Home Gym", trips = 25},
]
const RIGHT := [
	{id = "boxes", name = "Old Couch and Boxes"},
	{id = "reading", name = "Reading Nook", trips = 7},
	{id = "kitchen", name = "Kitchenette", weeks = 4},
	{id = "arcade", name = "Arcade", trips = 16},
	{id = "music", name = "Band Corner", weeks = 9},
]
const BENCHES := [
	{id = "rusty", name = "Rotten Old Shelving"},
	{id = "workshop", name = "Pine Workbench", trips = 4},
	{id = "varnished", name = "Varnished Oak", trips = 12},
	{id = "steel", name = "Steel Workshop", weeks = 6},
	{id = "cream", name = "Painted Cream", trips = 25},
]
const LAMPS := [
	{id = "bare", name = "Bare Bulbs"},
	{id = "shop", name = "Shop Lamps", trips = 3},
	{id = "lanterns", name = "Lanterns", trips = 11},
	{id = "bulbs", name = "String of Bulbs", weeks = 5},
]
const CURTAINS := [
	{id = "none", name = "No Curtains"},
	{id = "gingham", name = "Red Gingham", color = "c8463c", trips = 6},
	{id = "sky", name = "Sky Blue", color = "6a9ed6", weeks = 7},
	{id = "velvet", name = "Plum Velvet", color = "6a2048", trips = 20},
	{id = "lace", name = "Lace", color = "f4efe0", weeks = 11},
	{id = "sunflower", name = "Sunflower", color = "e5b030", trips = 28},
]
## Your companion's bed and bowl, right of the rug: it curls up there when
## your buddy's been standing still a while, or is out on a ride.
const PET_BEDS := [
	{id = "box", name = "Cardboard Box"},
	{id = "cushion", name = "Plaid Cushion", trips = 2},
	{id = "basket", name = "Wicker Basket", trips = 9},
	{id = "donut", name = "Fluffy Donut", weeks = 3},
	{id = "velvet", name = "Royal Velvet", trips = 24},
]
const DEFAULT := {wall = "rusty", floor = "cracked", bench = "rusty", rug = "mat", left = "junk", right = "boxes",
		lamps = "bare", curtains = "none", petbed = "box", frame = "", spots = {}, seen = []}
## Trips it takes for the cobwebs, rust stains and dust of a new garage to
## fade away, and for the cracked window to be fixed.
const CLEAN_TRIPS := 30
const WINDOW_TRIPS := 4
## More than the garage will ever have spots for souvenirs (the room checks).
const MAX_SPOTS := 1000
const KINDS := {wall = WALLS, floor = FLOORS, bench = BENCHES, rug = RUGS, left = LEFT, right = RIGHT,
		lamps = LAMPS, curtains = CURTAINS, petbed = PET_BEDS}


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


## Every look you've earned, as "kind:id" (not the ones you start with).
static func earned(trips: int, weeks: int) -> Array:
	var keys := []
	for kind in KINDS:
		for look in KINDS[kind]:
			if (look.has("trips") or look.has("weeks")) and unlocked(look, trips, weeks):
				keys.append("%s:%s" % [kind, look.id])
	return keys


## The look a "kind:id" key names, with its kind.
static func by_key(key: String) -> Dictionary:
	var parts := key.split(":")
	var look: Dictionary = find(KINDS[parts[0]], parts[1]).duplicate()
	look.kind = parts[0]
	return look


## How grimy the garage still is, 1 (new) to 0, after `trips` trips.
static func grime(trips: int) -> float:
	return clampf(1.0 - float(trips) / CLEAN_TRIPS, 0.0, 1.0)


## A saved decor, made safe: unknown looks go back to the default, and the
## souvenir spots kept only if each is a real, different spot.
static func cleaned(data, spot_count: int) -> Dictionary:
	var decor := DEFAULT.duplicate(true)
	if not data is Dictionary:
		return decor
	for kind in KINDS:
		var id := str(data.get(kind, decor[kind]))
		decor[kind] = find(KINDS[kind], id).id
	var seen = data.get("seen", [])
	if seen is Array:
		for key in seen:
			var parts := str(key).split(":")
			if parts.size() == 2 and KINDS.has(parts[0]) and find(KINDS[parts[0]], parts[1]).id == parts[1] \
					and not decor.seen.has(str(key)):
				decor.seen.append(str(key))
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
