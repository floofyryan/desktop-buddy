class_name Souvenirs
## Knick-knacks from famous places along the road: you pick one up as the
## trip goes past (within `near` miles of it, 12 unless it says), and they're
## kept on the shelf in the Garage's Postcards tab. Each has its art in
## art/souvenirs/<id>.png (tools/make_souvenirs.py).

const NEAR := 12.0  ## miles

const LIST := [
	# Route 66.
	{id = "rocket", name = "Little Rocket", place = "Wilmington, IL", lat = 41.30, lon = -88.15,
		desc = "From the giant fibreglass spaceman who stands by the road holding his rocket."},
	{id = "blue_whale", name = "Blue Whale", place = "Catoosa, OK", lat = 36.32, lon = -95.57,
		desc = "A tiny copy of the smiling concrete whale in the pond."},
	{id = "spray_can", name = "Spray Can", place = "Cadillac Ranch, TX", lat = 35.19, lon = -101.99,
		desc = "Everyone leaves their mark on the buried Cadillacs."},
	{id = "meteorite", name = "Meteorite", place = "Meteor Crater, AZ", lat = 35.03, lon = -111.02,
		desc = "A little lump of iron from space, 50,000 years old."},
	{id = "petrified_wood", name = "Petrified Wood", place = "Petrified Forest, AZ", lat = 34.91, lon = -109.81,
		desc = "A slice of log turned to rainbow stone (from the gift shop, not the park!)."},
	{id = "ferris_wheel", name = "Ferris Wheel", place = "Santa Monica, CA", lat = 34.01, lon = -118.50,
		desc = "The wheel on the pier at the end of the trail."},
	# The Pacific Coast.
	{id = "sea_otter", name = "Sea Otter", place = "Monterey, CA", lat = 36.60, lon = -121.90,
		desc = "A plush otter, floating on its back with a shell."},
	{id = "cable_car", name = "Cable Car", place = "San Francisco, CA", lat = 37.79, lon = -122.41,
		desc = "Clang clang! A little cable car for the hills."},
	{id = "redwood_cone", name = "Redwood Cone", place = "Avenue of the Giants, CA", lat = 40.30, lon = -123.90,
		desc = "A cone no bigger than an olive, from a tree as tall as a skyscraper."},
	{id = "space_needle", name = "Space Needle", place = "Seattle, WA", lat = 47.62, lon = -122.35,
		desc = "The tower on its three legs, with its saucer on top."},
	# The Great River Road.
	{id = "headwaters", name = "Headwaters Jar", place = "Lake Itasca, MN", lat = 47.24, lon = -95.20,
		desc = "A jar of water from where the Mississippi begins."},
	{id = "blue_ox", name = "Blue Ox", place = "Bemidji, MN", lat = 47.47, lon = -94.88,
		desc = "Babe, the giant lumberjack's blue ox, who stands by the lake."},
	{id = "twine", name = "Ball of Twine", place = "Darwin, MN", lat = 45.096, lon = -94.41, near = 32.0,
		desc = "A short detour to the biggest ball of twine rolled by one man: 17,400 pounds of it."},
	{id = "whitewash_brush", name = "Whitewash Brush", place = "Hannibal, MO", lat = 39.71, lon = -91.36,
		desc = "For whitewashing Tom Sawyer's fence. Want a turn?"},
	{id = "arch_globe", name = "Snow Globe", place = "St. Louis, MO", lat = 38.62, lon = -90.18,
		desc = "The Gateway Arch in a snow globe. Shake it!"},
	{id = "guitar_pick", name = "Guitar Pick", place = "Memphis, TN", lat = 35.14, lon = -90.05,
		desc = "From a blues club on Beale Street."},
	# I-90.
	{id = "barrel", name = "Barrel", place = "Niagara Falls, NY", lat = 43.08, lon = -79.07, near = 20.0,
		desc = "People have gone over the falls in barrels like this one. Don't."},
	{id = "cheese", name = "Cheese Wedge", place = "Wisconsin Dells, WI", lat = 43.63, lon = -89.77,
		desc = "Wisconsin cheddar, for the road."},
	{id = "corn", name = "Corn Cob", place = "Mitchell, SD", lat = 43.71, lon = -98.03,
		desc = "From the palace covered in corn."},
	{id = "jackalope", name = "Jackalope", place = "Wall, SD", lat = 43.99, lon = -102.24,
		desc = "A rabbit with antlers. Very rare. Very real."},
	{id = "granite", name = "Granite Chip", place = "Mount Rushmore, SD", lat = 43.88, lon = -103.46, near = 20.0,
		desc = "A chip of Black Hills granite, the same stone as the presidents' faces."},
	{id = "copper", name = "Copper Nugget", place = "Butte, MT", lat = 46.00, lon = -112.53,
		desc = "From the Richest Hill on Earth."},
	# The Blue Ridge and the Natchez Trace.
	{id = "cornmeal", name = "Bag of Cornmeal", place = "Mabry Mill, VA", lat = 36.75, lon = -80.40,
		desc = "Ground at the old water-powered mill."},
	{id = "boot", name = "Cowboy Boot", place = "Nashville, TN", lat = 36.16, lon = -86.78,
		desc = "For two-stepping at the honky-tonks."},
	{id = "magnolia", name = "Magnolia", place = "Natchez, MS", lat = 31.56, lon = -91.40,
		desc = "A big white magnolia blossom, pressed in a book."},
	# The Gulf Coast.
	{id = "beads", name = "Mardi Gras Beads", place = "New Orleans, LA", lat = 29.96, lon = -90.06,
		desc = "Caught from a float. Laissez les bons temps rouler!"},
	{id = "sand_dollar", name = "Sand Dollar", place = "Pensacola, FL", lat = 30.33, lon = -87.14,
		desc = "Found on the white sand at the water's edge."},
	{id = "flamingo", name = "Plastic Flamingo", place = "Everglades, FL", lat = 25.40, lon = -80.60,
		desc = "For the lawn back home."},
	{id = "conch", name = "Conch Shell", place = "Key West, FL", lat = 24.55, lon = -81.80,
		desc = "Hold it to your ear and you can hear the sea."},
	# Canyon country.
	{id = "dice", name = "Lucky Dice", place = "Las Vegas, NV", lat = 36.11, lon = -115.17,
		desc = "Fuzzy dice for the mirror."},
	{id = "mule", name = "Toy Mule", place = "Grand Canyon, AZ", lat = 36.06, lon = -112.14,
		desc = "Mules have carried visitors down into the canyon for over a hundred years."},
	{id = "red_rock", name = "Red Rock", place = "Moab, UT", lat = 38.57, lon = -109.55,
		desc = "A piece of red sandstone, the colour of the arches."},
	# The New England coast.
	{id = "liberty_bell", name = "Liberty Bell", place = "Philadelphia, PA", lat = 39.95, lon = -75.15,
		desc = "A little bell, crack and all, from Independence Hall."},
	{id = "big_apple", name = "Big Apple", place = "New York City, NY", lat = 40.71, lon = -74.00,
		desc = "A shiny red apple from the Big Apple."},
	{id = "ship_bottle", name = "Ship in a Bottle", place = "Mystic, CT", lat = 41.36, lon = -71.97,
		desc = "A whaling ship, somehow, in a bottle."},
	{id = "pebble", name = "Plymouth Pebble", place = "Plymouth, MA", lat = 41.96, lon = -70.66,
		desc = "A pebble from the beach by Plymouth Rock."},
	{id = "witch_hat", name = "Witch Hat", place = "Salem, MA", lat = 42.52, lon = -70.89,
		desc = "Salem, Witch City, is spooky all year round."},
	{id = "crab", name = "Crab", place = "Portland, ME", lat = 43.66, lon = -70.26,
		desc = "A little red crab from the docks of Portland."},
	# The Colorado Rockies.
	{id = "marmot", name = "Marmot", place = "Trail Ridge Road, CO", lat = 40.41, lon = -105.75,
		desc = "A plush marmot, sunning itself on the rocks above the trees."},
	{id = "toy_train", name = "Toy Train", place = "Georgetown, CO", lat = 39.71, lon = -105.70,
		desc = "A little steam engine like the one that loops over the high bridge."},
	{id = "aspen_leaf", name = "Aspen Leaf", place = "Buena Vista, CO", lat = 38.84, lon = -106.13,
		desc = "A golden aspen leaf, pressed flat. In the fall the whole valley shimmers."},
	{id = "gold_nugget", name = "Gold Nugget", place = "Leadville, CO", lat = 39.25, lon = -106.29,
		desc = "Panned from a creek in the old silver and gold town."},
	{id = "sand_jar", name = "Jar of Sand", place = "Great Sand Dunes, CO", lat = 37.73, lon = -105.51,
		desc = "A jar of sand from the tallest dunes in North America."},
	{id = "donut", name = "Summit Donut", place = "Pikes Peak, CO", lat = 38.84, lon = -105.04,
		desc = "A donut made at 14,115 feet, where the air is so thin they need their own recipe."},
	# The Cascade volcanoes.
	{id = "pumice", name = "Pumice Stone", place = "Mount St. Helens, WA", lat = 46.24, lon = -122.19,
		desc = "A lump of pumice from the 1980 eruption, so full of bubbles it floats."},
	{id = "rose", name = "Rose", place = "Portland, OR", lat = 45.52, lon = -122.68,
		desc = "A rose from the City of Roses, pressed between two pages."},
	{id = "obsidian", name = "Obsidian", place = "Lava Butte, OR", lat = 43.91, lon = -121.36,
		desc = "Shiny black volcanic glass, sharp enough that people made arrowheads from it."},
	{id = "snow_globe", name = "Snow Globe", place = "Crater Lake, OR", lat = 42.94, lon = -122.1,
		desc = "Crater Lake in a snow globe. Its rim gets over 40 feet of snow a year!"},
	# Texas: the Hill Country and Big Bend.
	{id = "tin_star", name = "Tin Star", place = "San Antonio, TX", lat = 29.43, lon = -98.49,
		desc = "A five-pointed star like the old Texas lawmen wore, from a shop by the Alamo."},
	{id = "bat", name = "Bat", place = "Austin, TX", lat = 30.26, lon = -97.75,
		desc = "A little felt bat, one of the million and a half that fly out from under the bridge each summer night."},
	{id = "peach", name = "Peach", place = "Fredericksburg, TX", lat = 30.27, lon = -98.87,
		desc = "A Hill Country peach from a stand by the road, fuzzy and still warm from the sun."},
	{id = "lights_jar", name = "Jar of Lights", place = "Marfa, TX", lat = 30.31, lon = -104.02,
		desc = "A jar for catching the Marfa lights. Nobody's caught one yet."},
	{id = "roadrunner", name = "Roadrunner", place = "Big Bend, TX", lat = 29.27, lon = -103.3,
		desc = "A roadrunner plush with its crest up, the fastest bird in the Chihuahuan Desert."},
	# The Great Lakes.
	{id = "cherry_pie", name = "Cherry Pie", place = "Traverse City, MI", lat = 44.76, lon = -85.62,
		desc = "A tart cherry pie with a lattice top, from the cherry capital of the country."},
	{id = "petoskey_stone", name = "Petoskey Stone", place = "Petoskey, MI", lat = 45.37, lon = -84.96,
		desc = "A pebble of fossil coral 350 million years old. Wet it and the little six-sided cells show up."},
	{id = "fudge", name = "Fudge", place = "Mackinaw City, MI", lat = 45.78, lon = -84.73,
		desc = "Three slabs of fudge in a box, worked by hand on a marble table in the shop window."},
	{id = "agate", name = "Agate", place = "Grand Marais, MI", lat = 46.67, lon = -85.99,
		desc = "A Lake Superior agate, banded red and cream, found in the gravel on the beach."},
	{id = "pasty", name = "Pasty", place = "Marquette, MI", lat = 46.54, lon = -87.4,
		desc = "A pasty, the miners' lunch: meat, potato and rutabaga baked in a crimped crust."},
	# The Pioneer Trail.
	{id = "trail_guide", name = "Trail Guide", place = "Independence, MO", lat = 39.09, lon = -94.42,
		desc = "A little emigrants' guidebook, dog-eared, with the miles between springs written in pencil."},
	{id = "mail_pouch", name = "Mail Pouch", place = "Marysville, KS", lat = 39.84, lon = -96.65,
		desc = "A leather mail pouch like the Pony Express riders carried, ten days from Missouri to California."},
	{id = "chimney_model", name = "Chimney Rock Model", place = "Chimney Rock, NE", lat = 41.72, lon = -103.34,
		desc = "A little clay model of Chimney Rock, spire and all. Mind the tip, it snaps off."},
	{id = "soda_water", name = "Spring Soda", place = "Soda Springs, ID", lat = 42.65, lon = -111.6,
		desc = "A bottle of water from the springs that fizz on their own, just as the pioneers tasted it."},
	{id = "potato", name = "Big Potato", place = "Twin Falls, ID", lat = 42.56, lon = -114.46,
		desc = "A great big Idaho potato, a good pound and a half. Bake it in the campfire coals."},
	{id = "huckleberry_jam", name = "Huckleberry Jam", place = "Government Camp, OR", lat = 45.3, lon = -121.75,
		desc = "A jar of wild huckleberry jam from the slopes of Mount Hood, purple as the berries."},
	# Big Sky Country.
	{id = "antler_arch", name = "Antler Arch", place = "Jackson, WY", lat = 43.48, lon = -110.76,
		desc = "A little model of the arches of shed elk antlers on Jackson's town square."},
	{id = "geyser_globe", name = "Geyser Snow Globe", place = "Old Faithful, WY", lat = 44.46, lon = -110.83,
		desc = "Shake it and Old Faithful goes up in a flurry of white. Right on time."},
	{id = "bison_plush", name = "Bison Plush", place = "Tower-Roosevelt, WY", lat = 44.91, lon = -110.42,
		desc = "A soft, shaggy little bison. Much friendlier than the real ones: don't pet those."},
	{id = "gold_pan", name = "Gold Pan", place = "Helena, MT", lat = 46.59, lon = -112.04,
		desc = "A little prospector's pan from Last Chance Gulch, with a few flakes of gold still shining in the bottom."},
	{id = "flathead_cherries", name = "Flathead Cherries", place = "Polson, MT", lat = 47.69, lon = -114.16,
		desc = "A paper sack of dark sweet cherries from the orchards along Flathead Lake."},
	{id = "glacier_pebbles", name = "Rainbow Pebbles", place = "Lake McDonald, MT", lat = 48.52, lon = -113.99,
		desc = "A photo of the red, green and blue pebbles of Lake McDonald. You leave the real ones there."},
	# The Atlantic coast.
	{id = "lighthouse_model", name = "Striped Lighthouse", place = "Cape Hatteras, NC", lat = 35.25, lon = -75.53,
		desc = "A little black-and-white lighthouse for the windowsill. The real one was moved half a mile inland to save it from the sea."},
	{id = "first_flight", name = "First Flight Model", place = "Kitty Hawk, NC", lat = 36.01, lon = -75.67,
		desc = "A balsa-wood model of the first airplane, which flew 120 feet here on a cold December morning."},
	{id = "pirate_flag", name = "Pirate Flag", place = "Beaufort, NC", lat = 34.72, lon = -76.66,
		desc = "A little skull-and-crossbones flag. Pirates really did sail into this harbour, three hundred years ago."},
	{id = "sweetgrass_rose", name = "Sweetgrass Rose", place = "Charleston, SC", lat = 32.78, lon = -79.93,
		desc = "A rose folded from sweetgrass by a basket weaver in the market, a craft handed down for generations."},
	{id = "pralines", name = "Pralines", place = "Savannah, GA", lat = 32.08, lon = -81.09,
		desc = "A box of pecan pralines, still warm from the candy shop on River Street."},
	{id = "fort_cannon", name = "Fort Cannon", place = "St. Augustine, FL", lat = 29.9, lon = -81.31,
		desc = "A tiny brass cannon like the ones on the walls of the old stone fort by the bay."},
	# The Lincoln Highway.
	{id = "time_ball", name = "New Year's Ball", place = "Times Square, NY", lat = 40.758, lon = -73.986,
		desc = "A little glittering ball like the one lowered over the square at midnight every New Year's Eve."},
	{id = "stovepipe_hat", name = "Stovepipe Hat", place = "Gettysburg, PA", lat = 39.82, lon = -77.23,
		desc = "A tiny tall black hat like Lincoln's. He gave his address here in about two minutes."},
	{id = "coffee_pot", name = "Giant Coffee Pot", place = "Bedford, PA", lat = 40.02, lon = -78.51,
		desc = "A copy of the roadside stand built in the shape of a coffee pot in 1927, for the motorists on the new highway."},
	{id = "incline_car", name = "Incline Car", place = "Pittsburgh, PA", lat = 40.43, lon = -80.01,
		desc = "A little wooden car from the incline railway that climbs the cliff above the rivers."},
	{id = "highway_post", name = "Highway Marker", place = "Tama, IA", lat = 41.97, lon = -92.58,
		desc = "A little concrete post with red, white and blue bands. Thousands were set along the highway in a single day in 1928."},
	{id = "summit_pennant", name = "Summit Pennant", place = "Sherman Summit, WY", lat = 41.13, lon = -105.40,
		desc = "A felt pennant from the highest point on the whole highway, 8,835 feet up."},
	{id = "wooden_boat", name = "Wooden Speedboat", place = "Lake Tahoe, CA", lat = 38.94, lon = -119.98,
		desc = "A model of the varnished mahogany runabouts that still race across the clear blue lake."},
	# The Alaska Highway.
	{id = "jade_stone", name = "Jade Stone", place = "Muncho Lake, BC", lat = 59.01, lon = -125.77,
		desc = "A polished green pebble, the same colour as the lake under the mountains."},
	{id = "sign_post", name = "Hometown Sign", place = "Watson Lake, YT", lat = 60.063, lon = -128.712,
		desc = "A little sign with your hometown on it, like the ones nailed up in the Sign Post Forest since 1942."},
	{id = "sternwheeler", name = "Sternwheeler", place = "Whitehorse, YT", lat = 60.714, lon = -135.047,
		desc = "A model of the S.S. Klondike, the paddle steamer that carried the Yukon's freight down the river."},
	{id = "candy_cane", name = "Candy Cane", place = "North Pole, AK", lat = 64.75, lon = -147.35,
		desc = "From the house where Santa's letters are answered, and the streetlights are candy-striped all year."},
	{id = "ulu", name = "Ulu", place = "Fairbanks, AK", lat = 64.84, lon = -147.72,
		desc = "A curved knife with a birch handle, the all-purpose blade of the north (in a safe little stand)."},
	# The Road to Hana.
	{id = "lei", name = "Flower Lei", place = "Kahului, HI", lat = 20.893, lon = -156.464,
		desc = "A ring of plumeria, orchids and tuberose, given with an aloha when you land on Maui."},
	{id = "mini_surfboard", name = "Little Surfboard", place = "Pa'ia, HI", lat = 20.915, lon = -156.383,
		desc = "A hand-painted board the size of your hand, from a surf shop on the main street."},
	{id = "coconut", name = "Painted Coconut", place = "Nahiku, HI", lat = 20.799, lon = -156.065,
		desc = "A coconut from a stand in the jungle, drunk from a straw and then painted with a hibiscus."},
	{id = "black_sand", name = "Black Sand", place = "Wai'anapanapa, HI", lat = 20.782, lon = -156.006,
		desc = "A little jar of the beach's black lava sand (from the shop, not the beach: taking it is bad luck)."},
	{id = "survivor_shirt", name = "\"I Survived\" Shirt", place = "Hana, HI", lat = 20.758, lon = -155.99,
		desc = "\"I survived the Road to Hana\": 620 curves and 59 bridges, printed on a yellow T-shirt."},
	# The Icefields Parkway.
	{id = "maple_syrup", name = "Maple Syrup", place = "Banff, AB", lat = 51.178, lon = -115.571,
		desc = "A little maple-leaf bottle of syrup, for pancakes back home."},
	{id = "red_canoe", name = "Red Canoe", place = "Lake Louise, AB", lat = 51.417, lon = -116.216,
		desc = "A model of the red canoes you paddle out on the turquoise lake under the glacier."},
	{id = "inukshuk", name = "Inukshuk", place = "Peyto Lake, AB", lat = 51.717, lon = -116.51,
		desc = "A little stone figure, like the ones stacked up along the trail: someone was here, and this way is good."},
	{id = "glacier_water", name = "Glacier Water", place = "Columbia Icefield, AB", lat = 52.214, lon = -117.226,
		desc = "Meltwater from the Athabasca Glacier, ten thousand years in the making."},
	# Death Valley to Yosemite.
	{id = "badwater_salt", name = "Badwater Salt", place = "Badwater Basin, CA", lat = 36.23, lon = -116.77,
		desc = "A shaker of salt from 282 feet below sea level (from the shop, not the flats: they're protected)."},
	{id = "film_reel", name = "Film Reel", place = "Lone Pine, CA", lat = 36.6, lon = -118.06,
		desc = "From the film museum: hundreds of westerns were shot out in the Alabama Hills."},
	{id = "bristlecone_cone", name = "Bristlecone Cone", place = "White Mountains, CA", lat = 37.385, lon = -118.18, near = 20.0,
		desc = "A sticky little cone from the oldest trees on Earth, some nearly five thousand years old."},
	{id = "halfdome_globe", name = "Half Dome Snow Globe", place = "Yosemite Valley, CA", lat = 37.745, lon = -119.59,
		desc = "Shake it and it snows on Half Dome."},
	# The Romantic Road.
	{id = "limewood_angel", name = "Limewood Angel", place = "Creglingen, BW", lat = 49.457, lon = 10.04,
		desc = "A little angel carved in pale limewood, like the ones round Riemenschneider's altar in the chapel in the fields."},
	{id = "nutcracker", name = "Nutcracker", place = "Rothenburg ob der Tauber, BY", lat = 49.377, lon = 10.179,
		desc = "A wooden soldier with a fierce moustache, from the shop in Rothenburg where it's Christmas all year round."},
	{id = "suevite", name = "Suevite Stone", place = "Nördlingen, BY", lat = 48.851, lon = 10.489,
		desc = "A chip of the stone the meteorite made fifteen million years ago, flecked with glass. The town is built of it."},
	{id = "swan", name = "Swan Figurine", place = "Schwangau, BY", lat = 47.556, lon = 10.738,
		desc = "King Ludwig's swan, which is on everything in his castles, from the door handles to the wash basins."},
]

