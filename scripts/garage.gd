extends Window
## The road-trip planner and wardrobe: see the trip map and what each stop
## unlocks, equip vehicles, outfits and paint, and check achievements and
## typing stats. Built in code so the whole UI
## lives in one readable file.

const PILOT_IDLE := preload("res://art/pilot_idle.png")
## Previews are shown at a whole-number scale so pixels stay square; this
## box fits every sprite at 2x.
## Vehicle previews: 3x for most vehicles (the dragon is 80 image pixels wide).
const PREVIEW_SIZE := Vector2(240, 144)
## Character previews: the 32x44 buddy at 4x, with room above for crowns.
const PILOT_PREVIEW_SIZE := Vector2(160, 188)
const PAINT_SHADER := preload("res://scripts/paint.gdshader")
const DONE_COLOR := UiTheme.GREEN

var _trip_label: Label
var _summary_label: Label
var _status_label: Label
var _stats_labels := {}
var _chart: DayChart
## Every row that needs refreshing when the trip or the loadout change.
var _item_rows: Array = []  # {button, slot, id}
var _engine_rows: Array = []  # {button, level}
var _achievement_rows: Array = []  # {achievement, status, progress}
var _stop_rows: Array = []  # {stop, status, bar}
var _paint_previews: Array[ShaderMaterial] = []  # tinted with the equipped paint
var _look_rows := {}  # part -> Label showing the chosen option
var _swatches: Array = []  # {button, key, index}
var _blush_toggle: CheckButton


func _init() -> void:
	title = "Garage"
	theme = UiTheme.make()
	size = Vector2i(640, 680)
	min_size = Vector2i(420, 420)
	visible = false
	close_requested.connect(hide)


func _ready() -> void:
	_build_ui()
	_refresh_look()
	GameState.feet_changed.connect(_refresh)
	GameState.loadout_changed.connect(_refresh)
	GameState.look_changed.connect(_refresh_look)
	GameState.achievement_unlocked.connect(func(_a): _refresh())
	GameState.settings_changed.connect(_refresh)
	KeyCounter.connection_changed.connect(func(_c): _refresh())
	_refresh()


func _process(_delta: float) -> void:
	if visible and GameState.equipped("paint").color == "rainbow":
		_update_paint_previews()


func open() -> void:
	_refresh()
	show()
	move_to_center()
	grab_focus()


# --- Layout -------------------------------------------------------------------

func _build_ui() -> void:
	var background := Panel.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 12)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 6)
	margin.add_child(layout)

	_trip_label = Label.new()
	_trip_label.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_trip_label.add_theme_font_size_override("font_size", 30)
	_trip_label.add_theme_color_override("font_color", UiTheme.GOLD)
	_trip_label.add_theme_color_override("font_outline_color", UiTheme.OUTLINE)
	_trip_label.add_theme_constant_override("outline_size", 6)
	layout.add_child(_trip_label)
	_summary_label = Label.new()
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(_summary_label)
	_status_label = _dim_label("")
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(_status_label)

	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(tabs)
	_build_trip_tab(_add_tab(tabs, "Trip"))
	_build_character_tab(_add_tab(tabs, "Character"))
	_build_outfit_tab(_add_tab(tabs, "Outfit"))
	_build_vehicle_tab(_add_tab(tabs, "Vehicles"))
	_build_achievements_tab(_add_tab(tabs, "Achievements"))
	_build_stats_tab(_add_tab(tabs, "Stats"))

	var footer := HBoxContainer.new()
	layout.add_child(footer)
	if OS.has_feature("editor"):
		var cheat := Button.new()
		cheat.text = "+10 miles (debug)"
		cheat.pressed.connect(GameState.add_feet.bind(10 * Route.FEET_PER_MILE))
		footer.add_child(cheat)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)
	var quit := Button.new()
	quit.text = "Quit Desktop Buddy"
	quit.pressed.connect(func():
		GameState.save_game()
		get_tree().quit())
	footer.add_child(quit)


