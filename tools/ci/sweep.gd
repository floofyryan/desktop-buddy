extends Node
# Temporary autoload: checks every window of the game for screen-size problems.
var out := OS.get_environment("SWEEP_OUT")
var shots := OS.get_environment("SWEEP_SHOTS") != ""
var tag := OS.get_environment("SWEEP_TAG")

func note(s: String) -> void:
	print("SWEEP [%s] %s" % [tag, s])

func _ready() -> void:
	var lang := OS.get_environment("SWEEP_LANG")
	if lang != "":
		GameState.settings.language = lang
		Lang.apply(lang)
	var bw := OS.get_environment("SWEEP_BUDDY")  # "w,h" or "size"
	if bw != "":
		var p := bw.split(",")
		GameState.settings.buddy_scale = float(p[0])
		if p.size() > 1:
			GameState.settings.buddy_width = float(p[1])
			GameState.settings.buddy_height = float(p[2])
	GameState.settings.tour_done = true
	if out != "":
		DirAccess.make_dir_recursive_absolute(out)
	_run.call_deferred()

func _wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func _usable(w: Window) -> Rect2i:
	return DisplayServer.screen_get_usable_rect(w.current_screen)

func _check_on_screen(w: Window, what: String) -> void:
	var r := Rect2i(w.position, w.size)
	var u := _usable(w)
	if not u.grow(1).encloses(r):
		note("OFFSCREEN %s rect=%s usable=%s" % [what, r, u])

func _shot(w: Window, name: String) -> void:
	if shots and out != "":
		w.get_texture().get_image().save_png("%s/%s.png" % [out, name])

