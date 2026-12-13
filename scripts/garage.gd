extends Window
## The shop/wardrobe: spend coins on vehicles, outfits, paint and upgrades,
## and check achievements and typing stats. Built in code so the whole UI
## lives in one readable file.

const PILOT_IDLE := preload("res://art/pilot_idle.png")
## Previews are shown at a whole-number scale so pixels stay square; this
## box fits every sprite at 2x.
const PREVIEW_SIZE := Vector2(160, 88)
const PAINT_SHADER := preload("res://scripts/paint.gdshader")
const DONE_COLOR := UiTheme.GREEN

var _coins_label: Label
var _summary_label: Label
var _status_label: Label
var _stats_labels := {}
var _chart: DayChart
## Every row that needs refreshing when coins or the loadout change.
var _item_rows: Array = []  # {button, slot, id}
var _engine_rows: Array = []  # {button, level}
var _achievement_rows: Array = []  # {achievement, status, progress}
var _paint_previews: Array[ShaderMaterial] = []  # tinted with the equipped paint


func _init() -> void:
	title = "Garage"
	theme = UiTheme.make()
	size = Vector2i(560, 640)
	min_size = Vector2i(420, 420)
	visible = false
	close_requested.connect(hide)


func _ready() -> void:
	_build_ui()
	GameState.coins_changed.connect(_refresh)
	GameState.loadout_changed.connect(_refresh)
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

	_coins_label = Label.new()
	_coins_label.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_coins_label.add_theme_font_size_override("font_size", 32)
	_coins_label.add_theme_color_override("font_color", UiTheme.GOLD)
	_coins_label.add_theme_color_override("font_outline_color", UiTheme.OUTLINE)
	_coins_label.add_theme_constant_override("outline_size", 6)
	layout.add_child(_coins_label)
	_summary_label = Label.new()
	layout.add_child(_summary_label)
	_status_label = _dim_label("")
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(_status_label)

	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(tabs)
	_build_outfit_tab(_add_tab(tabs, "Outfit"))
	_build_vehicle_tab(_add_tab(tabs, "Vehicles"))
	_build_achievements_tab(_add_tab(tabs, "Achievements"))
	_build_stats_tab(_add_tab(tabs, "Stats"))

	var footer := HBoxContainer.new()
	layout.add_child(footer)
	if OS.has_feature("editor"):
		var cheat := Button.new()
		cheat.text = "+1000 coins (debug)"
		cheat.pressed.connect(GameState.add_coins.bind(1000))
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


func _build_outfit_tab(list: VBoxContainer) -> void:
	_add_heading(list, "Hats")
	for item in Catalog.HATS:
		_add_item_row(list, "hat", item, _pilot_layers(item.texture, false))
	_add_heading(list, "Suits")
	for item in Catalog.SUITS:
		_add_item_row(list, "suit", item, _pilot_layers(item.texture, false))
	_add_heading(list, "Extras")
	for item in Catalog.EXTRAS:
		_add_item_row(list, "extra", item, _pilot_layers(item.texture, item.get("behind", false)))


func _build_vehicle_tab(list: VBoxContainer) -> void:
	_add_heading(list, "Vehicles")
	for item in Catalog.VEHICLES:
		var layers := [[PILOT_IDLE, Color.WHITE, false]]
		if item.id != "feet":
			layers = _vehicle_layers(item.id, null)
		_add_item_row(list, "vehicle", item, layers, item.desc)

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

	_add_heading(list, "Engine (speeds up every vehicle)")
	for level in range(1, Catalog.ENGINE_LEVELS.size()):
		var info: Dictionary = Catalog.ENGINE_LEVELS[level]
		var row := _add_row(list, info.name, "%d coins · %s speed" % [info.price,
				("x%.1f" % info.multiplier).trim_suffix(".0")], [])
		row.button.pressed.connect(GameState.buy_engine_upgrade)
		_engine_rows.append({button = row.button, level = level})


