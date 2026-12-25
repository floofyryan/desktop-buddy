class_name Unfolding
## The road wakes up slowly. A new trip starts with just the road, the
## scenery and the traffic going by; the other things that turn up along the
## way (clouds to spot, animals, kites, hitchhikers, drive-ins...) come along
## one at a time as the keys add up, so there's always something new ahead
## for a long while: the last of them about 450,000 keys in, some 45 days of
## heavy typing (10,000 keys a day), or about half a year at the usual daily
## goal.
##
## Nothing that's already turned up goes away again: something from it in a
## collection (an animal in the field guide, a kite in the shed) keeps it on
## the road whatever the keys say (GameState.road_has).
##
## The settings that turn these things off still do; this only says when
## each one first comes along.

## Each thing, in the order they come: its id, the setting that turns it
## off ("" for none), the lifetime keys it comes along at, what your buddy says the first time, and what its Collection
## page says until then (with the keys still to go put in).
const STEPS := [
	{id = "challenges", setting = "challenges", keys = 10000,
			say = "Now and then I'll race you! Type fast enough and the next keys count double."},
	{id = "clouds", setting = "sky_show", keys = 20000,
			say = "Clouds are rolling in! Some look like things: click one that does to spot it."},
	{id = "wildlife", setting = "", keys = 35000,
			say = "Look, animals by the road! Click one that sparkles to put it in the field guide."},
	{id = "roadside", setting = "roadside", keys = 50000,
			say = "Things happen by the road now and then. Keep an eye out!"},
	{id = "plates", setting = "traffic", keys = 70000,
			say = "I can read some of the licence plates now! Click a car with a new one to spot it."},
	{id = "kites", setting = "kites", keys = 90000,
			say = "It's breezy enough for my kite! Watch for loose kites blowing by, too."},
	{id = "i_spy", setting = "road_games", keys = 110000,
			say = "Fancy a game of I Spy? I'll start one now and then."},
	{id = "night_sky", setting = "sky_show", keys = 130000,
			say = "On clear nights, watch for shooting stars. Click one to make a wish!"},
	{id = "hitchhikers", setting = "", keys = 150000,
			say = "Sometimes people hitch a ride out here. Click one to give them a lift!"},
	{id = "mishaps", setting = "mishaps", keys = 175000,
			say = "The ride's not new any more. If something breaks, your typing fixes it!"},
	{id = "banner_planes", setting = "sky_show", keys = 200000,
			say = "Little planes fly over with banners sometimes. Some drop a package!"},
	{id = "yard_sales", setting = "stands", keys = 225000,
			say = "Yard sale season! Click a table by the road to have a rummage."},
	{id = "rainbows", setting = "sky_show", keys = 250000,
			say = "After the rain, look for rainbows. There's a pot of gold at the end!"},
	{id = "bingo", setting = "road_games", keys = 275000,
			say = "Road bingo! There's a new card every day in the Garage."},
	{id = "seashells", setting = "beachcombing", keys = 300000,
			say = "Shells wash up on the shore by the road now. Click one to pick it up!"},
	{id = "drive_ins", setting = "stands", keys = 325000,
			say = "Drive-ins open after dark. Click one to catch a film!"},
	{id = "car_washes", setting = "stands", keys = 350000,
			say = "The ride's getting dusty. Car washes turn up by the road by day."},
	{id = "state_quiz", setting = "road_games", keys = 375000,
			say = "New game: when we cross a state line, I'll ask you about it!"},
	{id = "fireflies", setting = "fireflies", keys = 400000,
			say = "On summer nights there are fireflies. Click one to catch it in a jar!"},
	{id = "marshmallows", setting = "", keys = 425000,
			say = "I found marshmallows! When we camp, click the fire to toast one."},
	{id = "road_works", setting = "roadside", keys = 450000,
			say = "Road works ahead, sometimes. We'll slow down through them."},
]

## Lifetime keys for each id, looked up from STEPS.
static var _keys := {}


## The lifetime keys `id` comes along at (0 for anything not held back).
static func keys_for(id: String) -> int:
	if _keys.is_empty():
		for step in STEPS:
			_keys[step.id] = step.keys
	return _keys.get(id, 0)


## Whether `id` is on the road after `total_keys` keys, or because the save
## already has something from it (`kept`).
static func is_open(id: String, total_keys: int, kept := false) -> bool:
	return kept or total_keys >= keys_for(id)


## The steps that came along between `before` and `after` lifetime keys.
static func opened_between(before: int, after: int) -> Array:
	return STEPS.filter(func(step): return before < step.keys and step.keys <= after)


## The step `id` ({} if it isn't held back).
static func find(id: String) -> Dictionary:
	for step in STEPS:
		if step.id == id:
			return step
	return {}
