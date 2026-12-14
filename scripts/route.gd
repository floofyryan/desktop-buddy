class_name Route
## The road trip: Route 66, from Chicago to the Santa Monica Pier.
##
## Distance is measured in feet. Every key you type moves you along by the
## stride of the best vehicle you've unlocked (Catalog.VEHICLES, `feet`): a
## 2.5 ft walking step on foot, more on a skateboard, a bike, a car and so on.
## Reaching a stop unlocks its rewards (item ids from Catalog, or engine
## upgrades "engine_1" to "engine_3"). Miles are approximate driving distances
## from Chicago; lat/lon place the stop on the map in the Garage.
##
## After Santa Monica, the trip starts again from Chicago (a new lap); you
## keep everything you've unlocked.
##
## region picks the roadside scenery from that stop until the next one
## (see Scenery in scripts/scenery.gd).

const FEET_PER_MILE := 5280

const NAME := "Route 66"

const STOPS := [
	{id = "chicago", name = "Chicago", state = "IL", miles = 0, lat = 41.88, lon = -87.63, major = true,
		region = "plains", sight = "Where Route 66 begins, on Adams Street", rewards = []},
	{id = "cicero", name = "Cicero", state = "IL", miles = 7, lat = 41.85, lon = -87.75,
		region = "plains", sight = "Out of the city on Ogden Avenue", rewards = ["skateboard"]},
	{id = "willowbrook", name = "Willowbrook", state = "IL", miles = 22, lat = 41.77, lon = -87.94,
		region = "plains", sight = "Fried chicken at Dell Rhea's Chicken Basket", rewards = ["bike"]},
	{id = "joliet", name = "Joliet", state = "IL", miles = 45, lat = 41.53, lon = -88.08,
		region = "plains", sight = "Time to get some wheels", rewards = ["car"]},
	{id = "pontiac", name = "Pontiac", state = "IL", miles = 100, lat = 40.88, lon = -88.63,
		region = "plains", sight = "Murals and a Route 66 museum", rewards = ["hat_cap"]},
	{id = "springfield_il", name = "Springfield", state = "IL", miles = 200, lat = 39.80, lon = -89.64,
		region = "plains", sight = "Abraham Lincoln's hometown", rewards = ["hat_tophat", "paint_blue"]},
	{id = "st_louis", name = "St. Louis", state = "MO", miles = 300, lat = 38.63, lon = -90.20, major = true,
		region = "plains", sight = "Crossing the mighty Mississippi", rewards = ["boat"]},
	{id = "rolla", name = "Rolla", state = "MO", miles = 405, lat = 37.95, lon = -91.77,
		region = "plains", sight = "Halfway between St. Louis and Springfield", rewards = ["suit_racer"]},
	{id = "springfield_mo", name = "Springfield", state = "MO", miles = 515, lat = 37.21, lon = -93.29,
		region = "plains", sight = "The birthplace of Route 66", rewards = ["engine_1", "paint_green"]},
	{id = "joplin", name = "Joplin", state = "MO", miles = 585, lat = 37.08, lon = -94.51,
		region = "prairie", sight = "Next stop: the Kansas corner", rewards = ["hat_beanie"]},
	{id = "tulsa", name = "Tulsa", state = "OK", miles = 695, lat = 36.15, lon = -95.99,
		region = "prairie", sight = "Say hi to the Blue Whale of Catoosa", rewards = ["extra_shades", "decal_stripes"]},
	{id = "okc", name = "Oklahoma City", state = "OK", miles = 800, lat = 35.47, lon = -97.52, major = true,
		region = "prairie", sight = "A giant soda bottle at Pops", rewards = ["plane", "hat_cowboy"]},
	{id = "amarillo", name = "Amarillo", state = "TX", miles = 1060, lat = 35.22, lon = -101.83, major = true,
		region = "prairie", sight = "Cars nose-down at Cadillac Ranch", rewards = ["paint_yellow", "suit_aviator", "suit_cowboy"]},
	{id = "tucumcari", name = "Tucumcari", state = "NM", miles = 1170, lat = 35.17, lon = -103.72,
		region = "desert", sight = "Neon motel signs all night", rewards = ["paint_pink", "extra_goggles"]},
	{id = "albuquerque", name = "Albuquerque", state = "NM", miles = 1345, lat = 35.08, lon = -106.65, major = true,
		region = "desert", sight = "Hot-air balloons fill the sky", rewards = ["carpet"]},
	{id = "gallup", name = "Gallup", state = "NM", miles = 1485, lat = 35.53, lon = -108.74,
		region = "desert", sight = "Red rocks and trading posts", rewards = ["hat_pirate", "engine_2"]},
	{id = "holbrook", name = "Holbrook", state = "AZ", miles = 1580, lat = 34.90, lon = -110.16,
		region = "desert", sight = "The Petrified Forest and the Painted Desert", rewards = ["hat_wizard"]},
	{id = "winslow", name = "Winslow", state = "AZ", miles = 1610, lat = 35.02, lon = -110.70,
		region = "desert", sight = "Meteor Crater: did something land here?", rewards = ["spaceship"]},
	{id = "flagstaff", name = "Flagstaff", state = "AZ", miles = 1670, lat = 35.20, lon = -111.65, major = true,
		region = "desert", sight = "Pine forests and starry skies", rewards = ["suit_tux", "suit_astro"]},
	{id = "williams", name = "Williams", state = "AZ", miles = 1700, lat = 35.25, lon = -112.19,
		region = "desert", sight = "The gateway to the Grand Canyon", rewards = ["decal_number", "paint_silver"]},
	{id = "kingman", name = "Kingman", state = "AZ", miles = 1820, lat = 35.19, lon = -114.05,
		region = "desert", sight = "Wild burros on the old road", rewards = ["suit_knight", "extra_scarf"]},
	{id = "needles", name = "Needles", state = "CA", miles = 1880, lat = 34.85, lon = -114.61,
		region = "desert", sight = "Welcome to California!", rewards = ["paint_black", "hat_helmet"]},
	{id = "barstow", name = "Barstow", state = "CA", miles = 2025, lat = 34.90, lon = -117.02,
		region = "desert", sight = "Across the Mojave Desert", rewards = ["engine_3"]},
	{id = "san_bernardino", name = "San Bernardino", state = "CA", miles = 2100, lat = 34.11, lon = -117.29,
		region = "coast", sight = "Palm trees ahead", rewards = ["hat_crown", "suit_hawaii"]},
	{id = "santa_monica", name = "Santa Monica", state = "CA", miles = 2175, lat = 34.01, lon = -118.50, major = true,
		region = "coast", sight = "The end of the trail, on the pier", rewards = ["dragon"]},
]


