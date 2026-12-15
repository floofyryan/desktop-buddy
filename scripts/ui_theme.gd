class_name UiTheme
## The cosy look of the Garage (and other windows): warm purple panels,
## cream text, gold headings and chunky rounded buttons in a pixel font.

const FONT := preload("res://fonts/AtkinsonHyperlegible-Regular.ttf")
const FONT_BOLD := preload("res://fonts/AtkinsonHyperlegible-Bold.ttf")

const BACKGROUND := Color("2b2140")
const PANEL := Color("3a2d55")
const CARD := Color("47386a")
const CARD_HOVER := Color("56457e")
const OUTLINE := Color("1a1228")
const TEXT := Color("fff3e0")
const DIM_TEXT := Color("c9b9e0")
const GOLD := Color("f7cf4a")
const GREEN := Color("79cf6c")
const ACCENT := Color("e8739a")


static func make() -> Theme:
	var theme := Theme.new()
	theme.default_font = FONT
	theme.default_font_size = 16

	theme.set_stylebox("panel", "Panel", _box(BACKGROUND, 0, 0))
	theme.set_stylebox("panel", "PanelContainer", _box(PANEL, 2, 8))
	theme.set_color("font_color", "Label", TEXT)

	# Buttons.
	theme.set_stylebox("normal", "Button", _button(CARD, Color("6b5a96")))
	theme.set_stylebox("hover", "Button", _button(CARD_HOVER, Color("8270b0")))
	theme.set_stylebox("pressed", "Button", _button(Color("2e2445"), Color("2e2445"), true))
	theme.set_stylebox("disabled", "Button", _button(Color("332a47"), Color("332a47")))
	theme.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	theme.set_color("font_color", "Button", TEXT)
	theme.set_color("font_hover_color", "Button", Color.WHITE)
	theme.set_color("font_pressed_color", "Button", GOLD)
	theme.set_color("font_disabled_color", "Button", Color(TEXT, 0.4))

	# Page buttons: the row of rounded chips that picks a page within a tab.
	theme.set_type_variation("PageButton", "Button")
	theme.set_stylebox("normal", "PageButton", _chip(Color("2f2546"), OUTLINE))
	theme.set_stylebox("hover", "PageButton", _chip(Color("3f3160"), Color("6b5a96")))
	theme.set_stylebox("pressed", "PageButton", _chip(CARD, GOLD))
	theme.set_stylebox("hover_pressed", "PageButton", _chip(CARD_HOVER, GOLD))
	theme.set_color("font_color", "PageButton", DIM_TEXT)
	theme.set_color("font_pressed_color", "PageButton", GOLD)
	theme.set_color("font_hover_pressed_color", "PageButton", GOLD)
	theme.set_font("font", "PageButton", FONT_BOLD)
	theme.set_font_size("font_size", "PageButton", 15)

	# Tabs.
	theme.set_stylebox("panel", "TabContainer", _box(PANEL, 2, 8, 12))
	theme.set_stylebox("tab_selected", "TabContainer", _tab(PANEL))
	theme.set_stylebox("tab_unselected", "TabContainer", _tab(Color("2f2546")))
	theme.set_stylebox("tab_hovered", "TabContainer", _tab(Color("3f3160")))
	theme.set_color("font_selected_color", "TabContainer", GOLD)
	theme.set_color("font_unselected_color", "TabContainer", DIM_TEXT)
	theme.set_color("font_hovered_color", "TabContainer", TEXT)
	theme.set_font("font", "TabContainer", FONT_BOLD)

	var line := StyleBoxLine.new()
	line.color = Color(OUTLINE, 0.6)
	line.thickness = 2
	theme.set_stylebox("separator", "HSeparator", line)

	# Scroll bars: a slim rounded thumb.
	theme.set_stylebox("scroll", "VScrollBar", _box(Color(OUTLINE, 0.4), 0, 4))
	theme.set_stylebox("grabber", "VScrollBar", _box(Color("6b5a96"), 0, 4))
	theme.set_stylebox("grabber_highlight", "VScrollBar", _box(Color("8270b0"), 0, 4))
	theme.set_stylebox("grabber_pressed", "VScrollBar", _box(GOLD, 0, 4))

	# Dialogs (asking before importing a save, the file picker).
	theme.set_stylebox("panel", "AcceptDialog", _box(PANEL, 0, 0, 12))
	theme.set_stylebox("panel", "Tree", _box(BACKGROUND, 2, 6, 4))

	# The right-click menu.
	theme.set_stylebox("panel", "PopupMenu", _box(PANEL, 2, 6, 6))
	theme.set_stylebox("hover", "PopupMenu", _box(CARD_HOVER, 0, 4))
	theme.set_color("font_color", "PopupMenu", TEXT)
	theme.set_color("font_hover_color", "PopupMenu", Color.WHITE)
	return theme


static func _box(color: Color, border: int, radius: int, padding := 0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_color = OUTLINE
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
	var forced := OS.get_environment("DESKTOP_BUDDY_UI_SCALE").to_float()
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
	var scale := ui_scale(screen)
	var usable := DisplayServer.screen_get_usable_rect(screen).size
	window.content_scale_factor = scale
	window.min_size = Vector2i((Vector2(base_min) * scale).min(Vector2(usable) * 0.9))
	window.size = Vector2i((Vector2(base) * scale).min(Vector2(usable) * 0.95))

