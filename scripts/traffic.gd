class_name Traffic
extends RefCounted
## Life on the road behind the buddy: cars, pickups, vans, RVs, motorbikes and
## big rigs coming the other way in the far lane, a hitchhiker or a farm stand
## by the road now and then, and the cones and crews of road works while
## GameState has some on.
##
## The traffic is worked out from the clock (each few seconds either has a
## car or not), so it needs nothing kept; the hitchhikers and stands belong to
## stretches of road, so they drift by with it like the other props.
## Everything is drawn in art pixels through the Scenery's light.

const PX := 0.5  ## one pixel of the art, in art px
const BUDDY_X := Buddy.ART_SIZE.x / 2.0  ## about where the buddy is in the window

## Seconds between possible cars, and the chance of one in each: a car
## every 20 seconds or so on a busy road, so the road isn't always full.
const EVERY := 12.0
const CHANCE := 0.55
## How fast they go by, in art px a second.
const SPEED := Vector2(26.0, 40.0)

## How busy each part of the road is (1 if not listed).
const BUSY := {
	desert = 0.55, redrock = 0.6, chihuahuan = 0.45, transpecos = 0.45, sanddunes = 0.5, badlands = 0.5,
	sagebrush = 0.55, highdesert = 0.55, canyon = 0.6, keys = 0.8, everglades = 0.7, outerbanks = 0.8,
	deathvalley = 0.4, eastsierra = 0.6,
}
## Which vehicles come by, and how often (more RVs by the parks, more rigs
## on the plains, logging trucks in the woods).
const KINDS := {sedan = 30, pickup = 18, van = 10, rv = 8, semi = 10, moto = 6}
const MORE := {
	rv = ["redrock", "geysers", "tetons", "glacier", "rockies", "alpine", "canyon", "aspens", "frontrange", "bigsky",
			"cascades", "sanddunes", "deathvalley", "highsierra"],
	semi = ["plains", "prairie", "transpecos", "chihuahuan", "highdesert", "snakeriver"],
	logs = ["forest", "cascades", "northwoods", "superior", "pacific"],
	moto = ["blueridge", "badlands", "trail", "bigsky", "hillcountry", "eastsierra"],
}

const BODIES := [Color("c9564a"), Color("4f7fb8"), Color("e2b84a"), Color("6aa56a"), Color("e8e2d6"),
		Color("3d3f52"), Color("c97b3d"), Color("8c6bb0"), Color("7fb8c4"), Color("b8b2a8")]
const GLASS := Color("9cc4d8")
const TIRE := Color("26222e")
const OUTLINE := Color("2e2a40")
const HUB := Color("8a8698")
const CHROME := Color("d6d6de")
const TAIL := Color(1.0, 0.25, 0.2)
const CREAM := Color("efe6d2")
const LOGS := [Color("8a5a33"), Color("9a6a3f"), Color("7a4c2c")]
const LOG_END := Color("d8b07a")

