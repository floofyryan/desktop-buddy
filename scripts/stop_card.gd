class_name StopCard
extends Window
## A little card that pops up on the desktop beside the buddy when you reach a
## stop on the trip: the postcard (at the big stops) or what there is to see,
## what you unlocked, the road sign of the road on from here, and the next
## stop and how far it is. It never takes the keyboard's focus, so typing
## carries on, and it fades away by itself (click it to close it sooner;
## it waits while the mouse is over it).

const SHOW_FOR := 9.0  ## seconds
const FADE := 0.4
const GAP := 6  ## screen px between the card and the buddy
const WIDTH := 300  ## the card's width, before scaling up for the screen
const PADDING := 12
const INNER := WIDTH - 2 * PADDING - 4  ## the width inside the panel's border and padding
const SHOW_TRIP_END_FOR := 20.0  ## seconds: the end of a trip has more to read

## The "Choose another trip" button on the card at the end of a trip.
signal choose_trip

var _timer := 0.0
var _hovered := false
var _panel: PanelContainer
var _summary := ""
var _trip_end := false
var _list: VBoxContainer
var _souvenir_at := 0  ## where in the list a souvenir picked up here goes
var _buddy_rect := Rect2i()
var _screen := 0
var _shown := 0.0  ## seconds since it popped up


func _init() -> void:
	borderless = true
	transparent = true
	transparent_bg = true
	always_on_top = true
	unfocusable = true
	unresizable = true
	visible = false
	title = "Stop"
	theme = UiTheme.make()


func _ready() -> void:
	mouse_entered.connect(func(): _hovered = true)
	mouse_exited.connect(func(): _hovered = false)


## Whether it's showing the end of a trip (which other stops don't replace).
func showing_trip_end() -> bool:
	return visible and _trip_end


## What the card says, as plain text (for the tests).
func summary() -> String:
	return _summary


## Fills the card for `stop`, reached with `rewards` unlocked. `next_trip` is
## the trip that starts next when `stop` ends one, and `recap` how the trip
## went (GameState.trip_recap).
func fill(stop: Dictionary, rewards: Array, next_trip := {}, recap := {}) -> void:
	if _panel:
		_panel.queue_free()
	_panel = PanelContainer.new()
	_panel.custom_minimum_size.x = WIDTH
	_panel.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			_timer = minf(_timer, FADE))
	add_child(_panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, PADDING)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(margin)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(list)
	var lines: Array[String] = []

	var trip := Route.trip_of(stop)
	# The end of a trip, or of a trip of your own part-way along it.
	var trip_end := not next_trip.is_empty()
	var own: bool = trip.id == GameState.trip_id and GameState.ends_drive(stop)
	var heading := ("End of %s!" % (GameState.drive_name() if own else trip.name)) if trip_end else Route.label(stop)
	list.add_child(_label(heading, 18, UiTheme.GOLD, true))
	list.add_child(_label("Mile %s of %s" % [Fmt.with_commas(stop.miles), trip.name], 13, UiTheme.DIM_TEXT))
	lines.append_array([heading, trip.name])

	var postcard := "res://art/postcards/%s.png" % stop.id
	if stop.get("major", false) and ResourceLoader.exists(postcard):
		var picture := TextureRect.new()
		picture.texture = load(postcard)
		picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		picture.custom_minimum_size = Vector2(INNER, INNER * 0.625)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		list.add_child(picture)
		list.add_child(_label("A postcard for your album!", 13, UiTheme.DIM_TEXT))
	list.add_child(_label(stop.sight, 14, UiTheme.TEXT))
	lines.append(stop.sight)

	if trip_end and not recap.is_empty():
		list.add_child(HSeparator.new())
		list.add_child(_label("Your trip", 14, UiTheme.GREEN, true))
		var miles := Fmt.with_commas(recap.miles)
		var facts := ["%s miles" % miles]
		if recap.days == 1:
			facts[0] = "%s miles in 1 day" % miles
		elif recap.days > 1:
			facts[0] = "%s miles in %d days" % [miles, recap.days]
		facts.append("%d of %d postcards" % recap.postcards)
		if recap.souvenirs[1] > 0:
			facts.append("%d of %d souvenirs" % recap.souvenirs)
		var text := " · ".join(facts)
		list.add_child(_label(text, 14, UiTheme.TEXT))
		lines.append(text)

	if not rewards.is_empty():
		list.add_child(HSeparator.new())
		list.add_child(_label("Unlocked", 14, UiTheme.GREEN, true))
		for item in rewards:
			list.add_child(_reward_row(item))
			lines.append(str(item.get("name", "")))
	_list = list
	_souvenir_at = list.get_child_count()

	list.add_child(HSeparator.new())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	list.add_child(row)
	var next_line: String
	var road: String
	if trip_end and not next_trip.is_empty():
		next_line = "Next: %s" % (GameState.next_drive_text() if next_trip.id == GameState.upcoming_trip().id
				else "%s, from %s to %s" % [next_trip.name, next_trip.from, next_trip.to])
		road = next_trip.stops[1].get("roads", [[""]])[0][0] if next_trip.stops.size() > 1 else ""
	else:
		var next := Route.next_stop(trip, Route.feet_at(stop))
		# The road ahead is the leg into the next stop; driving backwards,
		# it's the leg into this one, the other way.
		var leg := next
		if trip.id == GameState.trip_id and GameState.drive_back:
			var index: int = trip.stops.find(stop)
			next = trip.stops[maxi(index - 1, 0)]
			leg = stop
		next_line = "Next stop: %s, %s miles" % [Route.label(next), Fmt.with_commas(absi(next.miles - stop.miles))]
		var roads: Array = leg.get("roads", [[""]])
		road = (roads[-1] if leg == stop else roads[0])[0]
	if road != "":
		var sign := RoadSign.new()
		sign.road = road
		row.add_child(sign)
		lines.append(road)
	var next_label := _label(next_line, 14, UiTheme.TEXT,
			false, INNER - (row.get_child(0).get_combined_minimum_size().x + 10.0 if road != "" else 0.0))
	row.add_child(next_label)
	lines.append(next_line)
	_trip_end = trip_end and not next_trip.is_empty()
	if _trip_end:
		var choose := Button.new()
		choose.text = "Choose another trip"
		choose.focus_mode = Control.FOCUS_NONE
		choose.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		choose.pressed.connect(func():
			choose_trip.emit()
			_timer = minf(_timer, FADE))
		list.add_child(choose)
		lines.append(choose.text)
	list.add_child(_label("Click to close", 11, Color(UiTheme.DIM_TEXT, 0.7)))
	_summary = "\n".join(lines)


