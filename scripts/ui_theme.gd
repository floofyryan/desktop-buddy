class_name UiTheme
## The look of the Garage (and other windows), as if it were all part of the
## garage: dark corrugated tin behind everything, panels that are boards in a
## wooden frame screwed to the wall, buttons that are planks nailed up, page
## buttons that are little wooden tags, cream text and gold headings. The
## pixel art is in art/ui/ (tools/make_ui.py). High contrast keeps plain,
## flat panels, which read more clearly.

const FONT := preload("res://fonts/AtkinsonHyperlegible-Regular.ttf")
const FONT_BOLD := preload("res://fonts/AtkinsonHyperlegible-Bold.ttf")

## The colours, which the high-contrast and colour-blind settings change
## (see apply_palette). Windows built after a change pick up the new ones.
static var BACKGROUND := Color("1d1714")
static var PANEL := Color("2b1f18")
static var CARD := Color("4e3526")
static var CARD_HOVER := Color("5e412f")
static var CARD_DARK := Color("241a14")  ## locked tiles, unpicked page chips and tabs
static var OUTLINE := Color("120c09")
static var LIP := Color("8a6448")  ## the raised edge of buttons
static var TEXT := Color("fff3e0")
static var DIM_TEXT := Color("d9c4a6")
static var GOLD := Color("f7cf4a")
## "Done": a finished group, a met goal, an earned award.
static var GREEN := Color("79cf6c")
static var ACCENT := Color("e8739a")
static var high_contrast := false
static var colour_blind := false

## Garage browns: dark tin behind, dark boards for panels, wood for buttons.
const _NORMAL := {BACKGROUND = Color("1d1714"), PANEL = Color("2b1f18"), CARD = Color("4e3526"),
		CARD_HOVER = Color("5e412f"), CARD_DARK = Color("241a14"), OUTLINE = Color("120c09"), LIP = Color("8a6448"),
		TEXT = Color("fff3e0"), DIM_TEXT = Color("d9c4a6"), GOLD = Color("f7cf4a"), GREEN = Color("79cf6c"),
		ACCENT = Color("e8739a")}
## Near-black panels, white text and bright edges, for reading at a glance.
const _HIGH_CONTRAST := {BACKGROUND = Color("07050c"), PANEL = Color("120e1c"), CARD = Color("2a2240"),
		CARD_HOVER = Color("3d3260"), CARD_DARK = Color("0d0a15"), OUTLINE = Color("000000"), LIP = Color("e0d8f8"),
		TEXT = Color("ffffff"), DIM_TEXT = Color("ece6f8"), GOLD = Color("ffdd33"), GREEN = Color("5cff7a"),
		ACCENT = Color("ff7fb0")}


## Sets the colours for the high-contrast and colour-blind settings. Colour-blind
## swaps "done" green for sky blue, which can't be mistaken for the gold of
## "chosen" or "on the way" with red-green colour blindness, and pink for orange.
static func apply_palette(contrast: bool, blind: bool) -> void:
	high_contrast = contrast
	colour_blind = blind
	var colours: Dictionary = _HIGH_CONTRAST if contrast else _NORMAL
	BACKGROUND = colours.BACKGROUND
	PANEL = colours.PANEL
	CARD = colours.CARD
	CARD_HOVER = colours.CARD_HOVER
	CARD_DARK = colours.CARD_DARK
	OUTLINE = colours.OUTLINE
	LIP = colours.LIP
	TEXT = colours.TEXT
	DIM_TEXT = colours.DIM_TEXT
	GOLD = colours.GOLD
	GREEN = colours.GREEN
	ACCENT = colours.ACCENT
	if blind:
		GREEN = Color("7cc8ff") if contrast else Color("5fb0f0")
		ACCENT = Color("ff9f3a") if contrast else Color("f0963c")


