class_name Rainbows
## Rainbows after the rain. When a spell of rain clears by day, a rainbow
## arcs over the road for the first while after; now and then the sun comes
## through near the end of a rainy spell too (a sun shower). Some are double
## rainbows. After rain on a night with a bright moon, there's sometimes a
## moonbow, pale and silvery. At the end of each sits a pot of gold: click
## it for Road Cash (once a rainbow).

## How long after the rain clears the rainbow stays, in hours.
const AFTER_RAIN := 0.75
## Not every shower ends in a rainbow: one in this many does.
const AFTER_RAIN_ONE_IN := 4
## A moonbow's rarer still: one in this many moonlit ones.
const MOONBOW_ONE_IN := 3
## A sun shower: one rainy spell in this many, for its last this many hours.
const SUN_SHOWER_ONE_IN := 10
const SUN_SHOWER_HOURS := 0.75
## One rainbow in this many is a double.
const DOUBLE_ONE_IN := 4
## How much moon there must be for a moonbow (NightSky.lit).
const MOONBOW_LIT := 0.85
## Road Cash in the pot of gold.
const GOLD := {rainbow = 15, double = 30, moonbow = 25}
## Day enough for a rainbow (Scenery.darkness), and dark enough for a moonbow.
const DAY := 0.35
const NIGHT := 0.6
const WET := ["rain", "storm"]
const DRY := ["clear", "heat"]

## Where the arc is, in the buddy's window (art px): its middle at ground
## level and its radius. The left end's off the window; the right end
## comes down by the road, where the pot is.
const MIDDLE_X := 36.0
const RADIUS := 52.0
## Red on the outside.
const BANDS := [Color("e8403a"), Color("f2902c"), Color("f2d040"), Color("5ab84a"), Color("3a8ae0"), Color("5a4ac8"),
		Color("9a4ac0")]


## Which bow is up in `region` at `at_hour` on `date`: "" for none, or
## "rainbow", "double" or "moonbow". `phase` is the moon's. The
## DESKTOP_BUDDY_RAINBOW environment variable forces one.
static func now(region: String, at_hour: float, date: Dictionary, phase: float) -> String:
	var forced := OS.get_environment("DESKTOP_BUDDY_RAINBOW")
	if forced:
		return forced
	var weather := Scenery.weather(region, at_hour, date)
	var sunny := false
	if weather in DRY and at_hour >= AFTER_RAIN:
		sunny = Scenery.weather(region, at_hour - AFTER_RAIN, date) in WET \
				and _roll(key(at_hour, date), region + "after") % AFTER_RAIN_ONE_IN == 0
	elif weather in WET and fmod(at_hour, 4.0) >= 4.0 - SUN_SHOWER_HOURS:
		sunny = _roll(key(at_hour, date), region) % SUN_SHOWER_ONE_IN == 0
	if not sunny:
		return ""
	var dark := Scenery.darkness(at_hour)
	if dark < DAY:
		return "double" if _roll(key(at_hour, date), region + "double") % DOUBLE_ONE_IN == 0 else "rainbow"
	if dark > NIGHT and NightSky.lit(phase) >= MOONBOW_LIT and weather in DRY \
			and _roll(key(at_hour, date), region + "moon") % MOONBOW_ONE_IN == 0:
		return "moonbow"
	return ""


## Which rainbow this is, so its pot can only be found once: the date and
## the four-hour spell it's in (a rainbow after the rain belongs to the
## spell that's just started; a sun shower's, to its rainy one).
static func key(at_hour: float, date: Dictionary) -> String:
	return "%d-%02d-%02d %d" % [date.year, date.month, date.day, int(at_hour / 4.0)]


## A well-mixed number for some text: a plain string hash changes too
## little when only the end of the text changes.
static func _roll(text: String, salt: String) -> int:
	var h := hash(text + " " + salt) & 0xffffffff
	h = ((h ^ (h >> 16)) * 0x45d9f3b) & 0xffffffff
	h = ((h ^ (h >> 16)) * 0x45d9f3b) & 0xffffffff
	return h ^ (h >> 16)


