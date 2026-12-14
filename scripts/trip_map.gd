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

## Old road-map colours: each state a slightly different paper tint (the
## ones the road crosses a little warmer), blue water, brown relief.
const LAND_TINTS := [Color("f3e1bd"), Color("eedcb4"), Color("f6e6c8"), Color("ebd9b2")]
const BORDER := Color("c4a88a")
const WATER := Color("b9d8d6")
const COAST := Color("7fb0b4")
const WATER_TEXT := Color("4d8890")
const RIVER := Color("78aebb")
const RELIEF := Color("b8946c")
const SNOW := Color("fffaf0")
const CACTUS := Color("8aa26a")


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

	_draw_geography(font)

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

	# Route 66 shields along the road, like a real road map.
	for i in range(1, points.size() - 1, 4):
		var mid := points[i].lerp(points[i + 1], 0.5)
		if points[i].distance_to(points[i + 1]) > 28.0:
			_draw_shield(mid - Vector2(7, 8), 0.5)

	# The title, on its own scrap of paper so the map doesn't show through.
	var title_box := StyleBoxFlat.new()
	title_box.bg_color = PAPER
	title_box.border_color = PAPER_EDGE
	title_box.set_border_width_all(2)
	title_box.set_corner_radius_all(6)
	draw_style_box(title_box, Rect2(10, 8, 330 if Route.lap(GameState.feet) <= 1 else 330, 42))
	_draw_shield(Vector2(16, 14))
	var title := "%s · Chicago to Santa Monica" % Route.NAME
	draw_string(font, Vector2(52, 34), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, INK)
	var lap := Route.lap(GameState.feet)
	if lap > 1:
		draw_string(font, Vector2(52, 52), "Lap %d" % lap, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(INK, 0.7))
	_draw_compass(Vector2(size.x - 26, size.y - 30))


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
func _draw_shield(at: Vector2, scale := 1.0) -> void:
	var shape := PackedVector2Array()
	for p in [Vector2(0, 2), Vector2(8, 0), Vector2(15, 3), Vector2(22, 0), Vector2(30, 2), Vector2(30, 18),
			Vector2(24, 27), Vector2(15, 32), Vector2(6, 27), Vector2(0, 18)]:
		shape.append(at + p * scale)
	draw_colored_polygon(shape, Color.WHITE)
	shape.append(shape[0])
	draw_polyline(shape, INK, 2.0 * scale if scale >= 1.0 else 1.0)
	if scale >= 1.0:
		draw_rect(Rect2(at + Vector2(3, 5), Vector2(24, 4)), INK)
	draw_string(get_theme_default_font(), at + Vector2(0, 26) * scale, "66", HORIZONTAL_ALIGNMENT_CENTER, 30 * scale,
			int(15 * scale) + (2 if scale < 1.0 else 0), INK)


# --- Geography ------------------------------------------------------------------