static func make() -> Theme:
	var theme := Theme.new()
	theme.default_font = FONT
	theme.default_font_size = 16

	theme.set_stylebox("panel", "Panel", _art("tin", 0, 0, 0, 0, 0, true) if _wood() else _box(BACKGROUND, 0, 0))
	theme.set_stylebox("panel", "PanelContainer", _art("board", 10, 10, 10, 10, 14, true) if _wood() else _box(PANEL, 2, 8))
	theme.set_color("font_color", "Label", TEXT)

	# Buttons.
	if _wood():
		theme.set_stylebox("normal", "Button", _plank("plank"))
		theme.set_stylebox("hover", "Button", _plank("plank_hover"))
		# Pressed in; a toggle that's on (a chosen look) keeps a gold rim.
		theme.set_stylebox("pressed", "Button", _plank("plank_on", true))
		theme.set_stylebox("hover_pressed", "Button", _plank("plank_on", true))
		theme.set_stylebox("disabled", "Button", _plank("plank_disabled"))
	else:
		theme.set_stylebox("normal", "Button", _button(CARD, LIP))
		theme.set_stylebox("hover", "Button", _button(CARD_HOVER, LIP.lightened(0.15)))
		theme.set_stylebox("pressed", "Button", _button(CARD_DARK, CARD_DARK, true))
		theme.set_stylebox("disabled", "Button", _button(CARD_DARK.lerp(BACKGROUND, 0.3), CARD_DARK))
	# A gold ring round whatever the keyboard is on (Tab moves it).
	theme.set_stylebox("focus", "Button", _focus())
	for type in ["CheckBox", "CheckButton", "OptionButton", "LineEdit", "TabBar"]:
		theme.set_stylebox("focus", type, _focus())
	theme.set_color("font_color", "Button", TEXT)
	theme.set_color("font_hover_color", "Button", Color.WHITE)
	theme.set_color("font_pressed_color", "Button", GOLD)
	theme.set_color("font_disabled_color", "Button", Color(TEXT, 0.4))

	# Page buttons: the row of rounded chips that picks a page within a tab.
	theme.set_type_variation("PageButton", "Button")
	if _wood():
		theme.set_stylebox("normal", "PageButton", _tag("tag"))
		theme.set_stylebox("hover", "PageButton", _tag("tag_hover"))
		theme.set_stylebox("pressed", "PageButton", _tag("tag_on"))
		theme.set_stylebox("hover_pressed", "PageButton", _tag("tag_on"))
	else:
		theme.set_stylebox("normal", "PageButton", _chip(CARD_DARK, LIP if high_contrast else OUTLINE))
		theme.set_stylebox("hover", "PageButton", _chip(CARD_DARK.lerp(CARD, 0.5), LIP))
		theme.set_stylebox("pressed", "PageButton", _chip(CARD, GOLD))
		theme.set_stylebox("hover_pressed", "PageButton", _chip(CARD_HOVER, GOLD))
	theme.set_color("font_color", "PageButton", DIM_TEXT)
	theme.set_color("font_pressed_color", "PageButton", GOLD)
	theme.set_color("font_hover_pressed_color", "PageButton", GOLD)
	theme.set_font("font", "PageButton", FONT_BOLD)
	theme.set_font_size("font_size", "PageButton", 15)

	# Tabs.
	theme.set_stylebox("panel", "TabContainer", _art("board", 10, 10, 10, 10, 14, true) if _wood() else _box(PANEL, 2, 8, 12))
	theme.set_stylebox("tab_selected", "TabContainer", _tab(PANEL))
	theme.set_stylebox("tab_unselected", "TabContainer", _tab(CARD_DARK))
	theme.set_stylebox("tab_hovered", "TabContainer", _tab(CARD_DARK.lerp(CARD, 0.5)))
	theme.set_color("font_selected_color", "TabContainer", GOLD)
	theme.set_color("font_unselected_color", "TabContainer", DIM_TEXT)
	theme.set_color("font_hovered_color", "TabContainer", TEXT)
	theme.set_font("font", "TabContainer", FONT_BOLD)

	# Tick boxes: a clear box, gold with a tick when on; the row is a calm card
	# either way (not a raised button), lit up under the mouse.
	for type in ["CheckBox"]:
		var row := _box(CARD_DARK, 2, 6)
		row.border_color = LIP.darkened(0.35) if high_contrast else OUTLINE
		row.content_margin_left = 8
		row.content_margin_right = 8
		row.content_margin_top = 5
		row.content_margin_bottom = 5
		var lit: StyleBoxFlat = row.duplicate()
		lit.bg_color = CARD_DARK.lerp(CARD, 0.6)
		theme.set_stylebox("normal", type, row)
		theme.set_stylebox("pressed", type, row)
		theme.set_stylebox("hover", type, lit)
		theme.set_stylebox("hover_pressed", type, lit)
		if not _wood():
			theme.set_icon("unchecked", type, _tick_box(false))
			theme.set_icon("checked", type, _tick_box(true))
		theme.set_constant("h_separation", type, 8)
		theme.set_color("font_pressed_color", type, TEXT)
		theme.set_color("font_hover_pressed_color", type, Color.WHITE)

	if _wood():
		# Text boxes are sunk in; tooltips are paper tags in dark ink; a
		# progress bar is a tape measure in a trough.
		var sunk := _art("slot", 4, 6, 4, 4, 0)
		sunk.content_margin_left = 10
		sunk.content_margin_right = 10
		sunk.content_margin_top = 7
		sunk.content_margin_bottom = 5
		theme.set_stylebox("normal", "LineEdit", sunk)
		theme.set_stylebox("read_only", "LineEdit", sunk)
		theme.set_color("font_placeholder_color", "LineEdit", Color(DIM_TEXT, 0.7))
		var note := _art("paper", 10, 10, 6, 6, 0)
		note.content_margin_left = 16
		note.content_margin_right = 12
		note.content_margin_top = 10
		note.content_margin_bottom = 8
		theme.set_stylebox("panel", "TooltipPanel", note)
		theme.set_color("font_color", "TooltipLabel", INK)
		theme.set_stylebox("background", "ProgressBar", _art("slot", 4, 6, 4, 4, 0))
		theme.set_stylebox("fill", "ProgressBar", bar_fill(GOLD))
		theme.set_stylebox("panel", "PopupMenu", _art("board", 10, 10, 10, 10, 12, true))
	else:
		var trough := _box(BACKGROUND, 2, 4)
		trough.border_color = LIP.darkened(0.35)
		theme.set_stylebox("background", "ProgressBar", trough)
		theme.set_stylebox("fill", "ProgressBar", bar_fill(GOLD))

	if _wood():
		# Tick boxes and switches are toggles on a steel plate; a slider is a
		# fader in a slot; scroll bars are a brass slider on a rail.
		for type in ["CheckBox", "CheckButton"]:
			theme.set_icon("unchecked", type, load("res://art/ui/switch_off.png"))
			theme.set_icon("checked", type, load("res://art/ui/switch_on.png"))
		var track := _art("slot", 4, 6, 4, 4, 0)
		track.content_margin_top = 5
		track.content_margin_bottom = 5
		theme.set_stylebox("slider", "HSlider", track)
		theme.set_stylebox("grabber_area", "HSlider", bar_fill(GOLD))
		theme.set_stylebox("grabber_area_highlight", "HSlider", bar_fill(GOLD.lightened(0.15)))
		theme.set_icon("grabber", "HSlider", load("res://art/ui/fader.png"))
		theme.set_icon("grabber_highlight", "HSlider", load("res://art/ui/fader.png"))
		var rail := _box(Color("0f0b09"), 0, 3)
		rail.content_margin_left = 3
		rail.content_margin_right = 3
		theme.set_stylebox("scroll", "VScrollBar", rail)
		for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
			var grip := _art("brass", 4, 6, 4, 6, 0)
			grip.modulate_color = Color.WHITE if state == "grabber" else Color(1.2, 1.12, 1.0)
			theme.set_stylebox(state, "VScrollBar", grip)

	var line := StyleBoxLine.new()
	line.color = Color(OUTLINE, 0.6)
	line.thickness = 2
	theme.set_stylebox("separator", "HSeparator", line)

	# Scroll bars: a slim rounded thumb.
	if not _wood():
		theme.set_stylebox("scroll", "VScrollBar", _box(Color(OUTLINE, 0.4), 0, 4, 4))
		theme.set_stylebox("grabber", "VScrollBar", _box(LIP, 0, 4, 4))
		theme.set_stylebox("grabber_highlight", "VScrollBar", _box(LIP.lightened(0.15), 0, 4, 4))
		theme.set_stylebox("grabber_pressed", "VScrollBar", _box(GOLD, 0, 4, 4))

	# Dialogs (asking before importing a save, the file picker).
	theme.set_stylebox("panel", "AcceptDialog", _box(PANEL, 0, 0, 12))
	theme.set_stylebox("panel", "Tree", _box(BACKGROUND, 2, 6, 4))

	# The right-click menu.
	if not _wood():
		theme.set_stylebox("panel", "PopupMenu", _box(PANEL, 2, 6, 6))
	theme.set_stylebox("hover", "PopupMenu", _box(CARD_HOVER, 0, 4))
	theme.set_color("font_color", "PopupMenu", TEXT)
	theme.set_color("font_hover_color", "PopupMenu", Color.WHITE)
	return theme


