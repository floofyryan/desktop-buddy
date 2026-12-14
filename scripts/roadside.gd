class_name Roadside
## Little things that happen by the road while you type: every few thousand
## keys (GameState picks when), one of these comes up. Some are a bonus of
## feet (worth `keys` keys at your stride), others a "boost" that doubles the
## distance of your next `keys` keys. `regions` limits an event to parts of the
## trip (see the stops' region in Route); none means anywhere.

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
	{id = "tumbleweed", kind = "feet", keys = 80, regions = ["desert"], text = "A tumbleweed bounces across the road!"},
	{id = "roadrunner", kind = "boost", keys = 250, regions = ["desert"], text = "A roadrunner races you!"},
	{id = "trading_post", kind = "feet", keys = 150, regions = ["desert"], text = "Cold soda at a trading post!"},
	{id = "oranges", kind = "feet", keys = 150, regions = ["coast", "pacific"], text = "Fresh oranges from a fruit stand!"},
	{id = "otters", kind = "feet", keys = 120, regions = ["pacific"], text = "Sea otters cracking shells on their tummies!"},
	{id = "whale", kind = "feet", keys = 150, regions = ["pacific", "forest"], text = "A whale spouts just offshore!"},
	{id = "slug", kind = "feet", keys = 80, regions = ["forest"], text = "A banana slug crossing the road. Go around!"},
	{id = "elk", kind = "feet", keys = 120, regions = ["forest"], text = "Elk grazing in a misty meadow!"},
	{id = "chowder", kind = "feet", keys = 200, regions = ["forest", "pacific"], text = "Hot clam chowder at a harbor shack!"},
	{id = "log_truck", kind = "boost", keys = 250, regions = ["forest"], text = "Drafting behind a logging truck!"},
	{id = "breeze", kind = "boost", keys = 250, regions = ["coast", "pacific"], text = "A cool sea breeze at your back!"},
]


static func next_gap() -> int:
	return randi_range(EVERY_MIN_KEYS, EVERY_MAX_KEYS)


## A random event that can happen in `region`.
static func pick(region: String) -> Dictionary:
	var fits := EVENTS.filter(func(e): return not e.has("regions") or region in e.regions)
	return fits.pick_random()