## Fills the card with just a souvenir picked up on the road (between stops).
func fill_souvenir(souvenir: Dictionary) -> void:
	if _panel:
		_panel.queue_free()
	_panel = PanelContainer.new()
	_panel.custom_minimum_size.x = WIDTH
	_panel.gui_input.connect(_on_panel_input)
	add_child(_panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, PADDING)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(margin)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 6)
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(_list)
	_summary = ""
	_trip_end = false
	_souvenir_at = 0
	_list.add_child(_label("Click to close", 11, Color(UiTheme.DIM_TEXT, 0.7)))
	add_souvenir(souvenir, false)


## Adds a souvenir picked up here to the card: its picture, name and story.
## `divide` puts a line above it (on a stop's card).
func add_souvenir(souvenir: Dictionary, divide := true) -> void:
	if _list == null:
		return
	var section := VBoxContainer.new()
	section.add_theme_constant_override("separation", 6)
	section.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if divide:
		section.add_child(HSeparator.new())
	section.add_child(_label("A souvenir from %s!" % souvenir.place, 14, UiTheme.GREEN, true))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	section.add_child(row)
	var picture := TextureRect.new()
	picture.texture = Souvenirs.texture(souvenir.id)
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.custom_minimum_size = Vector2(64, 64)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(picture)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 2)
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(words)
	words.add_child(_label(souvenir.name, 15, UiTheme.GOLD, true, INNER - 74.0))
	words.add_child(_label(souvenir.desc, 13, UiTheme.TEXT, false, INNER - 74.0))
	_list.add_child(section)
	_list.move_child(section, _souvenir_at)
	_souvenir_at += 1
	_summary += ("\n" if _summary != "" else "") + "Souvenir: " + souvenir.name
	if visible:
		_timer = maxf(_timer, SHOW_FOR)
		_place()


func _on_panel_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_timer = minf(_timer, FADE)


## Shows the card next to `buddy_rect` (the buddy's window, in screen px):
## above it, or below if there's no room.
func pop_up(buddy_rect: Rect2i, screen: int) -> void:
	_buddy_rect = buddy_rect
	_screen = screen
	_place()
	_timer = SHOW_TRIP_END_FOR if _trip_end else SHOW_FOR
	_shown = 0.0
	_panel.modulate.a = 0.0
	show()


