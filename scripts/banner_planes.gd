class_name BannerPlanes
## Banner planes: now and then, by day, a little prop plane crosses the sky
## towing a banner. What it says is about your trip (how far to the next
## stop, today's goal, your bingo card, whoever's riding with you) or one of
## the old roadside ads. Sometimes it drops a care package on a parachute:
## click it before it lands to catch it (GameState.open_package).
##
## The buddy flies them (Buddy._update_planes); this has what they say, what's
## in the packages, and how they look.

## Seconds of being out on the road between planes, at random in this range.
const GAP := Vector2(600.0, 1200.0)
## The first one comes a little sooner.
const FIRST_GAP := 480.0
## How fast a plane flies, and a package falls (art px a second).
const SPEED := 13.0
const FALL := 3.0
## How likely a plane is to drop a package.
const DROP_CHANCE := 0.4
## How long a package that's landed stays before it's gone (seconds).
const LANDED_FOR := 8.0
## What a package can hold: feet (PACKAGE_KEYS keys' worth), Road Cash, or a
## tailwind (the next BOOST_KEYS keys go twice as far).
const PACKAGE_KEYS := 300
const PACKAGE_CASH := 10
const BOOST_KEYS := 300
## The banner's text size, in screen px.
const FONT_SIZE := 11

## A little red prop plane, facing right. r body, d trim, w window, k wheels;
## the prop (p) spins.
const PLANE := [
	"r...........",
	"rr....ww....",
	"rrrrrrrrrrr.",
	".rrrdddrrrrp",
	"....ddd.....",
	"....k...k...",
]
const PLANE_COLOURS := {r = "c8382a", d = "8a2a20", w = "9cc4d8", k = "26222e", p = "d8d8d8"}

## The old roadside ads, for when there's nothing about the trip to say.
const ADS := [
	"PIE - 5 MILES", "MOTEL: VACANCY!", "HONK IF YOU LOVE PIE", "WORLD'S BIGGEST BALL OF TWINE?",
	"SEE THE MYSTERY SPOT", "FREE ICE WATER", "EAT HERE, GET GAS", "BEST JERKY IN THE STATE",
	"TRY OUR FAMOUS CHILI", "ARE WE THERE YET?", "SNACKS AHEAD", "KEEP ON TRUCKIN'",
	"WATCH FOR MOOSE", "STAY CURIOUS", "SMILE! YOU'RE ON A ROAD TRIP", "SODA FOUNTAIN NEXT EXIT",
]


## Everything the banner could say today. `context`: you, buddy (names, or
## ""), next (the next stop's name), miles (to it), goal_left (keys to
## today's goal, 0 once it's done), bingo_left (squares to a line, 0 if
## none is close), rider (a hitchhiker's name, or ""), holiday (a greeting,
## or "").
static func messages(context: Dictionary) -> Array:
	var out: Array = ADS.duplicate()
	var you: String = context.get("you", "")
	var buddy: String = context.get("buddy", "")
	if you != "":
		out.append("GO %s GO!" % you.to_upper())
		out.append("%s, YOU'RE DOING GREAT!" % you.to_upper())
		if buddy != "":
			out.append("%s + %s ROAD TRIP" % [buddy.to_upper(), you.to_upper()])
	elif buddy != "":
		out.append("GO %s GO!" % buddy.to_upper())
	if context.get("next", "") != "":
		var miles: int = context.get("miles", 0)
		out.append("%s: %d MILE%s" % [str(context.next).to_upper(), miles, "" if miles == 1 else "S"] if miles > 0
				else "%s: ALMOST THERE!" % str(context.next).to_upper())
	var goal_left: int = context.get("goal_left", 0)
	if goal_left > 0:
		out.append("%s KEYS TO TODAY'S GOAL" % _commas(goal_left))
	elif context.has("goal_left"):
		out.append("GOAL MET TODAY. NICE!")
	if context.get("bingo_left", 0) == 1:
		out.append("BINGO: ONE TO GO!")
	if context.get("rider", "") != "":
		out.append("WELCOME ABOARD, %s!" % str(context.rider).to_upper())
	if context.get("holiday", "") != "":
		out.append(str(context.holiday).to_upper())
	return out


