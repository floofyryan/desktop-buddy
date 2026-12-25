class_name Companion
extends RefCounted
## Your companion's ways (Catalog.PETS): what it says when you click it, the
## trick it does when you click it a few times quickly, how it takes to the
## places you stop at, and the friendship it grows with you over the miles,
## with a collar, a bandana and a bow to show for it.

## What each says (and the sound it makes, from Sfx) when you click it.
const VOICES := {
	dog = ["Woof!", "bark"], cat = ["Mew!", "meow"], raccoon = ["Chitter!", "chitter"],
	puffin = ["Grrr-ah!", "groan"], marmot = ["Wheeet!", "chirp"], jackrabbit = ["Thump thump!", "thump"],
	goose = ["HONK!", "goose"], otter = ["Squeak!", "squeak"], gator = ["Hssss!", "hiss"],
	bison = ["Mrrph!", "grunt"], pelican = ["Clack!", "clack"], prairiedog = ["Yip yip!", "yip"],
	husky = ["Awooo!", "howl"], nene = ["Nay-nay!", "nene"], goat = ["Maa-aa-aa!", "bleat"],
	roadrunner = ["Coo-coo-coo!", "coo"],
}

## Clicked TRICK_CLICKS times within TRICK_WINDOW seconds, it does its trick.
const TRICK_CLICKS := 3
const TRICK_WINDOW := 1.4
## Each one's trick: [move (see shape), what it says].
const TRICKS := {
	dog = ["roll", "*rolls over*"], cat = ["spin", "*chases its tail*"], raccoon = ["wiggle", "*washes its paws*"],
	puffin = ["flap", "*flap flap flap*"], marmot = ["hole", "*pops down a hole*"], jackrabbit = ["leap", "*boing!*"],
	goose = ["flap", "*HONK HONK HONK*"], otter = ["float", "*floats on its back*"], gator = ["roll", "*death roll!*"],
	bison = ["wiggle", "*shakes off the dust*"], pelican = ["scoop", "*scoops up a fish*"],
	prairiedog = ["hole", "*pops down a hole*"], husky = ["dash", "*mush! zooms off and back*"],
	nene = ["flap", "*nay-nay! flap flap*"], goat = ["leap", "*hops up onto a rock*"],
	roadrunner = ["dash", "*zips off in a puff of dust, and back*"],
}
## How long each move takes, in seconds.
const MOVE_TIME := {roll = 0.9, spin = 1.0, wiggle = 0.8, leap = 0.8, flap = 0.9, float = 2.2, scoop = 1.5,
		hole = 1.8, dive = 1.8, bask = 2.6, graze = 2.4, dash = 1.3, pounce = 1.3,
		pounce_back = 1.3}

## Places (Scenery.REGIONS) by what they're like, for how a companion takes to them.
const WATERSIDE := ["coast", "pacific", "gulf", "keys", "seacoast", "outerbanks", "lowcountry", "lakeshore",
		"superior", "everglades", "delta", "northshore", "hanacoast"]
const SWAMPS := ["everglades", "gulf", "keys", "delta", "lowcountry", "trace"]
const GRASSLAND := ["plains", "prairie", "badlands", "bigsky", "geysers", "tetons", "trail", "sagebrush",
		"transpecos", "frontrange", "snakeriver", "hillcountry", "ries", "lechfeld", "pfaffenwinkel"]
const PEAKS := ["rockies", "aspens", "alpine", "glacier", "tetons", "frontrange", "cascades", "meadows", "blueridge",
		"bowvalley", "icefields", "athabasca", "highsierra", "allgau"]
const NORTH := ["peace", "boreal", "northrockies", "yukon", "kluane", "interior", "northwoods", "superior", "glacier",
		"icefields"]
const HAWAII := ["northshore", "rainforest", "hanacoast"]
const DRYLAND := ["desert", "redrock", "canyon", "chihuahuan", "transpecos", "sanddunes", "highdesert", "deathvalley",
		"eastsierra"]
## What each does at a big stop in a place it loves: [places, move, what it says].
const LOVES := {
	otter = [WATERSIDE, "dive", "*splash!* Otter heaven!"], pelican = [WATERSIDE, "scoop", "*scoops up a fish*"],
	puffin = [WATERSIDE, "dive", "*dives for a fish*"], goose = [WATERSIDE, "dive", "*splash!* HONK!"],
	gator = [SWAMPS, "bask", "*soaks up the sun*"], bison = [GRASSLAND, "graze", "*munch munch*"],
	prairiedog = [GRASSLAND, "hole", "*digs right in*"], marmot = [PEAKS, "leap", "Wheeeet! Mountains!"],
	jackrabbit = [DRYLAND, "leap", "*zooms off and back*"], husky = [NORTH, "roll", "*rolls in the snow* Awooo!"],
	nene = [HAWAII, "graze", "*nibbles the ohelo berries*"], goat = [PEAKS, "leap", "*scrambles straight up the rocks!*"],
	roadrunner = [DRYLAND, "dash", "*races the buggy, and wins*"],
}