## A farm stand or a hitchhiker on about one stretch of road (SPAN art px) in SPAN_CHANCE.
const SPAN := 200.0
const SPAN_CHANCE := 3
## What the farm stands sell, by region: [sign, produce colours].
const STANDS := {
	plains = ["CORN", [Color("f0d04a"), Color("7aa84a")]],
	prairie = ["HONEY", [Color("e0a030"), Color("f0c050")]],
	desert = ["CHILE", [Color("c83a2a"), Color("6a9a3a")]],
	redrock = ["JERKY", [Color("7a3a2a"), Color("a0603a")]],
	coast = ["ORANGES", [Color("f08a2a"), Color("f0a040")]],
	pacific = ["BERRIES", [Color("6a3a8a"), Color("c83a4a")]],
	forest = ["BERRIES", [Color("6a3a8a"), Color("c83a4a")]],
	northwoods = ["PIE", [Color("d8a060"), Color("6a3a8a")]],
	delta = ["PECANS", [Color("8a5a33"), Color("a87040")]],
	newengland = ["APPLES", [Color("c8302a"), Color("e0c040")]],
	seacoast = ["APPLES", [Color("c8302a"), Color("e0c040")]],
	lowcountry = ["PEACHES", [Color("f0a060"), Color("e87050")]],
	hillcountry = ["PEACHES", [Color("f0a060"), Color("e87050")]],
	lakeshore = ["CHERRIES", [Color("b82030"), Color("d83040")]],
	blueridge = ["CIDER", [Color("c8302a"), Color("d8a040")]],
	gulf = ["MELONS", [Color("4a8a3a"), Color("e04a4a")]],
	trace = ["MELONS", [Color("4a8a3a"), Color("e04a4a")]],
	snakeriver = ["SPUDS", [Color("a8804a"), Color("c09a60")]],
	keystone = ["PRETZELS", [Color("a86a30"), Color("c88a40")]],
}
const STAND_DEFAULT := ["FRUIT", [Color("e04a3a"), Color("f0c040")]]
const WOOD := Color("a8754a")
const WOOD_DARK := Color("6e4a30")
const AWNING := [Color("d8483a"), Color("f2ece0")]
const SKIN := [Color("f0c8a0"), Color("c8946a"), Color("8a5a3a"), Color("e0b088")]
const SHIRTS := [Color("d0503a"), Color("3a7ab0"), Color("e0b040"), Color("4a9a5a"), Color("8a5aa0")]
const JEANS := Color("3a4a78")
const PACK := Color("7a5a3a")

const CONE := Color("f07a2a")
const STRIPE := Color("f4f0e8")
const VEST := Color("f0d020")
const DIGGER := Color("f0b020")
const AMBER := Color(1.0, 0.68, 0.18)


## The cars going by now, coming the other way along the far lane.
func draw_cars(sc: Scenery, region: String, top: float, width: float) -> void:
	for car in cars_now(sc._time, region, top, width, sc._dark):
		_draw_car(sc, car.kind, car.roll, car.at, width)
		if car.plate != "":
			_draw_plate(sc, car)


## Each vehicle's length and height, in pixels of the art.
const LENGTHS := {sedan = 24, pickup = 26, van = 22, rv = 40, semi = 56, logs = 56, moto = 12}
const HEIGHTS := {sedan = 9, pickup = 10, van = 11, rv = 15, semi = 19, logs = 14, moto = 14}


## The cars on the road at `time` (seconds): {n (which car), roll, kind, at
## (its front, at the wheels' bottom, in art px), length, height (art px),
## plate (a Plates code, or "" if you can't make it out)}. The same for a
## time every time, so the buddy can tell which car was clicked.
static func cars_now(time: float, region: String, top: float, width: float, dark: float) -> Array:
	var busy: float = BUSY.get(region, 1.0) * (0.55 if dark > 0.7 else 1.0)
	var beat := floori(time / EVERY)
	var out := []
	for n in [beat - 1, beat]:
		var roll := _roll(n, 1)
		if (roll % 1000) / 1000.0 >= CHANCE * busy:
			continue
		var start: float = n * EVERY + float((roll / 1000) % 100) / 100.0 * EVERY * 0.6
		var speed := lerpf(SPEED.x, SPEED.y, float((roll / 100000) % 100) / 100.0)
		var x: float = width + 4.0 - (time - start) * speed
		if time < start or x < -32.0:
			continue
		var kind := _kind(region, roll)
		var plate := ""
		if Plates.has_plate(roll):
			var stop := GameState.current_stop()
			plate = Plates.for_car(roll, stop.get("state", ""), GameState.trip().stops.map(func(s): return s.state))
		out.append({n = n, roll = roll, kind = kind, at = Vector2(snappedf(x, PX), top + 1.5),
				length = LENGTHS[kind] * PX, height = HEIGHTS[kind] * PX, plate = plate})
	return out


## Where a car takes a click (art px): a little bigger than it is.
static func car_box(car: Dictionary) -> Rect2:
	return Rect2(car.at - Vector2(0, car.height), Vector2(car.length, car.height)).grow(Plates.GRAB)


