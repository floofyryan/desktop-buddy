class_name ISpy
## I Spy: now and then your buddy says "I spy with my little eye something
## beginning with W" (or "something red"), and you click anything on the
## road that fits: a prop going by, an animal, a car. Any thing that fits
## counts, as in the real game. A right guess wins bonus feet.
##
## What there is to spy is what's in view: the props (Scenery.prop_boxes),
## the animals (Scenery.critters) and the cars (Traffic.cars_now). Each has
## a name (what it begins with) and, where it's plain, a colour.

## Seconds on the road between games, at random in this range; the first
## comes sooner.
const GAP := Vector2(900.0, 1800.0)
const FIRST_GAP := 600.0
## How long you have to find it.
const TIME := 45.0
## A win, in keys' worth of feet (GameState.stride()).
const WIN_KEYS := 250
## At least this many things in view to start a game.
const ENOUGH := 3

## The props (Scenery.REGIONS, and the holidays' HOLIDAY_PROPS): what the
## thing is called, and its colour if it's plainly one ("" if not, or if it
## changes with the seasons).
const PROPS := {
	arch = ["arch", "red"], aspen = ["aspen", ""], balloons = ["balloons", ""], bamboo = ["bamboo", "green"],
	banana = ["banana tree", "green"], barn = ["barn", "red"], barrel_cactus = ["cactus", "green"], birch = ["birch", ""],
	bison = ["bison", "brown"], bush = ["bush", "green"], cabin = ["cabin", "brown"], cache = ["cache", "brown"],
	caribou = ["caribou", "brown"], cherry_tree = ["cherry tree", ""], chimney = ["chimney rock", ""],
	church = ["church", "white"], cider_stand = ["cider stand", ""], corn = ["cornstalk", "green"],
	cornshock = ["corn shock", "brown"], cotton = ["cotton", "white"], covered_bridge = ["covered bridge", "red"],
	covered_wagon = ["covered wagon", "white"], cypress = ["cypress", "green"], dune = ["dune", ""],
	elk = ["elk", "brown"], eucalyptus = ["eucalyptus", ""], fair = ["Ferris wheel", ""], fence = ["fence", "brown"],
	fern = ["fern", "green"], fir = ["fir tree", "green"], fireweed = ["fireweed", "pink"], flag = ["flag", ""],
	flamingo = ["flamingo", "pink"], fruit_stand = ["fruit stand", ""], geyser = ["geyser", "white"],
	goat = ["goat", "white"], grass = ["grass", "green"], grizzly = ["grizzly bear", "brown"], halfdome = ["Half Dome", "grey"],
	hay = ["hay bale", "yellow"], heart_sign = ["heart", "red"], hoodoo = ["hoodoo", "orange"],
	ice_cream = ["ice cream stand", ""], icefield = ["icefield", "white"], joshua = ["Joshua tree", ""],
	juniper = ["juniper", "green"], lavarock = ["lava rock", "black"], lh_marker = ["marker", ""],
	lighthouse = ["lighthouse", ""], liveoak = ["live oak", "green"], longhorn = ["longhorn", ""],
	mangrove = ["mangrove", "green"], maple = ["maple", ""], marker = ["marker", "green"], mesa = ["mesa", "orange"],
	moose = ["moose", "brown"], ocotillo = ["ocotillo", ""], onelane = ["one-lane sign", "yellow"], palm = ["palm tree", "green"],
	pasty_shack = ["pasty shack", ""], peach_stand = ["peach stand", ""], pelican = ["pelican", "brown"],
	pipeline = ["pipeline", "grey"], pole = ["pole", "brown"], ponderosa = ["ponderosa pine", ""],
	pot_of_gold = ["pot of gold", ""], pronghorn = ["pronghorn", ""], pumpjack = ["pumpjack", ""],
	pumpkin = ["pumpkin", "orange"], rabbitbrush = ["rabbitbrush", ""], rock = ["rock", "orange"], sage = ["sagebrush", ""],
	saguaro = ["saguaro", "green"], seaoats = ["sea oats", ""], shack = ["shack", ""], sheep = ["sheep", "white"],
	shrimpboat = ["shrimp boat", "white"], silo = ["silo", "grey"], snowfence = ["snow fence", "brown"],
	snowman = ["snowman", "white"], spruce = ["spruce", "green"], stonewall = ["stone wall", "grey"], stump = ["stump", "brown"],
	taro = ["taro", "green"], teton = ["mountain", "grey"], traps = ["lobster traps", ""], tree = ["tree", ""],
	tufa = ["tufa", ""], tumbleweed = ["tumbleweed", "brown"], umbrella = ["umbrella", ""], volcano = ["volcano", ""],
	waterfall = ["waterfall", ""], wildflowers = ["wildflowers", ""], windmill = ["windmill", ""], yucca = ["yucca", ""],
	sign = ["sign", ""], signposts = ["signposts", ""],
	halftimber = ["half-timbered house", "white"], vineyard = ["vineyard", "green"], onion = ["onion dome", "green"],
	maypole = ["maypole", "blue"], castle = ["castle", ""], cow = ["cow", "brown"], towerwall = ["town gate", ""],
	alps = ["mountain", "grey"],
}
## The cars (Traffic.KINDS and MORE), and the colours they're painted
## (Traffic.BODIES, by index; "" where it's not plain).
const CARS := {sedan = "car", pickup = "pickup truck", van = "van", rv = "RV", semi = "truck", moto = "motorcycle",
		logs = "logging truck"}
