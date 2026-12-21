class_name Seashells
## Beachcombing. On the coasts (and the Great Lakes' shores) shells wash up
## along the road by day: click one to pick it up. Each coast has its own,
## common and rare, and every kind you find goes in the Shell box on the
## Collection tab.

## Keys' worth of feet for a kind you haven't found before, and for another.
const NEW_KEYS := 100
const SPARE_KEYS := 5
## Road slots (art px) shells can lie in, and one slot in this many has one.
const SLOT := 13.0
const ONE_IN := 5
## Art px a picture's character takes on the road.
const PX := 0.75
## Only by day.
const DARK := 0.6

## Every shell: what it's called, how common (a weight), where it washes up,
## a word about it, and its picture (letters are colours in `colors`).
const SHELLS := {
	scallop = {name = "a scallop", weight = 8, where = "Most coasts",
		regions = ["coast", "pacific", "gulf", "keys", "seacoast", "outerbanks", "lowcountry"],
		fact = "Scallops have up to 200 tiny blue eyes along the edge of their shell.",
		colors = {a = "e89a6a", b = "f8d0a8", c = "b8603a"},
		art = ["..babab..", ".abababa.", "babababab", "babababab", ".abababa.", "..aaaaa..", ".ccaaacc."]},
	sand_dollar = {name = "a sand dollar", weight = 6, where = "Pacific, Gulf, Atlantic",
		regions = ["pacific", "gulf", "coast", "outerbanks", "lowcountry"],
		fact = "A sand dollar is a flat sea urchin. Shake one and the little 'doves' rattle inside.",
		colors = {a = "ece4cc", b = "c8b898", c = "a89878"},
		art = ["..aaaaa..", ".aaabaaa.", "aabaaabaa", "aaabcbaaa", "aabaaabaa", ".aaabaaa.", "..aaaaa.."]},
	lightning_whelk = {name = "a lightning whelk", weight = 4, where = "The Gulf and the Southeast",
		regions = ["gulf", "coast", "keys", "lowcountry"],
		fact = "Nearly every shell coils to the right. The lightning whelk coils to the left.",
		colors = {a = "f0e0c0", b = "a0603a", c = "6a3a2a"},
		art = ["....a....", "...aaa...", "..abaaa..", ".aabaabaa", ".abaabaa.", ".aabaab..", "..abaa...", "...aa....",
			"....a...."]},
	moon_snail = {name = "a moon snail", weight = 5, where = "New England, Pacific",
		regions = ["seacoast", "pacific", "outerbanks"],
		fact = "Moon snails leave the sand collars you see on the beach: their eggs, glued into sand.",
		colors = {a = "d8c0a0", b = "8a6a8a", c = "f0e4d0"},
		art = ["..aaaaa..", ".aabbbaa.", "aabaaabaa", "abaabaaba", "abaabbaba", ".abaaaba.", "..abbba.."]},
	mussel = {name = "a blue mussel", weight = 8, where = "Rocky shores up north",
		regions = ["seacoast", "pacific"],
		fact = "Mussels hold on to the rocks with threads so strong they're studied for glue.",
		colors = {a = "2a3a6a", b = "5a6aa8", c = "1a2040"},
		art = ["......aa.", "....aaba.", "..aaabba.", ".aabbba..", "aabbaa...", "abaa.....", ".a......."]},
	queen_conch = {name = "a queen conch", weight = 2, where = "The Florida Keys",
		regions = ["keys"],
		fact = "Hold a conch to your ear and you hear the sea. (It's really your own blood rushing.)",
		colors = {a = "f0c8a0", b = "f08a7a", c = "d8a070"},
		art = ["....c....", "...cac...", "..caaac..", ".caaaaac.", "caaabbaac", ".aabbbba.", "..abbba..", "...abb...",
			"....b...."]},
	cowrie = {name = "a cowrie", weight = 4, where = "Hawaii and the Keys",
		regions = ["northshore", "hanacoast", "keys"],
		fact = "Cowries are so glossy and smooth that they were used as money for thousands of years.",
		colors = {a = "b8783a", b = "f0d0a0", c = "5a3a1a"},
		art = ["..aaaaa..", ".abaabaa.", "aaaabaaba", "abaaaabaa", ".aabaaaa.", "..aaaaa.."]},
	puka = {name = "a puka shell", weight = 6, where = "Hawaii",
		regions = ["northshore", "hanacoast"],
		fact = "Puka means hole in Hawaiian: the sea wears a hole through the top, ready to string.",
		colors = {a = "f4f0e8", b = "c8c0b0", c = "8a8070"},
		art = ["..aaa..", ".aabaa.", "aab.baa", ".aabaa.", "..aaa.."]},
	abalone = {name = "an abalone shell", weight = 2, where = "The Pacific coast",
		regions = ["pacific"],
		fact = "Inside, abalone shine every colour at once: mother-of-pearl.",
		colors = {a = "8fc8c0", b = "c8a8e0", c = "4a6a60"},
		art = ["..aaaaaa..", ".abbababa.", "abaabbaaba", "abbaababba", ".abababba.", "..c.c.c..."]},
	starfish = {name = "a starfish", weight = 4, where = "Most coasts",
		regions = ["coast", "pacific", "gulf", "keys", "seacoast"],
		fact = "A sea star can grow back a lost arm, and has an eye on the end of each one.",
		colors = {a = "f08a4a", b = "f8c090", c = "c85a2a"},
		art = ["....a....", "...aba...", "aaabbbaaa", ".aabbbaa.", "..aabaa..", "..aa.aa..", ".aa...aa."]},
	urchin = {name = "a sea urchin shell", weight = 3, where = "Keys, Hawaii, Pacific",
		regions = ["keys", "northshore", "pacific"],
		fact = "Without its spines an urchin's shell (its 'test') is covered in neat rows of bumps.",
		colors = {a = "c8a8c8", b = "f0e0f0", c = "8a6a9a"},
		art = ["..aaaaa..", ".abababa.", "ababababa", "babababab", ".abababa.", "..aaaaa.."]},
	angel_wing = {name = "an angel wing", weight = 3, where = "The Gulf and the Southeast",
		regions = ["gulf", "coast", "lowcountry"],
		fact = "Angel wings live buried deep in the mud, and are so thin you can nearly see through them.",
		colors = {a = "f8f6f0", b = "d8d4c8", c = "b8b4a8"},
		art = ["aaa......", "abaa.....", ".abaaa...", "..ababaa.", "...ababaa", "....aabaa", "......aa."]},
	coquina = {name = "a coquina", weight = 8, where = "Florida and the Carolinas",
		regions = ["gulf", "coast", "outerbanks"],
		fact = "Coquinas come in every colour, and dig back into the sand each time a wave goes out.",
		colors = {a = "e8a0c8", b = "f8e070", c = "a070c8"},
		art = ["...a...", "..aba..", ".abcba.", "abcacba", ".aaaaa."]},
	lettered_olive = {name = "a lettered olive", weight = 3, where = "The Carolinas",
		regions = ["outerbanks", "lowcountry", "coast"],
		fact = "South Carolina's state shell: its markings look like writing.",
		colors = {a = "d8c8a8", b = "8a6a4a", c = "e8e0d0"},
		art = ["....a..", "...aba.", "..abab.", ".ababa.", ".babab.", ".abab..", "..ab..."]},
	sea_glass = {name = "a piece of sea glass", weight = 5, where = "New England, Great Lakes",
		regions = ["seacoast", "lakeshore", "superior"],
		fact = "Old bottles, tumbled smooth and frosty by the waves for twenty years or more.",
		colors = {a = "7ad8b8", b = "c8f0e0", c = "4aa888"},
		art = ["..aaa..", ".abbaa.", "abaaaca", ".aaaca.", "..acc.."]},
	petoskey = {name = "a Petoskey stone", weight = 3, where = "Lake Michigan",
		regions = ["lakeshore"],
		fact = "Michigan's state stone: a coral reef 350 million years old. The pattern shows when it's wet.",
		colors = {a = "a8a098", b = "6a6258", c = "c8c0b8"},
		art = ["..aaaaa..", ".abacaba.", "abacabaca", "acabacaba", ".abacaba.", "..aaaaa.."]},
	shark_tooth = {name = "a shark's tooth", weight = 2, where = "The Gulf and the Southeast",
		regions = ["gulf", "lowcountry", "coast"],
		fact = "Sharks lose thousands of teeth in a lifetime. The black ones are fossils, often millions of years old.",
		colors = {a = "3a3a3a", b = "6a6a6a", c = "8a7a6a"},
		art = ["cccccc", ".aaaa.", ".aaba.", "..aa..", "..aa..", "...a.."]},
	junonia = {name = "a junonia", weight = 1, where = "The Gulf, if you're lucky",
		regions = ["gulf"],
		fact = "So rare that on Sanibel Island, find one and they'll put your picture in the paper.",
		colors = {a = "f0e4d0", b = "8a4a2a", c = "c8a888"},
		art = ["...aa....", "..abaa...", ".aabaaba.", ".abaabaa.", ".aabaaba.", ".abaabaa.", "..aabaa..", "...aba...",
			"....a...."]},
}

