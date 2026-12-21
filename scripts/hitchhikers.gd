class_name Hitchhikers
## Hitchhikers: now and then someone stands by the road with their thumb
## out. Click them to give them a lift: they ride on the back of your ride to
## the next stop, chat on the way, and thank you there with bonus feet and a
## line in the Guestbook.
##
## Like the animals (Wildlife), where they stand is worked out from the road
## (one slot in ONE_IN), so they drift by with the scenery. Who it is depends
## on the region: cowboys out west, surfers by the sea. Nobody hitches after
## dark, except Zib.
##
## They're drawn in code from one little person (STAND, or SIT when riding)
## in their own colours, with their hats and gear laid over it (GEAR).

const ONE_IN := 260
const PX := 1.0
## Bonus for a ride, in keys' worth of feet (GameState.stride()).
const THANKS_KEYS := 400
## Seconds between their chatter on the way (at random in this range).
const CHAT_GAP := Vector2(70.0, 150.0)

## A person standing with their thumb out, facing right. s skin, k eyes, h
## hair, c shirt, p trousers, b shoes. 12 by 16, with room round them for
## hats and gear.
const STAND := [
	"............",
	"............",
	"....hhh.....",
	"...hhhhh....",
	"...hssks....",
	"....sss.....",
	"...ccccc.s..",
	"..cccccccs..",
	"..c.ccc.....",
	"..s.ccc.....",
	"....ppp.....",
	"....p.p.....",
	"....p.p.....",
	"....p.p.....",
	"...bb.bb....",
	"............",
]
## Riding along: sitting, legs out in front.
const SIT := [
	"............",
	"............",
	"....hhh.....",
	"...hhhhh....",
	"...hssks....",
	"....sss.....",
	"...ccccc....",
	"..ccccccc...",
	"..s.ccc.s...",
	"....pppppp..",
	"........bb..",
]
## Hats and gear, laid over the person: a gear colour (a, or g and d) where
## there's a letter.
const GEAR := {
	cowboy = ["............", "....aaa.....", "..aaaaaaa..."],
	cap = ["............", "............", "...aaaa.....", "...aaaaaa..."],
	beanie = [".....a......", "....aaa.....", "...aaaaa...."],
	bun = ["............", "....hh......", "...hhh......"],
	glasses = ["............", "............", "............", "............", "....dddd...."],
	beard = ["............", "............", "............", "............", "............", "...hhhhh....",
		"....hhh....."],
	pack = ["............", "............", "............", "............", "............", ".gg.........",
		"ggg.........", "ggg.........", "ggg.........", "ggg.........", ".gg........."],
	guitar = ["............", "............", "............", ".d..........", ".d..........", ".d..........",
		".d..........", "gdg.........", "ggg.........", "ggg.........", ".g.........."],
	board = [".g..........", "ggg.........", "gdg.........", "ggg.........", "ggg.........", "gdg.........",
		"ggg.........", "ggg.........", "gdg.........", "ggg.........", "ggg.........", "gdg.........",
		"ggg.........", ".g.........."],
	lei = ["............", "............", "............", "............", "............", "............",
		"...adada...."],
	antennae = ["...a...a....", "....a.a....."],
	bucket = ["............", "............", "...aaaa.....", "..aaaaaa...."],
}