## The plate on the back of a car you can make it out on, glinting if it's
## one you haven't spotted yet.
func _draw_plate(sc: Scenery, car: Dictionary) -> void:
	var alpha := Scenery._fade(car.at.x + car.length / 2.0, Buddy.ART_SIZE.x)
	if alpha <= 0.0:
		return
	var plate := Plates.find(car.plate)
	var up := 3.0 if car.kind not in ["rv", "semi", "logs", "moto"] else (6.0 if car.kind != "moto" else 3.0)
	var at: Vector2 = car.at + Vector2(car.length - 2.0 * PX, -(up + 2.0) * PX)
	var size := Vector2(PX * 2.0, PX * 2.0)
	sc._canvas.draw_rect(Rect2(at - Vector2(PX * 0.5, 0), size + Vector2(PX, 0)), sc._lit(OUTLINE, alpha))
	sc._canvas.draw_rect(Rect2(at, Vector2(size.x, PX * 1.5)), sc._lit(plate.back, alpha))
	sc._canvas.draw_rect(Rect2(at, Vector2(size.x, PX * 0.5)), sc._lit(plate.band if plate.band.a > 0.0 else plate.ink, alpha))
	if GameState.plates.has(car.plate) or sc.spotted.has(car.n):
		return
	# A twinkle: a new one for the board.
	var twinkle := 0.5 + 0.5 * sin(sc._time * 8.0 + car.n)
	var centre := at + Vector2(PX, PX * 0.75)
	var arm := 2.0 + twinkle * 1.6
	sc._canvas.draw_circle(centre, 1.8 + twinkle, Color(1.0, 0.95, 0.6, alpha * 0.25))
	var gold := Color(1.0, 0.93, 0.5, alpha * (0.7 + 0.3 * twinkle))
	sc._canvas.draw_line(centre - Vector2(arm, 0), centre + Vector2(arm, 0), gold, 0.5)
	sc._canvas.draw_line(centre - Vector2(0, arm), centre + Vector2(0, arm), gold, 0.5)
	var diag := arm * 0.45
	sc._canvas.draw_line(centre - Vector2(diag, diag), centre + Vector2(diag, diag), Color(gold, gold.a * 0.6), 0.35)
	sc._canvas.draw_line(centre - Vector2(diag, -diag), centre + Vector2(diag, -diag), Color(gold, gold.a * 0.6), 0.35)
	sc._canvas.draw_circle(centre, 0.6, Color(1, 1, 0.9, alpha))


## A well-mixed random number fixed for `n` (the road's hash gives close
## numbers for close slots, which is fine for props but not for this).
static func _roll(n: int, salt: int) -> int:
	return absi(hash(Vector2i(n, salt)))


## Which of BODIES a car is painted (its roll from cars_now).
static func body_index(roll: int) -> int:
	return (roll / 13) % BODIES.size()


static func _kind(region: String, roll: int) -> String:
	var weights := KINDS.duplicate()
	for kind in MORE:
		if region in MORE[kind]:
			weights[kind] = weights.get(kind, 0) + (12 if kind == "logs" else 14)
	var total := 0
	for kind in weights:
		total += weights[kind]
	var pick := (roll / 7) % total
	for kind in weights:
		pick -= weights[kind]
		if pick < 0:
			return kind
	return "sedan"


