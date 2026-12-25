class_name Wildlife
## The animals that turn up by the road, for the field guide. Each region
## has its own: jackrabbits on the plains, moose up north, alligators in the
## Everglades, and, once in a blue moon, Bigfoot in the northwest woods.
##
## Where they stand is worked out from the road itself (one in ONE_IN of the
## scenery's slots has an animal, picked by `_roll`), so they drift by with
## the scenery and stay put when you stop typing. One you haven't logged
## glints: click it and it goes in the field guide (GameState.see_critter).
## They're drawn in code from little pixel pictures (`art`), an art pixel
## each (a little chunkier than the props, so they stand out).

## One slot (Scenery.SLOT) in this many has an animal by the road.
const ONE_IN := 34
## Darker than this (Scenery.darkness), the night ones are out.
const NIGHT := 0.45
## Each pixel of an animal's picture is this many art px.
const PX := 1.0
## How likely each rarity is, against the others where they live.
const WEIGHT := {common = 10.0, uncommon = 4.0, rare = 1.2, legendary = 0.12}
## Feet for logging a new animal, by rarity.
const FEET := {common = 150, uncommon = 300, rare = 800, legendary = 5000}
const RARITY_NAME := {common = "Common", uncommon = "Uncommon", rare = "Rare", legendary = "Legendary"}
## The pixel picture's own colours: k is an eye (or a nose), and y glows at
## night on the creatures that have eyeshine.
const EYE := Color("1a1a22")

