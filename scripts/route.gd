class_name Route
## The road trips: first Route 66, from Chicago to the Santa Monica Pier, then
## the Pacific Coast Highway, from Santa Monica up the coast to Seattle, then
## the Great River Road down the Mississippi, from its source to the Gulf, and
## then I-90 from Boston all the way back across to Seattle, and then down
## the Blue Ridge Parkway and the Natchez Trace from Virginia to Natchez, and
## then along the Gulf Coast from New Orleans to Key West.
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
		region = "northwoods", sight = "Loons calling on the lakes", via = [[47.46, -94.51], [47.43, -94.09], [47.31, -93.79]], rewards = ["paint_lake"]},
	{id = "brainerd", name = "Brainerd", state = "MN", miles = 200, lat = 46.36, lon = -94.20,
		region = "northwoods", sight = "Pines, lakes and a fishing pier", via = [[47.01, -93.29], [46.74, -93.44], [46.55, -93.72], [46.57, -94.04]], rewards = ["extra_rod"]},
	{id = "minneapolis", name = "Minneapolis", state = "MN", miles = 330, lat = 44.98, lon = -93.27, major = true,
		region = "northwoods", sight = "St. Anthony Falls, the only waterfall on the Mississippi", via = [[46.09, -94.35], [45.68, -94.2], [45.4, -94.01], [45.3, -93.6], [45.15, -93.32]], rewards = ["suit_parka"]},
	{id = "red_wing", name = "Red Wing", state = "MN", miles = 390, lat = 44.56, lon = -92.53,
		region = "plains", sight = "Bluffs over the river, and a giant boot", via = [[44.8, -93.01]], rewards = ["paint_bluff"]},
	{id = "la_crosse", name = "La Crosse", state = "WI", miles = 500, lat = 43.80, lon = -91.24,
		region = "plains", sight = "Barges pushing past the bluffs", via = [[44.44, -92.1], [44.16, -91.82], [44.03, -91.47]], rewards = ["paint_brick"]},
	{id = "dubuque", name = "Dubuque", state = "IA", miles = 620, lat = 42.50, lon = -90.66,
		region = "plains", sight = "The steepest, shortest railway in the world", via = [[43.46, -91.25], [43.16, -91.17], [42.87, -91.09], [42.66, -90.7]], rewards = ["decal_paddle"]},
	{id = "davenport", name = "Davenport", state = "IA", miles = 700, lat = 41.52, lon = -90.58,
		region = "plains", sight = "Where the river runs east to west", via = [[42.25, -90.4], [42.03, -90.14], [41.75, -90.31]], rewards = ["hat_boater"]},
	{id = "burlington", name = "Burlington", state = "IA", miles = 780, lat = 40.81, lon = -91.11,
		region = "plains", sight = "Snake Alley, the crookedest street anywhere", via = [[41.43, -90.99], [41.12, -90.97]], rewards = ["paint_river"]},
	{id = "hannibal", name = "Hannibal", state = "MO", miles = 880, lat = 39.71, lon = -91.36, major = true,
		region = "plains", sight = "Mark Twain's boyhood home, and Tom Sawyer's fence", via = [[40.58, -91.4], [40.26, -91.51], [39.94, -91.44]], rewards = ["steamer", "hat_captain"]},
	{id = "river_st_louis", name = "St. Louis", state = "MO", miles = 990, lat = 38.63, lon = -90.20,
		region = "plains", sight = "Under the Gateway Arch again, by the river this time", via = [[39.53, -91.1], [39.28, -90.77], [38.89, -90.63], [38.88, -90.18]], rewards = ["paint_steamboat"]},
	{id = "cape_girardeau", name = "Cape Girardeau", state = "MO", miles = 1110, lat = 37.31, lon = -89.52,
		region = "plains", sight = "A floodwall painted with the town's history", via = [[38.34, -90.38], [38.02, -90.11], [37.88, -89.83], [37.68, -89.52]], rewards = ["paint_mural"]},
	{id = "cairo", name = "Cairo", state = "IL", miles = 1160, lat = 37.00, lon = -89.18,
		region = "delta", sight = "Where the Ohio River joins the Mississippi", rewards = ["paint_ohio"]},
	{id = "memphis", name = "Memphis", state = "TN", miles = 1330, lat = 35.15, lon = -90.05, major = true,
		region = "delta", sight = "The blues on Beale Street", via = [[36.58, -89.23], [36.46, -89.51], [36.14, -89.61], [35.88, -89.78], [35.6, -89.95], [35.3, -90.12]], rewards = ["decal_notes"]},
	{id = "clarksdale", name = "Clarksdale", state = "MS", miles = 1410, lat = 34.20, lon = -90.57,
		region = "delta", sight = "The crossroads of the blues", via = [[34.92, -90.27], [34.74, -90.55], [34.42, -90.59]], rewards = ["hat_fedora"]},
	{id = "greenville", name = "Greenville", state = "MS", miles = 1530, lat = 33.41, lon = -91.06,
		region = "delta", sight = "Cotton fields as far as you can see", via = [[34.16, -90.96], [33.88, -91.07], [33.59, -91.16]], rewards = ["paint_delta"]},
	{id = "vicksburg", name = "Vicksburg", state = "MS", miles = 1620, lat = 32.35, lon = -90.88,
		region = "delta", sight = "Riverboats below the bluffs", via = [[33.12, -91.16], [32.77, -91.16], [32.47, -91.11]], rewards = ["paint_magnolia"]},
	{id = "natchez", name = "Natchez", state = "MS", miles = 1700, lat = 31.56, lon = -91.40,
		region = "delta", sight = "Old mansions high above the river", via = [[32.14, -91.1], [31.84, -91.35]], rewards = ["paint_bayou"]},
	{id = "baton_rouge", name = "Baton Rouge", state = "LA", miles = 1800, lat = 30.45, lon = -91.19,
		region = "delta", sight = "The tallest state capitol in the country", via = [[31.27, -91.65], [30.95, -91.65], [30.75, -91.37]], rewards = ["extra_beads"]},
	{id = "new_orleans", name = "New Orleans", state = "LA", miles = 1890, lat = 29.95, lon = -90.07, major = true,
		region = "delta", sight = "Jazz and beignets in the French Quarter", via = [[30.18, -91.01], [30.02, -90.74], [30.0, -90.41]], rewards = ["suit_bandleader"]},
	{id = "venice", name = "Venice", state = "LA", miles = 1960, lat = 29.28, lon = -89.35,
		region = "delta", sight = "The end of the road, where the river meets the Gulf", via = [[29.66, -89.96], [29.49, -89.69]],
		rewards = ["decal_fleur"]},
]

