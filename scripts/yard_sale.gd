class_name YardSale
## Yard sales: now and then, by day, a table of odds and ends turns up by
## the road. Click it and your buddy has a rummage: one knick-knack you
## haven't got, for a few Road Cash. What you buy goes in the cabinet on
## the Collection tab (Knick-knacks), with where you found it.
##
## Like the animals (Wildlife), where they are is worked out from the road
## (one slot in ONE_IN), so a sale stays put when you stop typing. The
## knick-knacks are drawn in code from little pixel pictures.

const ONE_IN := 300
## The stand, in art px.
const STAND := Vector2(16, 11)

## Every knick-knack: what it costs (Road Cash), a word about it, and its
## picture (letters are its colours; "." is see-through; k is near-black).
const TRINKETS := [
	{id = "lavalamp", name = "Lava lamp", price = 30, about = "Groovy. The blobs never go the same way twice.",
		colours = {g = "c8a040", c = "6a3a9a", o = "f08a30"},
		art = ["..gg..", ".gggg.", ".cocc.", ".ccoc.", "cccccc", "coccoc", "cccooc", ".cccc.", "gggggg", ".gggg.", "gggggg"]},
	{id = "gnome", name = "Garden gnome", price = 25, about = "He's seen things. He won't say what.",
		colours = {r = "c8382a", s = "f0c8a0", w = "f2f2ee", b = "3a5a9a"},
		art = ["...r...", "...rr..", "..rrr..", "..rrrr.", ".rrrrr.", ".skssk.", ".wwwww.", "bwwwwwb", "bbwwwbb", ".bbbbb.",
			".k...k."]},
	{id = "flamingo", name = "Lawn flamingo", price = 20, about = "Pink, plastic and proud. Every lawn needs one.",
		colours = {p = "f088a8", l = "3a3a3a"},
		art = ["..pp...", ".ppkk..", "..p..k.", "..p....", "...p...", "...pp..", "..pppp.", ".ppppp.", "..ppp..", "...l...",
			"...l...", "..ll..."]},
	{id = "snowglobe", name = "Snow globe", price = 25, about = "Give it a shake. A tiny winter, any time you like.",
		colours = {c = "a8d0e8", w = "f8f8ff", g = "3c8f4a", b = "8a5a3a"},
		art = ["..cccc..", ".cwcccc.", "cccgcwcc", "ccgggccc", "cwgggggc", ".ccgccw.", "..cccc..", ".bbbbbb.", "bbbbbbbb"]},
	{id = "phone", name = "Rotary phone", price = 35, about = "For calling home the long way round.",
		colours = {r = "c8382a", w = "f2f2ee"},
		art = [".rrrrrrrr.", "rr......rr", "...rrrr...", "..rwkwkr..", ".rrkwwkrr.", ".rrwkwkrr.", "rrrrrrrrrr"]},
	{id = "typewriter", name = "Typewriter", price = 60, about = "Clackety-clack. The grandparent of every keyboard you've typed on.",
		colours = {p = "f8f6ee", g = "2f4a3a", w = "e8e8e0"},
		art = ["...pppppp...", "...pppppp...", ".kkkkkkkkkk.", "gggggggggggg", "gwgwgwgwgwgg", "ggwgwgwgwggg",
			"gggggggggggg", ".g........g."]},
	{id = "dice", name = "Fuzzy dice", price = 15, about = "For the mirror. Strictly for luck.",
		colours = {r = "c8382a", w = "f2f2ee"},
		art = ["..r...r..", "..r....r.", "wwww..r..", "wkww.wwww", "wwkw.wkww", "wwww.wwkw", ".....wwww"]},
	{id = "bobblehead", name = "Bobblehead", price = 20, about = "Nods along to everything you say. Good listener.",
		colours = {h = "6a4a30", s = "f0c8a0", c = "2e6fb0", b = "8a6a4a"},
		art = [".hhhh.", "hhhhhh", "hssssh", "skssks", "ssssss", ".ssss.", "..cc..", ".cccc.", ".cccc.", "bbbbbb"]},
	{id = "jackalope", name = "Jackalope mount", price = 50, about = "\"Genuine.\" The man at the sale said so.",
		colours = {h = "d8c8a8", a = "a8865c", p = "d89a9a", w = "6a4228"},
		art = ["h.h....h.h", ".hh....hh.", "..h.aa.h..", "...aaaa...", "..apaapa..", "..akaaka..", "...aaaa...",
			"..wwaaww..", ".wwwwwwww.", ".wwwwwwww.", "..wwwwww.."]},
	{id = "mixtape", name = "Mixtape", price = 10, about = "\"Road Trip Jams, Vol. 3.\" Side B is the good side.",
		colours = {w = "f2e8c8", g = "8a8a8a"},
		art = ["kkkkkkkkk", "kwwwwwwwk", "kwgwwwgwk", "kwwwwwwwk", "kkkkkkkkk"]},
	{id = "boombox", name = "Boombox", price = 45, about = "Turn it up. No, more than that.",
		colours = {g = "a0a0a8", w = "d8e8f0", d = "5a5a62", r = "c8382a"},
		art = ["..gggggggg..", "..g......g..", "gggggggggggg", "gkkkgwwgkkkg", "gkdkggggkdkg", "gkkkgrrgkkkg",
			"gggggggggggg"]},
	{id = "skate", name = "Roller skate", price = 30, about = "Only the one. The other's still out there somewhere.",
		colours = {w = "f2f2ee", r = "e85a7a", p = "e85a7a"},
		art = [".www.....", ".wrw.....", ".wwww....", ".wrwww...", ".wwwwwww.", "pppppppp.", ".k.k..k.k"]},
	{id = "duck", name = "Rubber duck", price = 10, about = "Squeaks. Floats. Asks nothing of you.",
		colours = {y = "f2d040", o = "f08a30"},
		art = ["..yyy...", ".yykyoo.", ".yyyy...", "yyyyyyy.", "yyyyyyyy", ".yyyyyy."]},
	{id = "globe", name = "Desk globe", price = 40, about = "Spin it and point. That's where you're going next.",
		colours = {b = "3a7ac8", g = "5aa04a", d = "c8a040"},
		art = ["..bbbb..", ".bggbbbd", "bbbggbbd", "bggbbggd", "bbbbggbd", ".bbgbbd.", "..bbbbd.", "....dd..", "...dd...",
			"..dddd.."]},
	{id = "trophy", name = "Bowling trophy", price = 35, about = "\"Most Improved, 1987.\" Whoever they were, they improved.",
		colours = {y = "e8c040", b = "5a3a26", w = "e8d8a8"},
		art = ["yyyyyyyy", "y.yyyy.y", "y.yyyy.y", ".yyyyyy.", "..yyyy..", "...yy...", "...yy...", "..yyyy..", ".bbbbbb.",
			".bwwwwb.", ".bbbbbb."]},
	{id = "boot", name = "Cowboy boot", price = 30, about = "Fancy stitching, a bit scuffed. Has walked a long way.",
		colours = {b = "8a4a2a", y = "e8c040"},
		art = [".bbbb...", ".bybb...", ".bbbb...", ".byyb...", ".bbbb...", ".bbbb...", ".bbbbb..", ".bbbbbbb", "bbbbbbbb",
			"k.....kk"]},
	{id = "ship", name = "Ship in a bottle", price = 55, about = "Nobody knows how it got in there. Not even the ship.",
		colours = {c = "a8d8c8", w = "f8f8f2", b = "8a5a3a", o = "c8a070"},
		art = [".cccccccc...", "c...w.....cc", "c..ww.w...co", "c.www.ww..co", "c.bbbbbb..cc", "c..........c",
			".cccccccc..."]},
	{id = "cactus", name = "Potted cactus", price = 15, about = "Needs no water and no fuss. A perfect travel buddy.",
		colours = {p = "f088a8", g = "3c8f4a", o = "c8683a"},
		art = ["..p...", "..g...", "g.g.g.", "g.g.g.", "ggggg.", "..g...", "oooooo", ".oooo.", ".oooo."]},
	{id = "record", name = "Vinyl record", price = 20, about = "Crackles a bit. That's the best part.",
		colours = {r = "c8382a", g = "3a3a42"},
		art = ["..kkkkk..", ".kkgkkkk.", "kkkkkgkkk", "kkkrrrkkk", "kgkrkrkgk", "kkkrrrkkk", "kkkgkkkkk", ".kkkkgkk.", "..kkkkk.."]},
	{id = "ukulele", name = "Ukulele", price = 40, about = "Four strings and a whole lot of sunshine.",
		colours = {b = "c8883a", d = "6a3a1e"},
		art = ["..dd..", "..dd..", "..dd..", "..dd..", "..dd..", ".bbbb.", "bbbbbb", "bbkkbb", ".bbbb.", "bbbbbb", "bbbbbb",
			".bbbb."]},
	{id = "lunchbox", name = "Tin lunchbox", price = 25, about = "A rocket on the side, and a thermos that still works.",
		colours = {b = "3a7ac8", r = "c8382a", y = "f2d040", g = "a0a0a8"},
		art = ["...ggg...", "...g.g...", "bbbbbbbbb", "bbbrbbbbb", "bbrrrbyby", "bbbrbbbbb", "bbbbbbbbb", "ggggggggg"]},
	{id = "cuckoo", name = "Cuckoo clock", price = 50, about = "Says cuckoo on the hour. Every hour. Forever.",
		colours = {b = "6a4228", w = "f2e8c8", y = "e8c040"},
		art = ["...bb...", "..bbbb..", ".bbbbbb.", "bbbbbbbb", ".bwwwwb.", ".bwkkwb.", ".bwwkwb.", ".bwwwwb.", ".bbbbbb.",
			"...y.y..", "...y.y..", "...y.y.."]},
	{id = "teapot", name = "Teapot", price = 20, about = "Short and stout. You know the rest.",
		colours = {w = "e8e8f0", b = "3a6ab8"},
		art = ["....w.....", "...www....", ".wwwwwww..", "wwbwbwbwww", "wwwwwwwww.", "w.wwwwww..", "..wwwww..."]},
	{id = "handheld", name = "Handheld game", price = 35, about = "Batteries included. Long car rides, solved.",
		colours = {g = "c8c8c0", s = "8aa060", r = "a83a5a"},
		art = ["gggggg", "gkkkkg", "gksskg", "gksskg", "gkkkkg", "gggggg", "gkgrgg", "kkkgrg", "gkgggg", "gggggg"]},
]


