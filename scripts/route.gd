class_name Route
## The road trips: first Route 66, from Chicago to the Santa Monica Pier, then
## the Pacific Coast Highway, from Santa Monica up the coast to Seattle, then
## the Great River Road down the Mississippi, from its source to the Gulf.
##
## Distance is measured in feet. Every key you type moves you along by the
## stride of the best vehicle you've unlocked (Catalog.VEHICLES, `feet`): a
## 2.5 ft walking step on foot, more on a skateboard, a bike, a car and so on.
## Reaching a stop unlocks its rewards (item ids from Catalog, or engine
## upgrades "engine_1" to "engine_3"). Miles are approximate driving distances
## from the start of that trip; lat/lon place the stop on the map in the Garage.
##
## GameState keeps which trip you're on (`trip_id`) and how far into it
## (`trip_at`, in feet). When you finish one, the next is the one you picked
## in the Garage, or else the one after it in TRIPS (the first after the
## last); you keep everything you've unlocked. These functions work on a trip
## and a distance into it.
##
## `via` lists points [lat, lon] the road goes through on the way to a stop,
## so the map's road follows the coast.
##
## region picks the roadside scenery from that stop until the next one
## (see Scenery in scripts/scenery.gd). A `major` stop gives a postcard
## (art/postcards/<id>.png).

const FEET_PER_MILE := 5280

