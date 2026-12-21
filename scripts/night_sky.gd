class_name NightSky
## The night sky over the road: the moon in its real phase, shooting stars
## to wish on (click one: the next WISH_KEYS keys go twice as far), the
## meteor showers on their real dates, when there are many more of them,
## and the northern lights up north. What you've seen goes in the Night
## sky log on the Garage's Collection tab.

## A new moon to count from (6 January 2000, 18:14 UTC), and the moon's month.
const NEW_MOON_UNIX := 947182440.0
const SYNODIC_DAYS := 29.530588853
## How close to the middle of the moon's month counts as a full moon
## (about a day either side).
const FULL_WITHIN := 0.034

## The full moons' old names, by month.
const MOON_NAMES := {1: "Wolf Moon", 2: "Snow Moon", 3: "Worm Moon", 4: "Pink Moon", 5: "Flower Moon",
		6: "Strawberry Moon", 7: "Buck Moon", 8: "Sturgeon Moon", 9: "Harvest Moon", 10: "Hunter's Moon",
		11: "Beaver Moon", 12: "Cold Moon"}

## The big meteor showers: [id, name, month, peak day, days either side
## it's on, where they seem to come from].
const SHOWERS := [
	["quadrantids", "Quadrantids", 1, 3, 1, "out of the north, below the Big Dipper's handle"],
	["lyrids", "Lyrids", 4, 22, 1, "near Vega, the bright star of Lyra"],
	["eta_aquariids", "Eta Aquariids", 5, 6, 2, "low in the east before dawn: bits of Halley's Comet"],
	["perseids", "Perseids", 8, 12, 2, "out of Perseus, in the northeast: the best of the summer"],
	["orionids", "Orionids", 10, 21, 2, "near Orion's raised club: more of Halley's Comet"],
	["leonids", "Leonids", 11, 17, 1, "out of the Lion's mane, fast and bright"],
	["geminids", "Geminids", 12, 14, 1, "near the Twins, Castor and Pollux: the most of the year"],
]

## On a clear night, a shooting star about this often (seconds), and this
## often during a meteor shower. Your buddy sees more lying by the campfire.
const STAR_GAP := 300.0
const SHOWER_GAP := 40.0
const CAMPING_MORE := 2.0
## How dark it has to be to see them, and how long one takes to cross the sky.
const DARK_ENOUGH := 0.6
const STAR_LIFE := 2.2
## After it's gone, a twinkle where it went out that you can still click.
const STAR_LINGER := 0.8
## Keys that go twice as far after a wish.
const WISH_KEYS := 250

const WISHES := ["I wished for an open road!", "I wished for sunny skies all the way!",
		"I wished for pie at the next diner!", "I can't tell you, or it won't come true!",
		"I wished we'd never run out of road!", "I wished for a tailwind!"]


## The moon's phase at `unix` time: 0 new, 0.25 first quarter, 0.5 full,
## 0.75 last quarter.
static func moon_phase(unix: float) -> float:
	return fposmod((unix - NEW_MOON_UNIX) / 86400.0 / SYNODIC_DAYS, 1.0)


static func is_full(phase: float) -> bool:
	return absf(phase - 0.5) <= FULL_WITHIN


## How much of the moon is lit (0 to 1).
static func lit(phase: float) -> float:
	return (1.0 - cos(phase * TAU)) / 2.0


## Everything there is to see for the Night sky log: each meteor shower
## ("shower:<id>"), each month's full moon ("moon:<month>") and the
## northern lights ("aurora").
static func sky_entries() -> Array:
	var out := []
	for shower in SHOWERS:
		out.append("shower:" + shower[0])
	for month in range(1, 13):
		out.append("moon:%d" % month)
	out.append("aurora")
	return out


## The time now as the road sees it (with the preview month, day and hour).
static func unix_now() -> float:
	var date := Scenery.date_now()
	var midnight := Time.get_unix_time_from_datetime_dict({year = date.year, month = date.month, day = date.day,
			hour = 0, minute = 0, second = 0})
	return midnight + Scenery.hour() * 3600.0 - Time.get_time_zone_from_system().bias * 60.0


static func shower_dict(shower: Array) -> Dictionary:
	return {id = shower[0], name = shower[1], month = shower[2], day = shower[3], span = shower[4], from = shower[5]}


static func showers() -> Array:
	return SHOWERS.map(func(s): return shower_dict(s))


static func find_shower(id: String) -> Dictionary:
	for shower in SHOWERS:
		if shower[0] == id:
			return shower_dict(shower)
	return {}


## The meteor shower on at `date` ({year, month, day}), or {}.
static func shower_on(date: Dictionary) -> Dictionary:
	var day := _day_number(date.year, date.month, date.day)
	for shower in SHOWERS:
		for year in [date.year - 1, date.year, date.year + 1]:
			if absi(day - _day_number(year, shower[2], shower[3])) <= shower[4]:
				return shower_dict(shower)
	return {}


## The next time each shower peaks after `date`: [{shower, date}] soonest first.
static func coming_showers(date: Dictionary) -> Array:
	var today := _day_number(date.year, date.month, date.day)
	var out := []
	for shower in SHOWERS:
		var year: int = date.year
		if _day_number(year, shower[2], shower[3]) + shower[4] < today:
			year += 1
		out.append({shower = shower_dict(shower), year = year, days = _day_number(year, shower[2], shower[3]) - today})
	out.sort_custom(func(a, b): return a.days < b.days)
	return out