const SAY_FIND := ["Ooh, a shell!", "Look what washed up!", "What a find!", "What a beauty!"]


## Every region a shell can wash up in.
static func regions() -> Array:
	var out := []
	for id in SHELLS:
		for region in SHELLS[id].regions:
			if region not in out:
				out.append(region)
	return out


## Which shell lies in a slot with this roll, in `region` ("" for none).
static func pick(region: String, roll: int) -> String:
	var total := 0
	for id in SHELLS:
		if region in SHELLS[id].regions:
			total += SHELLS[id].weight
	if total == 0:
		return ""
	var at := roll % total
	for id in SHELLS:
		if region in SHELLS[id].regions:
			at -= SHELLS[id].weight
			if at < 0:
				return id
	return ""


## A well-mixed number for a slot (see Rainbows._roll).
static func roll(slot: int, region: String) -> int:
	var h := hash("%d %s shell" % [slot, region]) & 0xffffffff
	h = ((h ^ (h >> 16)) * 0x45d9f3b) & 0xffffffff
	h = ((h ^ (h >> 16)) * 0x45d9f3b) & 0xffffffff
	return h ^ (h >> 16)


## A shell's picture size, in characters.
static func art_size(id: String) -> Vector2:
	var art: Array = SHELLS[id].art
	return Vector2(art[0].length(), art.size())


## The clickable box round a shell lying at `at` (its bottom middle, art px).
static func box(at: Vector2) -> Rect2:
	return Rect2(at - Vector2(5.0, 8.0), Vector2(10.0, 9.0))


## Draws shell `id` with the middle of its bottom at `at`, `px` per
## character, tinted by `tint` (the light).
static func draw(canvas: CanvasItem, id: String, at: Vector2, px: float, tint := Color.WHITE) -> void:
	var shell: Dictionary = SHELLS[id]
	var size := art_size(id) * px
	var top_left := at - Vector2(size.x / 2.0, size.y)
	for y in shell.art.size():
		var row: String = shell.art[y]
		for x in row.length():
			var key := row[x]
			if key == ".":
				continue
			canvas.draw_rect(Rect2(top_left + Vector2(x, y) * px, Vector2(px, px)), Color(shell.colors[key]) * tint)