## Every animal: its picture faces right; the letters are its colours
## (`colours`), "." is see-through. `night` ones only come out after dark;
## `hop` ones hop on the spot.
const KINDS := [
	{id = "jackrabbit", name = "Jackrabbit", rarity = "common",
		regions = ["plains", "prairie", "desert", "sagebrush", "highdesert", "transpecos", "chihuahuan", "badlands", "trail", "eastsierra"],
		about = "Really a hare, with ears like radar dishes that let the desert heat out.", hop = true,
		colours = {a = "a8865c", b = "e6d6b8", p = "d89a9a"},
		art = [".......aa.", ".......ap.", "......aap.", "......aaa.", ".....aaka.", "a.aaaaaaab", "aaaaaaaab.",
			".aaaaaaa..", ".bbaaab...", "..a..aa..."]},
	{id = "prairiedog", name = "Prairie dog", rarity = "common",
		regions = ["prairie", "plains", "badlands", "bigsky", "trail"],
		about = "Stands up on its back legs to keep watch, and barks when it sees you coming.",
		colours = {a = "b08a5a", b = "e0c89a"},
		art = ["..aa..", ".aaka.", ".aaaab", "..aab.", ".aabb.", ".aabb.", ".aabb.", ".aaab.", "aaaaa."]},
	{id = "bison", name = "Bison", rarity = "uncommon",
		regions = ["prairie", "badlands", "geysers", "bigsky", "tetons", "trail", "peace"],
		about = "The biggest animal on land in North America. They have the right of way.",
		colours = {a = "3b2a1e", b = "6a4a30", h = "e8dcc0"},
		art = ["........aaaa......", "......aaaaaaa.....", "....bbaaaaaaaah.h.", "..bbbbbaaaaaaaaaa.",
			".bbbbbbbaaaaaakaaa", "bbbbbbbbaaaaaaaaaa", "bbbbbbbbbaaaaaaaa.", ".bbbbbbbbaaaaaaa..",
			".bb..bb...aa.aa...", ".bb..bb...aa.aa...", ".bb..bb...aa.aa..."]},
	{id = "pronghorn", name = "Pronghorn", rarity = "uncommon",
		regions = ["sagebrush", "prairie", "snakeriver", "highdesert", "bigsky", "trail", "sanddunes"],
		about = "The fastest runner in the Americas: it could keep up with the car on the highway.",
		colours = {a = "c08a4a", w = "f2ece0"},
		art = ["........kk..", "........kk..", "........aaa.", "........akaa", "........aaw.", ".aaaaaaaaw..",
			"waaaaaaaaw..", "wwwwwwwww...", ".a.a...a.a..", ".a.a...a.a..", ".a.a...a.a.."]},
	{id = "roadrunner", name = "Roadrunner", rarity = "common",
		regions = ["desert", "chihuahuan", "transpecos", "hillcountry", "deathvalley", "redrock", "canyon"],
		about = "Would rather run than fly, at up to 20 miles an hour. Meep meep.",
		colours = {a = "6a5a40", b = "e8dcc0"},
		art = ["........a...", ".......aaa..", "a......akakk", "aa....aaa...", ".aaaaaaab...", "..aaaaabb...",
			"....aab.....", "....k.k.....", "....k..k...."]},
	{id = "armadillo", name = "Armadillo", rarity = "common",
		regions = ["hillcountry", "gulf", "trace", "delta", "transpecos", "lowcountry"],
		about = "Wears its own suit of armour, and jumps straight up when it's startled.",
		colours = {a = "a89a86", b = "7a6e5e", p = "d8a8a0"},
		art = ["...ababab...", "..abababab..", ".abababababp", "aabababababa", ".aaaaaaaaaka", "..a.a..a.a.."]},
	{id = "alligator", name = "Alligator", rarity = "uncommon",
		regions = ["everglades", "gulf", "delta", "lowcountry", "keys"],
		about = "Has been around since the dinosaurs, and sunbathes by the road like it owns it.",
		colours = {a = "3c5a32", b = "2a3e22", w = "f2f0e0"},
		art = ["................k.....", ".........bbbbbbbbb....", "bbbbbbbbbaaaaaaaaaaaaa",
			"..aaaaaaaaaaaaaaaawaw.", ".....a..a......a..a..."]},
	{id = "pelican", name = "Brown pelican", rarity = "common",
		regions = ["coast", "gulf", "keys", "outerbanks", "pacific", "lowcountry"],
		about = "Dives headfirst into the sea and scoops up fish in the pouch under its bill.",
		colours = {w = "f0ece0", g = "8a8070", y = "e0a040", o = "c08040"},
		art = [".....ww...", "....wwkyyy", "....ww.oo.", "....ww....", "...www....", ".gwwww....", "ggwwww....",
			"gggwww....", ".gggg.....", "...y......", "...y......", "..yy......"]},
	{id = "sealion", name = "Sea lion", rarity = "uncommon",
		regions = ["pacific"],
		about = "Lounges on the rocks in a big noisy heap, barking at everybody.",
		colours = {a = "5a4030", b = "7a5a42"},
		art = ["..........aa..", ".........aaka.", ".........aaaak", "........aaa...", ".......aaa....",
			"......aaaa....", "aa..aaaaaa....", ".aaaaaaaabb...", "..aaaaaabbb..."]},
	{id = "moose", name = "Moose", rarity = "uncommon",
		regions = ["northwoods", "boreal", "peace", "yukon", "glacier", "newengland", "superior", "bowvalley",
			"athabasca", "icefields", "kluane", "northrockies", "interior"],
		about = "Taller than the car at the shoulder, and a good swimmer too. Brake for moose.",
		colours = {a = "3a2618", b = "2a1a10", h = "c8b088", l = "8a7058"},
		art = ["..........h.h..h.h", "..........hhhhhhh.", "............aaa...", "............aaka..",
			"............aaaaaa", "...aaaaaaaaaaaaaab.", "..aaaaaaaaaaaab...", ".aaaaaaaaaaaaab...",
			".aaaaaaaaaaaa.....", ".aaaaaaaaaaa......", "..ll.ll...ll.ll...", "..ll.ll...ll.ll...",
			"..ll.ll...ll.ll...", "..ll.ll...ll.ll..."]},
	{id = "bear", name = "Black bear", rarity = "rare",
		regions = ["forest", "blueridge", "cascades", "glacier", "northwoods", "highsierra", "bowvalley", "northrockies",
			"keystone", "superior"],
		about = "Not always black: some are brown or cinnamon. Keep your picnic basket in the car.",
		colours = {a = "22201e", m = "a88660"},
		art = [".........aa...", "...aaaaaaaaaa.", "..aaaaaaaaaama", ".aaaaaaaaaaamm", ".aaaaaaaaaaa..",
			".aaaaaaaaaa...", ".aa.aa..aa.aa.", ".aa.aa..aa.aa."]},
	{id = "elk", name = "Elk", rarity = "common",
		regions = ["rockies", "frontrange", "aspens", "alpine", "tetons", "geysers", "bigsky", "glacier", "athabasca",
			"sanddunes", "bowvalley", "forest", "highsierra"],
		about = "In the autumn the bulls bugle: a high whistle you can hear across the valley.",
		colours = {a = "b08a5a", n = "5a3c26", h = "d8c8a8", w = "e8d8b0"},
		art = ["..........h...h.", "..........hh.hh.", "...........hhh..", "...........nnn..", "...........nknn",
			"...........nnnn.", "..........nnn...", "..aaaaaaaannn...", ".waaaaaaaaaan...", "wwaaaaaaaaaa....",
			".waaaaaaaaaa....", "..a.a....a.a....", "..a.a....a.a....", "..a.a....a.a...."]},
	{id = "mountaingoat", name = "Mountain goat", rarity = "uncommon",
		regions = ["alpine", "glacier", "icefields", "kluane", "northrockies", "cascades", "rockies", "athabasca"],
		about = "Climbs cliffs nothing else can, in a shaggy white coat and a beard.",
		colours = {w = "f2f0e8", g = "c8c4b8"},
		art = [".........k..", "........kk..", "........www.", "........wkww", "........www.", ".wwwwwwwww..",
			"wwwwwwwwwg..", "wwwwwwwwgg..", ".wwwwwwwg...", ".w.w...w.w..", ".k.k...k.k.."]},
	{id = "deer", name = "White-tailed deer", rarity = "common",
		regions = ["plains", "newengland", "blueridge", "trace", "keystone", "lakeshore", "superior", "northwoods",
			"meadows", "hillcountry", "delta"],
		about = "Flashes the white underside of its tail like a flag when it bounds away.",
		colours = {a = "9a6a40", w = "f2ece0"},
		art = ["..........a.a.", "..........aaa.", "..........akaa", "..........aaa.", ".........aa...",
			".w.......aa...", "wwaaaaaaaaa...", ".aaaaaaaaaa...", "..aaaaaaaa....", "..a.a...a.a...",
			"..a.a...a.a...", "..a.a...a.a..."]},
	{id = "raccoon", name = "Raccoon", rarity = "common", night = true,
		regions = ["newengland", "keystone", "blueridge", "trace", "delta", "lakeshore", "plains", "lowcountry", "gulf"],
		about = "A masked bandit who comes out after dark to see what's in the bins.",
		colours = {g = "8a8a8a", r = "3a3a3a", w = "e8e8e8", y = "f2e07a"},
		art = ["........g.g.", "........gggg", "........ryrw", "rgrg.gggwwwk", "rgrgggggggg.", ".ggggggggg..",
			"..g.g..g.g.."]},
	{id = "owl", name = "Great horned owl", rarity = "uncommon", night = true,
		regions = ["forest", "northwoods", "aspens", "sagebrush", "cascades", "gorge", "prairie", "boreal", "highdesert",
			"franconia"],
		about = "Hoots low and soft from a fence post, and turns its head almost all the way round.",
		colours = {a = "7a5a3a", b = "c8a878", y = "f2c82e", p = "6a4a30"},
		art = ["a.....a", "aaaaaaa", "ayyayya", "aykakya", "abbkbba", ".abbba.", ".ababa.", ".abbba.", "..aaa..",
			"..b.b..", "..ppp..", "..ppp..", "..ppp.."]},
	{id = "coyote", name = "Coyote", rarity = "uncommon",
		regions = ["desert", "sagebrush", "highdesert", "prairie", "redrock", "canyon", "deathvalley", "eastsierra",
			"chihuahuan", "transpecos"],
		about = "A trickster in the old stories. Sings to the moon with its whole family.",
		colours = {a = "a88a60", b = "e8d8b8"},
		art = ["...........a.a", "...........aaa", "...........akaak", "..........aab", "aa.aaaaaaaab",
			".aaaaaaaaabb", "...aaaaaaab", "...a.a..a.a", "...a.a..a.a"]},
	{id = "bighorn", name = "Bighorn sheep", rarity = "rare",
		regions = ["canyon", "redrock", "deathvalley", "eastsierra", "badlands", "rockies", "frontrange"],
		about = "The rams' curled horns can weigh as much as the rest of their bones put together.",
		colours = {a = "a07850", h = "d0b890", w = "f2ece0"},
		art = ["........hhh..", ".......hh.h..", ".......haaaa.", "........akaaa", "........aaa..", ".aaaaaaaaa...",
			"waaaaaaaaa...", "waaaaaaaaa...", ".a.a....a.a..", ".a.a....a.a.."]},
	{id = "tortoise", name = "Desert tortoise", rarity = "rare",
		regions = ["desert", "deathvalley", "chihuahuan", "highdesert"],
		about = "Spends most of the year underground, and can live to be eighty.",
		colours = {a = "8a7040", b = "5a4a2a", s = "a89070"},
		art = ["...abab.....", "..abababa...", ".ababababass", ".aaaaaaaaask", "..s.s..s.s.."]},
	{id = "nene", name = "Nēnē", rarity = "uncommon",
		regions = ["hanacoast", "rainforest", "northshore"],
		about = "Hawaii's own goose, and its state bird. Walks more than it swims.",
		colours = {k = "1a1a22", b = "d8c8a0", g = "8a7a66"},
		art = [".....kk.", ".....kkk", ".....bb.", ".....bb.", ".....bb.", "..gggggb", ".ggggggg", "gggggggg",
			".gggggg.", "...k.k.."]},
	{id = "seaturtle", name = "Green sea turtle", rarity = "rare",
		regions = ["hanacoast", "keys", "outerbanks", "northshore"],
		about = "Hauls out on the warm sand to snooze in the sun. Honu, in Hawaiian.",
		colours = {a = "4a6a3a", b = "6a8a4a", s = "a0a070"},
		art = ["....ababa......", "..abababab.....", ".ababababababss", "s.aaaaaaaaa.ssk", "ss.........s..."]},
	{id = "puffin", name = "Atlantic puffin", rarity = "rare",
		regions = ["seacoast"],
		about = "A clown of a seabird, with a bill that goes bright orange in the summer.",
		colours = {k = "1a1a22", w = "f2f2ee", o = "e87a2a", r = "c8382a"},
		art = ["..kkk.", ".kwwkk", ".kwkoo", ".kwwro", ".kkww.", "kkkww.", "kkkww.", ".kkww.", "..o.o."]},
	{id = "caribou", name = "Caribou", rarity = "uncommon",
		regions = ["yukon", "kluane", "interior", "boreal", "icefields"],
		about = "The only deer where the cows grow antlers too. They travel farther than any other land animal.",
		colours = {a = "7a6048", n = "e8dcc0", h = "d8c8a8", w = "e8dcc0"},
		art = ["..........h...h.", "..........hh.hh.", "...........hhh..", "...........aaa..", "...........akaa",
			"...........aaaa.", "..........nnn...", "..aaaaaaaannn...", ".waaaaaaaaaan...", "wwaaaaaaaaaa....",
			".waaaaaaaaaa....", "..a.a....a.a....", "..a.a....a.a....", "..a.a....a.a...."]},
	{id = "horses", name = "Wild horse", rarity = "rare",
		regions = ["outerbanks", "sagebrush", "highdesert", "badlands"],
		about = "Mustangs, and the Banker ponies on the Outer Banks: wild for hundreds of years.",
		colours = {a = "8a4a2a", m = "3a2418"},
		art = ["..........mm.....", ".........maaa....", ".........maakaa..", "........mmaaaaaa.", "........maa......",
			".......maa.......", "m.aaaaaaaa.......", "mmaaaaaaaa.......", "m.aaaaaaaa.......", "..a.a....a.a.....",
			"..a.a....a.a.....", "..a.a....a.a....."]},
	{id = "beaver", name = "Beaver", rarity = "uncommon",
		regions = ["aspens", "superior", "northwoods", "boreal", "peace", "gorge", "snakeriver", "newengland"],
		about = "Builds dams, and its own pond to go with them. Slaps its tail as a warning.",
		colours = {a = "6a4228", t = "3a2a20", w = "f2e8c8"},
		art = ["........aaa.", "...aaaaaaaka", "..aaaaaaaaaa", "ttaaaaaaaaw.", "ttt.a....a.."]},
	{id = "spoonbill", name = "Roseate spoonbill", rarity = "uncommon",
		regions = ["everglades", "keys", "gulf"],
		about = "Pink as a flamingo, and sweeps its spoon-shaped bill through the shallows for shrimp.",
		colours = {p = "e898a8", w = "f2ece8", g = "a8a8a0", r = "c83a4a"},
		art = [".....ww....", ".....wkggg.", ".....pp..gg", ".....pp....", "..pppppp...", ".ppppppp...", "pprpppp....",
			"..ppppp....", "....p......", "....p......", "....p......"]},
	{id = "eagle", name = "Bald eagle", rarity = "rare",
		regions = ["superior", "glacier", "interior", "delta", "kluane", "yukon", "snakeriver", "lakeshore"],
		about = "Not bald at all: \"balde\" used to mean white. Builds the biggest nest of any bird.",
		colours = {w = "f2f2ee", a = "3a2a1e", y = "e8b030"},
		art = ["......ww..", ".....wwkw.", ".....wwwyy", "....aaaw..", "...aaaaa..", "..aaaaaa..", ".aaaaaaa..",
			"aaaaaaa...", "..ww.y....", ".www......"]},
	{id = "bananaslug", name = "Banana slug", rarity = "common",
		regions = ["forest", "cascades", "gorge"],
		about = "Bright yellow and as long as your hand. Slow, but it gets there in the end, like us.",
		colours = {a = "e8c832", b = "b89a1a"},
		art = ["..........a.a", "...........aa", ".aaaaaaaaaaak", "baaaaaaaaaaab", ".bbbbbbbbbbb."]},
	{id = "roedeer", name = "Roe deer", rarity = "common",
		regions = ["taubertal", "franconia", "ries", "lechfeld", "pfaffenwinkel", "allgau"],
		about = "A small deer of the woods' edges, out in the fields at dawn. Barks like a dog when it's startled.",
		colours = {a = "a8683a", w = "f2ece0", h = "6a4a2a"},
		art = ["..........h.h", "..........aaa", "..........akaa", ".........aaa..", ".........aa...", "waaaaaaaaa....",
			"waaaaaaaaa....", ".aaaaaaaa.....", "..a.a..a.a....", "..a.a..a.a....", "..a.a..a.a...."]},
	{id = "stork", name = "White stork", rarity = "uncommon",
		regions = ["taubertal", "franconia", "ries", "lechfeld"],
		about = "Back from Africa every spring to the same big nest on the same church roof. Clatters its red bill.",
		colours = {w = "f2f2ee", a = "2a2a30", r = "d83a2a"},
		art = ["....ww.", "...wwkr", "...ww..rr", "...w.....", "..www....", ".wwwww...", "aawwww...", ".aawww...",
			"...r.r...", "...r.r...", "...r.r..."]},
	{id = "redsquirrel", name = "Red squirrel", rarity = "common",
		regions = ["franconia", "pfaffenwinkel", "allgau", "taubertal"],
		about = "Rusty red with tufts on its ears, and hides nuts all autumn that it never finds again.",
		hop = true,
		colours = {a = "c0582a", w = "f2e0c8"},
		art = ["aa....a.a.", "aaa...aaa.", ".aa...aka.", ".aa..aaaa.", "..aaaaww..", "..aaaaw...", "...a..a..."]},
	{id = "chamois", name = "Chamois", rarity = "rare",
		regions = ["allgau"],
		about = "A wild goat of the Alps with little hooked horns, leaping about the cliffs as if they were stairs.",
		colours = {a = "7a5a3a", w = "e8dcc8", h = "1a1a22"},
		art = ["..........h.h.", "..........hhh.", "..........awak", "..........aww.", ".........aa...",
			".aaaaaaaaaa...", "aaaaaaaaaaa...", ".aaaaaaaaa....", "..a.a...a.a...", "..a.a...a.a..."]},
	{id = "jackalope", name = "Jackalope", rarity = "legendary",
		regions = ["sagebrush", "prairie", "trail", "highdesert", "bigsky"],
		about = "A jackrabbit with antlers, said to sing in a cowboy's voice. You saw it. Nobody will believe you.",
		hop = true,
		colours = {a = "a8865c", b = "e6d6b8", p = "d89a9a", h = "d8c8a8"},
		art = ["......h..h", ".....hh.hh", "......hhh.", ".......aa.", ".......ap.", "......aap.", "......aaa.",
			".....aaka.", "a.aaaaaaab", "aaaaaaaab.", ".aaaaaaa..", ".bbaaab...", "..a..aa..."]},
	{id = "bigfoot", name = "Bigfoot", rarity = "legendary",
		regions = ["forest", "cascades", "gorge"],
		about = "Sasquatch! Eight feet tall and shy of cameras. You'll be telling people about this for years.",
		colours = {a = "5a3a26", b = "8a6a4a"},
		art = ["...aaa...", "..aaaaa..", "..abkba..", "..abbba..", "...aaa...", ".aaaaaaa.", "aaaaaaaaa", "aa.aaa.aa",
			"aa.aaa.aa", "aa.aaa.aa", "b..aaa..b", "...aaa...", "...aaa...", "..aa.aa..", "..a...a..", "..a...a..",
			".aa...aa."]},
]


