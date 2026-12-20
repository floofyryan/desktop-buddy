class_name Mishaps
## Mishaps on the road. Every so often (a couple of times a day at most)
## something goes wrong with the ride: a flat tire, an empty tank, a horse
## that throws a shoe, cows on the tracks. Your buddy stops, and your typing
## fixes it: the next FIX_KEYS keys go into the repair, and clicking your
## buddy helps too (each click is worth CLICK_KEYS keys). Nothing is lost:
## the miles those keys would have gone come back once it's fixed, with a
## bonus for the help.

const FIX_KEYS := 150
const CLICK_KEYS := 12
const BONUS_FEET := 300
## Keys between one mishap and the next chance of another.
const GAP := Vector2i(9000, 16000)
const MAX_PER_DAY := 2

## {id, name (for the log), rides (vehicle ids), start (what your buddy
## says), fix (said when it's fixed), prop (drawn by the ride while it's
## being fixed), sound}.
const KINDS := [
	{id = "flat", name = "Flat tire", rides = ["car", "offroad", "bike", "skateboard"],
			start = "Pssst... we've got a flat tire!", fix = "Spare's on. Back on the road!", prop = "jack", sound = "hiss"},
	{id = "gas", name = "Out of gas", rides = ["car", "offroad", "snowmobile", "airboat"],
			start = "Sputter... cough... we're out of gas!", fix = "Topped up from the can. Let's roll!", prop = "gascan", sound = "groan"},
	{id = "overheat", name = "Overheated engine", rides = ["car", "offroad", "steamer", "train"],
			start = "Uh oh, the engine's overheating!", fix = "Cooled down and topped up with water. Onward!", prop = "steam", sound = "hiss"},
	{id = "chain", name = "Chain off", rides = ["bike"],
			start = "Clunk! The chain came off.", fix = "Chain's back on. Pedal power!", prop = "wrench", sound = "clack"},
	{id = "shoelace", name = "Untied shoelace", rides = ["feet"],
			start = "Hold on, my shoelace came undone.", fix = "Double-knotted this time!", prop = "", sound = "thunk"},
	{id = "pebble", name = "Pebble in the shoe", rides = ["feet", "horse"],
			start = "Ow, ow, a pebble in my shoe!", fix = "Got it out. Much better!", prop = "pebble", sound = "thunk"},
	{id = "horseshoe", name = "Thrown shoe", rides = ["horse"],
			start = "Whoa! Our horse threw a shoe.", fix = "New shoe, good as new. Giddy up!", prop = "horseshoe", sound = "clack"},
	{id = "weeds", name = "Tangled in weeds", rides = ["boat", "steamer", "lobsterboat", "ferry", "freighter", "airboat"],
			start = "We're tangled up in weeds!", fix = "All untangled. Full steam ahead!", prop = "weeds", sound = "splash"},
	{id = "leak", name = "Springing a leak", rides = ["boat", "tube", "surfboard", "lobsterboat"],
			start = "Is it me, or are we a bit... soggy? A leak!", fix = "Patched up and bailed out. Dry again!", prop = "patch", sound = "splash"},
	{id = "cows", name = "Cows on the tracks", rides = ["train"],
			start = "Cows on the tracks! Everybody wait...", fix = "They've wandered off. All aboard!", prop = "cow", sound = "whistle"},
	{id = "bird", name = "Bird on the wing", rides = ["plane", "glider", "carpet", "spaceship"],
			start = "Hey, a bird's landed on us and won't budge!", fix = "Off it goes. Up, up and away!", prop = "bird", sound = "chirp"},
]


static func find(id: String) -> Dictionary:
	for kind in KINDS:
		if kind.id == id:
			return kind
	return {}


## The mishaps that can happen to `ride` (a vehicle id).
static func for_ride(ride: String) -> Array:
	return KINDS.filter(func(kind): return ride in kind.rides)


## A mishap for `ride`, or {} if none can happen to it.
static func pick(ride: String, rng: RandomNumberGenerator) -> Dictionary:
	var kinds := for_ride(ride)
	if kinds.is_empty():
		return {}
	return kinds[rng.randi() % kinds.size()]
