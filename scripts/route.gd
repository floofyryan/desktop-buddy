class_name Route
## The road trips: first Route 66, from Chicago to the Santa Monica Pier, then
## the Pacific Coast Highway, from Santa Monica up the coast to Seattle, then
## the Great River Road down the Mississippi, from its source to the Gulf, and
## then I-90 from Boston all the way back across to Seattle, and then down
## the Blue Ridge Parkway and the Natchez Trace from Virginia to Natchez, and
## then along the Gulf Coast from New Orleans to Key West, and then through
## canyon country from Las Vegas round to the Grand Canyon and Hoover Dam, and
## then up the New England coast from Philadelphia and New York City to Acadia in Maine,
## through the Colorado Rockies, past the Cascade volcanoes from Seattle to Crater Lake,
## from San Antonio through the Texas Hill Country to Big Bend, along the
## Great Lakes from the Sleeping Bear Dunes to Duluth, west on the old
## wagon road of the Pioneer Trail from Independence to Oregon City, and
## through Big Sky Country from Jackson Hole and Yellowstone to Glacier.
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
	{id = "chicago", name = "Chicago", state = "IL", miles = 0, lat = 41.879, lon = -87.629, major = true,
		region = "plains", sight = "Where Route 66 begins, on Adams Street", rewards = []},
	{id = "cicero", name = "Cicero", state = "IL", miles = 7, lat = 41.844, lon = -87.746,
		region = "plains", sight = "Out of the city on Ogden Avenue", roads = [["Historic 66", 0.5]],
		rewards = ["skateboard"]},
	{id = "willowbrook", name = "Willowbrook", state = "IL", miles = 19, lat = 41.754, lon = -87.921,
		region = "plains", sight = "Fried chicken at Dell Rhea's Chicken Basket", roads = [["Historic 66", 0.5]],
		rewards = ["bike"]},
	{id = "joliet", name = "Joliet", state = "IL", miles = 39, lat = 41.53, lon = -88.08,
		region = "plains", sight = "Time to get some wheels", via = [[41.699, -88.04], [41.656, -88.08]], roads = [["Historic 66", 0.5]],
		rewards = ["car"]},
	{id = "pontiac", name = "Pontiac", state = "IL", miles = 96, lat = 40.881, lon = -88.644,
		region = "plains", sight = "Murals and a Route 66 museum", via = [[41.427, -88.079], [41.371, -88.132], [41.312, -88.133], [41.096, -88.439]], roads = [["Historic 66", 0.5]],
		rewards = ["hat_cap", "pet_dog"]},
	{id = "springfield_il", name = "Springfield", state = "IL", miles = 193, lat = 39.8, lon = -89.644,
		region = "plains", sight = "Abraham Lincoln's hometown", via = [[40.651, -88.78], [40.514, -88.995], [40.46, -88.993], [40.45, -89.024], [40.152, -89.357],
			[40.147, -89.387], [39.886, -89.611]], roads = [["Historic 66", 0.19], ["Historic 66", 0.62], ["Historic 66", 0.94]],
		rewards = ["hat_tophat", "paint_blue"]},
	{id = "st_louis", name = "St. Louis", state = "MO", miles = 295, lat = 38.63, lon = -90.2, major = true,
		region = "plains", sight = "Crossing the mighty Mississippi", via = [[39.234, -89.639], [39.14, -89.671], [38.979, -89.801], [38.935, -89.801], [38.904, -89.829],
			[38.76, -90.012], [38.764, -90.124], [38.711, -90.168], [38.668, -90.175], [38.662, -90.198]], roads = [["Historic 66", 0.44]],
		rewards = ["boat"]},
	{id = "rolla", name = "Rolla", state = "MO", miles = 410, lat = 37.95, lon = -91.777,
		region = "plains", sight = "Halfway between St. Louis and Springfield", via = [[38.636, -90.405], [38.557, -90.407], [38.543, -90.434], [38.536, -90.515], [38.507, -90.56],
			[38.504, -90.682], [38.481, -90.71], [38.481, -90.85], [38.45, -90.905], [38.4, -90.929],
			[38.342, -90.991], [38.297, -91.101], [38.218, -91.154], [38.136, -91.264], [38.13, -91.302],
			[38.037, -91.447], [38.043, -91.495], [37.994, -91.637], [37.977, -91.751]], roads = [["Historic 66", 0.55]],
		rewards = ["suit_racer"]},
	{id = "springfield_mo", name = "Springfield", state = "MO", miles = 525, lat = 37.226, lon = -93.262,
		region = "plains", sight = "The birthplace of Route 66", via = [[37.932, -91.837], [37.941, -91.949], [37.899, -92.01], [37.86, -92.032], [37.824, -92.114],
			[37.827, -92.208], [37.751, -92.3], [37.743, -92.35], [37.768, -92.433], [37.745, -92.588],
			[37.604, -92.709], [37.532, -92.824], [37.394, -92.845], [37.369, -92.868], [37.274, -93.047]], roads = [["Historic 66", 0.49]],
		rewards = ["engine_1", "paint_green"]},
	{id = "joplin", name = "Joplin", state = "MO", miles = 604, lat = 37.084, lon = -94.514,
		region = "prairie", sight = "Next stop: the Kansas corner", via = [[37.24, -93.261], [37.242, -93.348], [37.212, -93.349], [37.187, -93.7], [37.198, -94.268],
			[37.176, -94.314], [37.166, -94.437], [37.149, -94.438], [37.146, -94.475], [37.113, -94.476]], roads = [["Historic 66", 0.51]],
		rewards = ["hat_beanie"]},
	{id = "tulsa", name = "Tulsa", state = "OK", miles = 730, lat = 36.148, lon = -95.983,
		region = "prairie", sight = "Say hi to the Blue Whale of Catoosa", via = [[37.075, -94.716], [36.973, -94.757], [36.944, -94.793], [36.943, -94.866], [36.871, -94.879],
			[36.864, -94.902], [36.82, -94.927], [36.707, -94.93], [36.685, -94.981], [36.628, -94.983],
			[36.639, -95.154], [36.622, -95.264], [36.551, -95.358], [36.538, -95.427], [36.272, -95.645],
			[36.214, -95.722], [36.148, -95.762]], roads = [["Historic 66", 0.5]],
		rewards = ["extra_shades", "decal_stripes"]},
	{id = "okc", name = "Oklahoma City", state = "OK", miles = 847, lat = 35.493, lon = -97.52, major = true,
		region = "prairie", sight = "A giant soda bottle at Pops", via = [[36.081, -96.052], [36.072, -96.087], [35.999, -96.099], [35.989, -96.187], [35.925, -96.242],
			[35.9, -96.368], [35.821, -96.407], [35.804, -96.53], [35.77, -96.583], [35.75, -96.682],
			[35.71, -96.767], [35.71, -96.875], [35.695, -96.881], [35.667, -97.136], [35.653, -97.482],
			[35.536, -97.494]], roads = [["Historic 66", 0.5]],
		rewards = ["plane", "hat_cowboy"]},
	{id = "amarillo", name = "Amarillo", state = "TX", miles = 1111, lat = 35.22, lon = -101.831, major = true,
		region = "prairie", sight = "Cars nose-down at Cadillac Ranch", via = [[35.511, -97.534], [35.508, -97.94], [35.537, -97.981], [35.536, -98.239], [35.552, -98.275],
			[35.536, -98.331], [35.538, -98.659], [35.515, -98.972], [35.48, -98.984], [35.48, -99.117],
			[35.421, -99.222], [35.411, -99.465], [35.308, -99.64], [35.264, -99.646], [35.257, -99.744],
			[35.215, -99.824], [35.235, -100.615], [35.179, -100.889], [35.207, -101.144], [35.208, -101.471],
			[35.22, -101.579], [35.255, -101.644], [35.221, -101.756]], roads = [["Historic 66", 0.5]],
		rewards = ["paint_yellow", "suit_aviator", "suit_cowboy"]},
	{id = "tucumcari", name = "Tucumcari", state = "NM", miles = 1224, lat = 35.172, lon = -103.72,
		region = "desert", sight = "Neon motel signs all night", via = [[35.192, -101.924], [35.192, -102.098], [35.273, -102.582], [35.27, -102.723], [35.186, -102.984],
			[35.182, -103.073], [35.106, -103.331], [35.172, -103.491]], roads = [["Historic 66", 0.3], ["Historic 66", 0.8]],
		rewards = ["paint_pink", "extra_goggles"]},
	{id = "albuquerque", name = "Albuquerque", state = "NM", miles = 1399, lat = 35.085, lon = -106.652, major = true,
		region = "desert", sight = "Hot-air balloons fill the sky", via = [[35.116, -103.871], [35.125, -103.953], [35.066, -104.177], [35.072, -104.245], [35.048, -104.377],
			[34.938, -104.694], [34.969, -104.787], [35.006, -105.524], [35.005, -106.05], [35.115, -106.325],
			[35.066, -106.424]], roads = [["Historic 66", 0.5]],
		rewards = ["carpet"]},
	{id = "gallup", name = "Gallup", state = "NM", miles = 1536, lat = 35.529, lon = -108.739,
		region = "desert", sight = "Red rocks and trading posts", via = [[35.095, -106.676], [34.978, -107.134], [34.994, -107.298], [35.035, -107.342], [35.052, -107.515],
			[35.086, -107.548], [35.059, -107.708], [35.164, -107.887], [35.22, -107.915], [35.27, -107.978],
			[35.355, -108.02], [35.407, -108.273], [35.478, -108.427], [35.529, -108.597]], roads = [["Historic 66", 0.5]],
		rewards = ["hat_pirate", "engine_2"]},
	{id = "holbrook", name = "Holbrook", state = "AZ", miles = 1632, lat = 34.902, lon = -110.16,
		region = "desert", sight = "The Petrified Forest and the Painted Desert", via = [[35.469, -108.932], [35.311, -109.107], [35.281, -109.178], [35.276, -109.262], [35.213, -109.34],
			[35.186, -109.452], [35.106, -109.606], [35.066, -109.769], [35.006, -109.88], [34.974, -110.085]], roads = [["Historic 66", 0.5]],
		rewards = ["hat_wizard"]},
	{id = "winslow", name = "Winslow", state = "AZ", miles = 1665, lat = 35.023, lon = -110.698,
		region = "desert", sight = "Meteor Crater: did something land here?", via = [[34.912, -110.242], [34.955, -110.311], [34.974, -110.521]], roads = [["Historic 66", 0.5]],
		rewards = ["spaceship"]},
	{id = "flagstaff", name = "Flagstaff", state = "AZ", miles = 1724, lat = 35.198, lon = -111.651, major = true,
		region = "desert", sight = "Pine forests and starry skies", via = [[35.092, -110.915], [35.121, -111.158], [35.158, -111.297], [35.252, -111.518]], roads = [["Historic 66", 0.5]],
		rewards = ["suit_tux", "suit_astro"]},
	{id = "williams", name = "Williams", state = "AZ", miles = 1757, lat = 35.25, lon = -112.19,
		region = "desert", sight = "The gateway to the Grand Canyon", via = [[35.193, -111.731], [35.247, -111.846], [35.257, -111.927]], roads = [["Historic 66", 0.5]],
		rewards = ["decal_number", "paint_silver"]},
	{id = "kingman", name = "Kingman", state = "AZ", miles = 1886, lat = 35.188, lon = -114.051,
		region = "desert", sight = "Wild burros on the old road", via = [[35.224, -112.242], [35.215, -112.357], [35.229, -112.582], [35.294, -112.737], [35.34, -112.951],
			[35.382, -112.987], [35.525, -113.213], [35.554, -113.375], [35.451, -113.632], [35.362, -113.688],
			[35.415, -113.82]],
		roads = [["Historic 66", 0.5]],
		rewards = ["suit_knight", "extra_scarf"]},
	{id = "needles", name = "Needles", state = "CA", miles = 1954, lat = 34.848, lon = -114.614,
		region = "desert", sight = "Welcome to California!", via = [[35.135, -114.101], [35.027, -114.279], [35.044, -114.392], [35.022, -114.383], [34.985, -114.425],
			[34.954, -114.41], [34.794, -114.481], [34.718, -114.478], [34.719, -114.531], [34.77, -114.595],
			[34.794, -114.609], [34.832, -114.595]], roads = [["Historic 66", 0.5]],
		rewards = ["paint_black", "hat_helmet"]},
	{id = "barstow", name = "Barstow", state = "CA", miles = 2103, lat = 34.899, lon = -117.02,
		region = "desert", sight = "Across the Mojave Desert", via = [[34.891, -114.696], [34.879, -114.755], [34.922, -114.777], [34.942, -114.824], [34.919, -114.926],
			[34.919, -115.07], [34.813, -115.19], [34.803, -115.371], [34.733, -115.562], [34.717, -115.744],
			[34.737, -115.882], [34.716, -116.045], [34.735, -116.305], [34.782, -116.412], [34.865, -116.937]], roads = [["Historic 66", 0.5]],
		rewards = ["engine_3"]},
	{id = "san_bernardino", name = "San Bernardino", state = "CA", miles = 2179, lat = 34.11, lon = -117.314,
		region = "coast", sight = "Palm trees ahead", via = [[34.877, -117.11], [34.747, -117.321], [34.608, -117.342], [34.536, -117.293], [34.348, -117.442],
			[34.335, -117.482], [34.291, -117.453], [34.258, -117.466], [34.192, -117.369], [34.136, -117.314]], roads = [["Historic 66", 0.5]],
		rewards = ["hat_crown", "suit_hawaii"]},
	{id = "santa_monica", name = "Santa Monica", state = "CA", miles = 2254, lat = 34.018, lon = -118.49, major = true,
		region = "coast", sight = "The end of the trail, on the pier", via = [[34.107, -117.746], [34.129, -117.832], [34.146, -118.148], [34.12, -118.147], [34.063, -118.246],
			[34.092, -118.28], [34.091, -118.374]], roads = [["Historic 66", 0.5]],
		rewards = ["dragon"]},
]

const PACIFIC_COAST := [
	{id = "pch_santa_monica", name = "Santa Monica", state = "CA", miles = 0, lat = 34.013, lon = -118.498,
		region = "pacific", sight = "North up the coast on Highway 1", rewards = []},
	{id = "malibu", name = "Malibu", state = "CA", miles = 17, lat = 34.026, lon = -118.78,
		region = "pacific", sight = "Surfers at Surfrider Beach", via = [[34.042, -118.57]], roads = [["CA 1", 0.5]],
		rewards = ["paint_sunset"]},
	{id = "santa_barbara", name = "Santa Barbara", state = "CA", miles = 85, lat = 34.414, lon = -119.705,
		region = "pacific", sight = "Red-tiled roofs and a long wooden wharf", via = [[34.017, -118.822], [34.087, -119.062], [34.165, -119.142], [34.222, -119.143], [34.29, -119.335],
			[34.401, -119.516], [34.421, -119.601]],
		roads = [["CA 1", 0.22], ["US 101", 0.53], ["US 101", 0.86]],
		rewards = ["hat_visor"]},
	{id = "san_luis_obispo", name = "San Luis Obispo", state = "CA", miles = 190, lat = 35.287, lon = -120.665,
		region = "pacific", sight = "An old mission in a little college town", via = [[34.441, -119.759], [34.433, -119.908], [34.461, -120.006], [34.475, -120.227], [34.509, -120.226],
			[34.529, -120.197], [34.643, -120.185], [34.693, -120.16], [34.739, -120.266], [34.795, -120.337],
			[34.89, -120.417], [34.999, -120.436], [35.103, -120.551], [35.174, -120.697]],
		roads = [["US 101", 0.17], ["US 101", 0.61]],
		rewards = ["decal_wave"]},
	{id = "san_simeon", name = "San Simeon", state = "CA", miles = 231, lat = 35.645, lon = -121.189,
		region = "pacific", sight = "Elephant seals snoozing on the beach", via = [[35.319, -120.696], [35.374, -120.852], [35.452, -120.901], [35.474, -120.989]],
		roads = [["CA 1", 0.5]],
		rewards = ["paint_seafoam"]},
	{id = "big_sur", name = "Big Sur", state = "CA", miles = 296, lat = 36.271, lon = -121.808, major = true,
		region = "pacific", sight = "Cliffs, waves and Bixby Creek Bridge", via = [[35.675, -121.283], [35.782, -121.33], [35.887, -121.46], [35.999, -121.5], [36.024, -121.571],
			[36.121, -121.631]],
		roads = [["CA 1", 0.5]],
		rewards = ["extra_lei"]},
	{id = "monterey", name = "Monterey", state = "CA", miles = 325, lat = 36.593, lon = -121.877,
		region = "pacific", sight = "Sea otters floating in the kelp", via = [[36.316, -121.891], [36.48, -121.937], [36.515, -121.937], [36.542, -121.908], [36.574, -121.913]],
		roads = [["CA 1", 0.5]],
		rewards = ["hat_sailor", "pet_otter"]},
	{id = "santa_cruz", name = "Santa Cruz", state = "CA", miles = 367, lat = 36.972, lon = -122.035,
		region = "pacific", sight = "A seaside boardwalk with a wooden roller coaster", via = [[36.647, -121.816], [36.754, -121.766], [36.818, -121.786], [36.831, -121.771], [36.894, -121.774],
			[36.975, -121.886], [36.989, -122.02]],
		roads = [["CA 1", 0.5]],
		rewards = ["surfboard", "paint_boardwalk"]},
	{id = "san_francisco", name = "San Francisco", state = "CA", miles = 447, lat = 37.804, lon = -122.471, major = true,
		region = "pacific", sight = "Over the Golden Gate Bridge", via = [[36.962, -122.095], [36.998, -122.177], [37.196, -122.4], [37.242, -122.418], [37.331, -122.391],
			[37.47, -122.434], [37.534, -122.518], [37.677, -122.472]],
		roads = [["CA 1", 0.5]],
		rewards = ["paint_golden_gate"]},
	{id = "bodega_bay", name = "Bodega Bay", state = "CA", miles = 518, lat = 38.331, lon = -123.047,
		region = "forest", sight = "Fishing boats in a foggy harbor", via = [[37.88, -122.518], [37.887, -122.551], [37.864, -122.586], [37.939, -122.705], [38.091, -122.814],
			[38.154, -122.891], [38.21, -122.925], [38.316, -122.897], [38.337, -122.978], [38.318, -123.017]],
		roads = [["CA 1", 0.5]],
		rewards = ["suit_raincoat"]},
	{id = "mendocino", name = "Mendocino", state = "CA", miles = 616, lat = 39.309, lon = -123.796,
		region = "forest", sight = "A village on the cliffs, and a lighthouse", via = [[38.45, -123.115], [38.574, -123.333], [38.695, -123.43], [38.848, -123.645], [38.918, -123.706],
			[38.957, -123.686], [39.051, -123.684], [39.184, -123.755], [39.198, -123.747], [39.196, -123.767]],
		roads = [["CA 1", 0.5]],
		rewards = ["paint_fog"]},
	{id = "leggett", name = "Leggett", state = "CA", miles = 669, lat = 39.871, lon = -123.712,
		region = "forest", sight = "Drive right through a redwood tree", via = [[39.375, -123.816], [39.46, -123.806], [39.538, -123.756], [39.601, -123.786], [39.649, -123.78],
			[39.725, -123.803], [39.777, -123.833], [39.857, -123.763], [39.85, -123.73]],
		roads = [["CA 1", 0.07], ["CA 1", 0.57]],
		rewards = ["hat_ranger"]},
	{id = "eureka", name = "Eureka", state = "CA", miles = 759, lat = 40.803, lon = -124.161, major = true,
		region = "forest", sight = "Down the Avenue of the Giants, the tallest trees on Earth", via = [[39.892, -123.754], [39.98, -123.802], [40.002, -123.783], [40.034, -123.793], [40.036, -123.776],
			[40.139, -123.809], [40.193, -123.771], [40.221, -123.824], [40.254, -123.834], [40.268, -123.873],
			[40.318, -123.92], [40.395, -123.935], [40.443, -124.006], [40.464, -124.091], [40.503, -124.101],
			[40.526, -124.151], [40.594, -124.158], [40.625, -124.216], [40.681, -124.201], [40.732, -124.214]],
		roads = [["US 101", 0.5]],
		rewards = ["paint_redwood", "decal_mountain"]},
	{id = "crescent_city", name = "Crescent City", state = "CA", miles = 843, lat = 41.76, lon = -124.198,
		region = "forest", sight = "Tide pools full of starfish", via = [[40.825, -124.086], [40.888, -124.079], [40.938, -124.116], [41.027, -124.107], [41.064, -124.141],
			[41.132, -124.15], [41.169, -124.102], [41.216, -124.108], [41.234, -124.083], [41.282, -124.093],
			[41.285, -124.061], [41.347, -124.029], [41.364, -123.989], [41.422, -123.997], [41.484, -124.051],
			[41.514, -124.029], [41.634, -124.116], [41.69, -124.106]],
		roads = [["US 101", 0.5]],
		rewards = ["paint_tidepool"]},
	{id = "brookings", name = "Brookings", state = "OR", miles = 868, lat = 42.053, lon = -124.281,
		region = "forest", sight = "Welcome to Oregon!", via = [[41.803, -124.149], [41.92, -124.137], [41.952, -124.203], [42.008, -124.212]], roads = [["US 101", 0.5]],
		rewards = ["extra_camera"]},
	{id = "coos_bay", name = "Coos Bay", state = "OR", miles = 975, lat = 43.37, lon = -124.213,
		region = "forest", sight = "Giant sand dunes by the sea", via = [[42.111, -124.348], [42.219, -124.372], [42.329, -124.423], [42.429, -124.413], [42.433, -124.431],
			[42.564, -124.385], [42.611, -124.392], [42.683, -124.419], [42.694, -124.453], [42.766, -124.498],
			[43.002, -124.416], [43.117, -124.415], [43.12, -124.399], [43.159, -124.391], [43.204, -124.307],
			[43.285, -124.257], [43.299, -124.213], [43.344, -124.198]],
		roads = [["US 101", 0.5]],
		rewards = ["paint_dune"]},
	{id = "florence", name = "Florence", state = "OR", miles = 1024, lat = 43.98, lon = -124.101,
		region = "forest", sight = "Sea lions barking in a sea cave", via = [[43.458, -124.229], [43.538, -124.215], [43.599, -124.18], [43.663, -124.188], [43.714, -124.099],
			[43.816, -124.154]],
		roads = [["US 101", 0.5]],
		rewards = ["hat_fisher"]},
	{id = "newport", name = "Newport", state = "OR", miles = 1073, lat = 44.64, lon = -124.053,
		region = "forest", sight = "Whales spouting offshore", via = [[44.065, -124.098], [44.122, -124.127], [44.288, -124.113], [44.427, -124.067], [44.495, -124.083]],
		roads = [["US 101", 0.5]],
		rewards = ["paint_deep"]},
	{id = "cannon_beach", name = "Cannon Beach", state = "OR", miles = 1182, lat = 45.889, lon = -123.958, major = true,
		region = "forest", sight = "Haystack Rock and its puffins", via = [[44.827, -124.066], [44.897, -124.008], [44.937, -124.024], [44.994, -124.006], [45.035, -123.952],
			[45.075, -123.946], [45.101, -123.982], [45.143, -123.969], [45.247, -123.848], [45.289, -123.822],
			[45.333, -123.838], [45.363, -123.804], [45.491, -123.846], [45.547, -123.906], [45.563, -123.892],
			[45.573, -123.944], [45.688, -123.924], [45.699, -123.877], [45.75, -123.963], [45.773, -123.943],
			[45.798, -123.967]],
		roads = [["US 101", 0.5]],
		rewards = ["extra_binoculars"]},
	{id = "astoria", name = "Astoria", state = "OR", miles = 1206, lat = 46.188, lon = -123.853,
		region = "forest", sight = "Where the Columbia River meets the sea", via = [[45.941, -123.919], [46.133, -123.929]], roads = [["US 101", 0.5]],
		rewards = ["paint_evergreen"]},
	{id = "olympia", name = "Olympia", state = "WA", miles = 1326, lat = 47.035, lon = -122.889,
		region = "forest", sight = "Welcome to Washington!", via = [[46.241, -123.875], [46.253, -123.923], [46.331, -124.005], [46.35, -123.956], [46.402, -123.952],
			[46.43, -123.916], [46.432, -123.856], [46.573, -123.916], [46.672, -123.921], [46.699, -123.846],
			[46.663, -123.801], [46.683, -123.729], [46.761, -123.755], [46.861, -123.709], [46.928, -123.715],
			[46.946, -123.62], [46.978, -123.593], [47.002, -123.399], [47.054, -123.286], [47.059, -123.176],
			[47.032, -123.105], [47.058, -123.019], [47.021, -122.908]],
		roads = [["US 101", 0.29], ["US 101", 0.54], ["WA 8", 0.86]],
		rewards = ["decal_star"]},
	{id = "seattle", name = "Seattle", state = "WA", miles = 1387, lat = 47.611, lon = -122.331, major = true,
		region = "forest", sight = "The end of the coast road, by the Space Needle", via = [[47.105, -122.585], [47.175, -122.468], [47.229, -122.461], [47.244, -122.335], [47.32, -122.295],
			[47.408, -122.292], [47.459, -122.263], [47.491, -122.264], [47.558, -122.321]],
		roads = [["I-5", 0.5]],
		rewards = ["suit_flannel"]},
]