const ROUTE_66 := [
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

const PACIFIC_COAST := [
	{id = "pch_santa_monica", name = "Santa Monica", state = "CA", miles = 0, lat = 34.01, lon = -118.50,
		region = "pacific", sight = "North up the coast on Highway 1", rewards = []},
	{id = "malibu", name = "Malibu", state = "CA", miles = 20, lat = 34.03, lon = -118.78,
		region = "pacific", sight = "Surfers at Surfrider Beach", rewards = ["paint_sunset"]},
	{id = "santa_barbara", name = "Santa Barbara", state = "CA", miles = 95, lat = 34.42, lon = -119.70,
		region = "pacific", sight = "Red-tiled roofs and a long wooden wharf", via = [[34.05, -118.95], [34.14, -119.18], [34.28, -119.29], [34.37, -119.48]],
		rewards = ["hat_visor"]},
	{id = "san_luis_obispo", name = "San Luis Obispo", state = "CA", miles = 190, lat = 35.28, lon = -120.66,
		region = "pacific", sight = "An old mission in a little college town", via = [[34.47, -120.22], [34.62, -120.45], [34.95, -120.44], [35.12, -120.6]],
		rewards = ["decal_wave"]},
	{id = "san_simeon", name = "San Simeon", state = "CA", miles = 235, lat = 35.64, lon = -121.19,
		region = "pacific", sight = "Elephant seals snoozing on the beach", via = [[35.37, -120.85], [35.56, -121.09]],
		rewards = ["paint_seafoam"]},
	{id = "big_sur", name = "Big Sur", state = "CA", miles = 300, lat = 36.27, lon = -121.81, major = true,
		region = "pacific", sight = "Cliffs, waves and Bixby Creek Bridge", via = [[35.8, -121.33], [35.98, -121.47], [36.12, -121.63]],
		rewards = ["extra_lei"]},
	{id = "monterey", name = "Monterey", state = "CA", miles = 330, lat = 36.60, lon = -121.89,
		region = "pacific", sight = "Sea otters floating in the kelp", via = [[36.37, -121.9], [36.52, -121.93]],
		rewards = ["hat_sailor"]},
	{id = "santa_cruz", name = "Santa Cruz", state = "CA", miles = 375, lat = 36.97, lon = -122.03,
		region = "pacific", sight = "A seaside boardwalk with a wooden roller coaster", via = [[36.76, -121.75], [36.91, -121.79]],
		rewards = ["surfboard", "paint_boardwalk"]},
	{id = "san_francisco", name = "San Francisco", state = "CA", miles = 450, lat = 37.77, lon = -122.42, major = true,
		region = "pacific", sight = "Over the Golden Gate Bridge", via = [[37.1, -122.29], [37.3, -122.4], [37.5, -122.49]],
		rewards = ["paint_golden_gate"]},
	{id = "bodega_bay", name = "Bodega Bay", state = "CA", miles = 515, lat = 38.33, lon = -123.05,
		region = "forest", sight = "Fishing boats in a foggy harbor", via = [[37.82, -122.48], [37.9, -122.6], [38.05, -122.8], [38.2, -122.95]],
		rewards = ["suit_raincoat"]},
	{id = "mendocino", name = "Mendocino", state = "CA", miles = 610, lat = 39.31, lon = -123.80,
		region = "forest", sight = "A village on the cliffs, and a lighthouse", via = [[38.5, -123.2], [38.77, -123.53], [39.0, -123.69]],
		rewards = ["paint_fog"]},
	{id = "leggett", name = "Leggett", state = "CA", miles = 665, lat = 39.87, lon = -123.71,
		region = "forest", sight = "Drive right through a redwood tree", via = [[39.45, -123.8], [39.74, -123.81]],
		rewards = ["hat_ranger"]},
	{id = "eureka", name = "Eureka", state = "CA", miles = 760, lat = 40.80, lon = -124.16, major = true,
		region = "forest", sight = "Down the Avenue of the Giants, the tallest trees on Earth", via = [[40.1, -123.79], [40.4, -123.95], [40.6, -124.15]],
		rewards = ["paint_redwood", "decal_mountain"]},
	{id = "crescent_city", name = "Crescent City", state = "CA", miles = 845, lat = 41.76, lon = -124.20,
		region = "forest", sight = "Tide pools full of starfish", via = [[41.06, -124.14], [41.3, -124.08], [41.52, -124.04]],
		rewards = ["paint_tidepool"]},
	{id = "brookings", name = "Brookings", state = "OR", miles = 870, lat = 42.05, lon = -124.28,
		region = "forest", sight = "Welcome to Oregon!", rewards = ["extra_camera"]},
	{id = "coos_bay", name = "Coos Bay", state = "OR", miles = 975, lat = 43.37, lon = -124.22,
		region = "forest", sight = "Giant sand dunes by the sea", via = [[42.4, -124.42], [42.74, -124.5], [43.1, -124.42]],
		rewards = ["paint_dune"]},
	{id = "florence", name = "Florence", state = "OR", miles = 1025, lat = 43.98, lon = -124.10,
		region = "forest", sight = "Sea lions barking in a sea cave", via = [[43.68, -124.15]],
		rewards = ["hat_fisher"]},
	{id = "newport", name = "Newport", state = "OR", miles = 1075, lat = 44.64, lon = -124.05,
		region = "forest", sight = "Whales spouting offshore", via = [[44.3, -124.11]],
		rewards = ["paint_deep"]},
	{id = "cannon_beach", name = "Cannon Beach", state = "OR", miles = 1190, lat = 45.89, lon = -123.96, major = true,
		region = "forest", sight = "Haystack Rock and its puffins", via = [[45.0, -124.0], [45.45, -123.85], [45.65, -123.94]],
		rewards = ["extra_binoculars"]},
	{id = "astoria", name = "Astoria", state = "OR", miles = 1220, lat = 46.19, lon = -123.83,
		region = "forest", sight = "Where the Columbia River meets the sea", rewards = ["paint_evergreen"]},
	{id = "olympia", name = "Olympia", state = "WA", miles = 1340, lat = 47.04, lon = -122.90,
		region = "forest", sight = "Welcome to Washington!", via = [[46.5, -123.8], [46.98, -123.82], [47.0, -123.4]],
		rewards = ["decal_star"]},
	{id = "seattle", name = "Seattle", state = "WA", miles = 1400, lat = 47.61, lon = -122.33, major = true,
		region = "forest", sight = "The end of the coast road, by the Space Needle", via = [[47.25, -122.44]],
		rewards = ["suit_flannel"]},
]

## The Great River Road: down the Mississippi from Lake Itasca, where you can
## walk across it, to Venice, Louisiana, the last town before the Gulf.
const GREAT_RIVER := [
	{id = "itasca", name = "Lake Itasca", state = "MN", miles = 0, lat = 47.24, lon = -95.21, major = true,
		region = "northwoods", sight = "Stepping stones across the Mississippi, right where it starts", rewards = []},
	{id = "bemidji", name = "Bemidji", state = "MN", miles = 30, lat = 47.47, lon = -94.88,
		region = "northwoods", sight = "Paul Bunyan and Babe the Blue Ox", rewards = ["hat_trapper"]},
	{id = "grand_rapids", name = "Grand Rapids", state = "MN", miles = 120, lat = 47.24, lon = -93.53,
		region = "northwoods", sight = "Loons calling on the lakes", rewards = ["paint_lake"]},
	{id = "brainerd", name = "Brainerd", state = "MN", miles = 200, lat = 46.36, lon = -94.20,
		region = "northwoods", sight = "Pines, lakes and a fishing pier", rewards = ["extra_rod"]},
	{id = "minneapolis", name = "Minneapolis", state = "MN", miles = 330, lat = 44.98, lon = -93.27, major = true,
		region = "northwoods", sight = "St. Anthony Falls, the only waterfall on the Mississippi", rewards = ["suit_parka"]},
	{id = "red_wing", name = "Red Wing", state = "MN", miles = 390, lat = 44.56, lon = -92.53,
		region = "plains", sight = "Bluffs over the river, and a giant boot", rewards = ["paint_bluff"]},
	{id = "la_crosse", name = "La Crosse", state = "WI", miles = 500, lat = 43.80, lon = -91.24,
		region = "plains", sight = "Barges pushing past the bluffs", rewards = ["paint_brick"]},
	{id = "dubuque", name = "Dubuque", state = "IA", miles = 620, lat = 42.50, lon = -90.66,
		region = "plains", sight = "The steepest, shortest railway in the world", rewards = ["decal_paddle"]},
	{id = "davenport", name = "Davenport", state = "IA", miles = 700, lat = 41.52, lon = -90.58,
		region = "plains", sight = "Where the river runs east to west", rewards = ["hat_boater"]},
	{id = "burlington", name = "Burlington", state = "IA", miles = 780, lat = 40.81, lon = -91.11,
		region = "plains", sight = "Snake Alley, the crookedest street anywhere", rewards = ["paint_river"]},
	{id = "hannibal", name = "Hannibal", state = "MO", miles = 880, lat = 39.71, lon = -91.36, major = true,
		region = "plains", sight = "Mark Twain's boyhood home, and Tom Sawyer's fence", rewards = ["hat_captain"]},
	{id = "river_st_louis", name = "St. Louis", state = "MO", miles = 990, lat = 38.63, lon = -90.20,
		region = "plains", sight = "Under the Gateway Arch again, by the river this time", rewards = ["paint_steamboat"]},
	{id = "cape_girardeau", name = "Cape Girardeau", state = "MO", miles = 1110, lat = 37.31, lon = -89.52,
		region = "plains", sight = "A floodwall painted with the town's history", rewards = ["paint_mural"]},
	{id = "cairo", name = "Cairo", state = "IL", miles = 1160, lat = 37.00, lon = -89.18,
		region = "delta", sight = "Where the Ohio River joins the Mississippi", rewards = ["paint_ohio"]},
	{id = "memphis", name = "Memphis", state = "TN", miles = 1330, lat = 35.15, lon = -90.05, major = true,
		region = "delta", sight = "The blues on Beale Street", rewards = ["decal_notes"]},
	{id = "clarksdale", name = "Clarksdale", state = "MS", miles = 1410, lat = 34.20, lon = -90.57,
		region = "delta", sight = "The crossroads of the blues", rewards = ["hat_fedora"]},
	{id = "greenville", name = "Greenville", state = "MS", miles = 1530, lat = 33.41, lon = -91.06,
		region = "delta", sight = "Cotton fields as far as you can see", rewards = ["paint_delta"]},
	{id = "vicksburg", name = "Vicksburg", state = "MS", miles = 1620, lat = 32.35, lon = -90.88,
		region = "delta", sight = "Riverboats below the bluffs", rewards = ["paint_magnolia"]},
	{id = "natchez", name = "Natchez", state = "MS", miles = 1700, lat = 31.56, lon = -91.40,
		region = "delta", sight = "Old mansions high above the river", rewards = ["paint_bayou"]},
	{id = "baton_rouge", name = "Baton Rouge", state = "LA", miles = 1800, lat = 30.45, lon = -91.19,
		region = "delta", sight = "The tallest state capitol in the country", rewards = ["extra_beads"]},
	{id = "new_orleans", name = "New Orleans", state = "LA", miles = 1890, lat = 29.95, lon = -90.07, major = true,
		region = "delta", sight = "Jazz and beignets in the French Quarter", rewards = ["suit_bandleader"]},
	{id = "venice", name = "Venice", state = "LA", miles = 1960, lat = 29.28, lon = -89.35,
		region = "delta", sight = "The end of the road, where the river meets the Gulf", via = [[29.6, -89.8]],
		rewards = ["decal_fleur"]},
]

## The trips, in their usual order. `bounds` are the map's edges in
## degrees [west, east, north, south]; `lon_scale` is how much narrower a
## degree of longitude is than one of latitude there; `shield` is the road
## sign on the map and `sign` the one by the road (scripts/scenery.gd); `seas` are the names to write on the water, [text, [lat, lon]].
const TRIPS := [
	{id = "route66", name = "Route 66", from = "Chicago", to = "Santa Monica", shield = "66", sign = "sign66",
		bounds = [-119.6, -86.8, 42.4, 33.4], lon_scale = 0.8, seas = [["PACIFIC\nOCEAN", [33.55, -119.45]]], stops = ROUTE_66},
	{id = "pacific", name = "Pacific Coast Highway", from = "Santa Monica", to = "Seattle", shield = "101", sign = "sign101",
		bounds = [-125.4, -116.2, 48.4, 33.6], lon_scale = 0.74, seas = [["PACIFIC\nOCEAN", [38.5, -126.4]]], stops = PACIFIC_COAST},
	{id = "river", name = "Great River Road", from = "Lake Itasca", to = "the Gulf", shield = "GRR", sign = "sign_grr",
		bounds = [-98.6, -84.6, 48.4, 28.4], lon_scale = 0.79, seas = [["Gulf of Mexico", [28.75, -90.9]]], stops = GREAT_RIVER},
]

## State names as the map has them, for each stop's state.
const STATE_NAMES := {
	IL = "ILLINOIS", MO = "MISSOURI", KS = "KANSAS", OK = "OKLAHOMA", TX = "TEXAS", NM = "NEW MEXICO",
	AZ = "ARIZONA", CA = "CALIFORNIA", OR = "OREGON", WA = "WASHINGTON", MN = "MINNESOTA", WI = "WISCONSIN",
	IA = "IOWA", TN = "TENNESSEE", MS = "MISSISSIPPI", LA = "LOUISIANA",
}



## A trip by its id (the first trip if there's no such trip).
static func find_trip(id: String) -> Dictionary:
	for trip in TRIPS:
		if trip.id == id:
			return trip
	return TRIPS[0]


## The trip after this one in the usual order (the first after the last).
static func after(id: String) -> Dictionary:
	for i in TRIPS.size():
		if TRIPS[i].id == id:
			return TRIPS[(i + 1) % TRIPS.size()]
	return TRIPS[0]


## How long a trip is.
static func trip_feet(trip: Dictionary) -> int:
	return trip.stops[-1].miles * FEET_PER_MILE


## Feet from the start of a stop's trip.
static func feet_at(stop: Dictionary) -> int:
	return stop.miles * FEET_PER_MILE


## Feet as miles, e.g. 12.4.
static func miles(feet: int) -> float:
	return float(feet) / FEET_PER_MILE


static func label(stop: Dictionary) -> String:
	return "%s, %s" % [stop.name, stop.state]


## The last stop passed (or the start) `at` feet into a trip.
static func current_stop(trip: Dictionary, at: int) -> Dictionary:
	var current: Dictionary = trip.stops[0]
	for stop in trip.stops:
		if feet_at(stop) <= at:
			current = stop
	return current


## The next stop ahead `at` feet into a trip (the end once you're there).
static func next_stop(trip: Dictionary, at: int) -> Dictionary:
	for stop in trip.stops:
		if feet_at(stop) > at:
			return stop
	return trip.stops[-1]


## The stops reached going from `from` to `to` feet into a trip, in order.
## The start isn't counted (you're there when the trip begins).
static func stops_between(trip: Dictionary, from: int, to: int) -> Array:
	return trip.stops.slice(1).filter(func(stop): return feet_at(stop) > from and feet_at(stop) <= to)


## Whether a stop is the end of its trip.
static func is_trip_end(stop: Dictionary) -> bool:
	return trip_of(stop).stops[-1].id == stop.id


## The trip a stop is on.
static func trip_of(stop: Dictionary) -> Dictionary:
	for trip in TRIPS:
		for other in trip.stops:
			if other.id == stop.id:
				return trip
	return TRIPS[0]


## How wide a trip's map is for its height: Route 66 is wide, the coast tall.
static func map_aspect(trip: Dictionary) -> float:
	return (trip.bounds[1] - trip.bounds[0]) * trip.lon_scale / (trip.bounds[2] - trip.bounds[3])


## The stop with this id, on any trip, or {}.
static func find(id: String) -> Dictionary:
	for trip in TRIPS:
		for stop in trip.stops:
			if stop.id == id:
				return stop
	return {}


## The stop whose rewards include `id`, or {} if it isn't a trip reward.
static func stop_for(id: String) -> Dictionary:
	for trip in TRIPS:
		for stop in trip.stops:
			if id in stop.rewards:
				return stop
	return {}