## The friendship you grow with each companion, by the miles it's come with
## you; from Pal on it wears what it's earned.
const LEVELS := [
	{name = "New friend", miles = 0, gear = "", earned = ""},
	{name = "Pal", miles = 50, gear = "collar", earned = "a blue collar with a gold tag"},
	{name = "Good friend", miles = 250, gear = "bandana", earned = "a red bandana"},
	{name = "Best friend", miles = 1000, gear = "bow", earned = "a pink bow"},
]

## What it wears, drawn over its picture a pixel (image px) at a time: rows
## from the top-left at the offset given, a letter for each pixel.
const GEAR_PIXELS := {
	collar = {at = Vector2i(-2, -1), rows = ["BB   ", "BBBB ", "  BBB", "   G "]},
	bandana = {at = Vector2i(-2, -1), rows = ["RR   ", "RRRRR", " RWRR", "  RR ", "  R  "]},
	bow = {at = Vector2i(-3, -2), rows = ["PP   PP", "PPPKPPP", "PP   PP"]},
}
const GEAR_COLOURS := {B = Color("3d7fbf"), G = Color("f2c84b"), R = Color("d0443c"), W = Color("fbf6ea"),
		P = Color("f07aa8"), K = Color("b8406e")}


## A companion's trick: {move, text}.
static func trick(kind: String) -> Dictionary:
	var it: Array = TRICKS.get(kind, ["leap", "!"])
	return {move = it[0], text = it[1]}


## What a companion does at a big stop in `region`: something special where
## it's at home, else its trick with a happy word.
static func reaction(kind: String, region: String) -> Dictionary:
	if LOVES.has(kind) and region in LOVES[kind][0]:
		return {move = LOVES[kind][1], text = LOVES[kind][2], loves = true}
	var it := trick(kind)
	it.text = "%s %s" % [VOICES.get(kind, ["!"])[0], it.text]
	it.loves = false
	return it


## How a move looks `p` (0 to 1) of the way through: its turn (radians), how
## far it's lifted (art px, up), squashed or flipped (scale), sunk into the
## ground (0 to 1, for a hole or a dive), nudged sideways (art px), the pose
## it's in ("" for its own), and what's on the ground ("mound", "water").
static func shape(move: String, p: float) -> Dictionary:
	var it := {turn = 0.0, lift = 0.0, scale = Vector2.ONE, sink = 0.0, nudge = 0.0, pose = "", ground = ""}
	p = clampf(p, 0.0, 1.0)
	match move:
		"roll":
			it.turn = TAU * ease(p, -2.0)
			it.lift = sin(p * PI) * 2.0
		"spin":
			it.scale.x = 1.0 if int(p * 8.0) % 2 == 0 else -1.0
			it.lift = absf(sin(p * PI * 4.0)) * 1.0
		"wiggle":
			it.nudge = sin(p * TAU * 5.0) * 0.75 * (1.0 - p)
			it.turn = sin(p * TAU * 5.0) * 0.12 * (1.0 - p)
		"leap":
			it.lift = sin(p * PI) * 9.0
			it.scale = Vector2(1.0 - sin(p * PI) * 0.1, 1.0 + sin(p * PI) * 0.15)
		"flap":
			it.lift = absf(sin(p * PI * 3.0)) * 4.0 * (1.0 - p * 0.5)
			it.pose = "run%d" % (int(p * 16.0) % 4)
		"float":
			# Over onto its back, paws up, bobbing on the water, and back up.
			var over := smoothstep(0.0, 0.18, p) * (1.0 - smoothstep(0.82, 1.0, p))
			it.pose = "run0"
			it.scale.y = lerpf(1.0, -1.0, over)
			it.lift = sin(p * TAU * 3.0) * 0.4 * over - over * 2.5
			it.ground = "water"
		"scoop":
			it.lift = maxf(sin((p - 0.45) / 0.3 * PI), 0.0) * 3.0 if p > 0.45 and p < 0.75 else 0.0
		"hole", "dive":
			# Down it goes (a dive with a hop first), a while hidden, and up it pops.
			var start := 0.22 if move == "dive" else 0.0
			if move == "dive" and p < start:
				it.lift = sin(p / start * PI) * 4.0
			var down := smoothstep(start, start + 0.18, p)
			var up := smoothstep(0.72, 0.86, p)
			it.sink = down * (1.0 - up)
			if p > 0.86:
				it.lift = sin((p - 0.86) / 0.14 * PI) * 3.0
			it.ground = "water" if move == "dive" else "mound"
		"bask":
			it.pose = "sleep"
			it.scale = Vector2(1.0 + sin(p * TAU * 2.0) * 0.03, 1.0 - sin(p * TAU * 2.0) * 0.03)
		"graze":
			it.turn = 0.32 + sin(p * TAU * 4.0) * 0.1
		"pounce", "pounce_back":
			# At the mouse pointer (PointerPlay): a crouch with a wiggle, a leap
			# forward (or, for pounce_back, turned round and back), and a trot
			# back to its spot.
			var way := 1.0 if move == "pounce" else -1.0
			if p < 0.45:
				it.scale = Vector2(1.1 * (1.0 if way > 0.0 else -1.0), 0.85)
				it.nudge = sin(p * TAU * 6.0) * 0.3
			elif p < 0.8:
				var q := (p - 0.45) / 0.35
				it.pose = "run1"
				it.lift = sin(q * PI) * 6.0
				it.nudge = q * 7.0 * way
				it.scale = Vector2((1.0 - sin(q * PI) * 0.1) * way, 1.0 + sin(q * PI) * 0.12)
			else:
				var q := (p - 0.8) / 0.2
				it.pose = "run%d" % (int(p * 24.0) % 4)
				it.nudge = (1.0 - q) * 7.0 * way
				it.scale.x = -way
				it.lift = absf(sin(q * PI * 2.0)) * 0.8
		"dash":
			# Off at a run back down the road, round and back again.
			it.pose = "run%d" % (int(p * 24.0) % 4)
			it.nudge = -sin(p * PI) * 9.0
			it.scale.x = -1.0 if p < 0.5 else 1.0
			it.lift = absf(sin(p * PI * 6.0)) * 1.0
	return it