## The Great River Road: down the Mississippi from Lake Itasca, where you can
## walk across it, to Venice, Louisiana, the last town before the Gulf.
const GREAT_RIVER := [
	{id = "itasca", name = "Lake Itasca", state = "MN", miles = 0, lat = 47.243, lon = -95.21, major = true,
		region = "northwoods", sight = "Stepping stones across the Mississippi, right where it starts", rewards = []},
	{id = "bemidji", name = "Bemidji", state = "MN", miles = 31, lat = 47.47, lon = -94.88,
		region = "northwoods", sight = "Paul Bunyan and Babe the Blue Ox", via = [[47.34, -95.226], [47.368, -95.012], [47.433, -95.012], [47.441, -94.969], [47.469, -94.938]], roads = [["Great River Road", 0.5]],
		rewards = ["hat_trapper"]},
	{id = "grand_rapids", name = "Grand Rapids", state = "MN", miles = 132, lat = 47.229, lon = -93.518,
		region = "northwoods", sight = "Loons calling on the lakes", via = [[47.482, -94.702], [47.453, -94.702], [47.43, -94.65], [47.449, -94.597], [47.484, -94.586],
			[47.484, -94.48], [47.406, -94.48], [47.421, -94.356], [47.352, -94.268], [47.343, -94.177],
			[47.377, -94.12], [47.396, -94.119], [47.436, -94.015], [47.323, -93.936], [47.327, -93.901],
			[47.252, -93.902], [47.252, -93.817], [47.208, -93.819], [47.204, -93.763], [47.225, -93.756],
			[47.243, -93.599], [47.221, -93.566]], roads = [["Great River Road", 0.5]],
		rewards = ["paint_lake"]},
	{id = "brainerd", name = "Brainerd", state = "MN", miles = 242, lat = 46.358, lon = -94.201,
		region = "northwoods", sight = "Pines, lakes and a fishing pier", via = [[47.142, -93.411], [47.061, -93.394], [47.015, -93.295], [46.943, -93.305], [46.887, -93.37],
			[46.84, -93.35], [46.759, -93.391], [46.699, -93.495], [46.674, -93.608], [46.622, -93.654],
			[46.597, -93.655], [46.576, -93.708], [46.533, -93.707], [46.513, -93.824], [46.476, -93.891],
			[46.492, -93.919], [46.482, -93.958], [46.541, -93.951], [46.573, -94.04], [46.537, -94.088],
			[46.501, -94.101], [46.481, -94.173], [46.362, -94.177]], roads = [["Great River Road", 0.5]],
		rewards = ["extra_rod"]},
	{id = "minneapolis", name = "Minneapolis", state = "MN", miles = 380, lat = 44.985, lon = -93.265, major = true,
		region = "northwoods", sight = "St. Anthony Falls, the only waterfall on the Mississippi", via = [[46.338, -94.255], [46.291, -94.274], [46.232, -94.356], [46.174, -94.363], [46.074, -94.325],
			[46.075, -94.348], [45.93, -94.394], [45.892, -94.369], [45.804, -94.357], [45.774, -94.28],
			[45.701, -94.218], [45.615, -94.204], [45.591, -94.168], [45.486, -94.154], [45.378, -93.996],
			[45.294, -93.77], [45.281, -93.566], [45.245, -93.53], [45.171, -93.363], [45.106, -93.288]], roads = [["Great River Road", 0.28], ["Great River Road", 0.78]],
		rewards = ["suit_parka"]},
	{id = "red_wing", name = "Red Wing", state = "MN", miles = 446, lat = 44.565, lon = -92.536,
		region = "plains", sight = "Bluffs over the river, and a giant boot", via = [[44.95, -93.206], [44.92, -93.204], [44.919, -93.218], [44.883, -93.169], [44.942, -93.098],
			[44.944, -93.036], [44.852, -92.992], [44.762, -92.854], [44.601, -92.855], [44.601, -92.695],
			[44.57, -92.642]], roads = [["Great River Road", 0.16], ["US 61", 0.47], ["US 61", 0.71], ["Great River Road", 0.9]],
		rewards = ["paint_bluff"]},
	{id = "la_crosse", name = "La Crosse", state = "WI", miles = 538, lat = 43.809, lon = -91.257,
		region = "plains", sight = "Barges pushing past the bluffs", via = [[44.505, -92.323], [44.424, -92.244], [44.4, -92.075], [44.337, -92.004], [44.269, -91.986],
			[44.207, -91.921], [44.158, -91.811], [44.068, -91.723], [43.987, -91.435], [43.852, -91.3],
			[43.826, -91.303]], roads = [["Great River Road", 0.48]],
		rewards = ["paint_brick"]},
	{id = "dubuque", name = "Dubuque", state = "IA", miles = 666, lat = 42.5, lon = -90.662,
		region = "plains", sight = "The steepest, shortest railway in the world", via = [[43.824, -91.305], [43.702, -91.27], [43.508, -91.281], [43.481, -91.305], [43.39, -91.244],
			[43.287, -91.132], [43.232, -91.125], [43.127, -91.211], [43.084, -91.181], [42.903, -91.175],
			[42.837, -91.11], [42.703, -91.075], [42.711, -91.045], [42.676, -91.004], [42.671, -90.929],
			[42.639, -90.909], [42.637, -90.829], [42.607, -90.785], [42.616, -90.737], [42.569, -90.722]], roads = [["Great River Road", 0.51]],
		rewards = ["decal_paddle"]},
	{id = "davenport", name = "Davenport", state = "IA", miles = 737, lat = 41.52, lon = -90.58,
		region = "plains", sight = "Where the river runs east to west", via = [[42.418, -90.695], [42.196, -90.668], [42.051, -90.683], [42.042, -90.656], [41.977, -90.654],
			[41.866, -90.568], [41.613, -90.563]], roads = [["US 61", 0.48]],
		rewards = ["hat_boater"]},
	{id = "burlington", name = "Burlington", state = "IA", miles = 815, lat = 40.809, lon = -91.102,
		region = "plains", sight = "Snake Alley, the crookedest street anywhere", via = [[41.504, -90.643], [41.471, -90.658], [41.458, -90.703], [41.461, -90.829], [41.433, -90.914],
			[41.442, -91.007], [41.409, -91.064], [41.345, -91.109], [41.29, -91.11], [41.233, -91.142],
			[41.139, -91.058], [40.992, -91.03], [40.9, -91.056], [40.854, -91.11]], roads = [["Great River Road", 0.5]],
		rewards = ["paint_river"]},
	{id = "hannibal", name = "Hannibal", state = "MO", miles = 915, lat = 39.711, lon = -91.358, major = true,
		region = "plains", sight = "Mark Twain's boyhood home, and Tom Sawyer's fence", via = [[40.762, -91.113], [40.721, -91.224], [40.645, -91.295], [40.618, -91.286], [40.604, -91.304],
			[40.552, -91.308], [40.55, -91.387], [40.517, -91.359], [40.439, -91.372], [40.398, -91.352],
			[40.359, -91.434], [40.359, -91.373], [40.013, -91.367], [39.98, -91.402], [39.917, -91.412],
			[39.867, -91.392], [39.79, -91.31], [39.755, -91.3], [39.738, -91.307], [39.718, -91.373]], roads = [["Great River Road", 0.49]],
		rewards = ["steamer", "hat_captain", "pet_cat"]},
	{id = "river_st_louis", name = "St. Louis", state = "MO", miles = 1033, lat = 38.627, lon = -90.186,
		region = "plains", sight = "Under the Gateway Arch again, by the river this time", via = [[39.676, -91.307], [39.642, -91.304], [39.589, -91.203], [39.552, -91.185], [39.497, -91.206],
			[39.489, -91.156], [39.468, -91.154], [39.465, -91.071], [39.367, -90.901], [39.162, -90.779],
			[39.082, -90.771], [39.049, -90.742], [38.927, -90.755], [38.858, -90.71], [38.814, -90.651],
			[38.809, -90.649], [38.803, -90.651], [38.802, -90.651], [38.802, -90.651], [38.801, -90.652],
			[38.801, -90.652], [38.801, -90.652], [38.801, -90.654], [38.795, -90.57], [38.72, -90.303],
			[38.678, -90.208]], roads = [["Great River Road", 0.5]],
		rewards = ["paint_steamboat"]},
	{id = "cape_girardeau", name = "Cape Girardeau", state = "MO", miles = 1148, lat = 37.308, lon = -89.552,
		region = "plains", sight = "A floodwall painted with the town's history", via = [[38.605, -90.172], [38.474, -90.226], [38.448, -90.218], [38.414, -90.168], [38.294, -90.142],
			[38.258, -90.078], [38.215, -90.048], [38.212, -89.994], [38.131, -89.998], [38.081, -89.937],
			[37.942, -89.876], [37.919, -89.829], [37.75, -89.857], [37.742, -89.874], [37.616, -89.714],
			[37.569, -89.705], [37.464, -89.639], [37.377, -89.667]], roads = [["Great River Road", 0.47]],
		rewards = ["paint_mural"]},
	{id = "cairo", name = "Cairo", state = "IL", miles = 1183, lat = 37.005, lon = -89.176,
		region = "delta", sight = "Where the Ohio River joins the Mississippi", via = [[37.29, -89.555], [37.295, -89.448], [37.224, -89.457], [37.13, -89.274]], roads = [["Great River Road", 0.6]],
		rewards = ["paint_ohio"]},
	{id = "memphis", name = "Memphis", state = "TN", miles = 1397, lat = 35.125, lon = -90.055, major = true,
		region = "delta", sight = "The blues on Beale Street", via = [[37.13, -89.274], [37.224, -89.457], [37.295, -89.448], [37.29, -89.555], [37.239, -89.567],
			[37.214, -89.543], [37.144, -89.552], [37.092, -89.565], [37.051, -89.621], [36.996, -89.623],
			[36.921, -89.611], [36.874, -89.578], [36.598, -89.537], [36.565, -89.609], [36.507, -89.614],
			[36.425, -89.697], [36.301, -89.701], [36.209, -89.753], [36.125, -89.756], [36.053, -89.872],
			[36.024, -89.874], [35.999, -89.901], [35.767, -89.928], [35.697, -89.982], [35.638, -89.981],
			[35.57, -90.04], [35.535, -90.127], [35.42, -90.221], [35.39, -90.271], [35.2, -90.184],
			[35.168, -90.184]], roads = [["Great River Road", 0.07], ["Great River Road", 0.56]],
		rewards = ["decal_notes"]},
	{id = "clarksdale", name = "Clarksdale", state = "MS", miles = 1474, lat = 34.173, lon = -90.58,
		region = "delta", sight = "The crossroads of the blues", via = [[35.043, -90.066], [34.982, -90.138], [34.949, -90.146], [34.783, -90.338], [34.239, -90.53],
			[34.183, -90.531]], roads = [["US 61", 0.07], ["Great River Road", 0.43], ["US 61", 0.87]],
		rewards = ["hat_fedora"]},
	{id = "greenville", name = "Greenville", state = "MS", miles = 1546, lat = 33.41, lon = -91.038,
		region = "delta", sight = "Cotton fields as far as you can see", via = [[34.112, -90.692], [34.043, -90.74], [34.046, -90.854], [34.023, -90.856], [33.861, -91.028],
			[33.839, -91.026], [33.803, -90.98], [33.674, -90.985], [33.594, -91.084]], roads = [["US 61", 0.09], ["Great River Road", 0.64]],
		rewards = ["paint_delta"]},
	{id = "vicksburg", name = "Vicksburg", state = "MS", miles = 1642, lat = 32.35, lon = -90.882,
		region = "delta", sight = "Riverboats below the bluffs", via = [[33.266, -91.034], [33.184, -91.065], [33.125, -91.066], [33.002, -90.967], [32.919, -90.962],
			[32.921, -91.025], [32.902, -91.049], [32.785, -91.116], [32.768, -91.109], [32.758, -91.049],
			[32.725, -91.032], [32.726, -90.939], [32.674, -90.916], [32.667, -90.875], [32.481, -90.806],
			[32.425, -90.824]], roads = [["Great River Road", 0.5]],
		rewards = ["paint_magnolia"]},
	{id = "natchez", name = "Natchez", state = "MS", miles = 1717, lat = 31.53, lon = -91.388,
		region = "delta", sight = "Old mansions high above the river", via = [[32.2, -90.945], [32.063, -90.923], [31.983, -90.977], [31.846, -91.02], [31.823, -91.049],
			[31.712, -91.071], [31.65, -91.143], [31.56, -91.365]], roads = [["Great River Road", 0.5]],
		rewards = ["paint_bayou"]},
	{id = "baton_rouge", name = "Baton Rouge", state = "LA", miles = 1809, lat = 30.508, lon = -91.159,
		region = "delta", sight = "The tallest state capitol in the country", via = [[31.489, -91.368], [31.371, -91.395], [31.328, -91.356], [31.282, -91.351], [31.213, -91.285],
			[31.152, -91.273], [31.006, -91.348], [30.921, -91.336], [30.809, -91.388], [30.787, -91.375],
			[30.745, -91.278], [30.68, -91.266]], roads = [["Great River Road", 0.25], ["US 61", 0.58], ["Great River Road", 0.8]],
		rewards = ["extra_beads"]},
	{id = "new_orleans", name = "New Orleans", state = "LA", miles = 1896, lat = 29.962, lon = -90.091, major = true,
		region = "delta", sight = "Jazz and beignets in the French Quarter", via = [[30.503, -91.132], [30.233, -90.908], [30.075, -90.703], [30.072, -90.494], [29.991, -90.374],
			[29.972, -90.309], [29.983, -90.263]], roads = [["US 61", 0.13], ["US 61", 0.48], ["US 61", 0.88]],
		rewards = ["suit_bandleader"]},
	{id = "venice", name = "Venice", state = "LA", miles = 1974, lat = 29.276, lon = -89.356,
		region = "delta", sight = "The end of the road, where the river meets the Gulf", via = [[29.937, -90.038], [29.909, -90.056], [29.856, -89.985], [29.758, -90.031], [29.642, -89.961],
			[29.567, -89.797], [29.456, -89.665], [29.446, -89.626], [29.377, -89.599], [29.335, -89.49],
			[29.353, -89.443]],
		roads = [["Great River Road", 0.54]],
		rewards = ["decal_fleur"]},
]

## Interstate 90, coast to coast: from Boston Harbor through upstate New
## York, along Lake Erie, through Chicago, across the prairie and the
## Badlands, over the Rockies and the Cascades to Seattle.
const COAST_TO_COAST := [
	{id = "boston", name = "Boston", state = "MA", miles = 0, lat = 42.347, lon = -71.063, major = true,
		region = "newengland", sight = "Where I-90 begins, by Boston Harbor", rewards = []},
	{id = "worcester", name = "Worcester", state = "MA", miles = 40, lat = 42.209, lon = -71.783,
		region = "newengland", sight = "Old diners built like railway cars", via = [[42.358, -71.177], [42.335, -71.314], [42.3, -71.473], [42.229, -71.619]], roads = [["I-90", 0.54]],
		rewards = ["hat_tricorn", "decal_lobster"]},
	{id = "lee", name = "Lee", state = "MA", miles = 124, lat = 42.297, lon = -73.246,
		region = "newengland", sight = "The Berkshires in their autumn colours", via = [[42.13, -72.062], [42.135, -72.125], [42.183, -72.215], [42.165, -72.282], [42.177, -72.319],
			[42.154, -72.381], [42.17, -72.586], [42.139, -72.698], [42.173, -72.908], [42.237, -72.995],
			[42.247, -73.107], [42.291, -73.161]], roads = [["I-90", 0.5]],
		rewards = ["decal_leaf"]},
	{id = "albany", name = "Albany", state = "NY", miles = 167, lat = 42.672, lon = -73.756,
		region = "newengland", sight = "Over the Hudson River", via = [[42.308, -73.353], [42.389, -73.472], [42.414, -73.541], [42.46, -73.584], [42.491, -73.681],
			[42.593, -73.678], [42.661, -73.723]], roads = [["I-90", 0.12], ["I-90", 0.63]],
		rewards = ["paint_maple"]},
	{id = "syracuse", name = "Syracuse", state = "NY", miles = 307, lat = 43.092, lon = -76.16,
		region = "plains", sight = "Along the old Erie Canal, the snowiest city around", via = [[42.695, -73.841], [42.783, -74.01], [42.84, -74.014], [42.898, -74.103], [42.948, -74.379],
			[42.897, -74.467], [42.894, -74.53], [42.915, -74.607], [42.989, -74.672], [43.017, -74.806],
			[43.004, -74.884], [43.018, -75.011], [43.082, -75.115], [43.137, -75.272], [43.126, -75.61],
			[43.09, -75.761]], roads = [["I-90", 0.51]],
		rewards = ["hat_earmuffs"]},
	{id = "rochester_ny", name = "Rochester", state = "NY", miles = 396, lat = 43.046, lon = -77.651,
		region = "plains", sight = "Waterfalls right in the middle of town", via = [[43.118, -76.235], [43.09, -76.324], [43.073, -76.51], [42.973, -76.812], [42.955, -76.971],
			[42.998, -77.414], [43.044, -77.558]], roads = [["I-90", 0.5]],
		rewards = ["paint_lakeeffect"]},
	{id = "buffalo", name = "Buffalo", state = "NY", miles = 469, lat = 42.872, lon = -78.79, major = true,
		region = "plains", sight = "Niagara Falls, just down the river", via = [[43.01, -78.396], [42.95, -78.61], [42.951, -78.76], [42.884, -78.768]], roads = [["I-90", 0.49]],
		rewards = ["paint_mist"]},
	{id = "erie", name = "Erie", state = "PA", miles = 556, lat = 42.081, lon = -80.024,
		region = "plains", sight = "Sandy beaches on Lake Erie", via = [[42.817, -78.792], [42.746, -78.838], [42.705, -78.916], [42.521, -79.148], [42.455, -79.367],
			[42.417, -79.408], [42.258, -79.755], [42.17, -79.85]], roads = [["I-90", 0.5]],
		rewards = ["suit_peacoat"]},
	{id = "cleveland", name = "Cleveland", state = "OH", miles = 656, lat = 41.495, lon = -81.681,
		region = "plains", sight = "Rock and roll on the lakeshore", via = [[42.026, -80.135], [42.013, -80.219], [41.947, -80.384], [41.942, -80.509], [41.774, -80.879],
			[41.76, -81.044], [41.651, -81.29], [41.639, -81.377], [41.591, -81.448], [41.604, -81.498],
			[41.519, -81.674]], roads = [["I-90", 0.09], ["I-90", 0.59]],
		rewards = ["paint_rustbelt"]},
	{id = "toledo", name = "Toledo", state = "OH", miles = 764, lat = 41.573, lon = -83.589,
		region = "plains", sight = "The Glass City", via = [[41.474, -81.694], [41.466, -81.778], [41.465, -82.05], [41.406, -82.105], [41.376, -82.261],
			[41.347, -82.32], [41.323, -82.615], [41.396, -83.094]], roads = [["I-90", 0.09], ["I-90", 0.59]],
		rewards = ["paint_glass"]},
	{id = "south_bend", name = "South Bend", state = "IN", miles = 907, lat = 41.72, lon = -86.245,
		region = "plains", sight = "A golden dome over the cornfields", via = [[41.603, -83.811], [41.588, -84.342], [41.628, -84.812], [41.735, -84.976], [41.755, -85.126],
			[41.755, -85.262], [41.74, -85.284], [41.754, -85.645], [41.729, -85.768]], roads = [["I-90", 0.25], ["I-90", 0.75]],
		rewards = ["paint_golddome"]},
	{id = "i90_chicago", name = "Chicago", state = "IL", miles = 999, lat = 41.879, lon = -87.646,
		region = "plains", sight = "Back through Chicago, going the other way", via = [[41.756, -86.46], [41.725, -86.599], [41.674, -86.672], [41.657, -86.759], [41.595, -86.872],
			[41.572, -86.981], [41.585, -87.296], [41.603, -87.314], [41.616, -87.488], [41.703, -87.524],
			[41.778, -87.63]], roads = [["I-90", 0.41], ["I-90", 0.91]],
		rewards = ["paint_windycity"]},
	{id = "madison", name = "Madison", state = "WI", miles = 1141, lat = 43.093, lon = -89.286,
		region = "plains", sight = "A capitol between two lakes", via = [[41.918, -87.67], [41.982, -87.783], [41.985, -87.856], [42.056, -88.019], [42.071, -88.313],
			[42.233, -88.784], [42.249, -88.962], [42.364, -88.965], [42.453, -88.995], [42.553, -88.975],
			[42.8, -89.005], [42.906, -89.084], [42.963, -89.101], [42.993, -89.141], [43.023, -89.251],
			[43.043, -89.277]], roads = [["I-90", 0.5]],
		rewards = ["paint_cheddar"]},
	{id = "wisconsin_dells", name = "Wisconsin Dells", state = "WI", miles = 1192, lat = 43.626, lon = -89.805,
		region = "plains", sight = "Sandstone cliffs, and waterparks everywhere", via = [[43.173, -89.318], [43.325, -89.45], [43.496, -89.498], [43.534, -89.584], [43.572, -89.798],
			[43.594, -89.814]], roads = [["I-90", 0.48]],
		rewards = ["hat_propeller"]},
	{id = "fairmont", name = "Fairmont", state = "MN", miles = 1453, lat = 43.679, lon = -94.456,
		region = "plains", sight = "A chain of lakes in the cornfields", via = [[43.663, -89.813], [43.69, -89.847], [43.785, -90.045], [43.874, -90.129], [43.987, -90.443],
			[43.94, -90.593], [43.944, -90.757], [43.892, -90.94], [43.892, -91.091], [43.871, -91.135],
			[43.858, -91.303], [43.914, -91.363], [43.932, -91.418], [43.91, -91.561], [43.916, -91.604],
			[43.957, -91.661], [43.931, -91.869], [43.955, -92.093], [43.955, -92.34], [43.879, -92.505],
			[43.675, -92.754], [43.681, -92.997], [43.66, -93.031], [43.66, -93.192], [43.692, -93.407],
			[43.666, -93.519], [43.649, -93.777]], roads = [["I-90", 0.16], ["I-90", 0.66]],
		rewards = ["paint_prairie"]},
	{id = "sioux_falls", name = "Sioux Falls", state = "SD", miles = 1568, lat = 43.606, lon = -96.718,
		region = "prairie", sight = "Pink granite falls on the Big Sioux River", via = [[43.681, -94.627], [43.638, -95.006], [43.639, -96.214], [43.609, -96.333]], roads = [["I-90", 0.25], ["I-90", 0.75]],
		rewards = ["decal_bison"]},
	{id = "mitchell", name = "Mitchell", state = "SD", miles = 1636, lat = 43.692, lon = -98.034, major = true,
		region = "prairie", sight = "A palace covered in murals made of corn", via = [[43.609, -97.026], [43.667, -97.124], [43.664, -97.777], [43.695, -97.882]], roads = [["I-90", 0.5]],
		rewards = ["paint_corn"]},
	{id = "wall", name = "Wall", state = "SD", miles = 1856, lat = 43.987, lon = -102.245,
		region = "badlands", sight = "The Badlands, striped pink and gold", via = [[43.695, -98.453], [43.709, -98.674], [43.738, -98.781], [43.753, -99.259], [43.806, -99.361],
			[43.802, -99.402], [43.844, -99.487], [43.868, -99.618], [43.913, -100.191], [43.909, -100.634],
			[43.883, -100.693], [43.901, -101.083], [43.843, -101.228], [43.836, -101.888], [43.929, -102.143],
			[43.986, -102.21]], roads = [["I-90", 0.5]],
		rewards = ["paint_badlands"]},
	{id = "rapid_city", name = "Rapid City", state = "SD", miles = 1909, lat = 44.105, lon = -103.227, major = true,
		region = "badlands", sight = "Mount Rushmore in the Black Hills", via = [[44.066, -102.374], [44.067, -102.458], [44.103, -102.523], [44.118, -102.97]], roads = [["I-90", 0.2], ["I-90", 0.72]],
		rewards = ["paint_granite"]},
	{id = "sheridan", name = "Sheridan", state = "WY", miles = 2150, lat = 44.802, lon = -106.937,
		region = "prairie", sight = "Cowboys under the Bighorn Mountains", via = [[44.11, -103.267], [44.229, -103.385], [44.341, -103.445], [44.419, -103.533], [44.475, -103.645],
			[44.478, -103.824], [44.52, -103.864], [44.524, -103.937], [44.547, -103.982], [44.529, -104.198],
			[44.443, -104.285], [44.381, -104.427], [44.322, -104.509], [44.333, -104.554], [44.294, -104.631],
			[44.281, -104.711], [44.265, -104.925], [44.293, -105.154], [44.295, -105.458], [44.279, -105.502],
			[44.295, -105.583], [44.249, -105.641], [44.246, -105.724], [44.178, -105.893], [44.219, -106.027],
			[44.218, -106.201], [44.195, -106.269], [44.287, -106.588], [44.355, -106.652], [44.387, -106.712],
			[44.481, -106.801], [44.57, -106.816], [44.703, -106.91]], roads = [["I-90", 0.53]],
		rewards = ["suit_denim"]},
	{id = "billings", name = "Billings", state = "MT", miles = 2279, lat = 45.772, lon = -108.487,
		region = "prairie", sight = "Sandstone rimrocks over the Yellowstone River", via = [[44.899, -107.018], [44.918, -107.168], [44.984, -107.293], [45.044, -107.335], [45.118, -107.341],
			[45.141, -107.375], [45.322, -107.343], [45.422, -107.379], [45.482, -107.376], [45.559, -107.448],
			[45.646, -107.474], [45.718, -107.54], [45.746, -107.593], [45.746, -107.835], [45.78, -107.957],
			[45.777, -108.188], [45.826, -108.393]], roads = [["I-90", 0.49]],
		rewards = ["extra_canteen"]},
	{id = "bozeman", name = "Bozeman", state = "MT", miles = 2421, lat = 45.696, lon = -111.041,
		region = "rockies", sight = "Dinosaur bones and mountain meadows", via = [[45.667, -108.751], [45.595, -109.089], [45.661, -109.327], [45.701, -109.389], [45.681, -109.438],
			[45.708, -109.507], [45.733, -109.753], [45.833, -109.902], [45.824, -109.978], [45.766, -110.09],
			[45.734, -110.229], [45.694, -110.269], [45.712, -110.442], [45.645, -110.556], [45.668, -110.809],
			[45.64, -110.914]], roads = [["I-90", 0.5]],
		rewards = ["snowmobile", "paint_bigsky"]},
	{id = "butte", name = "Butte", state = "MT", miles = 2504, lat = 45.993, lon = -112.534,
		region = "rockies", sight = "The Richest Hill on Earth, an old copper town", via = [[45.845, -111.312], [45.918, -111.56], [45.92, -111.702], [45.875, -111.89], [45.872, -112.038],
			[45.914, -112.273], [45.92, -112.435], [45.98, -112.48]], roads = [["I-90", 0.5]],
		rewards = ["hat_miner", "paint_copper"]},
	{id = "missoula", name = "Missoula", state = "MT", miles = 2622, lat = 46.873, lon = -113.985, major = true,
		region = "rockies", sight = "Big Sky country, where five valleys meet", via = [[46.011, -112.71], [46.076, -112.786], [46.164, -112.791], [46.272, -112.748], [46.372, -112.74],
			[46.396, -112.718], [46.497, -112.735], [46.524, -112.82], [46.599, -112.941], [46.619, -113.058],
			[46.712, -113.269], [46.697, -113.486], [46.725, -113.573], [46.727, -113.691], [46.785, -113.718],
			[46.877, -113.895]], roads = [["I-90", 0.5]],
		rewards = ["extra_lantern"]},
	{id = "coeur_dalene", name = "Coeur d'Alene", state = "ID", miles = 2786, lat = 47.685, lon = -116.761,
		region = "rockies", sight = "A lake ringed with pines", via = [[47.018, -114.234], [47.034, -114.344], [46.991, -114.433], [47.021, -114.523], [47.004, -114.557],
			[47.015, -114.732], [47.133, -114.798], [47.188, -114.883], [47.233, -114.986], [47.239, -115.049],
			[47.298, -115.103], [47.302, -115.199], [47.378, -115.355], [47.418, -115.535], [47.419, -115.624],
			[47.442, -115.689], [47.462, -115.697], [47.472, -115.92], [47.548, -116.139], [47.546, -116.343],
			[47.591, -116.491], [47.623, -116.53], [47.632, -116.705]], roads = [["I-90", 0.39], ["I-90", 0.89]],
		rewards = ["paint_huckleberry"]},
	{id = "spokane", name = "Spokane", state = "WA", miles = 2819, lat = 47.653, lon = -117.428,
		region = "prairie", sight = "Waterfalls in the middle of the city", via = [[47.714, -116.961], [47.666, -117.13], [47.675, -117.269], [47.654, -117.327]], roads = [["I-90", 0.52]],
		rewards = ["paint_wheat"]},
	{id = "snoqualmie", name = "Snoqualmie Pass", state = "WA", miles = 3046, lat = 47.423, lon = -121.41,
		region = "forest", sight = "Over the Cascades in the snow", via = [[47.593, -117.563], [47.334, -117.916], [47.209, -118.232], [47.113, -118.374], [47.084, -118.957],
			[47.103, -119.826], [47.003, -119.973], [46.945, -119.961], [46.938, -120.015], [46.976, -120.554],
			[47.04, -120.63], [47.117, -120.798], [47.156, -120.825], [47.195, -120.959], [47.182, -121.039],
			[47.271, -121.27], [47.342, -121.364]], roads = [["I-90", 0.36], ["I-90", 0.86]],
		rewards = ["paint_cascade"]},
	{id = "i90_seattle", name = "Seattle", state = "WA", miles = 3097, lat = 47.594, lon = -122.329,
		region = "forest", sight = "The end of I-90, coast to coast", via = [[47.393, -121.467], [47.398, -121.549], [47.463, -121.709], [47.474, -121.781], [47.514, -121.837],
			[47.506, -121.901], [47.532, -121.946], [47.532, -122.027], [47.578, -122.133]], roads = [["I-90", 0.5]],
		rewards = ["decal_compass"]},
]