static func _commas(n: int) -> String:
	var text := str(n)
	var out := ""
	while text.length() > 3:
		out = "," + text.right(3) + out
		text = text.left(text.length() - 3)
	return text + out


## The trip's messages come up more often than the ads: a pick weighted
## three to one.
static func pick(context: Dictionary, rng: RandomNumberGenerator) -> String:
	var all := messages(context)
	var own := all.slice(ADS.size())
	if not own.is_empty() and rng.randf() < 0.75:
		return own[rng.randi() % own.size()]
	return all[rng.randi() % all.size()]


## What's in a package: "feet", "cash" or "boost".
static func package_kind(rng: RandomNumberGenerator) -> String:
	var roll := rng.randf()
	return "feet" if roll < 0.5 else ("cash" if roll < 0.8 else "boost")


## The plane's size in art px.
static func plane_size() -> Vector2:
	return Vector2(PLANE[0].length(), PLANE.size())


## Draws the plane with its top-left at `at` (art px, in a canvas scaled to
## art px), facing `dir` (1 right, -1 left), its prop turning with `time`.
static func draw_plane(canvas: CanvasItem, at: Vector2, dir: float, time: float, tint := Color.WHITE) -> void:
	var wide: int = PLANE[0].length()
	for y in PLANE.size():
		var row: String = PLANE[y]
		for x in row.length():
			var c := row[x]
			if c == ".":
				continue
			var colour := Color(PLANE_COLOURS[c])
			colour = Color(colour.r * tint.r, colour.g * tint.g, colour.b * tint.b)
			var column := x if dir > 0.0 else wide - 1 - x
			canvas.draw_rect(Rect2(at + Vector2(column, y), Vector2.ONE), colour)
	# The spinning prop: a blur above and below the nose by turns.
	var nose := at + Vector2(wide if dir > 0.0 else -1.0, 2.0 + (0.0 if int(time * 20.0) % 2 == 0 else 2.0))
	canvas.draw_rect(Rect2(nose, Vector2(1, 1)), Color(0.85, 0.85, 0.85, 0.7))


## Draws a parachute with a crate under it, its bottom centre at `at`.
static func draw_package(canvas: CanvasItem, at: Vector2, sway: float, alpha := 1.0) -> void:
	var crate := Rect2(at + Vector2(-2.5, -4.5), Vector2(5, 4.5))
	var canopy := at + Vector2(sway, -12.0)
	for side in [-1.0, 0.0, 1.0]:
		canvas.draw_line(crate.position + Vector2(2.5 + side * 2.5, 0), canopy + Vector2(side * 5.5, 0.5),
				Color(0.95, 0.95, 0.9, 0.75 * alpha), 0.3)
	var dome := PackedVector2Array()
	for i in 13:
		var a := PI + PI * i / 12.0
		dome.append(canopy + Vector2(cos(a) * 6.0, sin(a) * 4.0))
	canvas.draw_colored_polygon(dome, Color(0.95, 0.35, 0.3, alpha))
	for stripe in [-2.0, 2.0]:
		canvas.draw_line(canopy + Vector2(stripe, -3.6), canopy + Vector2(stripe * 1.3, 0), Color(1, 1, 1, 0.85 * alpha), 0.9)
	canvas.draw_rect(crate, Color(0.66, 0.48, 0.28, alpha))
	canvas.draw_rect(Rect2(crate.position + Vector2(0, 2.0), Vector2(5, 0.6)), Color(0.45, 0.3, 0.16, alpha))
	canvas.draw_rect(Rect2(crate.position + Vector2(2.2, 0), Vector2(0.6, 4.5)), Color(0.45, 0.3, 0.16, alpha))


## The click box of a package (art px).
static func package_box(at: Vector2, sway: float) -> Rect2:
	return Rect2(at + Vector2(-6.5 + sway * 0.5, -17.0), Vector2(13, 18))
