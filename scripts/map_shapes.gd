class_name MapShapes
## The trip map's state outlines, coast, lakes and rivers, from Natural
## Earth's public-domain map data, read from data/map_shapes.json (made by
## tools/make_map_geo.py: don't edit it by hand). Lines and outlines are
## PackedFloat32Arrays of longitude, latitude, longitude, latitude, ... In the
## file each is base64 of 32-bit floats, which loads far faster than the same
## numbers written out in a script. Loaded the first time the map is drawn.

const DATA := "res://data/map_shapes.json"

static var _data: Dictionary = _load()

## The area these shapes cover, [west, south, east, north]: sea, apart from the land.
static var BOX: Array = _data.box
## name, tint (0-3, so neighbours differ), whether Route 66 passes through,
## whether it's in the US, and its outlines.
static var STATES: Array = _data.states
## Land, including what's beyond the US.
static var LAND: Array = _data.land
## The sea's edge.
static var COASTS: Array = _data.coasts
## Lakes: name and outline.
static var LAKES: Array = _data.lakes
## Rivers: name, how thick to draw it, and its course.
static var RIVERS: Array = _data.rivers
## Interstates: number and course.
static var HIGHWAYS: Array = _data.highways
## National parks and monuments: short name and outline.
static var PARKS: Array = _data.parks
## Towns and cities, biggest first: name, [lat, lon], population.
static var TOWNS: Array = _data.towns
## Named mountains: name, [lat, lon], height in feet.
static var SUMMITS: Array = _data.summits


## Small towns along the trips' roads (data/route_towns.json, made by
## tools/road_routes/fetch_towns.py from Overture Maps): name, lat, lon,
## population (0 if unknown), prominence, and where the trips pass them
## ([[trip id, mile], ...]), most prominent first. Loaded the first time the
## map is zoomed in far enough to name them, or they're counted.
const ROUTE_TOWNS_DATA := "res://data/route_towns.json"
static var _route_towns: Array = []


## How far off a state's outline, in degrees, a place still counts as in it.
const NEAR_STATE := 0.15
static var _state_shapes := []  # [name, bounds, [PackedVector2Array, ...]]


## An outline thinned to points at least `gap` apart, as polygons that
## draw_colored_polygon can fill. Thinning a jagged outline (West Virginia's
## panhandles, Alabama round Mobile Bay) can make it cross itself, which
## leaves it unfilled; then it's thinned less, or untangled into simple parts.
static func fillable(points: PackedVector2Array, gap: float) -> Array:
	for step in [gap, gap * 0.4, 0.0]:
		var thin := PackedVector2Array()
		for p in points:
			if thin.is_empty() or thin[-1].distance_to(p) > step:
				thin.append(p)
		if thin.size() >= 3 and not Geometry2D.triangulate_polygon(thin).is_empty():
			return [thin]
	# Untangled into simple pieces; holes come back wound the other way
	# from the biggest piece, and are left out.
	var pieces := Geometry2D.merge_polygons(points, PackedVector2Array())
	if pieces.is_empty():
		return []
	var biggest: PackedVector2Array = pieces[0]
	for piece in pieces:
		if _area(piece) > _area(biggest):
			biggest = piece
	var outer := Geometry2D.is_polygon_clockwise(biggest)
	var parts := []
	for piece in pieces:
		if piece.size() >= 3 and Geometry2D.is_polygon_clockwise(piece) == outer \
				and not Geometry2D.triangulate_polygon(piece).is_empty():
			parts.append(piece)
	return parts


static func _area(points: PackedVector2Array) -> float:
	var twice := 0.0
	for i in points.size():
		twice += points[i].cross(points[(i + 1) % points.size()])
	return absf(twice) / 2.0


## The name of the state (as in STATES) at a latitude and longitude, or "".
static func state_at(lat: float, lon: float) -> String:
	if _state_shapes.is_empty():
		for state in STATES:
			var rings := []
			var bounds := Rect2()
			for part in state.parts:
				var ring := PackedVector2Array()
				ring.resize(part.size() / 2)
				for i in ring.size():
					ring[i] = Vector2(part[i * 2], part[i * 2 + 1])
				rings.append(ring)
				var box := Rect2(ring[0], Vector2.ZERO)
				for p in ring:
					box = box.expand(p)
				bounds = box if bounds.size == Vector2.ZERO else bounds.merge(box)
			_state_shapes.append([state.name, bounds, rings])
	var at := Vector2(lon, lat)
	for shape in _state_shapes:
		if shape[1].grow(0.01).has_point(at):
			for ring in shape[2]:
				if Geometry2D.is_point_in_polygon(at, ring):
					return shape[0]
	# On the coast the map's outline is rough, and a town can fall just in the
	# sea: take the nearest state, if it's close.
	var nearest := ""
	var best := NEAR_STATE
	for shape in _state_shapes:
		if not shape[1].grow(NEAR_STATE).has_point(at):
			continue
		for ring in shape[2]:
			for i in ring.size():
				var p := Geometry2D.get_closest_point_to_segment(at, ring[i], ring[(i + 1) % ring.size()])
				if p.distance_to(at) < best:
					best = p.distance_to(at)
					nearest = shape[0]
	return nearest


static func route_towns() -> Array:
	if _route_towns.is_empty():
		var file := FileAccess.open(ROUTE_TOWNS_DATA, FileAccess.READ)
		if file:
			var parsed = JSON.parse_string(file.get_as_text())
			if parsed is Array:
				_route_towns = parsed
	return _route_towns


static func _load() -> Dictionary:
	var json: JSON = load(DATA)
	var data: Dictionary = json.data
	var points := func(text: String) -> PackedFloat32Array:
		return Marshalls.base64_to_raw(text).to_float32_array()
	for state in data.states:
		state.tint = int(state.tint)
		state.parts = state.parts.map(points)
	data.land = data.land.map(points)
	data.coasts = data.coasts.map(points)
	for key in ["lakes", "rivers", "highways", "parks"]:
		for shape in data[key]:
			shape.points = points.call(shape.points)
	for list in [data.towns, data.summits]:
		for entry in list:
			entry[2] = int(entry[2])
	return data