## Down the Blue Ridge: Skyline Drive and the Blue Ridge Parkway along the
## mountain tops to the Smokies, then west to Nashville and down the Natchez
## Trace Parkway to the Mississippi.
const BLUE_RIDGE := [
	{id = "front_royal", name = "Front Royal", state = "VA", miles = 0, lat = 38.906, lon = -78.194, major = true,
		region = "blueridge", sight = "Mile 0 of Skyline Drive", rewards = []},
	{id = "luray", name = "Luray", state = "VA", miles = 38, lat = 38.612, lon = -78.362,
		region = "blueridge", sight = "Stalactites in Luray Caverns", via = [[38.878, -78.213], [38.842, -78.208], [38.82, -78.164], [38.8, -78.173], [38.764, -78.224],
			[38.754, -78.303], [38.675, -78.334], [38.645, -78.308]], roads = [["Skyline Drive", 0.5]],
		rewards = ["paint_cavern"]},
	{id = "big_meadows", name = "Big Meadows", state = "VA", miles = 50, lat = 38.517, lon = -78.44,
		region = "blueridge", sight = "Deer grazing in the meadow at dusk", via = [[38.587, -78.36], [38.584, -78.384], [38.556, -78.378], [38.548, -78.415]], roads = [["Skyline Drive", 0.5]],
		rewards = ["suit_fleece", "paint_meadow"]},
	{id = "waynesboro", name = "Waynesboro", state = "VA", miles = 104, lat = 38.041, lon = -78.852,
		region = "blueridge", sight = "Onto the Blue Ridge Parkway at milepost 0", via = [[38.406, -78.492], [38.323, -78.579], [38.315, -78.619], [38.287, -78.628], [38.293, -78.658],
			[38.258, -78.663], [38.209, -78.749], [38.134, -78.785], [38.094, -78.782], [38.078, -78.802],
			[38.063, -78.792]], roads = [["Skyline Drive", 0.5]],
		rewards = ["paint_blueridge"]},
	{id = "peaks_of_otter", name = "Peaks of Otter", state = "VA", miles = 191, lat = 37.445, lon = -79.611,
		region = "blueridge", sight = "A lodge by the lake under Sharp Top", via = [[37.989, -78.905], [37.952, -78.911], [37.886, -79.005], [37.896, -79.053], [37.914, -79.063],
			[37.901, -79.118], [37.88, -79.159], [37.856, -79.144], [37.803, -79.187], [37.794, -79.206],
			[37.812, -79.233], [37.787, -79.27], [37.683, -79.334], [37.665, -79.318], [37.63, -79.335],
			[37.601, -79.319], [37.557, -79.353], [37.56, -79.457]], roads = [["Blue Ridge Parkway", 0.5]],
		rewards = ["hat_strawhat"]},
	{id = "roanoke", name = "Roanoke", state = "VA", miles = 224, lat = 37.224, lon = -79.94,
		region = "blueridge", sight = "A giant neon star on Mill Mountain", via = [[37.485, -79.671], [37.425, -79.755], [37.402, -79.83], [37.353, -79.836], [37.298, -79.873],
			[37.289, -79.853], [37.263, -79.858]], roads = [["Blue Ridge Parkway", 0.5]],
		rewards = ["hat_newsboy"]},
	{id = "mabry_mill", name = "Mabry Mill", state = "VA", miles = 281, lat = 36.748, lon = -80.405, major = true,
		region = "blueridge", sight = "A water wheel turning at the old mill", via = [[37.192, -79.992], [37.18, -80.082], [37.163, -80.077], [37.12, -80.129], [37.026, -80.105],
			[36.924, -80.194], [36.9, -80.26], [36.849, -80.296], [36.793, -80.392]], roads = [["Blue Ridge Parkway", 0.5]],
		rewards = ["paint_mill"]},
	{id = "blowing_rock", name = "Blowing Rock", state = "NC", miles = 396, lat = 36.147, lon = -81.662,
		region = "blueridge", sight = "The wind blows the snow back up the cliff", via = [[36.653, -80.491], [36.641, -80.54], [36.673, -80.617], [36.671, -80.675], [36.608, -80.781],
			[36.605, -80.833], [36.57, -80.859], [36.57, -80.907], [36.508, -80.94], [36.43, -81.044],
			[36.445, -81.088], [36.419, -81.145], [36.438, -81.167], [36.388, -81.204], [36.402, -81.217],
			[36.364, -81.306], [36.367, -81.36], [36.277, -81.379], [36.295, -81.414], [36.243, -81.461],
			[36.24, -81.504], [36.221, -81.505], [36.232, -81.558], [36.218, -81.595], [36.15, -81.625]], roads = [["Blue Ridge Parkway", 0.5]],
		rewards = ["extra_banjo"]},
	{id = "grandfather", name = "Grandfather Mountain", state = "NC", miles = 408, lat = 36.1, lon = -81.809,
		region = "blueridge", sight = "The Linn Cove Viaduct hugs the mountain", via = [[36.156, -81.679], [36.129, -81.769], [36.1, -81.779]], roads = [["Blue Ridge Parkway", 0.5]],
		rewards = ["paint_laurel"]},
	{id = "linville", name = "Linville Falls", state = "NC", miles = 423, lat = 35.966, lon = -81.949,
		region = "blueridge", sight = "A waterfall down a deep gorge", via = [[35.985, -81.896]], roads = [["Blue Ridge Parkway", 0.5]],
		rewards = []},
	{id = "mount_mitchell", name = "Mount Mitchell", state = "NC", miles = 461, lat = 35.718, lon = -82.28,
		region = "blueridge", sight = "The highest peak east of the Mississippi", via = [[35.88, -81.986], [35.885, -82.019], [35.853, -82.047], [35.853, -82.1], [35.799, -82.162],
			[35.737, -82.192], [35.701, -82.258]], roads = [["Blue Ridge Parkway", 0.5]],
		rewards = []},
	{id = "asheville", name = "Asheville", state = "NC", miles = 493, lat = 35.563, lon = -82.491, major = true,
		region = "blueridge", sight = "A grand old estate and street musicians", via = [[35.749, -82.335], [35.682, -82.386], [35.698, -82.403], [35.654, -82.452], [35.667, -82.475],
			[35.633, -82.497], [35.582, -82.476]], roads = [["Blue Ridge Parkway", 0.5]],
		rewards = ["balloon", "paint_smoky"]},
	{id = "pisgah", name = "Mount Pisgah", state = "NC", miles = 520, lat = 35.403, lon = -82.755,
		region = "blueridge", sight = "Looking Glass Rock shines in the rain", via = [[35.526, -82.513], [35.496, -82.564], [35.5, -82.593], [35.449, -82.645], [35.45, -82.716]], roads = [["Blue Ridge Parkway", 0.5]],
		rewards = ["paint_moonshine"]},
	{id = "cherokee", name = "Cherokee", state = "NC", miles = 582, lat = 35.507, lon = -83.3,
		region = "blueridge", sight = "The end of the Parkway, at milepost 469", via = [[35.315, -82.83], [35.296, -82.917], [35.381, -83.03], [35.423, -83.049], [35.435, -83.034],
			[35.456, -83.143], [35.513, -83.159], [35.529, -83.235]], roads = [["Blue Ridge Parkway", 0.5]],
		rewards = ["paint_moss"]},
	{id = "gatlinburg", name = "Gatlinburg", state = "TN", miles = 617, lat = 35.713, lon = -83.512,
		region = "blueridge", sight = "Over the Great Smoky Mountains at Newfound Gap", via = [[35.542, -83.299], [35.581, -83.346], [35.603, -83.415], [35.588, -83.397], [35.586, -83.404],
			[35.607, -83.436], [35.625, -83.418], [35.645, -83.51], [35.686, -83.536]], roads = [["US 441", 0.5]],
		rewards = ["decal_firefly"]},
	{id = "knoxville", name = "Knoxville", state = "TN", miles = 654, lat = 35.96, lon = -83.92,
		region = "trace", sight = "A gold-glass ball from the World's Fair", via = [[35.768, -83.526], [35.807, -83.577], [35.869, -83.568], [35.848, -83.71], [35.93, -83.9]], roads = [["US 441", 0.5]],
		rewards = ["extra_stick"]},
	{id = "trace_nashville", name = "Nashville", state = "TN", miles = 833, lat = 36.154, lon = -86.788, major = true,
		region = "trace", sight = "Neon honky-tonks on Broadway", via = [[35.869, -84.256], [35.881, -84.349], [35.86, -84.405], [35.913, -84.601], [35.885, -84.685],
			[35.9, -84.79], [35.883, -84.816], [36.044, -85.117], [36.056, -85.176], [36.14, -85.272],
			[36.141, -85.608], [36.126, -85.68], [36.09, -85.725], [36.14, -85.792], [36.18, -85.952],
			[36.167, -86.102], [36.194, -86.244], [36.17, -86.602], [36.141, -86.658]], roads = [["I-40", 0.15], ["I-40", 0.65]],
		rewards = ["suit_rhinestone", "decal_guitar"]},
	{id = "franklin", name = "Franklin", state = "TN", miles = 861, lat = 35.958, lon = -86.989,
		region = "trace", sight = "The northern end of the Natchez Trace", via = [[36.173, -86.801], [36.149, -86.874], [36.086, -86.947], [36.078, -87.021], [36.039, -86.973],
			[35.999, -86.976], [35.978, -86.999]], roads = [["I-40", 0.29], ["Natchez Trace Parkway", 0.87]],
		rewards = ["paint_honkytonk"]},
	{id = "meriwether_lewis", name = "Meriwether Lewis", state = "TN", miles = 911, lat = 35.506, lon = -87.455,
		region = "trace", sight = "A quiet grave on the old Trace", via = [[35.925, -87.014], [35.903, -87.006], [35.84, -87.06], [35.813, -87.183], [35.736, -87.213],
			[35.698, -87.306], [35.663, -87.32], [35.64, -87.38], [35.581, -87.433], [35.535, -87.432]], roads = [["Natchez Trace Parkway", 0.5]],
		rewards = ["hat_coonskin"]},
	{id = "tupelo", name = "Tupelo", state = "MS", miles = 1035, lat = 34.28, lon = -88.734,
		region = "trace", sight = "A little two-room birthplace of a king", via = [[35.446, -87.469], [35.348, -87.572], [35.299, -87.587], [35.249, -87.637], [35.246, -87.688],
			[35.223, -87.716], [35.155, -87.737], [35.049, -87.814], [34.946, -87.826], [34.749, -88.032],
			[34.703, -88.036], [34.658, -88.094], [34.595, -88.242], [34.507, -88.303], [34.508, -88.348],
			[34.408, -88.634], [34.33, -88.711]], roads = [["Natchez Trace Parkway", 0.5]],
		rewards = ["paint_antebellum"]},
	{id = "french_camp", name = "French Camp", state = "MS", miles = 1117, lat = 33.293, lon = -89.403,
		region = "trace", sight = "Sorghum molasses at an old stand", via = [[34.111, -88.856], [33.966, -88.931], [33.931, -88.925], [33.861, -88.954], [33.787, -89.013],
			[33.675, -89.047], [33.373, -89.291], [33.355, -89.34]], roads = [["Natchez Trace Parkway", 0.5]],
		rewards = []},
	{id = "trace_jackson", name = "Jackson", state = "MS", miles = 1205, lat = 32.381, lon = -90.262,
		region = "trace", sight = "Cypress swamp boardwalk by the Trace", via = [[33.169, -89.462], [33.02, -89.597], [32.918, -89.618], [32.852, -89.666], [32.741, -89.689],
			[32.692, -89.719], [32.498, -90.018], [32.427, -90.086], [32.429, -90.18]], roads = [["Natchez Trace Parkway", 0.5]],
		rewards = []},
	{id = "port_gibson", name = "Port Gibson", state = "MS", miles = 1259, lat = 31.945, lon = -90.967,
		region = "trace", sight = "Walking down the Sunken Trace, worn deep by feet", via = [[32.349, -90.348], [32.294, -90.405], [32.277, -90.477], [32.213, -90.572], [32.148, -90.724],
			[32.061, -90.826], [32.006, -90.86], [31.994, -90.93]], roads = [["Natchez Trace Parkway", 0.5]],
		rewards = []},
	{id = "trace_natchez", name = "Natchez", state = "MS", miles = 1299, lat = 31.546, lon = -91.37, major = true,
		region = "trace", sight = "The end of the Trace, high on the bluffs", via = [[31.927, -91], [31.813, -91.082], [31.757, -91.175], [31.693, -91.181], [31.645, -91.212],
			[31.572, -91.294]], roads = [["Natchez Trace Parkway", 0.5]],
		rewards = ["decal_dogwood"]},
]

## Along the Gulf: from New Orleans by the beaches of Mississippi, Alabama and
## the Florida Panhandle, down the Gulf coast of Florida, across the
## Everglades to Miami, and out over the sea on the Overseas Highway to Key West.
const GULF_COAST := [
	{id = "gulf_nola", name = "New Orleans", state = "LA", miles = 0, lat = 29.957, lon = -90.08, major = true,
		region = "gulf", sight = "A green streetcar under the oaks of St. Charles Avenue", rewards = []},
	{id = "bay_st_louis", name = "Bay St. Louis", state = "MS", miles = 58, lat = 30.32, lon = -89.327,
		region = "gulf", sight = "Across the bayous to the Mississippi coast", via = [[29.962, -90.091], [30.002, -90.055], [30.04, -89.9], [30.076, -89.858], [30.065, -89.807],
			[30.094, -89.768], [30.166, -89.739], [30.229, -89.677], [30.24, -89.609], [30.302, -89.507],
			[30.299, -89.4]], roads = [["US 90", 0.5]],
		rewards = ["paint_gulf"]},
	{id = "biloxi", name = "Biloxi", state = "MS", miles = 86, lat = 30.394, lon = -88.892,
		region = "gulf", sight = "Shrimp boats and a lighthouse in the middle of the highway", via = [[30.305, -89.279], [30.374, -89.064]], roads = [["US 90", 0.5]],
		rewards = ["decal_flamingo"]},
	{id = "mobile", name = "Mobile", state = "AL", miles = 148, lat = 30.69, lon = -88.041,
		region = "gulf", sight = "Where Mardi Gras began, under the live oaks", via = [[30.416, -88.806], [30.372, -88.538], [30.472, -88.404], [30.527, -88.199], [30.552, -88.172],
			[30.635, -88.143]], roads = [["US 90", 0.49]],
		rewards = ["hat_panama"]},
	{id = "gulf_shores", name = "Gulf Shores", state = "AL", miles = 197, lat = 30.25, lon = -87.689,
		region = "gulf", sight = "Sugar-white sand and dunes", via = [[30.663, -87.914], [30.537, -87.886], [30.421, -87.886], [30.406, -87.684]], roads = [["US 90", 0.09], ["US 98", 0.48], ["AL 59", 0.89]],
		rewards = ["paint_whitesand"]},
	{id = "pensacola", name = "Pensacola", state = "FL", miles = 231, lat = 30.421, lon = -87.22, major = true,
		region = "gulf", sight = "Blue jets flying over the beach", via = [[30.297, -87.432], [30.349, -87.39]], roads = [["AL 182", 0.16], ["FL 292", 0.73]],
		rewards = ["suit_lifeguard"]},
	{id = "destin", name = "Destin", state = "FL", miles = 278, lat = 30.393, lon = -86.499,
		region = "gulf", sight = "Emerald water off the Panhandle", via = [[30.418, -87.194], [30.357, -87.162], [30.384, -87.104], [30.404, -86.972], [30.412, -86.73]], roads = [["US 98", 0.51]],
		rewards = ["paint_emerald"]},
	{id = "panama_city", name = "Panama City Beach", state = "FL", miles = 324, lat = 30.191, lon = -85.796,
		region = "gulf", sight = "A long beach and a pier at sunset", via = [[30.355, -86.094], [30.275, -86.002]], roads = [["US 98", 0.5]],
		rewards = ["decal_sunset"]},
	{id = "apalachicola", name = "Apalachicola", state = "FL", miles = 393, lat = 29.727, lon = -84.984,
		region = "gulf", sight = "Oysters fresh from the bay", via = [[30.173, -85.593], [30.084, -85.608], [29.886, -85.346], [29.777, -85.297], [29.742, -85.227],
			[29.721, -85.109], [29.714, -85.003]], roads = [["US 98", 0.5]],
		rewards = ["extra_floatie"]},
	{id = "cedar_key", name = "Cedar Key", state = "FL", miles = 600, lat = 29.141, lon = -83.035,
		region = "everglades", sight = "Old fishing village on stilts over the water", via = [[29.737, -84.878], [29.769, -84.799], [29.853, -84.675], [29.853, -84.637], [29.919, -84.52],
			[29.923, -84.405], [29.946, -84.386], [30, -84.398], [30.125, -84.367], [30.156, -84.258],
			[30.184, -84.238], [30.199, -84.185], [30.187, -84.022], [30.144, -83.966], [30.142, -83.772],
			[30.084, -83.665], [30.112, -83.589], [30.025, -83.537], [29.814, -83.347], [29.719, -83.306],
			[29.681, -83.26], [29.61, -83.086], [29.59, -82.925], [29.327, -82.769], [29.203, -82.991]], roads = [["US 98", 0.45]],
		rewards = ["paint_mangrove"]},
	{id = "tampa", name = "Tampa", state = "FL", miles = 729, lat = 27.957, lon = -82.461,
		region = "gulf", sight = "Cuban sandwiches in Ybor City", via = [[29.203, -82.991], [29.327, -82.769], [29.188, -82.683], [29.163, -82.64], [29.091, -82.636],
			[29.022, -82.669], [28.896, -82.585], [28.723, -82.553], [28.605, -82.401], [28.555, -82.394],
			[28.354, -82.505], [28.312, -82.505], [28.227, -82.458]], roads = [["FL 24", 0.08], ["US 98", 0.41], ["US 41", 0.81]],
		rewards = ["suit_guayabera"]},
	{id = "sarasota", name = "Sarasota", state = "FL", miles = 787, lat = 27.329, lon = -82.531,
		region = "gulf", sight = "Over the Sunshine Skyway, high above the bay", via = [[27.92, -82.61], [27.872, -82.664], [27.767, -82.658], [27.755, -82.677], [27.653, -82.676],
			[27.596, -82.635], [27.565, -82.565], [27.418, -82.575]], roads = [["I-275", 0.22], ["US 19", 0.58], ["US 41", 0.85]],
		rewards = ["paint_coral"]},
	{id = "fort_myers", name = "Fort Myers", state = "FL", miles = 858, lat = 26.64, lon = -81.873,
		region = "gulf", sight = "Shells piled up on Sanibel's beaches", via = [[27.269, -82.531], [27.052, -82.409], [27.044, -82.238], [27.007, -82.135], [26.962, -82.071],
			[26.769, -81.931]], roads = [["US 41", 0.5]],
		rewards = ["hat_parrot"]},
	{id = "naples", name = "Naples", state = "FL", miles = 894, lat = 26.141, lon = -81.789,
		region = "gulf", sight = "Gulf sunsets from the pier", via = [[26.524, -81.871], [26.442, -81.811]], roads = [["US 41", 0.5]],
		rewards = ["paint_mango"]},
	{id = "everglades", name = "Everglades City", state = "FL", miles = 925, lat = 25.91, lon = -81.364, major = true,
		region = "everglades", sight = "Airboats skimming over the river of grass", via = [[25.989, -81.585]], roads = [["US 41", 0.5]],
		rewards = ["airboat", "pet_gator"]},
	{id = "miami", name = "Miami", state = "FL", miles = 1001, lat = 25.766, lon = -80.201, major = true,
		region = "gulf", sight = "Pastel hotels and neon on Ocean Drive", via = [[25.878, -81.237], [25.845, -80.921], [25.762, -80.827]], roads = [["US 41", 0.5]],
		rewards = ["paint_artdeco", "decal_palm"]},
	{id = "homestead", name = "Homestead", state = "FL", miles = 1030, lat = 25.467, lon = -80.474,
		region = "everglades", sight = "Fruit stands and the last stop before the Keys", via = [[25.685, -80.313], [25.591, -80.358]], roads = [["US 1", 0.34], ["US 1", 0.83]],
		rewards = ["paint_keylime"]},
	{id = "key_largo", name = "Key Largo", state = "FL", miles = 1059, lat = 25.092, lon = -80.442,
		region = "keys", sight = "Snorkelling over a coral reef", via = [[25.224, -80.431], [25.173, -80.374]], roads = [["US 1", 0.5]],
		rewards = ["extra_snorkel"]},
	{id = "islamorada", name = "Islamorada", state = "FL", miles = 1076, lat = 24.922, lon = -80.631,
		region = "keys", sight = "Tarpon jumping at the dock", via = [[24.961, -80.566]], roads = [["US 1", 0.15], ["US 1", 0.65]],
		rewards = []},
	{id = "marathon", name = "Marathon", state = "FL", miles = 1109, lat = 24.712, lon = -81.091,
		region = "keys", sight = "The Seven Mile Bridge, out over the open sea", via = [[24.837, -80.762], [24.838, -80.797], [24.81, -80.83]], roads = [["US 1", 0.5]],
		rewards = ["paint_sevenmile"]},
	{id = "bahia_honda", name = "Bahia Honda", state = "FL", miles = 1121, lat = 24.662, lon = -81.27,
		region = "keys", sight = "An old railroad bridge with a gap in the middle", roads = [["US 1", 0.5]],
		rewards = []},
	{id = "key_west", name = "Key West", state = "FL", miles = 1157, lat = 24.561, lon = -81.78, major = true,
		region = "keys", sight = "The southernmost point: 90 miles to Cuba", via = [[24.648, -81.329], [24.669, -81.345], [24.666, -81.5]], roads = [["US 1", 0.5]],
		rewards = ["paint_gator"]},
]

## Canyon country: a loop from Las Vegas up into Utah's red rock, through
## Zion, Bryce Canyon, Capitol Reef and Arches, down past the buttes of
## Monument Valley, across the Navajo Nation to the rim of the Grand Canyon,
## and back along old Route 66 to Hoover Dam, just outside Las Vegas.
const SOUTHWEST := [
	{id = "las_vegas", name = "Las Vegas", state = "NV", miles = 0, lat = 36.178, lon = -115.15, major = true,
		region = "desert", sight = "Neon signs blinking all along the Strip", rewards = []},
	{id = "st_george", name = "St. George", state = "UT", miles = 117, lat = 37.094, lon = -113.569,
		region = "redrock", sight = "Red cliffs rising over the town", via = [[36.264, -115.072], [36.329, -114.925], [36.468, -114.828], [36.581, -114.656], [36.663, -114.571],
			[36.671, -114.521], [36.743, -114.424], [36.761, -114.363], [36.779, -114.262], [36.765, -114.171],
			[36.831, -114.008], [36.917, -113.876], [36.915, -113.836], [36.955, -113.796], [36.99, -113.628]], roads = [["I-15", 0.5]],
		rewards = ["paint_slickrock"]},
	{id = "zion", name = "Zion", state = "UT", miles = 158, lat = 37.192, lon = -112.994, major = true,
		region = "redrock", sight = "Sandstone cliffs towering over the Virgin River", via = [[37.168, -113.454], [37.177, -113.285], [37.227, -113.256], [37.161, -113.053], [37.161, -113.018]], roads = [["I-15", 0.1], ["UT 9", 0.61]],
		rewards = ["hat_sunhat", "paint_zion"]},
	{id = "bryce", name = "Bryce Canyon", state = "UT", miles = 240, lat = 37.692, lon = -112.152,
		region = "redrock", sight = "An amphitheatre full of orange hoodoos", via = [[37.218, -112.976], [37.216, -112.919], [37.262, -112.789], [37.221, -112.712], [37.223, -112.681],
			[37.307, -112.599], [37.373, -112.595], [37.425, -112.539], [37.612, -112.467], [37.678, -112.401],
			[37.75, -112.377], [37.745, -112.302]], roads = [["UT 9", 0.15], ["US 89", 0.57], ["UT 12", 0.92]],
		rewards = ["paint_hoodoo"]},
	{id = "escalante", name = "Escalante", state = "UT", miles = 286, lat = 37.77, lon = -111.6,
		region = "redrock", sight = "Slot canyons in the Grand Staircase", via = [[37.684, -112.115], [37.651, -112.082], [37.57, -112.056], [37.559, -112.019], [37.563, -111.992],
			[37.602, -111.967], [37.592, -111.929], [37.624, -111.853], [37.726, -111.774], [37.772, -111.658]], roads = [["UT 12", 0.5]],
		rewards = ["decal_lizard"]},
	{id = "boulder", name = "Boulder", state = "UT", miles = 313, lat = 37.91, lon = -111.424,
		region = "redrock", sight = "Along the Hogback, with a drop on both sides of the road", via = [[37.727, -111.527], [37.749, -111.49], [37.743, -111.447], [37.805, -111.401], [37.881, -111.457]], roads = [["UT 12", 0.5]],
		rewards = ["paint_sage"]},
	{id = "capitol_reef", name = "Capitol Reef", state = "UT", miles = 359, lat = 38.292, lon = -111.261,
		region = "redrock", sight = "Apple orchards under the Waterpocket Fold", via = [[37.994, -111.43], [38.014, -111.359], [38.054, -111.325], [38.092, -111.346], [38.119, -111.326],
			[38.188, -111.353], [38.222, -111.343], [38.24, -111.376], [38.27, -111.376], [38.299, -111.402],
			[38.326, -111.358]], roads = [["UT 12", 0.39], ["UT 24", 0.89]],
		rewards = ["paint_orchard"]},
	{id = "hanksville", name = "Hanksville", state = "UT", miles = 396, lat = 38.374, lon = -110.71,
		region = "redrock", sight = "Rocks like goblins in Goblin Valley", via = [[38.268, -111.077], [38.283, -111.049], [38.333, -111.029], [38.366, -110.91]], roads = [["UT 24", 0.5]],
		rewards = ["extra_map"]},
	{id = "green_river_ut", name = "Green River", state = "UT", miles = 452, lat = 38.991, lon = -110.177,
		region = "redrock", sight = "Melon stands by the river", via = [[38.435, -110.69], [38.67, -110.542], [38.872, -110.36], [38.92, -110.375]], roads = [["UT 24", 0.39], ["I-70", 0.9]],
		rewards = ["paint_juniper"]},
	{id = "arches", name = "Arches", state = "UT", miles = 500, lat = 38.611, lon = -109.609, major = true,
		region = "redrock", sight = "Delicate Arch glowing at sunset", via = [[38.926, -110.001], [38.942, -109.817], [38.869, -109.81], [38.742, -109.736], [38.635, -109.662]], roads = [["I-70", 0.22], ["US 191", 0.72]],
		rewards = ["decal_arch"]},
	{id = "moab", name = "Moab", state = "UT", miles = 505, lat = 38.57, lon = -109.551,
		region = "redrock", sight = "Four-by-fours crawling over the slickrock", via = [[38.606, -109.58]], roads = [["US 191", 0.5]],
		rewards = ["offroad"]},
	{id = "monticello", name = "Monticello", state = "UT", miles = 559, lat = 37.87, lon = -109.343,
		region = "redrock", sight = "Snow on the Abajo Mountains", via = [[38.441, -109.43], [38.382, -109.456], [38.325, -109.427], [38.281, -109.372], [38.182, -109.382],
			[38.052, -109.342], [37.968, -109.357]], roads = [["US 191", 0.5]],
		rewards = ["suit_ranger"]},
	{id = "bluff", name = "Bluff", state = "UT", miles = 605, lat = 37.283, lon = -109.552,
		region = "redrock", sight = "Cottonwoods along the San Juan River", via = [[37.792, -109.341], [37.758, -109.397], [37.666, -109.433], [37.625, -109.478], [37.516, -109.494],
			[37.446, -109.467]], roads = [["US 191", 0.5]],
		rewards = ["paint_turquoise"]},
	{id = "mexican_hat", name = "Mexican Hat", state = "UT", miles = 629, lat = 37.149, lon = -109.86,
		region = "redrock", sight = "A rock balanced like a big sombrero", via = [[37.26, -109.672], [37.285, -109.696], [37.236, -109.813], [37.198, -109.864]], roads = [["US 191", 0.09], ["US 163", 0.59]],
		rewards = []},
	{id = "monument_valley", name = "Monument Valley", state = "UT", miles = 649, lat = 37.01, lon = -110.171, major = true,
		region = "redrock", sight = "Buttes and mesas rising out of the sand", roads = [["US 163", 0.5]],
		rewards = ["hat_bandana", "paint_monument"]},
	{id = "kayenta", name = "Kayenta", state = "AZ", miles = 672, lat = 36.726, lon = -110.255,
		region = "redrock", sight = "Navajo Nation country, wide and quiet", via = [[36.854, -110.271], [36.82, -110.235], [36.752, -110.226]], roads = [["US 163", 0.5]],
		rewards = ["suit_poncho"]},
	{id = "tuba_city", name = "Tuba City", state = "AZ", miles = 745, lat = 36.119, lon = -111.229,
		region = "redrock", sight = "Dinosaur tracks pressed in the rock", via = [[36.708, -110.247], [36.694, -110.362], [36.662, -110.418], [36.613, -110.471], [36.572, -110.479],
			[36.477, -110.654], [36.392, -110.879], [36.327, -110.928], [36.271, -111.015], [36.167, -111.092]], roads = [["US 160", 0.51]],
		rewards = []},
	{id = "cameron", name = "Cameron", state = "AZ", miles = 769, lat = 35.871, lon = -111.413,
		region = "redrock", sight = "A trading post by the Little Colorado gorge", via = [[36.076, -111.392]], roads = [["US 160", 0.21], ["US 89", 0.71]],
		rewards = ["extra_bolo"]},
	{id = "desert_view", name = "Desert View", state = "AZ", miles = 802, lat = 36.039, lon = -111.83,
		region = "canyon", sight = "A stone watchtower on the canyon's rim", via = [[35.855, -111.425], [35.859, -111.478], [35.919, -111.57], [35.939, -111.664], [35.924, -111.759]], roads = [["AZ 64", 0.52]],
		rewards = ["paint_dusk"]},
	{id = "grand_canyon", name = "Grand Canyon", state = "AZ", miles = 824, lat = 36.043, lon = -112.12, major = true,
		region = "canyon", sight = "A mile deep, glowing red in the setting sun", via = [[35.968, -111.972], [36.012, -112.065], [36.046, -112.085]], roads = [["AZ 64", 0.5]],
		rewards = ["paint_rimrock", "decal_milkyway"]},
	{id = "sw_williams", name = "Williams", state = "AZ", miles = 881, lat = 35.25, lon = -112.19,
		region = "canyon", sight = "A steam train back from the canyon, under the pines", via = [[35.711, -112.131], [35.477, -112.178], [35.345, -112.166], [35.294, -112.141], [35.259, -112.152]], roads = [["AZ 64", 0.48]],
		rewards = ["paint_ponderosa"]},
	{id = "sw_seligman", name = "Seligman", state = "AZ", miles = 923, lat = 35.327, lon = -112.877,
		region = "desert", sight = "Back on old Route 66, past the soda fountains", via = [[35.22, -112.282], [35.221, -112.543]], roads = [["Historic 66", 0.5]],
		rewards = ["paint_mother_road"]},
	{id = "sw_kingman", name = "Kingman", state = "AZ", miles = 1010, lat = 35.188, lon = -114.051,
		region = "desert", sight = "Milkshakes at a chrome diner", via = [[35.346, -112.962], [35.382, -112.987], [35.525, -113.214], [35.554, -113.378], [35.451, -113.632],
			[35.362, -113.688], [35.415, -113.82]], roads = [["Historic 66", 0.5]],
		rewards = ["paint_diner"]},
	{id = "hoover_dam", name = "Hoover Dam", state = "NV", miles = 1079, lat = 36.006, lon = -114.726, major = true,
		region = "desert", sight = "A wall of concrete holding back Lake Mead, a short hop from Las Vegas", via = [[35.242, -114.147], [35.679, -114.465], [35.784, -114.52], [35.863, -114.602], [35.95, -114.648]], roads = [["US 93", 0.51]],
		rewards = ["paint_lakemead"]},
]