## Everyone who might be by the road. `regions` empty: anywhere. `night`:
## only after dark. `weight` against the others (2 is someone at home here).
## `hello` takes where they're going.
const PEOPLE := [
	{id = "dot", name = "Big Dot", about = "A retired long-haul trucker, three million miles and counting.",
		colours = {s = "e0b090", h = "b8b0a8", c = "c8382a", p = "3a4a6a", b = "3a2a20", a = "2e6fb0"}, gear = ["cap"],
		regions = [], weight = 1.0,
		hello = "Well, thank you, sugar! I'm only going as far as %s.",
		chat = ["Back in my trucking days I'd have done this whole road before lunch.", "Breaker breaker, this is Big Dot riding shotgun.",
			"Best pie on any road is at a truck stop. Remember that.", "You keep it steady, now. Steady wins."],
		thanks = "Here's for the gas. Keep the shiny side up!"},
	{id = "jun", name = "Jun", about = "A backpacker seeing the whole country on foot, mostly.",
		colours = {s = "e8c0a0", h = "1a1a22", c = "3c8f4a", p = "7a6a50", b = "5a3a26", a = "e8a030", g = "c8582a"},
		gear = ["beanie", "pack"], regions = [], weight = 1.0,
		hello = "Oh, a ride! My feet thank you. Could you drop me at %s?",
		chat = ["I've walked four hundred miles so far. Riding is cheating, but just this once.",
			"Everyone says the stars are better out here. They're right.", "I keep a list of every town I've slept in. It's long.",
			"Have you ever just stopped to listen? The road hums."],
		thanks = "Thank you, friend! Take this, I owe you one."},
	{id = "hank", name = "Hank", about = "A cowboy whose horse wandered off. Again.",
		colours = {s = "d8a070", h = "6a4a30", c = "4f7fb8", p = "3a4a6a", b = "6a3a1e", a = "a87a4a"}, gear = ["cowboy"],
		regions = ["plains", "prairie", "desert", "badlands", "bigsky", "hillcountry", "transpecos", "sagebrush", "trail",
			"chihuahuan", "highdesert", "redrock"], weight = 1.0,
		hello = "Much obliged, partner. My horse took off toward %s, so that's where I'm headed.",
		chat = ["That horse of mine has a mind of her own. Name's Trouble, for a reason.",
			"See that sky? Big enough to get lost in.", "Never trust a man who doesn't like chili.",
			"Yonder's a good word. We should say it more."],
		thanks = "There she is, the rascal! Thank you kindly, partner."},
	{id = "rosa", name = "Rosa", about = "A mariachi on her way to play a wedding, with her guitar.",
		colours = {s = "c89070", h = "1a1a22", c = "1a1a22", p = "1a1a22", b = "3a2a20", g = "c8822a", d = "6a3a1e",
			a = "e8c040"}, gear = ["guitar"],
		regions = ["desert", "chihuahuan", "transpecos", "hillcountry", "gulf", "eastsierra", "deathvalley", "coast",
			"redrock"], weight = 1.0,
		hello = "Gracias! The wedding is in %s and I can't be late.",
		chat = ["Want to hear a song? Ay-ay-ay-ay...", "The trumpet player is my cousin. He's always late.",
			"A good song is like a good road. It takes you somewhere.", "I've played a hundred weddings. I cry at every one."],
		thanks = "You saved the wedding! A song for you, and this."},
	{id = "kai", name = "Kai", about = "A surfer chasing the next big swell.",
		colours = {s = "c88a60", h = "e8c870", c = "2f9a8f", p = "e8a030", b = "c8a878", g = "f2f2ee", d = "e85a4a"},
		gear = ["board"],
		regions = ["pacific", "coast", "hanacoast", "northshore", "keys", "outerbanks", "gulf"], weight = 1.0,
		hello = "Duuude, thanks! Surf's up at %s, I hear.",
		chat = ["Riding a wave is like typing. You just gotta find the flow.", "I lost a board to a sea lion once. True story.",
			"Smell that? Salt air. Best smell there is.", "Gnarly ride you've got here."],
		thanks = "Stoked! Here, catch."},
	{id = "bea", name = "Grandma Bea", about = "On her way to see the grandkids, with a tin of cookies.",
		colours = {s = "f0c8a8", h = "d8d8e0", c = "c870a0", p = "6a5a8a", b = "3a2a20", d = "3a3a4a"}, gear = ["bun", "glasses"],
		regions = [], weight = 1.0,
		hello = "Aren't you a dear! My grandkids are in %s. Cookie?",
		chat = ["Have you eaten? You look thin. Have a cookie.", "When I was your age we didn't have any of these keyboards.",
			"My grandson types so fast. Not as fast as you, mind.", "Call your mother, dear. She worries."],
		thanks = "Thank you, sweetheart. Take the whole tin, and this."},
	{id = "ellis", name = "Dr. Ellis", about = "A geologist who can't pass a rock without telling you how old it is.",
		colours = {s = "e8c0a0", h = "8a6a4a", c = "c8a878", p = "6a5a40", b = "5a3a26", a = "a89a6a", d = "2a2a30",
			g = "4a6a8c"}, gear = ["bucket", "glasses", "pack"],
		regions = ["canyon", "redrock", "badlands", "geysers", "deathvalley", "icefields", "tetons", "sanddunes", "eastsierra"],
		weight = 1.0,
		hello = "Splendid! I have rocks to look at in %s.",
		chat = ["That layer there? About two hundred million years old. Give or take.",
			"People think rocks are boring. People are wrong.", "Erosion is just patience, really.",
			"I named my dog Basalt. She's very solid."],
		thanks = "Thank you! Here, a fossil for your trouble. And this."},
	{id = "lou", name = "Big Lou", about = "A lumberjack heading home after a long season in the woods.",
		colours = {s = "e0b090", h = "8a3a1e", c = "c8382a", p = "3a4a6a", b = "3a2a20", a = "c8382a"}, gear = ["beanie", "beard"],
		regions = ["forest", "northwoods", "cascades", "boreal", "superior", "northrockies", "peace", "yukon", "gorge"],
		weight = 1.0,
		hello = "Thanks, little buddy! %s, if it's on your way.",
		chat = ["I've counted the rings on a tree older than this country.", "Flapjacks. That's what I want. A mountain of flapjacks.",
			"The woods are quiet, but they're never silent.", "Timberrr! Sorry. Habit."],
		thanks = "You're a good egg. Here, for the road."},
	{id = "lula", name = "Lula", about = "A singer with a beat-up guitar and a song in every town.",
		colours = {s = "8a5a3a", h = "1a1a22", c = "e8a030", p = "2e6fb0", b = "c8382a", g = "a8582a", d = "3a2010"},
		gear = ["guitar"],
		regions = ["trace", "blueridge", "delta", "keystone", "newengland", "plains", "lowcountry"], weight = 1.0,
		hello = "You're a lifesaver. I've got a gig in %s tonight.",
		chat = ["Every road has a song in it. You just have to listen for it.", "I wrote a song about a flat tyre once. Big hit.",
			"The blues were born on roads like this one.", "Hum along if you know it."],
		thanks = "I'll put you in a song. Promise. And here."},
	{id = "sully", name = "Sully", about = "A bush pilot whose plane is in the shop.",
		colours = {s = "e0b090", h = "6a4a30", c = "6a5a3a", p = "4a4a3a", b = "3a2a20", a = "5a3a26", d = "8ac0d8"},
		gear = ["cap", "glasses"],
		regions = ["yukon", "kluane", "interior", "boreal", "peace", "athabasca", "icefields", "northrockies"], weight = 1.0,
		hello = "Grounded, can you believe it? Fly me to %s. Well, drive me.",
		chat = ["From up there this road looks like a piece of string.", "I've landed on lakes, glaciers and once a highway.",
			"Wind's from the northwest. I can feel it.", "Ground travel. Charming. Slow, but charming."],
		thanks = "Thanks for the lift! Next time it's on me, up in the air."},
	{id = "ada", name = "Ada", about = "A lighthouse keeper on her day off.",
		colours = {s = "f0c8a8", h = "c8582a", c = "2e4a7a", p = "2e4a7a", b = "1a1a22", a = "f2f2ee"}, gear = ["beanie"],
		regions = ["newengland", "seacoast", "outerbanks", "lakeshore", "superior", "pacific", "coast"], weight = 1.0,
		hello = "A ride! How lovely. I'm off to %s for some chowder.",
		chat = ["I've kept the light burning for thirty years. Not one ship lost.", "Fog's the worst. You can't see a thing.",
			"There are three hundred steps up my lighthouse. I count them.", "The sea's never the same twice."],
		thanks = "Thank you, dear. Follow the light home, always."},
	{id = "mo", name = "Ranger Mo", about = "A park ranger, off to lead a nature walk.",
		colours = {s = "c89070", h = "1a1a22", c = "c8a868", p = "4f6b3a", b = "3a2a20", a = "6a5a3a"}, gear = ["cowboy"],
		regions = ["geysers", "tetons", "glacier", "alpine", "rockies", "highsierra", "canyon", "aspens", "bowvalley"],
		weight = 1.0,
		hello = "Thanks! I've got a nature walk to lead at %s.",
		chat = ["Leave no trace. Take only pictures.", "Saw a bear this morning. We both said nope and went the other way.",
			"Did you know a moose can swim twenty miles?", "Best job in the world, this."],
		thanks = "Thanks, and remember: don't feed the bears!"},
	{id = "leilani", name = "Leilani", about = "A hula dancer on her way to a lūʻau, with a lei for you.",
		colours = {s = "b8805a", h = "1a1a22", c = "e85a7a", p = "3c8f4a", b = "b8805a", a = "f2d040", d = "e85a4a"},
		gear = ["lei"], regions = ["hanacoast", "northshore", "rainforest"], weight = 1.0,
		hello = "Aloha, and mahalo! I'm dancing at %s tonight.",
		chat = ["Every move in hula tells a story.", "Slow down, the island says. So we do.",
			"That's a nēnē over there! Our state bird.", "Smell the plumeria? Sweetest thing."],
		thanks = "Mahalo nui loa! A lei for you, and this."},
	{id = "boudreaux", name = "Boudreaux", about = "A crawfisherman with a story for every bayou.",
		colours = {s = "e0b090", h = "4a3a2a", c = "6a8a4a", p = "3a4a6a", b = "f2f2ee", a = "c8382a"}, gear = ["cap", "beard"],
		regions = ["delta", "gulf", "lowcountry", "everglades", "keys"], weight = 1.0,
		hello = "Mais, merci! Take me to %s, cher.",
		chat = ["That gator back there owes me five dollars.", "You put a little cayenne on anything, it's better.",
			"The bayou's got more stories than water.", "Laissez les bons temps rouler!"],
		thanks = "Merci beaucoup, cher! Come by for a boil sometime."},
	{id = "zib", name = "Zib", about = "A small green visitor from very far away. Very, very far.",
		colours = {s = "8ad85a", h = "8ad85a", c = "c8c8d8", p = "c8c8d8", b = "8a8aa0", a = "8ad85a", k = "1a1a22"},
		gear = ["antennae"], regions = ["desert", "highdesert", "deathvalley", "chihuahuan", "transpecos", "redrock"],
		weight = 0.35, night = true,
		hello = "GREETINGS. ZIB REQUIRES TRANSPORT TO %s. ZIB'S SHIP IS... PARKED.",
		chat = ["YOUR PLANET HAS MANY ROADS. ZIB APPROVES.", "WHAT IS THIS 'KEYBOARD'? ZIB WILL TAKE ONE HOME.",
			"ON ZIB'S WORLD WE HAVE NO PIE. TRAGIC.", "ZIB WAS NEVER HERE. YOU SAW NOTHING."],
		thanks = "ZIB THANKS YOU, EARTHLING. TAKE THIS. TELL NO ONE."},
]