static var _marks := {}
static var _textures := {}


static func find(id: String) -> Dictionary:
	for souvenir in LIST:
		if souvenir.id == id:
			return souvenir
	return {}


static func texture(id: String) -> Texture2D:
	if not _textures.has(id):
		_textures[id] = load("res://art/souvenirs/%s.png" % id)
	return _textures[id]


## Where a trip passes each souvenir: [[feet, id], ...] in order. The road is
## each stop's `via` points, spread evenly by distance along its leg.
static func marks(trip: Dictionary) -> Array:
	if _marks.has(trip.id):
		return _marks[trip.id]
	var best := {}  # id -> [miles away, feet]
	for i in range(1, trip.stops.size()):
		var a: Dictionary = trip.stops[i - 1]
		var b: Dictionary = trip.stops[i]
		var points := [Vector2(a.lon, a.lat)]
		for p in b.get("via", []):
			points.append(Vector2(p[1], p[0]))
		points.append(Vector2(b.lon, b.lat))
		var along := [0.0]
		for k in range(1, points.size()):
			along.append(along[-1] + _miles(points[k - 1], points[k]))
		var box := Rect2(points[0], Vector2.ZERO)
		for p in points:
			box = box.expand(p)
		box = box.grow(0.7)  # degrees: wider than any souvenir's `near`
		var start := Route.feet_at(a)
		var span := Route.feet_at(b) - start
		for souvenir in LIST:
			var at := Vector2(souvenir.lon, souvenir.lat)
			if not box.has_point(at):
				continue
			for k in points.size():
				var away := _miles(points[k], at)
				if away <= souvenir.get("near", NEAR) and (not best.has(souvenir.id) or away < best[souvenir.id][0]):
					var feet := start + int(span * (along[k] / along[-1] if along[-1] > 0.0 else 1.0))
					best[souvenir.id] = [away, feet]
	var found := []
	for id in best:
		found.append([best[id][1], id])
	found.sort_custom(func(x, y): return x[0] < y[0])
	_marks[trip.id] = found
	return found


## Every souvenir some trip passes.
static func reachable() -> Array:
	var ids := {}
	for trip in Route.TRIPS:
		for mark in marks(trip):
			ids[mark[1]] = true
	return LIST.filter(func(each): return ids.has(each.id))


## The trips that pass a souvenir.
static func trips_passing(id: String) -> Array:
	return Route.TRIPS.filter(func(trip): return marks(trip).any(func(mark): return mark[1] == id))


static func _miles(p: Vector2, q: Vector2) -> float:
	return Vector2((p.x - q.x) * 69.0 * cos(deg_to_rad((p.y + q.y) * 0.5)), (p.y - q.y) * 69.0).length()