static func find(id: String) -> Dictionary:
	for trinket in TRINKETS:
		if trinket.id == id:
			return trinket
	return {}


static func _roll(slot: int, region: String) -> int:
	return absi(hash("sale %d %s" % [slot, region]))


static func has_sale(slot: int, region: String) -> bool:
	return RoadUnlocks.open("yard_sales") and _roll(slot, region) % Pace.one_in(ONE_IN) == 0


## What's for sale at a slot's sale: a knick-knack you haven't got (`owned`
## is GameState.trinkets), or {} when you've got them all.
static func offer(slot: int, region: String, owned: Dictionary) -> Dictionary:
	var left := TRINKETS.filter(func(trinket): return not owned.has(trinket.id))
	if left.is_empty():
		return {}
	return left[(_roll(slot, region) / Pace.one_in(ONE_IN)) % left.size()]


## The sales in view: {n (the slot), at (art px, top-left), size}.
static func in_view(region: String, left: float, width: float, floor_y: float, slot_size: float) -> Array:
	var out := []
	for slot in range(floori((left - 20.0) / slot_size), floori((left + width) / slot_size) + 1):
		if not has_sale(slot, region):
			continue
		var x := slot * slot_size + 2.0 - left
		out.append({n = slot, at = Vector2(snappedf(x, 0.5), floor_y - 2.5 - STAND.y), size = STAND})
	return out


