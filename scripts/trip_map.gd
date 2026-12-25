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
## is than one of latitude there: from the trip you're on (Route.TRIPS).
var WEST := -119.6
var EAST := -86.8
var NORTH := 42.4
var SOUTH := 33.4
var LON_SCALE := 0.8
## The trip on show, its stops, and the states they're in.
var _trip := {}
var _stops: Array = []
var _route_states := {}
var _road_points: Array[Vector2] = []  ## the road's stops and via points, [lon, lat]
## Zoomed in this far, sights, regions and cities far from the road are named too.
const ALL_NAMES_FROM := 2.0
const MARGIN := Vector2(28, 30)

## Old road-map colours: each state a slightly different paper tint (the
## ones the road crosses a little warmer), blue water, brown relief.
const LAND_TINTS := [Color("f3e1bd"), Color("eedcb4"), Color("f6e6c8"), Color("ebd9b2")]
const BORDER := Color("c4a88a")
const NEIGHBOUR_LAND := Color("fbf3e2")
const PARK := Color("a9c48f")
const PARK_TEXT := Color("5d7a45")
const HIGHWAY := Color("8c7a6b")
const HIGHWAY_FILL := Color("fff8ea")
const SIGN := Color("3a5f9e")
## A German Bundesstraße's number plate.
const BUNDES_YELLOW := Color("f5c518")
const WATER := Color("b9d8d6")
const COAST := Color("7fb0b4")
const WATER_TEXT := Color("4d8890")
const RIVER := Color("78aebb")
const RELIEF := Color("b8946c")
const SNOW := Color("fffaf0")
const CACTUS := Color("8aa26a")
const LANDMARK := Color("9a4a2e")
const FERRY_LINE := Color("3d6d8f")
const FERRY_GREEN := Color("2f7a4a")
const LANDMARK_FILL := Color("f2b544")


var _head := BuddyHead.new()
## The ring that pulses round you: drawn on its own, so the map itself only
## redraws when something on it changes.
var _pulse := Pulse.new()
var _buddy_box := Rect2()
## How much bigger than its usual size the map is drawn (it gets more detail
## and bigger, sharper text when there's room), and its size before that.
var _k := 1.0
## Set while the map's size is about to be changed (it's drawn once that's
## done).
var hold := false
var _area := Vector2.ZERO
var _shape_cache := {}
var _base_cache := {}

## Whether the map can be zoomed and dragged around (the big map window).
@export var zoomable := false
## The buttons' text size on a map about 600 wide (see _fit_buttons).
const BUTTON_FONT := 16
## For the small map: on a trip too big to show at a readable size (I-90
## coast to coast), zoom in to about Route 66's scale and keep your buddy in
## the middle.
@export var close_up := false
const MAX_ZOOM := 6.0
## How far in each kind of detail starts to show.
const STOP_NAMES_FROM := 1.5
const PARKS_FROM := 1.3
const HIGHWAYS_FROM := 1.6
const RIVER_NAMES_FROM := 1.8
const SUMMITS_FROM := 2.2
const HIGHWAY_NAMES_FROM := 2.5
## Zoomed in this far, the road shows the number of each road it takes.
const ROAD_NUMBERS_FROM := 2.0
## Towns shown at each zoom: [zoom, smallest population].
const TOWNS_FROM := [[1.6, 150000], [2.5, 40000], [3.5, 10000], [5.0, 0]]
## And zoomed in further, the small towns along the road, by their
## prominence in tools/road_routes/fetch_towns.py's data (most have 9).
const ROUTE_TOWNS_FROM := [[2.5, 30], [3.0, 20], [4.0, 9]]
## How far the map is zoomed in, and how far it's moved, in map units.
var _zoom := 1.0
var _pan := Vector2.ZERO
var _dragging := false
var _press_at := Vector2.ZERO
## Whether the view keeps your buddy in the middle as you travel.
var _following := false
var _follow_button: Button
## Things on the map you can click for a card about them, this frame:
## {rect, stop} or {rect, sight}.
var _hotspots := []
## The card that's open, what it's about, and where on the map it points.
var _card: PanelContainer
var _card_about := {}
var _zoom_buttons: HBoxContainer
## Boxes already used this frame: placed labels and things they mustn't cover.
var _taken := Boxes.new()
## Little boxes along the road, which map labels keep off.
var _road_boxes := Boxes.new()
var _town_spots := PackedVector2Array()
var _town_spots_for := []
## Text sizes already measured, for this map scale: font size -> text -> size.
var _text_sizes := {}
var _text_sizes_k := 0.0
## Names already on the map this frame, so none is written twice.
var _labelled := {}

## The "Terrain" map style (GameState.settings.terrain_map): the land from
## above (art/terrain, made by tools/make_terrain.py) under the roads and
## names, drawn smooth on a canvas item of its own, as the rest of the map is
## pixel art. data/terrain.json says where each picture goes.
const TERRAIN_DATA := "res://data/terrain.json"
const TERRAIN_WATER := Color("a8ccdb")
const TERRAIN_BORDER := Color(1.0, 1.0, 1.0, 0.75)
## The terrain at night: the land and sea darkened to this, with the towns
## lit up (from DESKTOP_BUDDY_HOUR or the clock, as on the road).
const TERRAIN_NIGHT := Color(0.4, 0.43, 0.62)
const TERRAIN_NIGHT_WATER := Color(0.2, 0.24, 0.42)
const CITY_LIGHT := Color(1.0, 0.82, 0.45)
const LIGHTS_FROM := 15000  ## people: smaller towns stay dark
static var _terrain_places := {}
var _night := 0.0  ## how dark the terrain is this time it was drawn
var _terrain_layer: Control
## The weather on the terrain map, as on the road where the buddy is: clouds
## drifting east over it (a few on a fine day, many and grey in rain), and
## the mountains white in winter.
const CLOUD_DRIFT := 0.04  ## degrees of longitude a second
const CLOUDS := {clear = [5, Color(1, 1, 1, 0.3)], rain = [16, Color(0.8, 0.82, 0.86, 0.42)],
		storm = [18, Color(0.6, 0.62, 0.68, 0.5)], snow = [14, Color(0.97, 0.98, 1.0, 0.45)], heat = [0, Color.WHITE]}
var _cloud_layer: Control
static var _puff: GradientTexture2D  ## a soft round puff of cloud
var _weather := "clear"
var _winter := 0.0
var _terrain_textures := {}
var _terrain_button: Button

## The map is drawn in layers: the paper (this control), the land from above
## (_terrain_layer), the sheet with everything on the map (_sheet), and the
## frame round it with the title and compass (_frame). Dragging slides the
## sheet along without drawing it again, and it's drawn afresh when you stop
## for a moment or let go. `_c` is the layer being drawn.
const SETTLE_AFTER := 0.12  ## seconds still before the dragged map is drawn afresh
const SLIDE_MOST := 0.3  ## of the map's size: dragged further, it's drawn afresh at once
var _c: CanvasItem = self
var _sheet: Control
var _frame: Control
var _drawn_pan := Vector2.ZERO
var _settle: Timer


func _ready() -> void:
	_sheet = _layer(_draw_sheet)
	_frame = _layer(_draw_frame)
	_sheet.add_child(_pulse)
	_sheet.add_child(_head)
	_settle = Timer.new()
	_settle.one_shot = true
	_settle.wait_time = SETTLE_AFTER
	_settle.timeout.connect(queue_redraw)
	add_child(_settle, false, Node.INTERNAL_MODE_FRONT)
	for changed in [GameState.feet_changed, GameState.settings_changed]:
		changed.connect(queue_redraw)
	GameState.trip_started.connect(func(_new_trip): queue_redraw())
	clip_contents = true
	if zoomable:
		mouse_default_cursor_shape = Control.CURSOR_DRAG
		_zoom_buttons = HBoxContainer.new()
		_follow_button = Button.new()
		_follow_button.text = "Follow me"
		_follow_button.toggle_mode = true
		_follow_button.tooltip_text = "Keep your buddy in the middle of the map"
		_follow_button.focus_mode = Control.FOCUS_NONE
		_follow_button.custom_minimum_size = Vector2(0, 30)
		_follow_button.toggled.connect(func(on: bool):
			Sfx.play("pick")
			_following = on
			if on and _zoom < 2.0:
				_zoom = 2.5
			queue_redraw())
		_zoom_buttons.add_child(_follow_button)
		_terrain_button = Button.new()
		_terrain_button.text = "Terrain"
		_terrain_button.toggle_mode = true
		_terrain_button.tooltip_text = "Show the land from above: forests, deserts, mountains and water"
		_terrain_button.focus_mode = Control.FOCUS_NONE
		_terrain_button.custom_minimum_size = Vector2(0, 30)
		_terrain_button.toggled.connect(func(on: bool):
			if on != terrain_on():
				Sfx.play("pick")
				GameState.set_setting("terrain_map", on))
		_zoom_buttons.add_child(_terrain_button)
		var save := Button.new()
		save.text = "Save"
		save.tooltip_text = "Save the map as you see it as a picture in your Pictures folder"
		save.custom_minimum_size = Vector2(0, 30)
		save.focus_mode = Control.FOCUS_NONE
		save.pressed.connect(save_image)
		_zoom_buttons.add_child(save)
		for button in [["+", "Zoom in", 1.5], ["−", "Zoom out", 1.0 / 1.5], ["Reset", "Show the whole trip", 0.0]]:
			var b := Button.new()
			b.text = button[0]
			b.tooltip_text = button[1]
			b.custom_minimum_size = Vector2(34, 30)
			b.focus_mode = Control.FOCUS_NONE
			var factor: float = button[2]
			b.pressed.connect(func():
				if factor == 0.0:
					if _zoom > 1.0:
						Sfx.play("zoom_out")
					reset_view()
				else:
					zoom_by(factor, _area / 2.0))
			_zoom_buttons.add_child(b)
		_zoom_buttons.resized.connect(queue_redraw)
		add_child(_zoom_buttons)


## Saves the map as it's shown (without its buttons) as a PNG in
## Pictures/Desktop Buddy, and says where for a few seconds.
func save_image() -> void:
	_zoom_buttons.visible = false
	var card_shown := _card != null and _card.visible
	if _card:
		_card.visible = false
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var shot := get_viewport().get_texture().get_image()
	var area := Rect2i(get_window().get_final_transform() * get_global_rect())
	area = area.intersection(Rect2i(Vector2i.ZERO, shot.get_size()))
	_zoom_buttons.visible = true
	if _card:
		_card.visible = card_shown
	var folder := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	folder = folder.path_join("Desktop Buddy") if folder else ProjectSettings.globalize_path("user://postcards")
	DirAccess.make_dir_recursive_absolute(folder)
	var path := folder.path_join("%s map.png" % _trip.get("name", "Trip"))
	var note := Label.new()
	note.add_theme_color_override("font_color", INK)
	note.add_theme_font_size_override("font_size", roundi(13 * _k))
	var box := StyleBoxFlat.new()
	box.bg_color = PAPER
	box.border_color = PAPER_EDGE
	box.set_border_width_all(2)
	box.set_corner_radius_all(6)
	box.set_content_margin_all(6)
	note.add_theme_stylebox_override("normal", box)
	if shot.get_region(area).save_png(path) == OK:
		note.text = "Saved as %s" % path
		Sfx.play("paper")
	else:
		note.text = "Couldn't save it to %s, sorry." % folder
	note.position = Vector2(14, size.y - 64)
	add_child(note)
	get_tree().create_timer(4.0).timeout.connect(note.queue_free)