## One vehicle with its front at `at` (art px, at its wheels' bottom),
## facing left.
func _draw_car(sc: Scenery, kind: String, roll: int, at: Vector2, width: float) -> void:
	var body: Color = BODIES[body_index(roll)]
	var length: float = LENGTHS[kind] * PX
	var alpha := Scenery._fade(at.x + length / 2.0, width)
	if alpha <= 0.0:
		return
	var shapes := []
	var r := func(x: float, y: float, w: float, h: float, color: Color) -> void:
		shapes.append([x, y, w, h, color])
	var wheels := []
	var lamp := Vector2(0, 4)
	match kind:
		"sedan":
			r.call(0, 2, 24, 4, body)
			r.call(0, 2, 24, 1, body.darkened(0.3))
			r.call(5, 6, 13, 3, body)
			r.call(6, 8, 11, 1, body.lightened(0.2))
			r.call(6, 6, 5, 2, GLASS)
			r.call(12, 6, 5, 2, GLASS)
			r.call(0, 3, 1, 2, CHROME)
			wheels = [3, 17]
		"pickup":
			r.call(0, 2, 26, 4, body)
			r.call(0, 2, 26, 1, body.darkened(0.3))
			r.call(5, 6, 9, 4, body)
			r.call(5, 7, 1, 2, GLASS)
			r.call(7, 7, 5, 2, GLASS)
			r.call(14, 5, 12, 1, body.lightened(0.15))
			if (roll / 17) % 3 == 0:  # something in the back
				r.call(16, 6, 6, 3, Color("d8c070") if (roll / 19) % 2 else Color("e8e0d0"))
			r.call(0, 3, 1, 2, CHROME)
			wheels = [3, 19]
		"van":
			var top_color := CREAM if (roll / 17) % 2 else body
			r.call(0, 2, 22, 5, body)
			r.call(1, 7, 21, 4, top_color)
			r.call(0, 2, 22, 1, body.darkened(0.3))
			r.call(1, 7, 2, 3, GLASS)
			r.call(5, 8, 4, 2, GLASS)
			r.call(10, 8, 4, 2, GLASS)
			r.call(15, 8, 5, 2, GLASS)
			wheels = [2, 15]
		"rv":
			r.call(0, 2, 8, 8, CREAM)
			r.call(1, 6, 4, 3, GLASS)
			r.call(8, 2, 32, 13, CREAM)
			r.call(3, 10, 5, 5, CREAM)
			r.call(0, 4, 40, 1, body)
			r.call(8, 12, 32, 1, body.darkened(0.15))
			r.call(12, 8, 6, 3, GLASS)
			r.call(29, 8, 6, 3, GLASS)
			r.call(21, 3, 4, 8, CREAM.darkened(0.12))
			r.call(8, 15, 6, 1, HUB)  # the air conditioner
			lamp = Vector2(0, 5)
			wheels = [3, 30]
		"semi", "logs":
			r.call(0, 2, 11, 8, body)
			r.call(3, 10, 8, 6, body)
			r.call(3, 11, 3, 3, GLASS)
			r.call(7, 11, 3, 3, GLASS)
			r.call(0, 4, 1, 4, CHROME)
			r.call(10, 16, 1, 4, CHROME)
			if kind == "semi":
				var box := CREAM if (roll / 17) % 3 else body.lightened(0.35)
				r.call(12, 3, 44, 16, box)
				r.call(12, 3, 44, 1, TIRE)
				r.call(12, 8, 44, 2, body)
				r.call(12, 18, 44, 1, box.darkened(0.12))
			else:
				r.call(12, 3, 44, 2, TIRE)
				for row in 3:
					r.call(12 + row, 5 + row * 3, 42 - row * 2, 3, LOGS[row])
					r.call(53 - row, 5 + row * 3, 1, 3, LOG_END)
				r.call(13, 5, 1, 10, TIRE)  # the stakes holding them
				r.call(32, 5, 1, 10, TIRE)
			lamp = Vector2(0, 7)
			wheels = [2, 7, 44, 49]
		"moto":
			r.call(2, 3, 8, 2, body)
			r.call(6, 5, 4, 1, TIRE)
			var jacket: Color = SHIRTS[(roll / 17) % SHIRTS.size()]
			r.call(5, 6, 3, 5, jacket)
			r.call(3, 8, 2, 1, jacket)
			r.call(5, 11, 3, 3, body.lightened(0.25))
			r.call(4, 12, 1, 1, GLASS)
			lamp = Vector2(1, 5)
			wheels = [0, 8]
	for x in wheels:
		r.call(x, 0, 4, 3 if kind != "moto" else 4, TIRE)
		r.call(x + 1, 1, 2, 1, HUB)
	_paint(sc, at, shapes, alpha)
	# Spray off the wheels in the wet.
	if sc._weather in ["rain", "storm"]:
		for x in wheels:
			for k in 3:
				var back: float = x + 4 + k * 2 + fposmod(sc._time * 20.0 + k, 2.0)
				sc._canvas.draw_rect(Rect2(at.x + back * PX, at.y - (k % 2 + 1) * PX, PX, PX), Color(0.85, 0.88, 0.95, 0.5 * alpha))
	# Lights after dark: headlamps and a beam ahead, tail lamps behind.
	if sc._dark > 0.3:
		var glow := alpha * (sc._dark - 0.3) / 0.7
		var front := at + Vector2(lamp.x * PX, -(lamp.y + 1) * PX)
		sc._canvas.draw_colored_polygon(PackedVector2Array([front, front + Vector2(-18, -2.5), front + Vector2(-18, 3.0),
				front + Vector2(0, PX)]), Color(Scenery.LAMP, 0.22 * glow))
		sc._canvas.draw_rect(Rect2(front, Vector2(PX, PX)), Color(Scenery.LAMP, glow))
		sc._canvas.draw_rect(Rect2(at + Vector2(length - PX, -(lamp.y + 1) * PX), Vector2(PX, PX)), Color(TAIL, glow))
		sc._canvas.draw_circle(at + Vector2(length, -(lamp.y + 0.5) * PX), 1.2, Color(TAIL, 0.25 * glow))


