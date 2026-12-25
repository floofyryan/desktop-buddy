extends Window
## The road-trip planner and wardrobe: see the trip map and what each stop
## unlocks, equip vehicles, outfits and paint, and check achievements and
## typing stats. Built in code so the whole UI
## lives in one readable file.

const PILOT_IDLE := preload("res://art/pilot_idle.png")
## Previews are shown at a whole-number scale so pixels stay square.
## Vehicle tiles: 3x for most vehicles (the dragon is 80 image pixels wide).
const PREVIEW_SIZE := Vector2(160, 96)
## Outfit tiles: the 32x44 buddy at 3x, with room above for crowns.
## The dressing-room preview in the Style tab: 5x.
const OUTFIT_SLOTS := ["hat", "suit", "extra"]
const PAINT_SHADER := preload("res://scripts/paint.gdshader")
## The window's size at 1x; it's scaled up on high-DPI screens. Wide
## enough for every page (the wide pictures shrink a little to fit, see
## FitBox), so it stays the same width whichever page is open.
const BASE_SIZE := Vector2i(820, 720)
## The tabs, in order. The garage room comes first and is where the Garage opens.
enum {TAB_ROOM, TAB_TRIP, TAB_BUDDY, TAB_OUTFITS, TAB_VEHICLES, TAB_COLLECTION, TAB_AWARDS, TAB_STATS, TAB_SETTINGS}
const BASE_MIN_SIZE := Vector2i(420, 420)
## How many days the trip log in the Stats tab shows.
const LOG_DAYS := 14
## How wide each road sign in the Postcards tab's sticker book is.
const ROAD_TILE_WIDTH := 128.0
const SOUVENIR_TILE_WIDTH := 96.0
const SOUVENIR_ZOOM := 4.0  ## souvenirs are little 16-pixel pieces of art, drawn big on the shelf

var _trip_label: Label
var _odometer: Odometer
## The sign's gauges: {value, detail, bar} (bar may be null).
var _gauge_trip := {}
var _gauge_next := {}
var _gauge_today := {}


## A gauge on the sign: a small caption, a value, a detail and maybe a bar.
func _gauge(row: HBoxContainer, caption: String, with_bar: bool) -> Dictionary:
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_stretch_ratio = 1.0
	box.custom_minimum_size.x = 120
	box.add_theme_constant_override("separation", 1)
	row.add_child(box)
	var title := Label.new()
	title.text = caption
	title.add_theme_font_override("font", UiTheme.FONT_BOLD)
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", UiTheme.DIM_TEXT)
	box.add_child(title)
	var value := Label.new()
	value.add_theme_font_override("font", UiTheme.FONT_BOLD)
	value.add_theme_font_size_override("font_size", 17)
	value.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	value.clip_text = true
	box.add_child(value)
	var bar: ProgressBar = null
	if with_bar:
		bar = _progress_bar()
		bar.custom_minimum_size.y = 14
		box.add_child(bar)
	# Wraps rather than being cut off when the gauges are narrow (a tall
	# screen, or longer words in another language).
	var detail := _dim_label("")
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(detail)
	return {value = value, detail = detail, bar = bar, box = box}
var _summary_label: Label
var _status_label: Label
var _stats_labels := {}
var _chart: DayChart
var _calendar: KeyCalendar
var _calendar_note: Label
var _chart_note: Label
## Everything that needs refreshing when the trip or the loadout change.
var _tiles: Array = []  # {tile, slot, item, status, art, hover}: clickable item cards
var _group_labels: Array = []  # {label, title, items}: "Route 66 · 3 of 5 unlocked"
var _choices: Array = []  # {button, slot, item}: paint swatches and decal buttons
## The search box and "Show" filter on the Style and Vehicles tabs.
## Each scope ("style", "vehicles") has its own {text, show}.
var _filters := {style = {text = "", show = 0}, vehicles = {text = "", show = 0}}
var _filter_items: Array = []  # {node, item, scope}: a tile or button, shown if its item matches
## {nodes, items, scope}: headings and groups, shown while any of `items`
## matches; with no items, shown only while nothing is being filtered.
var _filter_sections: Array = []
var _filter_empty := {}  # scope -> "Nothing matches" label
var _dressing: PilotPreview  # the big preview in the Style tab
var _try_label: Label
var _detail_name: Label
var _detail_button: Button
## The outfit item the panel by the preview is about (the last one clicked).
var _detail_slot := "hat"
var _detail_item := {}
var _look_tiles: Array = []  # {tile, part, value, hover}: the Buddy tab's pictures
## scope -> the sub-pages its filter searches, to show one with matches.
var _page_sets := {}
var _car_decal: TextureRect  # on the paint preview car
var _choice_label: Label
var _paint_try = null  # the paint id being hovered, or null
var _decal_try = null  # the decal item being hovered, or null
var _engine_rows: Array = []  # {button, level}
var _achievement_rows: Array = []  # {achievement, status, progress, bar, holder}
var _awards_list: VBoxContainer
var _awards_count: Label
var _awards_todo: Label
var _awards_done: Label
var _stop_rows: Array = []  # {stop, status, bar}, for the trip you're on
var _stops_list: VBoxContainer
var _stops_heading: Label
var _stops_trip := ""  # which trip's stops are listed
var _small_map: TripMap
var _fit_small_map := func(): pass  ## sizes the small map to the page (set in _build_trip_tab)
var _year_card: YearCard
var _year_picker: OptionButton
var _year_saved: Label
var _year_show: Button
var _journal_saved: Label
var _journal_show: Button
var _travel_map: TravelMap
var _travel_saved: Label
var _travel_show: Button
var _next_trip_label: Label
var _next_trip_page: VBoxContainer
## "Your own trip": where the next drive starts and ends.
var _plan_from: OptionButton
var _plan_to: OptionButton
var _plan_whole: Button
var _plan_back: CheckBox
var _plan_note: Label
var _plan_key := ""
var _how_far_label: Label
var _tabs: TabContainer
var _room: GarageRoom
var _trip_cards: Array = []
var _paint_previews: Array[ShaderMaterial] = []  # tinted with the equipped paint
var _swatches: Array = []  # {button, key, index}
var _blush_toggle: CheckButton
var _goal_setting_note: Label
var _mouse_setting_note: Label
var _big_map: Window
var _postcards: Array = []  # {view, stop, note}
var _road_signs: Array = []  # {road, sign, name}
var _road_count: Label
var _souvenirs: Array = []  # {souvenir, holder, art, name}
var _souvenir_count: Label
var _souvenir_window: Window
var _trip_log_list: VBoxContainer
var _trip_log_key := ""
var _trip_log_window: Window
var _root: Control
var _scroll: ScrollContainer  # everything in the window, which scrolls if it must
var _layout: VBoxContainer  # what's in _scroll
var _header: VBoxContainer
var _souvenir_art: TextureRect
var _souvenir_title: Label
var _souvenir_note: Label
var _souvenir_where: Label
var _card_window: Window
var _big_card: Postcard
var _card_note: Label
var _card_saved: Label
var _card_show: Button
var _postcard_count: Label
var _log_rows: Array = []  # {box, title, detail}, newest day first
var _log_empty: Label
var _goal_picker: OptionButton
## Settings tab: setting key -> its CheckBox.
var _setting_boxes := {}
var _size_picker: OptionButton
var _buddy_size_picker: OptionButton
var _buddy_shape_pickers := {}  ## buddy_width and buddy_height -> their OptionButton
var _language_picker: OptionButton
var _break_picker: OptionButton
var _stream_picker: OptionButton
var _stream_note: Label
var _town_box: LineEdit
var _town_note: Label
var _town_off: Button
var _focus_picker: OptionButton
var _ghost_picker: OptionButton
var _save_note: Label
var _update_label: Label
var _update_get: Button
var _shown_scale := 0.0
var _tour: PanelContainer
var _tour_step := 0
var _tour_title: Label
var _tour_text: Label
var _tour_count: Label
var _tour_back: Button
var _tour_next: Button
var _built_palette := _palette_key()  # the colours the Garage was built in
var _page_sets_all: Array = []  # every row of pages made by _sub_pages
var _goal_bar: ProgressBar
var _goal_label: Label
var _goal_note: Label
var _week_label: Label
var _week_bar: ProgressBar
var _week_note: Label
var _holiday_banner: PanelContainer
var _holiday_title: Label
var _holiday_text: Label
## The banner's colour for each holiday.
const HOLIDAY_COLORS := {winter = Color("2f6b4a"), halloween = Color("8a4a1c"), fourth = Color("2c4a8a"),
		valentine = Color("a8344e"), stpatricks = Color("2a7a44"), thanksgiving = Color("9a5a1e"), birthday = Color("6a3a9a")}


func _init() -> void:
	title = "Garage"
	theme = UiTheme.make()
	size = BASE_SIZE
	min_size = BASE_MIN_SIZE
	visible = false
	close_requested.connect(hide)


func _ready() -> void:
	add_child(KeyShortcuts.new())
	# Every plank, switch and drop-down in the Garage makes a little sound,
	# including ones made later (the Decorate panel, pages built when opened).
	get_tree().node_added.connect(_give_sound)
	_build_ui()
	_refresh_holiday()
	_refresh_look()
	# Typing moves you along with every key: while the Garage is hidden that
	# only marks it out of date, and while it's open it catches up a few
	# times a second, so it never slows the typing down.
	_listen(GameState.feet_changed, _queue_refresh)
	_listen(GameState.achievement_unlocked, func(_a): _queue_refresh())
	_listen(KeyCounter.connection_changed, func(_c): _queue_refresh())
	_listen(GameState.loadout_changed, _refresh_now)
	_listen(GameState.settings_changed, _refresh_now)
	_listen(GameState.look_changed, _refresh_look)
	_refresh()


## Signals of the game's autoloads this Garage listens to, as [signal,
## callable]: let go of when it's freed (see _notification). A lambda that
## doesn't use the Garage itself isn't let go of by Godot, so without this
## an old Garage's pages went on being refreshed, with errors, on every key.
var _listening := []


func _listen(on: Signal, callable: Callable) -> void:
	on.connect(callable)
	_listening.append([on, callable])


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for each in _listening:
			if each[0].is_connected(each[1]):
				each[0].disconnect(each[1])
		_listening.clear()


## Gives a button in the Garage its sound: a click for a switch, a soft
## wooden thunk for anything else.
func _give_sound(node: Node) -> void:
	if not node is BaseButton or not is_ancestor_of(node) or node.has_meta("sound"):
		return
	node.set_meta("sound", true)
	var sound := "click" if node is CheckBox or node is CheckButton else "thunk"
	node.pressed.connect(func(): Sfx.play(sound))


## Whether the Garage needs refreshing (see _queue_refresh), and when it last was.
var _stale := false
var _refreshed_ms := 0
const REFRESH_EVERY_MS := 250


func _queue_refresh() -> void:
	_stale = true
	if visible and Time.get_ticks_msec() - _refreshed_ms >= REFRESH_EVERY_MS:
		_refresh()


## For changes made in the Garage itself, shown at once (when it's open).
func _refresh_now() -> void:
	if visible:
		_refresh()
	else:
		_stale = true


func _process(_delta: float) -> void:
	if visible and current_screen != _screen_seen:
		_moved_screen()
	if visible and _stale and Time.get_ticks_msec() - _refreshed_ms >= REFRESH_EVERY_MS:
		_refresh()
	if visible and (Catalog.paint_moves(GameState.equipped("paint").color)
			or _paint_try != null and Catalog.paint_moves(Catalog.find_any(_paint_try).get("color", ""))):
		_update_paint_previews()


## The screen the Garage was last on (-1 before it first opens).
var _screen_seen := -1


## Dragged onto another screen: if that screen's scale is different (a
## laptop at 200% and a monitor at 100%, say), the Garage takes the new
## screen's size, staying where it was put.
func _moved_screen() -> void:
	var was := _screen_seen
	_screen_seen = current_screen
	if was < 0 or is_equal_approx(UiTheme.ui_scale(was), UiTheme.ui_scale(current_screen)):
		return
	var at := position
	UiTheme.fit_window(self, BASE_SIZE, BASE_MIN_SIZE)
	_keep_wide_enough()
	var usable := DisplayServer.screen_get_usable_rect(current_screen)
	position = at.clamp(usable.position, (usable.end - size).max(usable.position))
	_shown_scale = UiTheme.ui_scale(current_screen)


func open() -> void:
	_refresh_holiday()
	if _stale:
		_refresh()
	if not visible:
		if _header:
			_header.custom_minimum_size.y = 0  # fits what it says now (see _hold_header_height)
		UiTheme.fit_window(self, BASE_SIZE, BASE_MIN_SIZE)
	_keep_wide_enough()
	show()
	move_to_center()
	_screen_seen = current_screen
	_keep_clear_of_buddy()
	grab_focus()
	if not GameState.settings.tour_done:
		start_tour()


## Keeps the lines above the tabs at the tallest they've been since the
## Garage opened, so the tabs and buttons below don't jump up and down.
func _hold_header_height() -> void:
	if _header:
		_header.custom_minimum_size.y = maxf(_header.custom_minimum_size.y, _header.get_combined_minimum_size().y)


## Moves the Garage up off the buddy's road along the bottom of the screen
## (and makes it shorter if it has to), so the buddy's window, which stays
## on top, doesn't sit over the Garage's buttons.
func _keep_clear_of_buddy() -> void:
	var buddy := get_parent()
	if buddy == null or not "_window" in buddy:
		return
	# Where the buddy's window sits when it's down on the road (it may still
	# be dropping onto it as the game starts).
	var road := Rect2i(buddy._window.position, buddy._window.size)
	if buddy.has_method("road_bounds"):
		road.position.y = maxi(road.position.y, int(buddy.road_bounds().end.y))
	var usable := DisplayServer.screen_get_usable_rect(current_screen)
	var me := Rect2i(position, size)
	if not me.intersects(road) or road.position.y < usable.position.y + usable.size.y / 2:
		return  # clear of it already, or it's up the screen
	var room_above := road.position.y - usable.position.y - 8
	if room_above < 240:
		return  # no real room: leave it be
	# The pages scroll, so the Garage can be shorter than its usual smallest
	# size; that beats having the buddy's window over its buttons.
	min_size.y = mini(min_size.y, room_above)
	size.y = mini(size.y, room_above)
	position = Vector2i(position.x, usable.position.y + (room_above - size.y) / 2)


## Never lets the window get narrower than its widest page (the tiles two
## across), so nothing is cut off at the right; it can be as short as you like.
## It's checked whenever what's shown needs more room (a page or the Decorate
## panel opening), not only when the Garage opens. It never grows past the
## screen: on a screen too narrow for a page, everything is drawn smaller,
## and only below 1x does the page scroll sideways.
func _keep_wide_enough() -> void:
	_width_queued = false
	var bar := _scroll.get_v_scroll_bar().get_combined_minimum_size().x if _scroll.get_v_scroll_bar().visible else 0.0
	var inside := _layout.get_combined_minimum_size().x + bar + _root.get_combined_minimum_size().x - _scroll.get_combined_minimum_size().x
	var usable := DisplayServer.screen_get_usable_rect(current_screen)
	# On a screen too narrow for it at this size (a tall screen at 200%, say),
	# everything is drawn a little smaller rather than cut off; never smaller
	# than 1x. Opening the Garage again starts from the usual size.
	if inside * content_scale_factor > usable.size.x and content_scale_factor > 1.0:
		content_scale_factor = maxf(1.0, floorf(usable.size.x / inside * 20.0) / 20.0)
	var needed := mini(int(ceil(inside * content_scale_factor)), usable.size.x)
	if min_size.x < needed:
		min_size.x = needed
	if size.x < needed:
		size.x = needed
	# Grown past the screen's edge: slide back onto it.
	if visible and position.x + size.x > usable.end.x:
		position.x = maxi(usable.position.x, usable.end.x - size.x)


var _width_queued := false


## Checks the width (see _keep_wide_enough) once things have settled, when
## what's shown in the open Garage needs more room.
func _queue_keep_wide_enough() -> void:
	if visible and not _width_queued:
		_width_queued = true
		_keep_wide_enough.call_deferred()


## The Garage's keys (see KeyShortcuts). Returns true if it used the key.
func shortcut(event: InputEventKey) -> bool:
	var ctrl := event.ctrl_pressed or event.meta_pressed
	if event.keycode == KEY_ESCAPE and not ctrl:
		if _tour and _tour.visible:
			end_tour()
		elif _tabs.current_tab != TAB_ROOM:
			back_to_garage()
		elif _room.picking:
			_room.set_picking(false)
		else:
			hide()
		return true
	if not ctrl:
		return false
	match event.keycode:
		KEY_BRACKETRIGHT:
			_step_page(1)
		KEY_BRACKETLEFT:
			_step_page(-1)
		KEY_F:
			var search := _tabs.get_current_tab_control().find_child("Search", true, false) as LineEdit
			if search == null:
				return false
			search.grab_focus()
		_:
			return false
	return true


## Back to the garage room, from any page; the keys go back to the room.
func back_to_garage() -> void:
	Sfx.play("paper")
	_set_tab(TAB_ROOM)
	_room.grab_focus()


func _step_page(step: int) -> void:
	var pages := _current_pages()
	if pages.is_empty():
		return
	var place: Array = where()
	var button: Button = pages[posmod(place[1] + step, pages.size())].get_meta("button")
	button.button_pressed = true
	button.grab_focus()


## Which tab and page are showing, for go_to.
func where() -> Array:
	var pages := _current_pages()
	var page := 0
	for i in pages.size():
		if pages[i].visible:
			page = i
	return [_tabs.current_tab, page]


func go_to(place: Array) -> void:
	_set_tab(place[0])
	var pages := _current_pages()
	if place[1] < pages.size():
		_show_page(pages[place[1]])


## The row of pages on the tab that's showing (empty if it has none).
func _current_pages() -> Array:
	var tab := _tabs.get_current_tab_control()
	for pages in _page_sets_all:
		if tab.is_ancestor_of(pages[0]):
			return pages
	return []


## Opens the Garage at the trip cards, to choose where to go next.
func open_trip_choice() -> void:
	open()
	_set_tab(TAB_TRIP)
	_show_page(_next_trip_page)


# --- Tour ---------------------------------------------------------------------

## The first time the Garage opens, the tour shows you round the garage
## itself: each step dims the room, puts a gold ring round one thing in it
## and pins a paper note beside it saying what it's for:
## [tab it opens, title, text, the thing in the room ("" for none)].
const TOUR := [
	[TAB_ROOM, "Welcome to your garage!", "Your buddy drives along the bottom of your screen, just above the taskbar, "
			+ "and every key you type, anywhere, moves you along the road. Everything starts here: click things in the "
			+ "garage to open them. Esc brings you back.", ""],
	[TAB_TRIP, "The map", "Every trip, with the one you're on in red and your buddy's pin. Click a road to drive it "
			+ "next, or the map's corner for a big map with the stops ahead and your trip log.", "map"],
	[TAB_ROOM, "Your ride", "The ride you're on. Click the spot to pick another one you've unlocked; faster rides "
			+ "take you further for every key.", "spot"],
	[TAB_BUDDY, "The mirror", "Change how your buddy looks: skin, hair, eyes, brows, mouth, beard and glasses. "
			+ "It's all free.", "mirror"],
	[TAB_OUTFITS, "The coat hooks", "Hats, clothes and extras. A padlock means you haven't got it yet; "
			+ "the trips and awards unlock them.", "hooks"],
	[TAB_VEHICLES, "The paint cans", "Paint jobs, decals and engine upgrades for your rides.", "paint"],
	[TAB_COLLECTION, "The shelves", "Souvenirs from famous places along the road go here as you pass them; "
			+ "click for your postcards, road signs and photos too.", "shelves"],
	[TAB_AWARDS, "The trophy board", "Awards to earn, the nearest to done first. Some give bonus miles "
			+ "or new things to wear.", "trophies"],
	[TAB_STATS, "The calendar", "How much you've typed and how fast, your daily goal and a journal of the trip.",
			"calendar"],
	[TAB_SETTINGS, "The toolbox", "Sounds, the trip, text size and colours (high contrast or colour-blind friendly) "
			+ "and your save. You can take this tour again from here.", "toolbox"],
]


func start_tour() -> void:
	if _tour == null:
		_build_tour()
	_set_tab(TAB_ROOM)
	_tour.visible = true
	_show_tour_step(0)


func end_tour() -> void:
	if _tour:
		_tour.visible = false
	_room.spotlight = Rect2()
	if not GameState.settings.tour_done:
		GameState.set_setting("tour_done", true)
	_set_tab(0)


## The thing in the room a tour step points at, in the room's coordinates.
static func tour_spot(key: String) -> Rect2:
	match key:
		"map": return GarageRoom.MAP
		"spot": return GarageRoom.SPOT
		"mirror": return GarageRoom.MIRROR
		"hooks": return GarageRoom.HOOKS
		"paint": return GarageRoom.PAINT
		"shelves": return GarageRoom.shelves()[0]
		"trophies": return GarageRoom.TROPHIES
		"calendar": return GarageRoom.CALENDAR
		"toolbox": return GarageRoom.TOOLBOX
	return Rect2()


func _build_tour() -> void:
	_tour = PanelContainer.new()
	_tour.theme = theme  # a CanvasLayer doesn't pass the window's theme on
	_tour.add_theme_stylebox_override("panel", UiTheme.paper_note())
	_tour.custom_minimum_size.x = 330
	# On a layer of its own above the rest of the Garage, so its buttons get
	# the clicks rather than whatever is under the note (the garage room).
	var layer := CanvasLayer.new()
	layer.layer = 5
	_root.add_sibling(layer)
	layer.add_child(_tour)
	var ink := UiTheme.INK if not UiTheme.high_contrast else UiTheme.TEXT
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	_tour.add_child(column)
	_tour_title = Label.new()
	_tour_title.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_tour_title.add_theme_font_size_override("font_size", 20)
	_tour_title.add_theme_color_override("font_color", Color("8c3328") if not UiTheme.high_contrast else UiTheme.GOLD)
	column.add_child(_tour_title)
	_tour_text = Label.new()
	_tour_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tour_text.add_theme_color_override("font_color", ink)
	column.add_child(_tour_text)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 6)
	column.add_child(buttons)
	_tour_count = _dim_label("")
	_tour_count.add_theme_color_override("font_color", Color(ink, 0.7))
	_tour_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tour_count.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buttons.add_child(_tour_count)
	var skip := Button.new()
	skip.text = "Skip"
	skip.tooltip_text = "Skip the tour (you can take it again from the toolbox)"
	skip.pressed.connect(end_tour)
	buttons.add_child(skip)
	_tour_back = Button.new()
	_tour_back.text = "Back"
	_tour_back.pressed.connect(func(): _show_tour_step(_tour_step - 1))
	buttons.add_child(_tour_back)
	_tour_next = Button.new()
	_tour_next.pressed.connect(func():
		if _tour_step == TOUR.size() - 1:
			end_tour()
		else:
			_show_tour_step(_tour_step + 1))
	buttons.add_child(_tour_next)
	_room.resized.connect(func():
		if _tour.visible:
			_place_tour_note.call_deferred())


func _show_tour_step(step: int) -> void:
	_tour_step = clampi(step, 0, TOUR.size() - 1)
	var stop: Array = TOUR[_tour_step]
	_set_tab(TAB_ROOM)
	_room.spotlight = tour_spot(stop[3])
	_tour_title.text = stop[1]
	_tour_text.text = stop[2]
	_tour_count.text = "%d of %d" % [_tour_step + 1, TOUR.size()]
	_tour_back.disabled = _tour_step == 0
	_tour_next.text = "Done" if _tour_step == TOUR.size() - 1 else "Next"
	_tour_next.grab_focus()
	Sfx.play("paper")
	_place_tour_note.call_deferred()


## Pins the note beside what the step points at (to its right if there's
## room, else its left, else below it), inside the room; in the middle of
## the room when it points at nothing.
func _place_tour_note() -> void:
	if _tour == null or not _tour.visible:
		return
	_tour.reset_size()
	var note := _tour.size
	var room := _room.get_global_rect()
	var spot := tour_spot(TOUR[_tour_step][3])
	var at := room.get_center() - note / 2.0
	if spot.has_area():
		var target := _room.from_room(spot.grow(8))
		target.position += room.position
		at = Vector2(target.end.x + 18, target.position.y)
		if at.x + note.x > room.end.x - 8:
			at.x = target.position.x - 18 - note.x
		if at.x < room.position.x + 8:
			at = Vector2(target.get_center().x - note.x / 2.0, target.end.y + 18)
			if at.y + note.y > room.end.y - 8:
				at.y = target.position.y - 18 - note.y
	at.x = clampf(at.x, room.position.x + 8, maxf(room.position.x + 8, room.end.x - note.x - 8))
	at.y = clampf(at.y, room.position.y + 8, maxf(room.position.y + 8, room.end.y - note.y - 8))
	_tour.position = at.round()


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
	_root = margin

	# If the window is shorter than everything in it (a short screen, or
	# big text), the whole Garage scrolls rather than losing its bottom.
	# The window widens itself for its widest page (see _keep_wide_enough),
	# so it only scrolls sideways on a screen too narrow for that page.
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.follow_focus = true
	margin.add_child(scroll)
	_scroll = scroll
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 6)
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(layout)
	_layout = layout
	layout.minimum_size_changed.connect(_queue_keep_wide_enough)

	# The lines above the tabs. Their text changes as you drive (and wraps
	# onto more or fewer lines), so they keep their tallest height while the
	# Garage is open: nothing below them jumps away from the mouse.
	# A sign on the wall at the top: the odometer, then where you are.
	var sign := PanelContainer.new()
	sign.add_theme_stylebox_override("panel", UiTheme.sign_board())
	layout.add_child(sign)
	_header = VBoxContainer.new()
	_header.add_theme_constant_override("separation", 6)
	sign.add_child(_header)
	var header := _header

	# One row: the odometer, then three gauges, so it reads at a glance (the
	# trip, the next stop, today) without taking room from the garage.
	var gauges := HBoxContainer.new()
	gauges.add_theme_constant_override("separation", 18)
	header.add_child(gauges)
	var reading := VBoxContainer.new()
	reading.add_theme_constant_override("separation", 2)
	gauges.add_child(reading)
	var bezel := PanelContainer.new()
	var rim := UiTheme._box(Color("0b0807"), 3, 5, 3)
	rim.border_color = Color("6b625a") if not UiTheme.high_contrast else UiTheme.LIP
	rim.shadow_color = Color(0, 0, 0, 0.45)
	rim.shadow_size = 3
	rim.shadow_offset = Vector2(0, 2)
	bezel.add_theme_stylebox_override("panel", rim)
	reading.add_child(bezel)
	_odometer = Odometer.new()
	bezel.add_child(_odometer)
	_trip_label = Label.new()
	_trip_label.text = "FEET TRAVELLED"
	_trip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_trip_label.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_trip_label.add_theme_font_size_override("font_size", 12)
	_trip_label.add_theme_color_override("font_color", UiTheme.GOLD)
	reading.add_child(_trip_label)
	_gauge_trip = _gauge(gauges, "TRIP", true)
	_gauge_next = _gauge(gauges, "NEXT STOP", false)
	_gauge_today = _gauge(gauges, "TODAY", true)
	# Anything extra (a combo, double distance) in gold underneath.
	_summary_label = Label.new()
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_summary_label.add_theme_color_override("font_color", UiTheme.GOLD)
	header.add_child(_summary_label)
	# Something wrong (paused, no key counter) is a sticky note, so it stands out.
	_status_label = Label.new()
	_status_label.add_theme_stylebox_override("normal", UiTheme.sticky_note())
	_status_label.add_theme_color_override("font_color", UiTheme.INK if not UiTheme.high_contrast else UiTheme.TEXT)
	_status_label.add_theme_font_size_override("font_size", 14)
	_status_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	header.add_child(_status_label)
	_build_holiday_banner(layout)

	# Every page is reached from the garage room (the mirror, the calendar,
	# the toolbox...), so there's no row of tabs: a page has a bar on top
	# with its name and the way back.
	_back_bar = HBoxContainer.new()
	_back_bar.add_theme_constant_override("separation", 12)
	_back_bar.visible = false
	layout.add_child(_back_bar)
	_back_button = Button.new()
	_back_button.text = "‹  Back to the garage"
	_back_button.tooltip_text = "Back to the garage (Esc)"
	_back_button.pressed.connect(back_to_garage)
	_back_bar.add_child(_back_button)
	_page_title = Label.new()
	_page_title.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_page_title.add_theme_font_size_override("font_size", 20)
	_page_title.add_theme_color_override("font_color", UiTheme.GOLD)
	_page_title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_back_bar.add_child(_page_title)
	var tabs := TabContainer.new()
	_tabs = tabs
	tabs.tabs_visible = false
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.use_hidden_tabs_for_min_size = true  # as wide as the widest page, whichever is shown
	layout.add_child(tabs)
	# The Trip tab is built now; the others the first time they're shown,
	# so the Garage opens sooner and holds only what you've looked at.
	_build_room(_page_holder(tabs, "Garage"))
	_built_tabs[TAB_ROOM] = true
	_build_trip_tab(_add_tab(tabs, "Trip"))
	_built_tabs[TAB_TRIP] = true
	_lazy_tab(_page_holder(tabs, "Buddy"), _build_buddy_tab)
	_lazy_tab(_page_holder(tabs, "Outfits"), _build_style_tab)
	_lazy_tab(_add_tab(tabs, "Vehicles"), _build_vehicle_tab)
	_lazy_tab(_add_tab(tabs, "Collection"), _build_postcards_tab)
	_lazy_tab(_add_tab(tabs, "Awards"), _build_achievements_tab)
	_lazy_tab(_add_tab(tabs, "Stats"), _build_stats_tab)
	_lazy_tab(_add_tab(tabs, "Settings"), _build_settings_tab)
	tabs.tab_changed.connect(build_tab)
	tabs.tab_changed.connect(func(index):
		_back_bar.visible = index != TAB_ROOM
		_page_title.text = _page_title_for(index))
	_listen(GameState.name_changed, func(who):
		if who == "buddy" and tabs.current_tab == TAB_BUDDY:
			_page_title.text = _page_title_for(TAB_BUDDY))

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


var _back_bar: HBoxContainer
var _back_button: Button
var _page_title: Label
## Each page's name, on the bar above it (by tab).
const PAGE_TITLES := ["Garage", "Trip", "Your buddy's look", "Outfits", "Vehicles, paint and engines", "Collection",
		"Awards", "Stats", "Settings"]


## The garage room (see GarageRoom): the Garage's home, with a way to
## everything else.
func _build_room(holder: VBoxContainer) -> void:
	var middle := HBoxContainer.new()
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 8)
	holder.add_child(middle)
	_room = GarageRoom.new()
	_room.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_room.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.add_child(_room)
	# The radio plays only while the Garage is open.
	_room.radio.listen(visible)
	visibility_changed.connect(func(): _room.radio.listen(visible))
	_decor_panel = ScrollContainer.new()
	_decor_panel.custom_minimum_size.x = 230
	_decor_panel.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_decor_panel.visible = false
	middle.add_child(_decor_panel)
	var reflection := PilotPreview.new()
	reflection.follow_loadout = true
	_room.set_reflection(reflection)
	var walker := PilotPreview.new()
	walker.follow_loadout = true
	_room.set_walker(walker)
	_room.trip_picked.connect(func(trip):
		_on_trip_card_picked(trip)
		_room.queue_redraw())
	_room.souvenir_picked.connect(_open_souvenir)
	_room.postcard_picked.connect(_open_postcard)
	_room.go.connect(go_to_place)
	# The note goes on its own line above the buttons: beside them it was
	# squeezed into a narrow column, a word or two a line, that made the
	# page taller than the window.
	var saved := _dim_label("Hover over anything in the garage to see what it is; click to open it.")
	saved.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	saved.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.add_child(saved)
	_room_note = saved
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_END
	holder.add_child(row)
	var find := Button.new()
	find.text = "Where's my buddy?"
	find.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	find.tooltip_text = "Your buddy drives along the bottom of your screen; this makes it wave"
	find.pressed.connect(func():
		if get_parent().has_method("wave"):
			get_parent().wave())
	row.add_child(find)
	var show := Button.new()
	show.text = "Show in folder"
	show.visible = false
	row.add_child(show)
	var decorate := Button.new()
	decorate.text = "Decorate"
	decorate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	decorate.tooltip_text = "Change the walls, floor, shelves, rug, corners, lamps, curtains and pet bed, frame a picture and arrange your souvenirs"
	decorate.toggle_mode = true
	row.add_child(decorate)
	_decorate_button = decorate
	_update_decorate_button()
	_listen(GameState.decor_earned, func(_keys): _update_decorate_button())
	decorate.toggled.connect(_show_decor)
	_room.decorate_requested.connect(func(part: String):
		decorate.button_pressed = true
		_scroll_decor_to(part))
	var gifts := Button.new()
	gifts.text = "Gift shop"
	gifts.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gifts.tooltip_text = "Spend Road Cash ($1 a mile) on pennants for the beam and special paints from the trips you've driven"
	gifts.pressed.connect(go_to_place.bind("shop"))
	row.add_child(gifts)
	var share := Button.new()
	share.text = "Share my garage"
	share.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	share.tooltip_text = "Save a picture of your garage (the map, your vehicles and souvenirs) to share"
	row.add_child(share)
	share.pressed.connect(func(): _save_image(garage_picture(), GarageRoom.DESIGN, "My garage.png", saved, show))