## Back to the whole trip.
func reset_view() -> void:
	_zoom = 1.0
	_pan = Vector2.ZERO
	_follow(false)
	queue_redraw()


func _follow(on: bool) -> void:
	_following = on
	if _follow_button:
		_follow_button.set_pressed_no_signal(on)


## Zooms by `factor`, keeping the map point under `at` (map units) still.
## Following, it zooms around your buddy instead.
func zoom_by(factor: float, at: Vector2) -> void:
	if _following:
		at = _position_of(GameState.trip_at)
	var zoom := clampf(_zoom * factor, 1.0, MAX_ZOOM)
	if not is_equal_approx(zoom, _zoom) and absf(factor - 1.0) > 0.15:
		Sfx.play("zoom_in" if zoom > _zoom else "zoom_out")
	_pan = at - (at - _pan) * (zoom / _zoom)
	_zoom = zoom
	_clamp_view()
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if not zoomable:
		return
	if event is InputEventMouseButton:
		var at: Vector2 = event.position / _k
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_by(1.2, at)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_by(1.0 / 1.2, at)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.double_click:
				zoom_by(2.0, at)
			elif event.pressed:
				_press_at = event.position
			elif event.position.distance_to(_press_at) < 5.0:
				_click(at)  # a click, not a drag
			if _dragging and not event.pressed:
				queue_redraw()  # let go: the names go where they fit now
			_dragging = event.pressed
		else:
			return
		accept_event()
	elif event is InputEventMouseMotion and not _dragging:
		var over := not _hotspot_at(event.position / _k).is_empty()
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if over else Control.CURSOR_DRAG
	elif event is InputEventMouseMotion and _dragging:
		if event.position.distance_to(_press_at) >= 5.0:
			_follow(false)
		_pan += event.relative / _k
		_clamp_view()
		_slide()
		accept_event()
	elif event is InputEventMagnifyGesture:
		zoom_by(event.factor, event.position / _k)
		accept_event()
	elif event is InputEventPanGesture:
		_follow(false)
		_pan -= event.delta * 8.0 / _k
		_clamp_view()
		_slide()
		accept_event()


## Moves the map as it's dragged: the sheet as it was drawn slides along,
## and the land under it is drawn where it now is. The sheet's drawn afresh
## when you stop moving for a moment, or once it's gone far enough to show
## a gap along an edge.
func _slide() -> void:
	var moved := _pan - _drawn_pan
	if absf(moved.x) > _area.x * SLIDE_MOST or absf(moved.y) > _area.y * SLIDE_MOST:
		queue_redraw()
		return
	_sheet.position = moved * _k
	if _terrain_layer:
		_terrain_layer.queue_redraw()
	_settle.start()


## The stop or sight under a point (map units), or {}.
func _hotspot_at(at: Vector2) -> Dictionary:
	for spot in _hotspots:
		if spot.rect.has_point(at):
			return spot
	return {}


## Opens the card for what was clicked, or closes the card.
func _click(at: Vector2) -> void:
	var spot := _hotspot_at(at)
	if spot.is_empty() or _spot_key(spot) == _spot_key(_card_about):
		_close_card()
		return
	_card_about = spot
	if _card == null:
		_card = PanelContainer.new()
		_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var paper := StyleBoxFlat.new()
		paper.bg_color = Color("fffaf0")
		paper.border_color = PAPER_EDGE
		paper.set_border_width_all(2)
		paper.set_corner_radius_all(8)
		paper.set_content_margin_all(10)
		paper.shadow_color = Color(0, 0, 0, 0.25)
		paper.shadow_size = 4
		_card.add_theme_stylebox_override("panel", paper)
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", 3)
		_card.add_child(column)
		add_child(_card)
	var lines: VBoxContainer = _card.get_child(0)
	for child in lines.get_children():
		child.queue_free()
	for line in _card_lines(spot):
		var label := Label.new()
		label.text = line[0]
		label.add_theme_color_override("font_color", line[1])
		label.add_theme_font_size_override("font_size", roundi(line[2] * _k))
		if line[3]:
			label.add_theme_font_override("font", UiTheme.FONT_BOLD)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = 240.0 * _k
		lines.add_child(label)
	_card.reset_size()
	_card.show()
	Sfx.play("pick")
	queue_redraw()
	# Its size is only known once its labels are laid out.
	_place_card.call_deferred()


## What a hotspot is about, as a name that stays the same from frame to frame.
func _spot_key(spot: Dictionary) -> String:
	if spot.has("stop"):
		return "stop:" + spot.stop.id
	if spot.has("sight"):
		return "sight:" + spot.sight[0]
	return ""


func _close_card() -> void:
	_card_about = {}
	if _card:
		_card.hide()


## What a card says: [text, colour, size, bold] for each line.
func _card_lines(spot: Dictionary) -> Array:
	if spot.has("sight"):
		var sight: Array = spot.sight
		return [[sight[0], LANDMARK, 15, true], ["Sight near the road", Color(INK, 0.6), 11, false],
				[sight[2], INK, 12, false]]
	var stop: Dictionary = spot.stop
	var at := Route.feet_at(stop)
	var span := GameState.drive_span()
	var where := "Mile %s" % _thousands(stop.miles)
	var visited := GameState.driven_over(at)
	if visited:
		where += " · visited"
	elif at < span[0] or at > span[1]:
		where += " · not on this drive"
	elif stop.id == GameState.next_stop().id:
		where += " · next stop, %s miles to go" % _thousands(ceili(Route.miles(GameState.feet_to(stop))))
	else:
		where += " · %s miles ahead" % _thousands(ceili(Route.miles(GameState.feet_to(stop))))
	var lines := [[Route.label(stop), ROAD_OUTLINE, 15, true], [where, Color(INK, 0.6), 11, false],
			[stop.sight, INK, 12, false]]
	if not stop.rewards.is_empty():
		var names: Array = stop.rewards.map(func(id): return Catalog.find_any(id).get("name", id))
		lines.append([("Unlocked: " if visited else "Unlocks: ") + ", ".join(names), Color("3f7d3a") if visited
				else ROAD_OUTLINE, 12, true])
	return lines


## Keeps the open card next to what it's about, or closes it once that's
## out of view.
func _place_card() -> void:
	if _card == null or not _card.visible:
		return
	var spot = null
	for candidate in _hotspots:
		if _spot_key(candidate) == _spot_key(_card_about):
			spot = candidate
	if spot == null:
		_close_card()
		return
	var anchor: Vector2 = spot.rect.get_center() * _k
	var card_size := _card.get_combined_minimum_size()
	var at := anchor + Vector2(14, -card_size.y / 2.0)
	if at.x + card_size.x > size.x - 8:
		at.x = anchor.x - 14 - card_size.x
	at.y = clampf(at.y, 8, size.y - card_size.y - 8)
	_card.position = at.round()


## Keeps the zoomed map covering everything the whole-trip view shows.
func _clamp_view() -> void:
	var whole := Rect2(_base(NORTH, WEST), Vector2.ZERO).expand(_base(SOUTH, EAST))
	_pan.x = clampf(_pan.x, whole.end.x * (1.0 - _zoom), whole.position.x * (1.0 - _zoom))
	_pan.y = clampf(_pan.y, whole.end.y * (1.0 - _zoom), whole.position.y * (1.0 - _zoom))


func _draw() -> void:
	if hold:
		return
	_night = night_level() if terrain_on() else 0.0
	# Everything below is laid out for a map about 600 wide; a bigger map is
	# drawn scaled up, with text drawn at its real size so it stays crisp.
	# Not quite in step with the map's size, so a big map has room for more.
	if GameState.trip_id != _trip.get("id"):
		_set_trip(GameState.trip())
	_k = clampf(1.0 + (minf(size.x / 600.0, size.y / 290.0) * 0.8 - 1.0) * 0.65, 1.0, 3.0)
	_area = size / _k
	if close_up:
		_zoom = _close_up_zoom()
		_following = _zoom > 1.0
	if _following:
		var here_now := _position_of(GameState.trip_at)
		_pan += _area / 2.0 - here_now
	_clamp_view()
	_c = self
	_c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(_k, _k))
	if _zoom_buttons:
		_fit_buttons()
		_zoom_buttons.position = Vector2(size.x - _zoom_buttons.size.x - 14 * _k, 14 * _k)
	if _terrain_button:
		_terrain_button.set_pressed_no_signal(terrain_on())
	_draw_terrain()
	if not terrain_on():
		var paper := StyleBoxFlat.new()
		paper.bg_color = PAPER
		paper.set_corner_radius_all(10)
		_c.draw_style_box(paper, Rect2(Vector2.ZERO, _area))
	# The sheet and the frame are drawn now too, in step with the paper.
	_drawn_pan = _pan
	_settle.stop()
	for layer in [_sheet, _frame]:
		layer.position = Vector2.ZERO
		layer.size = size
		layer.queue_redraw()


## A layer of the map, drawn by `drawing` (see _sheet).
func _layer(drawing: Callable) -> Control:
	var layer := Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.draw.connect(drawing)
	add_child(layer, false, Node.INTERNAL_MODE_FRONT)
	return layer