func _build_trip_tab(list: VBoxContainer) -> void:
	var map := TripMap.new()
	map.custom_minimum_size = Vector2(0, 250)
	list.add_child(map)
	_add_heading(list, "Stops")
	for stop in Route.STOPS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		list.add_child(row)
		var text := VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(text)
		var name_label := Label.new()
		name_label.text = "%s · mile %s" % [Route.label(stop), with_commas(stop.miles)]
		text.add_child(name_label)
		var details: String = stop.sight
		if not stop.rewards.is_empty():
			details += " · Unlocks: " + ", ".join(stop.rewards.map(func(id): return Catalog.find_any(id).name))
		var detail_label := _dim_label(details)
		detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.add_child(detail_label)
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 8)
		bar.add_theme_stylebox_override("background", UiTheme._box(UiTheme.BACKGROUND, 0, 4))
		bar.add_theme_stylebox_override("fill", UiTheme._box(UiTheme.GOLD, 0, 4))
		text.add_child(bar)
		var status := Label.new()
		status.custom_minimum_size = Vector2(110, 0)
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		status.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(status)
		list.add_child(HSeparator.new())
		_stop_rows.append({stop = stop, status = status, bar = bar})


func _build_character_tab(list: VBoxContainer) -> void:
	var hint := _dim_label("Make your buddy your own. Everything here is free.")
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(hint)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 16)
	list.add_child(columns)

	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 8)
	columns.add_child(left)
	var preview := PilotPreview.new()
	preview.zoom = 5
	preview.custom_minimum_size = Vector2(32, 44) * 5 + Vector2(16, 16)
	left.add_child(_card(preview))
	var shuffle := Button.new()
	shuffle.text = "Randomize"
	shuffle.pressed.connect(func(): GameState.replace_look(Look.random()))
	left.add_child(shuffle)
	var reset := Button.new()
	reset.text = "Reset"
	reset.pressed.connect(func(): GameState.replace_look(Look.DEFAULT))
	left.add_child(reset)

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 4)
	columns.add_child(right)
	right.add_child(_dim_label("Skin"))
	right.add_child(_swatch_grid("skin", Look.SKIN_TONES, 9))
	right.add_child(_dim_label("Hair colour"))
	right.add_child(_swatch_grid("hair_color", Look.HAIR_COLORS, 7))
	right.add_child(HSeparator.new())
	for part in ["hair", "eyes", "brows", "mouth", "beard", "glasses"]:
		right.add_child(_part_picker(part))
	_blush_toggle = CheckButton.new()
	_blush_toggle.text = "Rosy cheeks"
	_blush_toggle.toggled.connect(func(on): GameState.set_look("blush", on))
	right.add_child(_blush_toggle)


func _swatch_grid(key: String, colors: Array, columns: int) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	for i in colors.size():
		var button := Button.new()
		button.custom_minimum_size = Vector2(28, 28)
		button.tooltip_text = "Colour %d" % (i + 1)
		button.pressed.connect(GameState.set_look.bind(key, i))
		grid.add_child(button)
		_swatches.append({button = button, key = key, index = i, color = Color(colors[i])})
	return grid