## Interstate 90, coast to coast: from Boston Harbor through upstate New
## York, along Lake Erie, through Chicago, across the prairie and the
## Badlands, over the Rockies and the Cascades to Seattle.
const COAST_TO_COAST := [
	{id = "boston", name = "Boston", state = "MA", miles = 0, lat = 42.36, lon = -71.06, major = true,
		region = "newengland", sight = "Where I-90 begins, by Boston Harbor", rewards = []},
	{id = "worcester", name = "Worcester", state = "MA", miles = 47, lat = 42.26, lon = -71.80,
		region = "newengland", sight = "Old diners built like railway cars", via = [[42.26, -71.56]], rewards = ["hat_tricorn", "decal_lobster"]},
	{id = "lee", name = "Lee", state = "MA", miles = 125, lat = 42.30, lon = -73.25,
		region = "newengland", sight = "The Berkshires in their autumn colours", via = [[42.18, -72.21], [42.15, -72.64]], rewards = ["decal_leaf"]},
	{id = "albany", name = "Albany", state = "NY", miles = 170, lat = 42.65, lon = -73.76,
		region = "newengland", sight = "Over the Hudson River", via = [[42.48, -73.67]], rewards = ["paint_maple"]},
	{id = "syracuse", name = "Syracuse", state = "NY", miles = 315, lat = 43.05, lon = -76.15,
		region = "plains", sight = "Along the old Erie Canal, the snowiest city around", via = [[42.93, -74.22], [42.99, -74.67], [43.07, -75.11]], rewards = ["hat_earmuffs"]},
	{id = "rochester_ny", name = "Rochester", state = "NY", miles = 400, lat = 43.16, lon = -77.61,
		region = "plains", sight = "Waterfalls right in the middle of town", via = [[43.04, -76.63], [42.97, -77.34]], rewards = ["paint_lakeeffect"]},
	{id = "buffalo", name = "Buffalo", state = "NY", miles = 460, lat = 42.89, lon = -78.88, major = true,
		region = "plains", sight = "Niagara Falls, just down the river", rewards = ["paint_mist"]},
	{id = "erie", name = "Erie", state = "PA", miles = 555, lat = 42.13, lon = -80.09,
		region = "plains", sight = "Sandy beaches on Lake Erie", via = [[42.54, -79.12], [42.25, -79.72]], rewards = ["suit_peacoat"]},
	{id = "cleveland", name = "Cleveland", state = "OH", miles = 650, lat = 41.50, lon = -81.69,
		region = "plains", sight = "Rock and roll on the lakeshore", via = [[41.92, -80.57], [41.77, -81.04]], rewards = ["paint_rustbelt"]},
	{id = "toledo", name = "Toledo", state = "OH", miles = 765, lat = 41.65, lon = -83.54,
		region = "plains", sight = "The Glass City", via = [[41.4, -82.0], [41.33, -82.6], [41.38, -83.12]], rewards = ["paint_glass"]},
	{id = "south_bend", name = "South Bend", state = "IN", miles = 905, lat = 41.68, lon = -86.25,
		region = "plains", sight = "A golden dome over the cornfields", via = [[41.66, -84.2], [41.7, -84.8], [41.7, -85.4], [41.69, -85.97]], rewards = ["paint_golddome"]},
	{id = "i90_chicago", name = "Chicago", state = "IL", miles = 1010, lat = 41.88, lon = -87.63,
		region = "plains", sight = "Back through Chicago, going the other way", via = [[41.63, -86.8], [41.59, -87.33], [41.68, -87.53]], rewards = ["paint_windycity"]},
	{id = "madison", name = "Madison", state = "WI", miles = 1160, lat = 43.07, lon = -89.40,
		region = "plains", sight = "A capitol between two lakes", via = [[42.06, -88.04], [42.22, -88.75], [42.5, -88.99], [42.84, -89.03]], rewards = ["paint_cheddar"]},
	{id = "wisconsin_dells", name = "Wisconsin Dells", state = "WI", miles = 1210, lat = 43.63, lon = -89.77,
		region = "plains", sight = "Sandstone cliffs, and waterparks everywhere", via = [[43.46, -89.49]], rewards = ["hat_propeller"]},
	{id = "fairmont", name = "Fairmont", state = "MN", miles = 1480, lat = 43.65, lon = -94.46,
		region = "plains", sight = "A chain of lakes in the cornfields", via = [[43.87, -90.13], [43.94, -90.76], [43.85, -91.3], [43.93, -91.87], [43.95, -92.36], [43.68, -92.75], [43.68, -93.32], [43.66, -93.94]], rewards = ["paint_prairie"]},
	{id = "sioux_falls", name = "Sioux Falls", state = "SD", miles = 1630, lat = 43.55, lon = -96.73,
		region = "prairie", sight = "Pink granite falls on the Big Sioux River", via = [[43.64, -95.0], [43.64, -95.58], [43.64, -96.22]], rewards = ["decal_bison"]},
	{id = "mitchell", name = "Mitchell", state = "SD", miles = 1700, lat = 43.71, lon = -98.03, major = true,
		region = "prairie", sight = "A palace covered in murals made of corn", via = [[43.67, -97.29], [43.66, -97.79]], rewards = ["paint_corn"]},
	{id = "wall", name = "Wall", state = "SD", miles = 1945, lat = 43.99, lon = -102.24,
		region = "badlands", sight = "The Badlands, striped pink and gold", via = [[43.71, -98.67], [43.75, -99.25], [43.89, -99.86], [43.91, -100.3], [43.91, -101.06], [43.84, -101.53]], rewards = ["paint_badlands"]},
	{id = "rapid_city", name = "Rapid City", state = "SD", miles = 1975, lat = 44.08, lon = -103.23, major = true,
		region = "badlands", sight = "Mount Rushmore in the Black Hills", rewards = ["paint_granite"]},
	{id = "sheridan", name = "Sheridan", state = "WY", miles = 2165, lat = 44.80, lon = -106.96,
		region = "prairie", sight = "Cowboys under the Bighorn Mountains", via = [[44.41, -103.52], [44.54, -103.98], [44.38, -104.43], [44.27, -104.94], [44.29, -105.47], [44.18, -105.9], [44.22, -106.35], [44.49, -106.81]], rewards = ["suit_denim"]},
	{id = "billings", name = "Billings", state = "MT", miles = 2295, lat = 45.78, lon = -108.50,
		region = "prairie", sight = "Sandstone rimrocks over the Yellowstone River", via = [[45.04, -107.34], [45.37, -107.36], [45.74, -107.58], [45.79, -108.23]], rewards = ["extra_canteen"]},
	{id = "bozeman", name = "Bozeman", state = "MT", miles = 2435, lat = 45.68, lon = -111.04,
		region = "rockies", sight = "Dinosaur bones and mountain meadows", via = [[45.6, -109.11], [45.73, -109.72], [45.74, -110.24], [45.67, -110.82]], rewards = ["snowmobile", "paint_bigsky"]},
	{id = "butte", name = "Butte", state = "MT", miles = 2520, lat = 46.00, lon = -112.53,
		region = "rockies", sight = "The Richest Hill on Earth, an old copper town", via = [[45.92, -111.58], [45.88, -112.1]], rewards = ["hat_miner", "paint_copper"]},
	{id = "missoula", name = "Missoula", state = "MT", miles = 2640, lat = 46.87, lon = -113.99, major = true,
		region = "rockies", sight = "Big Sky country, where five valleys meet", via = [[46.4, -112.73], [46.67, -113.15]], rewards = ["extra_lantern"]},
	{id = "coeur_dalene", name = "Coeur d'Alene", state = "ID", miles = 2805, lat = 47.68, lon = -116.78,
		region = "rockies", sight = "A lake ringed with pines", via = [[47.04, -114.37], [47.13, -114.79], [47.3, -115.2], [47.45, -115.67], [47.55, -116.11], [47.62, -116.53]], rewards = ["paint_huckleberry"]},
	{id = "spokane", name = "Spokane", state = "WA", miles = 2835, lat = 47.66, lon = -117.43,
		region = "prairie", sight = "Waterfalls in the middle of the city", via = [[47.65, -117.2]], rewards = ["paint_wheat"]},
	{id = "snoqualmie", name = "Snoqualmie Pass", state = "WA", miles = 3065, lat = 47.42, lon = -121.41,
		region = "forest", sight = "Over the Cascades in the snow", via = [[47.41, -117.84], [47.21, -118.23], [47.08, -118.94], [47.11, -119.68], [46.98, -120.39], [47.15, -120.83], [47.27, -121.27]], rewards = ["paint_cascade"]},
	{id = "i90_seattle", name = "Seattle", state = "WA", miles = 3115, lat = 47.60, lon = -122.33,
		region = "forest", sight = "The end of I-90, coast to coast", via = [[47.53, -121.84]], rewards = ["decal_compass"]},
]

