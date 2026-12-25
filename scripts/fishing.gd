class_name Fishing
## Fishing by the road. Right-click your buddy and pick "Go fishing": they
## cast a line into whatever water's by the road there (a farm pond on the
## plains, the surf on the coast, a glacier lake up north), and you watch the
## bobber. When it dips under, click your buddy (or the bobber) quickly to
## hook the fish. Each kind you catch goes in the Fish log on the Garage's
## Collection tab, with the biggest you've had.
##
## The fish are drawn in code from a few pixel shapes (FISH_SHAPES), in each
## fish's own colours and markings, so there are no pictures to keep.

## What there is to fish in, by the scenery region (Route stops' `region`).
## Regions not here (the dry deserts) have no water to fish in.
const WATERS := {
	plains = "a farm pond", prairie = "a stock pond", redrock = "the Colorado River", seacoast = "the harbour",
	forest = "a redwood creek", blueridge = "a mountain stream", gulf = "the Gulf", lowcountry = "a tidal creek",
	pacific = "the Pacific surf", trace = "a creek by the Trace", superior = "Lake Superior", sagebrush = "a reservoir",
	newengland = "a millpond", hillcountry = "a spring-fed river", frontrange = "a mountain lake",
	delta = "the Mississippi", northwoods = "a north-woods lake", aspens = "a beaver pond",
	snakeriver = "the Snake River", keystone = "a trout stream", icefields = "a glacier lake",
	highdesert = "a desert reservoir", cascades = "a mountain lake", bigsky = "a blue-ribbon river",
	trail = "the Platte", rainforest = "the sea below the road", outerbanks = "the surf",
	highsierra = "an alpine lake", geysers = "the Yellowstone River", eastsierra = "a Sierra creek",
	transpecos = "the Rio Grande", lakeshore = "Lake Michigan", keys = "the flats", hanacoast = "the reef",
	rockies = "a mountain stream", meadows = "a meadow creek", interior = "the Tanana River",
	glacier = "a glacier-fed lake", yukon = "a Yukon lake", tetons = "the Snake River", northshore = "the reef",
	gorge = "the Columbia", everglades = "the mangroves", canyon = "the Colorado River", bowvalley = "the Bow River",
	boreal = "a boreal lake", athabasca = "the Athabasca River", alpine = "an alpine lake",
	peace = "the Peace River", northrockies = "a mountain lake", kluane = "Kluane Lake", coast = "the pier",
	badlands = "a prairie reservoir",
	taubertal = "the Tauber", franconia = "a village pond", ries = "the Wörnitz", lechfeld = "the Lech",
	pfaffenwinkel = "a moor lake", allgau = "the Forggensee",
}

## How often each rarity bites, against the others in the same water.
const RARITY_WEIGHT := {1: 10.0, 2: 4.0, 3: 1.0}
const RARITY_NAME := {1: "Common", 2: "Uncommon", 3: "Rare"}

