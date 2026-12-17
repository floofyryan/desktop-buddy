class_name UsMap
extends RefCounted
## The little maps of the whole country (the garage's wall map, the trip
## cards, the year's travel map): the lower 48 states in a [west, east,
## north, south] view of a rectangle, with Alaska and the Yukon in an inset
## box in the bottom-left corner, as on a classroom map, for the Alaska
## Highway.

## What the inset shows: [west, east, north, south].
const INSET_VIEW := [-153.0, -115.5, 66.6, 53.6]
## How much of the map the inset takes, from its bottom-left corner.
const INSET_SIZE := Vector2(0.26, 0.3)
## Points this far north go in the inset (every other trip stays south of 50°).
const NORTH := 52.0
## The states and provinces drawn in the inset.
const INSET_STATES := ["ALASKA", "Yukon", "British Columbia", "Alberta", "Northwest Territories"]

static var _cache := {}


## The inset's rectangle in a map drawn in `rect`.
static func inset(rect: Rect2) -> Rect2:
	var size := (rect.size * INSET_SIZE).floor()
	return Rect2(rect.position + Vector2(2, rect.size.y - size.y - 2), size)


## Where a place is on the map in `rect` showing `view`: in the inset if
## it's far enough north.
static func at(rect: Rect2, view: Array, lon: float, lat: float) -> Vector2:
	if lat > NORTH:
		return _at(inset(rect), INSET_VIEW, lon, lat)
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
			if not state.us or state.name == "ALASKA":
				continue
			for part in state.parts:
				var points := PackedVector2Array()
				for i in range(0, part.size(), 2):
					points.append(_at(rect, view, part[i], part[i + 1]))
				out.append_array(MapShapes.fillable(points, 0.8))
		_cache[key] = out
	return _cache[key]


## Alaska and its Canadian neighbours, cut to the inset, ready to fill.
static func inset_outlines(rect: Rect2) -> Array:
	var key := "inset %s" % [rect]
	if not _cache.has(key):
		var box := inset(rect)
		var frame := PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end,
				Vector2(box.position.x, box.end.y)])
		var out := []
		for state in MapShapes.STATES:
			if not state.name in INSET_STATES:
				continue
			for part in state.parts:
				var points := PackedVector2Array()
				for i in range(0, part.size(), 2):
					points.append(_at(box, INSET_VIEW, part[i], part[i + 1]))
				for cut in Geometry2D.intersect_polygons(points, frame):
					out.append_array(MapShapes.fillable(cut, 0.8))
		_cache[key] = out
	return _cache[key]


## Draws the inset on `canvas`: sea, land, a frame, and its name.
static func draw_inset(canvas: CanvasItem, rect: Rect2, sea: Color, land: Color, edge: Color, frame: Color,
		width := 1.0) -> void:
	var box := inset(rect)
	canvas.draw_rect(box, sea)
	for outline in inset_outlines(rect):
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
