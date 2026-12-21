class_name Kites
## Kites on breezy days. When the wind's up by day, your buddy lets a kite
## out on a string behind the ride, its tail of bows flapping; click it to
## loop the loop. Now and then someone else's kite comes loose and blows by
## on a broken string: click it to catch it, and it's yours, in the Kites
## page on the Collection tab, where you pick which one to fly.

## Every kite: its name, shape (see draw), colours and tail.
const KITES := [
	{id = "diamond", name = "Classic Diamond", shape = "diamond", colors = ["e83a3a", "f8d040"], tail = "bows"},
	{id = "delta", name = "Sky Delta", shape = "delta", colors = ["2a6ae8", "f4f4f8"], tail = "ribbons"},
	{id = "box", name = "Box Kite", shape = "box", colors = ["f08a2a", "fff0d0"], tail = ""},
	{id = "sled", name = "Sled", shape = "sled", colors = ["3ab85a", "f8f070"], tail = "ribbons"},
	{id = "star", name = "Star-Spangled", shape = "star", colors = ["e83a3a", "2a4ab8"], tail = "bows"},
	{id = "eagle", name = "Soaring Eagle", shape = "bird", colors = ["7a4a2a", "f8f4ec"], tail = ""},
	{id = "koi", name = "Koi Windsock", shape = "fish", colors = ["f06a2a", "fbf6f0"], tail = ""},
	{id = "dragon", name = "Dragon", shape = "dragon", colors = ["2a9a5a", "f8c830"], tail = "dragon"},
	{id = "octopus", name = "Octopus", shape = "octopus", colors = ["e86aa8", "fbe0f0"], tail = ""},
	{id = "monarch", name = "Monarch", shape = "butterfly", colors = ["f0902a", "2a2030"], tail = ""},
	{id = "sweetheart", name = "Sweetheart", shape = "heart", colors = ["e8406a", "fbd0dc"], tail = "bows"},
	{id = "rokkaku", name = "Rokkaku", shape = "hexagon", colors = ["fbf6ea", "d8282a"], tail = "ribbons"},
]
## The kite everyone starts with.
const FIRST := "diamond"

## Where the wind's often up: open country, the coasts, the dunes.
const WINDY := ["plains", "prairie", "coast", "pacific", "seacoast", "keys", "gulf", "sanddunes", "badlands",
	"frontrange", "newengland"]
## One spell in this many is breezy: in windy country, and elsewhere.
const WINDY_ONE_IN := 2
const CALM_ONE_IN := 5
## How long a spell of wind (or calm) lasts, in hours.
const SPELL_HOURS := 3.0
## Only by day, and not in rain or snow.
const DARK := 0.35
const WEATHER := ["clear", "heat"]

## Seconds between stray kites on a breezy day.
const STRAY_GAP := Vector2(150.0, 360.0)
const FIRST_STRAY := 60.0
## How fast a stray blows by, art px a second.
const STRAY_SPEED := 6.0
## Keys' worth of feet for catching a stray: a new kite, or one you have.
const STRAY_KEYS := 150
const SPARE_KEYS := 40
## Seconds a loop-the-loop takes.
const LOOP_TIME := 1.1

const STRING := Color(0.95, 0.95, 0.9, 0.75)

const SAY_UP := ["What a breeze! Kite time!", "Feel that wind! Up goes the kite!", "Perfect kite weather!",
	"Let's see how high it goes!"]
const SAY_DOWN := ["The wind's dropped. Reeling it in...", "No more breeze. Kite's coming down."]
const SAY_LOOP := ["Wheee!", "Loop the loop!", "Did you see that?", "Kite tricks!", "Round and round!"]
const SAY_STRAY := ["A kite blowing loose! Somebody lost theirs!", "Look, a runaway kite!", "Catch that kite!"]


## The kite with this id, or {}.
static func find(id: String) -> Dictionary:
	for kite in KITES:
		if kite.id == id:
			return kite
	return {}


## Whether the wind's up in `region` at `at_hour` on `date`, for a kite:
## by day, in fair weather, in spells a few hours long.
static func breezy(region: String, at_hour: float, date: Dictionary, weather: String) -> bool:
	var forced := OS.get_environment("DESKTOP_BUDDY_BREEZE")
	if forced:
		return forced == "1"
	if weather not in WEATHER or Scenery.darkness(at_hour) >= DARK:
		return false
	var spell := "%d-%02d-%02d %d" % [date.year, date.month, date.day, int(at_hour / SPELL_HOURS)]
	return _roll(spell, region) % Pace.one_in(WINDY_ONE_IN if region in WINDY else CALM_ONE_IN) == 0