## [id, name, shape, [body, belly, markings], markings, rarity (1 common, 2
## uncommon, 3 rare), [smallest, biggest] in inches, regions, a line about it].
## Markings: bars (up and down), stripe (one along the side), lines (several
## along), band (a pink band), spots, tailspot (one by the tail), plain.
const FISH := [
	["bluegill", "Bluegill", "deep", ["5f7d8c", "e9a640", "3c4f5e"], "bars", 1, [4, 10],
		["plains", "prairie", "trace", "delta", "newengland", "keystone", "hillcountry", "lowcountry", "blueridge", "trail", "badlands"],
		"The first fish half of America ever caught, off a dock with a worm."],
	["largemouth", "Largemouth Bass", "trout", ["6e8a3e", "e8e2b0", "2f3f1e"], "stripe", 1, [10, 22],
		["plains", "prairie", "delta", "trace", "gulf", "hillcountry", "lowcountry", "everglades", "keystone", "newengland", "blueridge"],
		"Big mouth, big jump: it shakes its head out of the water to throw the hook."],
	["catfish", "Channel Catfish", "cat", ["7a8794", "e6e2d8", "3a404a"], "spots", 1, [12, 30],
		["plains", "prairie", "delta", "trace", "trail", "badlands", "redrock", "canyon", "transpecos", "hillcountry", "gulf"],
		"Whiskers like a cat, and it finds its supper by smell in muddy water. Best fried."],
	["carp", "Common Carp", "deep", ["b89a4a", "eadcb0", "7a6430"], "plain", 1, [12, 30],
		["plains", "delta", "trail", "badlands", "sagebrush", "highdesert", "franconia", "ries", "lechfeld", "pfaffenwinkel"],
		"Big golden scales and a little moustache. Strong enough to pull your buddy in."],
	["crappie", "Crappie", "deep", ["c9ccb8", "f0eee0", "3e4a3a"], "spots", 2, [7, 14],
		["plains", "prairie", "delta", "trace", "keystone"],
		"Silvery and speckled; they school round sunken trees in the spring."],
	["perch", "Yellow Perch", "deep", ["d8b84a", "f0ead0", "4a5a2a"], "bars", 1, [6, 12],
		["lakeshore", "superior", "northwoods", "newengland", "taubertal", "ries", "allgau"],
		"Gold with dark bars and orange fins. A Friday fish fry favourite round the Great Lakes."],
	["smallmouth", "Smallmouth Bass", "trout", ["9a7a4a", "e8dcc0", "5a4a2a"], "bars", 1, [10, 20],
		["keystone", "northwoods", "lakeshore", "superior", "blueridge", "snakeriver", "newengland"],
		"Bronze and full of fight, from rocky rivers and clear lakes."],
	["guadalupe", "Guadalupe Bass", "trout", ["6a7a3a", "e8e4c0", "3a3a1a"], "spots", 2, [8, 15],
		["hillcountry"],
		"Found only in the Hill Country's spring-fed rivers. The state fish of Texas."],
	["walleye", "Walleye", "trout", ["b89a4a", "ece4c4", "5a4a2a"], "bars", 2, [14, 28],
		["northwoods", "superior", "lakeshore", "boreal", "peace", "badlands", "bigsky"],
		"Named for its big glassy eyes, which see in the dark. Minnesota's state fish."],
	["pike", "Northern Pike", "long", ["5d7a4a", "e8e6c8", "d6d8a8"], "spots", 2, [18, 40],
		["northwoods", "superior", "boreal", "peace", "interior", "yukon", "kluane", "athabasca", "lakeshore",
		"franconia", "ries", "allgau"],
		"All teeth. It lies still in the weeds, then strikes like lightning."],
	["muskie", "Muskellunge", "long", ["9aa070", "ece8cc", "5a5e3a"], "bars", 3, [30, 54],
		["northwoods", "superior"],
		"The fish of ten thousand casts. Catch one and you'll never stop talking about it."],
	["lake_trout", "Lake Trout", "trout", ["6e7a7e", "e8e8e0", "d8dcd0"], "spots", 2, [16, 36],
		["superior", "kluane", "yukon", "icefields", "athabasca", "glacier", "tetons", "northrockies", "boreal"],
		"Lives deep in cold northern lakes, and can live longer than you."],
	["rainbow", "Rainbow Trout", "trout", ["8aa07a", "eceee2", "e0708a"], "band", 1, [9, 22],
		["rockies", "frontrange", "aspens", "alpine", "cascades", "gorge", "meadows", "highsierra", "eastsierra", "bigsky",
		"glacier", "snakeriver", "geysers", "sagebrush", "highdesert", "canyon", "redrock", "keystone", "blueridge", "bowvalley",
		"taubertal", "lechfeld", "pfaffenwinkel", "allgau"],
		"A pink stripe down silver sides, and it leaps when it's hooked."],
	["brook", "Brook Trout", "trout", ["4a6a4a", "e8804a", "e8d870"], "spots", 2, [6, 14],
		["blueridge", "newengland", "northwoods", "superior", "keystone"],
		"Green back, red-dotted sides, orange belly: the jewel of the eastern streams."],
	["cutthroat", "Cutthroat Trout", "trout", ["9a9a5a", "f0dcc0", "3a3a2a"], "spots", 2, [10, 20],
		["tetons", "geysers", "bigsky", "glacier", "rockies", "frontrange", "aspens", "alpine", "snakeriver"],
		"Named for the red slash under its jaw. Yellowstone's own trout."],
	["golden", "Golden Trout", "trout", ["e0a640", "e05040", "5a6a3a"], "bars", 3, [6, 12],
		["highsierra", "eastsierra", "meadows"],
		"California's state fish, found only in the highest Sierra lakes. Gold, with a red belly."],
	["apache", "Apache Trout", "trout", ["b8a040", "f0e0a0", "3a3a1a"], "spots", 3, [8, 14],
		["redrock", "canyon"],
		"Arizona's own trout, golden and spotted, back from the brink in mountain creeks."],
	["grayling", "Arctic Grayling", "trout", ["8a8aa0", "dcdce8", "7a5aa0"], "spots", 2, [10, 18],
		["yukon", "interior", "kluane", "northrockies", "peace"],
		"A sail of a back fin, speckled purple. Lives where the rivers run clear and cold."],
	["dolly", "Dolly Varden", "trout", ["6a7a6a", "f0e8e0", "e86a6a"], "spots", 2, [10, 20],
		["kluane", "yukon", "northrockies"],
		"Named for a girl in a pink-spotted dress in a Charles Dickens novel."],
	["bull", "Bull Trout", "trout", ["6a7060", "f0e0c8", "e8b0a0"], "spots", 3, [16, 30],
		["athabasca", "icefields", "bowvalley", "glacier"],
		"A char of glacier-fed rivers, rare now. Pale pink spots on olive. Let it go gently."],
	["chinook", "Chinook Salmon", "trout", ["7a8a9a", "ececf0", "2a3240"], "spots", 2, [24, 42],
		["pacific", "forest", "cascades", "gorge", "interior"],
		"The king salmon: the biggest of them, home from the sea to the river it was born in."],
	["sockeye", "Sockeye Salmon", "trout", ["c83a3a", "e8d0c0", "4a7a4a"], "plain", 2, [20, 30],
		["interior", "gorge"],
		"Bright red with a green head when it swims upriver to spawn."],
	["steelhead", "Steelhead", "trout", ["8a9aa8", "eef0f2", "d87a8a"], "band", 2, [20, 34],
		["pacific", "forest", "gorge", "cascades"],
		"A rainbow trout that went to sea, and came back big."],
	["lingcod", "Lingcod", "long", ["7a6a4a", "d8d0b0", "4a3a2a"], "spots", 2, [20, 40],
		["pacific", "forest"],
		"Big head, lots of teeth, and sometimes blue-green inside."],
	["kelp_bass", "Calico Bass", "trout", ["6a6a4a", "e8e0c8", "e8e0b0"], "spots", 1, [10, 20],
		["coast", "pacific"],
		"Checkered like calico, from the kelp beds off Southern California."],
	["striper", "Striped Bass", "trout", ["8a9aa0", "f0f0f0", "3a4048"], "lines", 1, [16, 36],
		["newengland", "seacoast", "outerbanks", "coast"],
		"Seven dark stripes. They run up the coast every spring."],
	["mackerel", "Atlantic Mackerel", "trout", ["3a7a8a", "f0f2f4", "1a2a3a"], "bars", 1, [10, 16],
		["seacoast", "newengland"],
		"Wavy black bars on green-blue. They come in schools off the Maine coast."],
	["redfish", "Red Drum", "trout", ["c87a4a", "f0d8c0", "1a1a1a"], "tailspot", 1, [16, 34],
		["gulf", "outerbanks", "lowcountry", "everglades", "keys"],
		"Copper-red, with a black spot by its tail to fool the birds into grabbing the wrong end."],
	["seatrout", "Speckled Trout", "trout", ["8a9a9a", "eeeeea", "2a3a3a"], "spots", 1, [12, 22],
		["gulf", "lowcountry", "outerbanks", "everglades"],
		"Not really a trout at all: a spotted drum of the salt marshes."],
	["snook", "Snook", "trout", ["b4b49a", "f0f0e8", "1a1a1a"], "stripe", 2, [20, 36],
		["everglades", "keys"],
		"A black line down its side. It hides in the mangrove roots."],
	["bonefish", "Bonefish", "trout", ["c8d0d0", "f4f6f6", "8a9aa0"], "lines", 3, [16, 28],
		["keys"],
		"The grey ghost of the shallow flats. Fast as anything."],
	["tarpon", "Tarpon", "long", ["b8c4cc", "f4f6f8", "6a8aa0"], "plain", 3, [40, 80],
		["everglades", "keys", "gulf"],
		"The silver king: scales like coins, and it jumps as high as a house."],
	["gar", "Alligator Gar", "long", ["6a6a4a", "c8c4a0", "3a3a2a"], "spots", 3, [36, 84],
		["delta", "gulf", "trace", "transpecos"],
		"A living fossil with a snout like a gator's. Bigger than your buddy."],
	["sturgeon", "White Sturgeon", "long", ["8a8a8a", "e0e0e0", "5a5a5a"], "plain", 3, [48, 120],
		["snakeriver", "gorge"],
		"Its kind is older than the dinosaurs, and it's the biggest fish in North America's rivers."],
	["papio", "Papio", "deep", ["9aa8b8", "e8ecf0", "3a6ab8"], "spots", 1, [8, 18],
		["hanacoast", "northshore", "rainforest"],
		"A young trevally, caught off the rocks. Grown up, it's an ulua."],
	["mahi", "Mahi-mahi", "deep", ["4ab08a", "f0d850", "3a8ad8"], "spots", 3, [24, 48],
		["hanacoast", "northshore", "keys", "rainforest"],
		"Gold, green and blue. 'Strong-strong' in Hawaiian, and it is."],
]