## Down the Blue Ridge: Skyline Drive and the Blue Ridge Parkway along the
## mountain tops to the Smokies, then west to Nashville and down the Natchez
## Trace Parkway to the Mississippi.
const BLUE_RIDGE := [
	{id = "front_royal", name = "Front Royal", state = "VA", miles = 0, lat = 38.92, lon = -78.19, major = true,
		region = "blueridge", sight = "Mile 0 of Skyline Drive", rewards = []},
	{id = "luray", name = "Luray", state = "VA", miles = 32, lat = 38.67, lon = -78.46,
		region = "blueridge", sight = "Stalactites in Luray Caverns", via = [[38.80, -78.27]], rewards = ["paint_cavern"]},
	{id = "big_meadows", name = "Big Meadows", state = "VA", miles = 52, lat = 38.52, lon = -78.44,
		region = "blueridge", sight = "Deer grazing in the meadow at dusk", rewards = ["suit_fleece", "paint_meadow"]},
	{id = "waynesboro", name = "Waynesboro", state = "VA", miles = 105, lat = 38.07, lon = -78.89,
		region = "blueridge", sight = "Onto the Blue Ridge Parkway at milepost 0", via = [[38.30, -78.67]], rewards = ["paint_blueridge"]},
	{id = "peaks_of_otter", name = "Peaks of Otter", state = "VA", miles = 190, lat = 37.44, lon = -79.61,
		region = "blueridge", sight = "A lodge by the lake under Sharp Top", via = [[37.85, -79.10], [37.60, -79.40]], rewards = ["hat_strawhat"]},
	{id = "roanoke", name = "Roanoke", state = "VA", miles = 225, lat = 37.27, lon = -79.94,
		region = "blueridge", sight = "A giant neon star on Mill Mountain", rewards = ["hat_newsboy"]},
	{id = "mabry_mill", name = "Mabry Mill", state = "VA", miles = 280, lat = 36.75, lon = -80.40, major = true,
		region = "blueridge", sight = "A water wheel turning at the old mill", via = [[37.02, -80.17]], rewards = ["paint_mill"]},
	{id = "blowing_rock", name = "Blowing Rock", state = "NC", miles = 400, lat = 36.13, lon = -81.68,
		region = "blueridge", sight = "The wind blows the snow back up the cliff", via = [[36.55, -80.90], [36.40, -81.20]], rewards = ["extra_banjo"]},
	{id = "grandfather", name = "Grandfather Mountain", state = "NC", miles = 410, lat = 36.10, lon = -81.81,
		region = "blueridge", sight = "The Linn Cove Viaduct hugs the mountain", rewards = ["paint_laurel"]},
	{id = "linville", name = "Linville Falls", state = "NC", miles = 430, lat = 35.95, lon = -81.93,
		region = "blueridge", sight = "A waterfall down a deep gorge", rewards = []},
	{id = "mount_mitchell", name = "Mount Mitchell", state = "NC", miles = 465, lat = 35.76, lon = -82.27,
		region = "blueridge", sight = "The highest peak east of the Mississippi", rewards = []},
	{id = "asheville", name = "Asheville", state = "NC", miles = 490, lat = 35.60, lon = -82.55, major = true,
		region = "blueridge", sight = "A grand old estate and street musicians", via = [[35.70, -82.40]], rewards = ["balloon", "paint_smoky"]},
	{id = "pisgah", name = "Mount Pisgah", state = "NC", miles = 515, lat = 35.40, lon = -82.75,
		region = "blueridge", sight = "Looking Glass Rock shines in the rain", rewards = ["paint_moonshine"]},
	{id = "cherokee", name = "Cherokee", state = "NC", miles = 575, lat = 35.48, lon = -83.31,
		region = "blueridge", sight = "The end of the Parkway, at milepost 469", via = [[35.30, -82.95], [35.42, -83.15]], rewards = ["paint_moss"]},
	{id = "gatlinburg", name = "Gatlinburg", state = "TN", miles = 610, lat = 35.71, lon = -83.51,
		region = "blueridge", sight = "Over the Great Smoky Mountains at Newfound Gap", via = [[35.61, -83.42]], rewards = ["decal_firefly"]},
	{id = "knoxville", name = "Knoxville", state = "TN", miles = 650, lat = 35.96, lon = -83.92,
		region = "trace", sight = "A gold-glass ball from the World's Fair", rewards = ["extra_stick"]},
	{id = "trace_nashville", name = "Nashville", state = "TN", miles = 830, lat = 36.16, lon = -86.78, major = true,
		region = "trace", sight = "Neon honky-tonks on Broadway", via = [[36.05, -84.80], [36.10, -85.60]], rewards = ["suit_rhinestone", "decal_guitar"]},
	{id = "franklin", name = "Franklin", state = "TN", miles = 850, lat = 35.93, lon = -86.87,
		region = "trace", sight = "The northern end of the Natchez Trace", rewards = ["paint_honkytonk"]},
	{id = "meriwether_lewis", name = "Meriwether Lewis", state = "TN", miles = 905, lat = 35.52, lon = -87.46,
		region = "trace", sight = "A quiet grave on the old Trace", via = [[35.78, -87.15]], rewards = ["hat_coonskin"]},
	{id = "tupelo", name = "Tupelo", state = "MS", miles = 1060, lat = 34.26, lon = -88.70,
		region = "trace", sight = "A little two-room birthplace of a king", via = [[35.10, -87.95], [34.70, -88.25]], rewards = ["paint_antebellum"]},
	{id = "french_camp", name = "French Camp", state = "MS", miles = 1160, lat = 33.29, lon = -89.39,
		region = "trace", sight = "Sorghum molasses at an old stand", via = [[33.80, -89.00]], rewards = []},
	{id = "trace_jackson", name = "Jackson", state = "MS", miles = 1240, lat = 32.30, lon = -90.18,
		region = "trace", sight = "Cypress swamp boardwalk by the Trace", via = [[32.75, -89.85]], rewards = []},
	{id = "port_gibson", name = "Port Gibson", state = "MS", miles = 1290, lat = 31.96, lon = -90.98,
		region = "trace", sight = "Walking down the Sunken Trace, worn deep by feet", via = [[32.15, -90.55]], rewards = []},
	{id = "trace_natchez", name = "Natchez", state = "MS", miles = 1330, lat = 31.56, lon = -91.40, major = true,
		region = "trace", sight = "The end of the Trace, high on the bluffs", rewards = ["decal_dogwood"]},
]