static func find(id: String) -> Dictionary:
	for kind in KINDS:
		if kind.id == id:
			return kind
	return {}


## The animals that live in a region, at the time of day (night: dark enough
## for the night ones, and then only they and the others that stay out).
static func for_region(region: String, night: bool) -> Array:
	return KINDS.filter(func(kind): return region in kind.regions and (night or not kind.get("night", false)))


## The animal by the road at a slot of the scenery, or {} for none. The same
## slot always has the same one (so it's still there when you look again).
static func at_slot(slot: int, region: String, night: bool) -> Dictionary:
	var roll := _roll(slot, region)
	if roll % ONE_IN != 0:
		return {}
	var here := for_region(region, night)
	if here.is_empty():
		return {}
	var total := 0.0
	for kind in here:
		total += WEIGHT[kind.rarity]
	var pick := float((roll / ONE_IN) % 100000) / 100000.0 * total
	for kind in here:
		pick -= WEIGHT[kind.rarity]
		if pick < 0.0:
			return kind
	return here[-1]


static func _roll(slot: int, region: String) -> int:
	return absi(hash("critter %d %s" % [slot, region]))


## The animals in view: {n (the slot), kind, at (art px, top-left), size,
## facing}. `left` is the world x of the window's left edge, as in Scenery.
static func in_view(region: String, left: float, width: float, floor_y: float, night: bool, slot_size: float) -> Array:
	var out := []
	for slot in range(floori((left - 20.0) / slot_size), floori((left + width) / slot_size) + 1):
		var kind := at_slot(slot, region, night)
		if kind.is_empty():
			continue
		var roll := _roll(slot, region)
		var size := art_size(kind)
		var x := slot * slot_size + float((roll / 13) % 7) - left
		out.append({n = slot, kind = kind, at = Vector2(snappedf(x, 0.5), floor_y - 2.5 - size.y), size = size,
				facing = 1.0 if (roll / 91) % 3 != 0 else -1.0})
	return out