## The fish drawn facing right, a character a pixel: X body, B belly, F fin,
## T tail, E eye, W whisker. Markings go on the body.
const FISH_SHAPES := {
	trout = [
		"......FFF.......",
		"T...XXXXXXXXX...",
		"TT.XXXXXXXXXXXX.",
		".TXXXXXXXXXXXEXX",
		"TT.BBBBBBBBBBBB.",
		"T...BBBBBBBBB...",
		"......F...F.....",
	],
	deep = [
		"....FFFFF....",
		"...XXXXXXXX..",
		"T.XXXXXXXXXX.",
		"TTXXXXXXXXEXX",
		"TTXXXXXXXXXXX",
		"T.BBBBBBBBBB.",
		"...BBBBBBBB..",
		".....F..F....",
	],
	long = [
		"..........FF........",
		"T..XXXXXXXXXXXXXXX..",
		"TTXXXXXXXXXXXXXXXEXX",
		"T..BBBBBBBBBBBBBBBBB",
		"........F.....F.....",
	],
	cat = [
		".....FF.........",
		"T..XXXXXXXXXXX..",
		"TTXXXXXXXXXXXEXX",
		"T..BBBBBBBBBBBBW",
		"....F......F.W..",
		".............W..",
	],
}

## How long the line takes to land, how long the bobber stays under when a
## fish bites, how long reeling in takes, and how many bites you can miss
## before they stop biting.
const CAST_TIME := 0.7
const BITE_WINDOW := 1.4
const REEL_TIME := 1.2
const WAIT := Vector2(3.0, 9.0)
const MAX_MISSES := 3
## Bonus feet for the first of each kind you catch.
const FIRST_CATCH_FEET := 500