## The New England coast: from New York City along Long Island Sound to
## Mystic and Newport, round Cape Cod to Plymouth and Boston, up past
## Gloucester's fishing harbour to Maine, and along US 1 by the lighthouses
## and lobster boats to Bar Harbor and the top of Cadillac Mountain in Acadia.
const NEW_ENGLAND := [
	{id = "philadelphia", name = "Philadelphia", state = "PA", miles = 0, lat = 39.948, lon = -75.142, major = true,
		region = "newengland", sight = "The Liberty Bell and Independence Hall", rewards = []},
	{id = "ne_nyc", name = "New York City", state = "NY", miles = 89, lat = 40.783, lon = -74.035, major = true,
		region = "seacoast", sight = "Yellow cabs under the lights of Times Square", via = [[40.008, -75.072], [40.109, -74.893], [40.165, -74.9], [40.192, -74.882], [40.211, -74.763],
			[40.452, -74.491], [40.468, -74.436], [40.56, -74.304], [40.707, -74.181], [40.74, -74.065]], roads = [["I-95", 0.1], ["US 1", 0.5], ["US 1", 0.86]],
		rewards = ["paint_libertybell"]},
	{id = "new_haven", name = "New Haven", state = "CT", miles = 165, lat = 41.301, lon = -72.924,
		region = "seacoast", sight = "Thin, smoky pizza from a coal oven", via = [[40.858, -73.981], [40.844, -73.903], [40.862, -73.891], [40.857, -73.869], [41.018, -73.634],
			[41.074, -73.468], [41.106, -73.424], [41.175, -73.152]],
		roads = [["US 1", 0.18], ["I-95", 0.59], ["US 1", 0.91]],
		rewards = ["paint_clam"]},
	{id = "mystic", name = "Mystic", state = "CT", miles = 219, lat = 41.354, lon = -71.966,
		region = "seacoast", sight = "Tall ships tied up at the old seaport", via = [[41.282, -72.865], [41.297, -72.751], [41.29, -72.42], [41.323, -72.331], [41.325, -72.25],
			[41.375, -72.193], [41.364, -72.069], [41.346, -72.049]],
		roads = [["I-95", 0.31], ["I-95", 0.71], ["US 1", 0.92]],
		rewards = ["decal_anchor"]},
	{id = "ne_newport", name = "Newport", state = "RI", miles = 265, lat = 41.503, lon = -71.315, major = true,
		region = "seacoast", sight = "Grand old mansions along the Cliff Walk", via = [[41.342, -71.935], [41.378, -71.832], [41.355, -71.803], [41.348, -71.743], [41.385, -71.66],
			[41.399, -71.544], [41.452, -71.47], [41.531, -71.462], [41.526, -71.372], [41.508, -71.364]],
		roads = [["US 1", 0.37], ["RI 138", 0.9]],
		rewards = ["suit_cableknit", "paint_nantucket"]},
	{id = "providence", name = "Providence", state = "RI", miles = 296, lat = 41.811, lon = -71.354,
		region = "newengland", sight = "Fires burning on the rivers downtown", via = [[41.632, -71.254], [41.734, -71.283], [41.754, -71.325], [41.795, -71.329]],
		roads = [["RI 114", 0.49]],
		rewards = ["paint_seasmoke"]},
	{id = "hyannis", name = "Hyannis", state = "MA", miles = 368, lat = 41.687, lon = -70.291,
		region = "seacoast", sight = "Dunes and beach roses on Cape Cod", via = [[41.767, -71.24], [41.683, -71.134], [41.658, -71.058], [41.667, -70.837], [41.759, -70.729],
			[41.746, -70.618], [41.782, -70.545], [41.742, -70.507], [41.686, -70.365]],
		roads = [["I-195", 0.27], ["US 6", 0.77]],
		rewards = ["paint_shingle"]},
	{id = "plymouth", name = "Plymouth", state = "MA", miles = 398, lat = 41.95, lon = -70.679,
		region = "seacoast", sight = "An old sailing ship in the harbour, like the Mayflower", via = [[41.685, -70.362], [41.743, -70.509], [41.767, -70.543], [41.826, -70.559], [41.919, -70.623]],
		roads = [["US 6", 0.27], ["MA 3", 0.77]],
		rewards = []},
	{id = "ne_boston", name = "Boston", state = "MA", miles = 438, lat = 42.362, lon = -71.055, major = true,
		region = "newengland", sight = "Following the red line of the Freedom Trail", via = [[41.983, -70.716], [42.063, -70.727], [42.099, -70.754], [42.229, -71.02], [42.273, -71.05]],
		roads = [["MA 3", 0.37], ["US 1", 0.87]],
		rewards = ["paint_cranberry"]},
	{id = "salem", name = "Salem", state = "MA", miles = 453, lat = 42.519, lon = -70.893,
		region = "seacoast", sight = "Old sea captains' houses and spooky stories", via = [[42.454, -70.961], [42.483, -70.901]],
		roads = [["MA 1A", 0.14], ["MA 1A", 0.63]],
		rewards = []},
	{id = "gloucester", name = "Gloucester", state = "MA", miles = 469, lat = 42.614, lon = -70.659,
		region = "seacoast", sight = "The fisherman's statue looking out to sea", via = [[42.55, -70.869], [42.58, -70.721]],
		roads = [["MA 127", 0.56]],
		rewards = ["suit_bibs"]},
	{id = "portsmouth", name = "Portsmouth", state = "NH", miles = 525, lat = 43.071, lon = -70.762,
		region = "seacoast", sight = "Tugboats on the swift Piscataqua River", via = [[42.626, -70.705], [42.591, -70.759], [42.576, -70.892], [42.604, -70.888], [42.636, -70.844],
			[42.676, -70.835], [42.71, -70.883], [42.774, -70.84], [42.81, -70.877], [42.842, -70.86],
			[42.893, -70.873], [42.934, -70.838], [42.98, -70.834]],
		roads = [["MA 128", 0.14], ["MA 1A", 0.45], ["US 1", 0.82]],
		rewards = ["paint_buoy"]},
	{id = "ogunquit", name = "Ogunquit", state = "ME", miles = 541, lat = 43.249, lon = -70.6,
		region = "seacoast", sight = "A clifftop path along the Marginal Way", via = [[43.106, -70.741], [43.183, -70.625]],
		roads = [["US 1", 0.5]],
		rewards = ["extra_buoy"]},
	{id = "portland_me", name = "Portland", state = "ME", miles = 576, lat = 43.664, lon = -70.264, major = true,
		region = "seacoast", sight = "Portland Head Light on its rocky point", via = [[43.322, -70.581], [43.464, -70.49], [43.563, -70.398], [43.593, -70.329]],
		roads = [["US 1", 0.5]],
		rewards = ["lobsterboat", "decal_lighthouse"]},
	{id = "freeport", name = "Freeport", state = "ME", miles = 592, lat = 43.857, lon = -70.103,
		region = "newengland", sight = "Shops open all night in a little white town", via = [[43.8, -70.187]],
		roads = [["US 1", 0.5]],
		rewards = ["paint_pinetree"]},
	{id = "wiscasset", name = "Wiscasset", state = "ME", miles = 620, lat = 44.003, lon = -69.666,
		region = "seacoast", sight = "A line for lobster rolls by the bridge", via = [[43.897, -70.067], [43.911, -70.027], [43.912, -69.803]],
		roads = [["US 1", 0.5]],
		rewards = ["hat_lobster", "paint_lobster"]},
	{id = "camden", name = "Camden", state = "ME", miles = 661, lat = 44.209, lon = -69.065,
		region = "seacoast", sight = "Windjammers in the harbour under the hills", via = [[44.002, -69.615], [44.045, -69.51], [44.103, -69.444], [44.12, -69.278], [44.076, -69.2],
			[44.102, -69.109]],
		roads = [["US 1", 0.5]],
		rewards = []},
	{id = "bucksport", name = "Bucksport", state = "ME", miles = 697, lat = 44.571, lon = -68.788,
		region = "newengland", sight = "Up the tower of the Penobscot Narrows Bridge", via = [[44.297, -69.007], [44.332, -68.957], [44.407, -68.991], [44.429, -69.021], [44.436, -68.943],
			[44.498, -68.832]],
		roads = [["US 1", 0.5]],
		rewards = ["hat_puffin"]},
	{id = "bar_harbor", name = "Bar Harbor", state = "ME", miles = 736, lat = 44.387, lon = -68.204,
		region = "seacoast", sight = "Whale-watching boats heading out to sea", via = [[44.543, -68.42], [44.483, -68.366], [44.422, -68.364], [44.429, -68.255]],
		roads = [["US 1", 0.26], ["ME 3", 0.76]],
		rewards = ["decal_whale", "paint_blueberry", "pet_puffin"]},
	{id = "acadia", name = "Acadia", state = "ME", miles = 745, lat = 44.353, lon = -68.225, major = true,
		region = "seacoast", sight = "The first sunrise in the country, from Cadillac Mountain", via = [[44.372, -68.197], [44.36, -68.205], [44.377, -68.219], [44.369, -68.238]],
		roads = [["Park Loop Road", 0.44], ["Cadillac Summit Road", 0.81]],
		rewards = ["paint_cadillac", "extra_blueberries"]},
]

## The trips, in their usual order. `bounds` are the map's edges in
## degrees [west, east, north, south]; `lon_scale` is how much narrower a
## degree of longitude is than one of latitude there; `shield` is the road
## sign on the map and `sign` the one by the road (scripts/scenery.gd); `seas` are the names to write on the water, [text, [lat, lon]].
const COLORADO := [
	{id = "co_denver", name = "Denver", state = "CO", miles = 0, lat = 39.74, lon = -104.985, major = true,
		region = "frontrange", sight = "The Mile High City, the mountains lined up to the west", rewards = []},
	{id = "co_boulder", name = "Boulder", state = "CO", miles = 29, lat = 40.015, lon = -105.271,
		region = "frontrange", sight = "The Flatirons leaning up over the town", via = [[39.747, -105.018], [39.773, -104.99], [39.83, -104.983], [39.841, -105.038], [39.915, -105.092]],
		roads = [["I-25", 0.18], ["US 36", 0.65]],
		rewards = ["paint_flatiron"]},
	{id = "estes_park", name = "Estes Park", state = "CO", miles = 66, lat = 40.377, lon = -105.522,
		region = "aspens", sight = "Elk grazing on the lawns, right in town", via = [[40.049, -105.259], [40.074, -105.285], [40.149, -105.282], [40.212, -105.249], [40.248, -105.288],
			[40.238, -105.326], [40.35, -105.441]], roads = [["US 36", 0.5]],
		rewards = ["hat_ski"]},
	{id = "trail_ridge", name = "Trail Ridge Road", state = "CO", miles = 89, lat = 40.441, lon = -105.756, major = true,
		region = "alpine", sight = "Above the trees at 12,000 feet, on the tundra", via = [[40.366, -105.584], [40.4, -105.644], [40.397, -105.651], [40.398, -105.644], [40.393, -105.634],
			[40.387, -105.631], [40.389, -105.675], [40.402, -105.667], [40.393, -105.708], [40.433, -105.768]], roads = [["US 36", 0.14], ["US 34", 0.64]],
		rewards = ["decal_columbine", "paint_tundra", "pet_marmot"]},
	{id = "grand_lake", name = "Grand Lake", state = "CO", miles = 111, lat = 40.252, lon = -105.835,
		region = "aspens", sight = "Boardwalks and a deep, cold mountain lake", via = [[40.399, -105.831], [40.41, -105.838], [40.417, -105.848], [40.339, -105.858]], roads = [["US 34", 0.5]],
		rewards = ["paint_lakeblue"]},
	{id = "winter_park", name = "Winter Park", state = "CO", miles = 147, lat = 39.892, lon = -105.761,
		region = "aspens", sight = "Ski runs cut down through the pines", via = [[40.174, -105.9], [40.125, -105.898], [40.09, -105.958], [40.067, -105.925], [40.014, -105.939],
			[39.99, -105.832]], roads = [["US 34", 0.21], ["US 40", 0.71]],
		rewards = ["suit_puffer"]},
	{id = "georgetown", name = "Georgetown", state = "CO", miles = 178, lat = 39.711, lon = -105.697,
		region = "aspens", sight = "A little steam train loops over its high bridge", via = [[39.867, -105.75], [39.827, -105.758], [39.83, -105.76], [39.843, -105.756], [39.845, -105.757],
			[39.784, -105.784], [39.77, -105.816], [39.762, -105.646], [39.742, -105.684]], roads = [["US 40", 0.42], ["I-70", 0.92]],
		rewards = ["train", "paint_boiler"]},
	{id = "vail", name = "Vail", state = "CO", miles = 229, lat = 39.643, lon = -106.373,
		region = "aspens", sight = "Over Vail Pass to an alpine-style village", via = [[39.694, -105.728], [39.701, -105.863], [39.644, -106.036], [39.563, -106.129], [39.506, -106.144],
			[39.501, -106.164], [39.517, -106.212], [39.628, -106.28], [39.647, -106.314]], roads = [["I-70", 0.24], ["I-70", 0.75]],
		rewards = ["extra_skis", "paint_powder"]},
	{id = "leadville", name = "Leadville", state = "CO", miles = 267, lat = 39.251, lon = -106.293, major = true,
		region = "alpine", sight = "Cloud City, the highest town around, under Mount Elbert", via = [[39.608, -106.45], [39.574, -106.408], [39.474, -106.362], [39.456, -106.333], [39.366, -106.308],
			[39.321, -106.336]], roads = [["I-70", 0.07], ["US 24", 0.57]],
		rewards = ["hat_marmot", "paint_cloudcity"]},
	{id = "buena_vista", name = "Buena Vista", state = "CO", miles = 301, lat = 38.842, lon = -106.133,
		region = "aspens", sight = "Rafts on the Arkansas below the Collegiate Peaks", via = [[39.222, -106.349], [39.132, -106.317]], roads = [["US 24", 0.5]],
		rewards = ["paint_aspen", "decal_aspen"]},
	{id = "salida", name = "Salida", state = "CO", miles = 325, lat = 38.538, lon = -105.994,
		region = "aspens", sight = "A river town with hot springs", via = [[38.783, -106.114], [38.753, -106.082], [38.678, -106.092], [38.619, -106.079]], roads = [["US 285", 0.39], ["CO 291", 0.84]],
		rewards = ["decal_elk"]},
	{id = "great_sand_dunes", name = "Great Sand Dunes", state = "CO", miles = 415, lat = 37.666, lon = -105.582, major = true,
		region = "sanddunes", sight = "The tallest dunes in North America, at the foot of the mountains", via = [[38.524, -105.985], [38.515, -106.077], [38.448, -106.107], [38.243, -105.946], [37.663, -105.871]], roads = [["US 285", 0.21], ["CO 17", 0.56], ["Lane 6 North", 0.85]],
		rewards = ["extra_sandboard", "paint_duneshadow"]},
	{id = "alamosa", name = "Alamosa", state = "CO", miles = 449, lat = 37.468, lon = -105.87,
		region = "sanddunes", sight = "Potato fields and sandhill cranes in the San Luis Valley", via = [[37.619, -105.601], [37.475, -105.602]], roads = [["CO 150", 0.28], ["US 160", 0.77]],
		rewards = ["paint_sangre"]},
	{id = "walsenburg", name = "Walsenburg", state = "CO", miles = 521, lat = 37.623, lon = -104.78,
		region = "frontrange", sight = "Over La Veta Pass, the Spanish Peaks standing alone", via = [[37.475, -105.588], [37.436, -105.519], [37.428, -105.414], [37.517, -105.302], [37.578, -105.271],
			[37.617, -105.198], [37.574, -105.169], [37.541, -105.067], [37.552, -104.955]], roads = [["US 160", 0.51]],
		rewards = []},
	{id = "pueblo", name = "Pueblo", state = "CO", miles = 571, lat = 38.254, lon = -104.609,
		region = "frontrange", sight = "Green chiles roasting by the road", via = [[37.615, -104.758], [37.753, -104.836], [37.911, -104.829], [38.172, -104.636]], roads = [["I-25", 0.51]],
		rewards = ["paint_chile"]},
	{id = "colorado_springs", name = "Colorado Springs", state = "CO", miles = 615, lat = 38.822, lon = -104.836,
		region = "frontrange", sight = "The red rocks of the Garden of the Gods", via = [[38.364, -104.621], [38.448, -104.606], [38.518, -104.63], [38.721, -104.73]], roads = [["I-25", 0.51]],
		rewards = ["paint_gardengods"]},
	{id = "pikes_peak", name = "Pikes Peak", state = "CO", miles = 645, lat = 38.84, lon = -105.044, major = true,
		region = "alpine", sight = "The summit at 14,115 feet, the plains spread out below", via = [[38.923, -105.027], [38.887, -105.073]], roads = [["US 24", 0.19], ["Pikes Peak Highway", 0.68]],
		rewards = ["paint_alpenglow"]},
]

## The Cascade volcanoes: from Seattle by Tacoma up to the meadows of Mount
## Rainier, into the blast zone of Mount St. Helens, down to Portland and up
## the Columbia River Gorge past Multnomah Falls, round Mount Hood to
## Timberline Lodge, out into the high desert by Smith Rock and Bend, and
## down to the rim of Crater Lake.
const CASCADES := [
	{id = "cv_seattle", name = "Seattle", state = "WA", miles = 0, lat = 47.607, lon = -122.33, major = true,
		region = "cascades", sight = "Green-and-white ferries crossing Elliott Bay", rewards = []},
	{id = "tacoma", name = "Tacoma", state = "WA", miles = 32, lat = 47.233, lon = -122.43,
		region = "cascades", sight = "Glass art glowing in the old port", via = [[47.558, -122.321], [47.49, -122.264], [47.433, -122.27], [47.408, -122.292], [47.322, -122.295],
			[47.243, -122.336]], roads = [["I-5", 0.49]],
		rewards = ["ferry", "paint_sound", "decal_orca"]},
	{id = "paradise", name = "Paradise", state = "WA", miles = 104, lat = 46.785, lon = -121.735, major = true,
		region = "meadows", sight = "Wildflower meadows under the glaciers of Mount Rainier", via = [[47.084, -122.435], [47.02, -122.369], [46.89, -122.359], [46.865, -122.346], [46.857, -122.303],
			[46.834, -122.32], [46.8, -122.29], [46.763, -122.192], [46.755, -121.95], [46.731, -121.833],
			[46.777, -121.788]], roads = [["WA 7", 0.29], ["WA 706", 0.66], ["Paradise", 0.92]],
		rewards = ["paint_rainier", "paint_lupine"]},
	{id = "morton", name = "Morton", state = "WA", miles = 152, lat = 46.558, lon = -122.275,
		region = "cascades", sight = "Log trucks rolling through a logging town", via = [[46.77, -121.773], [46.782, -121.763], [46.781, -121.78], [46.777, -121.788], [46.731, -121.833],
			[46.755, -121.95], [46.763, -122.192], [46.725, -122.219], [46.704, -122.199], [46.652, -122.201]], roads = [["Paradise", 0.12], ["WA 706", 0.51], ["WA 7", 0.83]],
		rewards = ["hat_bigfoot"]},
	{id = "castle_rock", name = "Castle Rock", state = "WA", miles = 203, lat = 46.281, lon = -122.901,
		region = "cascades", sight = "The road up toward the mountain that blew its top", via = [[46.533, -122.387], [46.536, -122.546], [46.513, -122.576], [46.533, -122.614], [46.532, -122.746],
			[46.544, -122.8], [46.544, -122.832], [46.547, -122.869], [46.547, -122.874], [46.547, -122.874],
			[46.547, -122.876], [46.547, -122.877], [46.547, -122.878], [46.547, -122.878], [46.548, -122.878],
			[46.548, -122.877], [46.547, -122.877], [46.546, -122.877], [46.545, -122.877], [46.496, -122.877],
			[46.494, -122.877], [46.409, -122.89], [46.318, -122.915]], roads = [["US 12", 0.32], ["I-5", 0.81]],
		rewards = ["extra_coffee"]},
	{id = "johnston_ridge", name = "Mount St. Helens", state = "WA", miles = 254, lat = 46.277, lon = -122.217, major = true,
		region = "meadows", sight = "Into the blast zone, the crater open to the north", via = [[46.306, -122.884], [46.297, -122.807], [46.325, -122.732], [46.36, -122.694], [46.356, -122.65],
			[46.379, -122.601], [46.364, -122.592], [46.369, -122.541], [46.328, -122.488], [46.31, -122.353],
			[46.293, -122.347], [46.312, -122.282], [46.283, -122.26], [46.29, -122.219], [46.282, -122.195],
			[46.278, -122.23]], roads = [["WA 504", 0.5]],
		rewards = ["decal_volcano", "paint_ash"]},
	{id = "cv_portland", name = "Portland", state = "OR", miles = 362, lat = 45.53, lon = -122.665,
		region = "cascades", sight = "Roses in bloom and food carts on every corner", via = [[46.278, -122.23], [46.282, -122.195], [46.283, -122.26], [46.312, -122.282], [46.293, -122.347],
			[46.31, -122.353], [46.328, -122.488], [46.369, -122.541], [46.364, -122.592], [46.379, -122.601],
			[46.356, -122.65], [46.36, -122.694], [46.325, -122.732], [46.297, -122.806], [46.306, -122.882],
			[46.284, -122.904], [46.253, -122.884], [46.13, -122.899], [46, -122.843], [45.87, -122.709],
			[45.795, -122.677], [45.712, -122.653], [45.597, -122.685]], roads = [["WA 504", 0.24], ["I-5", 0.74]],
		rewards = ["paint_rose"]},
	{id = "multnomah_falls", name = "Multnomah Falls", state = "OR", miles = 392, lat = 45.578, lon = -122.117, major = true,
		region = "gorge", sight = "A waterfall over 600 feet tall, with a little stone bridge across it", via = [[45.532, -122.569], [45.547, -122.551], [45.542, -122.257]], roads = [["I-84", 0.45]],
		rewards = ["paint_gorge", "decal_salmon"]},
	{id = "hood_river", name = "Hood River", state = "OR", miles = 424, lat = 45.712, lon = -121.516,
		region = "gorge", sight = "Windsurfers flying across the Columbia", via = [[45.639, -121.933], [45.696, -121.83], [45.687, -121.707]], roads = [["Historic Columbia River Highway", 0.06], ["I-84", 0.56]],
		rewards = ["paint_pear"]},
	{id = "timberline", name = "Timberline Lodge", state = "OR", miles = 472, lat = 45.284, lon = -121.714, major = true,
		region = "meadows", sight = "A great stone-and-timber lodge high on Mount Hood", via = [[45.71, -121.502], [45.631, -121.513], [45.555, -121.568], [45.474, -121.561], [45.45, -121.583],
			[45.341, -121.57], [45.313, -121.661], [45.284, -121.676]], roads = [["OR 35", 0.43]],
		rewards = ["extra_iceaxe", "paint_hood"]},
	{id = "madras", name = "Madras", state = "OR", miles = 539, lat = 44.633, lon = -121.13,
		region = "highdesert", sight = "Out of the trees into the high desert", via = [[45.209, -121.699], [45.159, -121.662], [45.107, -121.559], [45.055, -121.513], [45.022, -121.513],
			[44.963, -121.465], [44.867, -121.424], [44.786, -121.321], [44.76, -121.227], [44.719, -121.228],
			[44.721, -121.177]], roads = [["US 26", 0.54]],
		rewards = []},
	{id = "smith_rock", name = "Smith Rock", state = "OR", miles = 564, lat = 44.352, lon = -121.179,
		region = "highdesert", sight = "Climbers on towering walls of orange rock", via = [[44.462, -121.199]], roads = [["US 97", 0.46]],
		rewards = ["paint_smithrock"]},
	{id = "bend", name = "Bend", state = "OR", miles = 590, lat = 44.058, lon = -121.307,
		region = "highdesert", sight = "Floating the river through town, ponderosas all around", via = [[44.273, -121.17], [44.116, -121.291]], roads = [["US 97", 0.58]],
		rewards = ["paint_highdesert"]},
	{id = "lava_butte", name = "Lava Butte", state = "OR", miles = 601, lat = 43.91, lon = -121.353,
		region = "highdesert", sight = "Up a cinder cone, black lava all around", via = [[43.976, -121.346]], roads = [["US 97", 0.6]],
		rewards = ["paint_obsidian"]},
	{id = "crater_lake", name = "Crater Lake", state = "OR", miles = 695, lat = 42.91, lon = -122.149, major = true,
		region = "meadows", sight = "The deepest, bluest lake in the country, in a sunken volcano", via = [[43.851, -121.415], [43.701, -121.478], [43.445, -121.708], [43.313, -121.768], [43.233, -121.79],
			[43.187, -121.781], [43.081, -121.825], [43.089, -122.116], [43.028, -122.119], [42.942, -122.181]], roads = [["US 97", 0.34], ["OR 138", 0.76]],
		rewards = ["paint_craterlake"]},
]

