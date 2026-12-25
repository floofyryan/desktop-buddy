class_name Clouds
## Clouds drifting across the sky by day, soft and pixel-puffy. Now and then
## one looks like something (a duck, a whale, a teapot...): click it to spot
## it, and it goes in the Cloud spotting log on the Collection tab.

## Seconds between clouds, at random in this range. The sky starts clear,
## and the first cloud takes a few minutes to come over.
const GAP := Vector2(150.0, 360.0)
const FIRST_GAP := Vector2(300.0, 600.0)
## At most this many in the sky at once.
const MOST := 2
## How often a new cloud's a shape, not a puff.
const SHAPE_CHANCE := 0.3
## How fast they drift, art px a second (the wind's always from the right).
const SPEED := 1.1
## Keys' worth of feet for spotting a shape you haven't seen before.
const SPOT_KEYS := 100
## Only by day, and not in bad weather.
const DARK := 0.35
const WEATHER := ["clear", "heat"]

const WHITE := Color("fbfcff")
const SHADE := Color("d8e2ee")
const BODY := Color("eef3fa")

## Every shape: what it looks like, and its picture ("#" is cloud).
const SHAPES := {
	duck = {name = "a duck", art = [
		"..........###.....",
		".........#####....",
		".........#######..",
		"###......#####....",
		"#####...#####.....",
		"################..",
		"################..",
		".##############...",
		"...##########.....",
]},
	rabbit = {name = "a bunny", art = [
		"...##.##......",
		"...##.##......",
		"...##.##......",
		"...##.##......",
		"..######......",
		".########.....",
		"..######......",
		".##########...",
		"############..",
		"############.#",
		"############..",
		".##########...",
]},
	whale = {name = "a whale", art = [
		"....................#.#...",
		".....................#....",
		"#..#...........#######....",
		"####.........###########..",
		".##........##############.",
		".###.....################.",
		"..#####.#################.",
		"...######################.",
		".....##################...",
		"........############......",
]},
	sheep = {name = "a sheep", art = [
		"...#.#.#.#.#......",
		"..############....",
		".##############...",
		"################..",
		"################..",
		".##############.##",
		"..############.###",
		"...#.#....#.#...##",
		"...#.#....#.#.....",
]},
	heart = {name = "a heart", art = [
		"..####...####..",
		".######.######.",
		"###############",
		"###############",
		".#############.",
		"..###########..",
		"....#######....",
		"......###......",
		".......#.......",
]},
	elephant = {name = "an elephant", art = [
		".....########.....",
		"...###########....",
		"..##############..",
		".################.",
		"##..##############",
		"#...##############",
		"#...##############",
		"#...###########...",
		"##..##.##...##.##.",
		"....##.##...##.##.",
]},
	teapot = {name = "a teapot", art = [
		".......##.......",
		".....######.....",
		"....########...#",
		"##.##########.##",
		"#.###########.#.",
		"#.############..",
		".#############..",
		"..##########....",
		"...########.....",
]},
	icecream = {name = "an ice cream cone", art = [
		"...####...",
		"..######..",
		".########.",
		"##########",
		"##########",
		".########.",
		"..######..",
		"..######..",
		"...####...",
		"...####...",
		"....##....",
		"....##....",
]},
	mushroom = {name = "a mushroom", art = [
		"....######....",
		"..##########..",
		".############.",
		"##############",
		"##############",
		".....####.....",
		".....####.....",
		"....######....",
]},
	turtle = {name = "a turtle", art = [
		"......#######........",
		"....###########......",
		"...#############.....",
		"..###############.###",
		"..################.##",
		"#################....",
		"..##..........##.....",
		"..##..........##.....",
]},
	fish = {name = "a fish", art = [
		"........######......",
		"......##########....",
		"#...##############..",
		"##.################.",
		"######.############.",
		"##.################.",
		"#...##############..",
		"......##########....",
		"........######......",
]},
	cat = {name = "a cat", art = [
		"#....#........",
		"##..##........",
		"######........",
		"######......#.",
		"######.....#..",
		".##########...",
		".##########...",
		".##########...",
		".##.##..##.##.",
]},
	car = {name = "a car", art = [
		"......########.......",
		".....##..##...##.....",
		"....##...##....##....",
		".###################.",
		"#####################",
		"#####################",
		"..###.........###....",
		"..###.........###....",
]},
	airplane = {name = "an airplane", art = [
		"...........##........",
		"...........###.......",
		"............###......",
		"##...........###.....",
		"###...........###....",
		".###################.",
		"#####################",
		".###################.",
		"###...........###....",
		"##...........###.....",
		"............###......",
		"...........###.......",
		"...........##........",
]},
	dinosaur = {name = "a dinosaur", art = [
		"...............####",
		"..............#####",
		"..............##...",
		".............###...",
		"............###....",
		".......#######.....",
		"....##########.....",
		"..############.....",
		"#####.#########....",
		"......###...###....",
		"......###...###....",
]},
	snail = {name = "a snail", art = [
		"......#####........",
		".....##...##.......",
		"....##.###.##......",
		"....##.#.#.##...#.#",
		"....##.##..##...#.#",
		".....##...##...###.",
		"##################.",
		".#################.",
]},
	bird = {name = "a bird", art = [
		"##..........##",
		".###......###.",
		"..####..####..",
		"....######....",
		".....####.....",
]},
	boot = {name = "a cowboy boot", art = [
		"....#####.....",
		"....#####.....",
		"....#####.....",
		"....#####.....",
		"....######....",
		"....##########",
		"##############",
		"##############",
]},
	crown = {name = "a crown", art = [
		"#....#....#",
		"##..###..##",
		"###.###.###",
		"###########",
		"###########",
		"###########",
]},
}