static func find(id: String) -> Dictionary:
	for person in PEOPLE:
		if person.id == id:
			return person
	return {}


## Who might be by the road in a region: the ones at home here count double.
static func for_region(region: String, night: bool) -> Array:
	var out := []
	for person in PEOPLE:
		if person.get("night", false) == night and (person.regions.is_empty() or region in person.regions):
			out.append(person)
	return out


static func _roll(slot: int, region: String) -> int:
	return absi(hash("hitch %d %s" % [slot, region]))


## Who's hitching at a slot of the scenery, or {} for no one.
static func at_slot(slot: int, region: String, night: bool) -> Dictionary:
	if not RoadUnlocks.open("hitchhikers"):
		return {}
	var roll := _roll(slot, region)
	var one_in := Pace.one_in(ONE_IN)
	if roll % one_in != 0:
		return {}
	var here := for_region(region, night)
	if here.is_empty():
		return {}
	var total := 0.0
	for person in here:
		total += _weight(person, region)
	var pick := float((roll / one_in) % 100000) / 100000.0 * total
	for person in here:
		pick -= _weight(person, region)
		if pick < 0.0:
			return person
	return here[-1]


static func _weight(person: Dictionary, region: String) -> float:
	return person.weight * (2.0 if region in person.regions else 1.0)