## Texas: San Antonio up into the Hill Country (New Braunfels, Wimberley,
## Austin, Fredericksburg, Enchanted Rock, Llano), then west on I-10 into the Trans-Pecos
## (Fort Davis, Marfa, Alpine) and down to Big Bend.
const HILL_COUNTRY := [
	{id = "tx_san_antonio", name = "San Antonio", state = "TX", miles = 0, lat = 29.436, lon = -98.494, major = true,
		region = "hillcountry", sight = "The Alamo and the River Walk under the cypress trees", rewards = []},
	{id = "new_braunfels", name = "New Braunfels", state = "TX", miles = 31, lat = 29.69, lon = -98.115,
		region = "hillcountry", sight = "Tubing down the cool, clear Comal River", via = [[29.453, -98.416], [29.535, -98.388]],
		roads = [["I-35", 0.51]],
		rewards = ["tube", "paint_comal"]},
	{id = "wimberley", name = "Wimberley", state = "TX", miles = 62, lat = 29.997, lon = -98.098,
		region = "hillcountry", sight = "Jumping into Jacob's Well, a spring in the creek bed", via = [[29.857, -97.953], [29.902, -97.987], [29.942, -98.092]],
		roads = [["I-35", 0.24]],
		rewards = ["paint_jacobswell"]},
	{id = "tx_austin", name = "Austin", state = "TX", miles = 101, lat = 30.264, lon = -97.735, major = true,
		region = "hillcountry", sight = "Live music, and a million bats flying out from under the bridge at dusk", via = [[30.192, -98.087], [30.197, -97.997], [30.235, -97.912], [30.217, -97.752]],
		roads = [["Ranch Road 12", 0.18], ["US 290", 0.51], ["US 290", 0.79]],
		rewards = ["decal_bat", "paint_capitol"]},
	{id = "johnson_city", name = "Johnson City", state = "TX", miles = 151, lat = 30.277, lon = -98.411,
		region = "hillcountry", sight = "Pedernales Falls tumbling over limestone ledges", via = [[30.217, -97.752], [30.235, -97.912], [30.197, -97.999], [30.207, -98.142], [30.192, -98.23],
			[30.211, -98.28], [30.202, -98.375]],
		roads = [["US 290", 0.17], ["US 290", 0.64]],
		rewards = ["paint_pedernales"]},
	{id = "fredericksburg", name = "Fredericksburg", state = "TX", miles = 181, lat = 30.275, lon = -98.872, major = true,
		region = "hillcountry", sight = "Peach stands and the old German Main Street", via = [[30.221, -98.708], [30.228, -98.821]],
		roads = [["US 290", 0.5]],
		rewards = ["extra_peaches", "paint_peach"]},
	{id = "enchanted_rock", name = "Enchanted Rock", state = "TX", miles = 199, lat = 30.495, lon = -98.82, major = true,
		region = "hillcountry", sight = "A great pink granite dome that creaks as it cools at night", via = [[30.428, -98.858]],
		roads = [["Ranch Road 965", 0.5]],
		rewards = ["paint_enchanted"]},
	{id = "llano", name = "Llano", state = "TX", miles = 222, lat = 30.759, lon = -98.675,
		region = "hillcountry", sight = "Brisket smoked over mesquite in an open pit by the river", via = [[30.507, -98.748], [30.543, -98.704], [30.633, -98.705]],
		roads = [["TX 16", 0.68]],
		rewards = ["hat_armadillo"]},
	{id = "junction", name = "Junction", state = "TX", miles = 301, lat = 30.509, lon = -99.774,
		region = "hillcountry", sight = "Where the North and South Llano rivers meet", via = [[30.769, -98.757], [30.746, -98.848], [30.739, -99.118], [30.749, -99.233], [30.779, -99.311],
			[30.76, -99.343], [30.765, -99.466], [30.68, -99.576], [30.576, -99.637], [30.52, -99.71]],
		roads = [["TX 29", 0.22], ["US 377", 0.75]],
		rewards = ["decal_longhorn"]},
	{id = "fort_stockton", name = "Fort Stockton", state = "TX", miles = 498, lat = 30.893, lon = -102.849,
		region = "transpecos", sight = "Paisano Pete, a roadrunner 22 feet long", via = [[30.528, -99.852], [30.446, -100.234], [30.563, -100.522], [30.62, -100.835], [30.71, -101.158],
			[30.677, -101.329], [30.747, -101.696], [30.714, -101.797], [30.766, -101.938], [30.826, -102.01],
			[30.891, -102.163], [30.896, -102.361], [30.861, -102.55]],
		roads = [["I-10", 0.5]],
		rewards = ["decal_roadrunner"]},
	{id = "fort_davis", name = "Fort Davis", state = "TX", miles = 591, lat = 30.588, lon = -103.895,
		region = "transpecos", sight = "Star parties at the observatory up in the Davis Mountains", via = [[30.907, -102.877], [30.901, -103.064], [31, -103.697], [30.992, -103.733], [30.943, -103.792],
			[30.855, -103.805], [30.784, -103.736], [30.729, -103.785], [30.66, -103.792], [30.65, -103.839]],
		roads = [["I-10", 0.3], ["TX 17", 0.79]],
		rewards = ["paint_starparty"]},
	{id = "marfa", name = "Marfa", state = "TX", miles = 612, lat = 30.31, lon = -104.021, major = true,
		region = "transpecos", sight = "Watching for the mystery lights out on the grassland", via = [[30.442, -103.982]],
		roads = [["TX 17", 0.5]],
		rewards = ["paint_marfa", "pet_jackrabbit"]},
	{id = "alpine", name = "Alpine", state = "TX", miles = 638, lat = 30.358, lon = -103.662,
		region = "transpecos", sight = "A railroad town in the high grassland", via = [[30.269, -103.812], [30.286, -103.794], [30.308, -103.802]],
		roads = [["US 90", 0.5]],
		rewards = []},
	{id = "tx_marathon", name = "Marathon", state = "TX", miles = 669, lat = 30.206, lon = -103.243,
		region = "transpecos", sight = "The last town before Big Bend, under a huge sky", via = [[30.39, -103.586], [30.382, -103.55], [30.356, -103.494], [30.287, -103.449], [30.238, -103.378]],
		roads = [["US 90", 0.5]],
		rewards = ["paint_desertsky"]},
	{id = "chisos_basin", name = "Chisos Basin", state = "TX", miles = 746, lat = 29.27, lon = -103.3, major = true,
		region = "chihuahuan", sight = "A green bowl high in the Chisos Mountains, the desert all round", via = [[30.146, -103.234], [30.041, -103.283], [29.957, -103.253], [29.914, -103.262], [29.856, -103.247],
			[29.756, -103.159], [29.655, -103.174], [29.626, -103.144], [29.514, -103.12], [29.384, -103.149],
			[29.328, -103.206], [29.335, -103.257], [29.296, -103.267]],
		roads = [["US 385", 0.26]],
		rewards = ["paint_chisos"]},
	{id = "santa_elena", name = "Santa Elena Canyon", state = "TX", miles = 792, lat = 29.168, lon = -103.61, major = true,
		region = "chihuahuan", sight = "Sheer cliffs 1,500 feet high over the Rio Grande", via = [[29.319, -103.258], [29.359, -103.289], [29.322, -103.383], [29.218, -103.368], [29.22, -103.414],
			[29.157, -103.452], [29.134, -103.516], [29.161, -103.555], [29.152, -103.591]],
		roads = [["Chisos Basin Road", 0.07], ["Ross Maxwell Scenic Drive", 0.67]],
		rewards = ["paint_riogrande"]},
]

## The Great Lakes: up Lake Michigan's shore from the Sleeping Bear Dunes
## (Traverse City, Charlevoix, Petoskey), over the Straits of Mackinac, and all
## along Lake Superior across Michigan's Upper Peninsula (the Soo Locks,
## Tahquamenon Falls, Pictured Rocks, Marquette, the Keweenaw, the Porcupine
## Mountains) and on through Wisconsin's Apostle Islands to Duluth.
const GREAT_LAKES := [
	{id = "sleeping_bear", name = "Sleeping Bear Dunes", state = "MI", miles = 0, lat = 44.811, lon = -86.058, major = true,
		region = "lakeshore", sight = "Dunes 450 feet high above Lake Michigan, and the Dune Climb", rewards = []},
	{id = "traverse_city", name = "Traverse City", state = "MI", miles = 24, lat = 44.765, lon = -85.62, major = true,
		region = "lakeshore", sight = "Cherry orchards on the hills above Grand Traverse Bay", roads = [["MI 72", 0.5]],
		rewards = ["decal_cherry", "paint_cherry"]},
	{id = "charlevoix", name = "Charlevoix", state = "MI", miles = 73, lat = 45.318, lon = -85.259,
		region = "lakeshore", sight = "Little stone houses with curvy roofs like mushrooms", via = [[44.747, -85.527], [44.856, -85.431], [44.987, -85.353], [45.265, -85.343]], roads = [["MI 72", 0.07], ["US 31", 0.57]],
		rewards = ["paint_mushroom"]},
	{id = "petoskey", name = "Petoskey", state = "MI", miles = 90, lat = 45.375, lon = -84.959,
		region = "lakeshore", sight = "Hunting for Petoskey stones, fossil coral, on the beach", via = [[45.371, -85.137], [45.358, -85.031]], roads = [["US 31", 0.5]],
		rewards = ["paint_petoskey"]},
	{id = "mackinaw_city", name = "Mackinaw City", state = "MI", miles = 126, lat = 45.784, lon = -84.733, major = true,
		region = "lakeshore", sight = "The five-mile Mackinac Bridge, and fudge shops on every corner", via = [[45.423, -84.859], [45.422, -84.803], [45.444, -84.787], [45.691, -84.783], [45.735, -84.726]], roads = [["US 31", 0.46]],
		rewards = ["decal_bridge", "paint_straits"]},
	{id = "sault_ste_marie", name = "Sault Ste. Marie", state = "MI", miles = 182, lat = 46.374, lon = -84.414, major = true,
		region = "northwoods", sight = "Thousand-foot freighters rising and falling in the Soo Locks", via = [[45.848, -84.723], [45.944, -84.755], [45.99, -84.74], [46.111, -84.636], [46.15, -84.564],
			[46.238, -84.559], [46.329, -84.432]], roads = [["I-75", 0.5]],
		rewards = ["freighter", "paint_locks"]},
	{id = "whitefish_point", name = "Whitefish Point", state = "MI", miles = 254, lat = 46.77, lon = -84.958,
		region = "superior", sight = "The old lighthouse on the Shipwreck Coast", via = [[46.376, -84.705], [46.346, -85.031], [46.479, -85.107], [46.56, -85.029], [46.713, -85.024]], roads = [["I-75", 0.06], ["MI 28", 0.33], ["MI 123", 0.69], ["Whitefish Point", 0.92]],
		rewards = ["paint_gale"]},
	{id = "tahquamenon_falls", name = "Tahquamenon Falls", state = "MI", miles = 280, lat = 46.58, lon = -85.259, major = true,
		region = "northwoods", sight = "A wide waterfall stained the colour of root beer by the cedar swamps", via = [[46.713, -85.024], [46.627, -85.037], [46.633, -85.127], [46.6, -85.142], [46.611, -85.212]], roads = [["Whitefish Point", 0.22], ["MI 123", 0.72]],
		rewards = ["paint_rootbeer"]},
	{id = "grand_marais", name = "Grand Marais", state = "MI", miles = 339, lat = 46.671, lon = -85.985,
		region = "superior", sight = "Agate hunting on the beach below the Grand Sable Dunes", via = [[46.561, -85.356], [46.514, -85.425], [46.472, -85.428], [46.419, -85.51], [46.419, -85.584],
			[46.673, -85.611]], roads = [["MI 123", 0.16]],
		rewards = ["paint_agate"]},
	{id = "munising", name = "Munising", state = "MI", miles = 400, lat = 46.41, lon = -86.649, major = true,
		region = "superior", sight = "Pictured Rocks: cliffs streaked red, orange, green and blue above the lake", via = [[46.549, -86.021], [46.492, -85.939], [46.345, -85.949], [46.348, -86.491], [46.385, -86.64]],
		roads = [["MI 77", 0.21], ["MI 28", 0.71]],
		rewards = ["extra_paddle", "paint_picturedrocks"]},
	{id = "marquette", name = "Marquette", state = "MI", miles = 442, lat = 46.538, lon = -87.396,
		region = "superior", sight = "An iron ore dock striding out into the lake, and pasties for lunch", via = [[46.441, -86.66], [46.431, -86.852], [46.464, -86.902], [46.498, -87.024], [46.487, -87.35]], roads = [["MI 28", 0.5]],
		rewards = ["paint_ironore"]},
	{id = "houghton", name = "Houghton", state = "MI", miles = 541, lat = 47.122, lon = -88.569,
		region = "superior", sight = "The lift bridge over the Portage Canal, in copper country", via = [[46.549, -87.47], [46.486, -87.747], [46.496, -87.936], [46.536, -88.014], [46.542, -88.151],
			[46.573, -88.264], [46.583, -88.468], [46.647, -88.479], [46.736, -88.428], [46.76, -88.5],
			[46.792, -88.474], [46.885, -88.48], [46.949, -88.45], [46.997, -88.479], [47.021, -88.527],
			[47.103, -88.516]], roads = [["MI 28", 0.28], ["US 41", 0.78]],
		rewards = ["paint_keweenaw"]},
	{id = "copper_harbor", name = "Copper Harbor", state = "MI", miles = 588, lat = 47.468, lon = -87.889, major = true,
		region = "superior", sight = "The very tip of the Keweenaw, where the boat leaves for the moose of Isle Royale", via = [[47.13, -88.6], [47.214, -88.461], [47.286, -88.408], [47.328, -88.33], [47.388, -88.285],
			[47.428, -87.987]],
		roads = [["US 41", 0.5]],
		rewards = ["hat_moose", "pet_raccoon"]},
	{id = "porcupine_mountains", name = "Porcupine Mountains", state = "MI", miles = 709, lat = 46.804, lon = -89.765,
		region = "superior", sight = "Lake of the Clouds, far below the escarpment", via = [[47.428, -87.984], [47.418, -88.154], [47.378, -88.303], [47.338, -88.32], [47.286, -88.408],
			[47.214, -88.461], [47.13, -88.6], [47.122, -88.574], [47.079, -88.64], [47.061, -88.642],
			[46.992, -88.779], [46.961, -88.777], [46.916, -88.82], [46.872, -88.876], [46.847, -88.981],
			[46.803, -89.001], [46.783, -89.037], [46.785, -89.116], [46.868, -89.324], [46.838, -89.436]], roads = [["US 41", 0.19], ["MI 26", 0.55]],
		rewards = ["paint_clouds"]},
	{id = "ironwood", name = "Ironwood", state = "MI", miles = 769, lat = 46.463, lon = -90.17,
		region = "northwoods", sight = "A 52-foot statue of Hiawatha, the giant of the north woods", via = [[46.83, -89.568], [46.72, -89.563], [46.661, -89.6], [46.592, -89.573], [46.547, -89.823],
			[46.477, -89.941], [46.481, -90.083]], roads = [["MI 64", 0.32], ["MI 28", 0.64], ["US 2", 0.9]],
		rewards = ["decal_moose"]},
	{id = "bayfield", name = "Bayfield", state = "WI", miles = 830, lat = 46.811, lon = -90.818,
		region = "superior", sight = "The Apostle Islands and their sea caves, frozen into ice caves in a cold winter", via = [[46.493, -90.271], [46.501, -90.482], [46.612, -90.694], [46.588, -90.954], [46.669, -90.916],
			[46.685, -90.874], [46.756, -90.89]],
		roads = [["US 2", 0.34], ["WI 13", 0.84]],
		rewards = ["paint_seacave"]},
	{id = "duluth", name = "Duluth", state = "MN", miles = 913, lat = 46.771, lon = -92.126, major = true,
		region = "superior", sight = "The aerial lift bridge rising to let the ore boats in from the lake", via = [[46.854, -90.789], [46.869, -90.816], [46.868, -90.877], [46.899, -90.955], [46.891, -91.009],
			[46.847, -91.119], [46.823, -91.304], [46.775, -91.383], [46.748, -91.57], [46.676, -91.573],
			[46.677, -91.705], [46.647, -91.716], [46.648, -91.979]], roads = [["WI 13", 0.43]],
		rewards = ["paint_superior"]},
]

## The Pioneer Trail: the old wagon road west, from Independence, Missouri
## across the Kansas prairie and up the Platte River past Chimney Rock and
## Scotts Bluff, over South Pass in Wyoming, down the Snake River through
## Idaho, and over Oregon's Blue Mountains and round Mount Hood to the end of
## the trail at Oregon City.
const PIONEER := [
	{id = "independence", name = "Independence", state = "MO", miles = 0, lat = 39.101, lon = -94.415, major = true,
		region = "prairie", sight = "The courthouse square where the wagon trains stocked up and set off west", rewards = []},
	{id = "topeka", name = "Topeka", state = "KS", miles = 77, lat = 39.048, lon = -95.671,
		region = "prairie", sight = "Where the wagons crossed the Kansas River on a ferry run by the Papan brothers", via = [[39.107, -94.488], [39.061, -94.493], [39.074, -94.535], [39.097, -94.545], [39.114, -94.616],
			[39.092, -94.631], [39.105, -94.847], [39.067, -95.034], [38.997, -95.185], [38.99, -95.255],
			[39.002, -95.431]], roads = [["US 24", 0.2], ["I-70", 0.68]],
		rewards = ["paint_sunflower"]},
	{id = "marysville", name = "Marysville", state = "KS", miles = 175, lat = 39.842, lon = -96.647,
		region = "prairie", sight = "The old Pony Express barn, by the ford over the Big Blue River", via = [[39.064, -95.683], [39.066, -95.734], [39.091, -95.73], [39.095, -95.857], [39.216, -96.123],
			[39.21, -96.306], [39.267, -96.315], [39.386, -96.407], [39.842, -96.417]], roads = [["US 24", 0.24], ["KS 99", 0.64], ["US 36", 0.94]],
		rewards = ["decal_pony", "paint_ponyexpress"]},
	{id = "fairbury", name = "Fairbury", state = "NE", miles = 237, lat = 40.146, lon = -97.168,
		region = "prairie", sight = "Rock Creek Station just outside town, where the wagon ruts are still worn deep into the hill", via = [[39.843, -96.667], [40.083, -96.652], [40.137, -96.675], [40.141, -96.747], [40.266, -96.747],
			[40.265, -96.784], [40.222, -96.792], [40.19, -97.069]], roads = [["US 77", 0.28], ["US 136", 0.77]],
		rewards = ["paint_ruts"]},
	{id = "kearney", name = "Kearney", state = "NE", miles = 402, lat = 40.7, lon = -99.083, major = true,
		region = "trail", sight = "Old Fort Kearny on the Platte River, and half a million sandhill cranes there every spring", via = [[40.655, -97.179], [40.658, -97.123], [40.822, -97.105], [40.818, -98.378], [40.913, -98.386],
			[40.84, -98.535]], roads = [["NE 15", 0.15], ["I-80", 0.51], ["US 30", 0.88]],
		rewards = ["paint_prairiedusk"]},
	{id = "ogallala", name = "Ogallala", state = "NE", miles = 548, lat = 41.125, lon = -101.718,
		region = "trail", sight = "The cowboy capital, where the wagons forded the wide, shallow South Platte", via = [[40.7, -99.238], [40.791, -99.809], [40.894, -100.087], [41.035, -100.387], [41.162, -100.821],
			[41.163, -101.086], [41.121, -101.382]], roads = [["US 30", 0.5]],
		rewards = ["paint_southplatte"]},
	{id = "ash_hollow", name = "Ash Hollow", state = "NE", miles = 577, lat = 41.292, lon = -102.122,
		region = "trail", sight = "Windlass Hill, so steep the wagons were let down it on ropes", via = [[41.119, -101.755], [41.164, -101.749], [41.164, -101.788], [41.19, -101.824], [41.192, -101.938],
			[41.235, -102.028], [41.238, -102.092]], roads = [["US 26", 0.53]],
		rewards = ["paint_windlass"]},
	{id = "chimney_rock", name = "Chimney Rock", state = "NE", miles = 650, lat = 41.721, lon = -103.341, major = true,
		region = "trail", sight = "A spire of rock 300 feet tall, the landmark every pioneer wrote home about", via = [[41.328, -102.132], [41.496, -102.61], [41.559, -102.737], [41.683, -103.092], [41.671, -103.204]], roads = [["US 26", 0.49]],
		rewards = ["wagon", "decal_chimney", "pet_prairiedog"]},
	{id = "scotts_bluff", name = "Scotts Bluff", state = "NE", miles = 669, lat = 41.82, lon = -103.631, major = true,
		region = "trail", sight = "Bluffs towering over Mitchell Pass, with the old ruts running through it", roads = [["NE 92", 0.46]],
		rewards = ["paint_mitchellpass"]},
	{id = "fort_laramie", name = "Fort Laramie", state = "WY", miles = 728, lat = 42.22, lon = -104.529, major = true,
		region = "sagebrush", sight = "The old trading post and army fort where wagons rested and mended", via = [[41.863, -103.633], [41.923, -103.754], [41.964, -103.875], [41.975, -104.017]], roads = [["US 26", 0.54]],
		rewards = ["hat_bonnet", "paint_adobe"]},
	{id = "guernsey", name = "Guernsey", state = "WY", miles = 740, lat = 42.27, lon = -104.74,
		region = "sagebrush", sight = "Register Cliff, carved with pioneers' names, and ruts cut shoulder-deep into the rock", via = [[42.246, -104.583]], roads = [["US 26", 0.5]],
		rewards = ["paint_register"]},
	{id = "casper", name = "Casper", state = "WY", miles = 851, lat = 42.857, lon = -106.327,
		region = "sagebrush", sight = "Fort Caspar, and the last crossing of the North Platte", via = [[42.27, -104.803], [42.235, -104.89], [42.232, -105.025], [42.284, -105.049], [42.465, -105.028],
			[42.552, -105.039], [42.709, -105.272], [42.739, -105.395], [42.779, -105.443], [42.837, -105.861],
			[42.839, -106.197]], roads = [["US 26", 0.38], ["I-25", 0.87]],
		rewards = ["paint_northplatte"]},
	{id = "independence_rock", name = "Independence Rock", state = "WY", miles = 905, lat = 42.496, lon = -107.137, major = true,
		region = "sagebrush", sight = "A great whale of granite covered with names, to be reached by the Fourth of July", via = [[42.832, -106.342], [42.757, -106.513], [42.611, -106.641], [42.561, -106.725], [42.566, -107.005],
			[42.547, -107.089]], roads = [["WY 220", 0.5]],
		rewards = ["decal_wagonwheel", "paint_sweetwater"]},
	{id = "south_pass", name = "South Pass", state = "WY", miles = 1021, lat = 42.493, lon = -108.81, major = true,
		region = "sagebrush", sight = "The wide, gentle pass over the Continental Divide, where the water starts running to the Pacific", via = [[42.438, -107.204], [42.363, -107.444], [42.45, -107.542], [42.478, -107.616], [42.542, -108.218],
			[42.583, -108.272], [42.586, -108.309], [42.623, -108.321], [42.666, -108.372], [42.704, -108.478],
			[42.693, -108.57], [42.73, -108.634], [42.729, -108.647], [42.701, -108.641], [42.653, -108.6],
			[42.605, -108.612], [42.579, -108.686]], roads = [["WY 220", 0.08], ["US 287", 0.47], ["WY 28", 0.88]],
		rewards = ["paint_divide"]},
	{id = "fort_bridger", name = "Fort Bridger", state = "WY", miles = 1170, lat = 41.357, lon = -110.338,
		region = "sagebrush", sight = "Jim Bridger's trading post on Blacks Fork, a mountain man's supply stop", via = [[42.479, -108.844], [42.377, -108.901], [42.318, -108.991], [42.107, -109.457], [41.984, -109.646],
			[41.945, -109.748], [41.888, -109.797], [41.868, -109.859], [41.852, -109.833], [41.785, -109.813],
			[41.615, -109.666], [41.584, -109.597], [41.557, -109.591], [41.543, -109.916], [41.411, -110.139]], roads = [["WY 28", 0.26], ["WY 372", 0.59], ["I-80", 0.9]],
		rewards = ["extra_fiddle", "paint_trading"]},
	{id = "montpelier", name = "Montpelier", state = "ID", miles = 1287, lat = 42.322, lon = -111.298,
		region = "snakeriver", sight = "Bear Lake Valley, green after the long dry stretch", via = [[41.402, -110.369], [41.503, -110.54], [41.575, -110.556], [41.588, -110.581], [41.752, -110.565],
			[41.773, -110.539], [41.8, -110.542], [41.826, -110.813], [41.815, -110.982], [42.039, -110.932],
			[42.138, -110.971], [42.213, -111.04], [42.208, -111.106], [42.232, -111.135], [42.198, -111.162],
			[42.195, -111.2], [42.267, -111.273]], roads = [["WY 412", 0.13], ["US 30", 0.67]],
		rewards = ["paint_bearlake"]},
	{id = "soda_springs", name = "Soda Springs", state = "ID", miles = 1317, lat = 42.655, lon = -111.604,
		region = "snakeriver", sight = "Springs that fizz like soda water, and a geyser that goes off every hour", via = [[42.434, -111.342], [42.529, -111.405], [42.572, -111.475], [42.635, -111.528]], roads = [["US 30", 0.5]],
		rewards = ["paint_sodaspring"]},
	{id = "pocatello", name = "Pocatello", state = "ID", miles = 1374, lat = 42.87, lon = -112.447,
		region = "snakeriver", sight = "A copy of old Fort Hall, where the California Trail split off to the south", via = [[42.65, -111.885], [42.622, -111.926], [42.617, -111.978], [42.627, -112.168], [42.663, -112.212],
			[42.788, -112.235], [42.797, -112.359]], roads = [["US 30", 0.5]],
		rewards = ["paint_forthall"]},
	{id = "twin_falls", name = "Twin Falls", state = "ID", miles = 1492, lat = 42.557, lon = -114.469, major = true,
		region = "snakeriver", sight = "Shoshone Falls, taller than Niagara, thundering into the Snake River canyon", via = [[42.912, -112.535], [42.872, -112.697], [42.845, -112.765], [42.655, -113.009], [42.604, -113.178],
			[42.569, -113.535], [42.568, -113.731], [42.537, -113.768], [42.533, -113.893], [42.49, -113.951],
			[42.475, -114.04], [42.475, -114.178], [42.533, -114.219]], roads = [["US 30", 0.5]],
		rewards = ["paint_snakeriver"]},
	{id = "three_island", name = "Three Island Crossing", state = "ID", miles = 1557, lat = 42.962, lon = -115.313,
		region = "snakeriver", sight = "The dangerous ford of the Snake River, island to island", via = [[42.564, -114.621], [42.623, -114.85], [42.686, -114.844], [42.706, -114.861], [42.739, -114.848],
			[42.772, -114.888], [42.864, -114.896], [42.921, -114.933], [42.974, -115.206]], roads = [["US 30", 0.5]],
		rewards = ["paint_ford"]},
	{id = "boise", name = "Boise", state = "ID", miles = 1626, lat = 43.613, lon = -116.204, major = true,
		region = "snakeriver", sight = "The city of trees, a green valley after miles of sagebrush", via = [[42.946, -115.409], [42.96, -115.487], [43.143, -115.668], [43.189, -115.786], [43.492, -116.127],
			[43.566, -116.197]], roads = [["US 30", 0.47]],
		rewards = ["paint_cityoftrees"]},
	{id = "farewell_bend", name = "Farewell Bend", state = "OR", miles = 1704, lat = 44.297, lon = -117.226,
		region = "snakeriver", sight = "The wagons' last look at the Snake River before the mountains", via = [[43.662, -116.33], [43.672, -116.68], [43.861, -116.772], [43.979, -116.923], [44.033, -116.954],
			[44.141, -117.101], [44.257, -117.177]], roads = [["US 26", 0.15], ["US 30", 0.43], ["I-84", 0.62], ["US 30", 0.85]],
		rewards = ["paint_sagebrush"]},
	{id = "baker_city", name = "Baker City", state = "OR", miles = 1753, lat = 44.775, lon = -117.83, major = true,
		region = "frontrange", sight = "Flagstaff Hill, with the old wagon ruts winding across the valley below", via = [[44.33, -117.239], [44.383, -117.308], [44.483, -117.346], [44.608, -117.479], [44.724, -117.777]], roads = [["US 30", 0.5]],
		rewards = ["paint_goldrush"]},
	{id = "la_grande", name = "La Grande", state = "OR", miles = 1796, lat = 45.325, lon = -118.088,
		region = "frontrange", sight = "The Grande Ronde valley, ringed by the Blue Mountains", via = [[44.923, -117.947], [45.015, -117.922], [45.166, -117.965], [45.21, -118.025], [45.23, -118.012],
			[45.295, -118.039]], roads = [["US 30", 0.5]],
		rewards = ["paint_granderonde"]},
	{id = "pendleton", name = "Pendleton", state = "OR", miles = 1846, lat = 45.672, lon = -118.788,
		region = "frontrange", sight = "A cowboy town under the Blue Mountains, with old tunnels under its streets", via = [[45.355, -118.188], [45.344, -118.24], [45.373, -118.3], [45.542, -118.462], [45.577, -118.454],
			[45.591, -118.469], [45.583, -118.621], [45.595, -118.611], [45.655, -118.709]], roads = [["US 30", 0.5]],
		rewards = ["paint_wool"]},
	{id = "the_dalles", name = "The Dalles", state = "OR", miles = 1972, lat = 45.598, lon = -121.176, major = true,
		region = "gorge", sight = "The end of the overland road: rafts down the Columbia, or the long way round Mount Hood", via = [[45.676, -118.884], [45.743, -119.091], [45.84, -119.671], [45.8, -120.004], [45.751, -120.163],
			[45.72, -120.208], [45.692, -120.389], [45.688, -120.49], [45.733, -120.569], [45.74, -120.632],
			[45.637, -120.9], [45.654, -120.947], [45.647, -121.066], [45.599, -121.14]], roads = [["US 30", 0.5]],
		rewards = ["paint_columbia"]},
	{id = "government_camp", name = "Government Camp", state = "OR", miles = 2034, lat = 45.302, lon = -121.747,
		region = "cascades", sight = "The Barlow Road over the shoulder of Mount Hood", via = [[45.61, -121.206], [45.665, -121.223], [45.695, -121.311], [45.686, -121.423], [45.71, -121.504],
			[45.631, -121.513], [45.555, -121.568], [45.474, -121.561], [45.45, -121.583], [45.339, -121.57],
			[45.313, -121.661], [45.284, -121.676]], roads = [["I-84", 0.14], ["OR 35", 0.65]],
		rewards = ["paint_mthood"]},
	{id = "oregon_city", name = "Oregon City", state = "OR", miles = 2092, lat = 45.359, lon = -122.608, major = true,
		region = "cascades", sight = "The end of the trail, at the falls of the Willamette River", via = [[45.305, -121.871], [45.38, -122.047], [45.376, -122.222], [45.428, -122.337], [45.498, -122.415],
			[45.497, -122.579], [45.404, -122.571]], roads = [["US 26", 0.41], ["OR 213", 0.9]],
		rewards = ["paint_willamette"]},
]

