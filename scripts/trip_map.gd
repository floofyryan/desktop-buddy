class_name TripMap
extends Control
## A hand-drawn-looking road map of the trip for the Garage: the route plotted
## from each stop's real latitude and longitude, the part you've driven in
## red, and your buddy's head (with your look and hat) where you are now.

const PILOT_IDLE := preload("res://art/pilot_idle.png")
const PAINT_SHADER := preload("res://scripts/paint.gdshader")

const PAPER := Color("f3e3c3")
const PAPER_EDGE := Color("c9a27e")
const INK := Color("6b4a3a")
const ROAD := Color("d6404c")
const ROAD_OUTLINE := Color("4b1431")
const VISITED := Color("f7cf4a")

## The map's edges, in degrees, and how much narrower a degree of longitude
## is than one of latitude around here (cos 37°).
const WEST := -119.6
const EAST := -86.8
const NORTH := 42.4
const SOUTH := 33.4
const LON_SCALE := 0.8
const MARGIN := Vector2(28, 30)

## Rough middles of the states the road goes through, for labels.
const STATES := [
	["ILLINOIS", 40.1, -89.0], ["MISSOURI", 38.2, -92.6], ["OKLAHOMA", 35.0, -97.4],
	["TEXAS", 34.4, -101.6], ["NEW MEXICO", 34.0, -105.9], ["ARIZONA", 34.0, -111.6], ["CALIFORNIA", 35.6, -117.3],
]


var _head := BuddyHead.new()


func _ready() -> void:
	add_child(_head)


func _process(_delta: float) -> void:
	if is_visible_in_tree():
		queue_redraw()  # the marker pulses


func _draw() -> void:
	var font := get_theme_default_font()
	var paper := StyleBoxFlat.new()
	paper.bg_color = PAPER
	paper.border_color = PAPER_EDGE
	paper.set_border_width_all(3)
	paper.set_corner_radius_all(10)
	draw_style_box(paper, Rect2(Vector2.ZERO, size))

	for state in STATES:
		draw_string(font, _place(state[1], state[2]) - Vector2(40, 0), state[0], HORIZONTAL_ALIGNMENT_CENTER, 80, 11,
				Color(INK, 0.3))

	var feet := Route.lap_feet(GameState.feet)
	var points := PackedVector2Array()
	for stop in Route.STOPS:
		points.append(_place(stop.lat, stop.lon))
	var here := _position_of(feet)

	# The road: dashed where you're still to go, solid red where you've been.
	for i in points.size() - 1:
		_draw_dashed(points[i], points[i + 1], Color(INK, 0.55))
	var driven := PackedVector2Array()
	for i in Route.STOPS.size():
		if Route.feet_at(Route.STOPS[i]) <= feet:
			driven.append(points[i])
	driven.append(here)
	if driven.size() >= 2:
		draw_polyline(driven, ROAD_OUTLINE, 6.0)
		draw_polyline(driven, ROAD, 3.0)

	var next := Route.next_stop(GameState.feet)
	var labelled := 0
	var label_points: Array[Vector2] = []
	for i in Route.STOPS.size():
		var stop: Dictionary = Route.STOPS[i]
		var visited := Route.feet_at(stop) <= feet
		var r := 5.0 if stop.get("major", false) else 3.5
		draw_circle(points[i], r + 1.5, INK)
		draw_circle(points[i], r, VISITED if visited else PAPER)
		var crowded := label_points.any(func(p): return p.distance_to(points[i]) < 45.0)
		if stop.get("major", false) or (stop.id == next.id and not crowded):
			label_points.append(points[i])
			# Alternate labels above and below the road so neighbours don't collide.
			var below := labelled % 2 == 1
			labelled += 1
			var at := points[i] + Vector2(-60, 20 if below else -11)
			var color := ROAD_OUTLINE if stop.id == next.id else INK
			draw_string_outline(font, at, stop.name, HORIZONTAL_ALIGNMENT_CENTER, 120, 12, 4, PAPER)
			draw_string(font, at, stop.name, HORIZONTAL_ALIGNMENT_CENTER, 120, 12, color)

	# You are here.
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 250.0)
	draw_arc(here, 10.0 + pulse * 4.0, 0, TAU, 24, Color(ROAD, 0.7 - pulse * 0.5), 2.0)
	_head.position = here - Vector2(16, 30)

	_draw_shield(Vector2(16, 14))
	var title := "%s · Chicago to Santa Monica" % Route.NAME
	draw_string(font, Vector2(52, 34), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, INK)
	var lap := Route.lap(GameState.feet)
	if lap > 1:
		draw_string(font, Vector2(52, 52), "Lap %d" % lap, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(INK, 0.7))
	_draw_compass(Vector2(size.x - 30, 34))


