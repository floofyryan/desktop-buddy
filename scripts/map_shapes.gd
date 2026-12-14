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