const CAR_COLOURS := ["red", "blue", "yellow", "green", "white", "", "orange", "purple", "blue", "grey"]


## A thing in view: {name, colour, box (art px)}.
static func thing(name: String, colour: String, box: Rect2) -> Dictionary:
	return {name = name, colour = colour, box = box}


static func prop_thing(prop: String, box: Rect2) -> Dictionary:
	var known: Array = PROPS.get(prop, [prop.replace("_", " "), ""])
	return thing(known[0], known[1], box)


static func car_thing(kind: String, body: int, box: Rect2) -> Dictionary:
	return thing(CARS.get(kind, "car"), CAR_COLOURS[body % CAR_COLOURS.size()], box)


static func critter_thing(kind: Dictionary, box: Rect2) -> Dictionary:
	var words: PackedStringArray = kind.name.split(" ")
	return thing(words[-1].to_lower() if kind.id != "nene" else "nēnē", "", box)


## A clue for a thing: {by = "letter" or "colour", value}. By colour about
## half the time, when it has one.
static func clue_for(target: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	if target.colour != "" and rng.randf() < 0.5:
		return {by = "colour", value = target.colour}
	return {by = "letter", value = first_letter(target.name)}


static func first_letter(name: String) -> String:
	return name.substr(0, 1).to_upper()


## Whether a thing fits the clue.
static func fits(clue: Dictionary, candidate: Dictionary) -> bool:
	if clue.by == "colour":
		return candidate.colour == clue.value
	return first_letter(candidate.name) == clue.value


static func clue_text(clue: Dictionary) -> String:
	if clue.by == "colour":
		return "something %s" % clue.value
	return "something beginning with %s" % clue.value


## What the corner tag says while a game's on.
static func tag_text(clue: Dictionary) -> String:
	return "I SPY: %s" % (str(clue.value).to_upper() if clue.by == "colour" else "\"%s\"" % clue.value)


## "a windmill" / "an elk".
## Things you'd say "some" of.
const SOME := ["grass", "bamboo", "cotton", "taro", "sea oats", "wildflowers", "balloons", "lobster traps", "signposts",
		"rabbitbrush", "sagebrush", "fireweed"]


static func a(name: String) -> String:
	if name == "Half Dome":
		return name
	if name in SOME:
		return "some " + name
	if name == "RV":
		return "an RV"
	return ("an " if name[0].to_lower() in "aeiou" else "a ") + name