## Big Sky Country: from Jackson Hole under the Tetons, round Yellowstone's
## geysers, hot springs and canyon, out through the north gate and up
## Paradise Valley, across Montana's wide valleys by Bozeman, Helena and
## Missoula, up Flathead Lake, and over the Going-to-the-Sun Road in Glacier.
const BIG_SKY := [
	{id = "jackson", name = "Jackson", state = "WY", miles = 0, lat = 43.48, lon = -110.762, major = true,
		region = "tetons", sight = "Arches of shed elk antlers on the corners of the town square", rewards = []},
	{id = "jenny_lake", name = "Jenny Lake", state = "WY", miles = 20, lat = 43.75, lon = -110.719, major = true,
		region = "tetons", sight = "The Grand Teton rising straight out of the lake, nearly 7,000 feet above the water", via = [[43.651, -110.708], [43.685, -110.732]],
		roads = [["US 89", 0.31], ["Teton Park Road", 0.81]],
		rewards = ["paint_grandteton"]},
	{id = "oxbow_bend", name = "Oxbow Bend", state = "WY", miles = 34, lat = 43.866, lon = -110.571,
		region = "tetons", sight = "A still bend of the Snake River with Mount Moran mirrored in it, and moose in the willows", via = [[43.789, -110.705], [43.809, -110.623], [43.844, -110.61]],
		roads = [["Teton Park Road", 0.46]],
		rewards = ["decal_teton", "paint_oxbow"]},
	{id = "west_thumb", name = "West Thumb", state = "WY", miles = 80, lat = 44.414, lon = -110.579,
		region = "geysers", sight = "Hot pools steaming right on the shore of Yellowstone Lake", via = [[43.898, -110.576], [43.917, -110.636], [43.966, -110.637], [44.019, -110.695], [44.127, -110.66],
			[44.154, -110.675], [44.213, -110.661], [44.349, -110.586]], roads = [["US 89", 0.26]],
		rewards = ["paint_westthumb"]},
	{id = "old_faithful", name = "Old Faithful", state = "WY", miles = 97, lat = 44.454, lon = -110.83, major = true,
		region = "geysers", sight = "The geyser that goes up like clockwork, about every hour and a half", via = [[44.43, -110.672], [44.452, -110.687], [44.43, -110.767]], roads = [["Grand Loop Road", 0.5]],
		rewards = ["horse", "decal_geyser"]},
	{id = "grand_prismatic", name = "Grand Prismatic Spring", state = "WY", miles = 104, lat = 44.529, lon = -110.835, major = true,
		region = "geysers", sight = "A hot spring wider than a football field, ringed in orange, yellow, green and deep blue", via = [[44.472, -110.858], [44.519, -110.825]],
		roads = [["Grand Loop Road", 0.5]],
		rewards = ["paint_prismatic"]},
	{id = "norris", name = "Norris Geyser Basin", state = "WY", miles = 127, lat = 44.727, lon = -110.697,
		region = "geysers", sight = "The hottest, most restless geyser basin, all hissing vents and milky pools", via = [[44.551, -110.805], [44.645, -110.859], [44.657, -110.745], [44.706, -110.745]], roads = [["Grand Loop Road", 0.5]],
		rewards = ["paint_norris"]},
	{id = "canyon", name = "Canyon Village", state = "WY", miles = 139, lat = 44.736, lon = -110.493, major = true,
		region = "geysers", sight = "The Lower Falls plunging into the yellow-walled Grand Canyon of the Yellowstone", via = [[44.703, -110.586]],
		roads = [["Grand Loop Road", 0.5]],
		rewards = ["hat_bison", "paint_lowerfalls"]},
	{id = "tower", name = "Tower-Roosevelt", state = "WY", miles = 157, lat = 44.915, lon = -110.414,
		region = "bigsky", sight = "Bison herds out in the Lamar Valley, and wolves if you're lucky", via = [[44.769, -110.455], [44.839, -110.442], [44.874, -110.382]], roads = [["Grand Loop Road", 0.5]],
		rewards = ["paint_lamar", "pet_bison"]},
	{id = "mammoth", name = "Mammoth Hot Springs", state = "WY", miles = 175, lat = 44.976, lon = -110.702, major = true,
		region = "geysers", sight = "Terraces of white travertine stepping down the hill like a waterfall turned to stone", via = [[44.958, -110.486], [44.941, -110.633]],
		roads = [["Grand Loop Road", 0.49]],
		rewards = ["paint_travertine"]},
	{id = "gardiner", name = "Gardiner", state = "MT", miles = 180, lat = 45.031, lon = -110.705,
		region = "bigsky", sight = "The old stone arch at the park's north gate, where elk wander through town", roads = [["US 89", 0.5]], rewards = ["paint_northgate"]},
	{id = "livingston", name = "Livingston", state = "MT", miles = 234, lat = 45.645, lon = -110.568,
		region = "bigsky", sight = "Up Paradise Valley beside the Yellowstone River, with the Absaroka peaks alongside", via = [[45.066, -110.766], [45.155, -110.822], [45.198, -110.9], [45.312, -110.817], [45.344, -110.757],
			[45.409, -110.697], [45.432, -110.639], [45.592, -110.571]],
		roads = [["US 89", 0.5]],
		rewards = ["paint_paradise"]},
	{id = "bozeman_mt", name = "Bozeman", state = "MT", miles = 259, lat = 45.677, lon = -111.015,
		region = "bigsky", sight = "A college town under the Bridger Mountains, with dinosaur bones in its museum", via = [[45.668, -110.809], [45.64, -110.914]],
		roads = [["US 191", 0.5]],
		rewards = ["extra_lasso", "paint_bridger"]},
	{id = "three_forks", name = "Three Forks", state = "MT", miles = 292, lat = 45.903, lon = -111.54,
		region = "bigsky", sight = "Where the Jefferson, Madison and Gallatin rivers meet to make the Missouri", via = [[45.845, -111.312]],
		roads = [["I-90", 0.53]],
		rewards = ["paint_headwaters"]},
	{id = "helena", name = "Helena", state = "MT", miles = 360, lat = 46.598, lon = -112.039, major = true,
		region = "bigsky", sight = "Last Chance Gulch, the gold strike that built the state capital", via = [[45.917, -111.597], [46.028, -111.577], [46.18, -111.442], [46.351, -111.54], [46.537, -111.73],
			[46.583, -111.854]], roads = [["US 287", 0.5]],
		rewards = ["paint_lastchance"]},
	{id = "missoula_mt", name = "Missoula", state = "MT", miles = 472, lat = 46.869, lon = -113.98,
		region = "bigsky", sight = "Where five valleys meet, with a big white M on the hill above town", via = [[46.607, -112.077], [46.575, -112.17], [46.589, -112.269], [46.56, -112.312], [46.556, -112.363],
			[46.599, -112.626], [46.592, -112.655], [46.542, -112.689], [46.523, -112.812], [46.598, -112.94],
			[46.619, -113.058], [46.671, -113.147], [46.718, -113.293], [46.697, -113.354], [46.697, -113.486],
			[46.725, -113.573], [46.727, -113.691], [46.785, -113.718], [46.877, -113.895]], roads = [["US 12", 0.2], ["I-90", 0.69]],
		rewards = ["paint_clarkfork"]},
	{id = "polson", name = "Polson", state = "MT", miles = 542, lat = 47.687, lon = -114.124,
		region = "glacier", sight = "The foot of Flathead Lake, with cherry stands all along the shore", via = [[46.914, -114.035], [46.953, -114.131], [47.013, -114.122], [47.092, -114.041], [47.14, -114.044],
			[47.244, -114.168], [47.28, -114.185], [47.327, -114.097], [47.672, -114.106]], roads = [["I-90", 0.07], ["MT 200", 0.33], ["US 93", 0.76]],
		rewards = ["paint_flathead"]},
	{id = "lake_mcdonald", name = "Lake McDonald", state = "MT", miles = 627, lat = 48.522, lon = -113.989, major = true,
		region = "glacier", sight = "Pebbles of red, green and blue under the clear water, below the peaks of Glacier", via = [[47.689, -114.053], [47.763, -114.015], [47.84, -114.04], [47.873, -114.027], [47.988, -114.039],
			[48.028, -114.072], [48.183, -114.11], [48.19, -114.158], [48.226, -114.163], [48.214, -114.277],
			[48.249, -114.276], [48.32, -114.241], [48.37, -114.241], [48.364, -114.15], [48.384, -114.119],
			[48.389, -114.044], [48.44, -114.041], [48.495, -113.981]],
		roads = [["MT 35", 0.32], ["US 2", 0.8]],
		rewards = ["decal_goat", "paint_mcdonald"]},
	{id = "logan_pass", name = "Logan Pass", state = "MT", miles = 657, lat = 48.696, lon = -113.718, major = true,
		region = "glacier", sight = "The top of the Going-to-the-Sun Road, with mountain goats on the meadows", via = [[48.591, -113.892], [48.698, -113.816], [48.726, -113.76], [48.755, -113.8], [48.727, -113.725]],
		roads = [["Going-to-the-Sun Road", 0.5]],
		rewards = ["paint_sunroad"]},
	{id = "st_mary", name = "St. Mary", state = "MT", miles = 674, lat = 48.747, lon = -113.439, major = true,
		region = "glacier", sight = "Wild Goose Island in the wind-ruffled blue of St. Mary Lake", via = [[48.702, -113.668], [48.68, -113.658], [48.674, -113.612], [48.689, -113.528]], roads = [["Going-to-the-Sun Road", 0.5]],
		rewards = ["paint_stmary"]},
]

## The fifteenth trip: the Atlantic coast, from the Cape Hatteras lighthouse
## up the Outer Banks to Kitty Hawk, then down the coast through the Carolinas
## and Georgia's Lowcountry to St. Augustine, mostly on NC 12 and US 17.
const ATLANTIC := [
	{id = "hatteras", name = "Cape Hatteras", state = "NC", miles = 0, lat = 35.265, lon = -75.528, major = true,
		region = "outerbanks", sight = "The tallest brick lighthouse in America, black-and-white striped, at the edge of the Graveyard of the Atlantic", rewards = []},
	{id = "rodanthe", name = "Rodanthe", state = "NC", miles = 23, lat = 35.594, lon = -75.468,
		region = "outerbanks", sight = "A village strung along the thin strip of sand between the ocean and Pamlico Sound", via = [[35.406, -75.489]], roads = [["NC 12", 0.5]],
		rewards = ["paint_peaisland", "pet_pelican"]},
	{id = "bodie_island", name = "Bodie Island", state = "NC", miles = 40, lat = 35.829, lon = -75.558,
		region = "outerbanks", sight = "A lighthouse in bold black and white bands over the marshes", via = [[35.716, -75.493], [35.78, -75.545]], roads = [["NC 12", 0.5]],
		rewards = ["decal_kite", "paint_bodie"]},
	{id = "kitty_hawk", name = "Kitty Hawk", state = "NC", miles = 46, lat = 35.906, lon = -75.599, major = true,
		region = "outerbanks", sight = "The sand hill where the first powered airplane flew, in December 1903", roads = [["NC 12", 0.2], ["US 158", 0.71]],
		rewards = ["glider", "paint_kittyhawk"]},
	{id = "manteo", name = "Manteo", state = "NC", miles = 51, lat = 35.908, lon = -75.676,
		region = "outerbanks", sight = "A little harbour town on Roanoke Island, where English settlers landed in 1587", via = [[35.89, -75.661]], roads = [["US 158", 0.31], ["US 64", 0.81]],
		rewards = ["paint_roanoke"]},
	{id = "new_bern", name = "New Bern", state = "NC", miles = 192, lat = 35.095, lon = -77.037,
		region = "lowcountry", sight = "An old river town where the Neuse and the Trent meet, full of brick houses", via = [[35.934, -75.704], [35.91, -75.773], [35.885, -75.762], [35.872, -75.784], [35.864, -75.859],
			[35.907, -76.036], [35.899, -76.075], [35.934, -76.162], [35.876, -76.385], [35.908, -76.479],
			[35.863, -76.62], [35.868, -76.72], [35.83, -76.779], [35.806, -76.895], [35.839, -77.052],
			[35.688, -77.08], [35.571, -77.066], [35.475, -77.118], [35.337, -77.151], [35.111, -77.009]], roads = [["US 64", 0.31], ["US 17", 0.81]],
		rewards = ["paint_neuse"]},
	{id = "beaufort_nc", name = "Beaufort", state = "NC", miles = 222, lat = 34.737, lon = -76.8, major = true,
		region = "outerbanks", sight = "A seaport of old wooden houses, with wild horses on the islands across the water", via = [[34.957, -76.95], [34.923, -76.959], [34.871, -76.939], [34.846, -76.884], [34.775, -76.87]], roads = [["US 70", 0.51]],
		rewards = ["paint_shackleford"]},
	{id = "wilmington", name = "Wilmington", state = "NC", miles = 312, lat = 34.225, lon = -77.945, major = true,
		region = "lowcountry", sight = "A riverfront of old warehouses on the Cape Fear River", via = [[34.725, -76.941], [34.677, -77.102], [34.716, -77.187], [34.707, -77.279], [34.741, -77.367],
			[34.738, -77.465], [34.711, -77.481], [34.674, -77.468], [34.589, -77.48], [34.522, -77.511],
			[34.28, -77.812], [34.21, -77.837]], roads = [["NC 24", 0.26], ["US 17", 0.72]],
		rewards = ["paint_capefear"]},
	{id = "myrtle_beach", name = "Myrtle Beach", state = "SC", miles = 382, lat = 33.714, lon = -78.9, major = true,
		region = "lowcountry", sight = "Sixty miles of beach on the Grand Strand, and a big wheel by the sea", via = [[34.233, -77.992], [34.19, -78.08], [34.135, -78.095], [34.082, -78.138], [34.019, -78.268],
			[33.989, -78.388], [33.958, -78.423], [33.936, -78.567], [33.883, -78.6], [33.864, -78.655],
			[33.817, -78.694]], roads = [["US 17", 0.22], ["US 17", 0.72]],
		rewards = ["paint_grandstrand"]},
	{id = "georgetown_sc", name = "Georgetown", state = "SC", miles = 417, lat = 33.374, lon = -79.289,
		region = "lowcountry", sight = "An old rice port on Winyah Bay, its shrimp boats at the dock", via = [[33.682, -78.963], [33.439, -79.127], [33.406, -79.197], [33.365, -79.224]], roads = [["US 17", 0.5]],
		rewards = ["paint_ricefield"]},
	{id = "charleston", name = "Charleston", state = "SC", miles = 475, lat = 32.787, lon = -79.952, major = true,
		region = "lowcountry", sight = "Rainbow Row: a street of old houses painted every pastel colour, by the harbour", via = [[33.102, -79.467], [33.036, -79.618], [32.89, -79.741], [32.815, -79.847], [32.804, -79.945]], roads = [["US 17", 0.5]],
		rewards = ["extra_basket", "paint_rainbowrow"]},
	{id = "beaufort_sc", name = "Beaufort", state = "SC", miles = 550, lat = 32.414, lon = -80.65,
		region = "lowcountry", sight = "White houses with deep porches under live oaks hung with Spanish moss", via = [[32.803, -80.12], [32.781, -80.151], [32.755, -80.332], [32.774, -80.462], [32.736, -80.59],
			[32.663, -80.655], [32.643, -80.707], [32.601, -80.762], [32.585, -80.743], [32.515, -80.752],
			[32.442, -80.721], [32.388, -80.739], [32.376, -80.717]], roads = [["US 17", 0.35], ["US 21", 0.85]],
		rewards = ["decal_liveoak", "paint_marsh"]},
	{id = "savannah", name = "Savannah", state = "GA", miles = 621, lat = 32.084, lon = -81.103, major = true,
		region = "lowcountry", sight = "Twenty-two leafy squares under the oaks, and old cotton warehouses on the river", via = [[32.384, -80.692], [32.384, -80.736], [32.442, -80.721], [32.515, -80.752], [32.586, -80.744],
			[32.64, -80.851], [32.63, -80.881], [32.572, -80.938], [32.286, -81.082], [32.18, -81.078],
			[32.139, -81.052]], roads = [["US 21", 0.16], ["US 17", 0.66]],
		rewards = ["paint_savannah"]},
	{id = "darien", name = "Darien", state = "GA", miles = 679, lat = 31.37, lon = -81.434,
		region = "lowcountry", sight = "A shrimping town on the Altamaha River, its boats coming in at dusk", via = [[32.054, -81.141], [32.037, -81.215], [31.927, -81.332], [31.898, -81.324], [31.789, -81.377],
			[31.646, -81.393], [31.496, -81.444], [31.455, -81.427]], roads = [["US 17", 0.16], ["I-95", 0.49], ["US 17", 0.83]],
		rewards = ["hat_shrimp", "paint_shrimpboat"]},
	{id = "jekyll_island", name = "Jekyll Island", state = "GA", miles = 698, lat = 31.106, lon = -81.492, major = true,
		region = "lowcountry", sight = "Driftwood Beach, where the bleached trunks of old oaks lie on the sand", via = [[31.307, -81.461], [31.266, -81.437]], roads = [["US 17", 0.38], ["GA 520", 0.88]],
		rewards = ["decal_turtle", "paint_driftwood"]},
	{id = "fernandina", name = "Fernandina Beach", state = "FL", miles = 752, lat = 30.653, lon = -81.461,
		region = "lowcountry", sight = "A Victorian main street on Amelia Island, at the top of Florida", via = [[31.135, -81.576], [31.043, -81.651], [30.947, -81.686], [30.879, -81.686], [30.753, -81.651],
			[30.712, -81.671], [30.652, -81.625], [30.632, -81.601], [30.616, -81.509], [30.634, -81.461]], roads = [["I-95", 0.45], ["FL A1A", 0.91]],
		rewards = ["paint_amelia"]},
	{id = "st_augustine", name = "St. Augustine", state = "FL", miles = 824, lat = 29.897, lon = -81.313, major = true,
		region = "lowcountry", sight = "The oldest city in the country, and its star-shaped stone fort on the bay", via = [[30.634, -81.461], [30.616, -81.508], [30.632, -81.601], [30.333, -81.655], [30.32, -81.681],
			[30.31, -81.648], [30.236, -81.581], [30.146, -81.544], [30.098, -81.499], [30.042, -81.495],
			[29.918, -81.411], [29.917, -81.325]], roads = [["FL A1A", 0.07], ["US 17", 0.3], ["I-95", 0.68]],
		rewards = ["paint_coquina"]},
]