## Draws `shapes` ([x, y, w, h, colour] in pixels of the art, y up from
## `at`) with a dark outline around them all, like the rest of the art.
func _paint(sc: Scenery, at: Vector2, shapes: Array, alpha: float) -> void:
	var outline := sc._lit(OUTLINE, alpha)
	for it in shapes:
		sc._canvas.draw_rect(Rect2(at.x + (it[0] - 1) * PX, at.y - (it[1] + it[3] + 1) * PX, (it[2] + 2) * PX,
				(it[3] + 1) * PX), outline)
	for it in shapes:
		sc._canvas.draw_rect(Rect2(at.x + it[0] * PX, at.y - (it[1] + it[3]) * PX, it[2] * PX, it[3] * PX),
				sc._lit(it[4], alpha))


## Hitchhikers and farm stands by the stretches of road in view. Drawn
## behind the road, standing on the verge.
func draw_roadside(sc: Scenery, region: String, ground: float, left: float, width: float) -> void:
	for span in range(floori((left - 40.0) / SPAN), floori((left + width) / SPAN) + 1):
		var roll := _roll(span, 2 + region.hash() % 1000)
		if roll % SPAN_CHANCE != 0:
			continue
		var x := span * SPAN + 40.0 + float((roll / 7) % 120) - left
		if region == "keys" and Scenery.is_bridge(x + left):
			continue
		if (roll / 5) % 2 == 0:
			_draw_stand(sc, region, Vector2(snappedf(x, PX), ground), width, roll)
		else:
			_draw_hitchhiker(sc, Vector2(snappedf(x, PX), ground), width, roll)