## The friendship level (an index into LEVELS) after `feet` together.
static func level_for(feet: int) -> int:
	var level := 0
	for i in LEVELS.size():
		if feet >= LEVELS[i].miles * Route.FEET_PER_MILE:
			level = i
	return level


## How far into its level (0 to 1) `feet` together is; 1 at the top level.
static func level_progress(feet: int) -> float:
	var level := level_for(feet)
	if level >= LEVELS.size() - 1:
		return 1.0
	var from: int = LEVELS[level].miles * Route.FEET_PER_MILE
	var to: int = LEVELS[level + 1].miles * Route.FEET_PER_MILE
	return clampf(float(feet - from) / (to - from), 0.0, 1.0)


## What a companion wears at friendship `level`: the best of a collar or a
## bandana, and a bow once you're best friends.
static func gear(level: int) -> Array:
	var worn := []
	if level >= 2:
		worn.append("bandana")
	elif level >= 1:
		worn.append("collar")
	if level >= 3:
		worn.append("bow")
	return worn


## Draws what `kind` wears at friendship `level` over its `pose` picture, on
## `canvas` drawing that picture from (0, 0) with `px` units per image pixel.
static func draw_gear(canvas: CanvasItem, kind: String, pose: String, level: int, px: float) -> void:
	var head: Vector3 = CompanionAnchors.HEADS.get(kind + "_" + pose, Vector3.ZERO)
	if head == Vector3.ZERO:
		return
	var bird := kind in ["puffin", "goose", "pelican", "nene"]
	for item in gear(level):
		var at: Vector2
		if item == "bow":
			# On top of the head, a little behind the middle.
			at = Vector2(head.x - head.z * 0.35, head.y - head.z + 0.6)
		elif pose == "sleep":
			continue  # the neck's tucked away
		elif kind == "gator":
			at = Vector2(head.x - head.z * 0.7, head.y + 1.4)
		elif bird:
			at = Vector2(head.x - 0.6, head.y + head.z)
		else:
			at = Vector2(head.x - 1.4, head.y + head.z * 0.8)
		var pattern: Dictionary = GEAR_PIXELS[item]
		var corner: Vector2i = Vector2i(roundi(at.x), roundi(at.y)) + pattern.at
		for row in pattern.rows.size():
			var line: String = pattern.rows[row]
			for col in line.length():
				var colour = GEAR_COLOURS.get(line[col])
				if colour != null:
					canvas.draw_rect(Rect2((Vector2(corner) + Vector2(col, row)) * px, Vector2(px, px)), colour)


## A companion's picture, with what it's earned on: for the Companions page.
class Picture:
	extends Control
	var kind := ""
	var level := 0
	var zoom := 4.0
	var _texture: Texture2D  # kept, so it isn't freed before it's drawn
	var _loaded := ""

	func _draw() -> void:
		if kind == "":
			return
		if _loaded != kind:
			_loaded = kind
			_texture = load("res://art/pets/%s_sit.png" % kind)
		var texture := _texture
		if texture == null:
			return
		var art := texture.get_size() * zoom
		var at := ((size - art) / 2.0).floor()
		draw_set_transform(at)
		draw_texture_rect(texture, Rect2(Vector2.ZERO, art), false)
		Companion.draw_gear(self, kind, "sit", level, zoom)
