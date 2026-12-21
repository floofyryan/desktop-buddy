class_name Bingo
## Road bingo: a new card every day, 5 by 5 with a free square in the
## middle, of things to spot on the road ahead and things to do. Squares mark
## themselves: a windmill going by, a red car, a Texas plate, a moose, a stop
## reached. A line (across, down or corner to corner) is a BINGO, worth bonus
## feet; the whole card is a blackout, worth a lot more.
##
## The card is made for where you're going that day (`make_card`): only
## things that grow by that road, the animals that live there, the plates of
## the states along it, and cars only if Traffic is on.

const SIZE := 5
const FREE := 12  ## the middle square
## A line's bonus, in keys' worth of feet (GameState.stride()); and the
## whole card's.
const LINE_KEYS := 600
const BLACKOUT_KEYS := 6000

## The props worth spotting (Scenery.REGIONS), with what the square says.
## The rest (poles, rocks, grass) are too everyday, and the animals on
## signs and in fields are left to the animals by the road.
const PROPS := {
	tree = "A shade tree", fence = "A fence", corn = "A cornfield", hay = "Hay bales", barn = "A red barn",
	silo = "A silo", windmill = "A windmill", pumpjack = "An oil pumpjack", saguaro = "A saguaro", mesa = "A mesa",
	barrel_cactus = "A barrel cactus", tumbleweed = "A tumbleweed", palm = "A palm tree", lighthouse = "A lighthouse",
	fir = "A fir tree", fern = "Ferns", birch = "A birch tree", cypress = "A cypress", cabin = "A log cabin",
	waterfall = "A waterfall", spruce = "A spruce", sage = "Sagebrush", ponderosa = "A ponderosa pine",
	aspen = "Aspens", stonewall = "A stone wall", juniper = "A juniper", dune = "A sand dune", maple = "A maple",
	mangrove = "Mangroves", volcano = "A volcano", fireweed = "Fireweed", teton = "A big peak", yucca = "A yucca",
	wildflowers = "Wildflowers", covered_wagon = "A covered wagon", covered_bridge = "A covered bridge",
	cider_stand = "A cider stand", church = "A country church", fruit_stand = "A fruit stand",
	peach_stand = "A peach stand", banana = "Banana trees", lavarock = "Lava rock", rabbitbrush = "Rabbitbrush",
	snowfence = "A snow fence", shack = "A shack", onelane = "A one-lane bridge", icefield = "An icefield",
	umbrella = "A beach umbrella", stump = "A stump", cache = "A food cache", tufa = "Tufa towers",
	traps = "Lobster traps", taro = "Taro fields", signposts = "A signpost forest", shrimpboat = "A shrimp boat",
	seaoats = "Sea oats", ocotillo = "An ocotillo", pipeline = "A pipeline", marker = "A channel marker",
	liveoak = "A live oak", joshua = "A Joshua tree", hoodoo = "A hoodoo", halfdome = "Half Dome",
	eucalyptus = "A eucalyptus", cotton = "Cotton", chimney = "Chimney Rock", cherry_tree = "A cherry tree",
	bamboo = "Bamboo", arch = "A rock arch", geyser = "A geyser", pasty_shack = "A pasty shack",
	sign = "A route sign",
}
## Cars (Traffic.KINDS and CAR_REGIONS), and their colours (Traffic.BODIES).
const CARS := {pickup = "A pickup", van = "A van", rv = "An RV", semi = "A big rig", moto = "A motorcycle",
		logs = "A logging truck"}
const COLOURS := {0: "A red car", 1: "A blue car", 2: "A yellow car", 3: "A green car", 7: "A purple car",
		4: "A white car"}
## Things to do, and what each square says.
const DOS := {
	stop = "Reach a stop", town = "Pass a town", goal = "Hit today's goal", pet = "Pet your buddy",
	keys1000 = "Type 1,000 keys", keys5000 = "Type 5,000 keys", roadside = "A roadside surprise",
	fish = "Catch a fish", photo = "Take a photo", fix = "Fix a mishap", rider = "Give someone a ride",
	package = "Catch a care package", ispy = "Win a game of I Spy",
	quiz = "Ace a state line quiz", sale = "Buy at a yard sale", wash = "Get a car wash", cloud = "Spot a shape in the clouds", kite = "Loop the loop with a kite", shell = "Pick up a seashell",
}
## The squares that go when a setting's turned off.
const OFF_WITH := {sky_show = ["do:cloud", "do:package"], kites = ["do:kite"], beachcombing = ["do:shell"],
	stands = ["do:sale", "do:wash"], road_games = ["do:ispy", "do:quiz"]}