func _draw_stand(sc: Scenery, region: String, at: Vector2, width: float, roll: int) -> void:
	var alpha := Scenery._fade(at.x + 8.0, width)
	if alpha <= 0.0:
		return
	var shapes := []
	var r := func(x: float, y: float, w: float, h: float, color: Color) -> void:
		shapes.append([x, y, w, h, color])
	var stand: Array = STANDS.get(region, STAND_DEFAULT)
	var produce: Array = stand[1]
	r.call(0, 0, 1, 15, WOOD_DARK)  # posts
	r.call(23, 0, 1, 15, WOOD_DARK)
	r.call(1, 0, 22, 6, WOOD)  # the counter
	r.call(1, 6, 22, 1, WOOD.lightened(0.2))
	for k in 3:
		r.call(2 + k * 7, 2, 6, 1, WOOD_DARK)
	for k in 10:  # heaped produce
		r.call(2 + k * 2, 7 + (k % 2), 2, 2 - (k % 2), produce[k % 2 if (roll / 11 + k) % 3 else 0])
	for k in 13:  # a striped awning with a scalloped edge
		var stripe: Color = AWNING[k % 2]
		r.call(-1 + k * 2, 15, 2, 3, stripe)
		r.call(-1 + k * 2, 14 if k % 2 == 0 else 15, 2, 1, stripe.darkened(0.1))
	# The sign, on a stake by the road.
	r.call(30, 0, 1, 8, WOOD_DARK)
	r.call(25, 7, 12, 6, CREAM)
	r.call(25, 7, 12, 1, CREAM.darkened(0.2))
	_paint(sc, at, shapes, alpha)
	_draw_label(sc, stand[0], at + Vector2(31 * PX, -10 * PX), alpha)
	if sc._dark > 0.4:  # a lantern hung under the awning
		sc._canvas.draw_rect(Rect2(at.x + 5.5, at.y - 7.0, 1.0, 1.0), Color(Scenery.LAMP, alpha))
		sc._canvas.draw_circle(at + Vector2(6, -6.5), 4.0, Color(Scenery.LAMP, 0.18 * alpha * sc._dark))


## Writes a word on a little sign, at the screen's own resolution (art
## pixels are too big for letters).
func _draw_label(sc: Scenery, text: String, center: Vector2, alpha: float) -> void:
	var font := UiTheme.FONT_BOLD
	var font_size := 7 if text.length() <= 6 else 6
	var size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var screen := center * Buddy.SCALE
	sc._canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	sc._canvas.draw_string(font, Vector2(roundf(screen.x - size.x / 2.0), roundf(screen.y + font_size * 0.35)), text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, sc._lit(Color("7a2a20"), alpha))
	sc._canvas.draw_set_transform_matrix(Transform2D(0.0, Vector2(Buddy.SCALE, Buddy.SCALE), 0.0, Vector2.ZERO))


## Someone by the road with their thumb out, a backpack at their feet and a
## cardboard sign, who waves as you come by.
func _draw_hitchhiker(sc: Scenery, at: Vector2, width: float, roll: int) -> void:
	var alpha := Scenery._fade(at.x + 2.0, width)
	if alpha <= 0.0:
		return
	var shapes := []
	var r := func(x: float, y: float, w: float, h: float, color: Color) -> void:
		shapes.append([x, y, w, h, color])
	var skin: Color = SKIN[(roll / 11) % SKIN.size()]
	var shirt: Color = SHIRTS[(roll / 13) % SHIRTS.size()]
	r.call(7, 0, 5, 5, PACK)  # the backpack
	r.call(7, 5, 5, 1, PACK.darkened(0.25))
	r.call(1, 0, 1, 6, JEANS)  # legs
	r.call(3, 0, 1, 6, JEANS)
	r.call(0, 0, 2, 1, TIRE)  # boots
	r.call(3, 0, 2, 1, TIRE)
	r.call(1, 6, 4, 5, shirt)
	r.call(1, 11, 4, 3, skin)
	r.call(1, 13, 4, 1, Color("5a3a2a") if (roll / 17) % 2 else Color("e0c070"))  # hair
	if (roll / 19) % 3 == 0:  # a sunhat
		r.call(0, 14, 6, 1, Color("d8b070"))
		r.call(1, 15, 4, 1, Color("d8b070"))
	r.call(3, 12, 1, 1, TIRE)  # eye
	# The arm: a thumb out, or waving when the buddy is close.
	var wave := absf(at.x - BUDDY_X) < 26.0 and fposmod(sc._time, 0.6) < 0.3
	if wave:
		r.call(-1, 9, 2, 1, shirt)
		r.call(-2, 10, 1, 3, skin)
	else:
		r.call(-2, 9, 3, 1, shirt)
		r.call(-3, 9, 1, 1, skin)
		r.call(-3, 10, 1, 1, skin)  # thumb up
	# A cardboard sign leaning on the pack.
	r.call(13, 0, 7, 5, Color("c8a070"))
	r.call(14, 2, 2, 1, TIRE)
	r.call(17, 2, 2, 1, TIRE)
	_paint(sc, at, shapes, alpha)