## The kites not caught yet, for a stray to be one of (all of them, once
## you have every one).
static func strays(owned: Dictionary) -> Array:
	var out := []
	for kite in KITES:
		if not owned.has(kite.id):
			out.append(kite.id)
	if out.is_empty():
		for kite in KITES:
			out.append(kite.id)
	return out


## A kite's clickable box (art px), round its middle.
static func box(at: Vector2) -> Rect2:
	return Rect2(at - Vector2(5.0, 5.0), Vector2(10.0, 11.0))


## A well-mixed number for some text (see Rainbows._roll).
static func _roll(text: String, salt: String) -> int:
	var h := hash(text + " " + salt) & 0xffffffff
	h = ((h ^ (h >> 16)) * 0x45d9f3b) & 0xffffffff
	h = ((h ^ (h >> 16)) * 0x45d9f3b) & 0xffffffff
	return h ^ (h >> 16)


## The kite `kite` with its middle at `at` (art px), turned by `angle`,
## `size` times its usual size. `wind` is the way its tail streams (-1 to
## the left, 1 to the right), `time` flaps the tail.
static func draw(canvas: CanvasItem, kite: Dictionary, at: Vector2, angle: float, time: float, wind := -1.0,
		size := 1.0, alpha := 1.0) -> void:
	var a := Color(kite.colors[0])
	var b := Color(kite.colors[1])
	a.a = alpha
	b.a = alpha
	var dark := a.darkened(0.45)
	var t := Transform2D(angle, Vector2(size, size), 0.0, at)
	if kite.tail != "":
		_draw_tail(canvas, kite, t * Vector2(0, 3.5), time, wind, size, a, b)
	match kite.shape:
		"diamond":
			_poly(canvas, t, [[0, -4.5], [3.5, -1], [0, 0]], a)
			_poly(canvas, t, [[0, -4.5], [-3.5, -1], [0, 0]], b)
			_poly(canvas, t, [[3.5, -1], [0, 4.5], [0, 0]], b)
			_poly(canvas, t, [[-3.5, -1], [0, 4.5], [0, 0]], a)
			_line(canvas, t, [[0, -4.5], [0, 4.5]], dark, size)
			_line(canvas, t, [[-3.5, -1], [3.5, -1]], dark, size)
		"delta":
			_poly(canvas, t, [[0, -3.5], [4.5, 2], [0, 1], [-4.5, 2]], a)
			_poly(canvas, t, [[0, -3.5], [1.5, 1.4], [0, 1], [-1.5, 1.4]], b)
			_line(canvas, t, [[0, -3.5], [0, 2.5]], dark, size)
		"box":
			for y in [-4.0, 0.5]:
				_poly(canvas, t, [[-2.5, y], [2.5, y], [2.5, y + 3.0], [-2.5, y + 3.0]], a)
				_poly(canvas, t, [[0.5, y], [2.5, y], [2.5, y + 3.0], [0.5, y + 3.0]], a.darkened(0.25))
			_line(canvas, t, [[-2.5, -4], [-2.5, 3.5]], b, size)
			_line(canvas, t, [[2.5, -4], [2.5, 3.5]], b, size)
			_line(canvas, t, [[0.5, -4], [0.5, 3.5]], b.darkened(0.2), size)
		"sled":
			_poly(canvas, t, [[-3.5, -3.5], [3.5, -3.5], [2.5, 3.5], [-2.5, 3.5]], a)
			_poly(canvas, t, [[-1, -3.5], [1, -3.5], [0.8, 3.5], [-0.8, 3.5]], b)
			_poly(canvas, t, [[-2.5, 0], [-1.5, 0], [-1.5, 1.5], [-2.5, 1.5]], Color(0, 0, 0, 0.35 * alpha))
			_poly(canvas, t, [[1.5, 0], [2.5, 0], [2.5, 1.5], [1.5, 1.5]], Color(0, 0, 0, 0.35 * alpha))
		"star":
			var points := []
			for i in 10:
				var r := 4.5 if i % 2 == 0 else 1.9
				points.append([sin(TAU * i / 10.0) * r, -cos(TAU * i / 10.0) * r])
			_poly(canvas, t, points, b)
			_poly(canvas, t, [[0, -2.5], [2.3, -0.7], [1.4, 2.0], [-1.4, 2.0], [-2.3, -0.7]], Color(1, 1, 1, alpha))
			_poly(canvas, t, [[0, -1.2], [1.1, -0.3], [0.7, 1.0], [-0.7, 1.0], [-1.1, -0.3]], a)
		"bird":
			_poly(canvas, t, [[-5.5, -1.5], [-2.5, -2.5], [0, -1], [2.5, -2.5], [5.5, -1.5], [2.5, 0.5], [0, 0.5],
					[-2.5, 0.5]], a)
			_poly(canvas, t, [[-5.5, -1.5], [-4, -1.8], [-3.5, 0], [-4.5, -0.5]], b)
			_poly(canvas, t, [[5.5, -1.5], [4, -1.8], [3.5, 0], [4.5, -0.5]], b)
			_poly(canvas, t, [[-1, -1], [1, -1], [0.8, 3], [-0.8, 3]], a.darkened(0.15))
			_poly(canvas, t, [[-0.9, -3.2], [0.9, -3.2], [1, -1], [-1, -1]], b)
			_poly(canvas, t, [[-0.4, -3.6], [0.4, -3.6], [0, -2.8]], Color(0.97, 0.75, 0.2, alpha))
			_poly(canvas, t, [[-1.2, 3], [1.2, 3], [1.6, 4.5], [-1.6, 4.5]], b)
		"fish":
			# A windsock: it streams out with the wind.
			var w := wind
			_poly(canvas, t, [[-1.5 * w, -2.5], [2.5 * w, -2], [5 * w, -1], [5 * w, 1], [2.5 * w, 2], [-1.5 * w, 2.5]], b)
			_poly(canvas, t, [[0.5 * w, -2.2], [2.5 * w, -2], [3 * w, 0], [1.5 * w, 1], [0.3 * w, 0]], a)
			_poly(canvas, t, [[5 * w, -1], [7.5 * w + sin(time * 9.0) * 0.5, -2.5], [6.5 * w, 0],
					[7.5 * w + sin(time * 9.0) * 0.5, 2.5], [5 * w, 1]], a)
			_poly(canvas, t, [[-1.5 * w, -2.5], [-1 * w, -2.5], [-1 * w, 2.5], [-1.5 * w, 2.5]], a.darkened(0.3))
			canvas.draw_circle(t * Vector2(0.2 * w, -0.8), 0.6 * size, Color(0.1, 0.1, 0.15, alpha))
		"dragon":
			_poly(canvas, t, [[0, -3.5], [3, -0.5], [0, 3], [-3, -0.5]], a)
			_poly(canvas, t, [[-1.5, -3.5], [-0.5, -5.5], [0, -3.5]], b)
			_poly(canvas, t, [[1.5, -3.5], [0.5, -5.5], [0, -3.5]], b)
			canvas.draw_circle(t * Vector2(-1.1, -1), 0.55 * size, Color(1, 1, 1, alpha))
			canvas.draw_circle(t * Vector2(1.1, -1), 0.55 * size, Color(1, 1, 1, alpha))
			canvas.draw_circle(t * Vector2(-1.1, -0.9), 0.3 * size, Color(0.1, 0.1, 0.1, alpha))
			canvas.draw_circle(t * Vector2(1.1, -0.9), 0.3 * size, Color(0.1, 0.1, 0.1, alpha))
			_poly(canvas, t, [[-1.2, 1], [1.2, 1], [0, 2.2]], Color(0.85, 0.15, 0.15, alpha))
		"octopus":
			var dome := []
			for i in 9:
				dome.append([-3.5 * cos(PI * i / 8.0), -3.5 * sin(PI * i / 8.0) + 0.5])
			_poly(canvas, t, dome, a)
			for i in 5:
				var x := -2.8 + i * 1.4
				var sway := sin(time * 4.0 + i) * 0.8
				_line(canvas, t, [[x, 0.5], [x + sway * 0.5, 2.5], [x + sway, 4.5]], a.darkened(0.1), size * 1.1)
			canvas.draw_circle(t * Vector2(-1.2, -1), 0.6 * size, b)
			canvas.draw_circle(t * Vector2(1.2, -1), 0.6 * size, b)
			canvas.draw_circle(t * Vector2(-1.2, -0.9), 0.3 * size, Color(0.15, 0.1, 0.2, alpha))
			canvas.draw_circle(t * Vector2(1.2, -0.9), 0.3 * size, Color(0.15, 0.1, 0.2, alpha))
		"butterfly":
			var flap := 1.0 - absf(sin(time * 3.0)) * 0.15
			for side in [-1.0, 1.0]:
				_poly(canvas, t, [[0, -1], [side * 4.5 * flap, -4.5], [side * 5 * flap, -0.5], [0, 0]], a)
				_poly(canvas, t, [[0, 0], [side * 4 * flap, 0.5], [side * 3 * flap, 3.5], [0, 1.5]], a.darkened(0.1))
				_line(canvas, t, [[side * 4.5 * flap, -4.5], [side * 5 * flap, -0.5], [side * 3 * flap, 3.5]], b, size)
				canvas.draw_circle(t * Vector2(side * 3.6 * flap, -2.6), 0.45 * size, Color(1, 1, 1, alpha))
			_line(canvas, t, [[0, -2.5], [0, 2.5]], b, size * 1.4)
			_line(canvas, t, [[0, -2.5], [-1, -4]], b, size * 0.6)
			_line(canvas, t, [[0, -2.5], [1, -4]], b, size * 0.6)
		"heart":
			canvas.draw_circle(t * Vector2(-1.7, -1.8), 2.1 * size, a)
			canvas.draw_circle(t * Vector2(1.7, -1.8), 2.1 * size, a)
			_poly(canvas, t, [[-3.75, -1.3], [3.75, -1.3], [0, 3.5]], a)
			canvas.draw_circle(t * Vector2(-1.8, -2.3), 0.7 * size, b)
		"hexagon":
			_poly(canvas, t, [[0, -4.5], [3, -2.5], [3, 2.5], [0, 4.5], [-3, 2.5], [-3, -2.5]], a)
			canvas.draw_circle(t * Vector2(0, 0), 1.9 * size, b)
			_line(canvas, t, [[0, -4.5], [0, 4.5]], Color(a.darkened(0.4), alpha * 0.6), size * 0.6)
			_line(canvas, t, [[-3, -2.5], [3, -2.5]], Color(a.darkened(0.4), alpha * 0.6), size * 0.6)
			_line(canvas, t, [[-3, 2.5], [3, 2.5]], Color(a.darkened(0.4), alpha * 0.6), size * 0.6)