## Days until the next full moon from `unix` (0 if it's full now).
static func days_to_full(unix: float) -> int:
	var phase := moon_phase(unix)
	if is_full(phase):
		return 0
	return ceili(fposmod(0.5 - phase, 1.0) * SYNODIC_DAYS)


static func _day_number(year: int, month: int, day: int) -> int:
	return int(Time.get_unix_time_from_datetime_dict({year = year, month = month, day = day,
			hour = 12, minute = 0, second = 0}) / 86400.0)


## Whether the sky's clear and dark enough for stars.
static func starry(darkness: float, weather: String) -> bool:
	return darkness >= DARK_ENOUGH and weather in ["clear", "heat"]


## How likely a shooting star is in the next `delta` seconds.
static func star_chance(delta: float, shower: bool, camping: bool) -> float:
	var gap := SHOWER_GAP if shower else STAR_GAP * Pace.factor()
	if camping:
		gap /= CAMPING_MORE
	return delta / gap


## A new shooting star somewhere in the top of a sky `width` wide, above
## `floor_y`: {from, dir, age, speed}. Art px.
static func new_star(width: float, floor_y: float, rng: RandomNumberGenerator) -> Dictionary:
	var top := maxf(2.0, floor_y - 44.0)
	var from := Vector2(rng.randf_range(width * 0.15, width * 0.85), rng.randf_range(top, maxf(top, floor_y - 30.0)))
	var left := rng.randf() < 0.5
	var dir := Vector2(-1.0 if left else 1.0, rng.randf_range(0.25, 0.5)).normalized()
	return {from = from, dir = dir, age = 0.0, speed = rng.randf_range(16.0, 24.0)}


## Where a shooting star's head is now.
static func star_head(star: Dictionary) -> Vector2:
	return star.from + star.dir * star.speed * minf(star.age, STAR_LIFE)


## The box round a shooting star to click it in (art px): its head and a
## bit of its tail, made big enough to hit.
static func star_box(star: Dictionary) -> Rect2:
	var head := star_head(star)
	var tail: Vector2 = head - star.dir * 8.0
	return Rect2(head, Vector2.ZERO).expand(tail).grow(5.0)


## Draws a shooting star: a bright head with a fading tail, and once it's
## gone a twinkle where it went out.
static func draw_star(canvas: CanvasItem, star: Dictionary, px: float) -> void:
	var head := star_head(star)
	if star.age <= STAR_LIFE:
		var fade: float = clampf(star.age / 0.2, 0.0, 1.0) * clampf((STAR_LIFE - star.age) / 0.4, 0.0, 1.0)
		var length := 10.0
		var steps := int(length / px)
		for i in steps:
			var t := float(i) / steps
			var at: Vector2 = head - star.dir * length * t
			canvas.draw_rect(Rect2(at.snappedf(px), Vector2(px, px)), Color(1.0, 0.97, 0.85, (1.0 - t) * 0.9 * fade))
		canvas.draw_circle(head, 1.6, Color(1.0, 0.95, 0.7, 0.25 * fade))
		canvas.draw_rect(Rect2(head.snappedf(px) - Vector2(px, px) * 0.5, Vector2(px, px) * 1.5), Color(1, 1, 1, fade))
	else:
		var left: float = 1.0 - (star.age - STAR_LIFE) / STAR_LINGER
		var size: float = 1.5 + sin(star.age * 20.0) * 0.5
		var c := Color(1.0, 0.96, 0.8, 0.8 * left)
		canvas.draw_rect(Rect2(head - Vector2(size, px / 2.0), Vector2(size * 2.0, px)), c)
		canvas.draw_rect(Rect2(head - Vector2(px / 2.0, size), Vector2(px, size * 2.0)), c)


## Draws the moon at `center`, `radius` across, lit for `phase`: the dark
## part faint, the lit part bright, a row of pixels at a time.
static func draw_moon(canvas: CanvasItem, center: Vector2, radius: float, phase: float, px: float,
		alpha := 1.0, dark_colour := Color(0.75, 0.78, 0.9, 0.12)) -> void:
	var light := Color("f4efd8")
	var rows := int(ceil(radius * 2.0 / px))
	canvas.draw_circle(center, radius * 1.7, Color(1.0, 0.97, 0.85, 0.05 * alpha * lit(phase)))
	for i in rows:
		var y := -radius + (i + 0.5) * px
		var half := sqrt(maxf(0.0, radius * radius - y * y))
		if half <= 0.0:
			continue
		canvas.draw_rect(Rect2(center.x - half, center.y + y - px / 2.0, half * 2.0, px), Color(dark_colour, dark_colour.a * alpha))
		# The edge between light and dark, from the right as it waxes and
		# from the left as it wanes.
		var edge := half * cos(phase * TAU)
		var from := edge if phase < 0.5 else -half
		var to := half if phase < 0.5 else -edge
		if to > from:
			canvas.draw_rect(Rect2(center.x + from, center.y + y - px / 2.0, to - from, px), Color(light, alpha))


## Loaded by path, not by class name, so they work even before Godot has
## noticed the new scripts (an out-of-date class list broke the game).
const Pace := preload("res://scripts/pace.gd")
