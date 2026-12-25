class_name UsMap
extends RefCounted
## The little maps of the whole country (the garage's wall map, the trip
## cards, the year's travel map): the lower 48 states in a [west, east,
## north, south] view of a rectangle, with Alaska, the Yukon and the
## Canadian Rockies (for the Alaska Highway and the Icefields Parkway) and
## Hawaii (for the Road to Hana) in inset boxes along the bottom-left
## corner, as on a classroom map, and southern Germany (for the Romantic
## Road) in one out in the Atlantic, in the bottom-right corner.

## The insets, left to right along the bottom: what each shows ([west,
## east, north, south]), how much of the map it takes, and the states and
## provinces drawn in it. A place goes in the first inset whose view
## takes it in (every other trip stays south of 50° and east of 125° W).
## `right` puts an inset in the bottom-right corner instead, and `land` fills
## all the land in its view, not only its states.
const INSETS := [
	{name = "alaska", view = [-153.0, -113.5, 66.6, 50.4], size = Vector2(0.26, 0.3),
		states = ["ALASKA", "Yukon", "British Columbia", "Alberta", "Northwest Territories"]},
	{name = "hawaii", view = [-160.6, -154.6, 22.6, 18.7], size = Vector2(0.15, 0.16), states = ["HAWAII"]},
	{name = "germany", view = [7.4, 13.8, 50.7, 46.8], size = Vector2(0.15, 0.24), right = true, land = true,
		states = ["Bavaria", "Baden-Württemberg", "Hesse", "Thuringia", "Saxony", "Rhineland-Palatinate", "Saarland",
			"Tyrol", "Vorarlberg", "Salzburg", "Upper Austria"]},
]
## States drawn only in an inset, never on the lower 48.
const AWAY := ["ALASKA", "HAWAII"]

static var _cache := {}
static var _batches := {}  # key -> {points, indices, edges}: see draw_land()


## The rectangles of the insets in a map drawn in `rect`, left to right.
static func insets(rect: Rect2) -> Array:
	var boxes := []
	var x := rect.position.x + 2.0
	for inset in INSETS:
		var size: Vector2 = (rect.size * inset.size).floor()
		if inset.get("right", false):
			boxes.append(Rect2(Vector2(rect.end.x - size.x - 2.0, rect.end.y - size.y - 2.0), size))
			continue
		boxes.append(Rect2(Vector2(x, rect.end.y - size.y - 2.0), size))
		x += size.x + 3.0
	return boxes


## The Alaska inset's rectangle (the first) in a map drawn in `rect`.
static func inset(rect: Rect2) -> Rect2:
	return insets(rect)[0]


## Which inset a place is in (-1 for the lower 48).
static func inset_of(lon: float, lat: float) -> int:
	for i in INSETS.size():
		var view: Array = INSETS[i].view
		if lon >= view[0] - 1.0 and lon <= view[1] + 1.0 and lat <= view[2] + 1.0 and lat >= view[3] - 1.0:
			return i
	return -1


## Where a place is on the map in `rect` showing `view`: in an inset if it's
## far enough north, or out in the Pacific.
static func at(rect: Rect2, view: Array, lon: float, lat: float) -> Vector2:
	var i := inset_of(lon, lat)
	if i >= 0:
		return _at(insets(rect)[i], INSETS[i].view, lon, lat)
	return _at(rect, view, lon, lat)


static func _at(rect: Rect2, view: Array, lon: float, lat: float) -> Vector2:
	return rect.position + Vector2((lon - view[0]) / (view[1] - view[0]) * rect.size.x,
			(view[2] - lat) / (view[2] - view[3]) * rect.size.y)


## The lower 48 states' outlines, ready to fill.
static func outlines(rect: Rect2, view: Array) -> Array:
	var key := "48 %s %s" % [rect, view]
	if not _cache.has(key):
		var out := []
		for state in MapShapes.STATES:
			if not state.us or state.name in AWAY:
				continue
			for part in state.parts:
				var points := PackedVector2Array()
				for i in range(0, part.size(), 2):
					points.append(_at(rect, view, part[i], part[i + 1]))
				out.append_array(MapShapes.fillable(points, 0.8))
		_cache[key] = out
	return _cache[key]