## The lines: five across, five down, two corner to corner.
const LINES := [[0, 1, 2, 3, 4], [5, 6, 7, 8, 9], [10, 11, 12, 13, 14], [15, 16, 17, 18, 19], [20, 21, 22, 23, 24],
		[0, 5, 10, 15, 20], [1, 6, 11, 16, 21], [2, 7, 12, 17, 22], [3, 8, 13, 18, 23], [4, 9, 14, 19, 24],
		[0, 6, 12, 18, 24], [4, 8, 12, 16, 20]]
## Where the less usual cars drive (a copy of Traffic.MORE, which can't be
## used here: Traffic needs the game running).
const CAR_REGIONS := {
	rv = ["redrock", "geysers", "tetons", "glacier", "rockies", "alpine", "canyon", "aspens", "frontrange", "bigsky",
			"cascades", "sanddunes", "deathvalley", "highsierra"],
	semi = ["plains", "prairie", "transpecos", "chihuahuan", "highdesert", "snakeriver"],
	logs = ["forest", "cascades", "northwoods", "superior", "pacific"],
	moto = ["blueridge", "badlands", "trail", "bigsky", "hillcountry", "eastsierra"],
}


## What a square says.
static func label(id: String) -> String:
	if id == "free":
		return "FREE"
	var bits := id.split(":")
	match bits[0]:
		"prop":
			return PROPS.get(bits[1], bits[1])
		"critter":
			var kind := Wildlife.find(bits[1])
			if kind.is_empty():
				return bits[1]
			if kind.id == "nene":
				return "A nēnē"
			var name: String = kind.name.to_lower()
			return ("An " if name[0] in "aeiou" else "A ") + name
		"car":
			return CARS.get(bits[1], bits[1])
		"colour":
			return COLOURS.get(int(bits[1]), "A car")
		"plate":
			return "A %s plate" % Plates.find(bits[1]).get("name", bits[1])
		"do":
			return DOS.get(bits[1], bits[1])
	return id


## Everything that could go on a card for the road ahead: `regions` and
## `states` along it; `traffic` if the cars are on; `mishaps` if they happen.
static func candidates(regions: Array, states: Array, traffic: bool, mishaps: bool) -> Dictionary:
	var props := []
	var critters := []
	var cars := []
	for region in regions:
		for prop in Scenery.REGIONS.get(region, {}):
			if PROPS.has(prop) and "prop:" + prop not in props:
				props.append("prop:" + prop)
		for kind in Wildlife.for_region(region, false):
			if kind.rarity in ["common", "uncommon"] and "critter:" + kind.id not in critters:
				critters.append("critter:" + kind.id)
		if traffic:
			for car in CAR_REGIONS:
				if region in CAR_REGIONS[car] and "car:" + car not in cars:
					cars.append("car:" + car)
	if traffic:
		for car in ["pickup", "van", "semi"]:
			if "car:" + car not in cars:
				cars.append("car:" + car)
		for colour in COLOURS:
			cars.append("colour:%d" % colour)
		for state in states:
			if not Plates.find(state).is_empty() and "plate:" + state not in cars:
				cars.append("plate:" + state)
	var dos := ["do:stop", "do:town", "do:goal", "do:pet", "do:keys1000", "do:keys5000", "do:roadside", "do:photo",
			"do:rider", "do:package", "do:ispy", "do:sale", "do:wash", "do:cloud"]
	if regions.any(func(region): return Fishing.water(region) != ""):
		dos.append("do:fish")
	if regions.any(func(region): return region in Seashells.regions()):
		dos.append("do:shell")
	if regions.any(func(region): return region in Kites.WINDY):
		dos.append("do:kite")
	if mishaps:
		dos.append("do:fix")
	if states.size() > 1:
		dos.append("do:quiz")  # a state line ahead
	# Nothing you've turned off in Settings.
	for off in OFF_WITH:
		if not GameState.settings.get(off, true):
			for square in OFF_WITH[off]:
				dos.erase(square)
	for feature in RoadUnlocks.SQUARES:
		if not RoadUnlocks.open(feature):
			for square in RoadUnlocks.SQUARES[feature]:
				dos.erase(square)
	return {props = props, critters = critters, cars = cars, dos = dos}


## A day's card: 25 square ids, "free" in the middle. The same seed and road
## give the same card.
static func make_card(seed: int, regions: Array, states: Array, traffic: bool, mishaps: bool) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pool := candidates(regions, states, traffic, mishaps)
	var picked := []
	# A mix: some of each, then fill up from whatever's left.
	for part in [["props", 10], ["critters", 3], ["cars", 6], ["dos", 5]]:
		var from: Array = pool[part[0]].duplicate()
		_shuffle(from, rng)
		picked.append_array(from.slice(0, part[1]))
	var rest: Array = pool.props + pool.critters + pool.cars + pool.dos
	rest = rest.filter(func(id): return id not in picked)
	_shuffle(rest, rng)
	while picked.size() < SIZE * SIZE - 1 and not rest.is_empty():
		picked.append(rest.pop_back())
	while picked.size() < SIZE * SIZE - 1:
		picked.append("do:keys1000" if "do:keys1000" not in picked else "do:stop")  # never short
	picked = picked.slice(0, SIZE * SIZE - 1)
	_shuffle(picked, rng)
	picked.insert(FREE, "free")
	return picked