## The picture's size, in art px.
static func art_size(kind: Dictionary) -> Vector2:
	var wide := 0
	for row in kind.art:
		wide = maxi(wide, row.length())
	return Vector2(wide, kind.art.size()) * PX


## The click box of one in view (art px): a little bigger than the animal.
static func box(critter: Dictionary) -> Rect2:
	return Rect2(critter.at, critter.size).grow(1.5)


## Draws an animal's picture with its top-left at `at`, each pixel `px`
## big. `tint` lights it like the scenery (or shades it, for the field
## guide's unknown ones: then every pixel is `shade`). Eyeshine (y) glows by
## `glow`.
static func draw(canvas: CanvasItem, kind: Dictionary, at: Vector2, px: float, facing := 1.0,
		tint := Color.WHITE, shade := Color(0, 0, 0, 0), glow := 0.0) -> void:
	var rows: Array = kind.art
	var wide := int(art_size(kind).x / PX)
	var colours: Dictionary = kind.colours
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var c := row[x]
			if c == ".":
				continue
			var colour := EYE if c == "k" and not colours.has("k") else Color(colours.get(c, "ff00ff"))
			if shade.a > 0.0:
				colour = shade
			else:
				var lit := Color(colour.r * tint.r, colour.g * tint.g, colour.b * tint.b, tint.a)
				colour = lit.lerp(Color(colour, tint.a), glow) if c == "y" else lit
			var column := x if facing > 0.0 else wide - 1 - x
			canvas.draw_rect(Rect2(at + Vector2(column, y) * px, Vector2(px, px)), colour)


## Where to look for one, in words: the trips that go through its regions.
static func where(kind: Dictionary) -> String:
	var trips := []
	for trip in Route.TRIPS:
		for stop in trip.stops:
			if stop.region in kind.regions:
				trips.append(trip.name)
				break
	var shown := trips.slice(0, 3)
	return ", ".join(shown) + (" and more" if trips.size() > 3 else "")


static func legends() -> Array:
	return KINDS.filter(func(kind): return kind.rarity == "legendary")