var _decor_panel: ScrollContainer
var _decor_headings := {}  # kind -> its heading in the Decorate panel
var _room_note: Label


## Says, under the garage, where your buddy is (when the Garage opens with
## the game).
func say_where_buddy_is() -> void:
	if _room_note:
		_room_note.text = "Your buddy is driving along the bottom of your screen, just above the taskbar. " \
				+ "Type anywhere to drive; right-click the buddy for its menu."
var _decorate_button: Button


## "Decorate", or "Decorate ★ 2 new" while there are looks you haven't seen.
func _update_decorate_button() -> void:
	var fresh := GameState.decor_new().size()
	_decorate_button.text = "Decorate" if fresh == 0 else "Decorate  ★ %d new" % fresh
	if fresh > 0:
		_decorate_button.add_theme_color_override("font_color", UiTheme.GOLD)
	else:
		_decorate_button.remove_theme_color_override("font_color")


## Scrolls the Decorate panel to the looks for `part` (a Decor kind), once
## it's laid out; to the top for anything else.
func _scroll_decor_to(part: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var heading: Control = _decor_headings.get(part)
	_decor_panel.scroll_vertical = int(heading.position.y) if is_instance_valid(heading) else 0


## Shows or hides the Decorate panel beside the room (built fresh each time,
## so what's unlocked is up to date).
func _show_decor(on: bool) -> void:
	_room.arranging = false
	for child in _decor_panel.get_children():
		child.queue_free()
	_decor_panel.visible = on
	_decor_headings = {}
	if not on:
		return
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	_decor_panel.add_child(list)
	var trips := GameState.trips_completed()
	var weeks := GameState.weeks_done.size()
	var grime := Decor.grime(trips)
	var progress := Label.new()
	progress.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	progress.text = "%d trips finished, %d weekly challenges done. %s" % [trips, weeks,
			"The garage is clean as a whistle!" if grime <= 0.0
			else "The grime wears off as you travel: %d%% gone." % roundi((1.0 - grime) * 100.0)]
	list.add_child(progress)
	var fresh := GameState.decor_new()
	GameState.see_decor()
	_update_decorate_button()
	for kind in [["wall", "Walls"], ["floor", "Floor"], ["bench", "Bench and shelves"], ["rug", "Rug"],
			["left", "Left of the spot"], ["right", "Right of the spot"], ["lamps", "Lamps"], ["curtains", "Curtains"],
			["petbed", "Pet bed"]]:
		_decor_headings[kind[0]] = _add_heading(list, kind[1])
		var group := ButtonGroup.new()
		for look in Decor.KINDS[kind[0]]:
			var button := Button.new()
			button.toggle_mode = true
			button.button_group = group
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.text = look.name
			button.button_pressed = GameState.decor[kind[0]] == look.id
			if not Decor.unlocked(look, trips, weeks):
				button.disabled = true
				button.text = "%s  (%s)" % [look.name, Decor.hint(look).to_lower()]
				button.tooltip_text = Decor.hint(look)
			elif fresh.has("%s:%s" % [kind[0], look.id]):
				button.text = "★ NEW  " + look.name
				button.add_theme_color_override("font_color", UiTheme.GOLD)
				button.tooltip_text = "Just earned!"
			button.pressed.connect(GameState.set_decor.bind(kind[0], look.id))
			list.add_child(button)

	_decor_headings.frame = _add_heading(list, "Picture frame")
	var frame := OptionButton.new()
	frame.fit_to_longest_item = false
	frame.clip_text = true
	frame.add_item("Nothing in it")
	frame.set_item_metadata(0, "")
	var stops := GameState.postcards.keys()
	stops.sort_custom(func(a, b): return str(GameState.postcards[a]) > str(GameState.postcards[b]))
	for id in stops:
		var stop := Route.find(id)
		if not stop.is_empty():
			frame.add_item("Postcard: %s" % Route.label(stop))
			frame.set_item_metadata(frame.item_count - 1, "postcard:" + id)
	var photos := GameState.photos.slice(maxi(0, GameState.photos.size() - 20))
	photos.reverse()
	for photo in photos:
		frame.add_item("Photo: %s" % photo.get("place", "on the road"))
		frame.set_item_metadata(frame.item_count - 1, "photo:" + str(photo.get("file", "")))
	for i in frame.item_count:
		if frame.get_item_metadata(i) == GameState.decor.frame:
			frame.select(i)
	frame.item_selected.connect(func(i): GameState.set_decor("frame", frame.get_item_metadata(i)))
	list.add_child(frame)

	_add_heading(list, "Souvenirs")
	var arrange := CheckButton.new()
	arrange.text = "Arrange souvenirs"
	arrange.tooltip_text = "Click a souvenir in the garage, then the spot to move it to"
	arrange.toggled.connect(func(value): _room.arranging = value)
	list.add_child(arrange)
	var reset := Button.new()
	reset.text = "Put them back"
	reset.tooltip_text = "Every souvenir back where it started"
	reset.pressed.connect(func(): GameState.set_decor("spots", {}))
	list.add_child(reset)
	var note := _dim_label("New looks come from finishing trips and doing weekly challenges.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(note)
	var done := Button.new()
	done.text = "Done"
	done.pressed.connect(func(): _decorate_button.button_pressed = false)
	list.add_child(done)


## A copy of the garage room, with your buddy in it, for a picture.
static func garage_picture() -> GarageRoom:
	var room := GarageRoom.new()
	room.size = GarageRoom.DESIGN
	var reflection := PilotPreview.new()
	reflection.follow_loadout = true
	room.set_reflection(reflection)
	var walker := PilotPreview.new()
	walker.follow_loadout = true
	room.set_walker(walker)
	return room


## A page's title: the mirror's says whose look it is once your buddy has a name.
func _page_title_for(index: int) -> String:
	if index == TAB_BUDDY and GameState.buddy_name:
		return "%s's look" % GameState.buddy_name
	return PAGE_TITLES[index]


## Shows one of the Garage's pages by name (the garage room's hotspots).
func go_to_place(place: String) -> void:
	var to := {trip = [TAB_TRIP, 0], plan = [TAB_TRIP, 2], buddy = [TAB_BUDDY, 0], outfits = [TAB_OUTFITS, 0],
			vehicles = [TAB_VEHICLES, 0], paint = [TAB_VEHICLES, 1], collection = [TAB_COLLECTION, 0],
			photos = [TAB_COLLECTION, 3], shop = [TAB_COLLECTION, SHOP_PAGE], letters = [TAB_COLLECTION, LETTERS_PAGE], wildlife = [TAB_COLLECTION, GUIDE_PAGE], bingo = [TAB_COLLECTION, BINGO_PAGE], guestbook = [TAB_COLLECTION, GUESTBOOK_PAGE], trinkets = [TAB_COLLECTION, TRINKETS_PAGE], stubs = [TAB_COLLECTION, STUBS_PAGE], clouds = [TAB_COLLECTION, CLOUDS_PAGE], kites = [TAB_COLLECTION, KITES_PAGE], shells = [TAB_COLLECTION, SHELLS_PAGE], awards = [TAB_AWARDS, 0], stats = [TAB_STATS, 0],
			settings = [TAB_SETTINGS, 0]}
	if place == "review":
		# The year just gone, to look back on.
		Sfx.play("paper")
		go_to([TAB_STATS, STATS_YEAR_PAGE])
		_show_year(GameState.review_due())
		return
	if not to.has(place):
		return
	Sfx.play("paper")
	go_to(to[place])


## Shows the year in review for `year` (if there's one), on the Year page.
func _show_year(year: int) -> void:
	if year <= 0 or _year_card == null:
		return
	_year_card.year = year
	_year_card.queue_redraw()
	for i in _year_picker.item_count:
		if _year_picker.get_item_id(i) == year:
			_year_picker.select(i)


## A strip under the trip summary on holidays, saying what's out by the road.
func _build_holiday_banner(layout: VBoxContainer) -> void:
	_holiday_banner = PanelContainer.new()
	layout.add_child(_holiday_banner)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_holiday_banner.add_child(row)
	_holiday_title = Label.new()
	_holiday_title.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_holiday_title.add_theme_color_override("font_color", UiTheme.GOLD)
	row.add_child(_holiday_title)
	_holiday_text = Label.new()
	_holiday_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_holiday_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(_holiday_text)


func _refresh_holiday() -> void:
	var date := Scenery.date_now()
	var banner := Scenery.holiday_banner(date)
	_holiday_banner.visible = not banner.is_empty()
	if banner.is_empty():
		return
	_holiday_banner.add_theme_stylebox_override("panel", UiTheme.banner(HOLIDAY_COLORS[Scenery.holiday(date)]))
	_holiday_title.text = banner[0]
	_holiday_text.text = banner[1]


## The trip map in its own big window, sized to the screen, with room for
## more names and sharper detail. It can be resized or maximised.
## The big map's smallest size at 1x.
const BIG_MAP_MIN := Vector2(640, 340)


func _open_big_map() -> void:
	if _big_map == null:
		_big_map = Window.new()
		_big_map.theme = theme
		_big_map.min_size = Vector2i(BIG_MAP_MIN)
		_big_map.close_requested.connect(_big_map.hide)
		var background := Panel.new()
		background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_big_map.add_child(background)
		background.add_theme_stylebox_override("panel", UiTheme.board())
		var margin := MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		for side in ["left", "right", "top", "bottom"]:
			margin.add_theme_constant_override("margin_" + side, 16)
		_big_map.add_child(margin)
		var map := TripMap.new()
		map.zoomable = true
		margin.add_child(map)
		add_child(_big_map)
	_big_map.title = "%s map" % GameState.trip().name
	var screen := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen(get_window_id()))
	var scale := UiTheme.fit_scale(UiTheme.ui_scale(DisplayServer.window_get_current_screen(get_window_id())),
			BIG_MAP_MIN, screen.size)
	var width := mini(int(screen.size.x * 0.9), int(1800 * scale))
	var height := mini(int(width * 0.5), int(screen.size.y * 0.9))
	if Route.map_aspect(GameState.trip()) < 1.2:
		height = int(screen.size.y * 0.9)
		width = mini(width, int(height * 1.25))
	# On a high-DPI screen the same share of the screen, with its contents scaled.
	_big_map.content_scale_factor = scale
	_big_map.min_size = Vector2i((BIG_MAP_MIN * scale).min(Vector2(screen.size) * 0.9))
	_big_map.size = Vector2i(width, height)
	_big_map.show()
	_big_map.move_to_center()
	Sfx.play("paper")
	_big_map.move_to_center()
	_big_map.grab_focus()


func _build_trip_tab(list: VBoxContainer) -> void:
	var pages := _sub_pages(list, ["Map", "Stops", "Next trip", "Trip log"])
	var map_page: VBoxContainer = pages[0]
	var map := TripMap.new()
	_small_map = map
	map.close_up = true
	map.custom_minimum_size = Vector2(0, 280)
	map.tooltip_text = "Click for a bigger map"
	map.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	map.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_open_big_map())
	_keyboard_clickable(map)
	map_page.add_child(map)
	var map_row := HBoxContainer.new()
	map_row.add_theme_constant_override("separation", 10)
	map_page.add_child(map_row)
	_how_far_label = _dim_label("")
	_how_far_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_how_far_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_row.add_child(_how_far_label)
	var bigger := Button.new()
	bigger.text = "Open big map"
	bigger.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	bigger.pressed.connect(_open_big_map)
	map_row.add_child(bigger)
	# The map takes the page's height, leaving room for the line under it.
	_fit_small_map = func():
		var scroll := list.get_parent() as ScrollContainer
		var least: float = map.get_meta("least_height", 280.0)
		var spare := scroll.size.y - map_page.position.y - 72.0  # the line under it
		map.custom_minimum_size.y = clampf(spare, least, maxf(least, map.size.x * 0.62))
	var page_scroll := list.get_parent() as ScrollContainer
	page_scroll.resized.connect(_fit_small_map)
	# Shown (its page, tab or the whole tab row): drawn once it's the right
	# size, not first at the old one too. Fitted after the page is laid out,
	# which is put off till then as well.
	map.visibility_changed.connect(func():
		map.hold = map.is_visible_in_tree()
		(func():
			_fit_small_map.call()
			map.hold = false
			map.queue_redraw()).call_deferred.call_deferred())

	_stops_heading = _add_heading(pages[1], "Stops")
	_stops_list = VBoxContainer.new()
	pages[1].add_child(_stops_list)

	_next_trip_page = pages[2]
	_next_trip_label = _dim_label("")
	_next_trip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pages[2].add_child(_next_trip_label)
	_build_plan(pages[2])
	_add_heading(pages[2], "Trips")
	var cards := HFlowContainer.new()
	cards.add_theme_constant_override("h_separation", 10)
	cards.add_theme_constant_override("v_separation", 10)
	pages[2].add_child(cards)
	_trip_cards.clear()
	for trip in Route.TRIPS:
		var card := TripCard.new()
		card.trip = trip
		card.tooltip_text = "Take %s next" % trip.name
		card.picked.connect(_on_trip_card_picked.bind(trip))
		_keyboard_clickable(card)
		cards.add_child(card)
		_trip_cards.append(card)

	_trip_log_list = VBoxContainer.new()
	pages[3].add_child(_trip_log_list)
	_build_stop_rows()


## Just after finishing a trip, a card swaps the one you've set off on;
## otherwise it picks the trip after this one.
func _on_trip_card_picked(trip: Dictionary) -> void:
	if GameState.can_change_trip():
		GameState.change_trip(trip.id)
	else:
		GameState.choose_next_trip(trip.id)
	Sfx.play("pick")
	_refresh_trip_cards()


## "Your own trip": drive just part of the chosen trip, from one of its
## stops to a later one.
func _build_plan(page: VBoxContainer) -> void:
	_add_heading(page, "Your own trip")
	_plan_note = _dim_label("")
	_plan_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(_plan_note)
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 6)
	page.add_child(row)
	row.add_child(_dim_label("Start at"))
	_plan_from = OptionButton.new()
	_plan_from.tooltip_text = "The stop to set off from"
	row.add_child(_plan_from)
	row.add_child(_dim_label("End at"))
	_plan_to = OptionButton.new()
	_plan_to.tooltip_text = "The stop to finish at"
	row.add_child(_plan_to)
	_plan_whole = Button.new()
	_plan_whole.text = "Whole trip"
	_plan_whole.tooltip_text = "Drive the whole trip, start to end"
	row.add_child(_plan_whole)
	_plan_back = CheckBox.new()
	_plan_back.text = "Drive it backwards"
	_plan_back.tooltip_text = "Set off from the far end and drive back to the start"
	row.add_child(_plan_back)
	_plan_back.toggled.connect(func(on: bool):
		var trip := _plan_trip()
		var a: int = _plan_from.get_selected_id()
		var b: int = _plan_to.get_selected_id()
		GameState.plan_trip(trip.id, trip.stops[b].id, trip.stops[a].id, on)
		Sfx.play("pick")
		_refresh_trip_cards())
	_plan_from.item_selected.connect(func(_i): _on_plan_changed(true))
	_plan_to.item_selected.connect(func(_i): _on_plan_changed(false))
	_plan_whole.pressed.connect(func():
		GameState.plan_trip(_plan_trip().id, "", "", _plan_back.button_pressed)
		Sfx.play("pick")
		_refresh_trip_cards())


## The trip "Your own trip" plans: the one you've just set off on, while it
## can still be changed, or else the next.
func _plan_trip() -> Dictionary:
	return GameState.trip() if GameState.can_change_trip() else GameState.upcoming_trip()


## A start on the wrong side of the end (at or after it, or at or before it
## when driving backwards) moves the other end along to just past it.
func _on_plan_changed(moved_start: bool) -> void:
	var trip := _plan_trip()
	var back := _plan_back.button_pressed
	var a: int = _plan_from.get_selected_id()
	var b: int = _plan_to.get_selected_id()
	var step := -1 if back else 1
	if (a >= b) != back or a == b:
		if moved_start:
			b = a + step
		else:
			a = b - step
	GameState.plan_trip(trip.id, trip.stops[a].id, trip.stops[b].id, back)
	Sfx.play("pick")
	_refresh_trip_cards()


func _refresh_plan() -> void:
	var trip := _plan_trip()
	var now := GameState.can_change_trip()
	var from := GameState.drive_from if now else GameState.next_from
	var to := GameState.drive_to if now else GameState.next_to
	var back := GameState.drive_back if now else GameState.next_back
	var key := "%s|%s|%s|%s|%s" % [trip.id, from, to, now, back]
	if key == _plan_key:
		return
	_plan_key = key
	_plan_note.text = ("Drive just part of %s: pick the stop to start at and the one to end at, or drive it backwards. You're on it now, so it starts at once." if now
			else "Drive just part of %s next: pick the stop to start at and the one to end at, or drive it backwards. Only the whole trip, either way, counts as driving it.") % trip.name
	_plan_back.set_pressed_no_signal(back)
	_plan_from.clear()
	_plan_to.clear()
	var last: int = trip.stops.size() - 1
	var start := last if back else 0
	var end := 0 if back else last
	var order := range(last, -1, -1) if back else range(last + 1)
	for i in order:
		var stop: Dictionary = trip.stops[i]
		var text := "%s (mile %s)" % [Route.label(stop), Fmt.with_commas(stop.miles)]
		if i != end:
			_plan_from.add_item(text, i)
		if i != start:
			_plan_to.add_item(text, i)
		if stop.id == from:
			start = i
		if stop.id == to:
			end = i
	_plan_from.select(_plan_from.get_item_index(start))
	_plan_to.select(_plan_to.get_item_index(end))
	_plan_whole.disabled = from == "" and to == ""


## Marks the trip you're on and the one you'll take after it.
func _refresh_trip_cards() -> void:
	var upcoming := GameState.upcoming_trip()
	if GameState.can_change_trip():
		_next_trip_label.text = "You've just set off on %s. Click a trip to take it instead, in the first %d miles." % [
				GameState.trip().name, GameState.CHANGE_TRIP_MILES]
	else:
		_next_trip_label.text = "After %s, you'll set off on %s. Click a trip to take it next instead." % [
				GameState.drive_end_stop().name, GameState.next_drive_text()]
	for card in _trip_cards:
		card.current = card.trip.id == GameState.trip_id
		card.chosen = card.trip.id == upcoming.id
		card.queue_redraw()
	_refresh_plan()
	_refresh_trip_log()


## A row for each trip you've finished, opening its page in the trip log.
func _refresh_trip_log() -> void:
	var key := "%s|%d" % [GameState.trips_done, GameState.trip_runs.size()]
	if key == _trip_log_key:
		return
	_trip_log_key = key
	for child in _trip_log_list.get_children():
		child.queue_free()
	var any := false
	for trip in Route.TRIPS:
		var times: int = GameState.trips_done.get(trip.id, 0)
		var runs := GameState.runs_of(trip.id)
		if times == 0 and runs.is_empty():
			continue
		any = true
		var parts := runs.filter(func(run): return run.get("part", []).size() == 2).size()
		var bits := []
		if times > 0:
			bits.append("Driven once" if times == 1 else "Driven %d times" % times)
		if parts > 0:
			bits.append("part of it once" if parts == 1 and times > 0 else ("Part of it once" if parts == 1 else
					("part of it %d times" if times > 0 else "Part of it %d times") % parts))
		var timed := runs.filter(func(run): return run.days > 0 and run.get("part", []).is_empty())
		if not timed.is_empty():
			var fastest: int = timed.map(func(run): return run.days).min()
			bits.append(("in %s" if times == 1 else "fastest in %s") % _days_text(fastest))
		if not runs.is_empty():
			bits.append("last finished %s" % _date_text(runs[-1].ended))
		var row := _add_row(_trip_log_list, trip.name, " · ".join(bits))
		row.button.text = "Open"
		row.button.pressed.connect(_open_trip_log.bind(trip))
	if not any:
		var note := _dim_label("Finish a trip and it goes in the log here: when you drove it, how many days it took, your best day on it and what you picked up on the way.")
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_trip_log_list.add_child(note)


## Saves a finished drive as a journal page (see TripPage) in Pictures/Desktop Buddy.
func _save_trip_page(run: Dictionary, note: Label, show_button: Button) -> void:
	var page := TripPage.new()
	page.run = run
	var trip := Route.find_trip(run.trip)
	_save_image(page, TripPage.SIZE, "%s, %s (%s).png" % [trip.name, TripPage.run_title(run), run.ended], note, show_button)


static func _days_text(days: int) -> String:
	return "1 day" if days == 1 else "%d days" % days


## A trip's page in the trip log: its road, each time you drove it (when,
## how long, the best day, the favourite ride and what you first got on it),
## and its postcards and souvenirs.
func _open_trip_log(trip: Dictionary) -> void:
	if _trip_log_window == null:
		_trip_log_window = Window.new()
		_trip_log_window.theme = theme
		_trip_log_window.close_requested.connect(_trip_log_window.hide)
		add_child(_trip_log_window)
	for child in _trip_log_window.get_children():
		child.queue_free()
	_trip_log_window.title = "Trip log: %s" % trip.name
	var background := Panel.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_trip_log_window.add_child(background)
	background.add_theme_stylebox_override("panel", UiTheme.board())
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_trip_log_window.add_child(scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	scroll.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	column.add_child(top)
	var map := TripCard.new()
	map.trip = trip
	map.current = trip.id == GameState.trip_id
	map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(map)
	var about := VBoxContainer.new()
	about.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(about)
	var runs := GameState.runs_of(trip.id)
	var times: int = GameState.trips_done.get(trip.id, 0)
	var facts := ["%d stops, %d of them big" % [trip.stops.size(), trip.stops.filter(func(stop): return stop.get("major", false)).size()]]
	var timed := runs.filter(func(run): return run.days > 0)
	if not timed.is_empty():
		facts.append("Fastest: %s" % _days_text(timed.map(func(run): return run.days).min()))
	var best := {}
	for run in runs:
		if best.is_empty() or run.best_miles > best.best_miles:
			best = run
	if not best.is_empty() and best.best_miles > 0:
		facts.append("Best day: %s miles" % Fmt.with_commas(best.best_miles))
	for fact in facts:
		var label := _dim_label(fact)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		about.add_child(label)

	_add_heading(column, "Drives")
	for i in range(runs.size() - 1, -1, -1):
		var run: Dictionary = runs[i]
		var when := _date_text(run.ended)
		if run.began != "" and run.began != run.ended:
			when = "%s to %s" % [_date_text(run.began), when]
		var heading := Label.new()
		heading.add_theme_font_override("font", UiTheme.FONT_BOLD)
		heading.text = "%s · %s%s" % [TripPage.run_title(run), when, " (%s)" % _days_text(run.days) if run.days > 0 else ""]
		column.add_child(heading)
		var lines := []
		if run.best_day != "" and run.best_miles > 0:
			lines.append("Best day: %s, %s miles." % [_date_text(run.best_day), Fmt.with_commas(run.best_miles)])
		var ride := Catalog.find("vehicle", run.ride)
		if not ride.is_empty():
			lines.append("Mostly by %s." % ride.name)
		var got := []
		for part in [[run.postcards.size(), "1 postcard", "%d postcards"], [run.souvenirs.size(), "1 souvenir", "%d souvenirs"],
				[run.unlocked.size(), "1 reward", "%d rewards"]]:
			if part[0] > 0:
				got.append(part[1] if part[0] == 1 else part[2] % part[0])
		if not got.is_empty():
			lines.append("New on this drive: %s." % Journal._and_list(got))
		var detail := _dim_label(" ".join(lines) if not lines.is_empty() else "Finished.")
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(detail)
		var save_row := HBoxContainer.new()
		save_row.add_theme_constant_override("separation", 8)
		column.add_child(save_row)
		var save := Button.new()
		save.text = "Save as a journal page"
		save.tooltip_text = "Save this drive as a page for your journal: the road, the days, your typing, photos and finds"
		save_row.add_child(save)
		var saved := _dim_label("")
		saved.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		saved.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var show := Button.new()
		show.text = "Show"
		show.visible = false
		save_row.add_child(saved)
		save_row.add_child(show)
		save.pressed.connect(_save_trip_page.bind(run, saved, show))
	if times > runs.size():
		var older := times - runs.size()
		var note := _dim_label(("%s from before the trip log began." % ("1 drive" if older == 1 else "%d drives" % older)) if not runs.is_empty()
				else "Driven before the trip log began: from now on, each drive is written up here.")
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(note)

	var majors: Array = trip.stops.filter(func(stop): return stop.get("major", false))
	_add_heading(column, "Postcards (%d of %d)" % [majors.filter(func(stop): return GameState.postcards.has(stop.id)).size(), majors.size()])
	var cards := HFlowContainer.new()
	cards.add_theme_constant_override("h_separation", 8)
	cards.add_theme_constant_override("v_separation", 8)
	column.add_child(cards)
	for stop in majors:
		var art := TextureRect.new()
		var path := "res://art/postcards/%s.png" % stop.id
		art.texture = load(path) if ResourceLoader.exists(path) else null
		art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		art.custom_minimum_size = Postcard.ART
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		var have := GameState.postcards.has(stop.id)
		art.modulate = Color.WHITE if have else Color(0.3, 0.26, 0.42, 0.7)
		art.tooltip_text = stop.name if have else "Reach %s for this one" % stop.name
		cards.add_child(art)

	var ids := []
	for mark in Souvenirs.marks(trip):
		if not mark[1] in ids:
			ids.append(mark[1])
	var found := GameState.souvenirs_found()
	_add_heading(column, "Souvenirs (%d of %d)" % [ids.filter(func(id): return found.has(id)).size(), ids.size()])
	var shelf := HFlowContainer.new()
	shelf.add_theme_constant_override("h_separation", 6)
	column.add_child(shelf)
	for id in ids:
		var souvenir := Souvenirs.find(id)
		var icon := TextureRect.new()
		icon.texture = Souvenirs.texture(id)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.custom_minimum_size = Vector2(56, 56)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.modulate = Color.WHITE if found.has(id) else Color(0.3, 0.26, 0.42, 0.7)
		icon.tooltip_text = "%s, from %s" % [souvenir.name, souvenir.place] if found.has(id) else "??? from %s" % souvenir.place
		shelf.add_child(icon)

	var close := Button.new()
	close.text = "Close"
	close.size_flags_horizontal = Control.SIZE_SHRINK_END
	close.pressed.connect(_trip_log_window.hide)
	column.add_child(close)
	UiTheme.fit_window(_trip_log_window, Vector2i(600, 640), Vector2i(480, 400))
	_trip_log_window.show()
	_trip_log_window.move_to_center()
	_trip_log_window.grab_focus()
	Sfx.play("pick")



## Lists the stops of the trip you're on, with what each unlocks.
func _build_stop_rows() -> void:
	var trip := GameState.trip()
	_stops_trip = trip.id
	# A tall trip (up the coast) gets a taller map.
	_small_map.set_meta("least_height", 280.0 if Route.map_aspect(trip) > 1.2 else 480.0)
	_fit_small_map.call()
	_stops_heading.text = "Stops on %s, %s to %s" % [trip.name, trip.from, trip.to]
	for child in _stops_list.get_children():
		child.queue_free()
	_stop_rows.clear()
	var list := _stops_list
	for stop in trip.stops:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		list.add_child(row)
		var text := VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(text)
		var name_label := Label.new()
		name_label.text = "%s · mile %s" % [Route.label(stop), Fmt.with_commas(stop.miles)]
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.add_child(name_label)
		var details: String = stop.sight
		if not stop.rewards.is_empty():
			details += " · Unlocks: " + ", ".join(stop.rewards.map(func(id): return Catalog.find_any(id).name))
		var detail_label := _dim_label(details)
		detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.add_child(detail_label)
		var bar := _progress_bar()
		text.add_child(bar)
		var status := Label.new()
		status.custom_minimum_size = Vector2(110, 0)
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		status.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(status)
		list.add_child(HSeparator.new())
		_stop_rows.append({stop = stop, status = status, bar = bar})


## Your buddy: skin, hair and face, each choice shown as a picture of your
## buddy with it. Everything here is free.
func _build_buddy_tab(tabs: Container) -> void:
	var root := HBoxContainer.new()
	root.name = "Buddy"
	root.add_theme_constant_override("separation", 14)
	tabs.add_child(root)

	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 8)
	root.add_child(left)
	var preview := PilotPreview.new()
	preview.follow_loadout = true
	preview.zoom = 4
	preview.custom_minimum_size = Vector2(32 * 4 + 16, 44 * 4 + 24)
	left.add_child(_card(preview))
	var note := _dim_label("Click a picture to change your buddy. It's all free.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 32 * 4 + 16
	left.add_child(note)
	left.add_child(_dim_label("Name"))
	left.add_child(_name_box("Your buddy", "What your buddy's called: on the postcards, the tray and in what they say",
			func(): return GameState.buddy_name, GameState.set_buddy_name))
	left.add_child(_dim_label("They call you"))
	left.add_child(_name_box("You", "What your buddy calls you when they say hello",
			func(): return GameState.your_name, GameState.set_your_name))
	var shuffle := Button.new()
	shuffle.text = "Surprise me"
	shuffle.tooltip_text = "A random skin, hair and face (your outfit stays)"
	shuffle.pressed.connect(func():
		GameState.replace_look(Look.random())
		Sfx.play("pick"))
	left.add_child(shuffle)
	var reset := Button.new()
	reset.text = "Back to the start"
	reset.tooltip_text = "The look your buddy started with"
	reset.pressed.connect(func(): GameState.replace_look(Look.DEFAULT))
	left.add_child(reset)

	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	var pages := _sub_pages(list, ["Skin", "Hair", "Hair colour", "Eyes", "Brows", "Mouth", "Beard", "Glasses"])
	var skins := _look_flow(pages[0])
	for i in Look.SKIN_TONES.size():
		skins.add_child(_look_tile("skin", i, "Skin %d" % (i + 1)))
	_blush_toggle = CheckButton.new()
	_blush_toggle.text = "Rosy cheeks"
	_blush_toggle.toggled.connect(func(on): GameState.set_look("blush", on))
	pages[0].add_child(_blush_toggle)
	var hair_colours := _look_flow(pages[2])
	for i in Look.HAIR_COLORS.size():
		hair_colours.add_child(_look_tile("hair_color", i, "Colour %d" % (i + 1)))
	var part_pages := {hair = pages[1], eyes = pages[3], brows = pages[4], mouth = pages[5], beard = pages[6], glasses = pages[7]}
	for part in part_pages:
		var flow := _look_flow(part_pages[part])
		for id in Look.PARTS[part]:
			flow.add_child(_look_tile(part, id, Look.PARTS[part][id]))
	pages[6].add_child(_dim_label("Beards are the hair colour."))


## A box to type a name in: shows `current`'s answer, and passes what's
## typed to `apply` on Enter or on clicking away. Esc puts it back.
func _name_box(placeholder: String, tip: String, current: Callable, apply: Callable) -> LineEdit:
	var box := LineEdit.new()
	box.placeholder_text = placeholder
	box.tooltip_text = tip
	box.max_length = GameState.NAME_LENGTH
	box.custom_minimum_size.x = 144
	box.text = current.call()
	box.text_submitted.connect(func(text: String):
		apply.call(text)
		box.release_focus())
	box.focus_exited.connect(func(): apply.call(box.text))
	box.gui_input.connect(func(event: InputEvent):
		if event.is_action_pressed("ui_cancel"):
			box.text = current.call()
			box.release_focus()
			box.accept_event())
	_listen(GameState.name_changed, func(_who):
		if not box.has_focus():
			box.text = current.call())
	return box


func _look_flow(page: VBoxContainer) -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	page.add_child(flow)
	return flow


## A picture of your buddy's head with one choice (part = value), to click.
func _look_tile(part: String, value, title: String) -> PanelContainer:
	var tile := PanelContainer.new()
	tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tile.tooltip_text = title
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	tile.add_child(box)
	var head := PilotPreview.new()
	head.head_only = true
	head.look_override = {part: value}
	head.custom_minimum_size = Vector2(76, 70)
	box.add_child(head)
	var name_label := Label.new()
	name_label.text = title
	name_label.add_theme_font_size_override("font_size", 13)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.custom_minimum_size.x = 76
	# Wraps onto a second line rather than being cut off (longer names in
	# French, Spanish and German, like "Barbe de trois jours").
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(name_label)
	_ignore_mouse(box)
	var row := {tile = tile, part = part, value = value, hover = false}
	tile.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			GameState.set_look(part, value)
			Sfx.play("pick"))
	tile.mouse_entered.connect(func():
		row.hover = true
		_style_look_tile(row))
	tile.mouse_exited.connect(func():
		row.hover = false
		_style_look_tile(row))
	_look_tiles.append(row)
	_keyboard_clickable(tile)
	return tile


