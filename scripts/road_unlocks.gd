class_name RoadUnlocks
## New things turn up along the road as you travel, so there's always more to
## find: traffic, plates, animals, clouds and the weather are there from the
## start, and the rest open one at a time over the first 5,000 miles (by
## GameState.feet, every foot you've ever gone): months of typing a lot. Your buddy says when
## each one opens (Buddy._check_unlocks).
##
## It goes by the miles alone: a save from before this came in keeps all it's
## collected (the shells, kites and plates stay in the Collection), but
## something further along the ladder than you've gone waits till you get there.

const LADDER := [
	{id = "hitchhikers", miles = 40, name = "Hitchhikers",
		say = "New on the road: hitchhikers! Someone thumbing a ride? Click them to give them a lift."},
	{id = "planes", miles = 150, name = "Banner planes",
		say = "New on the road: banner planes! Some of them drop a package. Click it before it's gone."},
	{id = "ispy", miles = 350, name = "I Spy",
		say = "New on the road: I Spy! Now and then I'll spy something ahead for you to find."},
	{id = "yard_sales", miles = 600, name = "Yard sales",
		say = "New on the road: yard sales! Keep an eye out for one by the road. They sell the oddest things."},
	{id = "quiz", miles = 900, name = "The state line quiz",
		say = "New on the road: the state line quiz! Next time we cross into a new state, I've got a question for you."},
	{id = "kites", miles = 1300, name = "Kites",
		say = "New on the road: kites! On breezy days we fly one, and loose ones blow by to catch."},
	{id = "car_washes", miles = 1800, name = "Car washes",
		say = "New on the road: car washes! The ride gets dusty now. Look out for a car wash by the road."},
	{id = "shells", miles = 2400, name = "Beachcombing",
		say = "New on the road: beachcombing! On the coasts, click the shells by the road to pick them up."},
	{id = "fireflies", miles = 3100, name = "Fireflies",
		say = "New on the road: fireflies! On summer nights, click them to catch them in a jar."},
	{id = "drive_ins", miles = 4000, name = "Drive-in movies",
		say = "New on the road: drive-in movies! After dark, look out for the big screen by the road."},
	{id = "rainbows", miles = 5000, name = "Rainbows",
		say = "New on the road: rainbows! Watch the sky after the rain."},
]
## Bingo squares that need a feature open.
const SQUARES := {hitchhikers = ["do:rider"], planes = ["do:package"], ispy = ["do:ispy"], yard_sales = ["do:sale"],
		quiz = ["do:quiz"], kites = ["do:kite"], car_washes = ["do:wash"], shells = ["do:shell"]}

## Everything open, whatever the miles (the tests use this).
static var everything := false


static func find(id: String) -> Dictionary:
	for each in LADDER:
		if each.id == id:
			return each
	return {}


static func miles() -> float:
	return GameState.feet / float(Route.FEET_PER_MILE)


## Whether `id` (a LADDER id) has turned up on the road yet.
static func open(id: String) -> bool:
	if everything:
		return true
	var it := find(id)
	return it.is_empty() or miles() >= it.miles


## The ids open now.
static func opened() -> Array:
	return LADDER.filter(func(each): return open(each.id)).map(func(each): return each.id)


## The next to open: {id, miles, name, say}, or {} when they're all open.
static func next() -> Dictionary:
	for each in LADDER:
		if not open(each.id):
			return each
	return {}
