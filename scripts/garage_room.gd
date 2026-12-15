class_name GarageRoom
extends Control
## The Garage itself, the first thing you see when it opens: a workshop with
## a map of every trip on the back wall to plan the next one, your vehicles
## parked in their bays (the ones still to unlock under a tarp), the
## souvenirs you've picked up on the shelves and the bench, and things to
## click for everything else: the mirror for your buddy's look, the coat
## hooks for outfits, the trophy board, the calendar for stats, the photos,
## the paint cans and the toolbox for settings.
##
## It's drawn at one fixed size (DESIGN) and scaled to fit, so everything
## stays where it is whatever the window's size.

## Asks the Garage to show a page: "trip", "plan", "buddy", "outfits",
## "vehicles", "paint", "collection", "photos", "awards", "stats", "settings".
signal go(place: String)
signal trip_picked(trip: Dictionary)
signal souvenir_picked(souvenir: Dictionary)

const DESIGN := Vector2(960, 680)
const FLOOR_Y := 392.0
## The back wall.
const CALENDAR := Rect2(18, 14, 84, 92)
const TROPHIES := Rect2(110, 14, 138, 92)
const MIRROR := Rect2(714, 12, 66, 98)
const HOOKS := Rect2(788, 14, 52, 92)
const PHOTOS := Rect2(848, 14, 100, 92)
const FRAME := Rect2(256, 8, 448, 300)
const MAP := Rect2(268, 44, 424, 236)
## The workbench under the map, and what's on it.
const BENCH := Rect2(256, 350, 448, 12)
const TOOLBOX := Rect2(266, 318, 64, 32)
const CLIPBOARD := Rect2(338, 312, 34, 38)
const PAINT := Rect2(636, 322, 60, 28)
## Shelves either side of the map: the top of each plank.
const SHELF_YS := [160.0, 210.0, 260.0, 310.0, 360.0]
const SHELF_SIDES := [Vector2(14, 250), Vector2(710, 946)]
const PER_SHELF := 7
const SOUVENIR_SIZE := 32.0
## The parking bays: three rows of seven.
const BAY_COLUMNS := 7
const BAY_ROWS := [396.0, 492.0, 588.0]
const BAY_HEIGHT := 92.0
const VIEW := [-125.0, -66.5, 49.6, 24.0]  ## the map's [west, east, north, south]

const WALL := Color("5a3f2e")
const WALL_LINE := Color("4a3324")
const WOOD := Color("8a5a34")
const WOOD_DARK := Color("5e3b22")
const FLOOR := Color("6b7075")
const FLOOR_FRONT := Color("80868b")
const STRIPE := Color("e0b23a")
const LAND := Color("efe2c4")
const LAND_EDGE := Color("c9b48f")
const SEA := Color("9fc9d4")
const ROAD := Color("d8343b")
const DONE := Color("8a5a3a")
const TO_DRIVE := Color("6b5a4c")
const TARP := Color("4d6a7d")
const LABEL := Color("f3e6c8")

static var _outlines: Array = []
static var _trip_lines := {}  # trip id -> the whole road, in room coordinates

var _hover := {}  # what the mouse is over (see _hit)
var _photo_textures := {}  # file -> texture, the newest few photos
var _reflection: Control
var _vehicle_frames := {}  # vehicle id -> _layers


func _ready() -> void:
	custom_minimum_size = Vector2(480, 340)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	for changed in [GameState.feet_changed, GameState.loadout_changed, GameState.settings_changed,
			GameState.look_changed]:
		changed.connect(_redraw)
	GameState.achievement_unlocked.connect(func(_a): _redraw())
	GameState.photo_taken.connect(func(_p): _redraw())
	resized.connect(_place_reflection)
	mouse_exited.connect(func():
		_hover = {}
		queue_redraw())


func _redraw() -> void:
	if is_visible_in_tree():
		queue_redraw()


## A control shown in the mirror (the Garage's buddy preview).
func set_reflection(control: Control) -> void:
	_reflection = control
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(control)
	_place_reflection()


func _place_reflection() -> void:
	if _reflection == null:
		return
	var inner := MIRROR.grow(-8)
	_reflection.position = _offset() + inner.position * _zoom()
	_reflection.size = inner.size * _zoom()


# --- Where things are ---------------------------------------------------------

func _zoom() -> float:
	return minf(size.x / DESIGN.x, size.y / DESIGN.y)


func _offset() -> Vector2:
	return ((size - DESIGN * _zoom()) / 2.0).floor()