## Map position for a latitude and longitude, keeping the map's proportions.
func _place(lat: float, lon: float) -> Vector2:
	var area := size - MARGIN * 2.0 - Vector2(0, 30)
	var world := Vector2((EAST - WEST) * LON_SCALE, NORTH - SOUTH)
	var zoom := minf(area.x / world.x, area.y / world.y)
	var offset := MARGIN + Vector2(0, 30) + (area - world * zoom) / 2.0
	return offset + Vector2((lon - WEST) * LON_SCALE, NORTH - lat) * zoom


## Where `feet` into the lap is, between the stops either side of it.
func _position_of(feet: int) -> Vector2:
	var stops := Route.STOPS
	for i in stops.size() - 1:
		var a: int = Route.feet_at(stops[i])
		var b: int = Route.feet_at(stops[i + 1])
		if feet < b:
			var t := float(feet - a) / float(b - a)
			return _place(stops[i].lat, stops[i].lon).lerp(_place(stops[i + 1].lat, stops[i + 1].lon), t)
	return _place(stops[-1].lat, stops[-1].lon)


func _draw_dashed(from: Vector2, to: Vector2, color: Color) -> void:
	var length := from.distance_to(to)
	var dash := 5.0
	var d := 0.0
	while d < length:
		draw_line(from.lerp(to, d / length), from.lerp(to, minf(d + dash, length) / length), color, 2.0)
		d += dash * 2.0


## A little Route 66 shield.
func _draw_shield(at: Vector2) -> void:
	var shape := PackedVector2Array()
	for p in [Vector2(0, 2), Vector2(8, 0), Vector2(15, 3), Vector2(22, 0), Vector2(30, 2), Vector2(30, 18),
			Vector2(24, 27), Vector2(15, 32), Vector2(6, 27), Vector2(0, 18)]:
		shape.append(at + p)
	draw_colored_polygon(shape, Color.WHITE)
	shape.append(shape[0])
	draw_polyline(shape, INK, 2.0)
	draw_rect(Rect2(at + Vector2(3, 5), Vector2(24, 4)), INK)
	draw_string(get_theme_default_font(), at + Vector2(0, 26), "66", HORIZONTAL_ALIGNMENT_CENTER, 30, 15, INK)


func _draw_compass(at: Vector2) -> void:
	draw_colored_polygon(PackedVector2Array([at + Vector2(0, -14), at + Vector2(5, 0), at + Vector2(-5, 0)]), ROAD)
	draw_colored_polygon(PackedVector2Array([at + Vector2(0, 14), at + Vector2(5, 0), at + Vector2(-5, 0)]),
			Color(INK, 0.5))
	draw_string(get_theme_default_font(), at + Vector2(-10, -16), "N", HORIZONTAL_ALIGNMENT_CENTER, 20, 12, INK)


## The top 32 rows of the buddy (head and shoulders), drawn with the paint
## shader so their skin, hair and clothes colours show.
class BuddyHead extends Control:
	const CROP := 32.0

	func _ready() -> void:
		size = Vector2(32, CROP)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var paint := ShaderMaterial.new()
		paint.shader = PAINT_SHADER
		material = paint
		GameState.look_changed.connect(queue_redraw)
		GameState.loadout_changed.connect(queue_redraw)

	func _draw() -> void:
		var draw := func(tex: Texture2D, at: Vector2, color: Color) -> void:
			var offset := at * Buddy.ART_RES  # image pixels; negative for raised crowns
			var rows := minf(tex.get_height(), CROP - offset.y)
			draw_texture_rect_region(tex, Rect2(offset, Vector2(tex.get_width(), rows)),
					Rect2(0, 0, tex.get_width(), rows), color)
		var outfit := Look.outfit_of([GameState.equipped("hat"), GameState.equipped("suit"), GameState.equipped("extra")])
		Look.draw_pilot(draw, GameState.look, PILOT_IDLE, Vector2.ZERO, Vector2.ZERO, false, outfit)