static func total_feet() -> int:
	return STOPS[-1].miles * FEET_PER_MILE


static func total_miles() -> int:
	return STOPS[-1].miles


static func feet_at(stop: Dictionary) -> int:
	return stop.miles * FEET_PER_MILE


## Feet as miles, e.g. 12.4.
static func miles(feet: int) -> float:
	return float(feet) / FEET_PER_MILE


static func label(stop: Dictionary) -> String:
	return "%s, %s" % [stop.name, stop.state]


## How far into the current lap `feet` is.
static func lap_feet(feet: int) -> int:
	return feet % total_feet()


static func lap(feet: int) -> int:
	return feet / total_feet() + 1


## The last stop passed (or the start) in the current lap.
static func current_stop(feet: int) -> Dictionary:
	var at := lap_feet(feet)
	var current: Dictionary = STOPS[0]
	for stop in STOPS:
		if feet_at(stop) <= at:
			current = stop
	return current


## The next stop ahead in the current lap.
static func next_stop(feet: int) -> Dictionary:
	var at := lap_feet(feet)
	for stop in STOPS:
		if feet_at(stop) > at:
			return stop
	return STOPS[-1]


## The stop whose rewards include `id`, or {} if it isn't a trip reward.
static func stop_for(id: String) -> Dictionary:
	for stop in STOPS:
		if id in stop.rewards:
			return stop
	return {}


## Stops reached by going from `from` feet to `to` feet, in order, as
## [{stop, lap, point}]. The start (Chicago) isn't counted: arriving in Santa
## Monica ends a lap and the next one starts there.
static func stops_between(from: int, to: int) -> Array:
	var total := total_feet()
	var passed := []
	for stop in STOPS.slice(1):
		var at := feet_at(stop)
		# The first time this stop comes up after `from`.
		var point := (floori(float(from - at) / total) + 1) * total + at
		while point <= to:
			passed.append({stop = stop, lap = point / total + (0 if at == total else 1), point = point})
			point += total
	passed.sort_custom(func(a, b): return a.point < b.point)
	return passed