const CAST_LINES := ["Let's see what's biting!", "Casting off!", "Gone fishin'!", "Here, fishy fishy..."]
const MISS_LINES := ["Aw, it got away!", "Too slow! It took the worm.", "Missed it! Watch the bobber..."]
const EARLY_LINE := "Not yet! Wait for the bobber to go under, then click."
const GONE_LINES := ["They're not biting today.", "Nothing doing. Maybe later!"]
const DRY_LINES := ["Not a drop of water round here to fish in!", "No fish out here, just sand and sky."]


## The water to fish in where `region` is ("" if none).
static func water(region: String) -> String:
	return WATERS.get(region, "")


static func as_dict(fish: Array) -> Dictionary:
	return {id = fish[0], name = fish[1], shape = fish[2], colours = fish[3].map(func(c): return Color(c)),
			markings = fish[4], rarity = fish[5], sizes = fish[6], regions = fish[7], about = fish[8]}


static func find(id: String) -> Dictionary:
	for fish in FISH:
		if fish[0] == id:
			return as_dict(fish)
	return {}


static func all() -> Array:
	return FISH.map(func(fish): return as_dict(fish))


## The fish that live where `region` is.
static func here(region: String) -> Array:
	return all().filter(func(fish): return region in fish.regions)


## A fish on the line where `region` is: {fish, inches}, or {} if there's
## no water there. Rarer fish bite less often, and big ones less often
## than small.
static func pick(region: String, rng: RandomNumberGenerator) -> Dictionary:
	var fish := here(region)
	if fish.is_empty():
		return {}
	var total := 0.0
	for each in fish:
		total += RARITY_WEIGHT[each.rarity]
	var roll := rng.randf() * total
	var chosen: Dictionary = fish.back()
	for each in fish:
		roll -= RARITY_WEIGHT[each.rarity]
		if roll <= 0.0:
			chosen = each
			break
	var sizes: Array = chosen.sizes
	var inches := roundi(lerpf(sizes[0], sizes[1], pow(rng.randf(), 1.8)))
	return {fish = chosen, inches = inches}