## A point in the control to the room's own coordinates.
func to_room(at: Vector2) -> Vector2:
	return (at - _offset()) / maxf(_zoom(), 0.001)


static func map_at(lon: float, lat: float) -> Vector2:
	return MAP.position + Vector2((lon - VIEW[0]) / (VIEW[1] - VIEW[0]) * MAP.size.x,
			(VIEW[2] - lat) / (VIEW[2] - VIEW[3]) * MAP.size.y)


static func outlines() -> Array:
	if _outlines.is_empty():
		for state in MapShapes.STATES:
			if not state.us:
				continue
			for part in state.parts:
				var points := PackedVector2Array()
				for i in range(0, part.size(), 2):
					points.append(map_at(part[i], part[i + 1]))
				_outlines.append_array(MapShapes.fillable(points, 0.8))
	return _outlines


static func _project(points: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in points:
		out.append(map_at(p.x, p.y))
	return out


static func trip_line(trip: Dictionary) -> PackedVector2Array:
	if not _trip_lines.has(trip.id):
		_trip_lines[trip.id] = _project(Route.road_line(trip, Route.trip_feet(trip)))
	return _trip_lines[trip.id]


## Every spot a souvenir can sit: along the shelves, then on the bench.
static func souvenir_spots() -> Array:
	var spots := []
	for side in SHELF_SIDES:
		var step: float = (side.y - side.x) / PER_SHELF
		for y in SHELF_YS:
			for i in PER_SHELF:
				spots.append(Rect2(side.x + step * i + (step - SOUVENIR_SIZE) / 2.0, y - SOUVENIR_SIZE,
						SOUVENIR_SIZE, SOUVENIR_SIZE))
	var bench_from := CLIPBOARD.end.x + 8
	var bench_to := PAINT.position.x - 4
	var x := bench_from
	while x + SOUVENIR_SIZE <= bench_to:
		spots.append(Rect2(x, BENCH.position.y - SOUVENIR_SIZE, SOUVENIR_SIZE, SOUVENIR_SIZE))
		x += SOUVENIR_SIZE + 4
	return spots


## The souvenirs and where each sits: [[souvenir, Rect2], ...]. They're
## scattered (the same way every time) rather than in the order of the list.
static func souvenir_places() -> Array:
	var spots := souvenir_spots()
	var order := range(spots.size())
	var dice := RandomNumberGenerator.new()
	dice.seed = 66
	for i in range(order.size() - 1, 0, -1):
		var j := dice.randi_range(0, i)
		var keep = order[i]
		order[i] = order[j]
		order[j] = keep
	var places := []
	var list := Souvenirs.reachable()
	for i in mini(list.size(), spots.size()):
		places.append([list[i], spots[order[i]]])
	return places


## The vehicles that park in the bays (everything but your own two feet).
static func parked() -> Array:
	return Catalog.VEHICLES.filter(func(item): return item.id != "feet")


static func bay(index: int) -> Rect2:
	var width := DESIGN.x / BAY_COLUMNS
	return Rect2(width * (index % BAY_COLUMNS), BAY_ROWS[mini(index / BAY_COLUMNS, BAY_ROWS.size() - 1)],
			width, BAY_HEIGHT)


## The hotspots: [kind, rect, place, tip].
static func hotspots() -> Array:
	return [
		["calendar", CALENDAR, "stats", "Calendar: your typing stats, daily goal, journal and year in review"],
		["trophies", TROPHIES, "awards", "Trophy board: the awards you've earned and the ones to go for"],
		["mirror", MIRROR, "buddy", "Mirror: change how your buddy looks"],
		["hooks", HOOKS, "outfits", "Coat hooks: hats, outfits and extras to wear"],
		["photos", PHOTOS, "photos", "Photos you've taken on the road"],
		["toolbox", TOOLBOX, "settings", "Toolbox: settings (sound, text size, colours, your save)"],
		["clipboard", CLIPBOARD, "plan", "Trip planner: pick your next trip, where to start and end, or drive it backwards"],
		["paint", PAINT, "paint", "Paint cans: paint colours, decals and engine upgrades"],
	]


# --- Mouse --------------------------------------------------------------------

## What's at `at` (room coordinates): {kind, ...} or {}.
func hit(at: Vector2) -> Dictionary:
	for spot in hotspots():
		if spot[1].has_point(at):
			return {kind = spot[0], place = spot[2], tip = spot[3]}
	if MAP.grow(4).has_point(at):
		var best := {}
		var nearest := 7.0
		for trip in Route.TRIPS:
			var line := trip_line(trip)
			for i in range(1, line.size()):
				var away := at.distance_to(Geometry2D.get_closest_point_to_segment(at, line[i - 1], line[i]))
				if away < nearest:
					nearest = away
					best = trip
		if not best.is_empty():
			return {kind = "trip", trip = best}
		return {kind = "map"}
	var found := GameState.souvenirs_found()
	for place in souvenir_places():
		if place[1].grow(1).has_point(at):
			return {kind = "souvenir", souvenir = place[0], found = found.has(place[0].id)}
	var vehicles := parked()
	for i in vehicles.size():
		if bay(i).grow(-2).has_point(at):
			return {kind = "vehicle", item = vehicles[i]}
	return {}


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var now := hit(to_room(event.position))
		if not _same(now, _hover):
			_hover = now
			mouse_default_cursor_shape = Control.CURSOR_ARROW if _clickable(now).is_empty() \
					else Control.CURSOR_POINTING_HAND
			queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		click(to_room(event.position))
		accept_event()


static func _same(a: Dictionary, b: Dictionary) -> bool:
	if a.get("kind") != b.get("kind"):
		return false
	match a.get("kind"):
		"trip":
			return a.trip.id == b.trip.id
		"souvenir":
			return a.souvenir.id == b.souvenir.id
		"vehicle":
			return a.item.id == b.item.id
	return a.get("place") == b.get("place")


## What clicking `thing` does, or "" if nothing.
func _clickable(thing: Dictionary) -> String:
	match thing.get("kind", ""):
		"":
			return ""
		"souvenir":
			return "open" if thing.found else ""
		"vehicle":
			return "ride" if GameState.owns(thing.item.id) and GameState.loadout.vehicle != thing.item.id else ""
	return "go"


func click(at: Vector2) -> void:
	var thing := hit(at)
	match thing.get("kind", ""):
		"trip":
			if thing.trip.id == GameState.trip_id:
				go.emit("trip")
			else:
				trip_picked.emit(thing.trip)
		"map":
			go.emit("trip")
		"souvenir":
			if thing.found:
				souvenir_picked.emit(thing.souvenir)
		"vehicle":
			if GameState.owns(thing.item.id):
				if GameState.loadout.vehicle != thing.item.id:
					GameState.equip("vehicle", thing.item.id)
					Sfx.play("honk")
			else:
				Sfx.play("nope")
		"":
			pass
		_:
			go.emit(thing.place)
	queue_redraw()


func _get_tooltip(at_position: Vector2) -> String:
	return tip(hit(to_room(at_position)))


func tip(thing: Dictionary) -> String:
	match thing.get("kind", ""):
		"":
			return ""
		"trip":
			var trip: Dictionary = thing.trip
			var text := "%s: %s to %s, %s miles" % [trip.name, trip.from, trip.to,
					Fmt.with_commas(Route.trip_feet(trip) / Route.FEET_PER_MILE)]
			var times: int = GameState.trips_done.get(trip.id, 0)
			if times > 0:
				text += "\nDriven %s" % ("once" if times == 1 else "%d times" % times)
			if trip.id == GameState.trip_id:
				return text + "\nYou're on it now. Click for the trip map."
			if trip.id == GameState.upcoming_trip().id:
				return text + "\nYour next trip."
			return text + "\nClick to make it your next trip."
		"map":
			return "Every trip: driven roads solid, the rest dotted, your next trip in gold.\n" \
					+ "Click a road to drive it next, or here for the trip map."
		"souvenir":
			var souvenir: Dictionary = thing.souvenir
			if thing.found:
				return "%s, from %s\nClick for a closer look." % [souvenir.name, souvenir.place]
			var trips := Souvenirs.trips_passing(souvenir.id).map(func(t): return t.name)
			return "A souvenir still to find, on %s" % ", ".join(trips)
		"vehicle":
			var item: Dictionary = thing.item
			var text := "%s · %s ft per key" % [item.name, Fmt.number(item.feet)]
			if not GameState.owns(item.id):
				return "%s\nUnder a tarp for now. %s" % [text, GameState.unlock_hint(item.id)]
			if GameState.loadout.vehicle == item.id:
				return text + "\nYou're riding it."
			return text + "\nClick to ride it."
	return thing.tip


# --- Drawing ------------------------------------------------------------------

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), WALL_LINE)
	draw_set_transform(_offset(), 0.0, Vector2.ONE * _zoom())
	_draw_wall()
	_draw_floor()
	_draw_map()
	_draw_shelves()
	_draw_bench()
	_draw_hotspots()
	_draw_souvenirs()
	_draw_bays()
	draw_set_transform(Vector2.ZERO)