## The states and provinces in inset `index`, cut to its box, ready to fill.
static func inset_outlines(rect: Rect2, index := 0) -> Array:
	var key := "inset %d %s" % [index, rect]
	if not _cache.has(key):
		var box: Rect2 = insets(rect)[index]
		var frame := PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end,
				Vector2(box.position.x, box.end.y)])
		var out := []
		var rings := []
		var view: Array = INSETS[index].view
		if INSETS[index].get("land", false):
			# Only the land near this inset's view (the rest of LAND is America).
			rings.append_array(MapShapes.LAND.filter(func(ring: PackedFloat32Array) -> bool:
				for i in range(0, ring.size(), 2):
					if ring[i] > view[0] - 5.0 and ring[i] < view[1] + 5.0 and ring[i + 1] < view[2] + 5.0 \
							and ring[i + 1] > view[3] - 5.0:
						return true
				return false))
		for state in MapShapes.STATES:
			if state.name in INSETS[index].states:
				rings.append_array(state.parts)
		for part in rings:
			var points := PackedVector2Array()
			for i in range(0, part.size(), 2):
				points.append(_at(box, view, part[i], part[i + 1]))
			for cut in Geometry2D.intersect_polygons(points, frame):
				out.append_array(MapShapes.fillable(cut, 0.8))
		_cache[key] = out
	return _cache[key]


## Draws the insets on `canvas`: sea, land and a frame.
static func draw_inset(canvas: CanvasItem, rect: Rect2, sea: Color, land: Color, edge: Color, frame: Color,
		width := 1.0) -> void:
	var boxes := insets(rect)
	for index in INSETS.size():
		var box: Rect2 = boxes[index]
		canvas.draw_rect(box, sea)
		_draw_batch(canvas, _batch("inset %d %s" % [index, rect], inset_outlines(rect, index)), land, edge)
		canvas.draw_rect(box, frame, false, width)


## Draws the lower 48's states (as outlines() gives them) on `canvas`, in
## `land` with `edge` round each. Their triangles are worked out once, and
## the land and the edges each go in one draw call, so a big map is quick
## to draw again.
static func draw_land(canvas: CanvasItem, rect: Rect2, view: Array, land: Color, edge: Color) -> void:
	_draw_batch(canvas, _batch("48 %s %s" % [rect, view], outlines(rect, view)), land, edge)


static func _batch(key: String, shapes: Array) -> Dictionary:
	if not _batches.has(key):
		var points := PackedVector2Array()
		var indices := PackedInt32Array()
		var edges := PackedVector2Array()
		for outline in shapes:
			var triangles := Geometry2D.triangulate_polygon(outline)
			for i in triangles:
				indices.append(points.size() + i)
			points.append_array(outline)
			for i in range(1, outline.size()):
				edges.append(outline[i - 1])
				edges.append(outline[i])
		_batches[key] = {points = points, indices = indices, edges = edges}
	return _batches[key]


static func _draw_batch(canvas: CanvasItem, batch: Dictionary, land: Color, edge: Color) -> void:
	if not batch.indices.is_empty():
		var colors := PackedColorArray()
		colors.append(land)
		RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), batch.indices, batch.points, colors)
	if not batch.edges.is_empty():
		canvas.draw_multiline(batch.edges, edge, 1.0)


## The dots of a dotted road along `line`, `step` apart.
static func dots_along(line: PackedVector2Array, step: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var gap := 0.0
	for i in range(1, line.size()):
		var a := line[i - 1]
		var b := line[i]
		var length := a.distance_to(b)
		var t := gap
		while t < length:
			out.append(a.lerp(b, t / length))
			t += step
		gap = t - length
	return out


## dots_along(), worked out once for each `key` (a road that doesn't change).
static func dots(key: String, line: PackedVector2Array, step: float) -> PackedVector2Array:
	if not _batches.has(key):
		_batches[key] = dots_along(line, step)
	return _batches[key]


## Draws dots (as dots() gives them) `size` across, all in one call: each
## a little octagon, which is round at this size.
static func draw_dots(canvas: CanvasItem, points: PackedVector2Array, color: Color, size: float) -> void:
	if points.is_empty():
		return
	var corners := PackedVector2Array()
	for k in 8:
		corners.append(Vector2.from_angle(TAU * (k + 0.5) / 8.0) * size / 2.0)
	var shape := PackedVector2Array()
	var indices := PackedInt32Array()
	shape.resize(points.size() * 8)
	indices.resize(points.size() * 18)
	for i in points.size():
		var first := i * 8
		for k in 8:
			shape[first + k] = points[i] + corners[k]
		for k in 6:
			indices[i * 18 + k * 3] = first
			indices[i * 18 + k * 3 + 1] = first + k + 1
			indices[i * 18 + k * 3 + 2] = first + k + 2
	var colors := PackedColorArray()
	colors.append(color)
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), indices, shape, colors)


## A line of [lon, lat] points (as Route.road_line gives) on the map.
static func project(rect: Rect2, view: Array, points: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in points:
		out.append(at(rect, view, p.x, p.y))
	return out