## Dark ink, for words on paper (tooltips).
const INK := Color("3b2a1e")


## An item tile: a cubby with a wooden rim, gold round the one you have on,
## weathered when it's locked, lighter under the mouse.
static func cubby(chosen: bool, owned: bool, hover: bool) -> StyleBox:
	if not _wood():
		var color := CARD if owned else CARD_DARK
		if hover:
			color = CARD_HOVER if owned else CARD_DARK.lerp(CARD, 0.4)
		var flat := _box(color, 3 if chosen else 2, 8, 6)
		flat.border_color = GOLD if chosen else OUTLINE
		return flat
	var name := "cubby_on" if chosen else "cubby_hover" if hover else "cubby" if owned else "cubby_locked"
	return _art(name, 8, 8, 8, 8, 8)


## A whole window's backing as a board in a wooden frame (pop-up windows:
## a souvenir, a postcard, the trip log, the big map).
static func board() -> StyleBox:
	return _art("board", 10, 10, 10, 10, 0, true) if _wood() else _box(BACKGROUND, 0, 0)


## A paper note pinned up (the tour), in dark ink.
static func paper_note() -> StyleBox:
	if not _wood():
		var flat := _box(CARD, 3, 10, 12)
		flat.border_color = GOLD
		flat.shadow_color = Color(0, 0, 0, 0.5)
		flat.shadow_size = 8
		return flat
	var box := _art("paper", 10, 10, 6, 6, 0)
	box.content_margin_left = 18
	box.content_margin_right = 16
	box.content_margin_top = 16
	box.content_margin_bottom = 14
	return box


