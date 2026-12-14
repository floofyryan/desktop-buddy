class_name Route
## The road trips: first Route 66, from Chicago to the Santa Monica Pier, then
## the Pacific Coast Highway, from Santa Monica up the coast to Seattle.
##
## Distance is measured in feet. Every key you type moves you along by the
## stride of the best vehicle you've unlocked (Catalog.VEHICLES, `feet`): a
## 2.5 ft walking step on foot, more on a skateboard, a bike, a car and so on.
## Reaching a stop unlocks its rewards (item ids from Catalog, or engine
## upgrades "engine_1" to "engine_3"). Miles are approximate driving distances
## from the start of that trip; lat/lon place the stop on the map in the Garage.
##
## The trips follow on from each other (TRIPS, in order). After the last one,
## you start over from the first (a new lap); you keep everything you've
## unlocked. `feet` is always the whole distance travelled; `lap_feet` is how
## far into the current trip that is.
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
		rewards = ["paint_boardwalk"]},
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

## The trips, in the order you drive them. `bounds` are the map's edges in
## degrees [west, east, north, south]; `lon_scale` is how much narrower a
## degree of longitude is than one of latitude there; `shield` is the road
## sign on the map; `pacific` is where to write "Pacific Ocean" [lat, lon].
const TRIPS := [
	{id = "route66", name = "Route 66", from = "Chicago", to = "Santa Monica", shield = "66",
		bounds = [-119.6, -86.8, 42.4, 33.4], lon_scale = 0.8, pacific = [33.55, -119.45], stops = ROUTE_66},
	{id = "pacific", name = "Pacific Coast Highway", from = "Santa Monica", to = "Seattle", shield = "101",
		bounds = [-125.4, -116.2, 48.4, 33.6], lon_scale = 0.74, pacific = [38.5, -126.4], stops = PACIFIC_COAST},
]

## State names as the map has them, for each stop's state.
const STATE_NAMES := {
	IL = "ILLINOIS", MO = "MISSOURI", KS = "KANSAS", OK = "OKLAHOMA", TX = "TEXAS", NM = "NEW MEXICO",
	AZ = "ARIZONA", CA = "CALIFORNIA", OR = "OREGON", WA = "WASHINGTON",
}



## How long a trip is.
static func trip_feet(trip: Dictionary) -> int:
	return trip.stops[-1].miles * FEET_PER_MILE


## One time through every trip.
static func cycle_feet() -> int:
	var total := 0
	for trip in TRIPS:
		total += trip_feet(trip)
	return total


## Which trip (index into TRIPS) `feet` is on.
static func trip_index(feet: int) -> int:
	var at := feet % cycle_feet()
	for i in TRIPS.size():
		if at < trip_feet(TRIPS[i]):
			return i
		at -= trip_feet(TRIPS[i])
	return TRIPS.size() - 1


static func trip(feet: int) -> Dictionary:
	return TRIPS[trip_index(feet)]


## The stops of the trip `feet` is on.
static func stops(feet: int) -> Array:
	return trip(feet).stops


## The trip's length in miles.
static func total_miles(feet: int) -> int:
	return trip(feet).stops[-1].miles


## How many trips have been driven to the end.
static func trips_completed(feet: int) -> int:
	return feet / cycle_feet() * TRIPS.size() + trip_index(feet)


## Feet from the start of a stop's trip.
static func feet_at(stop: Dictionary) -> int:
	return stop.miles * FEET_PER_MILE


## Feet as miles, e.g. 12.4.
static func miles(feet: int) -> float:
	return float(feet) / FEET_PER_MILE


static func label(stop: Dictionary) -> String:
	return "%s, %s" % [stop.name, stop.state]


## How far into the current trip `feet` is.
static func lap_feet(feet: int) -> int:
	var at := feet % cycle_feet()
	for i in trip_index(feet):
		at -= trip_feet(TRIPS[i])
	return at


## Which time round all the trips this is, from 1.
static func lap(feet: int) -> int:
	return feet / cycle_feet() + 1


## The last stop passed (or the start) on the current trip.
static func current_stop(feet: int) -> Dictionary:
	var at := lap_feet(feet)
	var list := stops(feet)
	var current: Dictionary = list[0]
	for stop in list:
		if feet_at(stop) <= at:
			current = stop
	return current


## The next stop ahead on the current trip.
static func next_stop(feet: int) -> Dictionary:
	var at := lap_feet(feet)
	var list := stops(feet)
	for stop in list:
		if feet_at(stop) > at:
			return stop
	return list[-1]


## Whether a stop is the end of its trip.
static func is_trip_end(stop: Dictionary) -> bool:
	for t in TRIPS:
		if t.stops[-1].id == stop.id:
			return true
	return false


## The trip after the one `feet` is on (the first again after the last).
static func next_trip(feet: int) -> Dictionary:
	return TRIPS[(trip_index(feet) + 1) % TRIPS.size()]


## The trip a stop is on.
static func trip_of(stop: Dictionary) -> Dictionary:
	for t in TRIPS:
		if stop in t.stops:
			return t
	return TRIPS[0]


## How wide a trip's map is for its height: Route 66 is wide, the coast tall.
static func map_aspect(trip: Dictionary) -> float:
	return (trip.bounds[1] - trip.bounds[0]) * trip.lon_scale / (trip.bounds[2] - trip.bounds[3])


## The stop with this id, on any trip, or {}.
static func find(id: String) -> Dictionary:
	for t in TRIPS:
		for stop in t.stops:
			if stop.id == id:
				return stop
	return {}


## The stop whose rewards include `id`, or {} if it isn't a trip reward.
static func stop_for(id: String) -> Dictionary:
	for t in TRIPS:
		for stop in t.stops:
			if id in stop.rewards:
				return stop
	return {}


## Every stop on every trip with how far into a lap it is: [{stop, at, trip}].
## Each trip's start is left out (it's where the trip before ended).
static func _cycle_stops() -> Array:
	var list := []
	var offset := 0
	for i in TRIPS.size():
		for stop in TRIPS[i].stops.slice(1):
			list.append({stop = stop, at = offset + feet_at(stop), trip = i})
		offset += trip_feet(TRIPS[i])
	return list


## Stops reached by going from `from` feet to `to` feet, in order, as
## [{stop, lap, point}]. A trip's start isn't counted: arriving at the end of
## one trip starts the next there.
static func stops_between(from: int, to: int) -> Array:
	var total := cycle_feet()
	var passed := []
	for entry in _cycle_stops():
		var at: int = entry.at
		# The first time this stop comes up after `from`.
		var point := (floori(float(from - at) / total) + 1) * total + at
		while point <= to:
			passed.append({stop = entry.stop, lap = point / total + (0 if at == total else 1), point = point})
			point += total
	passed.sort_custom(func(a, b): return a.point < b.point)
	return passed


## Whether `feet` has gone past `stop` at some point (this lap or before).
static func passed(feet: int, stop: Dictionary) -> bool:
	if feet >= cycle_feet():
		return true
	var offset := 0
	for t in TRIPS:
		if stop in t.stops:
			return offset + feet_at(stop) <= feet
		offset += trip_feet(t)
	return false