# Text cut off inside a window.
func _check_controls(w: Window, what: String) -> void:
	var seen := {}
	var stack: Array = [w]
	while stack:
		var n = stack.pop_back()
		for c in n.get_children():
			if not (c is Control) or c.is_visible_in_tree() or c is Window:
				stack.append(c)
		if not (n is Control) or not n.is_visible_in_tree():
			continue
		if n is ScrollContainer and n.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED:
			for c in n.get_children():
				if c is Control and c.visible and not c is ScrollBar:
					var need: float = c.get_combined_minimum_size().x
					var have: float = n.size.x - (n.get_v_scroll_bar().size.x if n.get_v_scroll_bar().visible else 0.0)
					if need > have + 1.0:
						_once(seen, "CLIPPED-SCROLL %s: %s needs %d has %d (%s)" % [what, c.get_class(), need, have, n.get_path()])
		if (n is Label or n is Button) and n.text != "":
			var trims: bool = n.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING or n.clip_text
			if trims and not (n is Label and n.autowrap_mode != TextServer.AUTOWRAP_OFF):
				var font: Font = n.get_theme_font("font")
				var fs: int = n.get_theme_font_size("font_size")
				var tw := font.get_string_size(n.tr(n.text), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
				var room: float = n.size.x - (16.0 if n is Button else 0.0)
				if tw > room + 2.0:
					_once(seen, "TRIMMED %s %s '%s' text=%d room=%d" % [what, n.get_class(), n.tr(n.text).left(50), tw, room])

func _once(seen: Dictionary, s: String) -> void:
	if not seen.has(s):
		seen[s] = true
		note(s)

func _run() -> void:
	await get_tree().create_timer(2.5).timeout
	var buddy
	for n in get_tree().root.get_children():
		if n.has_method("open_garage"): buddy = n
	var bwin: Window = buddy._window
	var usable := _usable(bwin)
	var scale := UiTheme.ui_scale(bwin.current_screen)
	note("dpi=%s os_scale=%s" % [DisplayServer.screen_get_dpi(bwin.current_screen), DisplayServer.screen_get_scale(bwin.current_screen)])
	note("screen=%s usable=%s ui=%s lang=%s buddyScale=%s text_scale=%s window=%s" % [DisplayServer.screen_get_size(bwin.current_screen), usable, scale, TranslationServer.get_locale(), buddy.SCALE, buddy.text_scale(), bwin.size])
	# --- Buddy on the road
	var r := Rect2i(bwin.position, bwin.size)
	var body := Rect2(buddy._view_to_art(Rect2()).position, Vector2.ZERO)
	if r.end.y > usable.end.y + bwin.size.y / 2 or r.position.x > usable.end.x or r.end.x < usable.position.x:
		note("BUDDY-OFFSCREEN rect=%s usable=%s" % [r, usable])
	if buddy.text_scale() + 0.01 < scale:
		note("BUDDY-TEXT-SMALL text_scale=%s ui=%s (SCALE %s)" % [buddy.text_scale(), scale, buddy.SCALE])
	# A long speech bubble, in the language showing.
	var long_text := tr("Your buddy is driving along the bottom of your screen, just above the taskbar. Type anywhere to drive; right-click the buddy for its menu.")
	buddy.say(long_text, 30.0)
	await _wait(5)
	var lines: PackedStringArray = buddy._wrap(buddy._speech, buddy.FONT, 12, buddy.view_size().x - 24.0)
	var head: Vector2 = buddy._head_in_view()
	var h := lines.size() * 14.0 + 8.0
	if head.y - h - 30.0 < 2.0:
		note("BUBBLE-CRAMPED %d lines, bubble %d tall, head at %d (would need top at %d)" % [lines.size(), h, head.y, head.y - h - 30.0])
	for line in lines:
		var lw: float = buddy.FONT.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		if lw > buddy.view_size().x - 4.0:
			note("BUBBLE-WIDE line '%s' %d > %d" % [line.left(30), lw, buddy.view_size().x])
	_shot(bwin, "buddy_bubble")
	buddy.say("", 0.0)
	# Right-click menu in the bottom-right corner and the top-left.
	for at in [usable.end - Vector2i(3, 3), usable.position + Vector2i(3, 3)]:
		buddy._popup_menu(at)
		await _wait(5)
		var m: PopupMenu = buddy._menu
		_check_on_screen(m, "menu@%s" % at)
		if m.size.y > usable.size.y:
			note("MENU-TOO-TALL %d > %d" % [m.size.y, usable.size.y])
		_shot(m, "menu")
		m.hide()
	# Stop card.
	var trip: Dictionary = Route.TRIPS[0]
	var stop: Dictionary = trip.stops[min(5, trip.stops.size() - 1)]
	if buddy._garage:
		buddy._garage.hide()
	for st in [stop, trip.stops[-1]]:
		buddy._show_stop_card(st, [])
		await _wait(8)
		if buddy._stop_card and buddy._stop_card.visible:
			_check_on_screen(buddy._stop_card, "stop card %s" % st.id)
			_check_controls(buddy._stop_card, "stop card")
			if buddy._stop_card.size.y > usable.size.y:
				note("STOPCARD-TOO-TALL %d > %d" % [buddy._stop_card.size.y, usable.size.y])
			_shot(buddy._stop_card, "stop_card_" + str(st.id))
			buddy._stop_card.hide()
			await _wait(2)
		else:
			note("no stop card shown for %s" % st.id)
	# --- Garage
	buddy.open_garage()
	await _wait(10)
	var g: Window = buddy._garage
	g.end_tour()
	await _wait(3)
	_check_on_screen(g, "garage open")
	var widths := {}
	g.build_all_tabs()
	await _wait(3)
	var first_w := g.size.x
	for pages in g._page_sets_all:
		for page in pages:
			var p = page
			while p and p.get_parent() != g._tabs: p = p.get_parent()
			if p == null: continue
			g._tabs.current_tab = g._tabs.get_tab_idx_from_control(p)
			page.get_meta("button").button_pressed = true
			await _wait(4)
			var name := "%s/%s" % [g._tabs.get_tab_title(g._tabs.current_tab), page.get_meta("button").text]
			if g._scroll.get_h_scroll_bar().visible:
				note("GARAGE-HSCROLL %s layout=%d window=%d" % [name, g._layout.get_combined_minimum_size().x, g.size.x / g.content_scale_factor])
			_check_controls(g, "garage " + name)
			widths[g.size.x] = name
			if name in ["Collection/Shell box", "Settings/Sizes and colours", "Awards/Awards"]:
				_shot(g, "garage_" + name.replace("/", "_").replace(" ", "_"))
	g.back_to_garage()
	g._decorate_button.button_pressed = true
	await _wait(5)
	if g._scroll.get_h_scroll_bar().visible:
		note("GARAGE-HSCROLL decorate")
	_check_controls(g, "garage decorate")
	widths[g.size.x] = "decorate"
	_shot(g, "garage_decorate")
	g._decorate_button.button_pressed = false
	if widths.size() > 1:
		note("GARAGE-WIDTH-CHANGES from %d: %s" % [first_w, widths])
	_check_on_screen(g, "garage after pages")
	# Smallest size the Garage allows.
	g.size = Vector2i(10, 10)
	await _wait(5)
	_check_controls(g, "garage at min %s" % g.size)
	_shot(g, "garage_min")
	# --- Other windows
	g._open_big_map()
	await _wait(10)
	_check_on_screen(g._big_map, "big map")
	_check_controls(g._big_map, "big map")
	_shot(g._big_map, "big_map")
	g._big_map.size = Vector2i(10, 10)
	await _wait(5)
	_check_controls(g._big_map, "big map min")
	_shot(g._big_map, "big_map_min")
	g._big_map.hide()
	g._open_trip_log(trip)
	await _wait(10)
	_check_on_screen(g._trip_log_window, "trip log")
	_check_controls(g._trip_log_window, "trip log")
	_shot(g._trip_log_window, "trip_log")
	g._trip_log_window.hide()
	if g._souvenirs.size() > 0:
		g._open_souvenir(g._souvenirs[0].souvenir)
		await _wait(10)
		_check_on_screen(g._souvenir_window, "souvenir")
		_check_controls(g._souvenir_window, "souvenir")
		_shot(g._souvenir_window, "souvenir")
		g._souvenir_window.hide()
	g._open_postcard(stop)
	await _wait(10)
	_check_on_screen(g._card_window, "postcard")
	_check_controls(g._card_window, "postcard")
	_shot(g._card_window, "postcard")
	g._card_window.hide()
	# The tour, opened on its own.
	g.start_tour()
	await _wait(5)
	_check_controls(g, "tour")
	_shot(g, "tour")
	g.end_tour()
	note("DONE")
	get_tree().quit()