func _draw_geography(font: Font) -> void:
	var clip := _paper_clip()
	# Land: every state, filled with its tint. Neighbours are paler.
	for state in MapGeo.STATES:
		var color: Color = LAND_TINTS[state.tint]
		if not state.get("route", false):
			color = color.lerp(Color("fbf3e2"), 0.45)
		for piece in Geometry2D.intersect_polygons(_to_map(state.points), clip):
			draw_colored_polygon(piece, color)
	# Sea and lakes, with a darker coastline.
	for water in MapGeo.WATER:
		for piece in Geometry2D.intersect_polygons(_to_map(water[1]), clip):
			draw_colored_polygon(piece, WATER)
		for line in Geometry2D.intersect_polyline_with_polygon(_closed(_to_map(water[1])), _inset(clip, 1.0)):
			draw_polyline(line, COAST, 1.5)
	# State borders.
	for state in MapGeo.STATES:
		for line in Geometry2D.intersect_polyline_with_polygon(_closed(_to_map(state.points)), clip):
			draw_polyline(line, BORDER, 1.0)
	# Rivers.
	for river in MapGeo.RIVERS:
		for line in Geometry2D.intersect_polyline_with_polygon(_to_map(river.points), clip):
			draw_polyline(line, RIVER, 2.0 if river.name == "Mississippi R." else 1.5)
		if river.name:
			_label(font, river.label, river.name, 9, WATER_TEXT)
	_label(font, MapGeo.PACIFIC_LABEL, "PACIFIC\nOCEAN", 9, WATER_TEXT)
	_label(font, MapGeo.LAKE_LABEL, "Lake\nMichigan", 9, WATER_TEXT)

	# Relief: mountains, hills and desert plants.
	for peak in MapGeo.PEAKS:
		var at := _place(peak[0], peak[1])
		draw_colored_polygon(PackedVector2Array([at + Vector2(-6, 3), at + Vector2(0, -5), at + Vector2(6, 3)]),
				RELIEF.lerp(PAPER, 0.45))
		draw_colored_polygon(PackedVector2Array([at + Vector2(-2, -2), at + Vector2(0, -5), at + Vector2(2, -2)]),
				SNOW)
		draw_polyline(PackedVector2Array([at + Vector2(-6, 3), at + Vector2(0, -5), at + Vector2(6, 3)]), RELIEF, 1.0)
	for hill in MapGeo.HILLS:
		var at := _place(hill[0], hill[1])
		draw_arc(at, 5.0, PI, TAU, 8, RELIEF, 1.0)
		draw_arc(at + Vector2(7, 2), 4.0, PI, TAU, 8, RELIEF, 1.0)
	for spot in MapGeo.DESERT:
		var at := _place(spot[0], spot[1])
		draw_line(at + Vector2(0, -5), at + Vector2(0, 3), CACTUS, 2.0)
		draw_polyline(PackedVector2Array([at + Vector2(-3, -3), at + Vector2(-3, -1), at + Vector2(0, -1)]), CACTUS, 1.5)
		draw_polyline(PackedVector2Array([at + Vector2(3, -4), at + Vector2(3, -2), at + Vector2(0, -2)]), CACTUS, 1.5)

	# State names: bolder for the states on the route.
	for state in MapGeo.STATES:
		if MapGeo.STATE_LABELS.has(state.name):
			var route: bool = state.get("route", false)
			_label(font, MapGeo.STATE_LABELS[state.name], state.name, 11 if route else 10,
					Color(INK, 0.42 if route else 0.25))
	for place in MapGeo.PLACES:
		_label(font, place[1], place[0], 9, Color(RELIEF.darkened(0.25), 0.85))

	# Other cities, for bearings, unless they'd crowd a stop on the route.
	for city in MapGeo.CITIES:
		var at := _place(city[1][0], city[1][1])
		var crowded := false
		for stop in Route.STOPS:
			if _place(stop.lat, stop.lon).distance_to(at) < 30.0:
				crowded = true
		if crowded:
			continue
		draw_circle(at, 2.5, Color(INK, 0.45))
		_label(font, [city[1][0], city[1][1]], city[0], 9, Color(INK, 0.5), Vector2(0, -5))


## Centred text at [lat, lon] (plus `nudge` pixels). "\n" starts a new line.
func _label(font: Font, where: Array, text: String, font_size: int, color: Color, nudge := Vector2.ZERO) -> void:
	var at := _place(where[0], where[1]) + nudge
	var lines := text.split("\n")
	for i in lines.size():
		var y := at.y + font_size * 0.4 + (i - (lines.size() - 1) / 2.0) * (font_size + 1)
		draw_string(font, Vector2(at.x - 60, y), lines[i], HORIZONTAL_ALIGNMENT_CENTER, 120, font_size, color)


func _to_map(points: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in points:
		out.append(_place(p[1], p[0]))
	return out


func _closed(points: PackedVector2Array) -> PackedVector2Array:
	var out := points.duplicate()
	out.append(points[0])
	return out


## The paper's inside, with its corners cut so nothing pokes past them.
func _paper_clip() -> PackedVector2Array:
	return _inset(PackedVector2Array([Vector2(0, 0), Vector2(size.x, 0), Vector2(size.x, size.y),
			Vector2(0, size.y)]), 3.0)


func _inset(rect_points: PackedVector2Array, by: float) -> PackedVector2Array:
	var r := Rect2(rect_points[0], Vector2.ZERO)
	for p in rect_points:
		r = r.expand(p)
	r = r.grow(-by)
	var cut := 6.0
	return PackedVector2Array([r.position + Vector2(cut, 0), Vector2(r.end.x - cut, r.position.y),
			Vector2(r.end.x, r.position.y + cut), Vector2(r.end.x, r.end.y - cut), Vector2(r.end.x - cut, r.end.y),
			Vector2(r.position.x + cut, r.end.y), Vector2(r.position.x, r.end.y - cut),
			Vector2(r.position.x, r.position.y + cut)])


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