## The rainbow, at `alpha` (it fades in and out): seven bands, red on the
## outside; a double has a fainter one outside it with the colours the other
## way round; a moonbow is pale, nearly white.
static func draw(canvas: CanvasItem, kind: String, ground: float, alpha: float) -> void:
	var middle := Vector2(MIDDLE_X, ground)
	var moon := kind == "moonbow"
	for i in BANDS.size():
		var colour: Color = BANDS[i].lerp(Color("e8eef8"), 0.75) if moon else BANDS[i]
		canvas.draw_arc(middle, RADIUS - i, PI, TAU, 96, Color(colour, alpha * (0.22 if moon else 0.4)), 1.0)
	if kind == "double":
		for i in BANDS.size():
			var colour: Color = BANDS[BANDS.size() - 1 - i]
			canvas.draw_arc(middle, RADIUS + 5.0 + i, PI, TAU, 96, Color(colour, alpha * 0.16), 1.0)


## Where the pot of gold goes: at the rainbow's right foot, on the ground.
static func pot_at(ground: float) -> Vector2:
	return Vector2(MIDDLE_X + RADIUS - 3.0, ground - 2.5)  # on the verge, like the stands


static func pot_box(ground: float) -> Rect2:
	var at := pot_at(ground)
	return Rect2(at + Vector2(-4.5, -7.5), Vector2(9.0, 8.0))


## A little black pot heaped with gold coins, glinting. `at` is the middle
## of its base, in art px.
static func draw_pot(canvas: CanvasItem, at: Vector2, alpha: float, time: float) -> void:
	var c := func(hex: String, a := 1.0) -> Color:
		return Color(Color(hex), alpha * a)
	# The gold heaped up over the rim.
	canvas.draw_circle(at + Vector2(0, -4.2), 2.6, c.call("f2c838"))
	canvas.draw_rect(Rect2(at + Vector2(-2.5, -6.0), Vector2(1.5, 1.0)), c.call("ffe070"))
	canvas.draw_rect(Rect2(at + Vector2(0.5, -6.75), Vector2(1.5, 1.0)), c.call("ffe070"))
	canvas.draw_rect(Rect2(at + Vector2(-1.0, -5.0), Vector2(1.0, 0.75)), c.call("c89a20"))
	# The pot: a shiny rim, a round iron belly, little legs.
	canvas.draw_rect(Rect2(at + Vector2(-3.25, -2.75), Vector2(6.5, 2.5)), c.call("4a4a5a"))
	canvas.draw_rect(Rect2(at + Vector2(-2.5, -0.5), Vector2(5.0, 0.5)), c.call("3a3a48"))
	canvas.draw_rect(Rect2(at + Vector2(-2.25, 0.0), Vector2(1.0, 0.5)), c.call("2a2a34"))
	canvas.draw_rect(Rect2(at + Vector2(1.25, 0.0), Vector2(1.0, 0.5)), c.call("2a2a34"))
	canvas.draw_rect(Rect2(at + Vector2(-3.75, -3.75), Vector2(7.5, 1.0)), c.call("6a6a7e"))
	canvas.draw_rect(Rect2(at + Vector2(-3.75, -3.75), Vector2(7.5, 0.25)), c.call("a8a8bc"))
	canvas.draw_rect(Rect2(at + Vector2(-2.5, -2.5), Vector2(1.0, 1.25)), c.call("8a8aa0"))
	# A glint that comes and goes over the coins.
	var glint := fmod(time * 0.8, 3.0)
	if glint < 0.5:
		var spot := at + Vector2(-1.5 + glint * 6.0, -6.0)
		var size := sin(glint / 0.5 * PI) * 1.5
		canvas.draw_line(spot - Vector2(size, 0), spot + Vector2(size, 0), c.call("ffffff"), 0.4)
		canvas.draw_line(spot - Vector2(0, size), spot + Vector2(0, size), c.call("ffffff"), 0.4)