func _style_look_tile(row: Dictionary) -> void:
	var chosen: bool = GameState.look[row.part] == row.value
	var box := UiTheme._box(UiTheme.CARD_HOVER if row.hover else UiTheme.CARD, 3 if chosen else 2, 8, 4)
	box.border_color = UiTheme.GOLD if chosen else UiTheme.OUTLINE
	row.tile.add_theme_stylebox_override("panel", box)


## The wardrobe: your buddy in view on the left with the item you're looking
## at, and every hat, outfit and extra as a slot to click on the right.
func _build_style_tab(tabs: Container) -> void:
	var root := HBoxContainer.new()
	root.name = "Outfits"
	root.add_theme_constant_override("separation", 14)
	tabs.add_child(root)

	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 6)
	left.custom_minimum_size.x = 32 * 4 + 16
	root.add_child(left)
	_dressing = PilotPreview.new()
	_dressing.follow_loadout = true
	_dressing.zoom = 4
	_dressing.custom_minimum_size = Vector2(32 * 4 + 16, 44 * 4 + 24)
	left.add_child(_card(_dressing))
	_detail_name = Label.new()
	_detail_name.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_detail_name.add_theme_color_override("font_color", UiTheme.GOLD)
	_detail_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_name.custom_minimum_size.x = 32 * 4 + 16
	left.add_child(_detail_name)
	_try_label = _dim_label("")
	_try_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_try_label.custom_minimum_size.x = 32 * 4 + 16
	left.add_child(_try_label)
	_detail_button = Button.new()
	_detail_button.pressed.connect(func():
		if not _detail_item.is_empty():
			_choose(_detail_slot, _detail_item))
	left.add_child(_detail_button)

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(right)
	right.add_child(_filter_bar("style", "Search outfits"))
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)
	_add_empty_note(list, "style")
	var pages := _sub_pages(list, ["Hats", "Clothes", "Extras", "Companions"])
	# The panel by the preview is about what you're wearing from the page shown.
	for i in OUTFIT_SLOTS.size():
		var slot: String = OUTFIT_SLOTS[i]
		pages[i].get_meta("button").toggled.connect(func(on: bool):
			if on and _detail_slot != slot:
				_show_details(slot, GameState.equipped(slot)))
	_add_outfit_groups(pages[0], "hat", Catalog.HATS)
	var hint := _dim_label("\"Any colour\" clothes come in the colour picked here:")
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pages[1].add_child(hint)
	pages[1].add_child(_swatch_grid("clothes", Look.CLOTHES_COLORS, 7))
	_add_outfit_groups(pages[1], "suit", Catalog.SUITS)
	_add_outfit_groups(pages[2], "extra", Catalog.EXTRAS)
	_add_companions(pages[3])
	_page_sets["style"] = pages
	_show_details("hat", GameState.equipped("hat"))


## The companions that can come along, each with a button to bring it.
func _add_companions(list: Container) -> void:
	var note := _dim_label("A companion trots along behind your ride on the desktop and follows your buddy round the garage. "
			+ "Click it to say hello, or a few times quickly for a trick. The more miles you go together, the better "
			+ "friends you get, and it wears what it earns: a collar, then a bandana, then a bow.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(note)
	var rows := []
	for item in Catalog.PETS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		list.add_child(row)
		# An exact 4x of the 28x22 sprite, so its pixels stay square, with
		# what it's earned on.
		var picture := Companion.Picture.new()
		picture.custom_minimum_size = Vector2(112, 88)
		picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		picture.kind = item.kind
		row.add_child(_card(picture))
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(words)
		var title := HBoxContainer.new()
		title.add_theme_constant_override("separation", 10)
		words.add_child(title)
		var name := Label.new()
		name.text = item.name
		name.add_theme_font_override("font", UiTheme.FONT_BOLD)
		title.add_child(name)
		var naming: LineEdit = null
		if item.kind != "":
			naming = _name_box("Name it", "Give your %s a name" % item.name.to_lower(),
					func(): return GameState.pet_names.get(item.id, ""), func(text: String): GameState.set_pet_name(item.id, text))
			title.add_child(naming)
		var about := _dim_label(item.get("desc", "Ride on your own."))
		about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.add_child(about)
		# How good friends you are, and how far to the next.
		var friends := _dim_label("")
		friends.add_theme_color_override("font_color", UiTheme.TEXT)
		words.add_child(friends)
		var meter := _progress_bar()
		meter.custom_minimum_size = Vector2(0, 12)
		meter.max_value = 1.0
		meter.step = 0.0
		words.add_child(meter)
		var button := Button.new()
		button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		button.pressed.connect(GameState.equip.bind("pet", item.id))
		row.add_child(button)
		rows.append({item = item, button = button, about = about, picture = picture, friends = friends, meter = meter,
				naming = naming})
	var refresh := func():
		for row in rows:
			var owned := GameState.owns(row.item.id)
			var with_you: bool = GameState.loadout.pet == row.item.id
			row.button.text = "With you" if with_you else ("Bring along" if owned else "Locked")
			row.button.disabled = with_you or not owned
			# Says where a locked one is found, and stops saying so once it's yours.
			var about: String = row.item.get("desc", "Ride on your own.")
			var hint := "" if owned else GameState.unlock_hint(row.item.id)
			row.about.text = about + (" %s." % hint if hint else "")
			var together := GameState.feet_with(row.item.id)
			var level := Companion.level_for(together)
			row.picture.level = level
			row.picture.queue_redraw()
			row.friends.visible = owned and row.item.kind != ""
			if row.naming:
				row.naming.visible = owned
			row.meter.visible = row.friends.visible
			row.meter.value = Companion.level_progress(together)
			var miles := together / Route.FEET_PER_MILE
			if level < Companion.LEVELS.size() - 1:
				var next: Dictionary = Companion.LEVELS[level + 1]
				row.friends.text = "%s · %s of %s miles together to %s (%s)" % [Companion.LEVELS[level].name,
						Fmt.with_commas(miles), Fmt.with_commas(next.miles), next.name.to_lower(), next.earned]
			else:
				row.friends.text = "%s · %s miles together" % [Companion.LEVELS[level].name, Fmt.with_commas(miles)]
	refresh.call()
	_listen(GameState.companion_befriended, func(_p, _l): refresh.call())
	list.visibility_changed.connect(func(): if list.is_visible_in_tree(): refresh.call())
	_listen(GameState.feet_changed, func(): if list.is_visible_in_tree(): refresh.call())
	_listen(GameState.loadout_changed, refresh)
	_listen(GameState.item_unlocked, func(_i): refresh.call())


## Items grouped by where they come from: [title, items], first what you
## start with and achievement rewards, then each trip's, in trip order, then
## the gift shops'. Groups with nothing in them are left out.
static func _groups(items: Array) -> Array:
	var groups := [["To start with, and awards", []]]
	for trip in Route.TRIPS:
		groups.append([trip.name, []])
	groups.append([GIFT_SHOPS, []])
	for item in items:
		var index := 0
		if not GiftShop.for_paint(item.id).is_empty():
			index = groups.size() - 1
		var stop := Route.stop_for(item.id)
		if not stop.is_empty():
			var trip_id: String = Route.trip_of(stop).id
			for i in Route.TRIPS.size():
				if Route.TRIPS[i].id == trip_id:
					index = i + 1
		groups[index][1].append(item)
	return groups.filter(func(group): return not group[1].is_empty())


## A small heading for a group of items, with how many are unlocked.
func _group_label(list: Control, title: String, items: Array) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", 15)
	list.add_child(label)
	_group_labels.append({label = label, title = title, items = items})
	return label


func _refresh_groups() -> void:
	for group in _group_labels:
		var owned: int = group.items.filter(func(item): return GameState.owns(item.id)).size()
		group.label.text = "%s · %d of %d" % [group.title, owned, group.items.size()]
		group.label.add_theme_color_override("font_color", UiTheme.GREEN if owned == group.items.size() else UiTheme.TEXT)


func _add_outfit_groups(list: VBoxContainer, slot: String, items: Array) -> void:
	for group in _groups(items):
		var label := _group_label(list, group[0], group[1])
		var grid := _outfit_grid(slot, group[1])
		list.add_child(grid)
		_filter_sections.append({nodes = [label, grid], items = group[1], scope = "style"})


func _outfit_grid(slot: String, items: Array) -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 6)
	for item in items:
		flow.add_child(_slot(slot, item))
	return flow


## One item as an inventory slot: a small picture of your buddy wearing it,
## faded with a padlock while it's locked and edged in gold while worn.
## Click to wear it; the panel on the left says more.
func _slot(slot: String, item: Dictionary) -> PanelContainer:
	var tile := PanelContainer.new()
	tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tile.tooltip_text = item.name
	var preview := PilotPreview.new()
	preview.follow_loadout = true
	preview.wearing = {slot: item}
	preview.head_only = slot == "hat"
	preview.clothes_only = slot == "suit"
	preview.extras_only = slot == "extra"
	# Big enough for an exact 3x of a hat or an extra, 4x of clothes.
	preview.custom_minimum_size = Vector2(96, 108)
	tile.add_child(preview)
	var badge := SlotBadge.new()
	badge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preview.add_child(badge)
	_ignore_mouse(tile)
	tile.mouse_filter = Control.MOUSE_FILTER_STOP
	var row := {tile = tile, slot = slot, item = item, status = null, art = preview, badge = badge, hover = false}
	tile.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_choose(slot, item))
	tile.mouse_entered.connect(func():
		row.hover = true
		_style_tile(row)
		_lift(tile, true)
		_try_on(slot, item))
	tile.mouse_exited.connect(func():
		row.hover = false
		_style_tile(row)
		_lift(tile, false)
		_try_on(slot, {}))
	_tiles.append(row)
	_filter_items.append({node = tile, item = item, scope = "style"})
	_keyboard_clickable(tile)
	return tile


func _grid(columns: int) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = columns
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	return grid


## A clickable card for one item: its preview, name and status. Click to
## equip; hover to try it on (outfits) in the dressing room.
func _tile(slot: String, item: Dictionary, art: Control, detail := "") -> PanelContainer:
	var tile := PanelContainer.new()
	tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	tile.add_child(box)
	art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(art)
	var name_label := Label.new()
	name_label.text = item.name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(name_label)
	if detail:
		var detail_label := _dim_label(detail)
		detail_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(detail_label)
	var status := _dim_label("")
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(status)
	_ignore_mouse(box)

	var row := {tile = tile, slot = slot, item = item, status = status, art = art, hover = false}
	tile.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_choose(slot, item))
	tile.mouse_entered.connect(func():
		row.hover = true
		_style_tile(row)
		_lift(tile, true)
		_try_on(slot, item))
	tile.mouse_exited.connect(func():
		row.hover = false
		_style_tile(row)
		_lift(tile, false)
		_try_on(slot, {}))
	_tiles.append(row)
	_filter_items.append({node = tile, item = item, scope = "vehicles" if slot == "vehicle" else "style"})
	_keyboard_clickable(tile)
	return tile


## Lifts a tile a little towards you under the mouse, and sets it back down.
func _lift(tile: Control, up: bool) -> void:
	tile.pivot_offset = tile.size / 2.0
	var tween := tile.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(tile, "scale", Vector2.ONE * (1.04 if up else 1.0), 0.12)


func _ignore_mouse(node: Node) -> void:
	if node is Control:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_ignore_mouse(child)


## Equips an item if it's unlocked.
func _choose(slot: String, item: Dictionary) -> void:
	if slot in OUTFIT_SLOTS:
		_show_details(slot, item)
	if GameState.owns(item.id):
		if GameState.loadout[slot] != item.id:
			GameState.equip(slot, item.id)
			Sfx.play("pick")
	else:
		Sfx.play("nope")
		# Say why nothing happened, where the click was.
		var why := "Not yet: the %s isn't unlocked." % item.name
		var stop := Route.stop_for(item.id)
		var award := Catalog.achievement_for(item.id)
		if not stop.is_empty():
			why = "Not yet: the %s unlocks in %s." % [item.name, Route.label(stop)]
		elif not award.is_empty():
			why = "Not yet: the %s comes with the %s award." % [item.name, award.name]
		if slot in OUTFIT_SLOTS and _try_label:
			# The panel already says where it comes from.
			_try_label.text = "Not yet unlocked. " + _try_label.text
		elif _choice_label:
			_choice_label.text = why


## "Free", "Unlocked", "Unlocks in Tulsa, OK"...
func _status_text(item: Dictionary) -> String:
	var text := "Free" if item.get("free", false) else (
			"Unlocked" if GameState.owns(item.id) else GameState.unlock_hint(item.id))
	if item.get("tint", false):
		text += " · any colour"
	return text


func _style_tile(row: Dictionary) -> void:
	var equipped: bool = GameState.loadout[row.slot] == row.item.id
	var owned := GameState.owns(row.item.id)
	row.tile.add_theme_stylebox_override("panel", UiTheme.cubby(equipped, owned, row.hover))
	row.art.modulate.a = 1.0 if owned else 0.45
	if row.has("badge"):
		row.badge.locked = not owned
		row.badge.worn = equipped
		row.badge.queue_redraw()
	if row.status:
		row.status.text = ("Riding" if row.slot == "vehicle" else "Wearing") if equipped else _status_text(row.item)
		row.status.add_theme_color_override("font_color", UiTheme.GOLD if equipped else UiTheme.DIM_TEXT)


## Shows an outfit item on the big preview while the mouse is over it, and
## says about it in the panel below; then back to the one last clicked.
func _try_on(slot: String, item: Dictionary) -> void:
	if not slot in OUTFIT_SLOTS or _dressing == null:
		return
	if item.is_empty():
		_dressing.wearing.erase(slot)
		_show_details(_detail_slot, _detail_item)
	else:
		_dressing.wearing[slot] = item
		_fill_details(slot, item)
	_dressing.queue_redraw()


## Makes `item` the one the panel by the preview is about.
func _show_details(slot: String, item: Dictionary) -> void:
	_detail_slot = slot
	_detail_item = item
	if _detail_name:
		_fill_details(slot, item)


## The name, where it comes from, and a button to wear it.
func _fill_details(slot: String, item: Dictionary) -> void:
	if item.is_empty():
		return
	_detail_name.text = item.name
	var lines := []
	var stop := Route.stop_for(item.id)
	var award := Catalog.achievement_for(item.id)
	if item.get("free", false):
		lines.append("Free, from the start.")
	elif not stop.is_empty():
		lines.append("%s %s, on %s." % ["Picked up in" if GameState.owns(item.id) else "Unlocks in", Route.label(stop),
				Route.trip_of(stop).name])
	elif not award.is_empty():
		lines.append("%s the %s award: %s" % ["Came with" if GameState.owns(item.id) else "Comes with", award.name,
				award.get("desc", "")])
	if item.get("tint", false):
		lines.append("Comes in any colour: pick it above the clothes.")
	if item.get("desc", ""):
		lines.append(item.desc)
	_try_label.text = "\n".join(lines)
	var worn: bool = GameState.loadout[slot] == item.id
	_detail_button.disabled = worn or not GameState.owns(item.id)
	_detail_button.text = "Wearing it" if worn else ("Wear it" if GameState.owns(item.id) else "Locked")


func _swatch_grid(key: String, colors: Array, columns: int) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	for i in colors.size():
		var button := Button.new()
		button.custom_minimum_size = Vector2(28, 28)
		button.tooltip_text = "Colour %d" % (i + 1)
		button.pressed.connect(func():
			GameState.set_look(key, i)
			Sfx.play("pick"))
		grid.add_child(button)
		_swatches.append({button = button, key = key, index = i, color = Color(colors[i])})
	return grid


func _refresh_look() -> void:
	var look := GameState.look
	for row in _look_tiles:
		_style_look_tile(row)
	for swatch in _swatches:
		var chosen: bool = look[swatch.key] == swatch.index
		var box := UiTheme._box(swatch.color, 4 if chosen else 2, 6)
		box.border_color = UiTheme.GOLD if chosen else UiTheme.OUTLINE
		for state in ["normal", "hover", "pressed", "focus"]:
			swatch.button.add_theme_stylebox_override(state, box)
	if _blush_toggle:
		_blush_toggle.set_pressed_no_signal(look.blush)


func _build_vehicle_tab(tab: VBoxContainer) -> void:
	tab.add_child(_filter_bar("vehicles", "Search vehicles, paint and decals"))
	_add_empty_note(tab, "vehicles")
	var pages := _sub_pages(tab, ["Rides", "Paint and decals", "Engine"], [_build_paint_page, _build_engine_page])
	_page_sets["vehicles"] = pages.slice(0, 2)
	var list: VBoxContainer = pages[0]
	var heading := _add_heading(list, "Vehicles")
	var hint := _dim_label("Each key moves you as far as the best vehicle you've unlocked goes, whichever one you ride.")
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(hint)
	_filter_sections.append({nodes = [heading, hint], items = Catalog.VEHICLES, scope = "vehicles"})
	var grid := _grid(3)
	list.add_child(grid)
	for item in Catalog.VEHICLES:
		var art: Control
		if item.id == "feet":
			art = PilotPreview.new()
			art.follow_loadout = true
			art.custom_minimum_size = PREVIEW_SIZE
		else:
			art = _layer_stack(_vehicle_layers(item.id, null), PREVIEW_SIZE)
		grid.add_child(_tile("vehicle", item, art, "%s ft per key · %s" % [Fmt.number(item.feet), item.desc]))


## The Vehicles tab's paint and decals page: a car to try them on, and
## a swatch or button for each.
func _build_paint_page(list: VBoxContainer) -> void:
	var paint_heading := _add_heading(list, "Paint and decals")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	list.add_child(row)
	_filter_sections.append({nodes = [paint_heading, row], items = Catalog.PAINTS + Catalog.DECALS,
			scope = "vehicles"})
	var car: Dictionary = Vehicle.load_frames("car", "front")[0]
	var stack := _layer_stack([[car.paint, null, true], [car.lines, Color.WHITE, false], [car.lines, Color.WHITE, false]],
			Vector2(200, 128))
	_car_decal = stack.get_child(2)
	var car_card := _card(stack)
	car_card.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(car_card)
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.add_theme_constant_override("separation", 6)
	row.add_child(side)
	_choice_label = _dim_label("")
	_choice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side.add_child(_choice_label)
	var paint_label := _dim_label("Paint (every vehicle)")
	side.add_child(paint_label)
	_filter_sections.append({nodes = [paint_label], items = Catalog.PAINTS, scope = "vehicles"})
	for group in _groups(Catalog.PAINTS):
		var label := _group_label(side, group[0], group[1])
		var swatches := HFlowContainer.new()
		swatches.add_theme_constant_override("h_separation", 5)
		swatches.add_theme_constant_override("v_separation", 5)
		side.add_child(swatches)
		_filter_sections.append({nodes = [label, swatches], items = group[1], scope = "vehicles"})
		for item in group[1]:
			var button := Button.new()
			button.custom_minimum_size = Vector2(36, 36)
			if item.color == "rainbow":
				button.icon = _rainbow_icon()
				button.expand_icon = true
			_add_choice(button, "paint", item)
			swatches.add_child(button)
	var decal_label := _dim_label("Car decals")
	side.add_child(decal_label)
	_filter_sections.append({nodes = [decal_label], items = Catalog.DECALS, scope = "vehicles"})
	for group in _groups(Catalog.DECALS):
		var label := _group_label(side, group[0], group[1])
		var decals := HFlowContainer.new()
		decals.add_theme_constant_override("h_separation", 6)
		decals.add_theme_constant_override("v_separation", 6)
		side.add_child(decals)
		_filter_sections.append({nodes = [label, decals], items = group[1], scope = "vehicles"})
		for item in group[1]:
			var button := Button.new()
			button.text = item.name
			_add_choice(button, "decal", item)
			decals.add_child(button)


func _build_engine_page(page: VBoxContainer) -> void:
	var engine := VBoxContainer.new()
	page.add_child(engine)
	_add_heading(engine, "Engine (speeds up every vehicle and multiplies feet per key)")
	for level in range(1, Catalog.ENGINE_LEVELS.size()):
		var info: Dictionary = Catalog.ENGINE_LEVELS[level]
		var engine_row := _add_row(engine, info.name, "%s · %s speed and feet per key" % [GameState.unlock_hint(info.id),
				("x%.1f" % info.multiplier).trim_suffix(".0")])
		_engine_rows.append({button = engine_row.button, level = level})


## A search box and a "Show" picker (everything, unlocked, locked or one
## trip's) that narrow the items listed in `scope`.
func _filter_bar(scope: String, hint: String) -> HBoxContainer:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	var search := LineEdit.new()
	search.name = "Search"
	search.placeholder_text = hint
	search.clear_button_enabled = true
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search.text_changed.connect(func(text: String):
		_filters[scope].text = text.strip_edges().to_lower()
		_build_scope(scope)
		_apply_filters())
	bar.add_child(search)
	var picker := OptionButton.new()
	picker.tooltip_text = "Show only some items"
	picker.fit_to_longest_item = false
	picker.clip_text = true
	picker.custom_minimum_size = Vector2(150, 0)
	for option in filter_options():
		picker.add_item(option)
	picker.item_selected.connect(func(index: int):
		_filters[scope].show = index
		_build_scope(scope)
		_apply_filters())
	bar.add_child(picker)
	return bar


## The "Show" choices: everything, unlocked, locked, then where items come from.
static func filter_options() -> Array:
	var options := ["Everything", "Unlocked", "Still locked", "To start with, and awards"]
	for trip in Route.TRIPS:
		options.append(trip.name)
	options.append(GIFT_SHOPS)
	return options


const GIFT_SHOPS := "Gift shops"


## Whether `item` passes a filter: `text` (lower case) found in its name,
## description or trip, and `show_index` an index into filter_options().
static func filter_match(item: Dictionary, text: String, show_index: int) -> bool:
	var stop := Route.stop_for(item.id)
	var trip_name: String = "" if stop.is_empty() else Route.trip_of(stop).name
	var sold := GiftShop.for_paint(item.id)
	if not sold.is_empty():
		trip_name = Route.find_trip(sold.trip).name
	match show_index:
		1:
			if not GameState.owns(item.id):
				return false
		2:
			if GameState.owns(item.id):
				return false
		3:
			if not stop.is_empty() or not sold.is_empty():
				return false
		_:
			if show_index == 4 + Route.TRIPS.size():
				if sold.is_empty():
					return false
			elif show_index >= 4 and (trip_name != Route.TRIPS[show_index - 4].name or not sold.is_empty()):
				return false
	if text.is_empty():
		return true
	for words in [item.name, item.get("desc", ""), trip_name]:
		if text in String(words).to_lower():
			return true
	return false


func _add_empty_note(list: VBoxContainer, scope: String) -> void:
	var note := _dim_label("Nothing matches. Try another word, or show everything.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.visible = false
	list.add_child(note)
	_filter_empty[scope] = note


## Shows the items that match each tab's filter, and hides headings and
## groups left with nothing in them.
func _apply_filters() -> void:
	var shown := {}
	for scope in _filters:
		shown[scope] = 0
	var matches := {}
	for entry in _filter_items:
		var filter: Dictionary = _filters[entry.scope]
		var ok := filter_match(entry.item, filter.text, filter.show)
		entry.node.visible = ok
		matches[entry.item.id] = ok
		if ok:
			shown[entry.scope] += 1
	for section in _filter_sections:
		var filter: Dictionary = _filters[section.scope]
		var on: bool
		if section.items.is_empty():
			on = filter.text.is_empty() and filter.show == 0
		else:
			on = section.items.any(func(item): return matches.get(item.id, false))
		for node in section.nodes:
			node.visible = on
	for scope in _filter_empty:
		_filter_empty[scope].visible = shown[scope] == 0
	# A search turns to a page with something to show, if this one has nothing.
	for scope in _page_sets:
		var filter: Dictionary = _filters[scope]
		if filter.text.is_empty() and filter.show == 0:
			continue
		var counts := []
		var current := -1
		for page in _page_sets[scope]:
			if page.visible:
				current = counts.size()
			var count := 0
			for entry in _filter_items:
				if entry.scope == scope and entry.node.visible and page.is_ancestor_of(entry.node):
					count += 1
			counts.append(count)
		if current >= 0 and counts[current] == 0:
			for i in counts.size():
				if counts[i] > 0:
					_show_page(_page_sets[scope][i])
					break


## A paint swatch or decal button: click to equip, hover to see it on the car.
func _add_choice(button: Button, slot: String, item: Dictionary) -> void:
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(_choose.bind(slot, item))
	button.mouse_entered.connect(func():
		if slot == "paint":
			_paint_try = item.id
		else:
			_decal_try = item
		_refresh_choices(slot, item))
	button.mouse_exited.connect(func():
		_paint_try = null
		_decal_try = null
		_refresh_choices())
	_choices.append({button = button, slot = slot, item = item})
	_filter_items.append({node = button, item = item, scope = "vehicles"})


func _rainbow_icon() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color("ff6b6b"), Color("f7cf4a"), Color("79cf6c"), Color("6cc0e6"),
			Color("a06ccc")])
	gradient.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75, 1.0])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 24
	texture.height = 24
	return texture


## Updates the paint swatches, decal buttons and the preview car, and says
## what's under the mouse (`hovered`, in `hovered_slot`) or what's equipped.
func _refresh_choices(hovered_slot := "", hovered := {}) -> void:
	if _choice_label == null:
		return
	for choice in _choices:
		var item: Dictionary = choice.item
		var equipped: bool = GameState.loadout[choice.slot] == item.id
		var owned := GameState.owns(item.id)
		# Restyled only when it changes: there are well over a hundred.
		var look := "%s%s%s" % [equipped, owned, UiTheme.GOLD]
		if choice.get("look") == look:
			continue
		choice.look = look
		choice.button.modulate.a = 1.0 if owned else 0.4
		choice.button.tooltip_text = "%s · %s" % [item.name, _status_text(item)]
		if choice.slot == "paint":
			var color := UiTheme.BACKGROUND if item.color == "rainbow" else Catalog.paint_swatch(item.color)
			var box := UiTheme._box(color, 4 if equipped else 2, 8)
			box.border_color = UiTheme.GOLD if equipped else UiTheme.OUTLINE
			choice.button.begin_bulk_theme_override()
			for state in ["normal", "hover", "pressed", "focus"]:
				choice.button.add_theme_stylebox_override(state, box)
			choice.button.end_bulk_theme_override()
		else:
			choice.button.add_theme_color_override("font_color", UiTheme.GOLD if equipped else UiTheme.TEXT)
	var decal: Dictionary = _decal_try if _decal_try != null else GameState.equipped("decal")
	_car_decal.texture = load(decal.texture) if decal.texture else null
	_update_paint_previews()
	if hovered.is_empty():
		_choice_label.text = "%s paint · %s. Hover to try one on; faded ones unlock later." % [
				GameState.equipped("paint").name, GameState.equipped("decal").name]
	else:
		var on: bool = GameState.loadout[hovered_slot] == hovered.id
		_choice_label.text = "%s · %s" % [hovered.name, "Equipped" if on else _status_text(hovered)]


## The Collection tab's pages, in sections (indices into its pages).
## The Collection's pages for things that come along on the road later
## (Unfolding): page -> its step's id. Until it's come, the page says so.
const COLLECTION_ROAD_THINGS := {6: "night_sky", 8: "plates", 10: "wildlife", 11: "bingo", 12: "hitchhikers",
		13: "yard_sales", 14: "drive_ins", 15: "clouds", 16: "kites", 17: "seashells"}
const COLLECTION_SECTIONS := [
	["Road trip", [0, 1, 8, 12, 18, 9]],
	["Nature", [10, 5, 15, 17, 6]],
	["Keepsakes", [3, 2, 13, 14, 16]],
	["Shops & games", [7, 4, 11]],
]


## An album of the postcards from the trip's big stops.
func _build_postcards_tab(tab: VBoxContainer) -> void:
	var pages := _sub_pages(tab, ["Postcards", "Road signs", "Souvenirs", "Photos", "Diner menu", "Fish log", "Night sky",
			"Gift shop", "Plates", "Letters", "Field guide", "Road bingo", "Guestbook", "Knick-knacks", "Ticket stubs", "Cloud spotting", "Kites", "Shell box", "Friends"], [_build_road_signs,
			_build_souvenirs, _build_photos, _build_menu_page, _build_fish_page, _build_sky_page, _build_shop_page,
			_build_plates_page, _build_letters_page, _build_field_guide_page, _build_bingo_page, _build_guestbook_page, _build_trinkets_page, _build_stubs_page, _build_clouds_page, _build_kites_page, _build_shells_page, _build_friends_page], COLLECTION_SECTIONS)
	for i in COLLECTION_ROAD_THINGS:
		pages[i].set_meta("road_thing", COLLECTION_ROAD_THINGS[i])
	var list: VBoxContainer = pages[0]
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	list.add_child(top)
	_postcard_count = _dim_label("")
	_postcard_count.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_postcard_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_postcard_count)
	var share := Button.new()
	share.text = "Save as picture"
	share.tooltip_text = "Save your whole collection (postcards, souvenirs and totals) as one picture to share"
	share.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	top.add_child(share)
	var saved_row := HBoxContainer.new()
	saved_row.add_theme_constant_override("separation", 10)
	list.add_child(saved_row)
	var saved := _dim_label("")
	saved.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	saved.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	saved_row.add_child(saved)
	var show := Button.new()
	show.text = "Show in folder"
	show.visible = false
	saved_row.add_child(show)
	share.pressed.connect(func():
		_save_image(CollectionCard.new(), CollectionCard.card_size(), "My road-trip collection.png", saved, show))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	list.add_child(grid)
	for stop in Route.TRIPS.reduce(func(all, trip): return all + trip.stops, []):
		if not stop.get("major", false):
			continue
		var holder := VBoxContainer.new()
		holder.add_theme_constant_override("separation", 2)
		grid.add_child(holder)
		var view := Postcard.new()
		view.stop = stop
		view.opened.connect(_open_postcard.bind(stop))
		_keyboard_clickable(view)
		holder.add_child(view)
		var note := _dim_label("")
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.custom_minimum_size.x = Postcard.ART.x * Postcard.ZOOM + Postcard.BORDER * 2
		holder.add_child(note)
		_postcards.append({view = view, stop = stop, note = note})