## Sizes the card and puts it by the buddy.
func _place() -> void:
	var scale := UiTheme.ui_scale(_screen)
	content_scale_factor = scale
	var card_size := Vector2i((_panel.get_combined_minimum_size() * scale).ceil())
	size = card_size
	var usable := DisplayServer.screen_get_usable_rect(_screen)
	var at := Vector2i(_buddy_rect.get_center().x - card_size.x / 2, _buddy_rect.position.y - card_size.y - GAP)
	if at.y < usable.position.y:
		at.y = _buddy_rect.end.y + GAP
	at.x = clampi(at.x, usable.position.x, usable.end.x - card_size.x)
	at.y = clampi(at.y, usable.position.y, usable.end.y - card_size.y)
	position = at


func _process(delta: float) -> void:
	if not visible:
		return
	if not _hovered or _timer <= FADE:
		_timer -= delta
	_shown += delta
	_panel.modulate.a = clampf(minf(_shown / FADE, _timer / FADE), 0.0, 1.0)
	if _timer <= 0.0:
		hide()


## A label that wraps at `width` (wrapping labels need a width to know how
## tall they are before the card is laid out).
func _label(text: String, font_size: int, color: Color, bold := false, width := float(INNER)) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = width
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if bold:
		label.add_theme_font_override("font", UiTheme.FONT_BOLD)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


## One unlocked thing: a swatch of a paint's colour, a picture of anything
## else that has one, and its name.
func _reward_row(item: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if item.has("color"):
		var swatch := ColorRect.new()
		swatch.color = Color(item.color)
		swatch.custom_minimum_size = Vector2(16, 16)
		swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(swatch)
	else:
		row.add_child(_label("★", 14, UiTheme.GOLD, false, 16.0))
	var text: String = item.get("name", "")
	if item.has("script"):
		text += " (a new vehicle!)"
	row.add_child(_label(text, 14, UiTheme.TEXT, false, INNER - 24.0))
	return row


## A road's sign, as on the big map: a blue interstate shield, a white US
## highway shield, a state route's oval, a German road's number plate, or a
## brown sign for a named road.
class RoadSign extends Control:
	var road := ""

	func _get_minimum_size() -> Vector2:
		var font := get_theme_default_font()
		var width := font.get_string_size(TripMap.road_sign_text(road), HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		return Vector2(maxf(30.0, width + 12.0), 30.0)

	func _draw() -> void:
		var kind := TripMap.road_sign_kind(road)
		var w := size.x
		var h := 30.0
		var ink := Color.WHITE if kind in ["interstate", "name"] else Color.BLACK
		match kind:
			"interstate", "us":
				var shape := PackedVector2Array([Vector2(0, 0), Vector2(w * 0.5, h * 0.08), Vector2(w, 0),
						Vector2(w, h * 0.55), Vector2(w * 0.5, h), Vector2(0, h * 0.55)])
				draw_colored_polygon(shape, TripMap.SIGN if kind == "interstate" else Color.WHITE)
				if kind == "interstate":
					draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(w * 0.5, h * 0.08), Vector2(w, 0),
							Vector2(w, h * 0.22), Vector2(0, h * 0.22)]), Color("d6404c"))
				shape.append(shape[0])
				draw_polyline(shape, Color.WHITE if kind == "interstate" else Color.BLACK, 1.5, true)
			"state":
				draw_set_transform(Vector2(w, h) / 2.0, 0.0, Vector2(w / h, 1.0))
				draw_circle(Vector2.ZERO, h * 0.5, Color.WHITE, true, -1.0, true)
				draw_circle(Vector2.ZERO, h * 0.5, Color.BLACK, false, 1.5 * h / w, true)
				draw_set_transform(Vector2.ZERO)
			"bundes", "local":
				var plate := StyleBoxFlat.new()
				plate.bg_color = TripMap.BUNDES_YELLOW if kind == "bundes" else Color.WHITE
				plate.border_color = Color.BLACK
				plate.set_border_width_all(2)
				plate.set_corner_radius_all(2)
				draw_style_box(plate, Rect2(Vector2.ZERO, Vector2(w, h)))
			_:
				var sign := StyleBoxFlat.new()
				sign.bg_color = Color("6e4a2c")
				sign.border_color = Color.WHITE
				sign.set_border_width_all(2)
				sign.set_corner_radius_all(3)
				draw_style_box(sign, Rect2(Vector2.ZERO, Vector2(w, h)))
		var font := get_theme_default_font()
		draw_string(font, Vector2(0, h * (0.62 if kind in ["interstate", "us"] else 0.68)),
				TripMap.road_sign_text(road), HORIZONTAL_ALIGNMENT_CENTER, w, 13, ink)