## Along the Gulf: from New Orleans by the beaches of Mississippi, Alabama and
## the Florida Panhandle, down the Gulf coast of Florida, across the
## Everglades to Miami, and out over the sea on the Overseas Highway to Key West.
const GULF_COAST := [
	{id = "gulf_nola", name = "New Orleans", state = "LA", miles = 0, lat = 29.95, lon = -90.07, major = true,
		region = "gulf", sight = "A green streetcar under the oaks of St. Charles Avenue", rewards = []},
	{id = "bay_st_louis", name = "Bay St. Louis", state = "MS", miles = 55, lat = 30.31, lon = -89.33,
		region = "gulf", sight = "Across the bayous to the Mississippi coast", via = [[30.17, -89.75]], rewards = ["paint_gulf"]},
	{id = "biloxi", name = "Biloxi", state = "MS", miles = 85, lat = 30.40, lon = -88.89,
		region = "gulf", sight = "Shrimp boats and a lighthouse in the middle of the highway", rewards = ["decal_flamingo"]},
	{id = "mobile", name = "Mobile", state = "AL", miles = 145, lat = 30.69, lon = -88.04,
		region = "gulf", sight = "Where Mardi Gras began, under the live oaks", rewards = ["hat_panama"]},
	{id = "gulf_shores", name = "Gulf Shores", state = "AL", miles = 195, lat = 30.25, lon = -87.70,
		region = "gulf", sight = "Sugar-white sand and dunes", via = [[30.55, -87.85]], rewards = ["paint_whitesand"]},
	{id = "pensacola", name = "Pensacola", state = "FL", miles = 235, lat = 30.42, lon = -87.22, major = true,
		region = "gulf", sight = "Blue jets flying over the beach", rewards = ["suit_lifeguard"]},
	{id = "destin", name = "Destin", state = "FL", miles = 285, lat = 30.39, lon = -86.50,
		region = "gulf", sight = "Emerald water off the Panhandle", rewards = ["paint_emerald"]},
	{id = "panama_city", name = "Panama City Beach", state = "FL", miles = 335, lat = 30.18, lon = -85.80,
		region = "gulf", sight = "A long beach and a pier at sunset", rewards = ["decal_sunset"]},
	{id = "apalachicola", name = "Apalachicola", state = "FL", miles = 400, lat = 29.73, lon = -84.98,
		region = "gulf", sight = "Oysters fresh from the bay", via = [[29.95, -85.40]], rewards = ["extra_floatie"]},
	{id = "cedar_key", name = "Cedar Key", state = "FL", miles = 560, lat = 29.14, lon = -83.04,
		region = "everglades", sight = "Old fishing village on stilts over the water", via = [[30.10, -84.20], [29.75, -83.55]], rewards = ["paint_mangrove"]},
	{id = "tampa", name = "Tampa", state = "FL", miles = 680, lat = 27.95, lon = -82.46,
		region = "gulf", sight = "Cuban sandwiches in Ybor City", via = [[28.55, -82.60]], rewards = ["suit_guayabera"]},
	{id = "sarasota", name = "Sarasota", state = "FL", miles = 740, lat = 27.34, lon = -82.53,
		region = "gulf", sight = "Over the Sunshine Skyway, high above the bay", via = [[27.62, -82.65]], rewards = ["paint_coral"]},
	{id = "fort_myers", name = "Fort Myers", state = "FL", miles = 815, lat = 26.64, lon = -81.87,
		region = "gulf", sight = "Shells piled up on Sanibel's beaches", rewards = ["hat_parrot"]},
	{id = "naples", name = "Naples", state = "FL", miles = 850, lat = 26.14, lon = -81.79,
		region = "gulf", sight = "Gulf sunsets from the pier", rewards = ["paint_mango"]},
	{id = "everglades", name = "Everglades City", state = "FL", miles = 885, lat = 25.86, lon = -81.39, major = true,
		region = "everglades", sight = "Airboats skimming over the river of grass", rewards = ["airboat"]},
	{id = "miami", name = "Miami", state = "FL", miles = 970, lat = 25.76, lon = -80.19, major = true,
		region = "gulf", sight = "Pastel hotels and neon on Ocean Drive", via = [[25.76, -80.90]], rewards = ["paint_artdeco", "decal_palm"]},
	{id = "homestead", name = "Homestead", state = "FL", miles = 1005, lat = 25.47, lon = -80.48,
		region = "everglades", sight = "Fruit stands and the last stop before the Keys", rewards = ["paint_keylime"]},
	{id = "key_largo", name = "Key Largo", state = "FL", miles = 1035, lat = 25.09, lon = -80.44,
		region = "keys", sight = "Snorkelling over a coral reef", via = [[25.40, -80.43], [25.30, -80.27], [25.17, -80.36]], rewards = ["extra_snorkel"]},
	{id = "islamorada", name = "Islamorada", state = "FL", miles = 1055, lat = 24.92, lon = -80.63,
		region = "keys", sight = "Tarpon jumping at the dock", via = [[25.02, -80.53]], rewards = []},
	{id = "marathon", name = "Marathon", state = "FL", miles = 1090, lat = 24.71, lon = -81.09,
		region = "keys", sight = "The Seven Mile Bridge, out over the open sea", via = [[24.87, -80.72], [24.80, -80.86], [24.75, -80.98]], rewards = ["paint_sevenmile"]},
	{id = "bahia_honda", name = "Bahia Honda", state = "FL", miles = 1105, lat = 24.66, lon = -81.27,
		region = "keys", sight = "An old railroad bridge with a gap in the middle", via = [[24.70, -81.14]], rewards = []},
	{id = "key_west", name = "Key West", state = "FL", miles = 1145, lat = 24.56, lon = -81.78, major = true,
		region = "keys", sight = "The southernmost point: 90 miles to Cuba", via = [[24.67, -81.36], [24.645, -81.50], [24.62, -81.58], [24.57, -81.70]], rewards = ["paint_gator"]},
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
	{id = "i90", name = "Interstate 90", from = "Boston", to = "Seattle", shield = "90", sign = "sign90",
		bounds = [-125.8, -68.6, 51.5, 38.0], lon_scale = 0.72,
		seas = [["ATLANTIC\nOCEAN", [41.0, -69.4]], ["PACIFIC\nOCEAN", [46.4, -125.2]]], stops = COAST_TO_COAST},
	{id = "blueridge", name = "Blue Ridge and Natchez Trace", from = "Front Royal", to = "Natchez", shield = "BRP", sign = "sign_brp",
		bounds = [-92.2, -76.2, 39.6, 29.6], lon_scale = 0.82,
		seas = [["ATLANTIC\nOCEAN", [34.4, -76.9]], ["Gulf of Mexico", [29.9, -87.6]]], stops = BLUE_RIDGE},
	{id = "gulf", name = "Gulf Coast and the Keys", from = "New Orleans", to = "Key West", shield = "1", sign = "sign_mm",
		bounds = [-91.0, -79.2, 31.4, 24.0], lon_scale = 0.88,
		seas = [["Gulf of Mexico", [27.4, -85.6]], ["ATLANTIC\nOCEAN", [28.2, -79.6]], ["Straits of Florida", [24.2, -80.6]]],
		stops = GULF_COAST},
]

## State names as the map has them, for each stop's state.
const STATE_NAMES := {
	IL = "ILLINOIS", MO = "MISSOURI", KS = "KANSAS", OK = "OKLAHOMA", TX = "TEXAS", NM = "NEW MEXICO",
	AZ = "ARIZONA", CA = "CALIFORNIA", OR = "OREGON", WA = "WASHINGTON", MN = "MINNESOTA", WI = "WISCONSIN",
	IA = "IOWA", TN = "TENNESSEE", MS = "MISSISSIPPI", LA = "LOUISIANA", MA = "MASSACHUSETTS", NY = "NEW YORK",
	PA = "PENNSYLVANIA", OH = "OHIO", IN = "INDIANA", SD = "SOUTH DAKOTA", WY = "WYOMING", MT = "MONTANA", ID = "IDAHO",
	VA = "VIRGINIA", NC = "NORTH CAROLINA", AL = "ALABAMA", FL = "FLORIDA",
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