func _part_picker(part: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var label := _dim_label(part.capitalize())
	label.custom_minimum_size = Vector2(70, 0)
	row.add_child(label)
	var back := Button.new()
	back.text = "<"
	back.custom_minimum_size = Vector2(34, 0)
	back.pressed.connect(_step_part.bind(part, -1))
	row.add_child(back)
	var value := Label.new()
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(value)
	var next := Button.new()
	next.text = ">"
	next.custom_minimum_size = Vector2(34, 0)
	next.pressed.connect(_step_part.bind(part, 1))
	row.add_child(next)
	_look_rows[part] = value
	return row


func _step_part(part: String, direction: int) -> void:
	var ids: Array = Look.PARTS[part].keys()
	var i := ids.find(GameState.look[part])
	GameState.set_look(part, ids[posmod(i + direction, ids.size())])


func _refresh_look() -> void:
	var look := GameState.look
	for part in _look_rows:
		_look_rows[part].text = Look.PARTS[part][look[part]]
	for swatch in _swatches:
		var chosen: bool = look[swatch.key] == swatch.index
		var box := UiTheme._box(swatch.color, 4 if chosen else 2, 6)
		box.border_color = UiTheme.GOLD if chosen else UiTheme.OUTLINE
		for state in ["normal", "hover", "pressed", "focus"]:
			swatch.button.add_theme_stylebox_override(state, box)
	if _blush_toggle:
		_blush_toggle.set_pressed_no_signal(look.blush)


func _build_outfit_tab(list: VBoxContainer) -> void:
	_add_heading(list, "Hats")
	for item in Catalog.HATS:
		_add_item_row(list, "hat", item, _pilot_layers(item))
	_add_heading(list, "Clothes")
	var hint := _dim_label("Clothes marked \"any colour\" come in the colour you pick here:")
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(hint)
	list.add_child(_swatch_grid("clothes", Look.CLOTHES_COLORS, 14))
	for item in Catalog.SUITS:
		_add_item_row(list, "suit", item, _pilot_layers(item))
	_add_heading(list, "Extras")
	for item in Catalog.EXTRAS:
		_add_item_row(list, "extra", item, _pilot_layers(item))


func _build_vehicle_tab(list: VBoxContainer) -> void:
	_add_heading(list, "Vehicles")
	var hint := _dim_label("Each key moves you as far as the best vehicle you've unlocked goes, whichever one you ride.")
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(hint)
	for item in Catalog.VEHICLES:
		var layers = _vehicle_layers(item.id, null)
		if item.id == "feet":
			layers = PilotPreview.new()
			layers.custom_minimum_size = PREVIEW_SIZE  # the same size as the vehicles
		_add_item_row(list, "vehicle", item, layers, "%s ft per key · %s" % [_number(item.feet), item.desc])

	_add_heading(list, "Paint (all vehicles)")
	for item in Catalog.PAINTS:
		var color := Color.WHITE if item.color == "rainbow" else Color(item.color)
		_add_item_row(list, "paint", item, _vehicle_layers("car", color))

	_add_heading(list, "Car decals")
	var car: Dictionary = Vehicle.load_frames("car", "front")[0]
	for item in Catalog.DECALS:
		var layers := [[car.paint, null, true], [car.lines, Color.WHITE, false]]
		if item.texture:
			layers.append([load(item.texture), Color.WHITE, false])
		_add_item_row(list, "decal", item, layers)

	_add_heading(list, "Engine (speeds up every vehicle and multiplies feet per key)")
	for level in range(1, Catalog.ENGINE_LEVELS.size()):
		var info: Dictionary = Catalog.ENGINE_LEVELS[level]
		var row := _add_row(list, info.name, "%s · %s speed and feet per key" % [GameState.unlock_hint(info.id),
				("x%.1f" % info.multiplier).trim_suffix(".0")], [])
		_engine_rows.append({button = row.button, level = level})


func _build_achievements_tab(list: VBoxContainer) -> void:
	for ach in Catalog.ACHIEVEMENTS:
		var reward: String = "+%s ft" % with_commas(ach.feet) if ach.has("feet") else Catalog.find_any(ach.item).name
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		list.add_child(row)
		var text := VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(text)
		var name_label := Label.new()
		name_label.text = ach.name
		text.add_child(name_label)
		text.add_child(_dim_label("%s · Reward: %s" % [ach.desc, reward]))
		var progress := _dim_label("")
		text.add_child(progress)
		var status := Label.new()
		status.custom_minimum_size = Vector2(70, 0)
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		status.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(status)
		list.add_child(HSeparator.new())
		_achievement_rows.append({achievement = ach, status = status, progress = progress})


func _build_stats_tab(list: VBoxContainer) -> void:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	list.add_child(grid)
	for key in ["Keys today", "Best day", "Streak", "All-time keys", "Feet per key", "Feet travelled", "Miles travelled", "Trips completed", "Top speed",
			"Throws", "Items unlocked", "Achievements"]:
		grid.add_child(_dim_label(key))
		var value := Label.new()
		grid.add_child(value)
		_stats_labels[key] = value

	_add_heading(list, "Last 14 days")
	_chart = DayChart.new()
	_chart.custom_minimum_size = Vector2(0, 200)
	list.add_child(_chart)
	list.add_child(_dim_label("Days with %d+ keys keep your streak going." % GameState.STREAK_MIN_KEYS))


func _add_tab(tabs: TabContainer, tab_name: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = tab_name
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	return list


func _add_heading(list: VBoxContainer, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", UiTheme.FONT_BOLD)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", UiTheme.GOLD)
	list.add_child(label)


func _add_item_row(list: VBoxContainer, slot: String, item: Dictionary, layers, desc := "") -> void:
	var unlock_text := "Free" if item.get("free", false) else GameState.unlock_hint(item.id)
	if item.get("tint", false):
		unlock_text += " · any colour"
	if desc:
		unlock_text += " · " + desc
	var row := _add_row(list, item.name, unlock_text, layers)
	row.button.pressed.connect(GameState.equip.bind(slot, item.id))
	_item_rows.append({button = row.button, slot = slot, id = item.id})


## layers: an Array for _make_preview, or a Control (e.g. a PilotPreview).
func _add_row(list: VBoxContainer, title_text: String, subtitle: String, layers) -> Dictionary:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	list.add_child(row)
	if layers is Control:
		if layers.custom_minimum_size == Vector2.ZERO:
			layers.custom_minimum_size = PILOT_PREVIEW_SIZE if layers is PilotPreview else PREVIEW_SIZE
		row.add_child(_card(layers))
	elif not layers.is_empty():
		row.add_child(_make_preview(layers))

	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(text)
	var name_label := Label.new()
	name_label.text = title_text
	text.add_child(name_label)
	var sub_label := _dim_label(subtitle)
	sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_child(sub_label)

	var button := Button.new()
	button.custom_minimum_size = Vector2(100, 0)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(button)
	list.add_child(HSeparator.new())
	return {button = button}


func _dim_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", UiTheme.DIM_TEXT)
	label.add_theme_font_size_override("font_size", 14)
	return label


# --- Previews -----------------------------------------------------------------

## The player's character wearing one outfit item.
func _pilot_layers(item: Dictionary) -> PilotPreview:
	var preview := PilotPreview.new()
	preview.outfit = Look.outfit_of([item])
	return preview


## Layers are [texture, colour or null for "equipped paint", is_paint].
func _vehicle_layers(vehicle_id: String, color) -> Array:
	var layers := []
	for layer in ["back", "front"]:
		var frames := Vehicle.load_frames(vehicle_id, layer)
		if frames.is_empty():
			continue
		if frames[0].paint:
			layers.append([frames[0].paint, color, color == null])
		if frames[0].lines:
			layers.append([frames[0].lines, Color.WHITE, false])
	return layers


func _card(content: Control) -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiTheme._box(UiTheme.BACKGROUND, 2, 8, 4))
	card.add_child(content)
	return card


## Stacks sprite layers on top of each other on a little card, scaled up by
## a whole number so the pixels stay crisp. Paint layers use the paint shader.
func _make_preview(layers: Array) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = PREVIEW_SIZE + Vector2(8, 8)
	card.add_theme_stylebox_override("panel", UiTheme._box(UiTheme.BACKGROUND, 2, 8))
	var stack := Control.new()
	stack.custom_minimum_size = PREVIEW_SIZE
	card.add_child(stack)
	var art_size: Vector2 = layers[0][0].get_size()
	var zoom := maxf(1.0, floorf(minf(PREVIEW_SIZE.x / art_size.x, PREVIEW_SIZE.y / art_size.y)))
	for layer in layers:
		var rect := TextureRect.new()
		rect.texture = layer[0]
		rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_SCALE
		rect.set_anchors_preset(Control.PRESET_CENTER)
		var shown := art_size * zoom
		rect.offset_left = -shown.x / 2.0
		rect.offset_top = -shown.y / 2.0
		rect.offset_right = shown.x / 2.0
		rect.offset_bottom = shown.y / 2.0
		var paint := ShaderMaterial.new()
		paint.shader = PAINT_SHADER
		rect.material = paint
		if layer.size() > 2 and layer[2] and layer[1] == null:
			_paint_previews.append(paint)
		else:
			paint.set_shader_parameter("tint", layer[1] if layer[1] != null else Color.WHITE)
		stack.add_child(rect)
	return card


func _update_paint_previews() -> void:
	var color := GameState.paint_color(Time.get_ticks_msec() / 1000.0)
	for paint in _paint_previews:
		paint.set_shader_parameter("tint", color)


# --- Refresh ------------------------------------------------------------------

func _refresh() -> void:
	if _trip_label == null:
		return
	var feet := Route.lap_feet(GameState.feet)
	var next := Route.next_stop(GameState.feet)
	_trip_label.text = "%s ft travelled" % with_commas(GameState.feet)
	var feet_left: int = Route.feet_at(next) - feet
	var summary := "Mile %s of %s · Next stop: %s in %s ft · Today: %s ft" % [miles_text(feet),
			with_commas(Route.total_miles()), Route.label(next), with_commas(feet_left),
			with_commas(GameState.today_feet())]
	if GameState.combo_tier > 0:
		summary += " · %s!" % GameState.COMBO_NAMES[GameState.combo_tier]
	_summary_label.text = summary
	if GameState.settings.paused:
		_status_label.text = "The trip is paused (right-click the buddy to set off again)."
	elif KeyCounter.connected:
		var best := GameState.best_vehicle()
		var how := "on foot" if best.id == "feet" else "with the %s" % best.name.to_lower()
		_status_label.text = "Every key you type, anywhere, moves you %s ft along Route 66 (%s). Unlock faster rides to go farther per key." % [stride_text(), how]
	else:
		_status_label.text = "Key counter isn't connected, so typing won't move you along. See README.md."

	for row in _stop_rows:
		var at: int = Route.feet_at(row.stop)
		var index := Route.STOPS.find(row.stop)
		var from: int = Route.feet_at(Route.STOPS[maxi(index - 1, 0)])
		var visited := at <= feet or (index == 0)
		row.bar.visible = row.stop.id == next.id
		row.bar.value = 100.0 * (feet - from) / maxf(1.0, at - from)
		if visited:
			row.status.text = "Visited" if index > 0 or GameState.feet > 0 else "Start"
			row.status.add_theme_color_override("font_color", DONE_COLOR)
		else:
			row.status.text = "%s mi to go" % miles_text(at - feet)
			row.status.add_theme_color_override("font_color", UiTheme.GOLD if row.stop.id == next.id else UiTheme.DIM_TEXT)

	for row in _item_rows:
		_refresh_item_button(row.button, row.slot, row.id)
	for row in _engine_rows:
		_refresh_engine_button(row.button, row.level)
	for row in _achievement_rows:
		var ach: Dictionary = row.achievement
		var goal := Catalog.goal_of(ach)
		var value := mini(GameState.stat_value(ach.stat), goal)
		var done := GameState.achievements.has(ach.id)
		row.progress.text = "%s / %s" % [with_commas(value), with_commas(goal)]
		row.status.text = "Done!" if done else "%d%%" % int(100.0 * value / goal)
		row.status.add_theme_color_override("font_color", DONE_COLOR if done else UiTheme.DIM_TEXT)
	_update_paint_previews()
	_refresh_stats()


func _refresh_item_button(button: Button, slot: String, id: String) -> void:
	if GameState.loadout[slot] == id:
		button.text = "Equipped"
		button.disabled = true
	elif GameState.owns(id):
		button.text = "Equip"
		button.disabled = false
	else:
		button.text = "Locked"
		button.disabled = true


func _refresh_engine_button(button: Button, level: int) -> void:
	button.text = "Installed" if level <= GameState.engine_level else "Locked"
	button.disabled = true


func _refresh_stats() -> void:
	var values := {
		"Keys today": with_commas(GameState.keys_today()),
		"Best day": with_commas(GameState.best_day()),
		"Streak": _days(GameState.streak()),
		"All-time keys": with_commas(GameState.total_keys),
		"Feet per key": stride_text(),
		"Feet travelled": with_commas(GameState.feet),
		"Miles travelled": miles_text(GameState.feet),
		"Trips completed": str(GameState.trips_completed()),
		"Top speed": GameState.COMBO_NAMES[GameState.stats.max_combo] if GameState.stats.max_combo > 0 else "-",
		"Throws": with_commas(GameState.stats.throws),
		"Items unlocked": str(GameState.stat_value("items_owned")),
		"Achievements": "%d / %d" % [GameState.achievements.size(), Catalog.ACHIEVEMENTS.size()],
	}
	for key in values:
		_stats_labels[key].text = values[key]
	_chart.queue_redraw()


static func _days(n: int) -> String:
	return "1 day" if n == 1 else "%d days" % n


## Your stride, e.g. "2.5" or "10".
static func stride_text() -> String:
	return _number(GameState.stride())


## 2.5 -> "2.5", 10.0 -> "10".
static func _number(value: float) -> String:
	return ("%.1f" % value).trim_suffix(".0")


## Feet as miles with one decimal place, e.g. "1,234.5".
static func miles_text(feet: int) -> String:
	var tenths := feet * 10 / Route.FEET_PER_MILE
	return "%s.%d" % [with_commas(tenths / 10), tenths % 10]


static func with_commas(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + out


## Bar chart of keys typed per day.
class DayChart extends Control:
	const DAYS := 14
	const BAR_COLOR := Color("8270b0")
	const TODAY_COLOR := UiTheme.GOLD

	func _draw() -> void:
		var font := get_theme_default_font()
		var today := GameState.today()
		var days := []
		var most := 1
		for i in DAYS:
			var day := GameState.shift_day(today, i - DAYS + 1)
			days.append(day)
			most = maxi(most, GameState.history.get(day, 0))

		var label_height := 18.0
		var slot := size.x / DAYS
		var chart_height := size.y - label_height * 2.0
		for i in DAYS:
			var keys: int = GameState.history.get(days[i], 0)
			var h := chart_height * keys / most
			var x := i * slot + slot * 0.15
			var bar := Rect2(x, label_height + chart_height - h, slot * 0.7, h)
			var color := TODAY_COLOR if i == DAYS - 1 else BAR_COLOR
			draw_rect(bar, color)
			if h >= 2.0:
				draw_rect(Rect2(bar.position, Vector2(bar.size.x, 2)), color.lightened(0.35))
			if keys > 0:
				var text := str(keys) if keys < 1000 else "%dk" % (keys / 1000)
				draw_string(font, Vector2(i * slot, bar.position.y - 4), text, HORIZONTAL_ALIGNMENT_CENTER, slot, 11)
			draw_string(font, Vector2(i * slot, size.y - 4), days[i].right(2), HORIZONTAL_ALIGNMENT_CENTER, slot, 11,
					UiTheme.DIM_TEXT)


## The player's character (with their look), optionally wearing an outfit,
## scaled up by a whole number and centred.
class PilotPreview extends Control:
	const SIZE := Vector2(32, 44)  # the pilot canvas, in image pixels
	var outfit := {}
	var zoom := 0  # 0: as big as fits

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var paint := ShaderMaterial.new()
		paint.shader = PAINT_SHADER
		material = paint
		GameState.look_changed.connect(queue_redraw)
		resized.connect(queue_redraw)

	func _draw() -> void:
		var z := zoom if zoom > 0 else maxi(1, floori(minf(size.x / SIZE.x, size.y / SIZE.y)))
		# Leave room above for crowns raised over big hair.
		var origin := ((size - SIZE * z) / 2.0 + Vector2(0, 2 * z)).floor()
		var draw := func(tex: Texture2D, at: Vector2, color: Color) -> void:
			draw_texture_rect(tex, Rect2(origin + at * Buddy.ART_RES * z, tex.get_size() * z), false, color)
		Look.draw_pilot(draw, GameState.look, PILOT_IDLE, Vector2.ZERO, Vector2.ZERO, false, outfit)