## The road works on now: cones along the edge, a ROAD WORK sign, a crew
## member with a SLOW paddle and a digger, at stretches of road as they go by.
## `strength` fades it all in and out.
func draw_works(sc: Scenery, top: float, left: float, width: float, strength: float) -> void:
	if strength <= 0.0:
		return
	var ground := top + 0.5
	# Cones every few px along the far edge of the road.
	var first := floori((left - 2.0) / 7.0)
	for k in range(first, floori((left + width) / 7.0) + 1):
		var x := snappedf(k * 7.0 - left, PX)
		var alpha := Scenery._fade(x, width) * strength
		if alpha <= 0.0:
			continue
		_paint(sc, Vector2(x, ground), [[0, 0, 4, 1, CONE.darkened(0.3)], [1, 1, 2, 4, CONE], [1, 3, 2, 1, STRIPE]], alpha)
	# Every so often, a sign, the crew and their digger behind the cones.
	for span in range(floori((left - 30.0) / 70.0), floori((left + width) / 70.0) + 1):
		var x := snappedf(span * 70.0 + 20.0 - left, PX)
		var alpha := Scenery._fade(x + 4.0, width) * strength
		if alpha <= 0.0:
			continue
		var at := Vector2(x, top - 0.5)
		var shapes := []
		var r := func(px: float, py: float, w: float, h: float, color: Color) -> void:
			shapes.append([px, py, w, h, color])
		var lamp := Vector2.INF
		match posmod(span, 3):
			0:  # a ROAD WORK diamond on a stand, with a flashing lamp
				r.call(4, 0, 1, 8, HUB)
				for row in 7:
					var half := 3 - absi(row - 3)
					r.call(4 - half, 8 + row, half * 2 + 1, 1, CONE if row % 6 else CONE.darkened(0.3))
				r.call(4, 11, 1, 1, TIRE)
				if fposmod(sc._time, 1.0) < 0.5:
					r.call(4, 15, 1, 1, AMBER)
					lamp = at + Vector2(2.25, -7.75)
			1:  # a crew member with a SLOW paddle
				var flip := fposmod(sc._time + span, 4.0) < 2.0
				r.call(1, 0, 1, 5, JEANS)
				r.call(3, 0, 1, 5, JEANS)
				r.call(1, 5, 4, 5, VEST)
				r.call(1, 7, 4, 1, STRIPE)
				r.call(1, 10, 4, 3, SKIN[posmod(span, SKIN.size())])
				r.call(0, 13, 6, 1, Color("f8f8f0"))  # hard hat
				r.call(1, 14, 4, 1, Color("f8f8f0"))
				r.call(-1, 7, 2, 1, VEST)
				r.call(-1, 8, 1, 6, HUB)
				r.call(-3, 14, 5, 5, Color("d83a2a") if flip else Color("40a050"))
			2:  # a little digger, its bucket going up and down
				r.call(0, 0, 14, 3, TIRE)
				r.call(1, 1, 12, 1, HUB)
				r.call(1, 3, 12, 4, DIGGER)
				r.call(7, 7, 6, 6, DIGGER)
				r.call(8, 9, 4, 3, GLASS)
				var lift := 2.0 + 2.0 * sin(sc._time * 1.6 + span)
				r.call(-2, 6, 3, 1, DIGGER.darkened(0.15))
				r.call(-3, 3 + lift, 2, 5, DIGGER.darkened(0.15))
				r.call(-5, 2 + lift, 3, 2, HUB)
				r.call(11, 13, 1, 1, AMBER if fposmod(sc._time, 0.8) < 0.4 else DIGGER)
				if fposmod(sc._time, 0.8) < 0.4:
					lamp = at + Vector2(5.75, -6.75)
		_paint(sc, at, shapes, alpha)
		if lamp != Vector2.INF:
			sc._canvas.draw_circle(lamp, 1.8, Color(AMBER, (0.3 + 0.3 * sc._dark) * alpha))
