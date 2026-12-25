class_name Diners
## The diners along the way: at some of the big stops your buddy pulls in
## for a bite of what the place is known for. Each dish you've had goes on
## the diner menu board in the Garage's Collection. The pictures are
## art/food/<id>.png (tools/make_food.py).

## [dish id, the stop it's served at, its name, a line about it].
const DISHES := [
	["deep_dish", "chicago", "Deep-dish pizza", "A slice as tall as a pie, from a booth on Route 66's first mile."],
	["green_chile_stew", "albuquerque", "Green chile stew", "Roasted Hatch chiles, pork and potatoes. Red or green? Green."],
	["chowder_bowl", "san_francisco", "Chowder in a sourdough bowl", "Clam chowder, and you eat the bowl after."],
	["fish_chips", "seattle", "Fish and chips", "Fried cod in a paper boat, down on the waterfront."],
	["juicy_lucy", "minneapolis", "Juicy Lucy", "A burger with the cheese melted inside. Careful, it's hot."],
	["beignets", "new_orleans", "Beignets", "Three hot doughnuts under a snowdrift of powdered sugar."],
	["boston_cream", "boston", "Boston cream pie", "Really a cake: custard in the middle, chocolate on top."],
	["wings", "buffalo", "Buffalo wings", "Where the wings were first tossed in hot sauce, with celery and blue cheese."],
	["biscuits", "asheville", "Biscuits and gravy", "Mountain breakfast: fluffy biscuits under peppery sausage gravy."],
	["hot_chicken", "trace_nashville", "Nashville hot chicken", "Fried chicken painted with cayenne, on white bread with a pickle."],
	["gumbo", "gulf_nola", "Gumbo", "Dark roux, okra, shrimp and sausage, with a scoop of rice."],
	["key_lime", "key_west", "Key lime pie", "Tart little Key limes, with a cloud of cream on top."],
	["shrimp_cocktail", "las_vegas", "Shrimp cocktail", "A classic of the old Strip, in a tall glass with lemon."],
	["fry_bread", "monument_valley", "Navajo fry bread", "Puffy and golden, with a drizzle of honey."],
	["cheesecake", "ne_nyc", "New York cheesecake", "Dense, creamy, and topped with strawberries."],
	["lobster_roll", "portland_me", "Lobster roll", "Lobster in a buttered, toasted bun. That's it, that's all it needs."],
	["omelette", "co_denver", "Denver omelette", "Ham, peppers and onions, folded over."],
	["donut", "pikes_peak", "Summit doughnut", "Made at 14,115 feet: the only doughnuts that rise that high."],
	["cedar_salmon", "cv_seattle", "Cedar-plank salmon", "Roasted on a plank of cedar, the Pacific Northwest way."],
	["marionberry", "multnomah_falls", "Marionberry pie", "Oregon's own blackberry, under a lattice crust."],
	["brisket", "tx_austin", "Smoked brisket", "Twelve hours in the smoker, sliced on butcher paper with pickles."],
	["peach_cobbler", "fredericksburg", "Peach cobbler", "Hill Country peaches under a crumbly crust, with ice cream."],
	["cherry_pie", "traverse_city", "Cherry pie", "From the cherry capital of the world, still warm."],
	["pasty", "munising", "Pasty", "The miners' lunch of the Upper Peninsula: meat and potato in pastry."],
	["runza", "kearney", "Runza", "Beef and cabbage baked in a bun, a Nebraska favourite."],
	["baked_potato", "boise", "Idaho baked potato", "Big as your hand, with butter and sour cream."],
	["bison_burger", "jackson", "Bison burger", "Lean and rich, with a view of the Tetons."],
	["huckleberry_cone", "lake_mcdonald", "Huckleberry ice cream", "Wild mountain huckleberries, bright purple."],
	["shrimp_grits", "charleston", "Shrimp and grits", "Lowcountry shrimp over creamy stone-ground grits."],
	["pralines", "savannah", "Pralines", "Pecans and brown sugar, still warm from the shop on River Street."],
	["shoofly", "lancaster", "Shoofly pie", "Gooey molasses under a crumb top, from a Pennsylvania Dutch farm stand."],
	["pierogies", "pittsburgh", "Pierogies", "Potato-and-cheese dumplings fried in butter with onions."],
	["cinnamon_bun", "fort_nelson", "Giant cinnamon bun", "As big as a plate, sticky with icing: the highway lodges are famous for them."],
	["reindeer_dog", "fairbanks", "Reindeer dog", "A smoky reindeer sausage in a bun, with grilled onions, from a cart by the river."],
	["shave_ice", "paia", "Shave ice", "Fluffy as snow, soaked in lilikoi, guava and coconut syrups, with ice cream at the bottom."],
	["saskatoon_pie", "banff", "Saskatoon berry pie", "The prairies' own purple berry, sweeter than a blueberry, in a pie with cream."],
	["poutine", "jasper", "Poutine", "Fries, squeaky cheese curds and hot gravy: what you want after a day in the mountains."],
	["sheepherder_bread", "bishop", "Sheepherder bread", "A round crusty loaf from the Basque bakery on Main Street, still warm."],
	["fish_tacos", "mono_lake", "Fish tacos", "From the famous diner in a gas station at the top of the Tioga road."],
	["schneeball", "rothenburg", "Schneeball", "Strips of pastry balled up, fried and dusted with sugar like a snowball: Rothenburg's own."],
	["kasspatzen", "fussen", "Kässpatzen", "Soft egg noodles in melted Allgäu mountain cheese, with crispy fried onions on top."],
	["banana_bread", "keanae", "Banana bread", "Still warm from Aunty's oven at the stand by the taro patches: the best on the whole road."],
]


## The dish served at `stop_id` ({} if none): {id, stop, name, about}.
static func at_stop(stop_id: String) -> Dictionary:
	for dish in DISHES:
		if dish[1] == stop_id:
			return as_dict(dish)
	return {}


static func find(id: String) -> Dictionary:
	for dish in DISHES:
		if dish[0] == id:
			return as_dict(dish)
	return {}


static func as_dict(dish: Array) -> Dictionary:
	return {id = dish[0], stop = dish[1], name = dish[2], about = dish[3]}


## The dishes in trip order.
static func all() -> Array:
	return DISHES.map(func(dish): return as_dict(dish))