func _build_achievements_tab(list: VBoxContainer) -> void:
	for ach in Catalog.ACHIEVEMENTS:
		var reward: String = "%s coins" % with_commas(ach.coins) if ach.has("coins") else Catalog.find_any(ach.item).name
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
	for key in ["Keys today", "Best day", "Streak", "All-time keys", "Best combo", "Throws", "Items unlocked", "Achievements"]:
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


func _add_item_row(list: VBoxContainer, slot: String, item: Dictionary, layers: Array, desc := "") -> void:
	var price_text := "Free"
	if item.price > 0:
		price_text = "%s coins" % with_commas(item.price)
	elif item.price < 0:
		price_text = "Reward: %s" % Catalog.achievement_for(item.id).get("name", "?")
	if desc:
		price_text += " · " + desc
	var row := _add_row(list, item.name, price_text, layers)
	row.button.pressed.connect(func():
		if GameState.owns(item.id):
			GameState.equip(slot, item.id)
		else:
			GameState.buy(slot, item.id))
	_item_rows.append({button = row.button, slot = slot, id = item.id})


func _add_row(list: VBoxContainer, title_text: String, subtitle: String, layers: Array) -> Dictionary:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	list.add_child(row)
	if not layers.is_empty():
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

## Layers are [texture, colour, behind] for the pilot...
func _pilot_layers(overlay_path: String, behind: bool) -> Array:
	var layers := [[PILOT_IDLE, Color.WHITE, false]]
	if overlay_path:
		var overlay := [load(overlay_path), Color.WHITE, false]
		if behind:
			layers.push_front(overlay)
		else:
			layers.append(overlay)
	return layers


## ...and [texture, colour or null for "equipped paint", is_paint] for vehicles.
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
	if _coins_label == null:
		return
	_coins_label.text = "%s coins" % with_commas(GameState.coins)
	var summary := "Today: %s keys · Streak: %s" % [with_commas(GameState.keys_today()), _days(GameState.streak())]
	if GameState.combo_tier > 0:
		summary += " · Combo x%s!" % str(GameState.COMBO_MULTIPLIERS[GameState.combo_tier]).trim_suffix(".0")
	_summary_label.text = summary
	if GameState.settings.paused:
		_status_label.text = "Typing coins are paused (right-click the buddy to resume)."
	elif KeyCounter.connected:
		_status_label.text = "Key counter is running. Type anything, anywhere, to earn coins."
	else:
		_status_label.text = "Key counter isn't connected, so typing won't earn coins. See README.md."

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
	var item := Catalog.find(slot, id)
	if GameState.loadout[slot] == id:
		button.text = "Equipped"
		button.disabled = true
	elif GameState.owns(id):
		button.text = "Equip"
		button.disabled = false
	elif item.price < 0:
		button.text = "Locked"
		button.disabled = true
	else:
		button.text = "Buy"
		button.disabled = not GameState.can_afford(item.price)


func _refresh_engine_button(button: Button, level: int) -> void:
	if not GameState.has_vehicle():
		button.text = "Need a vehicle"
		button.disabled = true
	elif level <= GameState.engine_level:
		button.text = "Installed"
		button.disabled = true
	elif level == GameState.engine_level + 1:
		button.text = "Buy"
		button.disabled = not GameState.can_afford(Catalog.ENGINE_LEVELS[level].price)
	else:
		button.text = "Locked"
		button.disabled = true


func _refresh_stats() -> void:
	var combo := str(GameState.COMBO_MULTIPLIERS[GameState.stats.max_combo]).trim_suffix(".0")
	var values := {
		"Keys today": with_commas(GameState.keys_today()),
		"Best day": with_commas(GameState.best_day()),
		"Streak": _days(GameState.streak()),
		"All-time keys": with_commas(GameState.total_keys),
		"Best combo": "x" + combo,
		"Throws": with_commas(GameState.stats.throws),
		"Items unlocked": str(GameState.owned.size()),
		"Achievements": "%d / %d" % [GameState.achievements.size(), Catalog.ACHIEVEMENTS.size()],
	}
	for key in values:
		_stats_labels[key].text = values[key]
	_chart.queue_redraw()


static func _days(n: int) -> String:
	return "1 day" if n == 1 else "%d days" % n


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