## Everything on the map: the land and water, the road, the stops, your
## buddy and the names.
func _draw_sheet() -> void:
	# The map was resized since it was laid out (it's drawn again in a
	# moment, the same frame): the shapes would be clipped for nothing.
	if hold or not _area.is_equal_approx(size / _k):
		return
	_c = _sheet
	_c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(_k, _k))
	var font := get_theme_default_font()
	_taken.clear()
	_road_boxes.clear()
	_hotspots.clear()
	_labelled.clear()
	_taken.append(Rect2(10, 8, _title_width(font, _title(font)), 42))  # the title
	_taken.append(Rect2(_area.x - 46, _area.y - 52, 40, 46))  # the compass
	if zoomable:
		_taken.append(Rect2(10, _area.y - 24, 280, 18))  # the hint
		_taken.append(Rect2(_area.x - _buttons_width() - 20, 8, _buttons_width() + 12, 6 + _zoom_buttons.size.y / _k))  # the buttons
	_draw_geography(font)

	var feet := GameState.trip_at
	var points := PackedVector2Array()
	for stop in _stops:
		points.append(_place(stop.lat, stop.lon))
	var here := _position_of(feet)

	# The road: dashed where you're still to go, solid red where you've been.
	var clip := _paper_clip()
	var segments := []
	for i in points.size() - 1:
		segments.append(_segment(i))
		for j in segments[i].size() - 1:
			_draw_dashed(segments[i][j], segments[i][j + 1], Color(INK, 0.55))
	# The road driven on this drive: from where it set off to here, which
	# may be part-way along the trip, or back from its end.
	var start := GameState.drive_start_feet()
	var lo := mini(start, feet)
	var hi := maxi(start, feet)
	var driven := PackedVector2Array()
	for i in segments.size():
		var a := Route.feet_at(_stops[i])
		var b := Route.feet_at(_stops[i + 1])
		if b <= lo or a >= hi:
			continue
		# The piece of this leg from t0 to t1 of the way along it.
		var t0 := _fraction(i, lo) if a < lo else 0.0
		var t1 := _fraction(i, hi) if b > hi else 1.0
		var part := _part_of(segments[i], t1, false)
		if t0 > 0.0:
			part = _part_after(part, t0 / maxf(t1, 0.0001))
		if not driven.is_empty() and part.size() > 0 and driven[-1].is_equal_approx(part[0]):
			part = part.slice(1)
		driven.append_array(part)
	if driven.size() >= 2:
		for line in Geometry2D.intersect_polyline_with_polygon(driven, _inset(clip, 3.0)):
			draw_round_line(_c, line, ROAD_OUTLINE, 6.0)
			draw_round_line(_c, line, ROAD, 3.0)

	var next := GameState.next_stop()
	for i in _stops.size():
		var stop: Dictionary = _stops[i]
		var visited := GameState.driven_over(Route.feet_at(stop))
		var r := 5.0 if stop.get("major", false) else 3.5
		if not _inside(points[i], r + 2.0):
			continue
		_hotspots.append({rect = Rect2(points[i] - Vector2(r + 4, r + 4), Vector2(r + 4, r + 4) * 2.0), stop = stop})
		_c.draw_circle(points[i], r + 1.5, INK, true, -1.0, true)
		_c.draw_circle(points[i], r, VISITED if visited else PAPER, true, -1.0, true)
		_taken.append(Rect2(points[i] - Vector2(r + 2, r + 2), Vector2(r + 2, r + 2) * 2.0))

	# Road signs along the road, like a real road map: now and then the sign
	# of the road that leg mostly takes (the trip's own sign, where it's the
	# trip's own road), or zoomed in, the number of each road it takes.
	if _zoom < ROAD_NUMBERS_FROM:
		for i in range(1, points.size() - 1, 4):
			var mid := _point_along(segments[i], 0.5)
			if points[i].distance_to(points[i + 1]) > 28.0 and _inside(mid, 10.0):
				var road := main_road(_stops[i + 1])
				if road == "" or road_sign_text(road) == _trip.get("shield", "66"):
					_draw_shield(mid - Vector2(7, 8), 0.5)
					_taken.append(Rect2(mid - Vector2(8, 9), Vector2(17, 18)))
				else:
					var box := _road_sign_box(font, road, mid)
					_draw_road_sign(font, road, box)
					_taken.append(box.grow(2.0))
	else:
		var last := {}
		for i in segments.size():
			for road in _stops[i + 1].get("roads", []):
				var at := _point_along(segments[i], road[1])
				if not _inside(at, 10.0) or (last.has(road[0]) and last[road[0]].distance_to(at) < 160.0):
					continue
				var box := _road_sign_box(font, road[0], at)
				if not _fits(box.grow(1.0), false):
					continue
				_draw_road_sign(font, road[0], box)
				_taken.append(box.grow(2.0))
				last[road[0]] = at

	# You are here.
	_head.visible = _inside(here, 8.0)
	_pulse.visible = _head.visible
	_pulse.position = here * _k
	_pulse.scale = Vector2(_k, _k)
	# The buddy is pixel art, so it's only ever scaled by whole steps.
	var head_scale := maxf(1.0, roundf(_k))
	_head.scale = Vector2(head_scale, head_scale)
	_head.position = (here - Vector2(16, 30) * head_scale / _k) * _k
	_buddy_box = Rect2(here - Vector2(16, 30) * head_scale / _k, Vector2(32, 36) * head_scale / _k)
	if _head.visible:
		_taken.append(_buddy_box)
	else:
		_buddy_box = Rect2()

	# Labels, most important first; each takes the first free spot around
	# its place, and the less important ones are left out if there's none.
	for segment in segments:
		for j in segment.size() - 1:
			var a: Vector2 = segment[j]
			var b: Vector2 = segment[j + 1]
			var length := a.distance_to(b)
			for step in ceili(length / 6.0) + 1:
				var at := a.lerp(b, minf(step * 6.0 / maxf(length, 0.01), 1.0))
				if _inside(at, -4.0):
					_road_boxes.append(Rect2(at - Vector2(3, 3), Vector2(6, 6)))
	var sights := _reserve_sights()
	var stop_order: Array = [next]
	for stop in _stops:
		if (stop.get("major", false) or stop == _stops[0]) and stop.id != next.id:
			stop_order.append(stop)
	var minor_stops := []
	if _zoom >= STOP_NAMES_FROM:
		minor_stops = _stops.filter(func(stop): return not stop.get("major", false) and stop != _stops[0] and stop.id != next.id)
	for stop in stop_order:
		var at := _place(stop.lat, stop.lon)
		if not _inside(at, 0.0):
			continue
		var color := ROAD_OUTLINE if stop.id == next.id else INK
		var spots := _around(font, stop.name, 12, at, 9.0)
		_make_room(font, stop.name, 12, spots, sights, true)
		_place_label(font, stop.name, 12, color, spots, false, true, true)
	for stop in minor_stops:
		var at := _place(stop.lat, stop.lon)
		if _inside(at, 0.0):
			var spots := _around(font, stop.name, 10, at, 7.0)
			_make_room(font, stop.name, 10, spots, sights)
			_place_label(font, stop.name, 10, INK, spots, false, false, true)
	_label_sights(font, sights)
	_draw_geography_labels(font)
	_c = self


## Round the map: the paper's edge, the title, the hint and the compass.
func _draw_frame() -> void:
	if hold:
		return
	_c = _frame
	_c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(_k, _k))
	var font := get_theme_default_font()
	var paper := StyleBoxFlat.new()
	paper.draw_center = false
	paper.border_color = PAPER_EDGE
	paper.set_border_width_all(3)
	paper.set_corner_radius_all(10)
	paper.corner_detail = 8
	_c.draw_style_box(paper, Rect2(Vector2.ZERO, _area))
	# The title, on its own scrap of paper so the map doesn't show through.
	var title_box := StyleBoxFlat.new()
	title_box.bg_color = PAPER
	title_box.border_color = PAPER_EDGE
	title_box.set_border_width_all(2)
	title_box.set_corner_radius_all(6)
	var title := _title(font)
	_c.draw_style_box(title_box, Rect2(10, 8, _title_width(font, title), 42))
	_draw_shield(Vector2(16, 14))
	_text(font, Vector2(52, 34), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, INK)
	if zoomable:
		_text(font, Vector2(14, _area.y - 12), "Scroll or double-click to zoom · drag to move around",
				HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PAPER, 3)
		_text(font, Vector2(14, _area.y - 12), "Scroll or double-click to zoom · drag to move around",
				HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(INK, 0.6))
	_draw_compass(Vector2(_area.x - 26, _area.y - 30))
	_place_card()
	_c = self


## Shows another trip: its part of the map, seen whole.
func _set_trip(trip: Dictionary) -> void:
	_trip = trip
	_stops = trip.stops
	WEST = trip.bounds[0]
	EAST = trip.bounds[1]
	NORTH = trip.bounds[2]
	SOUTH = trip.bounds[3]
	LON_SCALE = trip.lon_scale
	_route_states.clear()
	_road_points.clear()
	for stop in _stops:
		_route_states[Route.STATE_NAMES.get(stop.state, "")] = true
		for via in stop.get("via", []):
			_road_points.append(Vector2(via[1], via[0]))
		_road_points.append(Vector2(stop.lon, stop.lat))
	_base_cache = {}
	_shape_cache = {}
	_zoom = 1.0
	_pan = Vector2.ZERO
	if _card:
		_card.hide()


## Whether something at `where` ([lat, lon]) is worth naming at this zoom:
## zoomed out, only what's within `reach` degrees of the trip's road, so
## the sights, regions and cities of the other trips don't crowd it; zoomed
## in, everything in view.
func _relevant(where: Array, reach: float) -> bool:
	if _zoom >= ALL_NAMES_FROM:
		return true
	var at := Vector2(where[1], where[0])
	for point in _road_points:
		if Vector2((at.x - point.x) * LON_SCALE, at.y - point.y).length() <= reach:
			return true
	return false


## Map position for a latitude and longitude, zoomed and moved.
func _place(lat: float, lon: float) -> Vector2:
	return _base(lat, lon) * _zoom + _pan


## Whether a point is on the paper, at least `pad` in from its edge.
func _inside(at: Vector2, pad: float) -> bool:
	if _area.x < 40.0 or _area.y < 40.0:
		return false
	return Rect2(Vector2(6, 6), _area - Vector2(12, 12)).grow(-pad).has_point(at)


## How far to zoom the small map in so the trip is drawn at about the scale
## Route 66 is at, the shortest trip: never out, and at most 2x.
func _close_up_zoom() -> float:
	var area := _area - MARGIN * 2.0 - Vector2(0, 30)
	var scale_of := func(bounds: Array, lon_scale: float) -> float:
		return minf(area.x / ((bounds[1] - bounds[0]) * lon_scale), area.y / (bounds[2] - bounds[3]))
	var reference: Dictionary = Route.TRIPS[0]
	var ratio: float = scale_of.call(reference.bounds, reference.lon_scale) / scale_of.call(_trip.bounds, LON_SCALE)
	return clampf(ratio, 1.0, 2.0) if ratio > 1.25 else 1.0


## Map position for a latitude and longitude with the whole trip in view,
## keeping the map's proportions.
func _base(lat: float, lon: float) -> Vector2:
	var area := _area - MARGIN * 2.0 - Vector2(0, 30)
	var world := Vector2((EAST - WEST) * LON_SCALE, NORTH - SOUTH)
	var zoom := minf(area.x / world.x, area.y / world.y)
	var offset := MARGIN + Vector2(0, 30) + (area - world * zoom) / 2.0
	return offset + Vector2((lon - WEST) * LON_SCALE, NORTH - lat) * zoom


## Where `feet` into the trip is, along the road between the stops either
## side of it.
func _position_of(feet: int) -> Vector2:
	for i in _stops.size() - 1:
		if feet < Route.feet_at(_stops[i + 1]):
			return _point_along(_segment(i), _fraction(i, feet))
	return _place(_stops[-1].lat, _stops[-1].lon)


## How far `feet` is from stop i to stop i + 1, from 0 to 1.
func _fraction(i: int, feet: int) -> float:
	var a := Route.feet_at(_stops[i])
	var b := Route.feet_at(_stops[i + 1])
	return clampf(float(feet - a) / maxf(1.0, b - a), 0.0, 1.0)


## The road from stop i to stop i + 1, through its `via` points.
func _segment(i: int) -> PackedVector2Array:
	var line := PackedVector2Array([_place(_stops[i].lat, _stops[i].lon)])
	for p in _stops[i + 1].get("via", []):
		line.append(_place(p[0], p[1]))
	line.append(_place(_stops[i + 1].lat, _stops[i + 1].lon))
	return line