## The hitchhikers in view: {n, person, at (art px, top-left), size}, as
## Wildlife.in_view.
static func in_view(region: String, left: float, width: float, floor_y: float, night: bool, slot_size: float) -> Array:
	var out := []
	for slot in range(floori((left - 20.0) / slot_size), floori((left + width) / slot_size) + 1):
		var person := at_slot(slot, region, night)
		if person.is_empty():
			continue
		var x := slot * slot_size + 3.0 - left
		var size := Vector2(STAND[0].length(), STAND.size()) * PX
		out.append({n = slot, person = person, at = Vector2(snappedf(x, 0.5), floor_y - 2.5 - size.y + 1.0), size = size})
	return out


static func box(hitcher: Dictionary) -> Rect2:
	return Rect2(hitcher.at + Vector2(2, 1), hitcher.size - Vector2(4, 2)).grow(1.0)


## Draws someone, standing (thumb out) or sitting, with the top-left at
## `at`, each pixel `px`; `facing` -1 faces left. `tint` lights them like
## the scenery; with `shade` every pixel is that colour.
static func draw(canvas: CanvasItem, person: Dictionary, at: Vector2, px: float, sitting := false, facing := 1.0,
		tint := Color.WHITE, shade := Color(0, 0, 0, 0)) -> void:
	var rows: Array = (SIT if sitting else STAND).duplicate()
	for gear in person.gear:
		var over: Array = GEAR[gear]
		for y in mini(over.size(), rows.size()):
			var row: String = rows[y]
			var top: String = over[y]
			for x in top.length():
				if top[x] != ".":
					row[x] = top[x]
			rows[y] = row
	var wide: int = rows[0].length()
	var colours: Dictionary = person.colours
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var c := row[x]
			if c == ".":
				continue
			var colour: Color
			if shade.a > 0.0:
				colour = shade
			else:
				colour = Color(colours.get(c, "1a1a22" if c == "k" else "ff00ff"))
				colour = Color(colour.r * tint.r, colour.g * tint.g, colour.b * tint.b, tint.a)
			var column := x if facing > 0.0 else wide - 1 - x
			canvas.draw_rect(Rect2(at + Vector2(column, y) * px, Vector2(px, px)), colour)


static func sit_size() -> Vector2:
	return Vector2(SIT[0].length(), SIT.size()) * PX


## Loaded by path, not by class name, so they work even before Godot has
## noticed the new scripts (an out-of-date class list broke the game).
const Pace := preload("res://scripts/pace.gd")
const RoadUnlocks := preload("res://scripts/road_unlocks.gd")