const LINCOLN := [
	{id = "times_square", name = "Times Square", state = "NY", miles = 0, lat = 40.783, lon = -74.035, major = true,
		region = "keystone", sight = "Where the Lincoln Highway begins, at 42nd Street and Broadway under the bright lights",
		rewards = []},
	{id = "princeton", name = "Princeton", state = "NJ", miles = 46, lat = 40.35, lon = -74.657,
		region = "keystone", sight = "A college town of old stone halls, halfway to Philadelphia", via = [[40.74, -74.065], [40.707, -74.181], [40.559, -74.305], [40.482, -74.482]],
		roads = [["US 1", 0.27], ["NJ 27", 0.79]],
		rewards = ["paint_nassau"]},
	{id = "lh_philadelphia", name = "Philadelphia", state = "PA", miles = 89, lat = 39.989, lon = -75.252,
		region = "keystone", sight = "Through the city on Market Street, past the hall where the Declaration was signed", via = [[40.331, -74.638], [40.211, -74.764], [40.188, -74.897], [40.037, -75.063]],
		roads = [["US 1", 0.28], ["US 1", 0.7]],
		rewards = ["paint_phillybrick"]},
	{id = "lancaster", name = "Lancaster", state = "PA", miles = 143, lat = 40.032, lon = -76.24, major = true,
		region = "keystone", sight = "Farm country: horse-drawn buggies on the back roads and big stone barns", via = [[40.034, -75.341], [40.048, -75.415], [40.028, -75.628], [39.98, -75.836]],
		roads = [["US 30", 0.2], ["Lincoln Highway", 0.61], ["US 30", 0.83]],
		rewards = ["touring", "paint_buggy"]},
	{id = "gettysburg", name = "Gettysburg", state = "PA", miles = 200, lat = 39.831, lon = -77.231, major = true,
		region = "keystone", sight = "The battlefield where Lincoln gave his short and famous address in 1863", via = [[40.071, -76.324], [40.044, -76.491], [39.987, -76.667], [39.978, -76.76], [39.93, -76.818]],
		roads = [["US 30", 0.25], ["US 30", 0.69]],
		rewards = ["decal_lh", "paint_union"]},
	{id = "bedford", name = "Bedford", state = "PA", miles = 277, lat = 40.023, lon = -78.51,
		region = "keystone", sight = "A mountain town in the Alleghenies, with a roadside stand built like a giant coffee pot", via = [[39.895, -77.36], [39.908, -77.55], [39.936, -77.663], [39.903, -77.857], [39.914, -77.91],
			[39.937, -77.924], [39.916, -77.957], [39.936, -77.968], [39.935, -78.016], [39.971, -78.025],
			[40.017, -78.121], [40.021, -78.184], [39.992, -78.273], [40.028, -78.371], [40.01, -78.384]],
		roads = [["US 30", 0.27], ["US 30", 0.8]],
		rewards = ["paint_allegheny"]},
	{id = "pittsburgh", name = "Pittsburgh", state = "PA", miles = 367, lat = 40.437, lon = -80.002, major = true,
		region = "keystone", sight = "Three rivers meet under a city of yellow bridges and inclines up the cliffs", via = [[40.049, -78.544], [40.037, -78.779], [40.185, -79.148], [40.291, -79.329], [40.282, -79.413],
			[40.303, -79.51], [40.284, -79.541], [40.308, -79.568], [40.331, -79.74], [40.394, -79.838],
			[40.435, -79.868]],
		roads = [["US 30", 0.5]],
		rewards = ["hat_motoring", "paint_steelcity"]},
	{id = "canton", name = "Canton", state = "OH", miles = 453, lat = 40.788, lon = -81.377,
		region = "plains", sight = "A brick downtown on the old road across Ohio", via = [[40.411, -80.072], [40.426, -80.126], [40.444, -80.163], [40.446, -80.165], [40.447, -80.165],
			[40.447, -80.166], [40.447, -80.166], [40.448, -80.166], [40.449, -80.166], [40.44, -80.238],
			[40.493, -80.299], [40.497, -80.362], [40.517, -80.366], [40.583, -80.464], [40.619, -80.586],
			[40.666, -80.592], [40.722, -80.723], [40.772, -80.758], [40.767, -80.886], [40.734, -80.962],
			[40.748, -81.07], [40.73, -81.108], [40.766, -81.169]],
		roads = [["US 30", 0.5]],
		rewards = ["paint_buckeye"]},
	{id = "fort_wayne", name = "Fort Wayne", state = "IN", miles = 668, lat = 41.129, lon = -85.157,
		region = "plains", sight = "Where three rivers meet in the cornfields of Indiana", via = [[40.756, -81.542], [40.798, -81.653], [40.791, -81.798], [40.81, -81.842], [40.789, -81.929],
			[40.783, -82.634], [40.761, -82.771], [40.765, -82.865], [40.826, -82.956], [40.808, -83.22],
			[40.858, -83.274], [40.857, -83.318], [40.826, -83.345], [40.824, -83.409], [40.838, -84.292],
			[40.873, -84.344], [40.87, -84.508], [40.9, -84.644], [40.992, -84.788], [41.002, -84.83],
			[41.06, -84.979], [41.061, -84.98], [41.063, -84.987], [41.063, -84.987], [41.063, -84.99],
			[41.062, -84.991], [41.125, -84.996], [41.153, -85.02], [41.168, -85.102]],
		roads = [["US 30", 0.45]],
		rewards = ["paint_threerivers"]},
	{id = "dekalb", name = "DeKalb", state = "IL", miles = 881, lat = 41.929, lon = -88.75,
		region = "plains", sight = "Corn country, where barbed wire was invented", via = [[41.127, -85.379], [41.168, -85.475], [41.178, -85.614], [41.223, -85.788], [41.269, -85.864],
			[41.266, -85.995], [41.361, -86.296], [41.365, -86.468], [41.409, -86.761], [41.433, -86.817],
			[41.47, -87.14], [41.471, -87.381], [41.506, -87.534], [41.503, -87.882], [41.528, -88.091],
			[41.622, -88.222], [41.718, -88.282], [41.719, -88.337], [41.719, -88.341], [41.721, -88.343],
			[41.723, -88.348], [41.724, -88.349], [41.725, -88.351], [41.725, -88.351], [41.724, -88.352],
			[41.766, -88.313], [41.813, -88.328], [41.888, -88.305], [41.907, -88.409], [41.894, -88.586]],
		roads = [["US 30", 0.42]],
		rewards = ["paint_cornsilk"]},
	{id = "clinton", name = "Clinton", state = "IA", miles = 969, lat = 41.838, lon = -90.191,
		region = "plains", sight = "Over the Mississippi into Iowa, on a bridge high above the river", via = [[41.934, -89.068], [41.919, -89.079], [41.91, -89.212], [41.867, -89.217], [41.866, -89.275],
			[41.845, -89.289], [41.838, -89.48], [41.758, -89.457], [41.772, -89.781], [41.791, -89.803],
			[41.808, -89.963], [41.861, -90.083]],
		roads = [["IL 38", 0.24], ["US 30", 0.77]],
		rewards = ["paint_riverbluff"]},
	{id = "cedar_rapids", name = "Cedar Rapids", state = "IA", miles = 1048, lat = 41.929, lon = -91.682,
		region = "plains", sight = "A river city of oat mills, the smell of breakfast in the air", via = [[41.816, -90.227], [41.807, -90.542], [41.81, -90.566], [41.825, -90.569], [41.826, -90.569],
			[41.826, -90.569], [41.826, -90.569], [41.827, -90.569], [41.827, -90.568], [41.827, -90.837],
			[41.888, -91.051], [41.889, -91.211], [41.918, -91.314], [41.904, -91.406]],
		roads = [["US 30", 0.5]],
		rewards = ["paint_cedar"]},
	{id = "tama", name = "Tama", state = "IA", miles = 1094, lat = 41.97, lon = -92.567,
		region = "plains", sight = "A little concrete bridge whose railings spell out LINCOLN HIGHWAY", via = [[41.964, -91.802]],
		roads = [["US 30", 0.13], ["US 30", 0.61]],
		rewards = ["decal_corn", "paint_tama", "pet_goose"]},
	{id = "ames", name = "Ames", state = "IA", miles = 1149, lat = 42.023, lon = -93.62, major = true,
		region = "plains", sight = "A college town on the prairie, its bell tower rising over the fields", via = [[41.987, -92.581], [42.012, -92.781]],
		roads = [["US 30", 0.37], ["Lincoln Highway", 0.84]],
		rewards = ["paint_campanile"]},
	{id = "council_bluffs", name = "Council Bluffs", state = "IA", miles = 1310, lat = 41.234, lon = -95.898,
		region = "plains", sight = "Loess hills above the Missouri River, the old jumping-off place for the West", via = [[42.023, -93.679], [42.01, -93.679], [42.035, -93.802], [42.035, -94.602], [42.064, -94.645],
			[42.08, -95.162], [42.036, -95.235], [42.012, -95.365], [41.907, -95.555], [41.754, -95.691],
			[41.698, -95.706], [41.645, -95.765], [41.643, -95.792], [41.574, -95.851], [41.55, -95.916],
			[41.357, -95.901], [41.289, -95.866], [41.267, -95.908]],
		roads = [["US 30", 0.43], ["I-29", 0.91]],
		rewards = ["paint_loess"]},
	{id = "grand_island", name = "Grand Island", state = "NE", miles = 1458, lat = 40.913, lon = -98.382,
		region = "prairie", sight = "Out along the Platte River, where sandhill cranes gather each spring", via = [[41.224, -96.088], [41.193, -96.098], [41.137, -96.168], [41.081, -96.278], [41.007, -96.313],
			[40.91, -96.49], [40.896, -96.667], [40.816, -96.762], [40.821, -98.375]],
		roads = [["I-80", 0.47]],
		rewards = ["paint_crane"]},
	{id = "north_platte", name = "North Platte", state = "NE", miles = 1592, lat = 41.113, lon = -100.773, major = true,
		region = "trail", sight = "A railroad town with the biggest rail yard in the world", via = [[40.84, -98.533], [40.742, -98.873], [40.7, -99.061], [40.7, -99.236], [40.791, -99.809],
			[40.888, -100.101], [40.988, -100.309], [41.084, -100.616]],
		roads = [["US 30", 0.33], ["I-80", 0.84]],
		rewards = ["paint_platte"]},
	{id = "cheyenne", name = "Cheyenne", state = "WY", miles = 1807, lat = 41.133, lon = -104.815, major = true,
		region = "frontrange", sight = "A frontier town on the high plains, with a big rodeo every July", via = [[41.141, -101.083], [41.104, -101.472], [41.121, -101.68], [41.028, -102.159], [41.057, -102.427],
			[41.113, -102.572], [41.114, -103.003], [41.193, -103.163], [41.222, -103.391], [41.192, -103.991],
			[41.15, -104.123], [41.16, -104.716]],
		roads = [["I-80", 0.41], ["US 30", 0.91]],
		rewards = ["extra_roadmap", "paint_frontier"]},
	{id = "sherman_summit", name = "Sherman Summit", state = "WY", miles = 1837, lat = 41.144, lon = -105.376,
		region = "sagebrush", sight = "The highest point on the Lincoln Highway, 8,835 feet, among pink granite boulders", via = [[41.114, -104.863], [41.095, -105.2]],
		roads = [["US 30", 0.5]],
		rewards = ["paint_summit"]},
	{id = "rawlins", name = "Rawlins", state = "WY", miles = 1952, lat = 41.778, lon = -107.234,
		region = "sagebrush", sight = "Over the Continental Divide in the Red Desert", via = [[41.206, -105.439], [41.261, -105.457], [41.302, -105.611], [41.338, -105.617], [41.349, -105.639],
			[41.363, -105.774], [41.411, -105.84], [41.445, -105.965], [41.496, -106.046], [41.553, -106.094],
			[41.646, -106.323], [41.699, -106.39], [41.754, -106.512], [41.73, -106.702], [41.79, -107.197]],
		roads = [["I-80", 0.46], ["US 30", 0.91]],
		rewards = ["paint_reddesert"]},
	{id = "rock_springs", name = "Rock Springs", state = "WY", miles = 2056, lat = 41.592, lon = -109.192,
		region = "sagebrush", sight = "An old coal town where wild horses roam the hills", via = [[41.789, -107.393], [41.63, -108.289], [41.648, -108.689], [41.674, -108.742], [41.692, -108.899]],
		roads = [["US 30", 0.48]],
		rewards = ["paint_greenriver"]},
	{id = "salt_lake_city", name = "Salt Lake City", state = "UT", miles = 2235, lat = 40.756, lon = -111.912, major = true,
		region = "highdesert", sight = "A city under the Wasatch Mountains, near a lake saltier than the sea", via = [[41.61, -109.224], [41.549, -109.33], [41.523, -109.442], [41.564, -109.551], [41.545, -109.616],
			[41.544, -109.914], [41.375, -110.244], [41.298, -110.556], [41.309, -110.737], [41.268, -110.833],
			[41.249, -111.063], [41.13, -111.16], [40.971, -111.438], [40.937, -111.41], [40.841, -111.388],
			[40.81, -111.405], [40.777, -111.468], [40.74, -111.48], [40.722, -111.522], [40.756, -111.578],
			[40.739, -111.67], [40.752, -111.716], [40.711, -111.797], [40.719, -111.902]],
		roads = [["US 30", 0.11], ["I-80", 0.61]],
		rewards = ["decal_beehive", "paint_saltlake"]},
	{id = "ely", name = "Ely", state = "NV", miles = 2473, lat = 39.249, lon = -114.89,
		region = "highdesert", sight = "An old copper town on the loneliest road in America", via = [[40.771, -112.15], [40.676, -112.286], [40.663, -112.337], [40.744, -112.636], [40.759, -112.772],
			[40.823, -112.896], [40.767, -112.989], [40.726, -113.14], [40.741, -114.062], [40.637, -114.125],
			[40.441, -114.166], [40.362, -114.224], [40.329, -114.307], [40.24, -114.427], [40.165, -114.454],
			[40.051, -114.636], [39.99, -114.68], [39.883, -114.733], [39.422, -114.772], [39.26, -114.857]],
		roads = [["I-80", 0.25], ["Lincoln Highway", 0.63], ["US 93", 0.87]],
		rewards = ["paint_loneliest"]},
	{id = "austin_nv", name = "Austin", state = "NV", miles = 2614, lat = 39.491, lon = -117.07,
		region = "highdesert", sight = "A silver-mining town clinging to a canyon, halfway across Nevada", via = [[39.272, -114.959], [39.393, -115.082], [39.413, -115.079], [39.43, -115.113], [39.429, -115.188],
			[39.357, -115.333], [39.348, -115.387], [39.397, -115.466], [39.42, -115.657], [39.369, -115.878],
			[39.387, -115.921], [39.432, -115.921], [39.545, -115.978], [39.584, -116.106], [39.46, -116.72],
			[39.414, -116.764], [39.388, -116.849], [39.406, -116.949], [39.477, -117.004]],
		roads = [["US 50", 0.5]],
		rewards = ["paint_toiyabe"]},
	{id = "lake_tahoe", name = "Lake Tahoe", state = "CA", miles = 2808, lat = 38.94, lon = -119.977, major = true,
		region = "aspens", sight = "A deep blue lake ringed with pines, high in the Sierra Nevada", via = [[39.502, -117.11], [39.474, -117.332], [39.578, -117.534], [39.576, -117.602], [39.493, -117.799],
			[39.385, -117.858], [39.297, -117.969], [39.264, -118.38], [39.301, -118.484], [39.362, -118.555],
			[39.396, -118.646], [39.474, -118.688], [39.486, -118.867], [39.513, -118.941], [39.464, -119.077],
			[39.44, -119.099], [39.424, -119.204], [39.322, -119.483], [39.266, -119.578], [39.224, -119.604],
			[39.211, -119.678], [39.175, -119.74], [39.122, -119.751], [39.117, -119.886], [39.081, -119.943],
			[39.001, -119.956], [38.97, -119.935]],
		roads = [["US 50", 0.5]],
		rewards = ["paint_tahoe"]},
	{id = "lincoln_park", name = "Lincoln Park", state = "CA", miles = 2992, lat = 37.78, lon = -122.503, major = true,
		region = "pacific", sight = "Where the Lincoln Highway ends, in San Francisco above the Golden Gate", via = [[38.913, -120.004], [38.856, -120.013], [38.842, -120.043], [38.813, -120.03], [38.826, -120.054],
			[38.809, -120.136], [38.787, -120.158], [38.764, -120.325], [38.777, -120.464], [38.734, -120.67],
			[38.73, -120.82], [38.662, -120.939], [38.639, -121.201], [38.562, -121.346], [38.55, -121.427],
			[38.575, -121.568], [38.545, -121.729], [38.339, -122.014], [38.249, -122.07], [38.163, -122.209],
			[38.121, -122.23], [38.055, -122.225], [37.96, -122.331], [37.828, -122.294], [37.818, -122.354],
			[37.785, -122.392]],
		roads = [["US 50", 0.28], ["I-80", 0.76]],
		rewards = ["paint_landsend"]},
]

const ALASKA := [
	{id = "dawson_creek", name = "Dawson Creek", state = "BC", miles = 0, lat = 55.761, lon = -120.235, major = true,
		region = "peace", sight = "Mile 0 of the Alaska Highway, a white post in the middle of town in the Peace River country",
		rewards = []},
	{id = "fort_st_john", name = "Fort St. John", state = "BC", miles = 46, lat = 56.242, lon = -120.86,
		region = "peace", sight = "Mile 47, an old fur-trading post on the Peace River, the oldest town in British Columbia", via = [[55.871, -120.417], [55.954, -120.612], [56.089, -120.647], [56.108, -120.632], [56.132, -120.671],
			[56.214, -120.712]],
		roads = [["BC 97", 0.51]],
		rewards = ["paint_mile0"]},
	{id = "fort_nelson", name = "Fort Nelson", state = "BC", miles = 282, lat = 58.805, lon = -122.697, major = true,
		region = "boreal", sight = "Mile 283, the last big town before the road climbs into the Northern Rockies", via = [[56.344, -121.09], [56.421, -121.173], [56.55, -121.264], [56.545, -121.346], [56.629, -121.515],
			[56.638, -121.645], [56.704, -121.712], [56.747, -121.855], [56.973, -122.11], [56.991, -122.177],
			[56.977, -122.278], [57.006, -122.349], [56.995, -122.397], [57.038, -122.459], [57.039, -122.506],
			[57.107, -122.677], [57.199, -122.733], [57.237, -122.684], [57.291, -122.833], [57.327, -122.819],
			[57.359, -122.857], [57.4, -122.853], [57.481, -122.917], [57.672, -123.018], [57.788, -122.889],
			[57.899, -122.813], [57.947, -122.813], [58.015, -122.722], [58.068, -122.706], [58.126, -122.719],
			[58.179, -122.586], [58.351, -122.714], [58.489, -122.713], [58.595, -122.654], [58.634, -122.705],
			[58.666, -122.696], [58.683, -122.719], [58.784, -122.656]],
		roads = [["BC 97", 0.5]],
		rewards = ["paint_muskwa"]},
	{id = "summit_lake", name = "Summit Lake", state = "BC", miles = 368, lat = 58.652, lon = -124.649,
		region = "northrockies", sight = "The highest point on the Alaska Highway, 4,250 feet up among bare rock peaks in Stone Mountain Park", via = [[58.8, -122.767], [58.901, -123.108], [58.901, -123.3], [58.835, -123.504], [58.708, -123.67],
			[58.679, -123.68], [58.69, -123.806], [58.66, -123.853], [58.679, -123.88], [58.667, -123.956],
			[58.682, -124.043], [58.654, -124.158], [58.668, -124.429]],
		roads = [["BC 97", 0.5]],
		rewards = ["paint_stonesheep"]},
	{id = "muncho_lake", name = "Muncho Lake", state = "BC", miles = 436, lat = 59.008, lon = -125.771, major = true,
		region = "northrockies", sight = "A long jade-green lake under the mountains, coloured by copper in the rock", via = [[58.65, -124.749], [58.71, -124.905], [58.794, -125.026], [58.806, -125.012], [58.832, -125.022],
			[58.85, -125.061], [58.823, -125.136], [58.852, -125.263], [58.852, -125.409], [58.797, -125.515],
			[58.775, -125.71], [58.895, -125.776]],
		roads = [["BC 97", 0.5]],
		rewards = ["dogsled", "paint_jade", "pet_husky"]},
	{id = "liard_hot_springs", name = "Liard Hot Springs", state = "BC", miles = 471, lat = 59.424, lon = -126.102,
		region = "boreal", sight = "Steaming pools in the forest, warm all year, down a boardwalk over the marsh", via = [[59.043, -125.777], [59.142, -125.865], [59.228, -125.979], [59.315, -125.935], [59.371, -125.963],
			[59.396, -126.067]],
		roads = [["BC 97", 0.5]],
		rewards = ["paint_hotspring"]},
	{id = "watson_lake", name = "Watson Lake", state = "YT", miles = 600, lat = 60.063, lon = -128.712, major = true,
		region = "yukon", sight = "The Sign Post Forest: more than 100,000 signs from home towns all over the world, nailed up by travellers", via = [[59.455, -126.268], [59.547, -126.412], [59.588, -126.564], [59.602, -126.742], [59.659, -126.945],
			[59.623, -127.076], [59.641, -127.138], [59.673, -127.15], [59.724, -127.266], [59.756, -127.471],
			[59.77, -127.478], [59.789, -127.455], [59.818, -127.486], [59.857, -127.402], [59.878, -127.405],
			[59.962, -127.493], [59.997, -127.616], [60.003, -127.922], [59.97, -127.99], [59.956, -128.195],
			[59.934, -128.236], [59.93, -128.477], [59.982, -128.56], [60.007, -128.555]],
		roads = [["BC 97", 0.48]],
		rewards = ["decal_milepost", "paint_signpost"]},
	{id = "teslin", name = "Teslin", state = "YT", miles = 762, lat = 60.169, lon = -132.715,
		region = "yukon", sight = "Over the longest bridge on the highway, across Nisutlin Bay, to a Tlingit village on the lake", via = [[60.051, -128.952], [60.025, -129.018], [60.03, -129.11], [60.093, -129.45], [60.15, -129.626],
			[60.201, -130.095], [60.126, -130.267], [60.066, -130.486], [60.093, -130.661], [60.079, -130.925],
			[60.03, -131.06], [60.012, -131.181], [59.942, -131.24], [59.907, -131.311], [59.887, -131.446],
			[59.933, -131.751], [59.918, -131.905], [59.986, -132.118], [60.006, -132.125], [60.043, -132.284],
			[60.088, -132.354], [60.111, -132.556]],
		roads = [["YT 1", 0.5]],
		rewards = ["paint_nisutlin"]},
	{id = "whitehorse", name = "Whitehorse", state = "YT", miles = 872, lat = 60.722, lon = -135.082, major = true,
		region = "yukon", sight = "The capital of the Yukon, with the old sternwheeler S.S. Klondike on the riverbank", via = [[60.177, -132.783], [60.225, -132.9], [60.489, -133.288], [60.494, -133.425], [60.449, -133.518],
			[60.441, -133.629], [60.384, -133.762], [60.34, -133.999], [60.352, -134.064], [60.497, -134.293],
			[60.56, -134.437], [60.608, -134.951], [60.655, -135.037]],
		roads = [["YT 1", 0.5]],
		rewards = ["hat_raven", "paint_klondike"]},
	{id = "haines_junction", name = "Haines Junction", state = "YT", miles = 967, lat = 60.753, lon = -137.511,
		region = "kluane", sight = "The gateway to Kluane, where the highest mountains in Canada rise straight up from the road", via = [[60.747, -135.142], [60.806, -135.187], [60.819, -135.359], [60.859, -135.473], [60.843, -135.874],
			[60.755, -136.127], [60.811, -136.433], [60.816, -136.882], [60.859, -137.083], [60.833, -137.351],
			[60.798, -137.505]],
		roads = [["YT 1", 0.5]],
		rewards = ["paint_kluane"]},
	{id = "destruction_bay", name = "Destruction Bay", state = "YT", miles = 1032, lat = 61.252, lon = -138.804,
		region = "kluane", sight = "A little town on the shore of Kluane Lake, the biggest lake in the Yukon", via = [[60.798, -137.689], [60.848, -137.791], [60.893, -137.825], [60.921, -137.876], [60.938, -137.989],
			[61.004, -138.183], [61.022, -138.384], [60.993, -138.497], [61.011, -138.522], [61.03, -138.498],
			[61.059, -138.509], [61.101, -138.56], [61.154, -138.558]],
		roads = [["YT 1", 0.5]],
		rewards = ["extra_goldpan", "paint_icefield"]},
	{id = "beaver_creek", name = "Beaver Creek", state = "YT", miles = 1148, lat = 62.383, lon = -140.876,
		region = "boreal", sight = "The westernmost town in Canada, just before the Alaska border", via = [[61.36, -139.014], [61.384, -139.161], [61.438, -139.231], [61.465, -139.24], [61.532, -139.341],
			[61.58, -139.37], [61.64, -139.717], [61.673, -139.733], [61.781, -140.009], [61.897, -140.214],
			[61.967, -140.409], [61.989, -140.564], [62.024, -140.576], [62.077, -140.66], [62.153, -140.686],
			[62.18, -140.671], [62.204, -140.692], [62.263, -140.684], [62.288, -140.779]],
		roads = [["YT 1", 0.5]],
		rewards = ["paint_beringia"]},
	{id = "tok", name = "Tok", state = "AK", miles = 1257, lat = 63.336, lon = -142.985, major = true,
		region = "interior", sight = "The first town in Alaska, a crossroads in the spruce where sled dogs are raised and trained", via = [[62.428, -140.853], [62.47, -140.869], [62.497, -140.859], [62.532, -140.981], [62.578, -140.956],
			[62.603, -140.969], [62.625, -141.019], [62.669, -141.06], [62.711, -141.185], [62.752, -141.207],
			[62.784, -141.259], [62.843, -141.442], [62.924, -141.546], [62.992, -141.687], [63.011, -141.802],
			[63.048, -141.828], [63.069, -141.941], [63.229, -142.245], [63.247, -142.435], [63.319, -142.615]],
		roads = [["YT 1", 0.09], ["AK 2", 0.58]],
		rewards = ["decal_aurora", "paint_tanana"]},
	{id = "delta_junction", name = "Delta Junction", state = "AK", miles = 1365, lat = 64.038, lon = -145.733, major = true,
		region = "interior", sight = "Milepost 1422, the official end of the Alaska Highway, with bison grazing in the fields", via = [[63.389, -143.771], [63.46, -143.846], [63.51, -143.825], [63.673, -144.092], [63.696, -144.311],
			[63.694, -144.608], [63.708, -144.649], [63.765, -144.704]],
		roads = [["AK 2", 0.51]],
		rewards = ["paint_endofhwy"]},
	{id = "north_pole", name = "North Pole", state = "AK", miles = 1447, lat = 64.751, lon = -147.353,
		region = "interior", sight = "A little town where it's Christmas all year, with candy-cane street lights and a giant Santa", via = [[64.102, -145.764], [64.135, -145.805], [64.193, -145.9], [64.26, -146.094], [64.288, -146.477],
			[64.314, -146.561], [64.304, -146.668], [64.339, -146.861], [64.398, -146.92], [64.427, -146.896],
			[64.466, -146.922], [64.478, -146.98], [64.513, -146.971], [64.536, -147.02], [64.624, -147.068],
			[64.702, -147.142]],
		roads = [["AK 2", 0.5]],
		rewards = ["decal_northpole", "paint_candycane"]},
	{id = "fairbanks", name = "Fairbanks", state = "AK", miles = 1460, lat = 64.837, lon = -147.705, major = true,
		region = "interior", sight = "The Golden Heart City on the Chena River, under the midnight sun in summer and the northern lights in winter", via = [[64.812, -147.592], [64.821, -147.707]],
		roads = [["AK 2", 0.53]],
		rewards = ["paint_aurora"]},
]


## The Road to Hana: up Maui's rainy north shore on HI 36 and HI 360, round
## more than six hundred bends and over fifty one-lane bridges, past
## waterfalls, bamboo and black-sand beaches to Hana and the pools of 'Ohe'o.
const HANA := [
	{id = "kahului", name = "Kahului", state = "HI", miles = 0, lat = 20.893, lon = -156.464, major = true,
		region = "northshore", sight = "Mile 0 by the harbour, Haleakala's long green slopes rising behind",
		rewards = []},
	{id = "paia", name = "Pa'ia", state = "HI", miles = 7, lat = 20.915, lon = -156.383, major = true,
		region = "northshore", sight = "An old sugar town of painted wooden shops, the last gas before Hana", via = [[20.879, -156.433], [20.904, -156.415]],
		roads = [["HI 36", 0.5]],
		rewards = ["paint_paia"]},
	{id = "hookipa", name = "Ho'okipa", state = "HI", miles = 9, lat = 20.934, lon = -156.355,
		region = "northshore", sight = "Windsurfers flying off the waves, and green sea turtles asleep on the sand",
		roads = [["HI 36", 0.5]],
		rewards = ["decal_plumeria", "paint_hookipa"]},
	{id = "maui_twin_falls", name = "Twin Falls", state = "HI", miles = 18, lat = 20.912, lon = -156.243,
		region = "rainforest", sight = "Mile marker 2 on HI 360: a short walk through the guavas to the first waterfalls", via = [[20.938, -156.343], [20.934, -156.338], [20.938, -156.338], [20.93, -156.324], [20.93, -156.309],
			[20.918, -156.298], [20.926, -156.282], [20.918, -156.265], [20.912, -156.266], [20.915, -156.252]],
		roads = [["HI 36", 0.39]],
		rewards = ["paint_twinfalls"]},
	{id = "kaumahina", name = "Kaumahina", state = "HI", miles = 28, lat = 20.872, lon = -156.169,
		region = "rainforest", sight = "A wayside in the rainbow eucalyptus, looking down the coast to Ke'anae", via = [[20.904, -156.234], [20.904, -156.227], [20.897, -156.224], [20.899, -156.22], [20.888, -156.214],
			[20.882, -156.2], [20.878, -156.2], [20.878, -156.19], [20.866, -156.176]],
		roads = [["HI 360", 0.5]],
		rewards = ["paint_eucalyptus"]},
	{id = "keanae", name = "Ke'anae", state = "HI", miles = 32, lat = 20.859, lon = -156.149, major = true,
		region = "rainforest", sight = "Taro patches on a lava peninsula, waves crashing on the black rocks, and banana bread", via = [[20.855, -156.169], [20.863, -156.162], [20.855, -156.16]],
		roads = [["HI 360", 0.5]],
		rewards = ["outrigger", "paint_taro"]},
	{id = "wailua_overlook", name = "Wailua Overlook", state = "HI", miles = 34, lat = 20.848, lon = -156.136,
		region = "rainforest", sight = "Looking down on the village of Wailua and its church built of coral",
		roads = [["HI 360", 0.5]],
		rewards = ["hat_hibiscus", "paint_wailua"]},
	{id = "three_bears", name = "Three Bears Falls", state = "HI", miles = 39, lat = 20.814, lon = -156.12,
		region = "rainforest", sight = "Upper Waikani Falls, three streams side by side, right by the road", via = [[20.842, -156.14], [20.833, -156.139], [20.834, -156.135], [20.822, -156.138]],
		roads = [["HI 360", 0.5]],
		rewards = ["paint_threebears"]},
	{id = "nahiku", name = "Nahiku", state = "HI", miles = 44, lat = 20.799, lon = -156.065,
		region = "rainforest", sight = "Fruit stands and a coffee shack in the jungle, coconuts and smoked breadfruit",
		roads = [["HI 360", 0.5]],
		rewards = ["extra_ukulele", "paint_nahiku"]},
	{id = "waianapanapa", name = "Wai'anapanapa", state = "HI", miles = 48, lat = 20.782, lon = -156.006, major = true,
		region = "hanacoast", sight = "A black-sand beach of lava pebbles, sea arches and a cave pool", via = [[20.783, -156.029]],
		roads = [["HI 360", 0.5]],
		rewards = ["decal_gecko", "paint_blacksand"]},
	{id = "hana_town", name = "Hana", state = "HI", miles = 50, lat = 20.758, lon = -155.99, major = true,
		region = "hanacoast", sight = "A quiet ranch town round a bay, at the end of the famous road",
		roads = [["HI 360", 0.5]],
		rewards = ["paint_hanabay", "pet_nene"]},
	{id = "hamoa", name = "Hamoa Beach", state = "HI", miles = 53, lat = 20.718, lon = -155.993,
		region = "hanacoast", sight = "A crescent of sand under the cliffs, the waves rolling in from the open Pacific", via = [[20.737, -155.985], [20.73, -155.993]],
		roads = [["HI 360", 0.5]],
		rewards = ["paint_hamoa"]},
	{id = "wailua_falls", name = "Wailua Falls", state = "HI", miles = 56, lat = 20.687, lon = -156.019,
		region = "hanacoast", sight = "A waterfall pouring eighty feet straight down beside the road", via = [[20.693, -156.003]],
		roads = [["HI 360", 0.5]],
		rewards = ["decal_rainbow", "paint_plumeria"]},
	{id = "kipahulu", name = "Kipahulu", state = "HI", miles = 60, lat = 20.663, lon = -156.045, major = true,
		region = "hanacoast", sight = "The Pools of 'Ohe'o in Haleakala National Park, and the bamboo forest on the Pipiwai Trail", via = [[20.674, -156.041]],
		roads = [["HI 360", 0.5]],
		rewards = ["paint_oheo"]},
]