## The point `t` (0 to 1) of the way along a line.
func _point_along(line: PackedVector2Array, t: float) -> Vector2:
	var part := _part_of(line, t, false)
	return part[-1]


## The rest of a line after the first `t` of it.
func _part_after(line: PackedVector2Array, t: float) -> PackedVector2Array:
	var reversed := line.duplicate()
	reversed.reverse()
	var part := _part_of(reversed, 1.0 - t, false)
	part.reverse()
	return part


## The first `t` of a line; without its end point if `open`.
func _part_of(line: PackedVector2Array, t: float, open: bool) -> PackedVector2Array:
	var total := 0.0
	for j in line.size() - 1:
		total += line[j].distance_to(line[j + 1])
	var left := total * t
	var part := PackedVector2Array([line[0]])
	for j in line.size() - 1:
		var length := line[j].distance_to(line[j + 1])
		if left <= length:
			if not open:
				part.append(line[j].lerp(line[j + 1], left / maxf(length, 0.0001)))
			return part
		left -= length
		part.append(line[j + 1])
	return part


## A thick line with round joins. (A thick draw_polyline mitres its
## corners, which sticks out in spikes where a winding road bends sharply.)
static func draw_round_line(canvas: CanvasItem, line: PackedVector2Array, color: Color, width: float) -> void:
	for i in range(1, line.size()):
		canvas.draw_line(line[i - 1], line[i], color, width, true)
	for i in range(1, line.size() - 1):
		canvas.draw_circle(line[i], width / 2.0, color, true, -1.0, true)


func _draw_dashed(from: Vector2, to: Vector2, color: Color) -> void:
	var length := from.distance_to(to)
	var dash := 5.0
	var d := 0.0
	while d < length:
		if _inside(from.lerp(to, d / length), 3.0) and _inside(from.lerp(to, minf(d + dash, length) / length), 3.0):
			_c.draw_line(from.lerp(to, d / length), from.lerp(to, minf(d + dash, length) / length), color, 2.0, true)
		d += dash * 2.0


## The car ferries (MapGeo.FERRIES), once they're long enough on the map to
## see: a dotted crossing with a little white boat halfway over.
func _draw_ferries() -> void:
	for ferry in MapGeo.FERRIES:
		var from := _place(ferry[0][0], ferry[0][1])
		var to := _place(ferry[1][0], ferry[1][1])
		var length := from.distance_to(to)
		if length < 10.0 or not (_inside(from, 0.0) or _inside(to, 0.0)):
			continue
		var line := Color(FERRY_LINE, clampf((length - 10.0) / 8.0, 0.0, 1.0))
		var d := 0.0
		while d < length:
			_c.draw_line(from.lerp(to, d / length), from.lerp(to, minf(d + 2.0, length) / length), line, _fine(0.9), true)
			d += 4.5
		var mid := from.lerp(to, 0.5)
		var along := (to - from).normalized() * 4.0
		var side := Vector2(-along.y, along.x) * 0.45
		var hull := PackedVector2Array([mid - along - side, mid + along - side, mid + along + side, mid - along + side])
		_c.draw_colored_polygon(hull, Color(1, 1, 1, line.a))
		hull.append(hull[0])
		_c.draw_polyline(hull, Color(FERRY_LINE.darkened(0.3), line.a), 1.0, true)
		_c.draw_circle(mid, 1.2, Color(FERRY_GREEN, line.a), true, -1.0, true)


## e.g. "Route 66 · Chicago to Santa Monica" (or where the drive you're on
## starts and ends), with "· drive 2" the second time.
## The map's title. On a narrow map (the Garage's buttons sit top right) a
## long one drops its "from ... to ..." so it doesn't run under them.
func _title(font: Font) -> String:
	var drive: int = GameState.trips_done.get(_trip.id, 0) + 1
	var tail := " · drive %d" % drive if drive > 1 else ""
	var from: String = _trip.from
	var to: String = _trip.to
	# The drive you're on may be part of the trip, or the trip backwards.
	if _trip.id == GameState.trip_id:
		from = GameState.drive_start_stop().name
		to = GameState.drive_end_stop().name
	var title: String = "%s · %s to %s" % [_trip.name, from, to] + tail
	if zoomable and _title_width(font, title) > _area.x - _buttons_width() - 34.0:
		title = _trip.name + tail
	return title


## How wide the buttons at the top right are, in map units (they grow
## with the map, so this hardly changes as the window does).
func _buttons_width() -> float:
	return _zoom_buttons.size.x / _k if _zoom_buttons else 0.0


## The buttons' text and size grow with the map, like its names do, so a
## big window doesn't have tiny buttons and a small one isn't crowded.
func _fit_buttons() -> void:
	if is_equal_approx(_zoom_buttons.get_meta("k", 0.0), _k):
		return
	_zoom_buttons.set_meta("k", _k)
	var font_size := roundi(BUTTON_FONT * _k)
	_zoom_buttons.add_theme_constant_override("separation", roundi(4 * _k))
	for button in _zoom_buttons.get_children():
		var base: Vector2 = button.get_meta("base_min", button.custom_minimum_size)
		button.set_meta("base_min", base)
		button.custom_minimum_size = base * _k
		button.add_theme_font_size_override("font_size", font_size)
	_zoom_buttons.reset_size()


func _title_width(font: Font, title: String) -> float:
	return _text_size(font, title, 16).x + 56.0


## What a road's sign says: "I-15" -> "15", "UT 12" -> "12", and a road
## known by its name by its initials ("Blue Ridge Parkway" -> "BRP").
## The road a leg (to `stop`) mostly takes: the one at its middle ("" if none).
static func main_road(stop: Dictionary) -> String:
	var best := ""
	var nearest := 2.0
	for road in stop.get("roads", []):
		if absf(road[1] - 0.5) < nearest:
			nearest = absf(road[1] - 0.5)
			best = road[0]
	return best


static func road_sign_text(road: String) -> String:
	if road.begins_with("I-"):
		return road.trim_prefix("I-")
	if road.contains("66"):
		return "66"
	var words := road.split(" ")
	if words.size() == 2 and _is_route_number(words[1]):
		return words[1]
	return "".join(Array(words).map(func(word: String): return word.left(1)))


## What kind of sign a road has: interstate, us (a US highway), state (a
## state route's oval), bundes (a German Bundesstraße's yellow plate), local
## (a German state road's white plate) or name (a brown sign, for parkways
## and historic roads).
static func road_sign_kind(road: String) -> String:
	if road.begins_with("I-"):
		return "interstate"
	if road.begins_with("B ") and road.trim_prefix("B ").is_valid_int():
		return "bundes"
	if (road.begins_with("St ") or road.begins_with("L ")) and road.get_slice(" ", 1).is_valid_int():
		return "local"
	if road.begins_with("US ") and road.trim_prefix("US ").is_valid_int():
		return "us"
	var words := road.split(" ")
	if words.size() == 2 and words[0].length() == 2 and words[0] == words[0].to_upper() and _is_route_number(words[1]):
		return "state"
	return "name"


## A route's number, maybe with a letter after it, as in MA 1A.
static func _is_route_number(text: String) -> bool:
	return text.is_valid_int() or (text.length() > 1 and text.left(-1).is_valid_int() and text.right(1) == text.right(1).to_upper())


func _road_sign_box(font: Font, road: String, at: Vector2) -> Rect2:
	var dims := Vector2(maxf(13.0, _text_size(font, road_sign_text(road), 7).x + 6.0), 13.0)
	return Rect2(at - dims / 2.0, dims)


## A road's number on its own kind of sign, like on a real road map.
func _draw_road_sign(font: Font, road: String, box: Rect2) -> void:
	var kind := road_sign_kind(road)
	var ink := Color.WHITE if kind in ["interstate", "name"] else Color.BLACK
	var p := box.position
	var w := box.size.x
	var h := box.size.y
	var edge := _fine(1.0)
	if kind == "interstate" or kind == "us":
		var shape := PackedVector2Array([p, p + Vector2(w * 0.5, h * 0.08), p + Vector2(w, 0), p + Vector2(w, h * 0.55),
				p + Vector2(w * 0.5, h), p + Vector2(0, h * 0.55)])
		_c.draw_colored_polygon(shape, SIGN if kind == "interstate" else Color.WHITE)
		if kind == "interstate":
			_c.draw_colored_polygon(PackedVector2Array([p, p + Vector2(w * 0.5, h * 0.08), p + Vector2(w, 0),
					p + Vector2(w, h * 0.22), p + Vector2(0, h * 0.22)]), Color("d6404c"))
		shape.append(shape[0])
		_c.draw_polyline(shape, Color.WHITE if kind == "interstate" else Color.BLACK, edge, true)
	elif kind == "state":
		# An oval: a circle squashed sideways (the map is drawn _k times bigger).
		_c.draw_set_transform(box.get_center() * _k, 0.0, Vector2(_k * w / h, _k))
		_c.draw_circle(Vector2.ZERO, h * 0.5, Color.WHITE, true, -1.0, true)
		_c.draw_circle(Vector2.ZERO, h * 0.5, Color.BLACK, false, edge * h / w, true)
		_c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(_k, _k))
	elif kind == "bundes" or kind == "local":
		var plate := StyleBoxFlat.new()
		plate.bg_color = BUNDES_YELLOW if kind == "bundes" else Color.WHITE
		plate.border_color = Color.BLACK
		plate.set_border_width_all(1)
		plate.set_corner_radius_all(1)
		_c.draw_style_box(plate, box)
	else:
		var sign := StyleBoxFlat.new()
		sign.bg_color = Color("6e4a2c")
		sign.border_color = Color.WHITE
		sign.set_border_width_all(1)
		sign.set_corner_radius_all(2)
		_c.draw_style_box(sign, box)
	_text(font, Vector2(p.x, p.y + 1.0 + font.get_ascent(roundi(7 * _k)) / _k), road_sign_text(road),
			HORIZONTAL_ALIGNMENT_CENTER, w, 7, ink)


## A little road sign with the trip's number (a Route 66 shield).
func _draw_shield(at: Vector2, scale := 1.0) -> void:
	var shape := PackedVector2Array()
	for p in [Vector2(0, 2), Vector2(8, 0), Vector2(15, 3), Vector2(22, 0), Vector2(30, 2), Vector2(30, 18),
			Vector2(24, 27), Vector2(15, 32), Vector2(6, 27), Vector2(0, 18)]:
		shape.append(at + p * scale)
	_c.draw_colored_polygon(shape, Color.WHITE)
	shape.append(shape[0])
	_c.draw_polyline(shape, INK, 2.0 * scale if scale >= 1.0 else 1.0, true)
	if scale >= 1.0:
		_c.draw_rect(Rect2(at + Vector2(3, 5), Vector2(24, 4)), INK)
	var number: String = _trip.get("shield", "66")
	var font_size := int((15 if number.length() <= 2 else 11) * scale) + (2 if scale < 1.0 else 0)
	_text(get_theme_default_font(), at + Vector2(0, 26 if number.length() <= 2 else 24) * scale, number,
			HORIZONTAL_ALIGNMENT_CENTER, 30 * scale, font_size, INK)