func _font() -> Font:
	return UiTheme.FONT_BOLD


func _text(at: Vector2, text: String, font_size: int, color: Color, width := -1.0,
		align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var font := _font()
	if width < 0.0:
		width = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		at.x -= width / 2.0 if align == HORIZONTAL_ALIGNMENT_CENTER else 0.0
	draw_string_outline(font, at, text, align, width, font_size, 4, Color(UiTheme.OUTLINE, 0.8))
	draw_string(font, at, text, align, width, font_size, color)


func _draw_wall() -> void:
	draw_rect(Rect2(0, 0, DESIGN.x, FLOOR_Y), WALL)
	var x := 0.0
	var i := 0
	while x < DESIGN.x:
		draw_line(Vector2(x, 0), Vector2(x, FLOOR_Y), WALL_LINE, 2.0)
		draw_rect(Rect2(x + 2, 0, 3, FLOOR_Y), Color(1, 1, 1, 0.03))
		for y in [30.0 + (i % 3) * 40.0, 210.0 + (i % 2) * 60.0]:
			draw_circle(Vector2(x + 6, y), 1.2, WALL_LINE)
		x += 40.0
		i += 1
	draw_rect(Rect2(0, FLOOR_Y - 8, DESIGN.x, 8), Color("3b2a20"))


func _draw_floor() -> void:
	var rows := 12
	for r in rows:
		var t := float(r) / rows
		draw_rect(Rect2(0, FLOOR_Y + (DESIGN.y - FLOOR_Y) * t, DESIGN.x, (DESIGN.y - FLOOR_Y) / rows + 1),
				FLOOR.lerp(FLOOR_FRONT, t))
	# Oil stains and cracks, always in the same places.
	for spot in [Vector2(120, 470), Vector2(560, 620), Vector2(800, 520), Vector2(330, 560)]:
		draw_circle(spot, 9.0, Color(0, 0, 0, 0.08))
		draw_circle(spot + Vector2(6, 3), 5.0, Color(0, 0, 0, 0.06))


func _draw_map() -> void:
	var font := _font()
	draw_rect(FRAME.grow(3), WOOD_DARK)
	draw_rect(FRAME, WOOD)
	for y in [FRAME.position.y + 4, FRAME.end.y - 6]:
		draw_line(Vector2(FRAME.position.x + 4, y), Vector2(FRAME.end.x - 4, y), Color(1, 1, 1, 0.12), 1.0)
	_text(Vector2(MAP.position.x + 2, 32), "Where to next?", 18, UiTheme.GOLD, MAP.size.x / 2.0,
			HORIZONTAL_ALIGNMENT_LEFT)
	var upcoming := GameState.upcoming_trip()
	_text(Vector2(MAP.position.x + MAP.size.x / 2.0, 31), "Next: " + upcoming.name, 13, LABEL,
			MAP.size.x / 2.0 - 2, HORIZONTAL_ALIGNMENT_RIGHT)

	draw_rect(MAP, SEA)
	for outline in outlines():
		if Geometry2D.triangulate_polygon(outline).size() > 0:
			draw_colored_polygon(outline, LAND)
		draw_polyline(outline, LAND_EDGE, 1.0)
	var hovered: Dictionary = _hover.get("trip", {}) if _hover.get("kind") == "trip" else {}
	if not hovered.is_empty():
		TripMap.draw_round_line(self, trip_line(hovered), Color(1, 1, 1, 0.85), 7.0)
	# Roads still to drive dotted, driven ones solid, the next trip in gold.
	for trip in Route.TRIPS:
		if trip.id == GameState.trip_id or trip.id == upcoming.id:
			continue
		if GameState.trips_done.get(trip.id, 0) > 0:
			TripMap.draw_round_line(self, trip_line(trip), DONE, 2.0)
		else:
			_draw_dots(trip_line(trip), TO_DRIVE)
	if upcoming.id != GameState.trip_id:
		TripMap.draw_round_line(self, trip_line(upcoming), Color(UiTheme.OUTLINE, 0.6), 4.5)
		TripMap.draw_round_line(self, trip_line(upcoming), UiTheme.GOLD, 2.6)
	var current := GameState.trip()
	_draw_dots(trip_line(current), ROAD)
	var driven := _project(Route.road_line(current, GameState.trip_at))
	if driven.size() >= 2:
		TripMap.draw_round_line(self, driven, Color(UiTheme.OUTLINE, 0.6), 4.5)
		TripMap.draw_round_line(self, driven, ROAD, 2.8)
	# A pin where your buddy is.
	var here: Vector2 = driven[-1]
	draw_line(here, here + Vector2(3, -10), Color("3a3a3a"), 1.5)
	draw_circle(here + Vector2(3, -12), 5.0, UiTheme.OUTLINE)
	draw_circle(here + Vector2(3, -12), 4.0, ROAD)
	draw_circle(here + Vector2(2, -13.5), 1.3, Color(1, 1, 1, 0.8))
	if not hovered.is_empty():
		var line := trip_line(hovered)
		for end in [line[0], line[-1]]:
			draw_circle(end, 4.0, UiTheme.OUTLINE)
			draw_circle(end, 2.6, Color.WHITE)
		_text(Vector2(MAP.get_center().x, MAP.end.y - 8), hovered.name, 15, Color.WHITE)
	draw_rect(MAP, UiTheme.OUTLINE, false, 1.5)
	# The key, on the frame.
	var y := FRAME.end.y - 10
	draw_line(Vector2(272, y - 4), Vector2(290, y - 4), ROAD, 3.0)
	draw_string(font, Vector2(294, y), "This trip", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, LABEL)
	draw_line(Vector2(356, y - 4), Vector2(374, y - 4), UiTheme.GOLD, 3.0)
	draw_string(font, Vector2(378, y), "Next", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, LABEL)
	draw_line(Vector2(416, y - 4), Vector2(434, y - 4), DONE.lightened(0.3), 3.0)
	draw_string(font, Vector2(438, y), "Driven", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, LABEL)
	_draw_dots(PackedVector2Array([Vector2(484, y - 4), Vector2(502, y - 4)]), LABEL)
	draw_string(font, Vector2(506, y), "Still to drive", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, LABEL)


func _draw_dots(line: PackedVector2Array, color: Color) -> void:
	var gap := 0.0
	for i in range(1, line.size()):
		var a := line[i - 1]
		var b := line[i]
		var length := a.distance_to(b)
		var t := gap
		while t < length:
			draw_circle(a.lerp(b, t / length), 1.1, color)
			t += 4.5
		gap = t - length


func _draw_shelves() -> void:
	for side in SHELF_SIDES:
		for y in SHELF_YS:
			draw_rect(Rect2(side.x - 4, y, side.y - side.x + 8, 7), WOOD)
			draw_rect(Rect2(side.x - 4, y + 5, side.y - side.x + 8, 2), WOOD_DARK)
			for bx in [side.x + 10, side.y - 16]:
				draw_colored_polygon(PackedVector2Array([Vector2(bx, y + 7), Vector2(bx + 6, y + 7),
						Vector2(bx + 6, y + 20)]), WOOD_DARK)


func _draw_bench() -> void:
	draw_rect(Rect2(BENCH.position.x, BENCH.end.y, BENCH.size.x, FLOOR_Y - BENCH.end.y), Color(0, 0, 0, 0.15))
	for x in [BENCH.position.x + 10, BENCH.end.x - 22]:
		draw_rect(Rect2(x, BENCH.end.y, 12, FLOOR_Y - BENCH.end.y + 4), WOOD_DARK)
	draw_rect(Rect2(BENCH.position.x + 22, BENCH.end.y + 18, BENCH.size.x - 44, 5), WOOD_DARK)
	draw_rect(BENCH.grow(2), WOOD_DARK)
	draw_rect(BENCH, WOOD)


func _draw_hotspots() -> void:
	_draw_calendar()
	_draw_trophies()
	_draw_mirror()
	_draw_hooks()
	_draw_photos()
	_draw_toolbox()
	_draw_clipboard()
	_draw_paint()
	for spot in hotspots():
		var rect: Rect2 = spot[1]
		if _hover.get("kind") == spot[0]:
			draw_rect(rect.grow(4), UiTheme.GOLD, false, 2.5)
	# Names under the wall's things (the bench's are on the tooltips).
	for each in [[CALENDAR, "Stats"], [TROPHIES, "Awards"], [MIRROR, "Look"], [HOOKS, "Outfits"],
			[PHOTOS, "Photos"]]:
		_text(Vector2(each[0].get_center().x, each[0].end.y + 15), each[1], 12, LABEL)
	_text(Vector2(TOOLBOX.get_center().x, BENCH.end.y + 14), "Settings", 11, LABEL)
	_text(Vector2(CLIPBOARD.get_center().x + 6, BENCH.end.y + 14), "Plan", 11, LABEL)
	_text(Vector2(PAINT.get_center().x, BENCH.end.y + 14), "Paint", 11, LABEL)


func _draw_calendar() -> void:
	var r := CALENDAR
	draw_rect(r.grow(1), UiTheme.OUTLINE)
	draw_rect(r, Color("fbf6ea"))
	draw_rect(Rect2(r.position, Vector2(r.size.x, 22)), ROAD)
	var date := Time.get_date_dict_from_system()
	var months := ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
	var font := _font()
	draw_string(font, r.position + Vector2(0, 17), months[date.month - 1], HORIZONTAL_ALIGNMENT_CENTER,
			r.size.x, 15, Color.WHITE)
	draw_string(font, r.position + Vector2(0, 60), str(date.day), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 34,
			Color("2b2140"))
	# A tick for each day you met your goal this week (the streak).
	var streak := mini(GameState.goal_streak(), 7)
	for d in 7:
		var box := Rect2(r.position.x + 8 + d * 10, r.end.y - 18, 8, 8)
		draw_rect(box, Color("d9cfbd"), false, 1.0)
		if d < streak:
			draw_line(box.position + Vector2(1, 4), box.position + Vector2(3, 7), UiTheme.GREEN.darkened(0.2), 2.0)
			draw_line(box.position + Vector2(3, 7), box.position + Vector2(8, 0), UiTheme.GREEN.darkened(0.2), 2.0)
	draw_circle(Vector2(r.get_center().x, r.position.y - 2), 2.5, Color("9a9a9a"))


func _draw_trophies() -> void:
	var r := TROPHIES
	draw_rect(r.grow(3), WOOD_DARK)
	draw_rect(r, Color("b88a58"))
	for spot in [Vector2(14, 12), Vector2(60, 30), Vector2(100, 10), Vector2(30, 64), Vector2(118, 70)]:
		draw_circle(r.position + spot, 1.5, Color("8f6a40"))
	var earned := GameState.achievements.size()
	var colours := [UiTheme.GOLD, Color("c9d1d9"), Color("d08a4a"), Color("4a8ad0"), UiTheme.GREEN]
	for i in mini(earned, 5):
		var at := r.position + Vector2(18 + i * 25, 30 + (i % 2) * 6)
		var c: Color = colours[i]
		draw_colored_polygon(PackedVector2Array([at + Vector2(-6, 4), at + Vector2(-2, 4), at + Vector2(-5, 22),
				at + Vector2(-8, 19)]), c.darkened(0.3))
		draw_colored_polygon(PackedVector2Array([at + Vector2(2, 4), at + Vector2(6, 4), at + Vector2(8, 19),
				at + Vector2(5, 22)]), c.darkened(0.3))
		draw_circle(at, 10.0, UiTheme.OUTLINE)
		draw_circle(at, 8.5, c)
		draw_circle(at, 4.0, c.lightened(0.35))
	draw_string(_font(), r.position + Vector2(0, r.size.y - 10), "%d of %d" % [earned, Catalog.ACHIEVEMENTS.size()],
			HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 14, Color("2b2140"))


func _draw_mirror() -> void:
	var r := MIRROR
	draw_rect(r, Color("c79a4a"))
	draw_rect(r.grow(-2), Color("8a6a2a"))
	var glass := r.grow(-6)
	draw_rect(glass, Color("a9c6d8"))
	draw_colored_polygon(PackedVector2Array([glass.position + Vector2(6, 0), glass.position + Vector2(18, 0),
			glass.position + Vector2(0, 26), glass.position + Vector2(0, 10)]), Color(1, 1, 1, 0.35))
	draw_colored_polygon(PackedVector2Array([glass.end - Vector2(0, 30), glass.end - Vector2(0, 18),
			glass.end - Vector2(14, 0), glass.end - Vector2(24, 0)]), Color(1, 1, 1, 0.2))


func _draw_hooks() -> void:
	var r := HOOKS
	draw_rect(Rect2(r.position.x - 2, r.position.y + 4, r.size.x + 4, 8), WOOD)
	for x in [10.0, 26.0, 42.0]:
		draw_rect(Rect2(r.position.x + x - 2, r.position.y + 8, 4, 10), Color("a0a0a0"))
	# A jacket on one hook, a cap on another.
	var j := r.position + Vector2(10, 16)
	draw_colored_polygon(PackedVector2Array([j + Vector2(-9, 4), j + Vector2(9, 4), j + Vector2(13, 52),
			j + Vector2(-13, 52)]), Color("3d6b8c"))
	draw_line(j + Vector2(0, 6), j + Vector2(0, 52), Color("2a4a62"), 1.5)
	var c := r.position + Vector2(42, 22)
	draw_circle(c, 8.0, ROAD)
	draw_rect(Rect2(c.x - 8, c.y, 16, 8), Color(0, 0, 0, 0))
	draw_rect(Rect2(c.x - 9, c.y + 1, 16, 4), ROAD.darkened(0.3))
	draw_colored_polygon(PackedVector2Array([Vector2(r.position.x + 30, r.position.y + 40),
			Vector2(r.position.x + 52, r.position.y + 40), Vector2(r.position.x + 48, r.position.y + 86),
			Vector2(r.position.x + 32, r.position.y + 86)]), Color("d9a441"))


func _draw_photos() -> void:
	var r := PHOTOS
	draw_rect(r.grow(2), WOOD_DARK)
	draw_rect(r, Color("b88a58"))
	var newest := GameState.photos.slice(maxi(0, GameState.photos.size() - 3))
	newest.reverse()
	var spots := [Rect2(6, 8, 44, 40), Rect2(52, 14, 44, 40), Rect2(26, 46, 44, 40)]
	for i in range(spots.size() - 1, -1, -1):
		var at: Rect2 = spots[i]
		at.position += r.position
		draw_rect(at.grow(1), Color(0, 0, 0, 0.3))
		draw_rect(at, Color("fbf6ea"))
		var picture := Rect2(at.position + Vector2(3, 3), at.size - Vector2(6, 12))
		var texture: Texture2D = _photo_texture(newest[i].get("file", "")) if i < newest.size() else null
		if texture:
			draw_texture_rect(texture, picture, false)
		else:
			draw_rect(picture, Color("c9d8de") if i < newest.size() else Color("e7dcc8"))
		draw_circle(Vector2(at.get_center().x, at.position.y + 1), 1.8, ROAD)


func _photo_texture(file: String) -> Texture2D:
	if file == "" or not FileAccess.file_exists(file):
		return null
	if not _photo_textures.has(file):
		if _photo_textures.size() > 6:
			_photo_textures.clear()
		var image := Image.load_from_file(file)
		_photo_textures[file] = ImageTexture.create_from_image(image) if image else null
	return _photo_textures[file]


func _draw_toolbox() -> void:
	var r := TOOLBOX
	draw_rect(Rect2(r.position + Vector2(18, -8), Vector2(28, 10)), UiTheme.OUTLINE, false, 3.0)
	draw_rect(r.grow(1), UiTheme.OUTLINE)
	draw_rect(r, Color("c0392b"))
	draw_rect(Rect2(r.position.x, r.position.y + 10, r.size.x, 3), Color("8e2a20"))
	draw_rect(Rect2(r.get_center().x - 5, r.position.y + 8, 10, 7), Color("d0d0d0"))


func _draw_clipboard() -> void:
	var r := CLIPBOARD
	draw_rect(r.grow(1), UiTheme.OUTLINE)
	draw_rect(r, Color("a87a4a"))
	var paper := r.grow(-4)
	paper.position.y += 4
	paper.size.y -= 4
	draw_rect(paper, Color("fbf6ea"))
	for k in 4:
		var y := paper.position.y + 7 + k * 6
		draw_line(Vector2(paper.position.x + 3, y), Vector2(paper.end.x - 3 - (k % 2) * 6, y), Color("8a8a9a"), 1.0)
	draw_line(Vector2(paper.position.x + 4, paper.end.y - 5), Vector2(paper.end.x - 6, paper.position.y + 9),
			ROAD, 1.5)
	draw_rect(Rect2(r.get_center().x - 7, r.position.y - 2, 14, 7), Color("b0b0b0"))


func _draw_paint() -> void:
	var colours := [GameState.paint_color(Time.get_ticks_msec() / 1000.0), Color("3d7fbf"), Color("e8c040")]
	for i in 3:
		var can := Rect2(PAINT.position.x + i * 20, PAINT.position.y + (4 if i == 1 else 0), 18, 28 - (4 if i == 1 else 0))
		draw_rect(can.grow(1), UiTheme.OUTLINE)
		draw_rect(can, Color("b8bcc0"))
		draw_rect(Rect2(can.position.x, can.position.y + 6, can.size.x, can.size.y - 12), colours[i])
		draw_rect(Rect2(can.position.x, can.position.y, can.size.x, 3), Color("8a8e92"))


func _draw_souvenirs() -> void:
	var found := GameState.souvenirs_found()
	for place in souvenir_places():
		var rect: Rect2 = place[1]
		var texture := Souvenirs.texture(place[0].id)
		if found.has(place[0].id):
			draw_texture_rect(texture, Rect2(rect.position + Vector2(1, 2), rect.size), false, Color(0, 0, 0, 0.3))
			draw_texture_rect(texture, rect, false)
		else:
			draw_texture_rect(texture, rect, false, Color(0.12, 0.08, 0.06, 0.45))
		if _hover.get("kind") == "souvenir" and _hover.souvenir.id == place[0].id:
			draw_rect(rect.grow(3), UiTheme.GOLD, false, 2.0)


func _draw_bays() -> void:
	var vehicles := parked()
	var riding: String = GameState.loadout.vehicle
	var paint := GameState.paint_color(Time.get_ticks_msec() / 1000.0)
	for i in vehicles.size():
		var item: Dictionary = vehicles[i]
		var r := bay(i)
		# The painted lines between the bays, and the bay's number.
		draw_line(Vector2(r.position.x, r.position.y + 6), Vector2(r.position.x, r.end.y - 4), STRIPE, 2.0)
		draw_line(Vector2(r.position.x, r.end.y - 4), r.end - Vector2(0, 4), Color(STRIPE, 0.5), 2.0)
		draw_string(_font(), r.position + Vector2(6, 18), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 12,
				Color(STRIPE, 0.7))
		if item.id == riding:
			draw_rect(Rect2(r.position.x + 4, r.end.y - 14, r.size.x - 8, 8), Color(UiTheme.GOLD, 0.45))
		var layers := _layers(item.id)
		if layers.is_empty():
			continue
		var first: Texture2D = layers[0].lines if layers[0].lines else layers[0].paint
		var art := first.get_size()
		var room := Vector2(r.size.x - 8, r.size.y - 14)
		var zoom := minf(2.0, minf(room.x / art.x, room.y / art.y))
		var shown := art * zoom
		var at := Rect2(Vector2(r.get_center().x - shown.x / 2.0, r.end.y - 8 - shown.y).floor(), shown)
		var owned := GameState.owns(item.id)
		if owned:
			draw_rect(Rect2(at.position.x + 6, at.end.y - 4, at.size.x - 12, 5), Color(0, 0, 0, 0.25))
			for frame in layers:
				if frame.paint:
					draw_texture_rect(frame.paint, at, false, paint)
				if frame.lines:
					draw_texture_rect(frame.lines, at, false)
		else:
			_draw_tarp(at)
		if _hover.get("kind") == "vehicle" and _hover.item.id == item.id:
			draw_rect(r.grow(-3), UiTheme.GOLD, false, 2.5)
		if item.id == riding:
			_text(Vector2(r.get_center().x, r.position.y + 16), "Riding", 12, UiTheme.GOLD)


## A parked vehicle's first frame, back and front: [{paint, lines}, ...].
## Kept, as a drawing only holds on to a texture while something else does.
func _layers(id: String) -> Array:
	if not _vehicle_frames.has(id):
		var layers := []
		for layer in ["back", "front"]:
			var frames := Vehicle.load_frames(id, layer)
			if not frames.is_empty():
				layers.append(frames[0])
		_vehicle_frames[id] = layers
	return _vehicle_frames[id]


## A tarp over a vehicle still to unlock, the shape of what's under it.
func _draw_tarp(at: Rect2) -> void:
	var points := PackedVector2Array()
	var steps := 14
	for k in steps + 1:
		var angle := PI + PI * k / steps
		points.append(Vector2(at.get_center().x + cos(angle) * (at.size.x / 2.0 + 2),
				at.end.y + sin(angle) * (at.size.y * 0.85)))
	points.append(Vector2(at.end.x + 4, at.end.y))
	points.append(Vector2(at.position.x - 4, at.end.y))
	draw_colored_polygon(points, TARP)
	draw_polyline(points, TARP.darkened(0.4), 1.5)
	for k in 3:
		var x := at.position.x + at.size.x * (0.3 + k * 0.2)
		draw_line(Vector2(x, at.end.y - at.size.y * 0.55), Vector2(x - 4, at.end.y), TARP.darkened(0.25), 1.0)
	# A padlock.
	var lock := Vector2(at.get_center().x, at.end.y - at.size.y * 0.4)
	draw_arc(lock + Vector2(0, -3), 4.0, PI, TAU, 8, Color("d0d0d0"), 2.0)
	draw_rect(Rect2(lock + Vector2(-6, -3), Vector2(12, 10)), UiTheme.GOLD)
	draw_circle(lock + Vector2(0, 2), 1.5, UiTheme.OUTLINE)