## The shapes' ids, in the order of the log.
static func ids() -> Array:
	return SHAPES.keys()


## A plain puffy cloud: a few overlapping bumps on a flat bottom, as rows
## of "#" and ".". The same seed always gives the same cloud.
static func puff(seed: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var wide := rng.randi_range(12, 22)
	var tall := rng.randi_range(5, 8)
	var bumps := []
	var x := 2.0
	while x < wide - 2.0:
		var r := rng.randf_range(2.0, tall * 0.75)
		bumps.append(Vector3(x + r * 0.5, tall - r * 0.8, r))
		x += r * rng.randf_range(0.9, 1.4)
	var rows := []
	for y in tall:
		var row := ""
		for xi in wide:
			var cell := Vector2(xi + 0.5, y + 0.5)
			var inside := y >= tall - 2 and xi >= 1 and xi < wide - 1  # the flat bottom
			for b in bumps:
				if cell.distance_to(Vector2(b.x, b.y)) <= b.z:
					inside = true
			row += "#" if inside else "."
		rows.append(row)
	return rows


## A shape for a new cloud: one you haven't spotted is three times as likely.
static func pick_shape(rng: RandomNumberGenerator, seen: Dictionary) -> String:
	var bag := []
	for id in SHAPES:
		for i in (1 if seen.has(id) else 3):
			bag.append(id)
	return bag[rng.randi() % bag.size()]


static func art_size(art: Array) -> Vector2:
	return Vector2(art[0].length(), art.size())


## The clickable box of a cloud in the sky: {x, y, art}.
static func box(cloud: Dictionary) -> Rect2:
	return Rect2(Vector2(cloud.x, cloud.y), art_size(cloud.art)).grow(1.0)


## Draws a cloud, each "#" `px` art px: bright on top, a soft shade along
## the bottom edges, tinted by the light (pink at dawn, gold at dusk).
static func draw(canvas: CanvasItem, art: Array, at: Vector2, px: float, alpha: float, light := Color.WHITE) -> void:
	var tall := art.size()
	for y in tall:
		var row: String = art[y]
		for x in row.length():
			if row[x] != "#":
				continue
			var above := y > 0 and (art[y - 1] as String)[x] == "#"
			var below := y < tall - 1 and (art[y + 1] as String)[x] == "#"
			var colour := BODY
			if not below:
				colour = SHADE
			elif not above:
				colour = WHITE
			colour = Color(colour * light, alpha)
			canvas.draw_rect(Rect2(at + Vector2(x, y) * px, Vector2(px, px)), colour)