# --- Geography ------------------------------------------------------------------

func _draw_geography(_font: Font) -> void:
	var shapes := _shapes()
	if terrain_on():
		_draw_terrain_geography(shapes)
		_draw_ferries()
		return
	for piece in shapes.sea:
		_c.draw_colored_polygon(piece, WATER)
	for piece in shapes.land:
		_c.draw_colored_polygon(piece, NEIGHBOUR_LAND)
	for state in shapes.states:
		for piece in state[1]:
			_c.draw_colored_polygon(piece, state[0])
	for park in shapes.parks:
		for piece in park[1]:
			_c.draw_colored_polygon(piece, Color(PARK, 0.4 * _fade(PARKS_FROM)))
			_c.draw_polyline(_closed(piece), Color(PARK_TEXT, 0.5 * _fade(PARKS_FROM)), _fine(0.8), true)
	for piece in shapes.lakes:
		_c.draw_colored_polygon(piece, WATER)
	for line in shapes.borders:
		_c.draw_polyline(line, BORDER, _fine(1.0), true)
	for line in shapes.coasts:
		_c.draw_polyline(line, COAST, _fine(1.25), true)
	# Interstates, drawn as a light road with darker edges.
	for road in shapes.highways:
		_c.draw_polyline(road[1], Color(HIGHWAY, 0.85 * _fade(HIGHWAYS_FROM)), _fine(2.4), true)
	for road in shapes.highways:
		_c.draw_polyline(road[1], Color(HIGHWAY_FILL, _fade(HIGHWAYS_FROM)), _fine(1.0), true)
	# The big rivers in full; the rest thinner and paler, so the map isn't a tangle.
	for river in shapes.rivers:
		if river[0] >= 1.5:
			_c.draw_polyline(river[1], RIVER, _fine(river[0] * 0.8), true)
		else:
			_c.draw_polyline(river[1], Color(RIVER, 0.55), _fine(0.7), true)
	_draw_ferries()

	# Relief: mountains, hills and desert plants.
	for peak in MapGeo.PEAKS:
		var at := _place(peak[0], peak[1])
		if not _inside(at, 7.0):
			continue
		_c.draw_colored_polygon(PackedVector2Array([at + Vector2(-6, 3), at + Vector2(0, -5), at + Vector2(6, 3)]),
				RELIEF.lerp(PAPER, 0.45))
		_c.draw_colored_polygon(PackedVector2Array([at + Vector2(-2, -2), at + Vector2(0, -5), at + Vector2(2, -2)]),
				SNOW)
		_c.draw_polyline(PackedVector2Array([at + Vector2(-6, 3), at + Vector2(0, -5), at + Vector2(6, 3)]), RELIEF, 1.0, true)
		_taken.append(Rect2(at - Vector2(6, 5), Vector2(12, 8)))
	for hill in MapGeo.HILLS:
		var at := _place(hill[0], hill[1])
		if not _inside(at, 12.0):
			continue
		_c.draw_arc(at, 5.0, PI, TAU, 12, RELIEF, 1.0, true)
		_c.draw_arc(at + Vector2(7, 2), 4.0, PI, TAU, 12, RELIEF, 1.0, true)
		_taken.append(Rect2(at - Vector2(5, 5), Vector2(16, 7)))
	for spot in MapGeo.DESERT:
		var at := _place(spot[0], spot[1])
		if not _inside(at, 6.0):
			continue
		_c.draw_line(at + Vector2(0, -5), at + Vector2(0, 3), CACTUS, 2.0, true)
		_c.draw_polyline(PackedVector2Array([at + Vector2(-3, -3), at + Vector2(-3, -1), at + Vector2(0, -1)]), CACTUS, 1.5, true)
		_c.draw_polyline(PackedVector2Array([at + Vector2(3, -4), at + Vector2(3, -2), at + Vector2(0, -2)]), CACTUS, 1.5, true)
		_taken.append(Rect2(at - Vector2(4, 5), Vector2(8, 9)))



## Whether the map's drawn in the Terrain style.
func terrain_on() -> bool:
	return GameState.settings.get("terrain_map", false) and _terrain_textures_for().size() > 0


## The terrain pictures for this trip, coarsest first: the whole country,
## then the trip's own.
func _terrain_textures_for() -> Array:
	if _terrain_places.is_empty():
		var file := FileAccess.open(TERRAIN_DATA, FileAccess.READ)
		var parsed = JSON.parse_string(file.get_as_text()) if file else null
		_terrain_places = parsed if parsed is Dictionary else {}
	var found := []
	var wanted := ["us", _trip.get("id", "")]
	# Let go of another trip's picture (about 5 MB of video memory each).
	for name in _terrain_textures.keys():
		if not name.trim_suffix("_snow") in wanted:
			_terrain_textures.erase(name)
	for name in wanted:
		if not _terrain_places.has(name):
			continue
		if not _terrain_textures.has(name):
			var path := "res://art/terrain/%s.jpg" % name
			_terrain_textures[name] = load(path) if ResourceLoader.exists(path) else null
			var snow := "res://art/terrain/%s_snow.png" % name
			_terrain_textures[name + "_snow"] = load(snow) if ResourceLoader.exists(snow) else null
		if _terrain_textures[name]:
			found.append([_terrain_textures[name], _terrain_places[name], _terrain_textures.get(name + "_snow")])
	return found


## The land from above, on a layer of its own behind the map (so it can be
## drawn smoothly; the map's own drawing is pixel-sharp).
func _draw_terrain() -> void:
	if not _terrain_layer:
		_terrain_layer = Control.new()
		_terrain_layer.show_behind_parent = true
		_terrain_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_terrain_layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_terrain_layer.draw.connect(_draw_terrain_layer)
		add_child(_terrain_layer, false, Node.INTERNAL_MODE_FRONT)
		_cloud_layer = Control.new()
		_cloud_layer.show_behind_parent = true
		_cloud_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cloud_layer.draw.connect(_draw_clouds)
		add_child(_cloud_layer, false, Node.INTERNAL_MODE_FRONT)
	_terrain_layer.size = size
	_terrain_layer.queue_redraw()
	_cloud_layer.size = size
	_read_weather()
	_cloud_layer.queue_redraw()
	set_process(terrain_on() and CLOUDS[_weather][0] > 0)


func _draw_terrain_layer() -> void:
	if not terrain_on():
		return
	var layer := _terrain_layer
	layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2(_k, _k))
	var view := Rect2(Vector2(2, 2), _area - Vector2(4, 4))
	var night := _night
	var tint := Color.WHITE.lerp(TERRAIN_NIGHT, night)
	layer.draw_rect(view, terrain_water())
	for each in _terrain_textures_for():
		var texture: Texture2D = each[0]
		var box: Array = each[1]  # [west, east, north, south]
		var top_left := _place(box[2], box[0])
		var whole := Rect2(top_left, _place(box[3], box[1]) - top_left)
		var shown := whole.intersection(view)
		if shown.size.x <= 0.0 or shown.size.y <= 0.0:
			continue
		var scale := texture.get_size() / whole.size
		layer.draw_texture_rect_region(texture, shown, Rect2((shown.position - whole.position) * scale, shown.size * scale), tint)
		var snow: Texture2D = each[2] if each.size() > 2 else null
		if snow and _winter > 0.0:
			scale = snow.get_size() / whole.size
			layer.draw_texture_rect_region(snow, shown, Rect2((shown.position - whole.position) * scale, shown.size * scale),
					Color(tint, _winter))
	if night > 0.05:
		_draw_city_lights(layer, view, night)


## The weather where the buddy is, for the clouds and the winter snow.
func _read_weather() -> void:
	var on: bool = GameState.settings.get("weather", true)
	var date := Scenery.date_now()
	_winter = Scenery.WINTER.get(date.month, 0.0) if on else 0.0
	_weather = Scenery.weather(GameState.current_stop().get("region", ""), Scenery.hour(), date) if on else "clear"
	if not CLOUDS.has(_weather):
		_weather = "clear"


func _process(_delta: float) -> void:
	if _cloud_layer and is_visible_in_tree():
		_cloud_layer.queue_redraw()


## The clouds, in the trip's own longitude and latitude (so they stay over
## the land as the map's dragged), drifting east and round again; each a
## few soft puffs with a shadow on the land below.
func _draw_clouds() -> void:
	if not terrain_on():
		return
	var kind: Array = CLOUDS[_weather]
	if kind[0] == 0:
		return
	var layer := _cloud_layer
	layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2(_k, _k))
	var view := Rect2(Vector2(2, 2), _area - Vector2(4, 4))
	var bounds: Array = _trip.get("bounds", [-125.0, -66.0, 49.0, 25.0])  # [west, east, north, south]
	var west: float = bounds[0] - 1.0
	var wide: float = bounds[1] - bounds[0] + 2.0
	var tint := Color.WHITE.lerp(TERRAIN_NIGHT, _night)
	var colour: Color = kind[1] * Color(tint, 1.0)
	var shadow := Color(0.1, 0.12, 0.2, colour.a * 0.18)
	var time := Time.get_ticks_msec() / 1000.0
	var seed := hash(_trip.get("id", ""))
	for i in kind[0]:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed + i * 7919
		var lat := rng.randf_range(bounds[3] - 0.5, bounds[2] + 0.5)
		var lon := west + fposmod(rng.randf() * wide + time * CLOUD_DRIFT * rng.randf_range(0.7, 1.3), wide)
		var at := _place(lat, lon)
		var size := rng.randf_range(9.0, 18.0) * sqrt(_zoom) * (1.3 if _weather in ["rain", "storm", "snow"] else 1.0)
		if not view.grow(size * 2.0).has_point(at):
			continue
		var puffs: Array[Rect2] = []
		for j in 6:
			var puff := at + Vector2(rng.randf_range(-1.5, 1.5), rng.randf_range(-0.55, 0.55)) * size
			var r := size * rng.randf_range(0.7, 1.15)
			puffs.append(Rect2(puff - Vector2(r, r), Vector2(r, r) * 2.0))
		for box in puffs:
			layer.draw_texture_rect(_cloud_puff(), Rect2(box.position + Vector2(size * 0.4, size * 0.55), box.size), false, shadow)
		for box in puffs:
			layer.draw_texture_rect(_cloud_puff(), box, false, colour)


static func _cloud_puff() -> GradientTexture2D:
	if _puff == null:
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.75), Color(1, 1, 1, 0)])
		_puff = GradientTexture2D.new()
		_puff.gradient = gradient
		_puff.fill = GradientTexture2D.FILL_RADIAL
		_puff.fill_from = Vector2(0.5, 0.5)
		_puff.fill_to = Vector2(1.0, 0.5)
		_puff.width = 64
		_puff.height = 64
	return _puff


## The sea and lakes on the terrain map, darker at night.
func terrain_water() -> Color:
	return TERRAIN_WATER * Color.WHITE.lerp(TERRAIN_NIGHT_WATER, _night)


## How dark the terrain map is, 0 (day) to 1 (night).
static func night_level() -> float:
	return Scenery.darkness(Scenery.hour())


