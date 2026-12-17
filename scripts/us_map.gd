class_name UsMap
extends RefCounted
## The little maps of the whole country (the garage's wall map, the trip
## cards, the year's travel map): the lower 48 states in a [west, east,
## north, south] view of a rectangle, with Alaska, the Yukon and the
## Canadian Rockies (for the Alaska Highway and the Icefields Parkway) and
## Hawaii (for the Road to Hana) in inset boxes along the bottom-left
## corner, as on a classroom map.

## The insets, left to right along the bottom: what each shows ([west,
## east, north, south]), how much of the map it takes, and the states and
## provinces drawn in it. A place goes in the first inset whose view
## takes it in (every other trip stays south of 50° and east of 125° W).
const INSETS := [
	{name = "alaska", view = [-153.0, -113.5, 66.6, 50.4], size = Vector2(0.26, 0.3),
		states = ["ALASKA", "Yukon", "British Columbia", "Alberta", "Northwest Territories"]},
	{name = "hawaii", view = [-160.6, -154.6, 22.6, 18.7], size = Vector2(0.15, 0.16), states = ["HAWAII"]},
]
## States drawn only in an inset, never on the lower 48.
const AWAY := ["ALASKA", "HAWAII"]

static var _cache := {}


## The rectangles of the insets in a map drawn in `rect`, left to right.
static func insets(rect: Rect2) -> Array:
	var boxes := []
	var x := rect.position.x + 2.0
	for inset in INSETS:
		var size: Vector2 = (rect.size * inset.size).floor()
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
		for state in MapShapes.STATES:
			if not state.name in INSETS[index].states:
				continue
			for part in state.parts:
				var points := PackedVector2Array()
				for i in range(0, part.size(), 2):
					points.append(_at(box, INSETS[index].view, part[i], part[i + 1]))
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
		for outline in inset_outlines(rect, index):
			if Geometry2D.triangulate_polygon(outline).size() > 0:
				canvas.draw_colored_polygon(outline, land)
			canvas.draw_polyline(outline, edge, 1.0)
		canvas.draw_rect(box, frame, false, width)


## A line of [lon, lat] points (as Route.road_line gives) on the map.
static func project(rect: Rect2, view: Array, points: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in points:
		out.append(at(rect, view, p.x, p.y))
	return out