static func box(sale: Dictionary) -> Rect2:
	return Rect2(sale.at, sale.size).grow(1.0)


## The picture's size, in pixels of it.
static func art_size(trinket: Dictionary) -> Vector2:
	var wide := 0
	for row in trinket.art:
		wide = maxi(wide, row.length())
	return Vector2(wide, trinket.art.size())


static func draw_trinket(canvas: CanvasItem, trinket: Dictionary, at: Vector2, px: float, tint := Color.WHITE,
		shade := Color(0, 0, 0, 0)) -> void:
	for y in trinket.art.size():
		var row: String = trinket.art[y]
		for x in row.length():
			var c := row[x]
			if c == "." or c == " ":
				continue
			var colour := Color(trinket.colours.get(c, "1a1a22" if c == "k" else "ff00ff"))
			if shade.a > 0.0:
				colour = shade
			else:
				colour = Color(colour.r * tint.r, colour.g * tint.g, colour.b * tint.b, tint.a)
			canvas.draw_rect(Rect2(at + Vector2(x, y) * px, Vector2(px, px)), colour)


## A yard sale stand: a folding table with a cloth, odds and ends on it, and
## a hand-painted sign on a stake. Top-left at `at`, in art px.
static func draw_stand(canvas: CanvasItem, at: Vector2, tint: Color) -> void:
	var lit := func(hex: String) -> Color:
		var c := Color(hex)
		return Color(c.r * tint.r, c.g * tint.g, c.b * tint.b, tint.a)
	# The sign on its stake.
	canvas.draw_rect(Rect2(at + Vector2(1.5, 3.0), Vector2(0.5, 8.0)), lit.call("6a4a30"))
	canvas.draw_rect(Rect2(at + Vector2(0, 0), Vector2(6.5, 4.0)), lit.call("f2ead0"))
	canvas.draw_rect(Rect2(at + Vector2(0.5, 1.0), Vector2(5.5, 0.5)), lit.call("c8382a"))
	canvas.draw_rect(Rect2(at + Vector2(0.5, 2.5), Vector2(4.0, 0.5)), lit.call("c8382a"))
	# The table.
	canvas.draw_rect(Rect2(at + Vector2(5.0, 6.5), Vector2(11.0, 1.5)), lit.call("e8e0f0"))
	for x in [5.0, 6.5, 8.0, 9.5, 11.0, 12.5, 14.0]:
		canvas.draw_rect(Rect2(at + Vector2(x, 6.5), Vector2(0.75, 1.5)), lit.call("6aa0d8"))
	canvas.draw_rect(Rect2(at + Vector2(6.0, 8.0), Vector2(0.5, 3.0)), lit.call("5a5a62"))
	canvas.draw_rect(Rect2(at + Vector2(14.5, 8.0), Vector2(0.5, 3.0)), lit.call("5a5a62"))
	# Odds and ends on it: a lamp, a box, a teapot.
	canvas.draw_rect(Rect2(at + Vector2(6.5, 3.5), Vector2(1.5, 3.0)), lit.call("6a3a9a"))
	canvas.draw_rect(Rect2(at + Vector2(6.0, 3.0), Vector2(2.5, 0.75)), lit.call("c8a040"))
	canvas.draw_rect(Rect2(at + Vector2(9.0, 4.0), Vector2(3.0, 2.5)), lit.call("c89a5a"))
	canvas.draw_rect(Rect2(at + Vector2(9.0, 4.0), Vector2(3.0, 0.5)), lit.call("a87a3a"))
	canvas.draw_rect(Rect2(at + Vector2(12.75, 5.0), Vector2(2.0, 1.5)), lit.call("e8e8f0"))
	canvas.draw_rect(Rect2(at + Vector2(14.75, 5.25), Vector2(0.75, 0.5)), lit.call("e8e8f0"))


## Loaded by path, not by class name, so they work even before Godot has
## noticed the new scripts (an out-of-date class list broke the game).
const Pace := preload("res://scripts/pace.gd")
const RoadUnlocks := preload("res://scripts/road_unlocks.gd")