## A warm glow over each town at night, bigger for bigger towns.
func _draw_city_lights(layer: CanvasItem, view: Rect2, night: float) -> void:
	var smallest := LIGHTS_FROM / _zoom
	var glow := Color(CITY_LIGHT, 0.0)
	for town in MapShapes.TOWNS:
		if town[2] < smallest:
			break
		var at := _place(town[1][0], town[1][1])
		if not view.grow(-2.0).has_point(at):
			continue
		var size := clampf(sqrt(town[2]) / 220.0, 0.8, 9.0) * sqrt(_zoom)
		for ring in [[size * 2.6, 0.12], [size * 1.6, 0.2], [size, 0.4]]:
			glow.a = ring[1] * night
			layer.draw_circle(at, ring[0], glow, true, -1.0, true)
		layer.draw_circle(at, maxf(0.6, size * 0.35), Color(1.0, 0.95, 0.8, 0.9 * night), true, -1.0, true)


## The map's lines over the terrain: lakes sharper than the picture's, state
## lines in white, the coast, parks, interstates and rivers.
func _draw_terrain_geography(shapes: Dictionary) -> void:
	for park in shapes.parks:
		for piece in park[1]:
			_c.draw_colored_polygon(piece, Color(PARK, 0.25 * _fade(PARKS_FROM)))
			_c.draw_polyline(_closed(piece), Color(PARK_TEXT, 0.6 * _fade(PARKS_FROM)), _fine(0.8), true)
	for piece in shapes.lakes:
		_c.draw_colored_polygon(piece, terrain_water())
	for line in shapes.borders:
		_c.draw_polyline(line, Color(INK, 0.35), _fine(1.8), true)
		_c.draw_polyline(line, TERRAIN_BORDER, _fine(1.0), true)
	for line in shapes.coasts:
		_c.draw_polyline(line, Color(COAST, 0.6), _fine(0.8), true)
	for road in shapes.highways:
		_c.draw_polyline(road[1], Color(HIGHWAY, 0.7 * _fade(HIGHWAYS_FROM)), _fine(2.4), true)
	for road in shapes.highways:
		_c.draw_polyline(road[1], Color(HIGHWAY_FILL, _fade(HIGHWAYS_FROM)), _fine(1.0), true)
	for river in shapes.rivers:
		if river[0] >= 1.5:
			_c.draw_polyline(river[1], Color(RIVER, 0.85), _fine(river[0] * 0.7), true)
		else:
			_c.draw_polyline(river[1], Color(RIVER, 0.5), _fine(0.6), true)


## Room for each sight's star, kept before the stops are named so their
## names go around it. A star can shift a little off a mountain or cactus.
func _reserve_sights() -> Array:
	var kept := []
	var stop_names := {}
	for stop in _stops:
		stop_names[stop.name] = true
	for sight in MapGeo.LANDMARKS:
		# A sight that's one of the trip's own stops is already on the map.
		if not _relevant(sight[1], 2.5) or stop_names.has(sight[0]):
			continue
		var at := _place(sight[1][0], sight[1][1])
		for nudge in [Vector2.ZERO, Vector2(6, 0), Vector2(-6, 0), Vector2(0, 6), Vector2(0, -6)]:
			var mark := Rect2(at + nudge - Vector2(5, 5), Vector2(10, 10))
			if _fits(mark, false):
				_taken.append(mark)
				kept.append([sight[0], at + nudge, mark, sight])
				break
	return kept


## A stop's name comes before a sight's star: if the name has nowhere to go
## but over stars, the first spot that only stars are in is cleared of them
## (and those sights are left off the map).
func _make_room(font: Font, text: String, font_size: int, spots: Array, sights: Array, force := false) -> void:
	var dims := _text_size(font, text, font_size)
	# Ring by ring out from the stop (_around gives 8 spots a ring): a spot
	# near the stop with only stars in it beats a clear one further off. Next
	# to the first ring go spots half a step round from it, which often miss
	# a neighbouring stop's dot.
	var rings := []
	for ring in range(0, spots.size(), 8):
		rings.append(spots.slice(ring, ring + 8))
	if spots.size() >= 4:
		var up := Vector2(0, dims.y * 0.6)
		var along := Vector2(dims.x * 0.3, 0)
		rings.insert(1, [spots[2] + up, spots[3] + up, spots[2] - up, spots[3] - up,
				spots[0] + along, spots[0] - along, spots[1] + along, spots[1] - along])
	for ring_spots in rings:
		var clear = null
		for at in ring_spots:
			if _fits(Rect2(at - dims / 2.0, dims).grow(1.0), false):
				clear = at
				break
		if clear != null:
			spots.clear()
			spots.append(clear)
			return
		for at in ring_spots:
			var box := Rect2(at - dims / 2.0, dims).grow(1.0)
			var in_the_way := sights.filter(func(sight): return sight[2].intersects(box))
			if in_the_way.is_empty():
				continue
			for sight in in_the_way:
				_taken.erase(sight[2])
			if _fits(box, false):
				for sight in in_the_way:
					sights.erase(sight)
				# Put the name in this spot, not a clear one earlier in the list.
				spots.clear()
				spots.append(at)
				return
			for sight in in_the_way:
				_taken.append(sight[2])
	if not force:
		return
	# No spot is clear even without the stars: the name will go where it
	# covers least, so judge that without the stars, and clear the stars there.
	var least := INF
	var best := []
	for at in spots:
		var box := Rect2(at - dims / 2.0, dims).grow(1.0)
		var in_the_way := sights.filter(func(sight): return sight[2].intersects(box))
		for sight in in_the_way:
			_taken.erase(sight[2])
		var cover := _cover(box)
		for sight in in_the_way:
			_taken.append(sight[2])
		if cover < least:
			least = cover
			best = in_the_way
	for sight in best:
		_taken.erase(sight[2])
		sights.erase(sight)


## Sights' names, each right beside its star; a sight whose name doesn't
## fit is left off the map, star and all.
func _label_sights(font: Font, sights: Array) -> void:
	for sight in sights:
		if _place_label(font, sight[0], 8, LANDMARK, _around(font, sight[0], 8, sight[1], 6.0, [0.0]), false, false, true):
			_draw_star(sight[1], 4.0)
			_hotspots.append({rect = Rect2(sight[1] - Vector2(7, 7), Vector2(14, 14)), sight = sight[3]})
		else:
			_taken.erase(sight[2])


## Names on the map, most important first: the states on the road, water,
## landmarks, cities, then the neighbouring states. They keep off the road.
func _draw_geography_labels(font: Font) -> void:
	# Zoomed in, cities come before the names of areas, which can move.
	if _zoom >= STOP_NAMES_FROM:
		_label_cities(font)
	var neighbours := []
	for state in MapShapes.STATES:
		if not MapGeo.STATE_LABELS.has(state.name):
			continue
		if _route_states.has(state.name):
			# A state the trip goes through always gets its name, in the
			# least crowded spot if the road and sights fill it.
			_label_state(font, state.name, 11, Color(INK, 0.45))
		else:
			neighbours.append(state.name)
	for sea in _trip.seas:
		_map_label(font, sea[0], 9, WATER_TEXT, sea[1])
	_map_label(font, "Lake\nMichigan", 9, WATER_TEXT, MapGeo.LAKE_LABEL)
	for lake in MapGeo.LAKE_LABELS:
		_map_label(font, lake[0], 8, WATER_TEXT, lake[1])
	for river in MapGeo.RIVER_LABELS:
		_map_label(font, river[0], 9, WATER_TEXT, river[1])
	var shapes := _shapes()
	var parks_named := {}
	for park in shapes.parks:
		if not parks_named.has(park[0]):
			parks_named[park[0]] = true
			_map_label(font, park[0], 8, PARK_TEXT, [_middle(park[1])])
	if _zoom >= RIVER_NAMES_FROM:
		_label_rivers(font, shapes.rivers)
	for place in MapGeo.PLACES:
		if _relevant(place[1], 3.0):
			_map_label(font, place[0], 9, RELIEF.darkened(0.3), place[1], [8.0, 16.0])
	if _zoom >= SUMMITS_FROM:
		for summit in MapShapes.SUMMITS:
			_label_summit(font, summit)
	if _zoom < STOP_NAMES_FROM:
		_label_cities(font)
	_label_towns(font)
	if _zoom >= HIGHWAY_NAMES_FROM:
		_label_highways(font, shapes.highways)
	for name in neighbours:
		_label_state(font, name, 10, Color(INK, 0.28))


## Cities near the road, for bearings; each only if its name fits next to it.
func _label_cities(font: Font) -> void:
	for city in MapGeo.CITIES:
		if not _relevant(city[1], 3.0):
			continue
		var at := _place(city[1][0], city[1][1])
		var dot := Rect2(at - Vector2(3, 3), Vector2(6, 6))
		if not _fits(dot, true):
			continue
		if _place_label(font, city[0], 9, Color(INK, 0.55), _around(font, city[0], 9, at, 3.0, [0.0]), true, false, _zoom > 1.0):
			_c.draw_circle(at, 2.5, Color(INK, 0.5), true, -1.0, true)
			_taken.append(dot)


## The middle of the biggest of some pieces of a shape.
func _middle(pieces: Array) -> Vector2:
	var best: PackedVector2Array = pieces[0]
	var best_size := 0.0
	for piece in pieces:
		var piece_bounds := Rect2(piece[0], Vector2.ZERO)
		for p in piece:
			piece_bounds = piece_bounds.expand(p)
		if piece_bounds.get_area() > best_size:
			best_size = piece_bounds.get_area()
			best = piece
	var bounds := Rect2(best[0], Vector2.ZERO)
	for p in best:
		bounds = bounds.expand(p)
	return bounds.get_center()


## Zoomed in, every river in view gets its name, at the middle of its
## longest stretch on show (the big ones are already named).
func _label_rivers(font: Font, rivers: Array) -> void:
	var longest := {}
	for river in rivers:
		var line: PackedVector2Array = river[1]
		var length := 0.0
		for i in line.size() - 1:
			length += line[i].distance_to(line[i + 1])
		if length > 60.0 and length > longest.get(river[2], [0.0])[0] and not "Fork" in river[2]:
			longest[river[2]] = [length, line]
	for name in longest:
		var label: String = name if name.begins_with("Rio") else name + " R."
		if _labelled.has(label):
			continue  # the big rivers are often named already
		var line: PackedVector2Array = longest[name][1]
		_map_label(font, label, 8, WATER_TEXT, [line[line.size() / 2]])


## A named mountain, with its height, if there's room.
func _label_summit(font: Font, summit: Array) -> void:
	var at := _place(summit[1][0], summit[1][1])
	if not _inside(at, 8.0):
		return
	var mark := Rect2(at - Vector2(5, 6), Vector2(10, 8))
	if not _fits(mark, false):
		return
	_taken.append(mark)
	var text := "%s\n%s ft" % [summit[0], _thousands(summit[2])]
	if _place_label(font, text, 8, RELIEF.darkened(0.45), _around(font, text, 8, at, 5.0, [0.0]), true):
		var tip := PackedVector2Array([at + Vector2(-5, 2), at + Vector2(0, -6), at + Vector2(5, 2)])
		_c.draw_colored_polygon(tip, RELIEF.darkened(0.2))
		_c.draw_colored_polygon(PackedVector2Array([at + Vector2(-2, -3), at + Vector2(0, -6), at + Vector2(2, -3)]), SNOW)
	else:
		_taken.erase(mark)