const ICEFIELDS := [
	{id = "banff", name = "Banff", state = "AB", miles = 0, lat = 51.189, lon = -115.58, major = true,
		region = "bowvalley", sight = "A mountain town under Cascade Mountain, with hot springs and a castle of a hotel by the falls",
		rewards = []},
	{id = "johnston_canyon", name = "Johnston Canyon", state = "AB", miles = 14, lat = 51.245, lon = -115.84,
		region = "bowvalley", sight = "Catwalks bolted to the canyon walls, out over the creek to the Lower Falls", via = [[51.169, -115.656], [51.168, -115.694], [51.175, -115.716], [51.214, -115.761]],
		roads = [["AB 1", 0.12], ["AB 1A", 0.63]],
		rewards = ["paint_johnston"]},
	{id = "lake_louise", name = "Lake Louise", state = "AB", miles = 37, lat = 51.426, lon = -116.172, major = true,
		region = "bowvalley", sight = "A milky turquoise lake below the Victoria Glacier, canoes for hire at the boathouse", via = [[51.298, -115.991]],
		roads = [["AB 1A", 0.44]],
		rewards = ["hat_toque", "paint_louise"]},
	{id = "hector_lake", name = "Hector Lake", state = "AB", miles = 53, lat = 51.587, lon = -116.31,
		region = "icefields", sight = "The first big lake of the Parkway, green in the valley below Mount Hector", via = [[51.446, -116.214], [51.488, -116.251]],
		roads = [["AB 93", 0.63]],
		rewards = ["paint_hector"]},
	{id = "bow_lake", name = "Bow Lake", state = "AB", miles = 63, lat = 51.674, lon = -116.45,
		region = "icefields", sight = "A red-roofed lodge on the shore, the Crowfoot and Bow glaciers hanging above", via = [[51.619, -116.317], [51.639, -116.336], [51.655, -116.38], [51.661, -116.434]],
		roads = [["AB 93", 0.5]],
		rewards = ["decal_mapleleaf", "paint_bowlake"]},
	{id = "peyto_lake", name = "Peyto Lake", state = "AB", miles = 67, lat = 51.72, lon = -116.495, major = true,
		region = "icefields", sight = "From Bow Summit, the highest point of the road: a lake as blue as a crayon, shaped like a wolf's head",
		roads = [["AB 93", 0.5]],
		rewards = ["paint_peyto"]},
	{id = "mistaya", name = "Mistaya Canyon", state = "AB", miles = 81, lat = 51.885, lon = -116.688,
		region = "icefields", sight = "A river squeezed through a twisting slot of rock, with a natural bridge across", via = [[51.757, -116.526], [51.788, -116.572], [51.848, -116.624], [51.86, -116.658]],
		roads = [["AB 93", 0.5]],
		rewards = ["paint_mistaya"]},
	{id = "saskatchewan_crossing", name = "Saskatchewan Crossing", state = "AB", miles = 88, lat = 51.969, lon = -116.716,
		region = "icefields", sight = "The only stop for a hundred miles: fuel, a cafe and the North Saskatchewan River", via = [[51.918, -116.723], [51.95, -116.712]],
		roads = [["AB 93", 0.5]],
		rewards = ["extra_bearbell", "paint_crossing"]},
	{id = "weeping_wall", name = "Weeping Wall", state = "AB", miles = 104, lat = 52.12, lon = -116.982,
		region = "icefields", sight = "Waterfalls streaming down a cliff right beside the road, frozen solid for ice climbers in winter", via = [[51.988, -116.805], [52.037, -116.854], [52.07, -116.916]],
		roads = [["AB 93", 0.5]],
		rewards = ["paint_weeping"]},
	{id = "columbia_icefield", name = "Columbia Icefield", state = "AB", miles = 120, lat = 52.219, lon = -117.228, major = true,
		region = "icefields", sight = "The Athabasca Glacier coming down almost to the road, and a glass walkway out over the gorge", via = [[52.142, -116.994], [52.17, -117.036], [52.17, -117.073], [52.177, -117.056], [52.186, -117.07],
			[52.197, -117.102], [52.192, -117.127], [52.217, -117.17]],
		roads = [["AB 93", 0.5]],
		rewards = ["snowcoach", "decal_glacier", "paint_athabasca", "pet_goat"]},
	{id = "sunwapta_falls", name = "Sunwapta Falls", state = "AB", miles = 150, lat = 52.535, lon = -117.638,
		region = "athabasca", sight = "A river dropping into a deep gorge round an island of pines", via = [[52.293, -117.327], [52.347, -117.34], [52.434, -117.41], [52.46, -117.458], [52.467, -117.492],
			[52.506, -117.551]],
		roads = [["AB 93", 0.5]],
		rewards = ["paint_sunwapta"]},
	{id = "athabasca_falls", name = "Athabasca Falls", state = "AB", miles = 164, lat = 52.662, lon = -117.879, major = true,
		region = "athabasca", sight = "The whole Athabasca River thundering through a slot it carved in the quartzite", via = [[52.583, -117.739], [52.588, -117.786], [52.61, -117.839], [52.631, -117.863]],
		roads = [["AB 93", 0.5]],
		rewards = ["paint_quartzite"]},
	{id = "jasper", name = "Jasper", state = "AB", miles = 183, lat = 52.867, lon = -118.093, major = true,
		region = "athabasca", sight = "A railway town where elk graze on the lawns, under Pyramid Mountain", via = [[52.674, -117.88], [52.685, -117.866], [52.716, -117.873], [52.732, -117.906], [52.741, -117.958],
			[52.805, -118.017], [52.813, -118.05]],
		roads = [["AB 93", 0.5]],
		rewards = ["paint_pyramid"]},
]

## Death Valley to Yosemite: from Badwater, the lowest place in North
## America, across Death Valley on CA 190, up the Owens Valley under the
## Sierra Nevada on US 395, and over Tioga Pass on CA 120 to Yosemite Valley.
const SIERRA := [
	{id = "badwater", name = "Badwater Basin", state = "CA", miles = 0, lat = 36.274, lon = -116.793, major = true,
		region = "deathvalley", sight = "Salt flats 282 feet below sea level, the lowest place in North America",
		rewards = []},
	{id = "furnace_creek", name = "Furnace Creek", state = "CA", miles = 14, lat = 36.457, lon = -116.865,
		region = "deathvalley", sight = "Date palms, a giant thermometer, and the hottest air ever measured on Earth", via = [[36.385, -116.852], [36.447, -116.852]],
		roads = [["CA 178", 0.4], ["CA 190", 0.95]],
		rewards = ["pet_roadrunner", "decal_thermometer", "paint_artists"]},
	{id = "stovepipe_wells", name = "Mesquite Dunes", state = "CA", miles = 37, lat = 36.606, lon = -117.114, major = true,
		region = "deathvalley", sight = "Sand dunes rippling up to the mountains, by the old Stovepipe Wells", via = [[36.542, -116.886], [36.57, -116.911], [36.64, -117.031], [36.602, -117.095]],
		roads = [["CA 190", 0.5]],
		rewards = ["buggy", "paint_dunes"]},
	{id = "panamint_springs", name = "Panamint Springs", state = "CA", miles = 70, lat = 36.34, lon = -117.468,
		region = "deathvalley", sight = "A little resort at the edge of the Panamint Valley, after the long climb over Towne Pass", via = [[36.607, -117.146], [36.564, -117.199], [36.446, -117.244], [36.415, -117.274], [36.347, -117.301]],
		roads = [["CA 190", 0.5]],
		rewards = ["extra_fan", "paint_panamint"]},
	{id = "lone_pine", name = "Lone Pine", state = "CA", miles = 120, lat = 36.606, lon = -118.063, major = true,
		region = "eastsierra", sight = "Mount Whitney over the Alabama Hills, where they filmed the old Westerns", via = [[36.34, -117.512], [36.358, -117.529], [36.344, -117.54], [36.353, -117.571], [36.38, -117.596],
			[36.316, -117.678], [36.336, -117.75], [36.373, -117.8], [36.417, -117.815], [36.524, -117.904],
			[36.573, -117.994], [36.579, -118.058]],
		roads = [["CA 190", 0.31], ["CA 136", 0.79]],
		rewards = ["hat_desertcap", "paint_whitney", "paint_alabama"]},
	{id = "manzanar", name = "Manzanar", state = "CA", miles = 130, lat = 36.734, lon = -118.149,
		region = "eastsierra", sight = "A wartime camp, kept so it's remembered, under the snowy peaks", via = [[36.673, -118.097]],
		roads = [["US 395", 0.5]],
		rewards = []},
	{id = "independence_ca", name = "Independence", state = "CA", miles = 136, lat = 36.803, lon = -118.2,
		region = "eastsierra", sight = "A quiet old courthouse town on the Owens River",
		roads = [["US 395", 0.5]],
		rewards = ["paint_inyo"]},
	{id = "big_pine", name = "Big Pine", state = "CA", miles = 162, lat = 37.165, lon = -118.29,
		region = "eastsierra", sight = "The road up to the bristlecone pines, the oldest trees on Earth", via = [[36.836, -118.228], [36.89, -118.242], [37.054, -118.234]],
		roads = [["US 395", 0.5]],
		rewards = ["paint_bristlecone"]},
	{id = "bishop", name = "Bishop", state = "CA", miles = 178, lat = 37.363, lon = -118.395, major = true,
		region = "eastsierra", sight = "Climbers, anglers and a famous old Dutch bakery, under the eastern Sierra", via = [[37.231, -118.347], [37.332, -118.395]],
		roads = [["US 395", 0.5]],
		rewards = ["paint_bishop"]},
	{id = "mammoth_lakes", name = "Mammoth Lakes", state = "CA", miles = 220, lat = 37.648, lon = -118.971,
		region = "highsierra", sight = "A ski town on an old volcano, with a lake at every turn", via = [[37.376, -118.398], [37.376, -118.465], [37.408, -118.548], [37.442, -118.572], [37.512, -118.586],
			[37.524, -118.621], [37.557, -118.653], [37.576, -118.757], [37.616, -118.814]],
		roads = [["US 395", 0.4], ["CA 203", 0.9]],
		rewards = ["paint_mammoth"]},
	{id = "june_lake", name = "June Lake", state = "CA", miles = 240, lat = 37.812, lon = -119.053,
		region = "highsierra", sight = "A horseshoe of lakes with aspens round the shore", via = [[37.641, -118.918], [37.756, -118.986]],
		roads = [["CA 203", 0.07], ["US 395", 0.52], ["CA 158", 0.93]],
		rewards = ["paint_junelake"]},
	{id = "mono_lake", name = "Mono Lake", state = "CA", miles = 254, lat = 37.95, lon = -119.111, major = true,
		region = "eastsierra", sight = "A salty old lake full of towers of tufa, and gulls on its islands", via = [[37.86, -119.085]],
		roads = [["CA 158", 0.1], ["US 395", 0.6]],
		rewards = ["paint_mono"]},
	{id = "tioga_pass", name = "Tioga Pass", state = "CA", miles = 267, lat = 37.911, lon = -119.258,
		region = "highsierra", sight = "The highest road pass in California, at 9,943 feet", via = [[37.93, -119.169], [37.948, -119.189], [37.953, -119.225], [37.936, -119.232], [37.938, -119.249]],
		roads = [["CA 120", 0.53]],
		rewards = ["paint_tioga"]},
	{id = "tuolumne", name = "Tuolumne Meadows", state = "CA", miles = 274, lat = 37.874, lon = -119.359,
		region = "highsierra", sight = "A wide green meadow with a river winding through it and granite domes all round", via = [[37.879, -119.276]],
		roads = [["CA 120", 0.5]],
		rewards = ["paint_tuolumne"]},
	{id = "olmsted_point", name = "Olmsted Point", state = "CA", miles = 284, lat = 37.811, lon = -119.484,
		region = "highsierra", sight = "Bare granite slabs, with Half Dome far off down Tenaya Canyon", via = [[37.881, -119.401], [37.873, -119.426]],
		roads = [["CA 120", 0.5]],
		rewards = ["paint_olmsted"]},
	{id = "yosemite_valley", name = "Yosemite Valley", state = "CA", miles = 329, lat = 37.745, lon = -119.594, major = true,
		region = "highsierra", sight = "El Capitan, Half Dome and waterfalls pouring off the valley walls", via = [[37.818, -119.516], [37.808, -119.567], [37.815, -119.581], [37.851, -119.573], [37.839, -119.592],
			[37.858, -119.645], [37.831, -119.702], [37.79, -119.724], [37.769, -119.771], [37.756, -119.772],
			[37.759, -119.805], [37.739, -119.772], [37.744, -119.758], [37.732, -119.761], [37.713, -119.731],
			[37.728, -119.714], [37.717, -119.665], [37.727, -119.615]],
		roads = [["CA 120", 0.6], ["Northside Drive", 0.93]],
		rewards = ["decal_halfdome", "paint_halfdome"]},
]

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
	{id = "southwest", name = "Canyon Country", from = "Las Vegas", to = "Hoover Dam", shield = "12", sign = "sign12",
		bounds = [-116.4, -108.4, 39.6, 34.7], lon_scale = 0.8, seas = [], stops = SOUTHWEST},
	{id = "newengland", name = "New England Coast", from = "Philadelphia", to = "Acadia", shield = "1", sign = "sign_us1",
		bounds = [-75.6, -67.4, 45.3, 39.6], lon_scale = 0.74,
		seas = [["ATLANTIC\nOCEAN", [41.2, -69.6]], ["Gulf of Maine", [43.3, -68.9]], ["Long Island Sound", [41.08, -72.85]]],
		stops = NEW_ENGLAND},
	{id = "colorado", name = "Colorado Rockies", from = "Denver", to = "Pikes Peak", shield = "24", sign = "sign_us24",
		bounds = [-107.1, -103.9, 40.9, 37.1], lon_scale = 0.78, seas = [], stops = COLORADO},
	{id = "cascades", name = "Cascade Volcanoes", from = "Seattle", to = "Crater Lake", shield = "97", sign = "sign_us97",
		bounds = [-123.5, -120.3, 47.9, 42.6], lon_scale = 0.71, seas = [["Puget\nSound", [47.45, -122.6]]], stops = CASCADES},
	{id = "hillcountry", name = "Hill Country and Big Bend", from = "San Antonio", to = "Santa Elena Canyon", shield = "90",
		sign = "sign_us90", bounds = [-104.4, -97.4, 31.2, 28.9], lon_scale = 0.87, seas = [], stops = HILL_COUNTRY},
	{id = "greatlakes", name = "Great Lakes", from = "Sleeping Bear Dunes", to = "Duluth", shield = "2",
		sign = "sign_us2", bounds = [-92.5, -83.9, 47.75, 44.5], lon_scale = 0.69, seas = [], stops = GREAT_LAKES},
	{id = "pioneer", name = "Pioneer Trail", from = "Independence", to = "Oregon City", shield = "26",
		sign = "sign_us26", bounds = [-123.3, -93.7, 46.3, 38.4], lon_scale = 0.75, seas = [], stops = PIONEER},
	{id = "bigsky", name = "Big Sky Country", from = "Jackson", to = "St. Mary", shield = "89",
		sign = "sign_us89", bounds = [-114.7, -109.6, 49.1, 43.2], lon_scale = 0.69, seas = [], stops = BIG_SKY},
	{id = "atlantic", name = "Atlantic Coast", from = "Cape Hatteras", to = "St. Augustine", shield = "17",
		sign = "sign_us17", bounds = [-82.0, -75.2, 36.3, 29.6], lon_scale = 0.84,
		seas = [["ATLANTIC\nOCEAN", [31.6, -78.6]], ["Pamlico\nSound", [35.35, -76.0]]], stops = ATLANTIC},
	{id = "lincoln", name = "Lincoln Highway", from = "Times Square", to = "San Francisco", shield = "30",
		sign = "sign_us30", bounds = [-124.2, -72.8, 43.0, 37.0], lon_scale = 0.77,
		seas = [["ATLANTIC\nOCEAN", [39.4, -73.2]], ["PACIFIC\nOCEAN", [37.2, -123.7]]], stops = LINCOLN},
	{id = "alaska", name = "Alaska Highway", from = "Dawson Creek", to = "Fairbanks", shield = "AK",
		sign = "sign_akhwy", bounds = [-150.5, -118.5, 65.6, 54.9], lon_scale = 0.47, seas = [], stops = ALASKA},
	{id = "hana", name = "Road to Hana", from = "Kahului", to = "Kipahulu", shield = "360",
		sign = "sign_hi360", bounds = [-156.55, -155.9, 21.0, 20.6], lon_scale = 0.93,
		seas = [["PACIFIC\nOCEAN", [20.97, -156.1]]], stops = HANA},
	{id = "icefields", name = "Icefields Parkway", from = "Banff", to = "Jasper", shield = "93",
		sign = "sign_ab93", bounds = [-118.45, -115.3, 53.05, 51.0], lon_scale = 0.62, seas = [], stops = ICEFIELDS},
	{id = "sierra", name = "Death Valley to Yosemite", from = "Badwater", to = "Yosemite Valley", shield = "395",
		sign = "sign_us395", bounds = [-120.0, -116.3, 38.35, 35.95], lon_scale = 0.8, seas = [], stops = SIERRA},
]

## State names as the map has them, for each stop's state.
const STATE_NAMES := {
	IL = "ILLINOIS", MO = "MISSOURI", KS = "KANSAS", OK = "OKLAHOMA", TX = "TEXAS", NM = "NEW MEXICO",
	AZ = "ARIZONA", CA = "CALIFORNIA", OR = "OREGON", WA = "WASHINGTON", MN = "MINNESOTA", WI = "WISCONSIN",
	IA = "IOWA", TN = "TENNESSEE", MS = "MISSISSIPPI", LA = "LOUISIANA", MA = "MASSACHUSETTS", NY = "NEW YORK",
	PA = "PENNSYLVANIA", OH = "OHIO", IN = "INDIANA", SD = "SOUTH DAKOTA", WY = "WYOMING", MT = "MONTANA", ID = "IDAHO",
	VA = "VIRGINIA", NC = "NORTH CAROLINA", AL = "ALABAMA", FL = "FLORIDA",
	NV = "NEVADA", UT = "UTAH", CT = "CONNECTICUT", RI = "RHODE ISLAND", NH = "NEW HAMPSHIRE", ME = "MAINE",
	# And the rest, for towns near the road just over a state line.
	AK = "ALASKA", AR = "ARKANSAS", CO = "COLORADO", DE = "DELAWARE", GA = "GEORGIA", HI = "HAWAII",
	KY = "KENTUCKY", MD = "MARYLAND", MI = "MICHIGAN", NE = "NEBRASKA", NJ = "NEW JERSEY", ND = "NORTH DAKOTA",
	SC = "SOUTH CAROLINA", VT = "VERMONT", WV = "WEST VIRGINIA", DC = "DISTRICT OF COLUMBIA",
	# Canada, for the Alaska Highway.
	BC = "British Columbia", YT = "Yukon", AB = "Alberta",
}



## Stops added to a trip after it first came out (Philadelphia, December
## 2026), so a save from before is put back between the same two stops.
const STOPS_ADDED := {newengland = ["philadelphia"]}


## Each trip's stop miles before they were measured along the real roads
## (December 2026). Saves from then only kept feet into the trip; this puts
## them at the same place between the same two stops. Newer saves keep their
## own copy (see GameState.save_game).
const MILES_BEFORE_ROADS := {
	route66 = [0, 7, 22, 45, 100, 200, 300, 405, 515, 585, 695, 800, 1060, 1170, 1345, 1485, 1580, 1610, 1670,
		1700, 1820, 1880, 2025, 2100, 2175],
	pacific = [0, 20, 95, 190, 235, 300, 330, 375, 450, 515, 610, 665, 760, 845, 870, 975, 1025, 1075, 1190, 1220,
		1340, 1400],
	river = [0, 30, 120, 200, 330, 390, 500, 620, 700, 780, 880, 990, 1110, 1160, 1330, 1410, 1530, 1620, 1700,
		1800, 1890, 1960],
	i90 = [0, 47, 125, 170, 315, 400, 460, 555, 650, 765, 905, 1010, 1160, 1210, 1480, 1630, 1700, 1945, 1975,
		2165, 2295, 2435, 2520, 2640, 2805, 2835, 3065, 3115],
	blueridge = [0, 32, 52, 105, 190, 225, 280, 400, 410, 430, 465, 490, 515, 575, 610, 650, 830, 850, 905, 1060,
		1160, 1240, 1290, 1330],
	gulf = [0, 55, 85, 145, 195, 235, 285, 335, 400, 560, 680, 740, 815, 850, 885, 970, 1005, 1035, 1055, 1090,
		1105, 1145],
}


## Where `at` feet into `trip` was when its stops were at `old_miles`: the
## same fraction of the way between the same two stops now.
static func remap_feet(trip: Dictionary, at: int, old_miles: Array) -> int:
	var stops: Array = trip.stops
	if old_miles.size() != stops.size():
		# Stops added to a trip since the save was made: map the old miles
		# onto the stops that were there then.
		var added: Array = STOPS_ADDED.get(trip.id, [])
		stops = stops.filter(func(stop): return not stop.id in added)
		if old_miles.size() != stops.size():
			return clampi(at, 0, trip_feet(trip) - 1)
	for i in range(1, stops.size()):
		var from: int = int(old_miles[i - 1]) * FEET_PER_MILE
		var to: int = int(old_miles[i]) * FEET_PER_MILE
		if at < to or i == stops.size() - 1:
			var t := clampf(float(at - from) / maxf(1.0, to - from), 0.0, 1.0)
			var new_from := feet_at(stops[i - 1])
			return clampi(new_from + roundi(t * (feet_at(stops[i]) - new_from)), 0, trip_feet(trip) - 1)
	return 0


## Every state with a stop on one of the trips.
static func all_states() -> Array:
	var states := {}
	for trip in TRIPS:
		for stop in trip.stops:
			states[stop.state] = true
	return states.keys()


## The passport's stamps (see Passport): the states A to Z by name, then
## Canada's provinces and territories, PASSPORT_PAGE to a page.
const PASSPORT_CANADA := ["AB", "BC", "YT"]
const PASSPORT_PAGE := 24


static func passport_order() -> Array:
	var states := all_states()
	states.sort_custom(func(a, b):
		if (a in PASSPORT_CANADA) != (b in PASSPORT_CANADA):
			return b in PASSPORT_CANADA
		return str(STATE_NAMES.get(a, a)) < str(STATE_NAMES.get(b, b)))
	return states


## The states on each page of the passport, in order.
static func passport_pages() -> Array:
	var order := passport_order()
	var out := []
	for i in ceili(order.size() / float(PASSPORT_PAGE)):
		out.append(order.slice(i * PASSPORT_PAGE, (i + 1) * PASSPORT_PAGE))
	return out


## How many of the passport's pages have every stamp, from the states seen.
static func passport_full_pages(seen: Dictionary) -> int:
	return passport_pages().filter(func(page): return page.all(func(code): return seen.has(code))).size()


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


## The road of `trip` from its start to `at` feet in, as [lon, lat]
## points through its via points; the whole road if `at` is past the end.
static func road_line(trip: Dictionary, at: int) -> PackedVector2Array:
	var line := PackedVector2Array([Vector2(trip.stops[0].lon, trip.stops[0].lat)])
	for i in range(1, trip.stops.size()):
		var stop: Dictionary = trip.stops[i]
		var piece := PackedVector2Array([line[-1]])
		for via in stop.get("via", []):
			piece.append(Vector2(via[1], via[0]))
		piece.append(Vector2(stop.lon, stop.lat))
		var stop_at := Route.feet_at(stop)
		if stop_at <= at:
			line.append_array(piece.slice(1))
			continue
		var from := Route.feet_at(trip.stops[i - 1])
		var length := 0.0
		for j in range(1, piece.size()):
			length += piece[j - 1].distance_to(piece[j])
		var left := length * clampf(float(at - from) / maxf(1.0, stop_at - from), 0.0, 1.0)
		for j in range(1, piece.size()):
			var step := piece[j - 1].distance_to(piece[j])
			if step >= left:
				if left > 0.0:
					line.append(piece[j - 1].lerp(piece[j], left / maxf(step, 0.0001)))
				break
			line.append(piece[j])
			left -= step
		break
	return line


## The road of `trip` from `from` feet in to `to` feet in (`from` <= `to`),
## as [lon, lat] points through its via points.
static func road_between(trip: Dictionary, from: int, to: int) -> PackedVector2Array:
	var before := road_line(trip, from)
	var whole := road_line(trip, to)
	var line := PackedVector2Array([before[-1]])
	for i in range(before.size() - 1, whole.size()):
		if not whole[i].is_equal_approx(line[-1]):
			line.append(whole[i])
	return line


## How long a trip is.
static func trip_feet(trip: Dictionary) -> int:
	return trip.stops[-1].miles * FEET_PER_MILE


## Feet from the start of a stop's trip.
static func feet_at(stop: Dictionary) -> int:
	return stop.miles * FEET_PER_MILE


## Where a trip goes on to each road, in feet into the trip: [[feet, road], ...]
## in order, from each stop's `roads` (the leg into it). Kept per trip, as
## it's asked after every key.
static func road_marks(trip: Dictionary) -> Array:
	var length := trip_feet(trip)
	var kept: Array = _road_marks.get(trip.id, [])
	if not kept.is_empty() and kept[0] == length:
		return kept[1]
	var marks := []
	for i in range(1, trip.stops.size()):
		var a: Dictionary = trip.stops[i - 1]
		var b: Dictionary = trip.stops[i]
		for road in b.get("roads", []):
			marks.append([feet_at(a) + int((feet_at(b) - feet_at(a)) * float(road[1])), str(road[0])])
	marks.sort_custom(func(x, y): return x[0] < y[0])
	_road_marks[trip.id] = [length, marks]
	return marks


static var _road_marks := {}
const TOWN_MARKS_DATA := "res://data/route_town_marks.json"
static var _town_marks := {}


## Where each trip passes the towns along its road: trip id -> [[feet, town
## index in MapShapes.route_towns()], ...] in order. From
## data/route_town_marks.json, so start-up needn't read all the towns.
static func town_marks() -> Dictionary:
	if _town_marks.is_empty():
		var file := FileAccess.open(TOWN_MARKS_DATA, FileAccess.READ)
		var parsed = JSON.parse_string(file.get_as_text()) if file else null
		if parsed is Dictionary:
			for id in parsed:
				var flat: Array = parsed[id]
				var marks := []
				marks.resize(flat.size() / 2)
				for i in marks.size():
					marks[i] = [int(flat[i * 2] * FEET_PER_MILE), int(flat[i * 2 + 1])]
				_town_marks[id] = marks
	return _town_marks


## Every road the trips take, in the order you'd first meet them going
## through the trips in turn: [{road, trips: [trip, ...]}, ...].
static func all_roads() -> Array:
	var roads := []
	var index := {}
	for trip in TRIPS:
		for mark in road_marks(trip):
			if not index.has(mark[1]):
				index[mark[1]] = roads.size()
				roads.append({road = mark[1], trips = []})
			var entry: Dictionary = roads[index[mark[1]]]
			if not entry.trips.has(trip):
				entry.trips.append(trip)
	return roads


## A town along the road, by its index in MapShapes.route_towns(): {name,
## state (its two letters, or "" if it can't be told), population (0 if
## unknown)}.
static func town_info(index: int) -> Dictionary:
	var town: Array = MapShapes.route_towns()[index]
	var state := MapShapes.state_at(town[1], town[2])
	return {name = town[0], state = state_code(state), population = int(town[3])}


## A state's two letters from its name on the map, e.g. "MAINE" -> "ME".
static func state_code(map_name: String) -> String:
	for code in STATE_NAMES:
		if STATE_NAMES[code] == map_name:
			return code
	return ""


## How many different things are named in `marks` across every trip.
static func distinct_marks(marks_by_trip: Dictionary) -> int:
	var seen := {}
	for id in marks_by_trip:
		for mark in marks_by_trip[id]:
			seen[mark[1]] = true
	return seen.size()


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


## The stops reached going backwards from `from` down to `to` feet into a
## trip, in the order you reach them (the start isn't counted).
static func stops_between_back(trip: Dictionary, from: int, to: int) -> Array:
	var passed: Array = trip.stops.filter(func(stop): return feet_at(stop) < from and feet_at(stop) >= to)
	passed.reverse()
	return passed


## Whether a stop is the end of its trip.
static func is_trip_end(stop: Dictionary) -> bool:
	return trip_of(stop).stops[-1].id == stop.id


## The trip a stop is on.
static func trip_of(stop: Dictionary) -> Dictionary:
	if _stop_trips.is_empty():
		for trip in TRIPS:
			for other in trip.stops:
				if not _stop_trips.has(other.id):
					_stop_trips[other.id] = trip
	return _stop_trips.get(stop.id, TRIPS[0])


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
	if _reward_stops.is_empty():
		for trip in TRIPS:
			for stop in trip.stops:
				for reward in stop.rewards:
					if not _reward_stops.has(reward):
						_reward_stops[reward] = stop
	return _reward_stops.get(id, {})


## Built once, on first use: the stop that gives each reward, and the trip
## each stop is on (the garage asks these hundreds of times a page).
static var _reward_stops := {}
static var _stop_trips := {}