## The diner menu page of the Collection tab: every dish you've had.
func _build_menu_page(page: VBoxContainer) -> void:
	var note := _dim_label("Some of the big stops have a diner, and your buddy pulls in for a bite of what the "
			+ "place is known for. Every dish you've had is chalked up here; hover over one to read about it.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(note)
	var board := MenuBoard.new()
	board.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	page.add_child(FitBox.wrap(board))
	page.visibility_changed.connect(board.queue_redraw)
	_listen(GameState.dish_eaten, func(_d, _f): board.queue_redraw())


## The Fish log page of the Collection tab: every kind of fish there is to catch.
func _build_fish_page(page: VBoxContainer) -> void:
	var note := _dim_label("Right-click your buddy and pick Go fishing to cast a line into the water by the road. "
			+ "When the bobber goes under, click your buddy quickly to hook the fish. Each place has its own fish, "
			+ "and the rare ones (starred) don't bite often. Hover over one to read about it.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(note)
	var board := FishLog.new()
	board.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	page.add_child(FitBox.wrap(board))


## The Night sky page of the Collection tab: meteor showers, full moons and
## the northern lights seen, and the wishes made on shooting stars.
func _build_sky_page(page: VBoxContainer) -> void:
	var note := _dim_label(("On clear nights a shooting star crosses the sky over your buddy now and then: click it to "
			+ "make a wish, and your next %d keys go twice as far. During a meteor shower there are many more, and "
			+ "a wish then logs the shower. Full moons and the northern lights are logged when you're out on a clear night.")
			% NightSky.WISH_KEYS)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(note)
	var chart := SkyLog.new()
	chart.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	page.add_child(FitBox.wrap(chart))


## The Letters page of the Collection tab: the letters your buddy wrote
## while you were away, newest first. Opening it reads them (the mailbox
## flag goes down).
const LETTERS_PAGE := 9
var _letters_list: VBoxContainer


func _build_letters_page(page: VBoxContainer) -> void:
	var note := _dim_label(("When you've been away a while (%d hours or more), %s writes you a letter about what "
			+ "they got up to at the stop they're at, and leaves it in the mailbox in the garage (its flag goes up). "
			+ "Every letter is kept here, newest first.") % [Letters.AWAY_HOURS, GameState.buddy_called("your buddy")])
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(note)
	_letters_list = VBoxContainer.new()
	_letters_list.add_theme_constant_override("separation", 14)
	page.add_child(_letters_list)
	page.visibility_changed.connect(func():
		if page.is_visible_in_tree():
			_fill_letters()
			GameState.read_letters())
	_listen(GameState.letter_arrived, func(_letter): if page.is_visible_in_tree(): _fill_letters())
	_fill_letters()


func _fill_letters() -> void:
	for child in _letters_list.get_children():
		child.queue_free()
	if GameState.letters.is_empty():
		_letters_list.add_child(_dim_label("No letters yet. Come back after a break and there'll be one waiting."))
		return
	for i in range(GameState.letters.size() - 1, -1, -1):
		var letter: Dictionary = GameState.letters[i]
		var paper := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = Color("f6efdc")
		style.border_color = Color("c9b48a")
		style.set_border_width_all(1)
		style.set_content_margin_all(18)
		style.shadow_color = Color(0, 0, 0, 0.35)
		style.shadow_size = 4
		style.shadow_offset = Vector2(2, 3)
		paper.add_theme_stylebox_override("panel", style)
		paper.custom_minimum_size.x = 560
		paper.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_letters_list.add_child(paper)
		var words := VBoxContainer.new()
		words.add_theme_constant_override("separation", 8)
		paper.add_child(words)
		var head := Label.new()
		head.text = "%s · %s%s" % [Fmt.date_text(letter.day), letter.place, "  · NEW" if not letter.read else ""]
		head.add_theme_color_override("font_color", Color("8a3328"))
		head.add_theme_font_override("font", UiTheme.FONT_BOLD)
		head.add_theme_font_size_override("font_size", 14)
		words.add_child(head)
		var text := Label.new()
		text.text = letter.text
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.custom_minimum_size.x = 520
		text.add_theme_color_override("font_color", Color("3a2a20"))
		text.add_theme_font_size_override("font_size", 16)
		words.add_child(text)


## The Field guide page of the Collection tab: the animals seen by the road.
const GUIDE_PAGE := 10


func _build_field_guide_page(page: VBoxContainer) -> void:
	var note := _dim_label("Keep an eye on the roadside: now and then an animal turns up, different ones in different "
			+ "places, and a few only come out after dark. One you haven't seen yet has a twinkle over it: click it "
			+ "before it's gone by to put it in the field guide. The starred ones are rare, and there are two legends "
			+ "of the road that hardly anybody sees. Hover over one to read about it.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(note)
	var guide := FieldGuide.new()
	guide.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	page.add_child(FitBox.wrap(guide))


## The Guestbook page of the Collection tab: the hitchhikers you've given a lift.
const GUESTBOOK_PAGE := 12


func _build_guestbook_page(page: VBoxContainer) -> void:
	var note := _dim_label("Now and then someone stands by the road with their thumb out. Click them to give them a "
			+ "lift: they ride on the back to the next stop, chatting on the way, and leave you bonus feet and a line "
			+ "in the Guestbook. Different people hitch in different places, and one only comes out after dark.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(note)
	var book := Guestbook.new()
	book.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	page.add_child(FitBox.wrap(book))


## The Friends page of the Collection tab: your visit code to give to friends,
## a box to paste theirs in, and the friends whose buddies come to visit.
const FRIENDS_PAGE := 18
var _friend_list: VBoxContainer
var _friend_note: Label
var _friend_paste: LineEdit
var _visit_code: LineEdit


func _build_friends_page(page: VBoxContainer) -> void:
	var note := _dim_label("Swap visit codes with a friend, and their buddy comes to see you: they drive up beside "
			+ "you on the road, ride along for a couple of minutes, say hi and tell you how their trip's going. "
			+ "Send your code however you like (a message, an email, a file). It only shows your buddy's look, "
			+ "ride, names and where you are on the trip, never anything you've typed.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(note)

	_add_heading(page, "Your visit code")
	_visit_code = LineEdit.new()
	_visit_code.editable = false
	_visit_code.select_all_on_focus = true
	_visit_code.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_visit_code.tooltip_text = "Give this to a friend so your buddy can visit them"
	page.add_child(_visit_code)
	var mine := HBoxContainer.new()
	mine.add_theme_constant_override("separation", 12)
	page.add_child(mine)
	var copy := Button.new()
	copy.text = "Copy code"
	copy.tooltip_text = "Copy your visit code, to paste into a message to a friend"
	copy.pressed.connect(func():
		DisplayServer.clipboard_set(GameState.visit_code())
		_show_friend_note("Copied! Paste it into a message to a friend.")
		Sfx.play("pick"))
	mine.add_child(copy)
	var save := Button.new()
	save.text = "Save as file…"
	save.tooltip_text = "Save your visit code as a little text file, to send to a friend"
	save.pressed.connect(_save_visit_file)
	mine.add_child(save)

	_add_heading(page, "Add a friend")
	var theirs := HBoxContainer.new()
	theirs.add_theme_constant_override("separation", 12)
	page.add_child(theirs)
	_friend_paste = LineEdit.new()
	_friend_paste.placeholder_text = "Paste a friend's visit code here"
	_friend_paste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_friend_paste.max_length = Friends.MAX_TEXT
	_friend_paste.text_submitted.connect(func(_text): _add_friend(_friend_paste.text))
	theirs.add_child(_friend_paste)
	var add := Button.new()
	add.text = "Add friend"
	add.pressed.connect(func(): _add_friend(_friend_paste.text))
	theirs.add_child(add)
	var open := Button.new()
	open.text = "Open a file…"
	open.tooltip_text = "Add a friend from a visit code file they sent you"
	open.pressed.connect(_open_visit_file)
	theirs.add_child(open)
	_friend_note = _dim_label("")
	_friend_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_friend_note.visible = false
	page.add_child(_friend_note)

	_add_heading(page, "Friends")
	_friend_list = VBoxContainer.new()
	_friend_list.add_theme_constant_override("separation", 8)
	page.add_child(_friend_list)
	_fill_friends()
	_listen(GameState.friends_changed, func(): _fill_friends())
	_listen(GameState.look_changed, func(): _update_visit_code())
	_listen(GameState.loadout_changed, func(): _update_visit_code())
	_listen(GameState.name_changed, func(_who): _update_visit_code())


func _update_visit_code() -> void:
	if _visit_code:
		_visit_code.text = GameState.visit_code()


func _show_friend_note(text: String) -> void:
	_friend_note.text = text
	_friend_note.visible = true


## Adds the friend whose code is in `text`, and says how it went.
func _add_friend(text: String) -> void:
	var result := GameState.add_friend(text)
	match result.get("error", ""):
		"":
			var name := Friends.buddy_called(result.friend.card)
			_show_friend_note(("Updated %s. They're on their way to see you!" if result.updated
					else "Added %s! They're on their way to see you.") % name)
			_friend_paste.text = ""
			Sfx.play("coin")
		"own":
			_show_friend_note("That's your own visit code! Give it to a friend, and paste theirs here.")
		"newer":
			_show_friend_note("That code's from a newer Desktop Buddy. Update yours to add this friend.")
		"damaged":
			_show_friend_note("That code doesn't look right: it may have been cut short or changed. "
					+ "Ask your friend to copy it again.")
		_:
			_show_friend_note("There's no visit code in that. A visit code starts with BUDDY-.")


func _fill_friends() -> void:
	_update_visit_code()
	for child in _friend_list.get_children():
		child.queue_free()
	if GameState.friends.is_empty():
		_friend_list.add_child(_dim_label("No friends yet. Add one above, and they'll come by."))
		return
	for i in range(GameState.friends.size() - 1, -1, -1):
		var friend: Dictionary = GameState.friends[i]
		var card: Dictionary = friend.card
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		_friend_list.add_child(row)
		var picture := FriendPicture.new()
		picture.card = card
		picture.custom_minimum_size = Vector2(96, 96)
		row.add_child(_card(picture))
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(words)
		var name := Label.new()
		name.text = Friends.buddy_called(card)
		name.add_theme_font_override("font", UiTheme.FONT_BOLD)
		words.add_child(name)
		var about := []
		if card.your_name != "" and card.buddy_name != "":
			about.append("%s's buddy" % card.your_name)
		var where := Friends.whereabouts(card)
		if not where.is_empty():
			about.append("Near %s on %s" % [where.place, where.trip])
		about.append("%s mi" % Fmt.with_commas(card.miles))
		var line := _dim_label(" · ".join(about.map(func(part): return tr(part))))
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.add_child(line)
		var visits: int = friend.visits
		words.add_child(_dim_label("Not been to see you yet" if visits == 0
				else ("Visited once" if visits == 1 else "Visited %d times" % visits)))
		var buttons := VBoxContainer.new()
		buttons.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(buttons)
		var visit := Button.new()
		visit.text = "Come visit"
		visit.tooltip_text = "Have their buddy come by now"
		var id: String = card.id
		visit.pressed.connect(func():
			GameState.invite_friend(id)
			_show_friend_note("%s's on the way!" % Friends.buddy_called(card)))
		buttons.add_child(visit)
		var remove := Button.new()
		remove.text = "Remove"
		remove.tooltip_text = "Take them off your friends list (you can add them again with their code)"
		remove.pressed.connect(func(): GameState.remove_friend(id))
		buttons.add_child(remove)


## A file picker for visit code files, starting in Documents.
func _visit_dialog(mode: FileDialog.FileMode, title_text: String) -> FileDialog:
	var dialog := _save_dialog(mode, title_text)
	dialog.filters = PackedStringArray(["*.txt ; Visit codes"])
	return dialog


func _save_visit_file() -> void:
	var dialog := _visit_dialog(FileDialog.FILE_MODE_SAVE_FILE, "Save your visit code")
	var named := GameState.clean_name(GameState.buddy_name).validate_filename()
	dialog.current_file = tr("%s visit code.txt") % (named if named else "Desktop Buddy")
	dialog.file_selected.connect(func(path: String):
		dialog.queue_free()
		var file := FileAccess.open(path, FileAccess.WRITE)
		if file == null:
			_show_friend_note("Couldn't save to %s, sorry." % path)
			return
		file.store_string(tr("A Desktop Buddy visit code. Open the Garage, go to Collection, then Friends, "
				+ "and paste it in (or click Open a file).\n\n%s\n") % GameState.visit_code())
		file.close()
		_show_friend_note("Saved your visit code as %s" % path))
	dialog.popup_centered()


func _open_visit_file() -> void:
	var dialog := _visit_dialog(FileDialog.FILE_MODE_OPEN_FILE, "Open a friend's visit code")
	dialog.file_selected.connect(func(path: String):
		dialog.queue_free()
		var file := FileAccess.open(path, FileAccess.READ)
		if file == null:
			_show_friend_note("Couldn't open %s, sorry." % path.get_file())
			return
		# A code's only a few hundred letters: there's no need to read a big file.
		var text := file.get_buffer(Friends.MAX_TEXT).get_string_from_utf8()
		file.close()
		_add_friend(text))
	dialog.popup_centered()


## The Shell box page of the Collection tab: the shells found beachcombing.
const SHELLS_PAGE := 17


func _build_shells_page(page: VBoxContainer) -> void:
	var note := _dim_label("On the coasts and the Great Lakes, shells wash up along the road by day. Click one to pick it "
			+ "up: every kind you find goes in this box. Each coast has its own, and some are rare.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(note)
	var box := ShellBox.new()
	box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	page.add_child(FitBox.wrap(box))


## The Kites page of the Collection tab: the kites you have, to pick one to fly.
const KITES_PAGE := 16


func _build_kites_page(page: VBoxContainer) -> void:
	var note := _dim_label("When the wind's up by day, your buddy flies a kite behind the ride: click it to loop the loop. "
			+ "Now and then a kite comes loose and blows by on a broken string: click it to catch it, and it's yours. "
			+ "Click a kite here to fly it.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(note)
	var shed := KiteShed.new()
	shed.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	page.add_child(FitBox.wrap(shed))


## The Cloud spotting page of the Collection tab: shapes seen in the clouds.
const CLOUDS_PAGE := 15


func _build_clouds_page(page: VBoxContainer) -> void:
	var note := _dim_label("On fair days clouds drift over the road, and now and then one looks like something. Click "
			+ "it before it drifts away to spot it: every shape you find goes in this log.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(note)
	var log_page := CloudLog.new()
	log_page.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	page.add_child(FitBox.wrap(log_page))


## The Ticket stubs page of the Collection tab: the films seen at drive-ins.
const STUBS_PAGE := 14


func _build_stubs_page(page: VBoxContainer) -> void:
	var note := _dim_label("After dark you'll sometimes pass a drive-in by the road, its marquee lit up. Click it to buy a "
			+ "ticket for %d Road Cash and watch the film on a screen in the sky; your buddy brings the popcorn and gives "
			% DriveIn.TICKET_CASH + "it a review after. Every film you see leaves a ticket stub here.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(note)
	var board := TicketStubs.new()
	board.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	board.mouse_filter = Control.MOUSE_FILTER_STOP
	board.tooltip_text = " "
	page.add_child(FitBox.wrap(board))


## The Knick-knacks page of the Collection tab: what you've bought at yard sales.
const TRINKETS_PAGE := 13


func _build_trinkets_page(page: VBoxContainer) -> void:
	var note := _dim_label("By day you'll sometimes pass a yard sale by the road. Click the table to have a rummage: "
			+ "there's always one knick-knack you haven't got, for a few Road Cash. Everything you buy goes in this cabinet.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(note)
	var cabinet := KnickKnacks.new()
	cabinet.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cabinet.mouse_filter = Control.MOUSE_FILTER_STOP
	cabinet.tooltip_text = " "
	page.add_child(FitBox.wrap(cabinet))


## The Road bingo page of the Collection tab: today's card.
const BINGO_PAGE := 11


func _build_bingo_page(page: VBoxContainer) -> void:
	var note := _dim_label(("Every day there's a new bingo card of things to spot on the road ahead and things to do. "
			+ "Squares mark themselves as you go: a windmill going by, a red car, a plate, an animal, a stop reached. "
			+ "Get five in a row (across, down or corner to corner) for a BINGO, worth %s keys' worth of feet, and "
			+ "mark the whole card for a blackout, worth %s more. Cars and plates are only on the card with Traffic on.")
			% [Fmt.with_commas(Bingo.LINE_KEYS), Fmt.with_commas(Bingo.BLACKOUT_KEYS)])
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(note)
	var card := BingoCard.new()
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	page.add_child(card)


## The Plates page of the Collection tab: the licence plates you've spotted.
func _build_plates_page(page: VBoxContainer) -> void:
	var note := _dim_label("Now and then a car coming the other way has a plate you can make out. If it's one you "
			+ "haven't got, it glints: click the car before it's gone to spot it, and it goes up on the board. Most are "
			+ "from where you're driving or along the trip; Alaska and Hawaii plates are rare a long way from home. "
			+ "Hover over a plate to read about it. (Turn on Traffic in Settings to see the cars.)")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(note)
	var board := PlateBoard.new()
	board.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	page.add_child(FitBox.wrap(board))


## The Gift shop page of the Collection tab: each trip's shop, open once you've
## driven that trip, selling a pennant for the garage's beam and a paint with
## a special finish, for Road Cash.
const SHOP_PAGE := 7
var _shop_cash: Label
var _shop_rows := []  # {item, swatch, button, note}


func _build_shop_page(page: VBoxContainer) -> void:
	var note := _dim_label("Every mile your buddy drives earns $1 of Road Cash. Each trip has a gift shop, open once "
			+ "you've driven that trip: buy its felt pennant to hang along the garage's beam, and a paint job with a "
			+ "special finish you can't get anywhere else. Spending Road Cash never takes away miles.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(note)
	_shop_cash = Label.new()
	_shop_cash.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_shop_cash.add_theme_font_size_override("font_size", 20)
	_shop_cash.add_theme_color_override("font_color", UiTheme.GOLD)
	page.add_child(_shop_cash)
	_shop_rows.clear()
	var items := GiftShop.items()
	for shop in GiftShop.SHOPS:
		var trip := Route.find_trip(shop[0])
		var heading := Label.new()
		heading.text = "%s gift shop" % trip.name
		heading.add_theme_font_override("font", UiTheme.FONT_BOLD)
		page.add_child(heading)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		page.add_child(row)
		for item in items.filter(func(it): return it.trip == shop[0]):
			var cell := HBoxContainer.new()
			cell.add_theme_constant_override("separation", 6)
			cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cell.tooltip_text = item.about
			row.add_child(cell)
			var swatch := ShopSwatch.new()
			swatch.item = item
			swatch.tooltip_text = item.about
			cell.add_child(swatch)
			var words := VBoxContainer.new()
			words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			words.add_theme_constant_override("separation", 2)
			cell.add_child(words)
			var name := Label.new()
			name.text = "Pennant" if item.kind == "pennant" else "%s paint" % item.name
			words.add_child(name)
			var line := HBoxContainer.new()
			line.add_theme_constant_override("separation", 6)
			words.add_child(line)
			var button := Button.new()
			button.text = "Buy $%d" % item.price
			button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			button.pressed.connect(func():
				if GameState.buy_gift(item.id):
					Sfx.play("coin"))
			line.add_child(button)
			var status := _dim_label("")
			status.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			# Wraps, so the shop's two columns fit the Garage's usual width.
			status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			line.add_child(status)
			_shop_rows.append({item = item, swatch = swatch, button = button, note = status})
	page.visibility_changed.connect(_update_shop)
	_listen(GameState.gift_bought, func(_item): _update_shop())
	_listen(GameState.feet_changed, func():
		if page.is_visible_in_tree():
			_update_shop())
	_update_shop()


func _update_shop() -> void:
	if _shop_cash == null:
		return
	var cash := "Road Cash: $%d" % GameState.road_cash
	if _shop_cash.text != cash:
		_shop_cash.text = cash
	for row in _shop_rows:
		var why := GameState.cant_buy(row.item.id)
		var bought: bool = GameState.gifts.has(row.item.id)
		var open := GameState.shop_open(row.item.trip)
		row.button.visible = not bought and open
		row.button.disabled = why != ""
		var said := ""
		if bought:
			said = "Bought ✓" if row.item.kind == "paint" else "Hanging in the garage ✓"
		elif not open or why != "":
			said = why
		if row.note.text != said:
			row.note.text = said
		if row.swatch.dim == open:
			row.swatch.dim = not open
			row.swatch.queue_redraw()


## The photos you've taken on the road, taped into a scrapbook by trip.
var _photo_note: Label
var _album: Scrapbook


func _build_photos(list: VBoxContainer) -> void:
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	list.add_child(top)
	_photo_note = _dim_label("")
	_photo_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_photo_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_photo_note)
	var take := Button.new()
	take.text = "Take a photo"
	take.tooltip_text = "Snap your buddy on the road where they are now (also on the buddy's right-click menu)"
	take.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	take.pressed.connect(func():
		if get_parent().has_method("take_photo"):
			get_parent().take_photo())
	top.add_child(take)
	var folder := Button.new()
	folder.text = "Open folder"
	folder.tooltip_text = "Open the folder your photos are saved in"
	folder.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	folder.pressed.connect(func():
		DirAccess.make_dir_recursive_absolute(Photo.folder())
		OS.shell_open(Photo.folder()))
	top.add_child(folder)
	var save_pages := Button.new()
	save_pages.text = "Save these pages"
	save_pages.tooltip_text = "Save the two pages open in the scrapbook as a picture in your Pictures folder"
	save_pages.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	top.add_child(save_pages)
	_album = Scrapbook.new()
	_album.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	list.add_child(FitBox.wrap(_album))
	var saved_row := HBoxContainer.new()
	saved_row.add_theme_constant_override("separation", 10)
	list.add_child(saved_row)
	var pages_show := Button.new()
	pages_show.text = "Show in folder"
	pages_show.visible = false
	var pages_note := _dim_label("")
	pages_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pages_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	saved_row.add_child(pages_note)
	saved_row.add_child(pages_show)
	save_pages.pressed.connect(func():
		var copy := Scrapbook.new()
		copy.open_at = _album.spread
		copy.editable = false
		_save_image(copy, Vector2(Scrapbook.WIDTH, Scrapbook.HEIGHT),
				"Scrapbook pages %d-%d.png" % [_album.spread * 2, _album.spread * 2 + 1], pages_note, pages_show))
	_listen(GameState.photo_taken, func(_photo): _refresh_photos())
	_refresh_photos()


func _refresh_photos() -> void:
	if _album == null:
		return
	_album.refresh()
	var count := _album.photo_count()
	if count == 0:
		_photo_note.text = "Your scrapbook. Press Take a photo (or right-click your buddy) to snap them on the road; " \
				+ "each one is taped in under its trip, and saved in your Pictures folder, under Desktop Buddy."
	else:
		_photo_note.text = ("%d photo%s, taped in by trip. Turn the pages with the arrows; click a photo to open it, " \
				+ "or under it to write a caption.") % [count, "" if count == 1 else "s"]


## A sticker book of every road's sign: in colour once you've driven on it.
func _build_road_signs(list: VBoxContainer) -> void:
	_road_count = _dim_label("")
	_road_count.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(_road_count)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 12)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	list.add_child(grid)
	for entry in Route.all_roads():
		var holder := VBoxContainer.new()
		holder.add_theme_constant_override("separation", 3)
		holder.custom_minimum_size.x = ROAD_TILE_WIDTH
		holder.tooltip_text = "%s, on %s" % [entry.road, " and ".join(entry.trips.map(func(trip): return trip.name))]
		grid.add_child(holder)
		var sign := StopCard.RoadSign.new()
		sign.road = entry.road
		sign.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		sign.mouse_filter = Control.MOUSE_FILTER_PASS
		holder.add_child(sign)
		var name := _dim_label(entry.road)
		name.add_theme_font_size_override("font_size", 12)
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name.custom_minimum_size.x = ROAD_TILE_WIDTH
		holder.add_child(name)
		_road_signs.append({road = entry.road, sign = sign, name = name})


## A shelf of souvenirs from the famous places along the road: a dark
## silhouette until you've driven past the place.
func _build_souvenirs(list: VBoxContainer) -> void:
	_souvenir_count = _dim_label("")
	_souvenir_count.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(_souvenir_count)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 12)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	list.add_child(grid)
	for souvenir in Souvenirs.reachable():
		var holder := VBoxContainer.new()
		holder.add_theme_constant_override("separation", 2)
		holder.custom_minimum_size.x = SOUVENIR_TILE_WIDTH
		grid.add_child(holder)
		var art := TextureRect.new()
		art.texture = Souvenirs.texture(souvenir.id)
		art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size = art.texture.get_size() * SOUVENIR_ZOOM
		art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		art.mouse_filter = Control.MOUSE_FILTER_PASS
		holder.add_child(art)
		var name := _dim_label(souvenir.name)
		name.add_theme_font_size_override("font_size", 12)
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name.custom_minimum_size.x = SOUVENIR_TILE_WIDTH
		holder.add_child(name)
		var place := _dim_label(souvenir.place)
		place.add_theme_font_size_override("font_size", 10)
		place.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		place.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		place.custom_minimum_size.x = SOUVENIR_TILE_WIDTH
		holder.add_child(place)
		holder.mouse_filter = Control.MOUSE_FILTER_STOP
		holder.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		holder.gui_input.connect(_on_souvenir_input.bind(souvenir))
		_keyboard_clickable(holder)
		_souvenirs.append({souvenir = souvenir, holder = holder, art = art, name = name})


func _on_souvenir_input(event: InputEvent, souvenir: Dictionary) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_open_souvenir(souvenir)


## A souvenir up close in its own little window: where it's from, the day
## you picked it up, and where each trip that goes by passes it.
func _open_souvenir(souvenir: Dictionary) -> void:
	if _souvenir_window == null:
		_souvenir_window = Window.new()
		_souvenir_window.theme = theme
		_souvenir_window.close_requested.connect(_souvenir_window.hide)
		_souvenir_window.wrap_controls = true
		var background := Panel.new()
		background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_souvenir_window.add_child(background)
		background.add_theme_stylebox_override("panel", UiTheme.board())
		var margin := MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		for side in ["left", "right", "top", "bottom"]:
			margin.add_theme_constant_override("margin_" + side, 16)
		_souvenir_window.add_child(margin)
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", 8)
		margin.add_child(column)
		_souvenir_art = TextureRect.new()
		_souvenir_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_souvenir_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_souvenir_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_souvenir_art.custom_minimum_size = Vector2(128, 128)
		_souvenir_art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		column.add_child(_souvenir_art)
		_souvenir_title = Label.new()
		_souvenir_title.add_theme_font_size_override("font_size", 20)
		_souvenir_title.add_theme_font_override("font", UiTheme.FONT_BOLD)
		_souvenir_title.add_theme_color_override("font_color", UiTheme.GOLD)
		_souvenir_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(_souvenir_title)
		_souvenir_note = Label.new()
		_souvenir_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_souvenir_note.custom_minimum_size.x = 340
		column.add_child(_souvenir_note)
		_souvenir_where = _dim_label("")
		_souvenir_where.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_souvenir_where.custom_minimum_size.x = 340
		column.add_child(_souvenir_where)
		var close := Button.new()
		close.text = "Close"
		close.size_flags_horizontal = Control.SIZE_SHRINK_END
		close.pressed.connect(_souvenir_window.hide)
		column.add_child(close)
		add_child(_souvenir_window)
	var found := GameState.souvenirs_found().has(souvenir.id)
	_souvenir_art.texture = Souvenirs.texture(souvenir.id)
	_souvenir_art.modulate = Color.WHITE if found else Color(0.3, 0.26, 0.42, 0.7)
	_souvenir_title.text = souvenir.name if found else "???"
	_souvenir_window.title = "Souvenir from %s" % souvenir.place
	var lines := []
	for trip in Souvenirs.trips_passing(souvenir.id):
		for mark in Souvenirs.marks(trip):
			if mark[1] == souvenir.id:
				lines.append("%s, mile %s" % [trip.name, Fmt.with_commas(int(mark[0] / Route.FEET_PER_MILE))])
				break
	if found:
		var day := GameState.souvenir_day(souvenir.id)
		_souvenir_note.text = "%s\n\n%s" % [souvenir.desc,
				"Picked up in %s on %s." % [souvenir.place, _date_text(day)] if day else "Picked up in %s." % souvenir.place]
	else:
		_souvenir_note.text = "Drive past %s to pick this one up." % souvenir.place
	_souvenir_where.text = "On the road: " + "; ".join(lines) + "."
	var base := Vector2i(372, 330)
	UiTheme.fit_window(_souvenir_window, base, base)
	_souvenir_window.show()
	_souvenir_window.move_to_center()
	_souvenir_window.grab_focus()
	Sfx.play("coin" if found else "pick")


func _refresh_souvenirs() -> void:
	var found := GameState.souvenirs_found()
	for row in _souvenirs:
		var souvenir: Dictionary = row.souvenir
		var done: bool = found.has(souvenir.id)
		row.art.modulate = Color.WHITE if done else Color(0.1, 0.08, 0.16, 0.35)
		row.name.add_theme_color_override("font_color", UiTheme.TEXT if done else UiTheme.DIM_TEXT.darkened(0.3))
		var trips := " or ".join(Souvenirs.trips_passing(souvenir.id).map(func(trip): return trip.name))
		row.holder.tooltip_text = "%s\n%s" % [souvenir.name, souvenir.desc] if done \
				else "%s\nDrive past %s on %s to pick this one up." % [souvenir.name, souvenir.place, trips]
	if _souvenir_count:
		_souvenir_count.text = "%d of %d souvenirs. Pick one up each time the road takes you past a famous place; hover over one to see where it's from, or click it for a closer look." % [
			found.size(), _souvenirs.size()]


func _refresh_road_signs() -> void:
	var driven := GameState.roads_driven_set()
	for row in _road_signs:
		var done: bool = driven.has(row.road)
		# Not driven yet: a faint outline of the sign, like an empty space in a
		# sticker book.
		row.sign.modulate = Color.WHITE if done else Color(1, 1, 1, 0.22)
		row.name.add_theme_color_override("font_color", UiTheme.TEXT if done else UiTheme.DIM_TEXT.darkened(0.3))
	if _road_count:
		_road_count.text = "%d of %d roads driven. Each road's sign goes in colour the first time you drive on it; hover over one to see which trips take it." % [
			driven.size(), _road_signs.size()]


func _refresh_postcards() -> void:
	for card in _postcards:
		var day: String = GameState.postcards.get(card.stop.id, "null")
		card.view.collected = day != "null"
		card.view.queue_redraw()
		if not card.view.collected:
			card.note.text = "Reach %s · mile %s of %s" % [card.stop.name, Fmt.with_commas(card.stop.miles),
					Route.trip_of(card.stop).name]
		elif day == "":
			card.note.text = Route.label(card.stop)
		else:
			card.note.text = "%s · collected %s" % [Route.label(card.stop), _date_text(day)]
	_refresh_road_signs()
	_refresh_souvenirs()
	_postcard_count.text = "%d of %d postcards. Reach each big stop on the trip to get its postcard; click one to see it big." % [
			GameState.postcards.size(), _postcards.size()]


## A postcard at twice the size in its own window, with what the buddy wrote
## on the back and a button to save it as a picture.
func _open_postcard(stop: Dictionary) -> void:
	if _card_window == null:
		_card_window = Window.new()
		_card_window.theme = theme
		_card_window.close_requested.connect(_card_window.hide)
		_card_window.wrap_controls = true  # grows to fit the "Saved as" line
		var background := Panel.new()
		background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_card_window.add_child(background)
		background.add_theme_stylebox_override("panel", UiTheme.board())
		var margin := MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		for side in ["left", "right", "top", "bottom"]:
			margin.add_theme_constant_override("margin_" + side, 16)
		_card_window.add_child(margin)
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", 10)
		margin.add_child(column)
		_big_card = Postcard.new()
		_big_card.big = 2.0
		_big_card.collected = true
		_big_card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		column.add_child(_big_card)
		_card_note = Label.new()
		_card_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_card_note.custom_minimum_size.x = 400
		column.add_child(_card_note)
		var buttons := HBoxContainer.new()
		buttons.add_theme_constant_override("separation", 10)
		column.add_child(buttons)
		var save := Button.new()
		save.text = "Save image"
		save.pressed.connect(_save_postcard)
		buttons.add_child(save)
		_card_show = Button.new()
		_card_show.text = "Show in folder"
		buttons.add_child(_card_show)
		var gap := Control.new()
		gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buttons.add_child(gap)
		var close := Button.new()
		close.text = "Close"
		close.pressed.connect(func(): _card_window.hide())
		buttons.add_child(close)
		_card_saved = _dim_label("")
		_card_saved.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_card_saved.custom_minimum_size.x = 400
		column.add_child(_card_saved)
		add_child(_card_window)
	_big_card.stop = stop
	_big_card.load_art()
	_big_card.queue_redraw()
	_card_window.title = "Postcard from %s" % Route.label(stop)
	var day: String = GameState.postcards.get(stop.id, "")
	var where := "Mile %s of %s." % [Fmt.with_commas(stop.miles), Route.trip_of(stop).name]
	_card_note.text = "%s\n\n%s%s" % [_postcard_message(stop), "Collected %s · " % _date_text(day) if day else "", where]
	_card_saved.text = ""
	_card_show.visible = false
	var base := Vector2i(Vector2(_big_card.custom_minimum_size) + Vector2(32, 190))
	UiTheme.fit_window(_card_window, base, base)
	_card_window.show()
	_card_window.move_to_center()
	_card_window.grab_focus()
	Sfx.play("postcard")


## What the buddy wrote on the back of the card.
func _postcard_message(stop: Dictionary) -> String:
	var trip := Route.trip_of(stop)
	if Route.feet_at(stop) == 0:
		return "Dear %s, we're off! %s starts right here. %s." % [_dear(), trip.name, stop.get("sight", "What a view")]
	if Route.is_trip_end(stop):
		return "Dear %s, we made it all the way along %s! %s. Love, %s" % [_dear(), trip.name, stop.get("sight", ""),
				GameState.buddy_called()]
	return "Dear %s, greetings from %s! %s. Wish you were here. Love, %s" % [_dear(), stop.name, stop.get("sight", ""),
			GameState.buddy_called()]


static func _dear() -> String:
	return GameState.your_name if GameState.your_name else "you"


## The years there's anything to look back on, newest first (always this one).
func _refresh_years() -> void:
	var years := {int(GameState.today().left(4)): true}
	for key in GameState.months:
		years[int(str(key).left(4))] = true
	var sorted := years.keys()
	sorted.sort()
	sorted.reverse()
	if _year_picker.item_count == sorted.size():
		_year_card.queue_redraw()
		return
	_year_picker.clear()
	for year in sorted:
		_year_picker.add_item(str(year), year)
	_year_picker.select(maxi(0, sorted.find(_year_card.year)))
	_year_card.queue_redraw()


## Saves the year in review as a PNG next to the postcards: drawn again off
## screen, at twice the size, so it's crisp whatever the Garage's size.
##
## As a postcard (`as_postcard`), it's YearPostcard instead: the year on the
## back of a postcard of a favourite stop, handy to share.
func _save_year_card(as_postcard := false) -> void:
	var card: Control
	if as_postcard:
		card = YearPostcard.new()
	else:
		card = YearCard.new()
	card.year = _year_card.year
	var file_name := ("My %d road trip postcard.png" if as_postcard else "My %d road trip.png") % card.year
	_save_image(card, YearPostcard.CARD_SIZE if as_postcard else YearCard.CARD_SIZE, file_name, _year_saved, _year_show)


## Draws `card` again off screen at twice the size and saves it as a PNG in
## Pictures/Desktop Buddy (or the save folder if there's no Pictures folder),
## then says where in `note` and offers `show` to open the folder.
func _save_image(card: Control, card_size: Vector2, file_name: String, note: Label, show_button: Button) -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(card_size * 2.0)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	var holder := Control.new()
	holder.theme = theme
	holder.scale = Vector2(2, 2)
	holder.size = card_size
	viewport.add_child(holder)
	holder.add_child(card)
	add_child(viewport)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	viewport.queue_free()
	var folder := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	folder = folder.path_join("Desktop Buddy") if folder else ProjectSettings.globalize_path("user://postcards")
	DirAccess.make_dir_recursive_absolute(folder)
	var path := folder.path_join(file_name)
	if image.save_png(path) == OK:
		note.text = "Saved as %s" % path
		show_button.visible = true
		for connection in show_button.pressed.get_connections():
			show_button.pressed.disconnect(connection.callable)
		show_button.pressed.connect(func(): OS.shell_show_in_file_manager(path))
		Sfx.play("paper")
	else:
		note.text = "Couldn't save it to %s, sorry." % folder


## Saves the whole road-trip journal as a text file next to the pictures.
func _save_journal_text() -> void:
	var folder := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	folder = folder.path_join("Desktop Buddy") if folder else ProjectSettings.globalize_path("user://postcards")
	DirAccess.make_dir_recursive_absolute(folder)
	var path := folder.path_join("Road-trip journal.txt")
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		_journal_saved.text = "Couldn't save it to %s, sorry." % folder
		return
	file.store_string(Journal.as_text(GameState.trip_log, GameState.history))
	file.close()
	_journal_saved.text = "Saved as %s" % path
	_journal_show.visible = true
	for connection in _journal_show.pressed.get_connections():
		_journal_show.pressed.disconnect(connection.callable)
	_journal_show.pressed.connect(func(): OS.shell_show_in_file_manager(path))
	Sfx.play("paper")


## Saves the big postcard as a PNG in Pictures/Desktop Buddy (or the save
## folder if there's no Pictures folder): its front, and beside it the back,
## with the buddy's note, a stamp and a postmark of the day and the mile.
func _save_postcard() -> void:
	var card := SavedPostcard.new()
	card.stop = _big_card.stop
	card.message = _postcard_message(card.stop)
	card.day = GameState.postcards.get(card.stop.id, "")
	_save_image(card, SavedPostcard.card_size(), "Postcard from %s.png" % card.stop.name, _card_saved, _card_show)


## "2026-12-14" -> "Dec 14" (with the year if it isn't this year).
static func _date_text(day: String) -> String:
	return Fmt.date_text(day)


func _build_achievements_tab(list: VBoxContainer) -> void:
	_awards_list = list
	# The passport: a stamp for every state and province you've been to.
	_add_heading(list, "Passport")
	var passport_row := HBoxContainer.new()
	passport_row.add_theme_constant_override("separation", 10)
	list.add_child(passport_row)
	var save_passport := Button.new()
	save_passport.text = "Save as picture"
	save_passport.tooltip_text = "Save your passport as a picture in your Pictures folder"
	passport_row.add_child(save_passport)
	var passport_show := Button.new()
	passport_show.text = "Show in folder"
	passport_show.visible = false
	passport_row.add_child(passport_show)
	var passport_note := _dim_label("")
	passport_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	passport_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	passport_row.add_child(passport_note)
	save_passport.pressed.connect(func(): _save_image(Passport.new(), Vector2(Passport.WIDTH, Passport.HEIGHT),
			"My road trip passport.png", passport_note, passport_show))
	var passport := Passport.new()
	passport.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	list.add_child(FitBox.wrap(passport))
	# The sticker book: every award's sticker, filled in as you earn them.
	_add_heading(list, "Sticker book")
	var book := HFlowContainer.new()
	book.add_theme_constant_override("h_separation", 4)
	book.add_theme_constant_override("v_separation", 4)
	list.add_child(book)
	_awards_count = _dim_label("")
	_awards_count.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(_awards_count)
	_awards_todo = _add_heading(list, "Still to earn")
	_awards_done = _add_heading(list, "Earned")
	for ach in Catalog.ACHIEVEMENTS:
		var reward: String = "+%s ft" % Fmt.with_commas(ach.feet) if ach.has("feet") else Catalog.find_any(ach.item).name
		var holder := VBoxContainer.new()
		list.add_child(holder)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		holder.add_child(row)
		var badge := AwardBadge.new()
		badge.achievement = ach
		badge.custom_minimum_size = Vector2(48, 48)
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(badge)
		var sticker := AwardBadge.new()
		sticker.achievement = ach
		sticker.custom_minimum_size = Vector2(44, 44)
		sticker.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		book.add_child(sticker)
		sticker.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				_show_award(holder))
		var text := VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(text)
		var name_label := Label.new()
		name_label.text = ach.name
		text.add_child(name_label)
		var about := _dim_label("%s · Reward: %s" % [ach.desc, reward])
		about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.add_child(about)
		var progress := _dim_label("")
		text.add_child(progress)
		var bar := _progress_bar()
		text.add_child(bar)
		var status := Label.new()
		status.custom_minimum_size = Vector2(70, 0)
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		status.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(status)
		holder.add_child(HSeparator.new())
		_achievement_rows.append({achievement = ach, status = status, progress = progress, bar = bar, holder = holder,
				badge = badge, sticker = sticker})


## Scrolls the Awards tab to an award's row, from its sticker.
func _show_award(holder: Control) -> void:
	var scroll := _awards_list.get_parent()
	if scroll is ScrollContainer:
		scroll.ensure_control_visible(holder)
	Sfx.play("pick")


## The awards still to earn come first, the nearest to done at the top, then
## the ones earned, each kept in the catalog's order otherwise.
static func award_order(rows: Array) -> Array:
	var order := range(rows.size())
	order.sort_custom(func(a, b):
		var x: Dictionary = rows[a]
		var y: Dictionary = rows[b]
		if x.done != y.done:
			return y.done
		if not x.done and not is_equal_approx(x.share, y.share):
			return x.share > y.share
		return a < b)
	return order


func _refresh_awards() -> void:
	var rows := []
	var earned := 0
	for row in _achievement_rows:
		var ach: Dictionary = row.achievement
		var goal := Catalog.goal_of(ach)
		var value := mini(GameState.stat_value(ach.stat), goal)
		var done := GameState.achievements.has(ach.id)
		earned += int(done)
		row.progress.text = "%s / %s" % [Fmt.with_commas(value), Fmt.with_commas(goal)]
		row.status.text = "Done!" if done else "%d%%" % int(100.0 * value / goal)
		if row.badge.earned != done:
			row.badge.earned = done
			row.sticker.earned = done
		row.sticker.tooltip_text = "%s%s\n%s" % [ach.name, "" if done else " (not yet)", ach.desc]
		row.bar.value = 100.0 * value / goal
		row.bar.add_theme_stylebox_override("fill", UiTheme.bar_fill(UiTheme.GREEN if done else UiTheme.GOLD))
		row.status.add_theme_color_override("font_color", UiTheme.GREEN if done else UiTheme.DIM_TEXT)
		rows.append({done = done, share = float(value) / goal})
	_awards_count.text = "%d of %d awards earned." % [earned, _achievement_rows.size()]
	if earned < _achievement_rows.size():
		var next: Dictionary = _achievement_rows[award_order(rows)[0]].achievement
		_awards_count.text += " Closest: %s." % next.name
	# Put them in order, moving only what's out of place.
	var at := _awards_count.get_index() + 1
	var placed_done := false
	_awards_todo.visible = earned < _achievement_rows.size()
	_awards_list.move_child(_awards_todo, at)
	at += 1
	for index in award_order(rows):
		if rows[index].done and not placed_done:
			placed_done = true
			_awards_list.move_child(_awards_done, at)
			at += 1
		_awards_list.move_child(_achievement_rows[index].holder, at)
		at += 1
	_awards_done.visible = placed_done
	if not placed_done:
		_awards_list.move_child(_awards_done, at)


const STATS_PAGES := ["Today", "Last 14 days", "Calendar", "Where I've been", "Year", "Journal"]
const STATS_YEAR_PAGE := 4  ## "Year", in STATS_PAGES


func _build_stats_tab(tab: VBoxContainer) -> void:
	var pages := _sub_pages(tab, STATS_PAGES)
	var list: VBoxContainer = pages[0]
	_add_heading(list, "Daily goal")
	var goal_row := HBoxContainer.new()
	goal_row.add_theme_constant_override("separation", 12)
	list.add_child(goal_row)
	_goal_picker = OptionButton.new()
	for goal in GameState.DAILY_GOALS:
		_goal_picker.add_item("%s keys" % Fmt.with_commas(goal))
	_goal_picker.tooltip_text = "How many keys you'd like to type each day"
	_goal_picker.item_selected.connect(func(index): GameState.set_setting("daily_goal", GameState.DAILY_GOALS[index]))
	goal_row.add_child(_goal_picker)
	var goal_text := VBoxContainer.new()
	goal_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	goal_text.alignment = BoxContainer.ALIGNMENT_CENTER
	goal_row.add_child(goal_text)
	_goal_label = Label.new()
	goal_text.add_child(_goal_label)
	_goal_bar = _progress_bar()
	_goal_bar.custom_minimum_size.y = 18
	goal_text.add_child(_goal_bar)
	_goal_note = _dim_label("")
	_goal_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(_goal_note)

	_add_heading(list, "This week's challenge")
	_week_label = Label.new()
	_week_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(_week_label)
	_week_bar = _progress_bar()
	_week_bar.custom_minimum_size.y = 18
	list.add_child(_week_bar)
	_week_note = _dim_label("")
	_week_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(_week_note)

	_add_heading(list, "Totals")
	# A tile in a cubby for each: what it is, small, over the number, big.
	var tiles := HFlowContainer.new()
	tiles.add_theme_constant_override("h_separation", 8)
	tiles.add_theme_constant_override("v_separation", 8)
	list.add_child(tiles)
	for key in ["Keys today", "Best day", "You vs. the ghost", "Streak", "All-time keys", "Typing speed today", "Typing speed this week", "Fastest minute", "Feet per key", "Feet travelled", "Miles travelled", "Trips completed", "Top speed",
			"Throws", "Roadside stops", "Challenges won", "Focus sessions", "Items unlocked", "Achievements"]:
		var tile := PanelContainer.new()
		tile.add_theme_stylebox_override("panel", UiTheme.cubby(false, true, false))
		tile.custom_minimum_size = Vector2(196, 0)
		tiles.add_child(tile)
		var stack := VBoxContainer.new()
		stack.add_theme_constant_override("separation", 0)
		tile.add_child(stack)
		var caption := _dim_label(key)
		caption.add_theme_font_size_override("font_size", 12)
		stack.add_child(caption)
		var value := Label.new()
		value.add_theme_font_override("font", UiTheme.FONT_BOLD)
		value.add_theme_font_size_override("font_size", 22)
		value.add_theme_color_override("font_color", UiTheme.GOLD)
		value.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		stack.add_child(value)
		_stats_labels[key] = value

	list = pages[1]
	var chart_head := HBoxContainer.new()
	list.add_child(chart_head)
	_add_heading(chart_head, "Last 14 days").size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var chart_pick := OptionButton.new()
	chart_pick.add_item("Keys typed")
	chart_pick.add_item("Words per minute")
	chart_pick.tooltip_text = "What the chart shows"
	chart_head.add_child(chart_pick)
	_chart = DayChart.new()
	_chart.tooltip_text = " "  # each bar says its own (DayChart._get_tooltip)
	chart_pick.item_selected.connect(func(index):
		_chart.show_speed = index == 1
		_chart_note.text = _chart_text()
		_chart.queue_redraw())
	_chart.custom_minimum_size = Vector2(0, 200)
	list.add_child(_chart)
	_chart_note = _dim_label(_chart_text())
	_chart_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(_chart_note)

	list = pages[2]
	_add_heading(list, "A year of typing")
	_calendar = KeyCalendar.new()
	_calendar.tooltip_text = " "  # each day says its own (KeyCalendar._get_tooltip)
	list.add_child(_calendar)
	_calendar_note = _dim_label("")
	_calendar_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(_calendar_note)

	list = pages[3]
	_add_heading(list, "Where I've been")
	var travel_row := HBoxContainer.new()
	travel_row.add_theme_constant_override("separation", 10)
	list.add_child(travel_row)
	var save_travel := Button.new()
	save_travel.text = "Save image"
	save_travel.tooltip_text = "Save this map as a picture in your Pictures folder"
	save_travel.pressed.connect(func():
		_save_image(TravelMap.new(), TravelMap.CARD_SIZE, "Where I've been.png", _travel_saved, _travel_show))
	travel_row.add_child(save_travel)
	_travel_show = Button.new()
	_travel_show.text = "Show in folder"
	_travel_show.visible = false
	travel_row.add_child(_travel_show)
	_travel_map = TravelMap.new()
	_travel_map.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	list.add_child(_travel_map)
	_travel_saved = _dim_label("")
	_travel_saved.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(_travel_saved)

	list = pages[4]
	_add_heading(list, "Year in review")
	var year_row := HBoxContainer.new()
	year_row.add_theme_constant_override("separation", 10)
	list.add_child(year_row)
	_year_picker = OptionButton.new()
	_year_picker.tooltip_text = "Which year to look back on"
	_year_picker.item_selected.connect(func(index):
		_year_card.year = _year_picker.get_item_id(index)
		_year_card.queue_redraw())
	year_row.add_child(_year_picker)
	var save_year := Button.new()
	save_year.text = "Save image"
	save_year.tooltip_text = "Save this card as a picture in your Pictures folder"
	save_year.pressed.connect(_save_year_card)
	year_row.add_child(save_year)
	var save_postcard := Button.new()
	save_postcard.text = "Save as postcard"
	save_postcard.tooltip_text = "Save the year as a postcard of your favourite stop, handy for sharing"
	save_postcard.pressed.connect(_save_year_card.bind(true))
	year_row.add_child(save_postcard)
	_year_show = Button.new()
	_year_show.text = "Show in folder"
	_year_show.visible = false
	year_row.add_child(_year_show)
	_year_card = YearCard.new()
	_year_card.year = int(GameState.today().left(4))
	_year_card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	list.add_child(_year_card)
	_year_saved = _dim_label("")
	_year_saved.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(_year_saved)

	list = pages[4]
	_add_heading(list, "Road-trip journal")
	var journal_row := HBoxContainer.new()
	journal_row.add_theme_constant_override("separation", 8)
	list.add_child(journal_row)
	var save_text := Button.new()
	save_text.text = "Save as text"
	save_text.tooltip_text = "Save the whole journal as a text file in your Pictures folder"
	save_text.pressed.connect(_save_journal_text)
	journal_row.add_child(save_text)
	var save_picture := Button.new()
	save_picture.text = "Save as picture"
	save_picture.tooltip_text = "Save the last week of the journal as a picture in your Pictures folder"
	save_picture.pressed.connect(func():
		_save_image(JournalCard.new(), JournalCard.card_size(), "Road-trip journal.png", _journal_saved, _journal_show))
	journal_row.add_child(save_picture)
	_journal_show = Button.new()
	_journal_show.text = "Show"
	_journal_show.visible = false
	journal_row.add_child(_journal_show)
	_journal_saved = _dim_label("")
	_journal_saved.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(_journal_saved)
	_log_empty = _dim_label("Type to get going: each day's drive is written up here.")
	_log_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(_log_empty)
	for i in LOG_DAYS:
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 0)
		list.add_child(box)
		var title := Label.new()
		box.add_child(title)
		var detail := _dim_label("")
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(detail)
		_log_rows.append({box = box, title = title, detail = detail})


func _chart_text() -> String:
	if _chart.show_speed:
		return ("Your average speed each day, counting 5 keys as a word and only the time you were typing "
				+ "(pauses over %d seconds don't count). Hover a bar for the day's fastest minute.") % int(GameState.TYPING_PAUSE)
	return "Green days met your daily goal (the dashed line). Days with %d+ keys keep your streak going." % GameState.STREAK_MIN_KEYS


## One line per day of the trip log, newest first.
func _refresh_log() -> void:
	var days := GameState.trip_log.keys()
	days.sort()
	days.reverse()
	_log_empty.visible = days.is_empty()
	for i in _log_rows.size():
		var row: Dictionary = _log_rows[i]
		row.box.visible = i < days.size()
		if i >= days.size():
			continue
		var day: String = days[i]
		var entry: Dictionary = GameState.trip_log[day]
		var when := "Today" if day == GameState.today() else _date_text(day)
		if day == GameState.shift_day(GameState.today(), -1):
			when = "Yesterday"
		row.title.text = "%s · %s mi" % [when if when in ["Today", "Yesterday"] else Journal.title(day),
				Fmt.miles_text(entry.end - entry.start)]
		row.detail.text = Journal.day_text(entry, GameState.history.get(day, 0))


var _volume_slider: HSlider
var _volume_text: Label


## Text and window sizes for the Settings tab; 0 is "match the screen".
const UI_SIZES := [0.0, 1.0, 1.5, 2.0, 2.5, 3.0]
## What the buddy sizes (GameState.BUDDY_SCALES) are called.
const BUDDY_SIZE_NAMES := ["Match the screen", "Small", "Normal", "Big", "Huge"]
## And the buddy's own width and height: the first is "the same as its size".
const BUDDY_SHAPE_NAMES := ["Same as the size", "Small", "Normal", "Big", "Huge"]


func _build_settings_tab(tab: VBoxContainer) -> void:
	var pages := _sub_pages(tab, ["Buddy and trip", "Sizes and colours", "Updates and save"])
	var list: VBoxContainer = pages[0]
	_add_heading(list, "Sound")
	_setting_box(list, "muted", "Mute all sounds")
	_setting_box(list, "engine_sounds", "Engine sounds while you type")
	var volume_row := HBoxContainer.new()
	volume_row.add_theme_constant_override("separation", 12)
	list.add_child(volume_row)
	var volume_label := Label.new()
	volume_label.text = "Volume"
	volume_row.add_child(volume_label)
	_volume_slider = HSlider.new()
	_volume_slider.min_value = 0
	_volume_slider.max_value = 100
	_volume_slider.step = 5
	_volume_slider.custom_minimum_size.x = 220
	_volume_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_volume_slider.tooltip_text = "How loud the sounds are"
	volume_row.add_child(_volume_slider)
	_volume_text = _dim_label("")
	volume_row.add_child(_volume_text)
	_volume_slider.value_changed.connect(func(value: float):
		_volume_text.text = "%d%%" % int(value)
		if not is_equal_approx(value / 100.0, GameState.settings.volume):
			GameState.set_setting("volume", value / 100.0))
	_volume_slider.drag_ended.connect(func(_changed): Sfx.play("coin"))
	for group in SETTING_GROUPS:
		_add_heading(list, group[0])
		for entry in group[1]:
			if entry[0] in WINDOWS_ONLY_SETTINGS and OS.get_name() != "Windows":
				continue
			if entry[0] == "hide_shortcut":
				_setting_box(list, entry[0], entry[1] % Hiding.shortcut_text())
			elif entry[0] != "autostart":
				_setting_box(list, entry[0], entry[1])
			elif Autostart.is_supported():
				_setting_box(list, "autostart", Autostart.label())
			if entry[0] == "mouse_counts":
				_mouse_setting_note = _dim_label("")
				_mouse_setting_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				list.add_child(_mouse_setting_note)
				_listen(GameState.keys_counted, func(_keys): _show_mouse_steps())
		if group[0] == "The trip":
			var goal_row := HBoxContainer.new()
			goal_row.add_theme_constant_override("separation", 12)
			list.add_child(goal_row)
			var goal := Button.new()
			goal.text = "Daily goal…"
			goal.tooltip_text = "Set how many keys a day to aim for, in Stats"
			goal.pressed.connect(func(): go_to([TAB_STATS, 0]))
			goal_row.add_child(goal)
			_goal_setting_note = _dim_label("")
			goal_row.add_child(_goal_setting_note)
		if group[0] == "On the road":
			_ghost_picker = _choice_row(list, "Race a ghost of",
					GhostRace.CHOICE_NAMES,
					"A faded ghost of your buddy floats along the road where you were at this time of day then. Just for fun: falling behind costs nothing. Click it to see how far ahead or behind it is",
					func(index): GameState.set_setting("ghost", GhostRace.CHOICES[index]))
	_build_town_weather(list)
	_add_heading(list, "Breaks and focus")
	_break_picker = _choice_row(list, "Remind me to take a break",
			Breaks.BREAK_CHOICES.map(Breaks.choice_text),
			"Your buddy suggests a stretch after this long without a break (5 minutes away from the keyboard counts as one)",
			func(index): GameState.set_setting("break_every", Breaks.BREAK_CHOICES[index]))
	_focus_picker = _choice_row(list, "Focus sessions last",
			Breaks.FOCUS_CHOICES.map(func(minutes): return "%d minutes" % minutes),
			"Right-click your buddy to start one: it keeps quiet and holds off typing challenges, then tells you when to take a short break",
			func(index): GameState.set_setting("focus_minutes", Breaks.FOCUS_CHOICES[index]))
	var reset_row := HBoxContainer.new()
	reset_row.add_theme_constant_override("separation", 12)
	list.add_child(reset_row)
	var reset := Button.new()
	reset.text = "Put these back as they were"
	reset.tooltip_text = "Sound, the road and your buddy's settings go back to how they start (your trip and things are kept)"
	reset.pressed.connect(func():
		var fresh := GameState.default_settings(SETTINGS_RESET)
		for key in fresh:
			GameState.set_setting(key, fresh[key]))
	reset_row.add_child(reset)
	list = pages[1]
	_add_heading(list, "Language")
	var language_row := HBoxContainer.new()
	language_row.add_theme_constant_override("separation", 12)
	list.add_child(language_row)
	_language_picker = OptionButton.new()
	for language in Lang.LANGUAGES:
		_language_picker.add_item(language[1])
	# Each language is named in itself, so it can be found in any language.
	_language_picker.get_popup().auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_language_picker.set_item_text(0, tr(Lang.LANGUAGES[0][1]))
	_language_picker.item_selected.connect(func(index): GameState.set_setting("language", Lang.LANGUAGES[index][0]))
	language_row.add_child(_language_picker)
	var language_note := _dim_label("The language of the Garage, the menus and what your buddy says. "
			+ "Anything not translated yet stays in English.")
	language_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	language_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	language_row.add_child(language_note)
	_add_heading(list, "Buddy size")
	var buddy_size_row := HBoxContainer.new()
	buddy_size_row.add_theme_constant_override("separation", 12)
	list.add_child(buddy_size_row)
	_buddy_size_picker = OptionButton.new()
	for i in GameState.BUDDY_SCALES.size():
		_buddy_size_picker.add_item(BUDDY_SIZE_NAMES[i])
	_buddy_size_picker.item_selected.connect(func(index): GameState.set_setting("buddy_scale", GameState.BUDDY_SCALES[index]))
	buddy_size_row.add_child(_buddy_size_picker)
	var buddy_size_note := _dim_label("How big your buddy is on your desktop, with the road and everything along it. Match the screen makes it bigger on a high-resolution screen, along with the text in its speech bubbles.")
	buddy_size_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	buddy_size_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buddy_size_row.add_child(buddy_size_note)
	var shape_row := HBoxContainer.new()
	shape_row.add_theme_constant_override("separation", 12)
	list.add_child(shape_row)
	for key in ["buddy_width", "buddy_height"]:
		var label := Label.new()
		label.text = "Width" if key == "buddy_width" else "Height"
		shape_row.add_child(label)
		var picker := OptionButton.new()
		for i in GameState.BUDDY_SCALES.size():
			picker.add_item(BUDDY_SHAPE_NAMES[i])
		picker.item_selected.connect(func(index): GameState.set_setting(key, GameState.BUDDY_SCALES[index]))
		shape_row.add_child(picker)
		_buddy_shape_pickers[key] = picker
	var shape_note := _dim_label("Give your buddy a width or height of its own to make it wider, narrower, taller or shorter.")
	shape_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	shape_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shape_row.add_child(shape_note)
	_add_heading(list, "Stream mode")
	_setting_box(list, "stream_mode", "Put a plain background behind your buddy, to show them in a stream or recording")
	_stream_picker = _choice_row(list, "Background", StreamMode.COLOURS.map(func(each): return each[1]),
			"The colour behind your buddy in stream mode, for your streaming program to key out",
			func(index): GameState.set_setting("stream_colour", StreamMode.COLOURS[index][0]))
	_stream_note = _dim_label("")
	_stream_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(_stream_note)
	_add_heading(list, "Text size")
	var size_row := HBoxContainer.new()
	size_row.add_theme_constant_override("separation", 12)
	list.add_child(size_row)
	_size_picker = OptionButton.new()
	for size in UI_SIZES:
		_size_picker.add_item("Match the screen" if size == 0.0 else "%d%%" % int(size * 100))
	_size_picker.item_selected.connect(func(index): GameState.set_setting("ui_scale", UI_SIZES[index]))
	size_row.add_child(_size_picker)
	var size_note := _dim_label("How big the text and buttons are in the Garage and the big map. Pick a bigger size if the words are hard to read.")
	size_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	size_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_row.add_child(size_note)
	_add_heading(list, "Colours")
	_setting_box(list, "high_contrast", "High contrast: near-black panels, white text and bright edges")
	_setting_box(list, "colour_blind",
			"Colour-blind friendly: \"done\" is shown in blue instead of green, so it can't be mixed up with gold")
	list.add_child(_dim_label("The Garage redraws itself straight away in the new colours."))
	_add_heading(list, "Help")
	var tour_row := HBoxContainer.new()
	tour_row.add_theme_constant_override("separation", 12)
	list.add_child(tour_row)
	var tour := Button.new()
	tour.text = "Show me around"
	tour.pressed.connect(start_tour)
	tour_row.add_child(tour)
	var keys_note := _dim_label("A quick tour of the Garage. Keyboard: in the garage, the arrow keys move between things "
			+ "and Enter opens one; on a page, Ctrl+[ and Ctrl+] change page, Tab moves between buttons, Enter or Space "
			+ "picks, and Esc goes back to the garage (and from the garage, closes it).")
	keys_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	keys_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tour_row.add_child(keys_note)
	list = pages[2]
	_add_heading(list, "Updates")
	_setting_box(list, "check_updates", "Check GitHub once a day for a new version (it only asks for the version number)")
	var update_row := HBoxContainer.new()
	update_row.add_theme_constant_override("separation", 12)
	list.add_child(update_row)
	var check_now := Button.new()
	check_now.text = "Check now"
	check_now.pressed.connect(func():
		Updates.check(true)
		_refresh_updates())
	update_row.add_child(check_now)
	_update_get = Button.new()
	_update_get.text = "Get it"
	_update_get.tooltip_text = "Open the download page"
	_update_get.pressed.connect(func(): OS.shell_open(Updates.RELEASES_PAGE))
	update_row.add_child(_update_get)
	_update_label = _dim_label("")
	_update_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_update_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	update_row.add_child(_update_label)
	Updates.checked.connect(_refresh_updates)
	_add_heading(list, "Save")
	var save_row := HBoxContainer.new()
	save_row.add_theme_constant_override("separation", 12)
	list.add_child(save_row)
	var folder := Button.new()
	folder.text = "Open save folder"
	folder.pressed.connect(func(): OS.shell_open(ProjectSettings.globalize_path("user://")))
	save_row.add_child(folder)
	var export := Button.new()
	export.text = "Export save…"
	export.tooltip_text = "Save a copy of your trip and your photos as one file, to keep or to take to another computer"
	export.pressed.connect(_export_save)
	save_row.add_child(export)
	var import := Button.new()
	import.text = "Import save…"
	import.tooltip_text = "Carry on from a save exported on another computer"
	import.pressed.connect(_pick_import)
	save_row.add_child(import)
	var save_note := _dim_label("save.json is your trip; save.json.bak is the save before it, kept in case. "
			+ "To move to another computer, export here (your photos come too), then import it there.")
	save_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(save_note)
	_save_note = _dim_label("")
	_save_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_save_note.visible = false
	list.add_child(_save_note)


## Your town's real weather out of the Garage windows (TownWeather): off
## until a town is typed in.
func _build_town_weather(list: VBoxContainer) -> void:
	_add_heading(list, "Your town's weather")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	list.add_child(row)
	_town_box = LineEdit.new()
	_town_box.placeholder_text = "Your town"
	_town_box.tooltip_text = "Type a town, then press Enter. To pick one of several, add its state or country: Springfield, Illinois"
	_town_box.custom_minimum_size.x = 220
	_town_box.max_length = 80
	_town_box.text = TownWeather.town()
	_town_box.text_submitted.connect(func(text: String):
		TownWeather.find(text)
		_town_box.release_focus())
	row.add_child(_town_box)
	var show := Button.new()
	show.text = "Show its weather"
	show.pressed.connect(func(): TownWeather.find(_town_box.text))
	row.add_child(show)
	_town_off = Button.new()
	_town_off.text = "Turn off"
	_town_off.tooltip_text = "Forget the town and go back to the weather on the road"
	_town_off.pressed.connect(func():
		_town_box.text = ""
		TownWeather.forget())
	row.add_child(_town_off)
	_town_note = _dim_label("")
	_town_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(_town_note)
	_listen(TownWeather.changed, _refresh_town_weather)
	_refresh_town_weather()


func _refresh_town_weather() -> void:
	if _town_note == null:
		return
	var town := TownWeather.town()
	_town_off.visible = town != ""
	if not _town_box.has_focus() and not TownWeather.finding:
		_town_box.text = town
	var lines := []
	if TownWeather.finding:
		lines.append(tr("Looking for it…"))
	elif TownWeather.problem:
		lines.append(tr(TownWeather.problem))
	if town == "":
		lines.append(tr("Type your town to see its real weather out of the Garage windows (rain, snow, fog, sunshine). "
				+ "It's off until you do: then only the town's name and position go to Open-Meteo, a free weather service, "
				+ "while the Garage is open."))
	elif TownWeather.summary():
		lines.append(tr("Out of the windows now: %s.") % TownWeather.summary())
	elif TownWeather.fetching:
		lines.append(tr("Asking for the weather in %s…") % town)
	_town_note.text = " ".join(lines)


## A file picker for exporting and importing saves, starting in Documents.
func _save_dialog(mode: FileDialog.FileMode, title_text: String) -> FileDialog:
	var dialog := FileDialog.new()
	dialog.title = title_text
	dialog.file_mode = mode
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.use_native_dialog = true
	dialog.filters = PackedStringArray(["*.zip, *.json ; Desktop Buddy saves"])
	var documents := OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
	dialog.current_dir = documents if documents else ProjectSettings.globalize_path("user://")
	dialog.size = Vector2i(Vector2(720, 480) * content_scale_factor)
	dialog.content_scale_factor = content_scale_factor
	dialog.canceled.connect(dialog.queue_free)
	add_child(dialog)
	return dialog


func _export_save() -> void:
	var dialog := _save_dialog(FileDialog.FILE_MODE_SAVE_FILE, "Export your save")
	dialog.current_file = "Desktop Buddy save %s.zip" % GameState.today()
	dialog.file_selected.connect(func(path: String):
		dialog.queue_free()
		_show_save_note("Saved a copy as %s" % path if GameState.export_save(path) else "Couldn't save to %s, sorry." % path))
	dialog.popup_centered()


func _pick_import() -> void:
	var dialog := _save_dialog(FileDialog.FILE_MODE_OPEN_FILE, "Import a save")
	dialog.file_selected.connect(func(path: String):
		dialog.queue_free()
		_confirm_import(path))
	dialog.popup_centered()


## Says what's in the save before swapping to it, then restarts to load it.
func _confirm_import(path: String) -> void:
	var about := GameState.describe_save(path)
	if about.is_empty():
		_show_save_note("%s isn't a Desktop Buddy save." % path.get_file())
		return
	var confirm := ConfirmationDialog.new()
	confirm.title = "Import this save?"
	confirm.dialog_text = ("%s\n\nOn %s · %s mi travelled · %s keys%s%s\n\nIt replaces the trip you're on now, which is kept as "
			+ "save.json.before-import in the save folder. Desktop Buddy restarts to load it.") % [
			path.get_file(), about.trip, Fmt.with_commas(about.miles), Fmt.with_commas(about.keys),
			" · last typed %s" % _date_text(about.day) if about.day else "",
			"\n%s go in your Pictures folder." % ("1 photo" if about.photos == 1 else "%d photos" % about.photos)
			if about.photos else ""]
	confirm.dialog_autowrap = true
	confirm.ok_button_text = "Import and restart"
	confirm.content_scale_factor = content_scale_factor
	confirm.size = Vector2i(Vector2(440, 0) * content_scale_factor)
	confirm.canceled.connect(confirm.queue_free)
	confirm.confirmed.connect(func():
		confirm.queue_free()
		var problem := GameState.import_save(path)
		if problem:
			_show_save_note(problem)
			return
		OS.set_restart_on_exit(true, OS.get_cmdline_args())
		get_tree().quit())
	add_child(confirm)
	confirm.popup_centered()


func _show_save_note(text: String) -> void:
	_save_note.text = text
	_save_note.visible = true
	Sfx.play("paper")


func _refresh_updates() -> void:
	var newer := Updates.newer_version()
	_update_get.visible = newer != ""
	if Updates.checking:
		_update_label.text = "Checking…"
	elif newer:
		_update_label.text = "Version %s is out! You have %s." % [newer, Updates.current()]
	elif Updates.problem:
		_update_label.text = Updates.problem
	elif GameState.update_checked:
		_update_label.text = "You have version %s, the latest." % Updates.current()
	else:
		_update_label.text = "You have version %s." % Updates.current()


## The on/off settings on the first Settings page, in groups: [heading,
## [[setting, what it does], ...]] ("autostart" says it in its own words,
## and shows only where Desktop Buddy can start with the computer; those in
## WINDOWS_ONLY_SETTINGS show only on Windows, the one place they work).
const SETTING_GROUPS := [
	["The trip", [
		["paused", "Pause the trip (typing doesn't move you)"],
		["mouse_counts", "Mouse use counts a little too, for days of drawing or gaming (only how much it's used, never where or what you click)"],
	]],
	["On the road", [
		["roadside", "Roadside adventures: wildlife, views and treats that give you a few free feet or a burst of speed"],
		["challenges", "Typing challenges now and then (win one and your next keys count double)"],
		["traffic", "Traffic, hitchhikers and farm stands along the road"],
		["weather", "Weather on the road (rain, snow in winter, desert heat)"],
		["mishaps", "Mishaps now and then (a flat tire, an empty tank) that your typing fixes, with a bonus"],
	]],
	["Little things along the way", [
		["sky_show", "Clouds to spot, rainbows and banner planes in the sky"],
		["kites", "Kites on breezy days, and stray kites to catch"],
		["beachcombing", "Shells to pick up along the coasts"],
		["fireflies", "Fireflies to catch on summer nights"],
		["stands", "Yard sales and car washes by day, drive-in movies at night (and road dirt)"],
		["road_games", "Road games: I Spy, and a quiz at state lines"],
	]],
	["Cards, signs and maps", [
		["stop_card", "Show a card by the buddy at each stop (postcard, unlocks, the road ahead)"],
		["town_signs", "Show a town's sign as you pass through it"],
		["terrain_map", "Terrain map: the land from above, with its forests, deserts, mountains and water"],
	]],
	["Your buddy", [
		["chatty", "Chat now and then, and point things out (it still talks about stops and rewards)"],
		["pointer_play", "Play with the mouse pointer: follow it with their eyes, boop it when it rests by their head, and let your companion pounce on it"],
		["garage_at_start", "Open the Garage when Desktop Buddy starts"],
		["fullscreen_hide", "Hide and go quiet while a game, film or slideshow is full screen (keys still count)"],
		["hide_shortcut", "Hide or bring back the buddy with %s from any program (only that you pressed it reaches the game)"],
		["window_ledges", "Land on top of other windows when dropped or thrown there, and ride along when they move"],
		["screen_trips", "With more than one screen, drive over to the next one now and then"],
		["friend_visits", "Friends' buddies come to visit now and then (add friends on the Friends page of the Collection)"],
		["autostart", ""],
	]],
]
const WINDOWS_ONLY_SETTINGS := ["fullscreen_hide", "window_ledges"]
## What "Put these back" resets: everything on the first Settings page.
const SETTINGS_RESET := ["muted", "engine_sounds", "volume", "paused", "mouse_counts", "roadside", "challenges", "traffic", "weather",
		"stop_card", "town_signs", "terrain_map", "chatty", "garage_at_start", "fullscreen_hide", "hide_shortcut", "window_ledges", "screen_trips", "mishaps", "sky_show", "kites",
		"beachcombing", "fireflies", "stands", "road_games", "pointer_play", "break_every", "focus_minutes", "ghost", "friend_visits"]


## How to put the buddy in OBS, for the stream mode setting's colour.
func _stream_note_text() -> String:
	var text := "In OBS, add a Window Capture of Desktop Buddy, then right-click it, pick Filters and add %s." % StreamMode.obs_filter(GameState.settings.stream_colour)
	if OS.get_name() == "Windows":
		text += " " + "Your buddy shows in the taskbar while this is on, so OBS can find the window, and goes behind a full-screen game instead of hiding."
	return text


## A label and a drop-down of `choices` on a row; `picked` gets the index.
func _choice_row(list: VBoxContainer, text: String, choices: Array, tip: String, picked: Callable) -> OptionButton:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	list.add_child(row)
	var label := Label.new()
	label.text = text
	row.add_child(label)
	var picker := OptionButton.new()
	for choice in choices:
		picker.add_item(choice)
	picker.tooltip_text = tip
	picker.item_selected.connect(picked)
	row.add_child(picker)
	return picker


func _setting_box(list: VBoxContainer, key: String, text: String) -> void:
	var box := CheckBox.new()
	box.text = text
	box.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.toggled.connect(func(on: bool):
		if on == GameState.settings[key]:
			return
		if key == "autostart" and not Autostart.set_enabled(on):
			box.set_pressed_no_signal(not on)
			return
		GameState.set_setting(key, on))
	list.add_child(box)
	_setting_boxes[key] = box


func _refresh_settings() -> void:
	# New colours: build the Garage again in them (the buddy swaps it for a new one).
	if _built_palette != _palette_key():
		_built_palette = _palette_key()
		if is_inside_tree() and get_parent().has_method("rebuild_garage"):
			get_parent().rebuild_garage.call_deferred()
	for key in _setting_boxes:
		_setting_boxes[key].set_pressed_no_signal(GameState.settings[key])
	# Muted, the other sound settings do nothing for now: dimmed, but still
	# there to set for when the sound's back on.
	var hushed := Color(1, 1, 1, 0.45 if GameState.settings.muted else 1.0)
	if _setting_boxes.has("engine_sounds"):
		_setting_boxes.engine_sounds.modulate = hushed
	if _volume_slider:
		_volume_slider.get_parent().modulate = hushed
	if _goal_setting_note:
		_goal_setting_note.text = "Now %s keys a day." % Fmt.with_commas(GameState.settings.daily_goal)
	_show_mouse_steps()
	_size_picker.select(maxi(0, UI_SIZES.find(GameState.settings.ui_scale)))
	_buddy_size_picker.select(maxi(0, GameState.BUDDY_SCALES.find(GameState.settings.buddy_scale)))
	for key in _buddy_shape_pickers:
		_buddy_shape_pickers[key].select(maxi(0, GameState.BUDDY_SCALES.find(GameState.settings[key])))
	if _language_picker:
		for i in Lang.LANGUAGES.size():
			if Lang.LANGUAGES[i][0] == GameState.settings.language:
				_language_picker.select(i)
	if _stream_picker:
		_stream_picker.select(StreamMode.index_of(GameState.settings.stream_colour))
		_stream_note.text = _stream_note_text()
	if _break_picker:
		_break_picker.select(maxi(0, Breaks.BREAK_CHOICES.find(GameState.settings.break_every)))
		_focus_picker.select(maxi(0, Breaks.FOCUS_CHOICES.find(GameState.settings.focus_minutes)))
	if _ghost_picker:
		_ghost_picker.select(maxi(0, GhostRace.CHOICES.find(GameState.settings.ghost)))
	if _volume_slider:
		_volume_slider.set_value_no_signal(roundf(GameState.settings.volume * 100.0))
		_volume_text.text = "%d%%" % int(_volume_slider.value)
	_refresh_updates()
	# A new size takes effect straight away.
	var scale := UiTheme.ui_scale(current_screen)
	if visible and _shown_scale > 0.0 and scale != _shown_scale:
		UiTheme.fit_window(self, BASE_SIZE, BASE_MIN_SIZE)
		_keep_wide_enough()
		move_to_center()
		if _big_map and _big_map.visible:
			_open_big_map()
	_shown_scale = scale


## The builders of the tabs not built yet: tab index -> [container, builder].
var _tab_builders := {}
## The tabs built so far: index -> true.
var _built_tabs := {}


func _lazy_tab(container: Container, builder: Callable) -> void:
	var tab: Node = container if container.get_parent() == _tabs else container.get_parent()
	_tab_builders[tab.get_index()] = [container, builder]


## A tab that fills itself (no scrolling of its own): Buddy and Outfits.
func _page_holder(tabs: TabContainer, tab_name: String) -> VBoxContainer:
	var holder := VBoxContainer.new()
	holder.name = tab_name
	tabs.add_child(holder)
	return holder


## Builds tab `index` if it isn't yet, and brings it up to date.
func build_tab(index: int) -> void:
	if _built_tabs.has(index) or not _tab_builders.has(index):
		return
	_built_tabs[index] = true
	var entry: Array = _tab_builders[index]
	_tab_builders.erase(index)
	entry[1].call(entry[0])
	if entry[0].get_parent() == _tabs:
		# A page holder: its page fills the tab.
		for child in entry[0].get_children():
			child.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_refresh()
	_refresh_look()
	if visible:
		_keep_wide_enough()


## Shows tab `index`, built first if need be.
func _set_tab(index: int) -> void:
	build_tab(index)
	_tabs.current_tab = index


## Builds every tab (for the tests and the screenshot tools).
func build_all_tabs() -> void:
	for index in _tab_builders.keys():
		build_tab(index)
	for pages in _page_sets_all:
		for page in pages:
			_build_page(page)


## Fills a page made by _sub_pages that's waiting to be built.
func _build_page(page: Control) -> void:
	if not page.has_meta("build"):
		return
	var builder: Callable = page.get_meta("build")
	page.remove_meta("build")
	var road_thing: String = page.get_meta("road_thing", "")
	if road_thing != "" and not GameState.road_has(road_thing):
		var to_go := Unfolding.keys_for(road_thing) - GameState.total_keys
		var note := Label.new()
		note.text = tr("This hasn't come along on the road yet. Keep typing: it turns up in about %s more keys.") \
				% Fmt.with_commas(ceili(to_go / 1000.0) * 1000)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		page.add_child(note)
	builder.call(page)
	_refresh()
	_refresh_look()
	if visible:
		_keep_wide_enough()


## Fills the pages that a search or "Show" picker in `scope` looks through.
func _build_scope(scope: String) -> void:
	for page in _page_sets.get(scope, []):
		_build_page(page)


func _add_tab(tabs: TabContainer, tab_name: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.name = tab_name
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	return list


## Splits a page into short sub-pages, picked with a row of buttons at the
## top, so there's less to scroll through. Returns the pages (VBoxContainers);
## the first is shown. Each page's button is in its "button" meta.
## `builders` fill pages after the first (builders[0] for page 1, and so on)
## the first time they're shown, so a tab opens without waiting for them.
func _sub_pages(list: VBoxContainer, names: Array, builders := [], sections := []) -> Array:
	var section_bar: HFlowContainer = null
	if not sections.is_empty():
		section_bar = HFlowContainer.new()
		section_bar.add_theme_constant_override("h_separation", 6)
		list.add_child(section_bar)
	var bar := HFlowContainer.new()
	bar.add_theme_constant_override("h_separation", 6)
	bar.add_theme_constant_override("v_separation", 6)
	list.add_child(bar)
	var group := ButtonGroup.new()
	var pages := []
	for i in names.size():
		var button := Button.new()
		button.text = names[i]
		button.toggle_mode = true
		button.button_group = group
		button.theme_type_variation = "PageButton"
		bar.add_child(button)
		var page := VBoxContainer.new()
		page.add_theme_constant_override("separation", 6)
		page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		page.visible = i == 0
		page.set_meta("button", button)
		if i > 0 and i - 1 < builders.size():
			page.set_meta("build", builders[i - 1])
		list.add_child(page)
		pages.append(page)
		button.toggled.connect(func(on: bool):
			if on:
				_build_page(page)
			page.visible = on
			if on:
				var scroll := page.get_parent()
				while scroll and not scroll is ScrollContainer:
					scroll = scroll.get_parent()
				if scroll:
					scroll.scroll_vertical = 0)
	pages[0].get_meta("button").set_pressed_no_signal(true)
	_page_sets_all.append(pages)
	if section_bar:
		_add_sections(section_bar, bar, pages, sections)
	return pages


## Groups a row of pages into sections (`sections`: [name, [page indices]]):
## a row of section buttons over the pages' buttons, which shows only the
## open section's. Opening a page any other way opens its section too.
func _add_sections(section_bar: HFlowContainer, bar: HFlowContainer, pages: Array, sections: Array) -> void:
	var group := ButtonGroup.new()
	var section_buttons := []
	# The pages' buttons in section order.
	var order := 0
	for section in sections:
		for i in section[1]:
			bar.move_child(pages[i].get_meta("button"), order)
			order += 1
	var show_section := func(s: int) -> void:
		for i in pages.size():
			pages[i].get_meta("button").visible = i in sections[s][1]
		for n in section_buttons.size():
			section_buttons[n].set_pressed_no_signal(n == s)
	for s in sections.size():
		var button := Button.new()
		button.text = sections[s][0]
		button.toggle_mode = true
		button.button_group = group
		button.theme_type_variation = "PageButton"
		button.add_theme_font_override("font", UiTheme.FONT_BOLD)
		button.add_theme_font_size_override("font_size", 16)
		button.custom_minimum_size.x = 130
		section_bar.add_child(button)
		section_buttons.append(button)
		button.pressed.connect(func():
			show_section.call(s)
			var first: Button = pages[sections[s][1][0]].get_meta("button")
			if not first.button_pressed:
				first.button_pressed = true)
	for s in sections.size():
		for i in sections[s][1]:
			pages[i].get_meta("button").toggled.connect(func(on: bool):
				if on:
					show_section.call(s))
	show_section.call(0)


## What the Garage was built for: its colours, and the language (so text the
## Garage puts together itself is built again in a new one).
static func _palette_key() -> String:
	return "%s %s %s" % [UiTheme.high_contrast, UiTheme.colour_blind, TranslationServer.get_locale()]


## Lets the keyboard use a clickable picture as well as the mouse: Tab moves
## onto it (with a gold ring, and it's tried on as if hovered) and Enter or
## Space clicks it.
func _keyboard_clickable(control: Control) -> void:
	control.focus_mode = Control.FOCUS_ALL
	var ring := FocusRing.new()
	control.add_child(ring)
	# Tried on as if hovered, unless the mouse is on it already.
	var state := {mouse = false, faking = false}
	control.mouse_entered.connect(func():
		if not state.faking:
			state.mouse = true)
	control.mouse_exited.connect(func():
		if not state.faking:
			state.mouse = false)
	var fake_hover := func(entered: bool):
		ring.queue_redraw()
		if state.mouse:
			return
		state.faking = true
		if entered:
			control.mouse_entered.emit()
		else:
			control.mouse_exited.emit()
		state.faking = false
	control.focus_entered.connect(fake_hover.bind(true))
	control.focus_exited.connect(fake_hover.bind(false))
	control.gui_input.connect(func(event: InputEvent):
		if event is InputEventKey and event.is_action_pressed("ui_accept", false, true):
			control.accept_event()
			var click := InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.pressed = true
			click.position = control.size / 2.0
			if control.has_method("_gui_input"):
				control._gui_input(click)
			control.gui_input.emit(click))


## Shows one of the pages made by _sub_pages.
static func _show_page(page: Control) -> void:
	page.get_meta("button").button_pressed = true


func _add_heading(list: Container, text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_stylebox_override("normal", UiTheme.heading_rule())
	label.add_theme_font_override("font", UiTheme.FONT_BOLD)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", UiTheme.GOLD)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(label)
	return label


## A row with a title, a subtitle and a button on the right.
func _add_row(list: VBoxContainer, title_text: String, subtitle: String) -> Dictionary:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	list.add_child(row)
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


func _progress_bar() -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 18)
	return bar


## How many steps the mouse has added today, under its setting.
func _show_mouse_steps() -> void:
	if not _mouse_setting_note:
		return
	_mouse_setting_note.visible = GameState.settings.mouse_counts
	_mouse_setting_note.text = "A step for every %d seconds of mouse use and every %d clicks, up to %s a day. Today: %s." % [
			GameState.MOUSE_SECONDS_PER_STEP, GameState.MOUSE_CLICKS_PER_STEP,
			Fmt.with_commas(GameState.MOUSE_DAY_CAP), Fmt.with_commas(GameState.mouse_steps())]


func _dim_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", UiTheme.DIM_TEXT)
	label.add_theme_font_size_override("font_size", 14)
	return label


# --- Previews -----------------------------------------------------------------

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
	card.add_theme_stylebox_override("panel", UiTheme.recess())
	card.add_child(content)
	return card


## Stacks sprite layers on top of each other, scaled up by a whole number
## (as big as fits in `box`) so the pixels stay crisp. Paint layers use the
## paint shader; a null colour follows the equipped paint.
func _layer_stack(layers: Array, box: Vector2) -> Control:
	var stack := Control.new()
	stack.custom_minimum_size = box
	var art_size: Vector2 = layers[0][0].get_size()
	var zoom := maxf(1.0, floorf(minf(box.x / art_size.x, box.y / art_size.y)))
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
	return stack


func _update_paint_previews() -> void:
	var time := Time.get_ticks_msec() / 1000.0
	var color := GameState.paint_color(time)
	if _paint_try != null:
		var hex: String = Catalog.find_any(_paint_try).color
		color = Catalog.paint_now(hex, time, Scenery.darkness(Scenery.hour()))
	for paint in _paint_previews:
		paint.set_shader_parameter("tint", color)


# --- Refresh ------------------------------------------------------------------

func _refresh() -> void:
	if _trip_label == null:
		return
	_stale = false
	_refreshed_ms = Time.get_ticks_msec()
	if GameState.trip().id != _stops_trip:
		_build_stop_rows()
	var feet := GameState.trip_at
	var next := GameState.next_stop()
	_odometer.value = GameState.feet
	_odometer.tooltip_text = "%s ft travelled" % Fmt.with_commas(GameState.feet)
	var feet_left: int = GameState.feet_to(next)
	var trip_miles: float = GameState.trip().stops[-1].miles
	_gauge_trip.value.text = "Mile %s" % Fmt.miles_text(feet)
	_gauge_trip.bar.value = 100.0 * clampf(feet / (trip_miles * Route.FEET_PER_MILE), 0.0, 1.0)
	_gauge_trip.detail.text = "of %s · %s" % [Fmt.with_commas(trip_miles), GameState.trip().name]
	_gauge_trip.box.tooltip_text = "Mile %s of %s on %s" % [Fmt.miles_text(feet), Fmt.with_commas(trip_miles), GameState.trip().name]
	_gauge_next.value.text = Route.label(next)
	_gauge_next.detail.text = "%s ft to go" % Fmt.with_commas(feet_left)
	_gauge_next.box.tooltip_text = "Next stop: %s, %s ft to go" % [Route.label(next), Fmt.with_commas(feet_left)]
	var goal: float = GameState.settings.daily_goal
	var met: bool = GameState.goal_days.has(GameState.today())
	var goal_part := clampf(float(GameState.keys_today()) / maxf(1.0, goal), 0.0, 1.0)
	_gauge_today.value.text = "%s ft" % Fmt.with_commas(GameState.today_feet())
	_gauge_today.bar.value = 100.0 if met else 100.0 * goal_part
	_gauge_today.bar.add_theme_stylebox_override("fill", UiTheme.bar_fill(UiTheme.GREEN if met else UiTheme.GOLD))
	_gauge_today.detail.text = "Daily goal met!" if met else "Daily goal: %d%%" % int(100.0 * goal_part)
	var extras := []
	if GameState.combo_tier > 0:
		extras.append("%s!" % GameState.COMBO_NAMES[GameState.combo_tier])
	if GameState.boost_keys > 0:
		extras.append("Double distance: %s keys left" % Fmt.with_commas(GameState.boost_keys))
	_summary_label.text = "  ·  ".join(extras)
	_summary_label.visible = not extras.is_empty()
	var best := GameState.best_vehicle()
	var how := "on foot" if best.id == "feet" else "with the %s" % best.name.to_lower()
	_how_far_label.text = "Every key you type, anywhere, moves you %s ft along %s (%s). Unlock faster rides to go farther per key." % [
			Fmt.stride_text(), GameState.trip().name, how]
	_status_label.visible = GameState.settings.paused or not KeyCounter.connected
	if GameState.settings.paused:
		_status_label.text = "The trip is paused (right-click the buddy to set off again)."
	elif not KeyCounter.connected:
		_status_label.text = "Key counter isn't connected, so typing won't move you along. See README.md."
	_hold_header_height.call_deferred()

	_refresh_trip_cards()

	# Stops on this drive's stretch of road, the way it's going: visited,
	# or still to go; those outside it (a trip of your own) aren't on it.
	var span := GameState.drive_span()
	var leg: int = absi(Route.feet_at(next) - Route.feet_at(GameState.last_stop()))
	for row in _stop_rows:
		var at: int = Route.feet_at(row.stop)
		var on_drive: bool = at >= span[0] and at <= span[1]
		var visited := GameState.driven_over(at)
		row.bar.visible = row.stop.id == next.id and not visited
		row.bar.value = 100.0 * (1.0 - GameState.feet_to(row.stop) / maxf(1.0, leg))
		if not on_drive:
			row.status.text = "Not on this drive"
			row.status.add_theme_color_override("font_color", UiTheme.DIM_TEXT)
		elif visited:
			row.status.text = "Start" if row.stop == GameState.drive_start_stop() else "Visited"
			row.status.add_theme_color_override("font_color", UiTheme.GREEN)
		else:
			row.status.text = "%s mi to go" % Fmt.miles_text(GameState.feet_to(row.stop))
			row.status.add_theme_color_override("font_color", UiTheme.GOLD if row.stop.id == next.id else UiTheme.DIM_TEXT)

	for row in _tiles:
		_style_tile(row)
	_refresh_groups()
	_refresh_choices()
	_apply_filters()
	for row in _engine_rows:
		_refresh_engine_button(row.button, row.level)
	# Only the tabs built so far.
	if _awards_count:
		_refresh_awards()
	_update_paint_previews()
	if _goal_picker:
		_refresh_stats()
	if _postcard_count:
		_refresh_postcards()
	if _log_empty:
		_refresh_log()
	if _size_picker:
		_refresh_settings()


func _refresh_engine_button(button: Button, level: int) -> void:
	button.text = "Installed" if level <= GameState.engine_level else "Locked"
	button.disabled = true


func _refresh_goal() -> void:
	var goal: int = GameState.settings.daily_goal
	var keys := GameState.keys_today()
	var done := GameState.goal_days.has(GameState.today())
	_goal_picker.select(GameState.DAILY_GOALS.find(goal))
	_goal_label.text = "Today: %s / %s keys%s" % [Fmt.with_commas(keys), Fmt.with_commas(goal), " · Done!" if done else ""]
	_goal_label.add_theme_color_override("font_color", UiTheme.GREEN if done else UiTheme.TEXT)
	_goal_bar.value = 100.0 * mini(keys, goal) / goal
	_goal_bar.add_theme_stylebox_override("fill", UiTheme.bar_fill(UiTheme.GREEN if done else UiTheme.GOLD))
	var days := GameState.goal_streak()
	var bonus := int(goal * GameState.GOAL_BONUS_SHARE * GameState.stride() * minf(1.0 + 0.1 * days, 2.0))
	var note := "Goal streak: %s. " % _days(days)
	note += "Tomorrow's goal is worth +%s ft." % Fmt.with_commas(bonus) if done else "Reaching it today is worth +%s ft." % Fmt.with_commas(bonus)
	_goal_note.text = note + " Every day in a row adds 10% more, up to double."
	_refresh_weekly()


func _refresh_weekly() -> void:
	var week := GameState.weekly()
	_week_label.text = "%s: %s%s" % [week.name, week.text, " · Done!" if week.done else ""]
	_week_label.add_theme_color_override("font_color", UiTheme.GREEN if week.done else UiTheme.TEXT)
	_week_bar.value = 100.0 * mini(week.progress, week.target) / week.target
	_week_bar.add_theme_stylebox_override("fill", UiTheme.bar_fill(UiTheme.GREEN if week.done else UiTheme.GOLD))
	var left := Weekly.days_left(GameState.today())
	var note := "So far: %s. " % Weekly.progress_text(week, week.progress)
	if week.done:
		note += "Done this week, for +%s ft. " % Fmt.with_commas(week.bonus)
	else:
		note += "%s left, worth +%s ft. " % [_days(left), Fmt.with_commas(week.bonus)]
	var season: String = week.season
	var seasonal: Dictionary = Catalog.find_any(Weekly.SEASONS[season].paint)
	if Weekly.done_in(season, GameState.weeks_done) == 0:
		note += "Your first one this %s earns the %s paint. " % [season, seasonal.get("name", "")]
	_week_note.text = note + "A new challenge every Monday. Weekly challenges done: %d." % GameState.weeks_done.size()


## How today's going against the ghost (GhostRace), for Stats: the keys
## you're ahead (+) or behind (-) it.
func _ghost_text() -> String:
	var race := GameState.ghost_race(GhostRace.seconds_of_day(Time.get_time_dict_from_system()))
	if race.is_empty():
		return "-"
	var ahead := -int(round(race.lead))
	return "%s keys" % (("+" if ahead > 0 else "") + Fmt.with_commas(ahead))


func _refresh_stats() -> void:
	_refresh_goal()
	_refresh_years()
	var values := {
		"Keys today": Fmt.with_commas(GameState.keys_today()),
		"Best day": Fmt.with_commas(GameState.best_day()),
		"You vs. the ghost": _ghost_text(),
		"Streak": _days(GameState.streak()),
		"All-time keys": Fmt.with_commas(GameState.total_keys),
		"Typing speed today": _wpm_text(GameState.wpm_on(GameState.today())),
		"Typing speed this week": _wpm_text(GameState.wpm_over(7)),
		"Fastest minute": _wpm_text(GameState.best_wpm_ever()),
		"Feet per key": Fmt.stride_text(),
		"Feet travelled": Fmt.with_commas(GameState.feet),
		"Miles travelled": Fmt.miles_text(GameState.feet),
		"Trips completed": str(GameState.trips_completed()),
		"Top speed": GameState.COMBO_NAMES[GameState.stats.max_combo] if GameState.stats.max_combo > 0 else "-",
		"Throws": Fmt.with_commas(GameState.stats.throws),
		"Roadside stops": Fmt.with_commas(GameState.stats.roadside),
		"Challenges won": Fmt.with_commas(GameState.stats.challenges),
		"Focus sessions": Fmt.with_commas(GameState.stats.focus_sessions),
		"Items unlocked": str(GameState.stat_value("items_owned")),
		"Achievements": "%d / %d" % [GameState.achievements.size(), Catalog.ACHIEVEMENTS.size()],
	}
	for key in values:
		_stats_labels[key].text = values[key]
	_chart.queue_redraw()
	_calendar.queue_redraw()
	_calendar_note.text = KeyCalendar.summary()


static func _wpm_text(wpm: int) -> String:
	return "%d words a minute" % wpm if wpm > 0 else "-"


static func _days(n: int) -> String:
	return "1 day" if n == 1 else "%d days" % n


## A postcard to save: the front as it's shown, and its back, written on.
class SavedPostcard extends Control:
	const GAP := 12.0
	const PAD := 8.0
	const INK := Color("2f4f8f")
	const POSTMARK := Color(0.55, 0.2, 0.18, 0.75)
	var stop := {}
	var message := ""
	var day := ""

	static func face_size() -> Vector2:
		return Postcard.ART * Postcard.ZOOM + Vector2(Postcard.BORDER * 2, Postcard.BORDER + Postcard.CAPTION)

	static func card_size() -> Vector2:
		var face := face_size()
		return Vector2(face.x * 2.0 + GAP + PAD * 2.0, face.y + PAD * 2.0)

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		size = card_size()
		var front := Postcard.new()
		front.stop = stop
		front.collected = true
		front.position = Vector2(PAD, PAD)
		add_child(front)

	## The words of `text` in lines no wider than `width`.
	static func wrapped(text: String, font: Font, font_size: int, width: float) -> Array:
		var lines := []
		var line := ""
		for word in text.split(" ", false):
			var longer: String = word if line == "" else line + " " + word
			if line != "" and font.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width:
				lines.append(line)
				line = word
			else:
				line = longer
		if line != "":
			lines.append(line)
		return lines

	func _draw() -> void:
		var face := face_size()
		var back := Rect2(Vector2(PAD + face.x + GAP, PAD), face)
		draw_rect(Rect2(back.position + Vector2(3, 3), back.size), Color(0, 0, 0, 0.25))
		draw_rect(back, Postcard.PAPER)
		draw_rect(back, UiTheme.OUTLINE, false, 2.0)
		var middle := back.position.x + back.size.x * 0.56
		draw_line(Vector2(middle, back.position.y + 14), Vector2(middle, back.end.y - 24), Color(Postcard.INK, 0.35), 1.0)
		var font: Font = UiTheme.FONT
		var bold: Font = UiTheme.FONT_BOLD
		# The note, slanted a little, in blue ink.
		var left := back.position.x + 10.0
		var y := back.position.y + 22.0
		for line in wrapped(message, font, 11, middle - left - 14.0):
			draw_set_transform_matrix(Transform2D(-0.03, Vector2.ONE, -0.18, Vector2(left, y)))
			draw_string(font, Vector2.ZERO, line, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, INK)
			y += 15.0
		draw_set_transform_matrix(Transform2D.IDENTITY)
		# The stamp, and the postmark over its corner: the day and the mile.
		var stamp := Rect2(Vector2(back.end.x - 38, back.position.y + 10), Vector2(28, 32))
		draw_rect(stamp, Color("e8d9b8"))
		draw_rect(stamp.grow(-3), Color("c95a3b"))
		var shield: String = Route.trip_of(stop).get("shield", "")
		draw_string(bold, stamp.position + Vector2(0, 21), shield, HORIZONTAL_ALIGNMENT_CENTER, stamp.size.x,
				13 if shield.length() <= 2 else 10, Postcard.PAPER)
		var mark := Vector2(stamp.position.x - 10, stamp.end.y - 2)
		draw_arc(mark, 21.0, 0.0, TAU, 40, POSTMARK, 1.5)
		draw_arc(mark, 17.0, 0.0, TAU, 40, POSTMARK, 1.0)
		var when := Fmt.date_text(day) if day != "" else ""
		draw_string(bold, mark + Vector2(-17, -3), when.to_upper(), HORIZONTAL_ALIGNMENT_CENTER, 34, 8, POSTMARK)
		draw_string(bold, mark + Vector2(-17, 8), "MILE %s" % Fmt.with_commas(stop.get("miles", 0)),
				HORIZONTAL_ALIGNMENT_CENTER, 34, 7, POSTMARK)
		for i in 3:
			var wy := mark.y - 8.0 + i * 8.0
			var wave := PackedVector2Array()
			for k in 9:
				wave.append(Vector2(mark.x + 23 + k * 4.0, wy + sin(k * 1.6) * 1.6))
			draw_polyline(wave, POSTMARK, 1.0)
		# Who it's to, on ruled lines.
		var rule_x := middle + 10.0
		var lines := ["To: You", "At your desk", "Wherever you type"]
		for i in lines.size():
			var ly := back.position.y + 88.0 + i * 24.0
			draw_line(Vector2(rule_x, ly + 3), Vector2(back.end.x - 10, ly + 3), Color(Postcard.INK, 0.3), 1.0)
			draw_set_transform_matrix(Transform2D(-0.02, Vector2.ONE, -0.18, Vector2(rule_x + 2, ly)))
			draw_string(font, Vector2.ZERO, lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, INK)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		draw_string(font, Vector2(back.position.x + 10, back.end.y - 10),
				"%s · %s" % [Route.label(stop), Route.trip_of(stop).name], HORIZONTAL_ALIGNMENT_LEFT, back.end.x - left - 10.0, 8,
				Color(Postcard.INK, 0.55))


## A finished drive as a page of a road-trip journal, saved as a picture:
## the trip's map, when and how long, the miles, your typing on it, the
## ride, who you met and what you ate, a few of the photos you took on it
## (or its postcards, if you took none) and the souvenirs you found.
class TripPage extends Control:
	const SIZE := Vector2(640, 470)
	const PAPER := Color("fbf3df")
	const INK := Color("3b2a4a")
	const FADED := Color("7a6a5a")
	const RULE := Color(0.55, 0.65, 0.8, 0.28)
	const MARGIN := Color(0.85, 0.35, 0.35, 0.35)
	const SNAP := Vector2(132, 92)
	const SNAPS := 4
	var run := {}
	var _facts := {}
	var _snaps: Array[Texture2D] = []

	## What a drive is called in the trip log: "Drive 2", "Drive 3, backwards"
	## or "Your own trip, Barstow to Kingman".
	static func run_title(run: Dictionary) -> String:
		var own: Array = run.get("part", [])
		if own.size() != 2:
			return "Drive %d" % run.drive
		var a := Route.find(own[0])
		var b := Route.find(own[1])
		var back: bool = a.get("miles", 0) > b.get("miles", 0)
		var stops: Array = Route.find_trip(run.trip).stops
		if back and a.get("id") == stops[-1].id and b.get("id") == stops[0].id:
			return "Drive %d, backwards" % run.drive
		return "Your own trip%s, %s to %s" % [" backwards" if back else "", a.get("name", "?"), b.get("name", "?")]

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		size = SIZE
		_facts = GameState.run_page(run)
		var map := TripCard.new()
		map.trip = Route.find_trip(run.trip)
		map.map_only = true
		map.position = Vector2(30, 80)
		add_child(map)
		for photo in _facts.photos.slice(-SNAPS):
			var image := Image.load_from_file(photo.file) if FileAccess.file_exists(photo.file) else null
			if image:
				_snaps.append(ImageTexture.create_from_image(image))
		if _snaps.is_empty():
			for id in run.postcards.slice(0, SNAPS):
				var path := "res://art/postcards/%s.png" % id
				if ResourceLoader.exists(path):
					_snaps.append(load(path))

	## The page's lines about the drive: [[label, text], ...].
	static func lines(run: Dictionary, facts: Dictionary) -> Array:
		var out := []
		var when := Fmt.date_text(run.ended)
		if run.began != "" and run.began != run.ended:
			when = "%s to %s" % [Fmt.date_text(run.began), when]
		out.append(["When", "%s%s" % [when, " (%s)" % ("1 day" if run.days == 1 else "%d days" % run.days) if run.days > 0 else ""]])
		out.append(["Miles", Fmt.with_commas(facts.miles)])
		if run.best_day != "" and run.best_miles > 0:
			out.append(["Best day", "%s, %s miles" % [Fmt.date_text(run.best_day), Fmt.with_commas(run.best_miles)]])
		var ride := Catalog.find("vehicle", run.ride)
		if not ride.is_empty():
			out.append(["Mostly by", ride.name])
		if facts.keys > 0:
			var typed := "%s keys" % Fmt.with_commas(facts.keys)
			if facts.wpm > 0:
				typed += ", up to %d words a minute" % facts.wpm
			out.append(["Typed", typed])
		if not facts.pets.is_empty():
			out.append(["Met", Journal._and_list(facts.pets.map(func(id): return Catalog.find_any(id).get("name", id)))])
		if not facts.dishes.is_empty():
			out.append(["Ate", Journal._and_list(facts.dishes.map(func(id): return Diners.find(id).get("name", id).to_lower()))])
		var got := []
		for part in [[run.postcards.size(), "1 postcard", "%d postcards"], [run.souvenirs.size(), "1 souvenir", "%d souvenirs"],
				[run.unlocked.size(), "1 reward", "%d rewards"]]:
			if part[0] > 0:
				got.append(part[1] if part[0] == 1 else part[2] % part[0])
		if not got.is_empty():
			out.append(["New", Journal._and_list(got)])
		return out

	func _draw() -> void:
		var font: Font = UiTheme.FONT
		var bold: Font = UiTheme.FONT_BOLD
		var page := Rect2(Vector2(6, 6), SIZE - Vector2(12, 12))
		draw_rect(Rect2(page.position + Vector2(4, 4), page.size), Color(0, 0, 0, 0.3))
		draw_rect(page, PAPER)
		var y := page.position.y + 64.0
		while y < page.end.y - 8.0:
			draw_line(Vector2(page.position.x + 4, y), Vector2(page.end.x - 4, y), RULE, 1.0)
			y += 22.0
		draw_line(Vector2(page.position.x + 18, page.position.y), Vector2(page.position.x + 18, page.end.y), MARGIN, 1.5)
		draw_rect(page, UiTheme.OUTLINE, false, 2.0)
		# Tape at the top corners.
		for corner in [Vector2(page.position.x + 30, page.position.y - 2), Vector2(page.end.x - 90, page.position.y - 2)]:
			draw_rect(Rect2(corner, Vector2(60, 16)), Color(0.95, 0.9, 0.7, 0.75))
		var trip := Route.find_trip(run.trip)
		draw_string(bold, Vector2(30, 46), trip.get("name", ""), HORIZONTAL_ALIGNMENT_LEFT, SIZE.x - 200, 22, INK)
		draw_string(font, Vector2(30, 66), "%s · %s to %s" % [TripPage.run_title(run), trip.get("from", ""), trip.get("to", "")],
				HORIZONTAL_ALIGNMENT_LEFT, SIZE.x - 60, 12, FADED)
		# A stamp with the trip's road number.
		var stamp := Rect2(Vector2(SIZE.x - 78, 22), Vector2(46, 52))
		draw_rect(stamp, Color("e8d9b8"))
		draw_rect(stamp.grow(-4), Color("c95a3b"))
		var shield: String = trip.get("shield", "")
		draw_string(bold, stamp.position + Vector2(0, 33), shield, HORIZONTAL_ALIGNMENT_CENTER, stamp.size.x,
				18 if shield.length() <= 2 else 13, PAPER)
		# The facts, beside the map.
		var x := 280.0
		var ly := 92.0
		for line in lines(run, _facts):
			draw_string(bold, Vector2(x, ly), line[0], HORIZONTAL_ALIGNMENT_LEFT, 84, 12, INK)
			var words := SavedPostcard.wrapped(line[1], font, 12, SIZE.x - x - 120)
			for i in words.size():
				draw_string(font, Vector2(x + 86, ly), words[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, INK)
				if i < words.size() - 1:
					ly += 16.0
			ly += 22.0
		# Photos (or postcards), taped in at a slant.
		var row_y := 278.0
		for i in _snaps.size():
			var at := Vector2(34 + i * (SNAP.x + 18), row_y)
			var tilt: float = [-0.04, 0.03, -0.02, 0.04][i % 4]
			draw_set_transform(at + SNAP / 2.0, tilt)
			var frame := Rect2(-SNAP / 2.0 - Vector2(5, 5), SNAP + Vector2(10, 22))
			draw_rect(Rect2(frame.position + Vector2(2, 2), frame.size), Color(0, 0, 0, 0.2))
			draw_rect(frame, Color.WHITE)
			var tex := _snaps[i]
			var fit := Vector2(tex.get_size())
			var crop := Rect2(Vector2.ZERO, fit)
			var want := SNAP.x / SNAP.y
			if fit.x / fit.y > want:
				crop = Rect2(Vector2((fit.x - fit.y * want) / 2.0, 0), Vector2(fit.y * want, fit.y))
			else:
				crop = Rect2(Vector2(0, (fit.y - fit.x / want) / 2.0), Vector2(fit.x, fit.x / want))
			draw_texture_rect_region(tex, Rect2(-SNAP / 2.0, SNAP), crop)
			draw_set_transform(Vector2.ZERO)
		if _snaps.is_empty():
			draw_string(font, Vector2(34, row_y + 50), "No photos on this drive. (Right-click your buddy to take one next time!)",
					HORIZONTAL_ALIGNMENT_LEFT, SIZE.x - 70, 12, FADED)
		# The souvenirs found on it.
		var sx := 34.0
		var sy := 410.0
		if not run.souvenirs.is_empty():
			draw_string(bold, Vector2(sx, sy + 24), "Found:", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, INK)
			sx += 52.0
		for id in run.souvenirs.slice(0, 12):
			var icon := Souvenirs.texture(id)
			if icon:
				draw_texture_rect(icon, Rect2(Vector2(sx, sy), Vector2(36, 36)), false)
				sx += 40.0
		draw_string(font, Vector2(page.end.x - 210, page.end.y - 10), "Desktop Buddy road-trip journal",
				HORIZONTAL_ALIGNMENT_RIGHT, 200, 9, FADED)


## A postcard: the stop's picture (art/postcards/<stop id>.png, from
## tools/make_postcards.py) at 2x in a white border, with "Greetings from" and
## a stamp. Not collected yet: a faded, blank card.
class Postcard extends Control:
	## Clicked, when it's been collected.
	signal opened
	const ART := Vector2(128, 80)
	const ZOOM := 2
	const BORDER := 7.0
	const CAPTION := 30.0
	const PAPER := Color("fbf6ea")
	const INK := Color("3b2f4a")
	var stop := {}
	var collected := false
	## How much bigger than usual to draw it.
	var big := 1.0
	var _art: Texture2D

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		custom_minimum_size = (ART * ZOOM + Vector2(BORDER * 2, BORDER + CAPTION)) * big
		load_art()

	func load_art() -> void:
		var path := "res://art/postcards/%s.png" % stop.get("id", "")
		_art = load(path) if ResourceLoader.exists(path) else null

	func _gui_input(event: InputEvent) -> void:
		if collected and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			opened.emit()
			accept_event()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_MOUSE_ENTER or what == NOTIFICATION_DRAW:
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if collected and big == 1.0 else Control.CURSOR_ARROW

	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(big, big))
		var card := Rect2(Vector2.ZERO, custom_minimum_size / big)
		var tilt := Vector2(3, 3)
		draw_rect(Rect2(card.position + tilt, card.size), Color(0, 0, 0, 0.25))
		draw_rect(card, PAPER if collected else PAPER.darkened(0.55))
		draw_rect(card, UiTheme.OUTLINE, false, 2.0)
		var photo := Rect2(Vector2(BORDER, BORDER), ART * ZOOM)
		var font := UiTheme.FONT_BOLD
		if collected and _art:
			draw_texture_rect(_art, photo, false)
			draw_rect(photo, INK, false, 1.0)
			draw_string(font, Vector2(BORDER + 2, photo.end.y + 21), "Greetings from", HORIZONTAL_ALIGNMENT_LEFT, -1, 12,
					INK.lightened(0.3))
			var after := BORDER + 8 + font.get_string_size("Greetings from", HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			draw_string(font, Vector2(after, photo.end.y + 21), stop.name, HORIZONTAL_ALIGNMENT_LEFT,
					photo.end.x - 26 - after, 16, Color("b0412e"))
			# The stamp.
			var stamp := Rect2(Vector2(photo.end.x - 22, photo.end.y + 5), Vector2(20, 22))
			draw_rect(stamp, Color("e8d9b8"))
			draw_rect(stamp.grow(-2), Color("c95a3b"))
			var number: String = Route.trip_of(stop).shield
			draw_string(font, stamp.position + Vector2(0, 15), number, HORIZONTAL_ALIGNMENT_CENTER, stamp.size.x,
					12 if number.length() <= 2 else 9, PAPER)
		else:
			draw_rect(photo, Color(0, 0, 0, 0.3))
			draw_string(font, Vector2(photo.position.x, photo.get_center().y + 8), "?", HORIZONTAL_ALIGNMENT_CENTER,
					photo.size.x, 32, PAPER.darkened(0.3))
			draw_string(font, Vector2(BORDER + 2, photo.end.y + 21), "Not collected yet", HORIZONTAL_ALIGNMENT_LEFT, -1, 12,
					PAPER.darkened(0.35))


## Bar chart of keys typed per day, or of the typing speed each day.
class DayChart extends Control:
	const DAYS := 14
	## Words per minute instead of keys.
	var show_speed := false

	func _days() -> Array:
		var today := GameState.today()
		var days := []
		for i in DAYS:
			days.append(GameState.shift_day(today, i - DAYS + 1))
		return days

	func _value(day: String) -> int:
		return GameState.wpm_on(day) if show_speed else GameState.history.get(day, 0)

	## The day's numbers when hovering its bar.
	func _get_tooltip(at: Vector2) -> String:
		var i := clampi(int(at.x / (size.x / DAYS)), 0, DAYS - 1)
		var day: String = _days()[i]
		var when := Fmt.date_text(day)
		if show_speed:
			var wpm := GameState.wpm_on(day)
			if wpm == 0:
				return "%s: not enough typing to tell" % when
			var entry: Dictionary = GameState.typing.get(day, {})
			var minutes := int(entry.get("secs", 0.0) / 60.0)
			return "%s: %d words a minute on average over %s of typing%s" % [when, wpm,
					"1 minute" if minutes == 1 else "%d minutes" % minutes,
					", %d in the fastest minute" % entry.best if entry.get("best", 0) > 0 else ""]
		var keys: int = GameState.history.get(day, 0)
		return "%s: %s keys%s" % [when, Fmt.with_commas(keys), ", goal met" if GameState.goal_days.has(day) else ""]

	func _draw() -> void:
		var font := get_theme_default_font()
		var days := _days()
		var most := 1
		for day in days:
			most = maxi(most, _value(day))
		var goal: int = GameState.settings.daily_goal
		if not show_speed:
			most = maxi(most, goal)
		var label_height := 18.0
		var slot := size.x / DAYS
		var chart_height := size.y - label_height * 2.0
		if not show_speed:
			var goal_y := label_height + chart_height * (1.0 - float(goal) / most)
			for x in range(0, int(size.x), 8):
				draw_line(Vector2(x, goal_y), Vector2(minf(x + 4, size.x), goal_y), Color(UiTheme.GREEN, 0.7), 1.0)
		for i in DAYS:
			var value := _value(days[i])
			var h := chart_height * value / most
			var x := i * slot + slot * 0.15
			var bar := Rect2(x, label_height + chart_height - h, slot * 0.7, h)
			var color := UiTheme.GOLD if i == DAYS - 1 else UiTheme.LIP.lightened(0.15)
			if not show_speed and GameState.goal_days.has(days[i]):
				color = UiTheme.GREEN
			draw_rect(bar, color)
			if h >= 2.0:
				draw_rect(Rect2(bar.position, Vector2(bar.size.x, 2)), color.lightened(0.35))
			if value > 0:
				# 1985 -> "2k", 2761 -> "2.8k", 12400 -> "12k": rounded, not cut short.
				var text := str(value) if value < 1000 else ("%sk" % Fmt.number(snappedf(value / 1000.0, 0.1))
						if value < 9950 else "%dk" % roundi(value / 1000.0))
				draw_string(font, Vector2(i * slot, bar.position.y - 4), text, HORIZONTAL_ALIGNMENT_CENTER, slot, 11)
			draw_string(font, Vector2(i * slot, size.y - 4), days[i].right(2), HORIZONTAL_ALIGNMENT_CENTER, slot, 11,
					UiTheme.DIM_TEXT)


## The last year of typing, a square a day in weeks across, like a wall
## calendar: the more you typed, the greener; full green where you met your
## daily goal. Today has a gold ring, and the days of your streak a gold dot.
class KeyCalendar extends Control:
	const WEEKS := 53
	const LEFT := 34.0  ## room for the weekday names
	const TOP := 18.0  ## room for the month names
	const GAP := 2.0
	const LEGEND := 24.0
	const MONTHS := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

	func _init() -> void:
		custom_minimum_size = Vector2(0, TOP + 7 * 15.0 + LEGEND)
		resized.connect(func(): custom_minimum_size.y = TOP + 7 * cell() + LEGEND)

	func cell() -> float:
		return clampf(floorf((size.x - LEFT) / WEEKS), 8.0, 22.0)

	## The day in week `week` (0 the oldest) and row `row` (0 Monday).
	static func day_at(week: int, row: int, today := "") -> String:
		today = today if today != "" else GameState.today()
		var weekday: int = Time.get_datetime_dict_from_datetime_string(today + "T12:00:00", true).weekday
		var monday := GameState.shift_day(today, -((weekday + 6) % 7))
		return GameState.shift_day(monday, (week - (WEEKS - 1)) * 7 + row)

	## How green a day is, 0 (none) to 4 (goal met).
	static func level(day: String) -> int:
		var keys: int = GameState.history.get(day, 0)
		if keys <= 0:
			return 0
		if GameState.goal_days.has(day):
			return 4
		var goal: float = maxf(1.0, GameState.settings.daily_goal)
		return 1 if keys < goal * 0.25 else (2 if keys < goal * 0.6 else 3)

	## Days typed, the longest streak and the best day, over the year shown.
	static func summary(today := "") -> String:
		today = today if today != "" else GameState.today()
		var typed := 0
		var longest := 0
		var run := 0
		var goals := 0
		for i in range(WEEKS * 7 - 1, -1, -1):
			var day := GameState.shift_day(today, -i)
			var keys: int = GameState.history.get(day, 0)
			typed += 1 if keys > 0 else 0
			goals += 1 if GameState.goal_days.has(day) else 0
			run = run + 1 if keys >= GameState.STREAK_MIN_KEYS else 0
			longest = maxi(longest, run)
		if typed == 0:
			return "Each square is a day. Type and they fill in green, full green on days you meet your daily goal."
		return "%s typed in the last year, %s on goal · longest streak %s · streak now %s (%s+ keys a day)" % [
				_count(typed), _count(goals), _count(longest), _count(GameState.streak()), Fmt.with_commas(GameState.STREAK_MIN_KEYS)]

	static func _count(n: int) -> String:
		return "1 day" if n == 1 else "%s days" % Fmt.with_commas(n)

	func _colour(lvl: int) -> Color:
		if lvl == 0:
			return Color(1, 1, 1, 0.07)
		return Color(UiTheme.GREEN, [0.0, 0.3, 0.5, 0.75, 1.0][lvl])

	func _cell_rect(week: int, row: int) -> Rect2:
		var c := cell()
		return Rect2(LEFT + week * c, TOP + row * c, c - GAP, c - GAP)

	func _get_tooltip(at: Vector2) -> String:
		var c := cell()
		var week := int((at.x - LEFT) / c)
		var row := int((at.y - TOP) / c)
		if week < 0 or week >= WEEKS or row < 0 or row > 6:
			return ""
		var day := day_at(week, row)
		if day > GameState.today():
			return ""
		var keys: int = GameState.history.get(day, 0)
		return "%s: %s%s" % [Fmt.date_text(day), "no typing" if keys == 0 else "%s keys" % Fmt.with_commas(keys),
				", goal met" if GameState.goal_days.has(day) else ""]

	func _draw() -> void:
		var font := get_theme_default_font()
		var today := GameState.today()
		var c := cell()
		var streak := GameState.streak()
		var streak_from := GameState.shift_day(today if GameState.history.get(today, 0) >= GameState.STREAK_MIN_KEYS
				else GameState.shift_day(today, -1), -(streak - 1)) if streak > 0 else "9999"
		for row in [0, 2, 4]:
			draw_string(font, Vector2(0, TOP + row * c + c - 3), ["Mon", "", "Wed", "", "Fri"][row],
					HORIZONTAL_ALIGNMENT_LEFT, LEFT - 4, 11, UiTheme.DIM_TEXT)
		var last_month := ""
		for week in WEEKS:
			var first := day_at(week, 0)
			if first.substr(5, 2) != last_month:
				last_month = first.substr(5, 2)
				if week < WEEKS - 2:
					draw_string(font, Vector2(LEFT + week * c, TOP - 5), MONTHS[int(last_month) - 1],
							HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UiTheme.DIM_TEXT)
			for row in 7:
				var day := day_at(week, row)
				if day > today:
					continue
				var box := _cell_rect(week, row)
				draw_rect(box, _colour(level(day)))
				if day >= streak_from and day <= today and GameState.history.get(day, 0) >= GameState.STREAK_MIN_KEYS:
					draw_rect(Rect2(box.get_center() - Vector2(1, 1), Vector2(2, 2)), UiTheme.GOLD)
				if day == today:
					draw_rect(box.grow(1), UiTheme.GOLD, false, 1.5)
		# The key: less to more, and goal met.
		var y := TOP + 7 * c + 6
		var x := LEFT
		draw_string(font, Vector2(x, y + 10), "Less", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UiTheme.DIM_TEXT)
		x += 30
		for lvl in 5:
			draw_rect(Rect2(x, y, 11, 11), _colour(lvl))
			x += 14
		draw_string(font, Vector2(x + 2, y + 10), "Goal met", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UiTheme.DIM_TEXT)
		x += 66
		draw_rect(Rect2(x + 4, y + 4, 2, 2), UiTheme.GOLD)
		draw_string(font, Vector2(x + 12, y + 10), "Your streak", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UiTheme.DIM_TEXT)


## The whole collection on one page, to save as a picture and share: every
## postcard (blank until collected), the souvenir shelf, and the totals.
class CollectionCard extends Control:
	const WIDTH := 760.0
	const MARGIN := 26.0
	const CARD_COLUMNS := 10
	const THUMB := Vector2(64, 40)
	const SOUVENIR_COLUMNS := 15
	const SOUVENIR := 40.0
	const PAPER := Color("fbf3df")
	const INK := Color("3b2a4a")
	const RULE := Color("c9b48a")
	const RED := Color("8c3328")

	static func _cards() -> Array:
		var cards := []
		for trip in Route.TRIPS:
			cards.append_array(trip.stops.filter(func(stop): return stop.get("major", false)))
		return cards

	static func card_size() -> Vector2:
		var rows := ceili(_cards().size() / float(CARD_COLUMNS))
		var shelf := ceili(Souvenirs.reachable().size() / float(SOUVENIR_COLUMNS))
		return Vector2(WIDTH, 138.0 + rows * (THUMB.y + 8.0) + 44.0 + shelf * (SOUVENIR + 6.0) + 40.0)

	func _ready() -> void:
		size = card_size()
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var font: Font = UiTheme.FONT
		var bold: Font = UiTheme.FONT_BOLD
		var page := StyleBoxFlat.new()
		page.bg_color = PAPER
		page.border_color = RULE
		page.set_border_width_all(3)
		page.set_corner_radius_all(10)
		draw_style_box(page, Rect2(Vector2.ZERO, size))
		draw_string(bold, Vector2(MARGIN, 46), "My road-trip collection", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, INK)
		var trips: int = Route.TRIPS.filter(func(t): return GameState.trips_done.get(t.id, 0) > 0).size()
		var line := "Desktop Buddy · %s · %d of %d trips · %s · %s" % [
				Fmt.count(GameState.feet / Route.FEET_PER_MILE, "mile"), trips, Route.TRIPS.size(),
				Fmt.count(GameState.states_seen().size(), "state"), Fmt.count(GameState.roads_driven(), "road")]
		draw_string(font, Vector2(MARGIN + 1, 70), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(INK, 0.65))

		var y := 104.0
		var cards := _cards()
		var got: int = cards.filter(func(stop): return GameState.postcards.has(stop.id)).size()
		draw_line(Vector2(MARGIN, y - 8), Vector2(WIDTH - MARGIN, y - 8), RULE, 1.0)
		draw_string(bold, Vector2(MARGIN, y + 16), "Postcards  %d of %d" % [got, cards.size()], HORIZONTAL_ALIGNMENT_LEFT,
				-1, 16, RED)
		y += 34.0
		var gap := (WIDTH - 2 * MARGIN - CARD_COLUMNS * THUMB.x) / (CARD_COLUMNS - 1)
		for i in cards.size():
			var stop: Dictionary = cards[i]
			var at := Vector2(MARGIN + (i % CARD_COLUMNS) * (THUMB.x + gap), y + (i / CARD_COLUMNS) * (THUMB.y + 8.0))
			var box := Rect2(at, THUMB)
			var path := "res://art/postcards/%s.png" % stop.id
			if GameState.postcards.has(stop.id) and ResourceLoader.exists(path):
				draw_rect(Rect2(at + Vector2(2, 2), THUMB), Color(0, 0, 0, 0.2))
				draw_texture_rect(load(path), box, false)
				draw_rect(box, INK, false, 1.0)
			else:
				draw_rect(box, Color(INK, 0.12))
				draw_rect(box, Color(INK, 0.25), false, 1.0)
				draw_string(bold, Vector2(at.x, at.y + 26), "?", HORIZONTAL_ALIGNMENT_CENTER, THUMB.x, 16, Color(INK, 0.3))
		y += ceili(cards.size() / float(CARD_COLUMNS)) * (THUMB.y + 8.0) + 10.0

		var found := GameState.souvenirs_found()
		var shelf := Souvenirs.reachable()
		var have: int = shelf.filter(func(souvenir): return found.has(souvenir.id)).size()
		draw_line(Vector2(MARGIN, y - 8), Vector2(WIDTH - MARGIN, y - 8), RULE, 1.0)
		draw_string(bold, Vector2(MARGIN, y + 16), "Souvenirs  %d of %d" % [have, shelf.size()], HORIZONTAL_ALIGNMENT_LEFT,
				-1, 16, RED)
		y += 34.0
		var step := (WIDTH - 2 * MARGIN - SOUVENIR) / (SOUVENIR_COLUMNS - 1)
		for i in shelf.size():
			var souvenir: Dictionary = shelf[i]
			var at := Vector2(MARGIN + (i % SOUVENIR_COLUMNS) * step, y + (i / SOUVENIR_COLUMNS) * (SOUVENIR + 6.0))
			draw_texture_rect(Souvenirs.texture(souvenir.id), Rect2(at, Vector2(SOUVENIR, SOUVENIR)), false,
					Color.WHITE if found.has(souvenir.id) else Color(INK, 0.18))
		y += ceili(shelf.size() / float(SOUVENIR_COLUMNS)) * (SOUVENIR + 6.0) + 6.0
		var awards: int = GameState.achievements.keys().size()
		draw_string(font, Vector2(MARGIN, y + 14), "Awards: %d of %d · Road signs: %d of %d" % [
				awards, Catalog.ACHIEVEMENTS.size(), GameState.roads_driven(), Route.all_roads().size()],
				HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(INK, 0.65))


## The last week of the road-trip journal on a page, to save as a picture.
class JournalCard extends Control:
	const WIDTH := 480.0
	const MARGIN := 24.0
	const DAYS := 7
	const PAPER := Color("fbf3df")
	const INK := Color("3b2a4a")
	const RULE := Color("c9b48a")

	static func _days() -> Array:
		var days := GameState.trip_log.keys()
		days.sort()
		return days.slice(maxi(0, days.size() - DAYS))

	## How tall the page is with the days it holds.
	static func card_size() -> Vector2:
		var font: Font = UiTheme.FONT
		var height := 96.0
		for day in _days():
			var text := Journal.day_text(GameState.trip_log[day], GameState.history.get(day, 0))
			height += 30.0 + font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, WIDTH - 2 * MARGIN, 13).y
		return Vector2(WIDTH, maxf(height + 14.0, 160.0))

	func _ready() -> void:
		size = card_size()

	func _draw() -> void:
		var font: Font = UiTheme.FONT
		var bold: Font = UiTheme.FONT_BOLD
		var page := StyleBoxFlat.new()
		page.bg_color = PAPER
		page.border_color = RULE
		page.set_border_width_all(3)
		page.set_corner_radius_all(10)
		draw_style_box(page, Rect2(Vector2.ZERO, size))
		draw_string(bold, Vector2(MARGIN, 44), "My road-trip journal", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, INK)
		draw_string(font, Vector2(MARGIN + 1, 66), "Desktop Buddy · %s" % GameState.trip().name,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(INK, 0.6))
		var y := 96.0
		var days := _days()
		if days.is_empty():
			draw_string(font, Vector2(MARGIN, y + 16), "Nothing yet: type to get going!", HORIZONTAL_ALIGNMENT_LEFT, -1,
					13, INK)
		for day in days:
			draw_line(Vector2(MARGIN, y), Vector2(WIDTH - MARGIN, y), RULE, 1.0)
			draw_string(bold, Vector2(MARGIN, y + 20), Journal.title(day), HORIZONTAL_ALIGNMENT_LEFT, -1, 14,
					Color("8c3328"))
			var text := Journal.day_text(GameState.trip_log[day], GameState.history.get(day, 0))
			draw_multiline_string(font, Vector2(MARGIN, y + 38), text, HORIZONTAL_ALIGNMENT_LEFT,
					WIDTH - 2 * MARGIN, 13, -1, INK)
			y += 30.0 + font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, WIDTH - 2 * MARGIN, 13).y


## A year of the trip on one card: the big numbers, a bar for each month
## and your buddy in their outfit. Drawn the same in the Stats tab and when
## saved as a picture.
class YearCard extends Control:
	const CARD_SIZE := Vector2(480, 440)
	const MONTHS := "JFMAMJJASOND"
	const MONTH_NAMES := ["January", "February", "March", "April", "May", "June", "July", "August", "September",
			"October", "November", "December"]
	const BAR := Color("8270b0")
	var year := 2026
	var _pilot: PilotPreview

	func _ready() -> void:
		custom_minimum_size = CARD_SIZE
		size = CARD_SIZE
		_pilot = PilotPreview.new()
		_pilot.follow_loadout = true
		_pilot.zoom = 2
		_pilot.position = Vector2(CARD_SIZE.x - 92, 14)
		_pilot.size = Vector2(76, 98)
		add_child(_pilot)
		GameState.feet_changed.connect(queue_redraw)

	func _draw() -> void:
		var font := get_theme_default_font()
		var bold: Font = UiTheme.FONT_BOLD
		var review := GameState.year_review(year)
		var card := StyleBoxFlat.new()
		card.bg_color = UiTheme.PANEL
		card.border_color = UiTheme.GOLD
		card.set_border_width_all(3)
		card.set_corner_radius_all(12)
		draw_style_box(card, Rect2(Vector2.ZERO, CARD_SIZE))
		draw_string(bold, Vector2(20, 42), "My %d road trip" % year, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, UiTheme.GOLD)
		draw_string(font, Vector2(21, 64), "Desktop Buddy · year in review", HORIZONTAL_ALIGNMENT_LEFT, -1, 13,
				UiTheme.DIM_TEXT)
		var miles: int = review.feet / Route.FEET_PER_MILE
		var best: String = "–" if review.best_day == "" else "%s keys, %s" % [Fmt.with_commas(review.best_keys),
				_date(review.best_day)]
		var numbers := [
			["Keys typed", Fmt.with_commas(review.keys)],
			["Fastest minute", "–" if review.fastest == 0 else "%d words a minute" % review.fastest],
			["Miles on the road", Fmt.with_commas(miles)],
			["Towns passed", Fmt.with_commas(review.stops)],
			["Trips finished", Fmt.with_commas(review.trips) + (", %d new" % review.new_trips.size() if not review.new_trips.is_empty() else "")],
			["Postcards", Fmt.with_commas(review.postcards)],
			["Souvenirs · photos", "%s · %s" % [Fmt.with_commas(review.souvenirs), Fmt.with_commas(review.photos)]],
			["Longest streak", "–" if review.streak == 0 else ("1 day" if review.streak == 1 else "%d days" % review.streak)],
			["Best day", best],
			["Favourite ride", _ride(review)],
		]
		for i in numbers.size():
			var at := Vector2(20 + (i % 2) * 180, 96 + (i / 2) * 44)
			draw_string(font, at, numbers[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiTheme.DIM_TEXT)
			var big: String = numbers[i][1]
			var long := i >= 8 or i == 1
			draw_string(bold, at + Vector2(0, 20), big, HORIZONTAL_ALIGNMENT_LEFT, 175 if i % 2 == 0 else 270,
					18 if not long else 14, UiTheme.TEXT)
		# A bar for each month, the busiest in gold.
		var chart := Rect2(20, 308, CARD_SIZE.x - 40, 56)
		var most := 1
		for keys in review.month_keys:
			most = maxi(most, keys)
		var slot := chart.size.x / 12.0
		for m in 12:
			var keys: int = review.month_keys[m]
			var h := chart.size.y * keys / most
			var color := UiTheme.GOLD if keys > 0 and m == review.busiest_month else BAR
			var bar := Rect2(chart.position.x + m * slot + slot * 0.15, chart.end.y - h, slot * 0.7, h)
			if keys > 0:
				draw_rect(bar, color)
				draw_rect(Rect2(bar.position, Vector2(bar.size.x, minf(2.0, h))), color.lightened(0.35))
			else:
				draw_rect(Rect2(bar.position.x, chart.end.y - 1, bar.size.x, 1), Color(BAR, 0.5))
			draw_string(font, Vector2(chart.position.x + m * slot, chart.end.y + 15), MONTHS[m], HORIZONTAL_ALIGNMENT_CENTER,
					slot, 12, UiTheme.DIM_TEXT)
		var footer := "Busiest month: %s" % MONTH_NAMES[review.busiest_month] if review.keys > 0 \
				else "Nothing typed yet this year. Off we go!"
		draw_string(font, Vector2(20, CARD_SIZE.y - 10), footer, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiTheme.DIM_TEXT)
		# The trips driven for the first time this year.
		if not review.new_trips.is_empty():
			var names: Array = review.new_trips.map(func(id): return Route.find_trip(id).name)
			draw_string(font, Vector2(20, CARD_SIZE.y - 30), "First time on: " + Journal._and_list(names),
					HORIZONTAL_ALIGNMENT_LEFT, CARD_SIZE.x - 40, 12, UiTheme.TEXT)

	## "Little Car, 1,234 mi": the vehicle that went furthest this year.
	static func _ride(review: Dictionary) -> String:
		if review.favourite == "":
			return "–"
		var name: String = Catalog.find("vehicle", review.favourite).get("name", review.favourite)
		return "%s, %s mi" % [name, Fmt.with_commas(review.favourite_feet / Route.FEET_PER_MILE)]

	static func _date(day: String) -> String:
		var parts := day.split("-")
		if parts.size() != 3:
			return day
		return "%s %d" % [MONTH_NAMES[clampi(int(parts[1]) - 1, 0, 11)].left(3), int(parts[2])]


## The year in review as a postcard to share: on the left the picture of the
## year's favourite stop (the last postcard collected that year, or the start
## of the first trip) with "Greetings from the road", on the right the back of
## the card, with a stamp of your buddy and the year's numbers written in.
class YearPostcard extends Control:
	const CARD_SIZE := Vector2(640, 380)
	const PAPER := Color("fbf6ea")
	const INK := Color("3b2f4a")
	const RED := Color("b0412e")
	const PHOTO := Rect2(18, 18, 384, 240)
	var year := 2026
	var _art: Texture2D
	var _stop := {}
	var _pilot: PilotPreview

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		custom_minimum_size = CARD_SIZE
		size = CARD_SIZE
		_stop = favourite_stop(year)
		var path := "res://art/postcards/%s.png" % _stop.get("id", "")
		_art = load(path) if ResourceLoader.exists(path) else null
		_pilot = PilotPreview.new()
		_pilot.follow_loadout = true
		_pilot.zoom = 2
		_pilot.position = Vector2(CARD_SIZE.x - 100, 26)
		_pilot.size = Vector2(76, 96)
		add_child(_pilot)

	## The stop to picture: the last postcard collected in `year`, else the
	## start of the first trip.
	static func favourite_stop(for_year: int) -> Dictionary:
		var best := ""
		var best_day := ""
		for id in GameState.postcards:
			var day: String = GameState.postcards[id]
			if day.left(4) == str(for_year) and day >= best_day and not Route.find(id).is_empty():
				best = id
				best_day = day
		return Route.find(best) if best != "" else Route.TRIPS[0].stops[0]

	func _draw() -> void:
		var font := get_theme_default_font()
		var bold: Font = UiTheme.FONT_BOLD
		var review := GameState.year_review(year)
		var card := Rect2(Vector2.ZERO, CARD_SIZE)
		draw_rect(card, PAPER)
		draw_rect(card, UiTheme.OUTLINE, false, 3.0)
		# The picture side.
		if _art:
			draw_texture_rect(_art, PHOTO, false)
		draw_rect(PHOTO, INK, false, 2.0)
		draw_string(bold, Vector2(PHOTO.position.x + 2, PHOTO.end.y + 34), "Greetings from the road!",
				HORIZONTAL_ALIGNMENT_LEFT, -1, 26, RED)
		draw_string(font, Vector2(PHOTO.position.x + 2, PHOTO.end.y + 58),
				"Pictured: %s · my %d with Desktop Buddy" % [Route.label(_stop), year], HORIZONTAL_ALIGNMENT_LEFT,
				PHOTO.size.x, 13, INK.lightened(0.3))
		# The back: a dividing line, the stamp and the numbers on address lines.
		var back_x := PHOTO.end.x + 18
		draw_line(Vector2(back_x - 9, 18), Vector2(back_x - 9, CARD_SIZE.y - 18), Color(INK, 0.35), 2.0)
		var stamp := Rect2(_pilot.position - Vector2(6, 8), _pilot.size + Vector2(12, 14))
		draw_rect(stamp, Color("e8d9b8"))
		draw_rect(stamp.grow(-3), Color("8fb8d8"))
		for i in 7:
			var y := stamp.position.y + 4 + i * (stamp.size.y - 8) / 6.0
			draw_circle(Vector2(stamp.position.x, y), 2.5, PAPER)
			draw_circle(Vector2(stamp.end.x, y), 2.5, PAPER)
		draw_string(bold, Vector2(back_x, 52), str(year), HORIZONTAL_ALIGNMENT_LEFT, -1, 32, INK)
		draw_string(font, Vector2(back_x, 72), "road trip", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK.lightened(0.3))
		var miles: int = review.feet / Route.FEET_PER_MILE
		var lines := [
			[Fmt.count(miles, "mile"), "on the road"],
			[Fmt.count(review.keys, "key"), "typed"],
			[Fmt.count(review.stops, "town"), Fmt.count(review.trips, "trip") + " finished"],
			[Fmt.count(review.postcards, "postcard"), Fmt.count(review.souvenirs, "souvenir") + " picked up"],
			[YearCard._ride(review), "favourite ride"],
		]
		for i in lines.size():
			var y := 152.0 + i * 44.0
			draw_string(bold, Vector2(back_x, y), lines[i][0], HORIZONTAL_ALIGNMENT_LEFT, CARD_SIZE.x - back_x - 16,
					17 if lines[i][0].length() < 20 else 13, INK)
			draw_string(font, Vector2(back_x, y + 16), lines[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, INK.lightened(0.35))
			draw_line(Vector2(back_x, y + 22), Vector2(CARD_SIZE.x - 18, y + 22), Color(INK, 0.2), 1.0)


## A trip to choose for next time: a little map of the country with the trip's
## road on it, its name and length, and how much of it you've collected.
class TripCard extends Control:
	signal picked
	const SIZE := Vector2(232, 176)
	const MAP := Rect2(8, 8, 216, 104)
	## The lower 48, [west, east, north, south], drawn a little squashed.
	const VIEW := [-125.0, -66.5, 49.6, 23.6]
	const LAND := Color("efe2c4")
	const LAND_EDGE := Color("c9b48f")
	const SEA := Color("b9dbe0")
	const ROAD := Color("d8343b")
	var trip := {}
	var current := false
	var chosen := false
	## Just the map, with no name or rewards under it (for a journal page).
	var map_only := false

	func _ready() -> void:
		custom_minimum_size = SIZE if not map_only else Vector2(SIZE.x, MAP.end.y + MAP.position.y)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			picked.emit()
			accept_event()

	static func _at(lon: float, lat: float) -> Vector2:
		return UsMap.at(MAP, VIEW, lon, lat)

	static func _outlines() -> Array:
		return UsMap.outlines(MAP, VIEW)

	func _draw() -> void:
		var hover := get_global_rect().has_point(get_global_mouse_position())
		var box := StyleBoxFlat.new()
		box.bg_color = UiTheme.CARD_HOVER if hover else UiTheme.CARD
		box.border_color = UiTheme.GOLD if chosen else UiTheme.OUTLINE
		box.set_border_width_all(3 if chosen else 2)
		box.set_corner_radius_all(8)
		draw_style_box(box, Rect2(Vector2.ZERO, custom_minimum_size))
		# The map: sea, the states, then the trip's road with its ends.
		draw_rect(MAP, SEA)
		UsMap.draw_land(self, MAP, VIEW, LAND, LAND_EDGE)
		UsMap.draw_inset(self, MAP, SEA, LAND, LAND_EDGE, UiTheme.OUTLINE)
		var road := PackedVector2Array()
		for stop in trip.stops:
			for via in stop.get("via", []):
				road.append(_at(via[1], via[0]))
			road.append(_at(stop.lon, stop.lat))
		# A road too short to see at this size (the Road to Hana) gets a
		# ring round it, so you can find it.
		var span := Rect2(road[0], Vector2.ZERO)
		for point in road:
			span = span.expand(point)
		if span.size.length() < 10.0:
			draw_arc(span.get_center(), 8.0, 0.0, TAU, 24, Color(UiTheme.OUTLINE, 0.6), 3.0, true)
			draw_arc(span.get_center(), 8.0, 0.0, TAU, 24, ROAD, 1.5, true)
		TripMap.draw_round_line(self, road, Color(UiTheme.OUTLINE, 0.6), 4.0)
		TripMap.draw_round_line(self, road, ROAD, 2.0)
		draw_circle(road[0], 3.0, UiTheme.OUTLINE)
		draw_circle(road[0], 2.0, Color.WHITE)
		draw_circle(road[-1], 3.0, UiTheme.OUTLINE)
		draw_circle(road[-1], 2.0, UiTheme.GOLD)
		draw_rect(MAP, UiTheme.OUTLINE, false, 1.0)
		if map_only:
			return
		var tag := "You're on it" if current else ("Up next" if chosen else "")
		if tag != "":
			var tag_font: Font = UiTheme.FONT_BOLD
			var width := tag_font.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 10
			var pill := Rect2(MAP.end.x - width - 4, MAP.position.y + 4, width, 16)
			draw_rect(pill, UiTheme.GOLD if chosen else UiTheme.ACCENT)
			draw_string(tag_font, pill.position + Vector2(5, 12), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UiTheme.OUTLINE)
		# What it is, and what you've got from it.
		var bold: Font = UiTheme.FONT_BOLD
		var font := get_theme_default_font()
		draw_string(bold, Vector2(10, MAP.end.y + 20), trip.name, HORIZONTAL_ALIGNMENT_LEFT, SIZE.x - 20, 14,
				UiTheme.GOLD if chosen else UiTheme.TEXT)
		# The ends and the length, smaller if it's a long one, so the miles
		# are never cut off.
		var line := "%s to %s · %s mi" % [trip.from, trip.to, Fmt.with_commas(trip.stops[-1].miles)]
		var line_size := 12
		while line_size > 9 and font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, line_size).x > SIZE.x - 20:
			line_size -= 1
		draw_string(font, Vector2(10, MAP.end.y + 37), line, HORIZONTAL_ALIGNMENT_LEFT, SIZE.x - 20, line_size, UiTheme.DIM_TEXT)
		var rewards := 0
		var owned := 0
		for stop in trip.stops:
			for id in stop.rewards:
				rewards += 1
				if GameState.owns(id):
					owned += 1
		var times: int = GameState.trips_done.get(trip.id, 0)
		var driven := "not driven yet" if times == 0 else ("driven once" if times == 1 else "driven %d times" % times)
		draw_string(font, Vector2(10, MAP.end.y + 54), "%d of %d rewards · %s" % [owned, rewards, driven],
				HORIZONTAL_ALIGNMENT_LEFT, SIZE.x - 20, 12, UiTheme.GREEN if owned == rewards else UiTheme.DIM_TEXT)


## Every trip on one map of the lower 48: the roads you've driven in red,
## the rest dotted, a stamp at each postcard stop you've collected, and
## where you are now. Shown in the Stats tab and saved as a picture.
class TravelMap extends Control:
	const CARD_SIZE := Vector2(520, 380)
	const MAP := Rect2(12, 62, 496, 276)
	const VIEW := [-125.0, -66.5, 49.6, 24.0]  ## [west, east, north, south]
	const LAND := Color("efe2c4")
	const LAND_EDGE := Color("c9b48f")
	const SEA := Color("b9dbe0")
	const ROAD := Color("d8343b")
	const TO_DRIVE := Color("6b5a4c")
	const STAMP := Color("fff8ea")

	func _ready() -> void:
		custom_minimum_size = CARD_SIZE
		size = CARD_SIZE
		GameState.feet_changed.connect(queue_redraw)

	static func _at(lon: float, lat: float) -> Vector2:
		return UsMap.at(MAP, VIEW, lon, lat)

	static func _outlines() -> Array:
		return UsMap.outlines(MAP, VIEW)

	static func driven_line(trip: Dictionary, at: int) -> PackedVector2Array:
		return Route.road_line(trip, at)

	func _road(points: PackedVector2Array) -> PackedVector2Array:
		var out := PackedVector2Array()
		for p in points:
			out.append(_at(p.x, p.y))
		return out

	func _draw_dots(line: PackedVector2Array, color: Color) -> void:
		UsMap.draw_dots(self, UsMap.dots_along(line, 5.0), color, 2.4)

	func _draw_stamp(at: Vector2) -> void:
		var box := Rect2(at + Vector2(-4, -12), Vector2(8, 9))
		draw_line(at, at + Vector2(0, -3), UiTheme.OUTLINE, 1.0)
		draw_rect(box.grow(1), UiTheme.OUTLINE)
		draw_rect(box, STAMP)
		draw_rect(box.grow(-2), ROAD)

	func _draw() -> void:
		var font := get_theme_default_font()
		var bold: Font = UiTheme.FONT_BOLD
		var card := StyleBoxFlat.new()
		card.bg_color = UiTheme.PANEL
		card.border_color = UiTheme.GOLD
		card.set_border_width_all(3)
		card.set_corner_radius_all(12)
		draw_style_box(card, Rect2(Vector2.ZERO, CARD_SIZE))
		draw_string(bold, Vector2(16, 32), "My road trips", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UiTheme.GOLD)
		var seen: int = Route.TRIPS.filter(func(t): return GameState.trips_done.get(t.id, 0) > 0).size()
		var summary := "%s · %d of %d trips · %s · %s · %s · %s" % [
				Fmt.count(GameState.feet / Route.FEET_PER_MILE, "mile"), seen, Route.TRIPS.size(),
				Fmt.count(GameState.states_seen().size(), "state"), Fmt.count(GameState.roads_driven(), "road"),
				Fmt.count(GameState.towns_passed(), "town"), Fmt.count(GameState.postcards.size(), "postcard")]
		draw_string(font, Vector2(17, 52), summary, HORIZONTAL_ALIGNMENT_LEFT, CARD_SIZE.x - 30, 13, UiTheme.DIM_TEXT)

		draw_rect(MAP, SEA)
		UsMap.draw_land(self, MAP, VIEW, LAND, LAND_EDGE)
		UsMap.draw_inset(self, MAP, SEA, LAND, LAND_EDGE, UiTheme.OUTLINE)
		# Roads still to drive first, then the driven ones over them.
		for trip in Route.TRIPS:
			var key := "travel %s %s" % [trip.id, MAP]
			UsMap.draw_dots(self, UsMap.dots(key, _road(driven_line(trip, Route.trip_feet(trip))), 5.0), TO_DRIVE, 2.4)
		for trip in Route.TRIPS:
			var line := PackedVector2Array()
			if GameState.trips_done.get(trip.id, 0) > 0:
				line = _road(driven_line(trip, Route.trip_feet(trip)))
			elif trip.id == GameState.trip_id:
				# The drive you're on: from where it set off (part-way along,
				# or the far end) to here.
				var start := GameState.drive_start_feet()
				line = _road(Route.road_between(trip, mini(start, GameState.trip_at), maxi(start, GameState.trip_at)))
			else:
				continue
			if line.size() >= 2:
				TripMap.draw_round_line(self, line, Color(UiTheme.OUTLINE, 0.6), 4.0)
				TripMap.draw_round_line(self, line, ROAD, 2.2)
		# Postcards, north to south so the stamps overlap neatly.
		var stamps := []
		for id in GameState.postcards:
			var stop := Route.find(id)
			if not stop.is_empty():
				stamps.append(_at(stop.lon, stop.lat))
		stamps.sort_custom(func(a, b): return a.y < b.y)
		for at in stamps:
			_draw_stamp(at)
		# You are here.
		var trip := GameState.trip()
		var here := _road(driven_line(trip, GameState.trip_at))[-1]
		draw_circle(here, 5.0, UiTheme.OUTLINE)
		draw_circle(here, 3.6, UiTheme.GOLD)
		draw_rect(MAP, UiTheme.OUTLINE, false, 1.0)

		# The key.
		var y := MAP.end.y + 24
		draw_line(Vector2(18, y - 4), Vector2(38, y - 4), ROAD, 2.5)
		draw_string(font, Vector2(44, y), "Driven", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiTheme.DIM_TEXT)
		_draw_dots(PackedVector2Array([Vector2(104, y - 4), Vector2(124, y - 4)]), UiTheme.DIM_TEXT)
		draw_string(font, Vector2(130, y), "Still to drive", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiTheme.DIM_TEXT)
		_draw_stamp(Vector2(232, y + 2))
		draw_string(font, Vector2(242, y), "Postcard", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiTheme.DIM_TEXT)
		draw_circle(Vector2(318, y - 4), 5.0, UiTheme.OUTLINE)
		draw_circle(Vector2(318, y - 4), 3.6, UiTheme.GOLD)
		draw_string(font, Vector2(328, y), "You are here", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiTheme.DIM_TEXT)
		draw_string(font, Vector2(0, y), "Desktop Buddy", HORIZONTAL_ALIGNMENT_RIGHT, CARD_SIZE.x - 16, 12,
				Color(UiTheme.DIM_TEXT, 0.6))


## The player's character (with their look), optionally wearing an outfit,
## scaled up by a whole number and centred.
class PilotPreview extends Control:
	const SIZE := Vector2(32, 44)  # the pilot canvas, in image pixels
	const HEAD := Vector2(32, 27)  # the head and hair at its top
	var outfit := {}
	## Wear what's equipped (with `wearing` swapped in: slot -> Catalog item)
	## instead of `outfit`.
	var follow_loadout := false
	var wearing := {}
	var zoom := 0  # 0: as big as fits
	## Just the head, close up.
	var head_only := false
	## Just the clothes (from the smile down), close up.
	const CLOTHES := Rect2(6, 20, 21, 24)
	var clothes_only := false
	## From the brow down, at twice the size: extras are worn anywhere from
	## the face to the feet.
	const EXTRAS := Rect2(0, 8, 32, 36)
	var extras_only := false
	## Parts of the look to show instead of yours (e.g. {hair = "afro"}).
	var look_override := {}

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		clip_contents = true
		var paint := ShaderMaterial.new()
		paint.shader = PAINT_SHADER
		material = paint
		GameState.look_changed.connect(queue_redraw)
		GameState.loadout_changed.connect(queue_redraw)
		resized.connect(queue_redraw)

	func _draw() -> void:
		var shown := HEAD if head_only else SIZE
		var corner := Vector2.ZERO  # the top left of what's shown, in image pixels
		# Leave room above for crowns raised over big hair.
		var room := 3 if head_only else 2
		if clothes_only or extras_only:
			var view := CLOTHES if clothes_only else EXTRAS
			shown = view.size
			corner = view.position
			room = 0
		var z := zoom if zoom > 0 else maxi(1, floori(minf(size.x / shown.x, size.y / (shown.y + room))))
		var origin := ((size - (shown + Vector2(0, room)) * z) / 2.0 + Vector2(0, room * z) - corner * z).floor()
		var draw := func(tex: Texture2D, at: Vector2, color: Color) -> void:
			draw_texture_rect(tex, Rect2(origin + at * Buddy.ART_RES * z, tex.get_size() * z), false, color)
		var worn := outfit
		if follow_loadout:
			var items := []
			for slot in OUTFIT_SLOTS:
				items.append(wearing.get(slot, GameState.equipped(slot)))
			worn = Look.outfit_of(items)
		var look: Dictionary = GameState.look if look_override.is_empty() else GameState.look.merged(look_override, true)
		Look.draw_pilot(draw, look, PILOT_IDLE, Vector2.ZERO, Vector2.ZERO, false, worn)


## A friend's buddy on their ride, for the Friends page.
class FriendPicture extends Control:
	var card := {}
	var _ride := {}

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		clip_contents = true
		var paint := ShaderMaterial.new()
		paint.shader = PAINT_SHADER
		material = paint
		_ride = Friends.own_ride(card)
		resized.connect(queue_redraw)

	func _draw() -> void:
		var z := maxf(1.0, floorf(minf(size.x, size.y) / 48.0))
		var origin := ((size - Vector2(48, 48) * z) / 2.0).floor()
		var draw := func(tex: Texture2D, at: Vector2, color: Color) -> void:
			draw_texture_rect(tex, Rect2(origin + at * z, tex.get_size() / Buddy.ART_RES * z), false, color)
		Friends.draw_buddy(draw, card, _ride, 0.0, false)


## Drawn over an inventory slot: a padlock while it's locked, a tick while
## it's worn.
class SlotBadge extends Control:
	var locked := false
	var worn := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		# Not tinted by the slot's paint shader.
		use_parent_material = false

	func _draw() -> void:
		if locked:
			var at := Vector2(size.x - 15, size.y - 17)
			draw_arc(at + Vector2(6, 6), 4.0, PI, TAU, 10, UiTheme.OUTLINE, 4.0)
			draw_arc(at + Vector2(6, 6), 4.0, PI, TAU, 10, UiTheme.DIM_TEXT, 2.0)
			draw_rect(Rect2(at + Vector2(0, 6), Vector2(12, 10)), UiTheme.OUTLINE)
			draw_rect(Rect2(at + Vector2(1, 7), Vector2(10, 8)), UiTheme.GOLD.darkened(0.15))
			draw_rect(Rect2(at + Vector2(5, 9), Vector2(2, 3)), UiTheme.OUTLINE)
		elif worn:
			var at := Vector2(size.x - 16, size.y - 16)
			draw_circle(at + Vector2(7, 7), 8.0, UiTheme.OUTLINE)
			draw_circle(at + Vector2(7, 7), 6.5, UiTheme.GOLD)
			draw_polyline(PackedVector2Array([at + Vector2(3.5, 7), at + Vector2(6, 9.5), at + Vector2(10.5, 4.5)]),
					UiTheme.OUTLINE, 2.0)


## The gold ring round a picture the keyboard is on (see _keyboard_clickable).
class FocusRing extends Control:
	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		use_parent_material = false
		z_index = 1

	func _draw() -> void:
		if get_parent().has_focus():
			draw_rect(Rect2(Vector2.ZERO, size).grow(-1), UiTheme.GOLD, false, 3.0)


## Catches the Garage's keys before the buttons do (Esc would otherwise
## go to whatever has the keyboard), and lets go of the keyboard's place after a
## mouse click, so the gold ring only shows while you use the keyboard.
## That waits for the mouse button to come back up: a button that loses
## focus while it's held down cancels its click, so letting go on the
## press meant no button in the Garage could be clicked.
class KeyShortcuts extends Node:
	func _input(event: InputEvent) -> void:
		var garage := get_parent()
		if event is InputEventKey and event.pressed and not event.echo:
			if garage.shortcut(event):
				get_viewport().set_input_as_handled()
		elif event is InputEventMouseButton and not event.pressed:
			_let_go.call_deferred()

	func _let_go() -> void:
		var owner_control := get_viewport().gui_get_focus_owner()
		if owner_control and not (owner_control is LineEdit or owner_control is SpinBox):
			get_viewport().gui_release_focus()


## The diner menu board: a chalkboard in a wooden frame with every dish
## from the diners along the way (Diners), the ones you've had chalked up
## with their picture and where, the rest still to try.
class MenuBoard extends Control:
	const COLUMNS := 2
	const ROW := 46.0
	const TOP := 78.0
	const WIDTH := 760.0
	const CHALK := Color("eef0e6")
	const CHALK_DIM := Color(0.93, 0.94, 0.9, 0.35)
	const BOARD := Color("2f4a3a")
	const FRAME := Color("8a5a34")
	var _pictures := {}  # dish id -> texture (kept, so they aren't freed before they're drawn)

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var rows := ceili(Diners.DISHES.size() / float(COLUMNS))
		custom_minimum_size = Vector2(WIDTH, TOP + rows * ROW + 26.0)
		tooltip_text = " "  # each dish says its own (_get_tooltip)
		for dish in Diners.all():
			_pictures[dish.id] = load("res://art/food/%s.png" % dish.id)

	func _cell(i: int) -> Rect2:
		var col_w := (WIDTH - 48.0) / COLUMNS
		return Rect2(24.0 + (i % COLUMNS) * col_w, TOP + (i / COLUMNS) * ROW, col_w - 12.0, ROW - 4.0)

	func _get_tooltip(at: Vector2) -> String:
		var all := Diners.all()
		for i in all.size():
			if _cell(i).has_point(at):
				var dish: Dictionary = all[i]
				var stop := Route.find(dish.stop)
				if not GameState.dishes.has(dish.id):
					return "Still to try: served at the diner in %s (%s)." % [Route.label(stop), Route.trip_of(stop).name]
				var had: Dictionary = GameState.dishes[dish.id]
				return "%s\n%s\nFirst had in %s on %s%s." % [dish.name, dish.about, Route.label(stop),
						Fmt.date_text(had.day), "" if had.times < 2 else ", %d times since" % had.times]
		return ""

	func _draw() -> void:
		var font: Font = UiTheme.FONT
		var bold: Font = UiTheme.FONT_BOLD
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, FRAME.darkened(0.35))
		draw_rect(r.grow(-3), FRAME)
		draw_rect(Rect2(r.position + Vector2(3, 3), Vector2(r.size.x - 6, 3)), FRAME.lightened(0.25))
		var board := r.grow(-12)
		draw_rect(board, BOARD)
		# Smudges of old chalk.
		for k in 9:
			var at := board.position + Vector2(fmod(k * 173.0, board.size.x), fmod(k * 97.0 + 40.0, board.size.y))
			draw_circle(at, 18.0 + (k % 3) * 8.0, Color(1, 1, 1, 0.025))
		var all := Diners.all()
		var had := all.filter(func(dish): return GameState.dishes.has(dish.id)).size()
		draw_string(bold, Vector2(0, 46), "~ DINER MENU ~", HORIZONTAL_ALIGNMENT_CENTER, size.x, 26, CHALK)
		draw_string(font, Vector2(0, 66), "%d of %d tried" % [had, all.size()], HORIZONTAL_ALIGNMENT_CENTER, size.x, 13,
				CHALK_DIM if had == 0 else Color(CHALK, 0.7))
		for i in all.size():
			var dish: Dictionary = all[i]
			var cell := _cell(i)
			var tried: bool = GameState.dishes.has(dish.id)
			var picture: Texture2D = _pictures.get(dish.id)
			if picture:
				draw_texture_rect(picture, Rect2(cell.position + Vector2(0, (cell.size.y - 32.0) / 2.0), Vector2(32, 32)),
						false, Color.WHITE if tried else Color(0.1, 0.18, 0.14, 0.8))
			var stop := Route.find(dish.stop)
			var text_x := cell.position.x + 40.0
			draw_string(bold if tried else font, Vector2(text_x, cell.position.y + 18), dish.name if tried else "? ? ?",
					HORIZONTAL_ALIGNMENT_LEFT, cell.size.x - 44.0, 15, CHALK if tried else CHALK_DIM)
			draw_string(font, Vector2(text_x, cell.position.y + 35), Route.label(stop), HORIZONTAL_ALIGNMENT_LEFT,
					cell.size.x - 44.0, 12, Color(CHALK, 0.6) if tried else CHALK_DIM)
		# A stick of chalk on the ledge.
		draw_rect(Rect2(size.x - 70, size.y - 11, 28, 5), CHALK)