func _thousands(number: int) -> String:
	var text := str(number)
	var out := ""
	while text.length() > 3:
		out = "," + text.right(3) + out
		text = text.left(text.length() - 3)
	return text + out


## Zoomed in, towns appear, the bigger ones first, smaller ones the further
## in you go. Places already on the map aren't named twice.
func _label_towns(font: Font) -> void:
	var smallest := INF
	for step in TOWNS_FROM:
		if _zoom >= step[0]:
			smallest = step[1]
	if smallest == INF:
		return
	var named := {}
	for stop in _stops:
		named[stop.name] = true
	for city in MapGeo.CITIES:
		named[city[0]] = true
	for town in MapShapes.TOWNS:
		if town[2] < smallest:
			break
		if named.has(town[0]):
			continue
		var at := _place(town[1][0], town[1][1])
		if not _inside(at, 4.0):
			continue
		var dot := Rect2(at - Vector2(2.5, 2.5), Vector2(5, 5))
		if not _fits(dot, true):
			continue
		var font_size := 9 if town[2] >= 100000 else 8
		if _place_label(font, town[0], font_size, Color(INK, 0.6), _around(font, town[0], font_size, at, 3.0, [0.0]), true, false, true):
			_c.draw_circle(at, 2.0 if town[2] >= 100000 else 1.5, Color(INK, 0.55), true, -1.0, true)
			_taken.append(dot)
			named[town[0]] = true
	# Zoomed right in, the little towns the road goes through.
	var least := INF
	for step in ROUTE_TOWNS_FROM:
		if _zoom >= step[0]:
			least = step[1]
	if least == INF:
		return
	var towns := MapShapes.route_towns()
	var spots := _route_town_spots()
	# The part of the map on show, before zooming and moving, to skip the
	# thousands of towns out of view cheaply.
	var pad := 6.0 + 4.0
	var view := Rect2((Vector2(pad, pad) - _pan) / _zoom, (_area - Vector2(pad, pad) * 2.0) / _zoom)
	for i in towns.size():
		var town: Array = towns[i]
		if town[4] < least:
			break
		if not view.has_point(spots[i]) or named.has(town[0]):
			continue
		var at := spots[i] * _zoom + _pan
		if not _inside(at, 4.0):
			continue
		# These towns are on the road, so their dots can be too.
		var dot := Rect2(at - Vector2(2, 2), Vector2(4, 4))
		if not _fits(dot, false):
			continue
		if _place_label(font, town[0], 7, Color(INK, 0.55), _around(font, town[0], 7, at, 2.5, [0.0]), true, false, true):
			_c.draw_circle(at, 1.2, Color(INK, 0.5), true, -1.0, true)
			_taken.append(dot)
			named[town[0]] = true


## Where each of MapShapes.route_towns() is, before zooming and moving;
## worked out once for each size of map and trip.
func _route_town_spots() -> PackedVector2Array:
	if _town_spots_for != [_area, _trip.get("id")]:
		_town_spots_for = [_area, _trip.get("id")]
		_town_spots.clear()
		for town in MapShapes.route_towns():
			_town_spots.append(_base(town[1], town[2]))
	return _town_spots


## Interstate numbers on little blue signs, a few for each road on show.
func _label_highways(font: Font, roads: Array) -> void:
	var done := {}
	for road in roads:
		var line: PackedVector2Array = road[1]
		var length := 0.0
		for i in line.size() - 1:
			length += line[i].distance_to(line[i + 1])
		if length < 50.0 or done.get(road[0], 0) >= 3:
			continue
		var text: String = road[0].trim_prefix("I-")
		var dims := _text_size(font, text, 8) + Vector2(6, 0)
		var at := line[line.size() / 2]
		var sign := Rect2(at - dims / 2.0, dims)
		if not _fits(sign.grow(1.0), false):
			continue
		_taken.append(sign.grow(2.0))
		var box := StyleBoxFlat.new()
		box.bg_color = SIGN
		box.border_color = Color.WHITE
		box.set_border_width_all(1)
		box.set_corner_radius_all(3)
		_c.draw_style_box(box, sign)
		_text(font, Vector2(sign.position.x, sign.position.y + font.get_ascent(roundi(8 * _k)) / _k), text,
				HORIZONTAL_ALIGNMENT_CENTER, dims.x, 8, Color.WHITE)
		done[road[0]] = done.get(road[0], 0) + 1


## Where to name a state: its usual spot, or, zoomed in with that spot out
## of view, the middle of the part of the state that's showing.
func _state_label_spot(name: String) -> Array:
	var spot: Array = MapGeo.STATE_LABELS[name]
	if _zoom == 1.0 or _inside(_place(spot[0], spot[1]), 20.0):
		return spot
	for i in MapShapes.STATES.size():
		if MapShapes.STATES[i].name == name:
			var pieces: Array = _shapes().states[i][1]
			if pieces.is_empty():
				return spot
			var bounds := Rect2(pieces[0][0], Vector2.ZERO)
			for piece in pieces:
				for p in piece:
					bounds = bounds.expand(p)
			return [bounds.get_center()]
	return spot


## A state's name: at its usual spot if that's clear, or moved round within
## the state (never over into the next one) to where it covers nothing, or,
## if the road and the sights fill the state, wherever in it covers least:
## every state on the map gets its name.
func _label_state(font: Font, name: String, font_size: int, color: Color) -> void:
	var pieces := []
	for i in MapShapes.STATES.size():
		if MapShapes.STATES[i].name == name:
			pieces = _shapes().states[i][1]
			break
	var spot := _state_label_spot(name)
	var at: Vector2 = spot[0] if spot.size() == 1 else _place(spot[0], spot[1])
	var half := _text_size(font, name, font_size) / 2.0
	var spots := []
	for radius in [0.0, 8.0, 16.0, 24.0, 32.0, 42.0, 52.0, 64.0, 78.0]:
		var count := 1 if radius == 0.0 else 12
		for i in count:
			var angle := TAU * i / count - PI / 2.0
			var p := at + Vector2(cos(angle) * radius * 1.6, sin(angle) * radius)
			if _label_in_state(p, half, pieces):
				spots.append(p)
	if spots.is_empty():
		return
	_place_label(font, name, font_size, color, spots, true, true)


## Whether a name centred at `at`, `half` its size each way, lies within
## the state's outline (`pieces`, in map units) and on the visible map.
func _label_in_state(at: Vector2, half: Vector2, pieces: Array) -> bool:
	if not _inside(at, maxf(half.x, half.y)):
		return false
	# Clear of the compass in the bottom right corner.
	if Rect2(at - half, half * 2.0).intersects(Rect2(_area - Vector2(42, 50), Vector2(36, 44))):
		return false
	for corner in [at, at - half, at + half, at + Vector2(half.x, -half.y), at + Vector2(-half.x, half.y)]:
		var within := false
		for piece in pieces:
			if Geometry2D.is_point_in_polygon(corner, piece):
				within = true
				break
		if not within:
			return false
	return true


## A little five-pointed star for a sight.
func _draw_star(at: Vector2, radius: float) -> void:
	var points := PackedVector2Array()
	for i in 10:
		var angle := -PI / 2.0 + i * PI / 5.0
		points.append(at + Vector2(cos(angle), sin(angle)) * (radius if i % 2 == 0 else radius * 0.45))
	_c.draw_colored_polygon(points, LANDMARK_FILL)
	points.append(points[0])
	_c.draw_polyline(points, LANDMARK, 1.0, true)


## A name for an area at [lat, lon]: there if there's room, or moved out
## a little further at a time until it finds some.
## `where` can also be [a map position] already worked out.
## `radii` are how far it may move from its spot to find room: a region's
## name is left off rather than drift far away from what it names.
func _map_label(font: Font, text: String, font_size: int, color: Color, where: Array,
		radii := [10.0, 20.0, 30.0, 42.0], force := false) -> void:
	var at: Vector2 = where[0] if where.size() == 1 else _place(where[0], where[1])
	var spots := [at]
	for radius in radii:
		for i in 8:
			var angle := TAU * i / 8.0 - PI / 2.0
			spots.append(at + Vector2(cos(angle) * radius * 1.6, sin(angle) * radius))
	_place_label(font, text, font_size, color, spots, true, force)


## Centres for a label right next to a point: above, below, right, left,
## the corners, then the same again a step further out.
func _around(font: Font, text: String, font_size: int, at: Vector2, gap: float, steps := [0.0, 12.0, 26.0]) -> Array:
	var half := _text_size(font, text, font_size) / 2.0
	var spots := []
	for step in steps:
		var g: float = gap + step
		spots.append_array([at + Vector2(0, -half.y - g), at + Vector2(0, half.y + g), at + Vector2(half.x + g, 0),
				at - Vector2(half.x + g, 0), at + Vector2(half.x, -half.y - g), at + Vector2(-half.x, half.y + g),
				at + Vector2(-half.x, -half.y - g), at + Vector2(half.x, half.y + g)])
	return spots


## Draws a label at the first of `spots` (centres) where it covers nothing
## already taken, and takes that space. With `force`, it goes in the least
## bad spot rather than being left out. Returns whether it was drawn.
func _place_label(font: Font, text: String, font_size: int, color: Color, spots: Array, avoid_road := true,
		force := false, outlined := false) -> bool:
	var dims := _text_size(font, text, font_size)
	var chosen = null
	for at in spots:
		if _fits(Rect2(at - dims / 2.0, dims).grow(1.0), avoid_road):
			chosen = at
			break
	if chosen == null:
		if not force:
			return false
		# Nowhere is clear: take the spot that covers the least.
		var least := INF
		for at in spots:
			var cover := _cover(Rect2(at - dims / 2.0, dims).grow(1.0))
			if cover < least:
				least = cover
				chosen = at
		if chosen == null:
			return false  # the map isn't laid out yet
	var box := Rect2(chosen - dims / 2.0, dims)
	_taken.append(box.grow(3.0))
	_labelled[text] = true
	var line_height := font.get_height(roundi(font_size * _k)) / _k
	var lines := text.split("\n")
	for i in lines.size():
		var baseline := Vector2(box.position.x, box.position.y + i * line_height + font.get_ascent(roundi(font_size * _k)) / _k)
		if outlined or terrain_on():
			_text(font, baseline, lines[i], HORIZONTAL_ALIGNMENT_CENTER, dims.x, font_size,
					PAPER if outlined else Color(PAPER, 0.6), 4 if outlined else 3)
		_text(font, baseline, lines[i], HORIZONTAL_ALIGNMENT_CENTER, dims.x, font_size, color)
	return true


