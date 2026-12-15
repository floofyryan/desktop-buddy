class_name Roadside
## Little things that happen by the road while you type: every few thousand
## keys (GameState picks when), one of these comes up. Some are a bonus of
## feet (worth `keys` keys at your stride), others a "boost" that doubles the
## distance of your next `keys` keys. `regions` limits an event to parts of the
## trip (see the stops' region in Route); none means anywhere. `months` limits
## one to those months of the year.

const EVERY_MIN_KEYS := 1500
const EVERY_MAX_KEYS := 4000

const EVENTS := [
	{id = "diner", kind = "feet", keys = 200, text = "Pie and coffee at a roadside diner!"},
	{id = "gas", kind = "feet", keys = 150, text = "Free fill-up at a full-service gas station!"},
	{id = "hitchhiker", kind = "feet", keys = 300, text = "Gave a hitchhiker a lift. They knew a shortcut!"},
	{id = "motel", kind = "feet", keys = 150, text = "A good night's sleep at a neon motel!"},
	{id = "tailwind", kind = "boost", keys = 300, text = "A tailwind!"},
	{id = "downhill", kind = "boost", keys = 200, text = "A long downhill stretch!"},
	{id = "corn", kind = "feet", keys = 120, regions = ["plains"], text = "Sweet corn from a farm stand!"},
	{id = "dog", kind = "boost", keys = 150, regions = ["plains"], text = "A farm dog races you down the road!"},
	{id = "bison", kind = "feet", keys = 100, regions = ["prairie"], text = "A herd of bison grazing by the road!"},
	{id = "storm", kind = "boost", keys = 250, regions = ["prairie"], text = "Storm chasers wave as they zoom by!"},
	{id = "tumbleweed", kind = "feet", keys = 80, regions = ["desert", "redrock"], text = "A tumbleweed bounces across the road!"},
	{id = "roadrunner", kind = "boost", keys = 250, regions = ["desert"], text = "A roadrunner races you!"},
	{id = "trading_post", kind = "feet", keys = 150, regions = ["desert", "redrock"], text = "Cold soda at a trading post!"},
	{id = "oranges", kind = "feet", keys = 150, regions = ["coast", "pacific"], text = "Fresh oranges from a fruit stand!"},
	{id = "otters", kind = "feet", keys = 120, regions = ["pacific"], text = "Sea otters cracking shells on their tummies!"},
	{id = "whale", kind = "feet", keys = 150, regions = ["pacific", "forest"], text = "A whale spouts just offshore!"},
	{id = "slug", kind = "feet", keys = 80, regions = ["forest"], text = "A banana slug crossing the road. Go around!"},
	{id = "elk", kind = "feet", keys = 120, regions = ["forest"], text = "Elk grazing in a misty meadow!"},
	{id = "chowder", kind = "feet", keys = 200, regions = ["forest", "pacific"], text = "Hot clam chowder at a harbor shack!"},
	{id = "log_truck", kind = "boost", keys = 250, regions = ["forest"], text = "Drafting behind a logging truck!"},
	{id = "breeze", kind = "boost", keys = 250, regions = ["coast", "pacific"], text = "A cool sea breeze at your back!"},
	{id = "loon", kind = "feet", keys = 100, regions = ["northwoods"], text = "A loon calls across the lake!"},
	{id = "moose", kind = "feet", keys = 150, regions = ["northwoods", "superior"], text = "A moose wading in the shallows!"},
	{id = "walleye", kind = "feet", keys = 200, regions = ["northwoods"], text = "Fresh walleye at a lakeside shack!"},
	{id = "eagle", kind = "boost", keys = 200, regions = ["northwoods", "plains"], text = "A bald eagle soars alongside!"},
	{id = "barge", kind = "boost", keys = 250, regions = ["plains", "delta"], text = "Racing a string of barges down the river!"},
	{id = "catfish", kind = "feet", keys = 200, regions = ["delta"], text = "Fried catfish and hush puppies!"},
	{id = "steamboat", kind = "boost", keys = 300, regions = ["delta"], text = "A paddle steamer toots hello as you pass!"},
	{id = "crawfish", kind = "feet", keys = 150, regions = ["delta"], text = "Invited to a crawfish boil!"},
	{id = "heron", kind = "feet", keys = 80, regions = ["delta"], text = "A heron fishing in the bayou!"},
	{id = "leaf_peepers", kind = "boost", keys = 250, regions = ["newengland", "seacoast"], months = [10],
			text = "Peak foliage! The leaf peepers have all pulled over, so the road's clear!"},
	{id = "cider_donuts", kind = "feet", keys = 150, regions = ["newengland", "seacoast"], months = [9, 10, 11],
			text = "Warm cider donuts at an orchard stand!"},
	{id = "apple_picking", kind = "feet", keys = 200, regions = ["newengland"], months = [9, 10],
			text = "Picked a peck of apples at a hillside orchard!"},
	{id = "covered_bridge", kind = "feet", keys = 100, regions = ["newengland"], months = [9, 10, 11],
			text = "Rumbling through a covered bridge, leaves swirling behind!"},
	{id = "lobster_roll", kind = "feet", keys = 200, regions = ["newengland", "seacoast"], text = "A lobster roll at a harbor shack!"},
	{id = "cider", kind = "feet", keys = 150, regions = ["newengland"], text = "Hot cider and donuts at an orchard!"},
	{id = "leaves", kind = "boost", keys = 200, regions = ["newengland"], text = "A whirl of autumn leaves at your back!"},
	{id = "prairie_dogs", kind = "feet", keys = 100, regions = ["badlands", "prairie"], text = "Prairie dogs popping out to say hi!"},
	{id = "fossil", kind = "feet", keys = 200, regions = ["badlands"], text = "A fossil poking out of the rocks!"},
	{id = "goats", kind = "feet", keys = 120, regions = ["rockies"], text = "Mountain goats on the cliffs!"},
	{id = "hot_spring", kind = "feet", keys = 200, regions = ["rockies"], text = "A soak in a hot spring!"},
	{id = "pass", kind = "boost", keys = 300, regions = ["rockies"], text = "Coasting down from the pass!"},
	{id = "overlook", kind = "feet", keys = 150, regions = ["blueridge"], text = "Blue ridges fading away from an overlook!"},
	{id = "bluegrass", kind = "feet", keys = 200, regions = ["blueridge"], text = "A bluegrass jam at a country store!"},
	{id = "bear", kind = "feet", keys = 100, regions = ["blueridge"], text = "A black bear ambles across the road!"},
	{id = "apple_butter", kind = "feet", keys = 150, regions = ["blueridge"], text = "Apple butter on warm biscuits!"},
	{id = "ridge_coast", kind = "boost", keys = 250, regions = ["blueridge"], text = "Winding down the ridge with the windows open!"},
	{id = "turkeys", kind = "feet", keys = 80, regions = ["trace"], text = "Wild turkeys strutting by the road!"},
	{id = "no_trucks", kind = "boost", keys = 300, regions = ["trace"], text = "No trucks on the Trace, just open road!"},
	{id = "pelicans", kind = "feet", keys = 100, regions = ["gulf", "keys"], text = "Pelicans diving for fish!"},
	{id = "dolphins", kind = "feet", keys = 150, regions = ["gulf", "keys"], text = "Dolphins leaping alongside!"},
	{id = "shrimp", kind = "feet", keys = 200, regions = ["gulf"], text = "Fried shrimp at a beach shack!"},
	{id = "sea_breeze", kind = "boost", keys = 250, regions = ["gulf", "keys"], text = "A warm sea breeze at your back!"},
	{id = "gator", kind = "feet", keys = 120, regions = ["everglades"], text = "An alligator sunning by the canal. Keep going!"},
	{id = "spoonbills", kind = "feet", keys = 100, regions = ["everglades"], text = "Pink spoonbills in the shallows!"},
	{id = "key_lime_pie", kind = "feet", keys = 200, regions = ["keys"], text = "A slice of key lime pie!"},
	{id = "bridge_run", kind = "boost", keys = 300, regions = ["keys"], text = "Seven miles of bridge and open sea!"},
	{id = "puffins", kind = "feet", keys = 120, regions = ["seacoast"], text = "Puffins bobbing out past the lighthouse!"},
	{id = "foghorn", kind = "feet", keys = 80, regions = ["seacoast"], text = "Creeping along in the fog. A foghorn calls!"},
	{id = "seals", kind = "feet", keys = 120, regions = ["seacoast"], text = "Seals sunning on the ledges!"},
	{id = "clam_shack", kind = "feet", keys = 200, regions = ["seacoast"], text = "Fried clams at a clam shack!"},
	{id = "blueberries", kind = "feet", keys = 150, regions = ["seacoast"], text = "Wild blueberries from a farm stand!"},
	{id = "sea_breeze", kind = "boost", keys = 250, regions = ["seacoast"], text = "A cool sea breeze at your back!"},
	{id = "lobster_pound", kind = "boost", keys = 200, regions = ["seacoast"], text = "A cook at the lobster pound waves you on!"},
	{id = "elk_bugle", kind = "feet", keys = 120, regions = ["aspens", "alpine"], months = [9, 10],
			text = "A bull elk bugles across the meadow!"},
	{id = "golden_aspens", kind = "boost", keys = 250, regions = ["aspens"], months = [9, 10],
			text = "The aspens have turned gold! Leaves quaking all down the hill!"},
	{id = "bighorn", kind = "feet", keys = 120, regions = ["aspens", "frontrange"], text = "Bighorn sheep picking along the canyon wall!"},
	{id = "marmot", kind = "feet", keys = 80, regions = ["alpine"], text = "A marmot whistles from the rocks!"},
	{id = "summit", kind = "boost", keys = 300, regions = ["alpine"], text = "Over the top! It's all downhill from here!"},
	{id = "gold_pan", kind = "feet", keys = 200, regions = ["aspens", "alpine"], text = "Panned a fleck of gold from the creek!"},
	{id = "rafting", kind = "boost", keys = 250, regions = ["aspens"], text = "Whitewater! Racing a raft down the Arkansas!"},
	{id = "springs_soak", kind = "feet", keys = 200, regions = ["aspens", "sanddunes"], text = "A soak in a steaming hot spring!"},
	{id = "sandboarding", kind = "boost", keys = 300, regions = ["sanddunes"], text = "Sandboarding straight down a dune!"},
	{id = "dune_creek", kind = "feet", keys = 100, regions = ["sanddunes"], months = [5, 6],
			text = "Splashing in the creek at the foot of the dunes!"},
	{id = "green_chile", kind = "feet", keys = 200, regions = ["frontrange", "sanddunes"], months = [8, 9, 10],
			text = "Green chiles roasting in a drum by the road!"},
	{id = "chile_relleno", kind = "feet", keys = 150, regions = ["frontrange"], text = "A plate smothered in green chile!"},
	{id = "chinook", kind = "boost", keys = 250, regions = ["frontrange"], text = "A warm chinook wind at your back!"},
	# The Cascade volcanoes.
	# Texas: the Hill Country and Big Bend.
	{id = "kolache", kind = "boost", keys = 200, regions = ["hillcountry"], text = "Warm kolaches from a little bakery!"},
	{id = "bluebonnets", kind = "feet", keys = 150, regions = ["hillcountry"], months = [3, 4], text = "Bluebonnets as far as you can see!"},
	{id = "armadillo", kind = "feet", keys = 80, regions = ["hillcountry", "transpecos"], text = "An armadillo trundling across the road!"},
	{id = "swimming_hole", kind = "boost", keys = 250, regions = ["hillcountry"], months = [5, 6, 7, 8, 9], text = "A cold swimming hole under the cypress trees!"},
	{id = "brisket", kind = "feet", keys = 200, regions = ["hillcountry"], text = "Brisket and white bread at a barbecue joint!"},
	{id = "dance_hall", kind = "feet", keys = 150, regions = ["hillcountry"], text = "A two-step at an old dance hall!"},
	{id = "peach_season", kind = "feet", keys = 120, regions = ["hillcountry"], months = [5, 6, 7], text = "Peaches so ripe the juice runs down your arm!"},
	{id = "tailwind_i10", kind = "boost", keys = 300, regions = ["transpecos"], text = "A long straight road and a tailwind: 80 mph country!"},
	{id = "pronghorn", kind = "feet", keys = 100, regions = ["transpecos"], text = "Pronghorn racing along beside the road!"},
	{id = "star_party", kind = "feet", keys = 200, regions = ["transpecos"], text = "So many stars the Milky Way casts a shadow!"},
	{id = "javelina", kind = "feet", keys = 100, regions = ["chihuahuan"], text = "A family of javelinas snuffling through the brush!"},
	{id = "hot_springs", kind = "boost", keys = 250, regions = ["chihuahuan"], text = "A soak in the hot springs by the Rio Grande!"},
	{id = "roadrunner_race", kind = "boost", keys = 200, regions = ["chihuahuan", "transpecos"], text = "A roadrunner racing you along the shoulder!"},
	# The Great Lakes.
	{id = "cherry_stand", kind = "feet", keys = 150, regions = ["lakeshore"], months = [7, 8], text = "Fresh cherries from a stand by the orchard!"},
	{id = "dune_climb", kind = "boost", keys = 250, regions = ["lakeshore"], text = "Up the dune and racing down the other side!"},
	{id = "fudge", kind = "feet", keys = 120, regions = ["lakeshore"], text = "A slab of fudge, still warm from the marble table!"},
	{id = "petoskey_stone", kind = "feet", keys = 100, regions = ["lakeshore"], text = "A Petoskey stone on the beach!"},
	{id = "freighter_horn", kind = "boost", keys = 200, regions = ["lakeshore", "superior"], text = "A thousand-foot freighter blows its horn!"},
	{id = "pasty", kind = "boost", keys = 200, regions = ["superior", "northwoods"], text = "A hot pasty, wrapped in paper for the road!"},
	{id = "agate", kind = "feet", keys = 100, regions = ["superior"], text = "A Lake Superior agate in the gravel!"},
	{id = "northern_lights", kind = "feet", keys = 250, regions = ["superior"], text = "Northern lights dancing over the lake!"},
	{id = "lake_effect", kind = "boost", keys = 150, regions = ["superior"], months = [11, 12, 1, 2], text = "Lake-effect snow! Plows out in front!"},
	{id = "blueberries_up", kind = "feet", keys = 120, regions = ["superior", "northwoods"], months = [7, 8], text = "Wild blueberries by the trail!"},
	# The Pioneer Trail.
	{id = "cranes", kind = "feet", keys = 200, regions = ["trail"], months = [3, 4], text = "Thousands of sandhill cranes on the Platte!"},
	{id = "wagon_ruts", kind = "feet", keys = 120, regions = ["trail", "sagebrush"], text = "Old wagon ruts, still there after 170 years!"},
	{id = "pony_rider", kind = "boost", keys = 200, regions = ["prairie", "trail"], text = "Racing a Pony Express rider re-enactor!"},
	{id = "buffalo_herd", kind = "feet", keys = 180, regions = ["trail", "prairie"], text = "A herd of bison grazing by the road!"},
	{id = "pronghorn_race", kind = "boost", keys = 250, regions = ["sagebrush"], text = "A pronghorn racing alongside at 55 miles an hour!"},
	{id = "names_on_rock", kind = "feet", keys = 100, regions = ["sagebrush"], text = "Your buddy finds a pioneer's name carved in the rock!"},
	{id = "tailwind_wy", kind = "boost", keys = 200, regions = ["sagebrush"], text = "A Wyoming wind right at your back!"},
	{id = "river_ford", kind = "feet", keys = 150, regions = ["snakeriver", "trail"], text = "Splashing across the shallow ford!"},
	{id = "potato_field", kind = "feet", keys = 120, regions = ["snakeriver"], text = "Potato harvest! Trucks piled high!"},
	{id = "campfire_song", kind = "feet", keys = 150, regions = ["trail", "sagebrush", "snakeriver"], text = "A fiddle tune round the campfire!"},
	{id = "espresso_stand", kind = "boost", keys = 250, regions = ["cascades"], text = "A drive-thru espresso stand in the trees!"},
	{id = "orcas", kind = "feet", keys = 200, regions = ["cascades"], text = "A pod of orcas surfacing in the sound!"},
	{id = "banana_slug", kind = "feet", keys = 80, regions = ["cascades", "gorge"], text = "A banana slug inching across the road!"},
	{id = "bigfoot", kind = "feet", keys = 150, regions = ["cascades"], text = "Was that Bigfoot in the trees? Probably a stump."},
	{id = "salmon_run", kind = "feet", keys = 150, regions = ["gorge"], months = [9, 10, 11], text = "Salmon leaping up the fish ladder!"},
	{id = "gorge_wind", kind = "boost", keys = 300, regions = ["gorge"], text = "The wind howling up the Gorge pushes you along!"},
	{id = "marionberry", kind = "feet", keys = 150, regions = ["gorge", "cascades"], months = [6, 7, 8], text = "A slice of marionberry pie!"},
	{id = "marmot_meadow", kind = "feet", keys = 100, regions = ["meadows"], text = "A marmot whistles from the rocks!"},
	{id = "lupine", kind = "feet", keys = 120, regions = ["meadows"], months = [7, 8], text = "Fields of lupine and paintbrush in bloom!"},
	{id = "the_mountain_is_out", kind = "boost", keys = 250, regions = ["meadows", "cascades"], text = "The mountain is out! What a view!"},
	{id = "obsidian", kind = "feet", keys = 120, regions = ["highdesert"], text = "Shiny black obsidian glinting by the road!"},
	{id = "lava_tube", kind = "feet", keys = 150, regions = ["highdesert"], text = "A cool walk through a lava tube!"},
	{id = "river_float", kind = "boost", keys = 200, regions = ["highdesert"], months = [6, 7, 8], text = "Floating the river on an inner tube!"},
	{id = "condor", kind = "feet", keys = 120, regions = ["canyon"], text = "A condor gliding over the canyon!"},
	{id = "mule_train", kind = "feet", keys = 100, regions = ["canyon"], text = "A mule train heading down the trail!"},
	{id = "frybread", kind = "feet", keys = 200, regions = ["redrock"], text = "Warm frybread at a roadside stand!"},
	{id = "bighorn", kind = "feet", keys = 150, regions = ["redrock"], text = "Bighorn sheep up on the ledges!"},
	{id = "flash_flood", kind = "feet", keys = 80, regions = ["redrock"], text = "Waiting out a flash flood. Safe and dry!"},
	{id = "slickrock", kind = "boost", keys = 300, regions = ["redrock"], text = "Smooth slickrock, wide open road!"},
	{id = "starry_night", kind = "feet", keys = 150, regions = ["redrock", "canyon"], text = "More stars than you've ever seen!"},
	{id = "canyon_wind", kind = "boost", keys = 250, regions = ["canyon"], text = "A canyon wind at your back!"},
	{id = "hot_chicken", kind = "feet", keys = 200, regions = ["trace"], text = "Hot chicken and sweet tea!"},
]


static func next_gap() -> int:
	return randi_range(EVERY_MIN_KEYS, EVERY_MAX_KEYS)


## A random event that can happen in `region`.
## `month` is this month (or DESKTOP_BUDDY_MONTH's, like the scenery) if 0.
static func pick(region: String, month := 0) -> Dictionary:
	if month == 0:
		var forced := OS.get_environment("DESKTOP_BUDDY_MONTH")
		month = clampi(forced.to_int(), 1, 12) if forced else Time.get_date_dict_from_system().month
	var fits := []
	for event in EVENTS:
		if (not event.has("regions") or region in event.regions) and (not event.has("months") or month in event.months):
			fits.append(event)
	return fits.pick_random()