## A yellow sticky note, for something that needs your attention.
static func sticky_note() -> StyleBox:
	if not _wood():
		var flat := _box(CARD, 2, 6, 6)
		flat.border_color = GOLD
		flat.content_margin_left = 10
		flat.content_margin_right = 10
		return flat
	var box := _art("paper", 10, 10, 6, 6, 0)
	box.modulate_color = Color("ffe680")
	box.content_margin_left = 14
	box.content_margin_right = 12
	box.content_margin_top = 7
	box.content_margin_bottom = 6
	return box


## Under a heading: a faint painted line, so each part of a page stands apart.
static func heading_rule() -> StyleBox:
	var box := StyleBoxFlat.new()
	box.draw_center = false
	box.border_color = Color(GOLD, 0.55 if high_contrast else 0.28)
	box.border_width_bottom = 2
	box.content_margin_bottom = 3
	box.content_margin_top = 4
	return box


## A recess to show a picture in (postcards, previews).
static func recess() -> StyleBox:
	return _art("cubby", 8, 8, 8, 8, 6) if _wood() else _box(BACKGROUND, 2, 8, 4)


## A progress bar's fill: a tape measure in `color` (gold on the way, green done).
static func bar_fill(color: Color) -> StyleBox:
	if not _wood():
		return _box(color, 0, 4)
	var box := _art("tape", 0, 2, 0, 2, 0)
	box.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	box.modulate_color = color
	return box