func _text_size(font: Font, text: String, font_size: int) -> Vector2:
	if _text_sizes_k != _k:
		_text_sizes_k = _k
		_text_sizes.clear()
	if not _text_sizes.has(font_size):
		_text_sizes[font_size] = {}
	var known: Dictionary = _text_sizes[font_size]
	if not known.has(text):
		known[text] = _measure(font, text, font_size)
	return known[text]


func _measure(font: Font, text: String, font_size: int) -> Vector2:
	var width := 0.0
	var lines := text.split("\n")
	var real_size := roundi(font_size * _k)
	for line in lines:
		width = maxf(width, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, real_size).x / _k)
	return Vector2(ceilf(width), font.get_height(real_size) / _k * lines.size())


## Text at a map position, drawn at its real size on screen rather than
## scaled up with the rest of the map, so it stays sharp. With `outline`,
## draws only the outline that keeps it readable over the map.
func _text(font: Font, at: Vector2, text: String, align: HorizontalAlignment, width: float, font_size: int,
		color: Color, outline := 0) -> void:
	_c.draw_set_transform(Vector2.ZERO)
	var real_size := roundi(font_size * _k)
	var spot := (at * _k).round()
	var span := width * _k if width > 0.0 else -1.0
	if outline > 0:
		_c.draw_string_outline(font, spot, text, align, span, real_size, roundi(outline * _k), color)
	else:
		_c.draw_string(font, spot, text, align, span, real_size, color)
	_c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(_k, _k))


## How much of what's already on the map a box would cover (off the map counts a lot).
func _cover(box: Rect2) -> float:
	if _area.x < 20.0 or _area.y < 20.0:
		return INF
	var map := Rect2(Vector2(6, 6), _area - Vector2(12, 12))
	var total := (box.get_area() - map.intersection(box).get_area()) * 10.0
	total += _taken.cover(box) + _road_boxes.cover(box) * 0.5
	# You're drawn on top of everything, so a name under you can't be read.
	total += _buddy_box.intersection(box).get_area() * 20.0
	return total


## Whether a box is on the map and clear of everything taken (and the road).
func _fits(box: Rect2, avoid_road: bool) -> bool:
	if _area.x < 20.0 or _area.y < 20.0 or not Rect2(Vector2(6, 6), _area - Vector2(12, 12)).encloses(box):
		return false
	return not _taken.hits(box) and not (avoid_road and _road_boxes.hits(box))


## How far a kind of detail that starts at zoom `from` has faded in.
func _fade(from: float) -> float:
	return clampf((_zoom - from) / 0.4, 0.0, 1.0)


## A line width that grows only half as fast as the map, so lines on a big
## map stay fine.
func _fine(width: float) -> float:
	return width * (1.0 + (_k - 1.0) * 0.5) / _k


## The map's shapes, worked out from MapShapes for the map's current size and
## kept until it changes: everything clipped to the paper, ready to draw.
func _shapes() -> Dictionary:
	var view := [_area, _zoom, _pan]
	if _shape_cache.get("view") == view:
		return _shape_cache
	var base := _base_shapes()
	var move := Transform2D(0.0, Vector2(_zoom, _zoom), 0.0, _pan)
	var clip := _paper_clip()
	var edge := _inset(clip, 1.0)
	var seen := Rect2(Vector2.ZERO, _area)
	var cache := {view = view, sea = [], land = [], states = [], lakes = [], borders = [], coasts = [], rivers = [],
			parks = [], highways = []}
	# Only what's in view is clipped: each shape carries its bounds.
	var shown := func(shape: Array) -> bool: return (move * shape[1]).intersects(seen)
	for shape in base.sea + base.land:
		if shown.call(shape):
			cache["sea" if shape[2] == "sea" else "land"].append_array(
					_drawable(Geometry2D.intersect_polygons(move * shape[0], clip)))
	for state in base.states:
		var pieces := []
		for shape in state[1]:
			if shown.call(shape):
				var outline: PackedVector2Array = move * shape[0]
				pieces.append_array(_drawable(Geometry2D.intersect_polygons(outline, clip)))
				cache.borders.append_array(Geometry2D.intersect_polyline_with_polygon(_closed(outline), clip))
		cache.states.append([state[0], pieces])
	for shape in base.lakes:
		if shown.call(shape):
			var outline: PackedVector2Array = move * shape[0]
			cache.lakes.append_array(_drawable(Geometry2D.intersect_polygons(outline, clip)))
			cache.coasts.append_array(Geometry2D.intersect_polyline_with_polygon(_closed(outline), edge))
	for shape in base.coasts:
		if shown.call(shape):
			cache.coasts.append_array(Geometry2D.intersect_polyline_with_polygon(move * shape[0], edge))
	for shape in base.rivers:
		if shown.call(shape):
			for line in Geometry2D.intersect_polyline_with_polygon(move * shape[0], clip):
				cache.rivers.append([shape[2][0], line, shape[2][1]])
	# Detail that only shows zoomed in: national parks and interstates.
	if _zoom >= PARKS_FROM:
		for shape in base.parks:
			if shown.call(shape):
				var pieces := _drawable(Geometry2D.intersect_polygons(move * shape[0], clip))
				if not pieces.is_empty():
					cache.parks.append([shape[2], pieces])
	if _zoom >= HIGHWAYS_FROM:
		for shape in base.highways:
			if shown.call(shape):
				for line in Geometry2D.intersect_polyline_with_polygon(move * shape[0], clip):
					cache.highways.append([shape[2], line])
	# Big rivers first, so the small ones don't draw over them.
	cache.rivers.sort_custom(func(a, b): return a[0] < b[0])
	_shape_cache = cache
	return cache


## Every shape placed for the whole-trip view at the map's size, with its
## bounds: [points, bounds, extra]. Kept until the map's size changes.
func _base_shapes() -> Dictionary:
	if _base_cache.get("area") == _area:
		return _base_cache
	# MapShapes' lines are flat: longitude, latitude, longitude, latitude, ...
	var shape := func(points: PackedFloat32Array, extra) -> Array:
		var placed := PackedVector2Array()
		placed.resize(points.size() / 2)
		for i in placed.size():
			placed[i] = _base(points[i * 2 + 1], points[i * 2])
		var bounds := Rect2(placed[0], Vector2.ZERO)
		for p in placed:
			bounds = bounds.expand(p)
		return [placed, bounds, extra]
	var box: Array = MapShapes.BOX
	# The sea runs on west of the map data, out into the Pacific.
	var cache := {area = _area, sea = [shape.call(PackedFloat32Array([-180.0, box[1], box[2], box[1], box[2], box[3],
			-180.0, box[3]]), "sea")], land = [], states = [], lakes = [], coasts = [], rivers = []}
	for ring in MapShapes.LAND:
		cache.land.append(shape.call(ring, "land"))
	for state in MapShapes.STATES:
		var color: Color = LAND_TINTS[state.tint]
		if not _route_states.has(state.name):
			color = color.lerp(NEIGHBOUR_LAND, 0.45)
		cache.states.append([color, state.parts.map(func(part): return shape.call(part, null))])
	for lake in MapShapes.LAKES:
		cache.lakes.append(shape.call(lake.points, null))
	for coast in MapShapes.COASTS:
		cache.coasts.append(shape.call(coast, null))
	for river in MapShapes.RIVERS:
		cache.rivers.append(shape.call(river.points, [river.width, river.name]))
	cache.parks = MapShapes.PARKS.map(func(park): return shape.call(park.points, park.name))
	cache.highways = MapShapes.HIGHWAYS.map(func(road): return shape.call(road.points, road.name))
	_base_cache = cache
	return cache


## The pieces that can be filled: slivers left by clipping to the paper's
## edge can't be, and are dropped.
func _drawable(pieces: Array) -> Array:
	return pieces.filter(func(piece): return piece.size() >= 3 and not Geometry2D.triangulate_polygon(piece).is_empty())


func _closed(points: PackedVector2Array) -> PackedVector2Array:
	var out := points.duplicate()
	out.append(points[0])
	return out


## The paper's inside, with its corners cut so nothing pokes past them.
func _paper_clip() -> PackedVector2Array:
	return _inset(PackedVector2Array([Vector2(0, 0), Vector2(_area.x, 0), Vector2(_area.x, _area.y),
			Vector2(0, _area.y)]), 3.0)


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
	_c.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -14), at + Vector2(5, 0), at + Vector2(-5, 0)]), ROAD)
	_c.draw_colored_polygon(PackedVector2Array([at + Vector2(0, 14), at + Vector2(5, 0), at + Vector2(-5, 0)]),
			Color(INK, 0.5))
	_text(get_theme_default_font(), at + Vector2(-10, -16), "N", HORIZONTAL_ALIGNMENT_CENTER, 20, 12, INK)


## The top 32 rows of the buddy (head and shoulders), drawn with the paint
## shader so their skin, hair and clothes colours show.
## Boxes on the map, filed by the squares of a grid they touch, so asking
## whether a label would cover any of them only looks at those nearby: zoomed
## in there are thousands, and each label tries a dozen spots.
class Boxes:
	const CELL := 32.0
	var _boxes: Array[Rect2] = []
	var _live := PackedByteArray()
	var _cells := {}  # Vector2i -> [index into _boxes, ...]
	## The last query each box was counted in, so one in several squares
	## counts once.
	var _seen := PackedInt32Array()
	var _query := 0

	func append(box: Rect2) -> void:
		var index := _boxes.size()
		_boxes.append(box)
		_live.append(1)
		_seen.append(0)
		for cell in _cells_of(box):
			if not _cells.has(cell):
				_cells[cell] = []
			_cells[cell].append(index)

	func erase(box: Rect2) -> void:
		for i in _boxes.size():
			if _live[i] and _boxes[i] == box:
				_live[i] = 0
				return

	func clear() -> void:
		_boxes.clear()
		_live.clear()
		_seen.clear()
		_cells.clear()

	func size() -> int:
		return _boxes.size()

	## Whether `box` overlaps any of them.
	func hits(box: Rect2) -> bool:
		for cell in _cells_of(box):
			for i in _cells.get(cell, []):
				if _live[i] and _boxes[i].intersects(box):
					return true
		return false

	## How much of them `box` covers, in all.
	func cover(box: Rect2) -> float:
		_query += 1
		var total := 0.0
		for cell in _cells_of(box):
			for i in _cells.get(cell, []):
				if _live[i] and _seen[i] != _query:
					_seen[i] = _query
					total += _boxes[i].intersection(box).get_area()
		return total

	func _cells_of(box: Rect2) -> Array[Vector2i]:
		var cells: Array[Vector2i] = []
		var from := Vector2i((box.position / CELL).floor())
		var to := Vector2i((box.end / CELL).floor())
		for x in range(from.x, to.x + 1):
			for y in range(from.y, to.y + 1):
				cells.append(Vector2i(x, y))
		return cells


## The ring round you on the map, pulsing.
class Pulse extends Control:
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_delta: float) -> void:
		if is_visible_in_tree():
			queue_redraw()

	func _draw() -> void:
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 250.0)
		draw_arc(Vector2.ZERO, 10.0 + pulse * 4.0, 0, TAU, 48, Color(ROAD, 0.7 - pulse * 0.5), 2.0, true)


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
