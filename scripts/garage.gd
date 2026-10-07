extends Window
## The shop/wardrobe: spend coins on vehicles, outfits, paint and upgrades.
## Built in code so the whole UI lives in one readable file.

const PILOT_IDLE := preload("res://art/pilot_idle.png")
const CAR_PAINT := preload("res://art/car_paint.png")
const CAR_DETAILS := preload("res://art/car_details_0.png")
const PREVIEW_SIZE := Vector2(96, 66)  # 3x the 32x20 car and 16x22 pilot

var _coins_label: Label
var _status_label: Label
## Every buy/equip button with what it's for, so we can refresh them in place.
var _rows: Array = []  # {button: Button, slot: String, id: String} or {button, engine_level: int}


func _init() -> void:
	title = "Garage"
	size = Vector2i(440, 560)
	min_size = Vector2i(360, 400)
	visible = false
	close_requested.connect(hide)


func _ready() -> void:
	_build_ui()
	GameState.coins_changed.connect(_refresh)
	GameState.loadout_changed.connect(_refresh)
	KeyCounter.connection_changed.connect(func(_c): _refresh())
	_refresh()


func open() -> void:
	show()
	move_to_center()
	grab_focus()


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
	layout.add_theme_constant_override("separation", 8)
	margin.add_child(layout)

	_coins_label = Label.new()
	_coins_label.add_theme_font_size_override("font_size", 22)
	layout.add_child(_coins_label)
	_status_label = Label.new()
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.modulate = Color(1, 1, 1, 0.7)
	layout.add_child(_status_label)

	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(tabs)

	var vehicles := _add_tab(tabs, "Vehicles")
	for item in Catalog.VEHICLES:
		var preview := [[PILOT_IDLE, Color.WHITE]] if item.id == "feet" \
				else [[CAR_PAINT, Color(Catalog.PAINTS[0].color)], [CAR_DETAILS, Color.WHITE]]
		_add_item_row(vehicles, "vehicle", item, preview)

	var hats := _add_tab(tabs, "Hats")
	for item in Catalog.HATS:
		var layers := [[PILOT_IDLE, Color.WHITE]]
		if item.texture:
			layers.append([load(item.texture), Color.WHITE])
		_add_item_row(hats, "hat", item, layers)

	var suits := _add_tab(tabs, "Suits")
	for item in Catalog.SUITS:
		var layers := [[PILOT_IDLE, Color.WHITE]]
		if item.texture:
			layers.append([load(item.texture), Color.WHITE])
		_add_item_row(suits, "suit", item, layers)

	var paints := _add_tab(tabs, "Paint")
	for item in Catalog.PAINTS:
		_add_item_row(paints, "paint", item, [[CAR_PAINT, Color(item.color)], [CAR_DETAILS, Color.WHITE]])

	var upgrades := _add_tab(tabs, "Upgrades")
	for level in range(1, Catalog.ENGINE_LEVELS.size()):
		var info: Dictionary = Catalog.ENGINE_LEVELS[level]
		var button := _add_row(upgrades, info.name, "Car top speed %d → %d" % [
				Catalog.ENGINE_LEVELS[level - 1].speed, info.speed], [])
		button.pressed.connect(GameState.buy_engine_upgrade)
		_rows.append({button = button, engine_level = level})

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


func _add_tab(tabs: TabContainer, tab_name: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = tab_name
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	return list


func _add_item_row(list: VBoxContainer, slot: String, item: Dictionary, preview_layers: Array) -> void:
	var price_text := "Free" if item.price == 0 else "%d coins" % item.price
	var button := _add_row(list, item.name, price_text, preview_layers)
	button.pressed.connect(func():
		if GameState.owns(item.id):
			GameState.equip(slot, item.id)
		else:
			GameState.buy(slot, item.id))
	_rows.append({button = button, slot = slot, id = item.id})


func _add_row(list: VBoxContainer, title_text: String, subtitle: String, preview_layers: Array) -> Button:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	list.add_child(row)

	if not preview_layers.is_empty():
		row.add_child(_make_preview(preview_layers))

	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(text)
	var name_label := Label.new()
	name_label.text = title_text
	text.add_child(name_label)
	var sub_label := Label.new()
	sub_label.text = subtitle
	sub_label.modulate = Color(1, 1, 1, 0.6)
	text.add_child(sub_label)

	var button := Button.new()
	button.custom_minimum_size = Vector2(110, 0)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(button)

	list.add_child(HSeparator.new())
	return button


## Stacks sprite layers on top of each other, scaled up with crisp pixels.
func _make_preview(layers: Array) -> Control:
	var stack := Control.new()
	stack.custom_minimum_size = PREVIEW_SIZE
	for layer in layers:
		var rect := TextureRect.new()
		rect.texture = layer[0]
		rect.modulate = layer[1]
		rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		stack.add_child(rect)
	return stack


func _refresh() -> void:
	_coins_label.text = "%s coins" % _with_commas(GameState.coins)
	var status := "Keys typed all time: %s.  " % _with_commas(GameState.total_keys)
	if KeyCounter.connected:
		status += "Key counter is running."
	else:
		status += "Key counter isn't connected, so typing won't earn coins. See README.md."
	_status_label.text = status

	for row in _rows:
		var button: Button = row.button
		if row.has("engine_level"):
			_refresh_engine_button(button, row.engine_level)
		else:
			_refresh_item_button(button, row.slot, row.id)


func _refresh_item_button(button: Button, slot: String, id: String) -> void:
	var item := Catalog.find(slot, id)
	if GameState.loadout[slot] == id:
		button.text = "Equipped"
		button.disabled = true
	elif GameState.owns(id):
		button.text = "Equip"
		button.disabled = false
	else:
		button.text = "Buy"
		button.disabled = not GameState.can_afford(item.price)


func _refresh_engine_button(button: Button, level: int) -> void:
	if not GameState.owns("car"):
		button.text = "Needs car"
		button.disabled = true
	elif level <= GameState.engine_level:
		button.text = "Installed"
		button.disabled = true
	elif level == GameState.engine_level + 1:
		button.text = "Buy (%d)" % Catalog.ENGINE_LEVELS[level].price
		button.disabled = not GameState.can_afford(Catalog.ENGINE_LEVELS[level].price)
	else:
		button.text = "Locked"
		button.disabled = true


static func _with_commas(n: int) -> String:
	var s := str(n)
	var out := ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return s + out