## The sign at the top of the Garage: a slate in a pine frame.
static func sign_board() -> StyleBox:
	if not _wood():
		return _box(PANEL, 2, 8, 10)
	var box := _art("chalk", 10, 10, 10, 10, 0, true)
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 10
	box.content_margin_bottom = 8
	return box


## A banner of stitched canvas in `color`, for the holidays.
static func banner(color: Color) -> StyleBox:
	if not _wood():
		var flat := _box(color, 2, 6, 6)
		flat.content_margin_left = 10
		return flat
	var box := _art("canvas", 12, 12, 12, 12, 0, true)
	box.modulate_color = color.lightened(0.15)
	box.content_margin_left = 18
	box.content_margin_right = 18
	box.content_margin_top = 6
	box.content_margin_bottom = 6
	return box


## Whether to dress things in the garage's wood and tin (not in high contrast,
## and only if the art is there).
static func _wood() -> bool:
	return not high_contrast and ResourceLoader.exists("res://art/ui/plank.png")


## A nine-patch from art/ui/: `left`..`bottom` are the edges that don't
## stretch, `padding` the room inside; the middle repeats rather than stretches.
static func _art(name: String, left: int, top: int, right: int, bottom: int, padding: int, tile := false) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = load("res://art/ui/%s.png" % name)
	box.texture_margin_left = left
	box.texture_margin_top = top
	box.texture_margin_right = right
	box.texture_margin_bottom = bottom
	box.set_content_margin_all(padding)
	if tile:
		box.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		box.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	return box


## A plank button: nails at the ends stay put, the grain repeats along it.
## Pressed, it's pushed in flat, so the words drop a little.
static func _plank(name: String, pressed := false) -> StyleBoxTexture:
	var box := _art(name, 14, 4, 14, 8, 0)
	box.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 10 if pressed else 6
	box.content_margin_bottom = 5 if pressed else 9
	return box


## A page tag: the end with the string hole stays put.
static func _tag(name: String) -> StyleBoxTexture:
	var box := _art(name, 10, 4, 4, 4, 0)
	box.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	box.content_margin_left = 16
	box.content_margin_right = 12
	box.content_margin_top = 4
	box.content_margin_bottom = 4
	return box