static func _shuffle(list: Array, rng: RandomNumberGenerator) -> void:
	for i in range(list.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap = list[i]
		list[i] = list[j]
		list[j] = swap


## The lines complete on a card with these squares marked.
static func lines_done(marked: Array) -> Array:
	return LINES.filter(func(line): return line.all(func(i): return marked[i]))


## A line's index list that one more square would finish, if any (for the
## buddy's "one away!").
static func one_away(marked: Array) -> bool:
	return LINES.any(func(line): return line.filter(func(i): return not marked[i]).size() == 1)


## Draws a card in `rect`: a paper card with B I N G O across the top and the
## squares, the marked ones daubed.
static func draw_card(canvas: CanvasItem, rect: Rect2, card: Array, marked: Array, font: Font, bold: Font) -> void:
	canvas.draw_rect(rect.grow(4), Color("8c2f3a"))
	canvas.draw_rect(rect, Color("fbf6e6"))
	var head := rect.size.y * 0.13
	var cell := Vector2(rect.size.x / SIZE, (rect.size.y - head) / SIZE)
	var colours := [Color("c8382a"), Color("2e6fb0"), Color("e0a020"), Color("3c8f4a"), Color("8c4fb0")]
	for c in SIZE:
		var r := Rect2(rect.position + Vector2(c * cell.x, 0), Vector2(cell.x, head))
		canvas.draw_rect(r.grow(-2), colours[c])
		canvas.draw_string(bold, Vector2(r.position.x, r.position.y + head * 0.74), "BINGO"[c],
				HORIZONTAL_ALIGNMENT_CENTER, r.size.x, int(head * 0.7), Color("fff8e8"))
	var size := int(clampf(cell.x / 8.5, 9, 14))
	for i in card.size():
		var r := Rect2(rect.position + Vector2((i % SIZE) * cell.x, head + (i / SIZE) * cell.y), cell)
		canvas.draw_rect(r, Color("c9b48a"), false, 1.0)
		if marked[i]:
			# A dauber's splotch.
			var centre := r.get_center()
			var radius := minf(cell.x, cell.y) * 0.38
			canvas.draw_circle(centre, radius, Color(0.62, 0.36, 0.78, 0.35))
			canvas.draw_circle(centre + Vector2(radius * 0.25, -radius * 0.2), radius * 0.55, Color(0.62, 0.36, 0.78, 0.15))
	# The lines got, struck through, under the words.
	for done in lines_done(marked):
		var a: Vector2 = rect.position + Vector2((done[0] % SIZE + 0.5) * cell.x, head + (done[0] / SIZE + 0.5) * cell.y)
		var b: Vector2 = rect.position + Vector2((done[-1] % SIZE + 0.5) * cell.x, head + (done[-1] / SIZE + 0.5) * cell.y)
		canvas.draw_line(a, b, Color(0.85, 0.25, 0.25, 0.35), maxf(3.0, cell.y * 0.12), true)
	for i in card.size():
		var r := Rect2(rect.position + Vector2((i % SIZE) * cell.x, head + (i / SIZE) * cell.y), cell)
		var free: bool = card[i] == "free"
		var text := label(card[i])
		var lines := _wrap(text, font, size, r.size.x - 8.0)
		var line_h := size * 1.15
		var y := r.get_center().y - (lines.size() * line_h) / 2.0 + size * 0.85
		for line in lines:
			canvas.draw_string(bold if free or marked[i] else font, Vector2(r.position.x + 4.0, y), line,
					HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 8.0, size + (4 if free else 0),
					Color("2a1a30") if marked[i] else Color("3a2a20"))
			y += line_h


static func _wrap(text: String, font: Font, size: int, width: float) -> Array:
	var lines := []
	var line := ""
	for word in text.split(" "):
		var tried := word if line == "" else line + " " + word
		if line != "" and font.get_string_size(tried, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
			lines.append(line)
			line = word
		else:
			line = tried
	if line != "":
		lines.append(line)
	return lines


## Loaded by path, not by class name, so they work even before Godot has
## noticed the new scripts (an out-of-date class list broke the game).
const RoadUnlocks := preload("res://scripts/road_unlocks.gd")