## Draws `fish` with its top-left at `at`, `px` units a pixel, facing right
## (or left with `facing` -1). `shade` draws it as a flat silhouette of that
## colour instead (for the ones not caught yet).
static func draw_fish(canvas: CanvasItem, fish: Dictionary, at: Vector2, px: float, facing := 1.0,
		shade := Color(0, 0, 0, 0)) -> void:
	var rows: Array = FISH_SHAPES[fish.shape]
	var width: int = rows[0].length()
	var colours: Array = fish.colours
	var body: Color = colours[0]
	var belly: Color = colours[1]
	var mark: Color = colours[2]
	var eye_row := 0
	for y in rows.size():
		if "E" in rows[y]:
			eye_row = y
	for y in rows.size():
		var row: String = rows[y]
		for x in width:
			var c := row[x]
			if c == ".":
				continue
			var colour := body
			match c:
				"B":
					colour = belly
				"F", "T":
					colour = body.darkened(0.25)
				"E":
					colour = Color("1a1a22")
				"W":
					colour = mark
				"X":
					colour = _marking(fish.markings, x, y, width, eye_row, body, mark)
			if shade.a > 0.0:
				colour = shade
			var cx := x if facing >= 0.0 else width - 1 - x
			canvas.draw_rect(Rect2(at + Vector2(cx, y) * px, Vector2(px, px)), colour)


static func _marking(markings: String, x: int, y: int, width: int, eye_row: int, body: Color, mark: Color) -> Color:
	match markings:
		"bars":
			return mark if x % 3 == 1 and x > 2 and x < width - 3 else body
		"stripe":
			return mark if y == eye_row and x > 2 and x < width - 3 else body
		"lines":
			return mark if (y == eye_row or y == eye_row - 2) and x > 2 and x < width - 3 else body
		"band":
			return body.lerp(mark, 0.75) if y == eye_row and x > 2 and x < width - 3 else body
		"spots":
			return mark if (x * 7 + y * 5) % 6 == 0 else body
		"tailspot":
			return mark if x == 3 and y == eye_row else body
	return body


## The size of a fish's picture in pixels (before `px`).
static func art_size(fish: Dictionary) -> Vector2:
	var rows: Array = FISH_SHAPES[fish.shape]
	return Vector2(rows[0].length(), rows.size())


## One go at fishing: cast, wait for a bite, hook it (or miss), reel in.
## The buddy draws it and passes on the clicks; this keeps the time.
class Line extends RefCounted:
	## cast (the line flying out), wait, bite (the bobber under: click now!),
	## reel (a fish coming in), done.
	var phase := "cast"
	var time := 0.0
	var wait := 0.0
	var misses := 0
	var region := ""
	## The fish on the line once one bites: {fish, inches} (Fishing.pick).
	var catch := {}
	## How it ended: caught, gone (they stopped biting), or "".
	var result := ""
	var warned := false
	var _rng: RandomNumberGenerator
	var _nibbles: Array = []

	func _init(where: String, rng: RandomNumberGenerator = null) -> void:
		region = where
		_rng = rng if rng else RandomNumberGenerator.new()
		if rng == null:
			_rng.randomize()

	## Moves the time on; returns what happened: "landed" (the bobber's in
	## the water), "bite", "missed", "caught", "gone", or "".
	func update(delta: float) -> String:
		time += delta
		match phase:
			"cast":
				if time >= Fishing.CAST_TIME:
					_start_waiting()
					return "landed"
			"wait":
				if time >= wait:
					phase = "bite"
					time = 0.0
					catch = Fishing.pick(region, _rng)
					return "bite"
			"bite":
				if time >= Fishing.BITE_WINDOW:
					misses += 1
					catch = {}
					if misses >= Fishing.MAX_MISSES:
						phase = "done"
						result = "gone"
						return "gone"
					_start_waiting()
					return "missed"
			"reel":
				if time >= Fishing.REEL_TIME:
					phase = "done"
					result = "caught"
					return "caught"
		return ""

	## A click on the buddy or the bobber: "hooked" if a fish was biting,
	## "early" if not yet (the fish is put off a little), else "".
	func hook() -> String:
		match phase:
			"bite":
				phase = "reel"
				time = 0.0
				return "hooked"
			"wait":
				wait += 1.5
				return "early"
		return ""

	## How far under the bobber is: 0 floating, 1 pulled right under, with
	## little twitches from fish nibbling at the bait while you wait.
	func dip() -> float:
		match phase:
			"bite":
				return clampf(time * 8.0, 0.0, 1.0)
			"wait":
				for at in _nibbles:
					var since: float = time - at
					if since >= 0.0 and since < 0.25:
						return 0.35 * sin(since / 0.25 * PI)
		return 0.0

	func _start_waiting() -> void:
		phase = "wait"
		time = 0.0
		wait = _rng.randf_range(Fishing.WAIT.x, Fishing.WAIT.y)
		_nibbles.clear()
		for i in _rng.randi_range(0, 2):
			_nibbles.append(_rng.randf_range(0.8, maxf(1.0, wait - 0.8)))