## The tail streaming off the bottom of the kite, from `from` (art px).
static func _draw_tail(canvas: CanvasItem, kite: Dictionary, from: Vector2, time: float, wind: float, size: float,
		a: Color, b: Color) -> void:
	var count := 9 if kite.tail == "dragon" else 6
	var step := 1.6 * size
	var points := PackedVector2Array([from])
	for i in range(1, count + 1):
		var wave := sin(time * 6.0 - i * 0.9) * 0.9 * size * (i / float(count))
		points.append(from + Vector2(wind * i * step * 0.55, i * step * 0.75 + wave))
	match kite.tail:
		"bows":
			canvas.draw_polyline(points, Color(STRING, a.a * 0.8), 0.3 * size)
			for i in range(1, points.size()):
				if i % 2 == 0:
					var at := points[i]
					var bow: Color = a if i % 4 == 0 else b
					canvas.draw_colored_polygon(PackedVector2Array([at, at + Vector2(-0.9, -0.6) * size,
							at + Vector2(-0.9, 0.6) * size]), bow)
					canvas.draw_colored_polygon(PackedVector2Array([at, at + Vector2(0.9, -0.6) * size,
							at + Vector2(0.9, 0.6) * size]), bow)
		"ribbons":
			canvas.draw_polyline(points, a, 0.6 * size)
			var other := PackedVector2Array()
			for p in points:
				other.append(p + Vector2(0.8 * size * -wind, 0.2))
			canvas.draw_polyline(other, b, 0.5 * size)
		"dragon":
			for i in range(points.size() - 1, 0, -1):
				var r := (1.4 - i * 0.1) * size
				canvas.draw_circle(points[i], r, a if i % 2 else b)


static func _poly(canvas: CanvasItem, t: Transform2D, points: Array, color: Color) -> void:
	var out := PackedVector2Array()
	for p in points:
		out.append(t * Vector2(p[0], p[1]))
	canvas.draw_colored_polygon(out, color)


static func _line(canvas: CanvasItem, t: Transform2D, points: Array, color: Color, width: float) -> void:
	var out := PackedVector2Array()
	for p in points:
		out.append(t * Vector2(p[0], p[1]))
	canvas.draw_polyline(out, color, 0.4 * width)


## The string from the hand to the kite, sagging a little in the middle.
static func draw_string(canvas: CanvasItem, from: Vector2, to: Vector2, alpha := 1.0) -> void:
	var points := PackedVector2Array()
	var sag := minf(from.distance_to(to) * 0.12, 4.0)
	for i in 13:
		var f := i / 12.0
		points.append(from.lerp(to, f) + Vector2(0, sin(PI * f) * sag))
	canvas.draw_polyline(points, Color(STRING, STRING.a * alpha), 0.3)


## Loaded by path, not by class name, so they work even before Godot has
## noticed the new scripts (an out-of-date class list broke the game).
const Pace := preload("res://scripts/pace.gd")