static func _box(color: Color, border: int, radius: int, padding := 0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_color = OUTLINE
	# High contrast: panels get a light edge, so each one stands out.
	if high_contrast and border > 0 and color != BACKGROUND:
		box.border_color = LIP.darkened(0.35)
	box.set_border_width_all(border)
	box.set_corner_radius_all(radius)
	box.set_content_margin_all(padding)
	return box


## A raised card with a thick, darker "lip" along the bottom that flattens
## when pressed.
static func _button(color: Color, lip: Color, pressed := false) -> StyleBoxFlat:
	var box := _box(color, 2, 6)
	box.border_color = OUTLINE if pressed else lip.darkened(0.45)
	box.border_width_bottom = 2 if pressed else 5
	box.content_margin_left = 12
	box.content_margin_right = 12
	box.content_margin_top = 8 if pressed else 6
	box.content_margin_bottom = 4 if pressed else 6
	return box


## An 18-pixel tick box: an outline when off, gold with a dark tick when on.
static func _tick_box(on: bool) -> ImageTexture:
	const N := 18
	var image := Image.create(N, N, false, Image.FORMAT_RGBA8)
	var edge := GOLD if on else TEXT
	for y in N:
		for x in N:
			var corner := (x < 2 or x > N - 3) and (y < 2 or y > N - 3) and not (x in [1, N - 2] and y in [1, N - 2])
			if corner:
				continue
			var border := x < 2 or y < 2 or x > N - 3 or y > N - 3
			if border:
				image.set_pixel(x, y, edge)
			elif on:
				image.set_pixel(x, y, GOLD)
	if on:
		# The tick: down from (4, 9) to (7, 12), then up to (13, 5), two pixels thick.
		for i in 4:
			for t in 2:
				image.set_pixel(4 + i, 9 + i - t, OUTLINE)
		for i in 7:
			for t in 2:
				image.set_pixel(7 + i, 12 - i - t, OUTLINE)
	return ImageTexture.create_from_image(image)


## The ring round the control the keyboard is on.
static func _focus() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.draw_center = false
	box.border_color = GOLD
	box.set_border_width_all(3 if high_contrast else 2)
	box.set_corner_radius_all(8)
	box.set_expand_margin_all(2)
	return box


static func _chip(color: Color, border: Color) -> StyleBoxFlat:
	var box := _box(color, 2, 14)
	box.border_color = border
	box.content_margin_left = 12
	box.content_margin_right = 12
	box.content_margin_top = 4
	box.content_margin_bottom = 4
	return box


static func _tab(color: Color) -> StyleBoxFlat:
	var box := _box(color, 2, 0)
	box.corner_radius_top_left = 8
	box.corner_radius_top_right = 8
	box.border_width_bottom = 0
	box.set_content_margin_all(8)
	box.content_margin_left = 9
	box.content_margin_right = 9
	return box


## How much to scale up windows (the Garage and the big map) on a high-DPI
## screen, e.g. 1.5 at Windows' 150% or 2 on a Retina Mac: from the screen's
## scale or, where that's always 1 (Windows, Linux), its DPI. In steps of 0.5.
## Set the DESKTOP_BUDDY_UI_SCALE environment variable (e.g. 1.5) to choose.
static func ui_scale(screen: int) -> float:
	# For testing: one scale for every screen ("2"), or one per screen ("1,2").
	var forced_all := OS.get_environment("DESKTOP_BUDDY_UI_SCALE").split(",", false)
	if not forced_all.is_empty():
		var forced := forced_all[clampi(screen, 0, forced_all.size() - 1)].to_float()
		if forced > 0.0:
			return clampf(forced, 0.5, 4.0)
	# The Garage's Settings tab can pick a size too.
	var tree := Engine.get_main_loop() as SceneTree
	var state := tree.root.get_node_or_null("GameState") if tree else null
	if state and state.settings.get("ui_scale", 0.0) > 0.0:
		return state.settings.ui_scale
	var scale := DisplayServer.screen_get_scale(screen)
	if scale <= 1.0:
		var dpi := DisplayServer.screen_get_dpi(screen)
		scale = dpi / 96.0 if dpi > 0 else 1.0
	return clampf(snappedf(scale, 0.5), 1.0, 3.0)


## Scales a window's contents for its screen; `base` is its size at 1x. The
## window is kept to fit on the screen.
static func fit_window(window: Window, base: Vector2i, base_min: Vector2i) -> void:
	var screen := window.current_screen
	var usable := DisplayServer.screen_get_usable_rect(screen).size
	var scale := fit_scale(ui_scale(screen), base_min, usable)
	window.content_scale_factor = scale
	window.min_size = Vector2i((Vector2(base_min) * scale).min(Vector2(usable) * 0.9))
	window.size = Vector2i((Vector2(base) * scale).min(Vector2(usable) * 0.95))


## `scale`, made smaller if need be (but not below 1x) so that something
## `least` big at 1x fits in 90% of `usable`: a window at 200% on a small or
## tall screen is drawn a bit smaller rather than running off the screen.
static func fit_scale(scale: float, least: Vector2, usable: Vector2) -> float:
	var fits := minf(usable.x * 0.9 / maxf(least.x, 1.0), usable.y * 0.9 / maxf(least.y, 1.0))
	if fits >= scale:
		return scale
	return maxf(1.0, floorf(fits * 20.0) / 20.0)
