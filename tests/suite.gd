extends RefCounted
## The tests themselves; tests/run_tests.gd runs them (see there).
## This isn't the --script itself because newer Godot (4.8) compiles a
## --script before the autoloads are registered, so every script that names
## GameState failed to compile and its functions went missing.

var root: Window  # the SceneTree's root, set by run_tests.gd
const TEST_SAVE := "user://test_save.json"
const MILE := Route.FEET_PER_MILE

var _failures := 0
var _checks := 0
var _test := ""
var _game_state: GDScript


func run() -> int:
	_game_state = load("res://scripts/game_state.gd")
	root.get_node("GameState").total_keys = EVERYTHING_ON_ROAD  # for what draws from the autoload (Traffic)
	var times := []  # [ms, test], printed (slowest first) with TEST_TIMES=1
	for test in [
		"test_stops_between", "test_after_wraps", "test_add_feet_passes_stops", "test_trip_end_starts_next",
		"test_choose_next_trip", "test_long_jump_over_trips", "test_migrate_old_save", "test_remap_after_miles_change", "test_save_round_trip",
		"test_backup_recovery", "test_rewards_from_earlier_stops", "test_daily_goal_once_a_day",
		"test_roadside_event", "test_every_trip_is_sound", "test_weather", "test_holidays", "test_year_review",
		"test_see_the_usa_needs_every_trip", "test_garage_filter", "test_travel_map", "test_states", "test_passport", "test_camp", "test_road_signs", "test_stop_card", "test_change_trip", "test_journal", "test_key_calendar", "test_roads_and_towns", "test_town_signs", "test_award_order", "test_souvenirs", "test_terrain", "test_catalog_unique", "test_held_extras", "test_trip_runs", "test_export_import", "test_export_import_photos", "test_versions", "test_typing_speed", "test_palette", "test_own_trip", "test_backwards", "test_award_badges", "test_card_maps", "test_garage_room", "test_saved_postcard", "test_trip_page", "test_settings_checkup", "test_autostart_files", "test_volume_setting", "test_buddy_size", "test_photos", "test_scrapbook", "test_weekly", "test_decor", "test_odometer", "test_companions", "test_radio", "test_fishing", "test_night_sky", "test_names", "test_gift_shop", "test_plates", "test_mishaps", "test_birthday", "test_letters", "test_wildlife", "test_bingo", "test_hitchhikers", "test_banner_planes", "test_i_spy", "test_state_quiz", "test_yard_sales", "test_car_wash", "test_drive_in", "test_clouds", "test_rainbows", "test_marshmallows", "test_firefly_jar", "test_kites", "test_seashells", "test_collection_sections", "test_little_things_settings", "test_every_item_obtainable", "test_buddy_look", "test_pointer_play", "test_mouse_counts", "test_breaks", "test_out_of_the_way", "test_hide_for_a_while", "test_window_ledges", "test_languages", "test_faces_forward", "test_stream_mode", "test_ghost_race", "test_monitors", "test_town_weather", "test_friend_visits", "test_combo_steady", "test_unfolding",
	]:
		_test = test
		var started := Time.get_ticks_msec()
		call(test)
		times.append([Time.get_ticks_msec() - started, test])
	_cleanup()
	if OS.get_environment("TEST_TIMES") != "":
		times.sort_custom(func(a, b): return a[0] > b[0])
		for each in times.slice(0, 10):
			print("%6d ms  %s" % each)
	print("%d checks, %d failed" % [_checks, _failures])
	return 1 if _failures > 0 else 0


func check(ok: bool, what: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
		printerr("FAIL %s: %s" % [_test, what])


## A new game, with every achievement already won so their bonus feet don't
## upset the distances.
## Enough keys for everything along the road to have come along (Unfolding).
const EVERYTHING_ON_ROAD := 1000000


func fresh() -> Node:
	var state: Node = _game_state.new()
	state.save_path = TEST_SAVE
	state._keys_to_works = 1 << 40
	state.total_keys = EVERYTHING_ON_ROAD  # the tests of the things along the road want them there
	for ach in Catalog.ACHIEVEMENTS:
		state.achievements[ach.id] = true
	return state


func ids(stops: Array) -> Array:
	return stops.map(func(stop): return stop.id)


# --- Route ----------------------------------------------------------------------

func test_stops_between() -> void:
	var route66 := Route.find_trip("route66")
	var sl := Route.feet_at(Route.find("st_louis"))
	var passed := ids(Route.stops_between(route66, 0, sl))
	check(passed.front() == "cicero", "the first stop after the start is Cicero, got %s" % passed.front())
	check(passed.back() == "st_louis", "St. Louis at exactly its mile counts, got %s" % passed.back())
	check(not "chicago" in passed, "the start isn't reached by driving")
	check(Route.stops_between(route66, sl, sl).is_empty(), "no distance, no stops")
	check(ids(Route.stops_between(route66, sl - MILE, sl + MILE)) == ["st_louis"], "just St. Louis")
	check(Route.next_stop(route66, sl).id == "rolla", "after St. Louis comes Rolla")
	check(Route.current_stop(route66, sl).id == "st_louis", "at St. Louis")


func test_after_wraps() -> void:
	for i in Route.TRIPS.size():
		var expected: Dictionary = Route.TRIPS[(i + 1) % Route.TRIPS.size()]
		check(Route.after(Route.TRIPS[i].id).id == expected.id, "%s is followed by %s" % [Route.TRIPS[i].id, expected.id])
	check(Route.find_trip("no such trip").id == Route.TRIPS[0].id, "an unknown trip is the first")


# --- Driving --------------------------------------------------------------------

func test_add_feet_passes_stops() -> void:
	var state := fresh()
	var reached := []
	state.stop_reached.connect(func(stop, _drive, _rewards): reached.append(stop.id))
	state.add_feet(46 * MILE)
	check(reached == ["cicero", "willowbrook", "joliet"], "stops on the way, in order: %s" % [reached])
	check(state.owns("car"), "Joliet's reward, the car, is unlocked")
	check(state.trip_at == 46 * MILE and state.feet == 46 * MILE, "46 miles along")
	check(state.trip_log[state.today()].stops == ["cicero", "willowbrook", "joliet"], "the day's log lists the stops")
	state.free()


func test_trip_end_starts_next() -> void:
	var state := fresh()
	state.trip_at = Route.trip_feet(state.trip()) - 100
	var started := []
	var reached := []
	var had_postcard := []
	state.trip_started.connect(func(trip): started.append(trip.id))
	state.stop_reached.connect(func(stop, _drive, _rewards):
		reached.append(stop.id)
		had_postcard.append(state.postcards.has(stop.id)))
	state.add_feet(1000)
	check(reached == ["santa_monica"], "Santa Monica reached: %s" % [reached])
	check(had_postcard == [true], "its postcard is collected by the time its card is shown")
	check(started == ["pacific"], "then on to the Pacific Coast Highway: %s" % [started])
	check(state.trip_id == "pacific" and state.trip_at == 900, "900 ft up the coast, at %d" % state.trip_at)
	check(state.trips_done == {"route66": 1}, "Route 66 counted as driven: %s" % [state.trips_done])
	check(state.stat_value("drove_route66") == 1 and state.trips_completed() == 1, "trip stats")
	check(state.postcards.has("santa_monica"), "Santa Monica's postcard")
	state.free()


func test_choose_next_trip() -> void:
	var state := fresh()
	check(state.upcoming_trip().id == "pacific", "the coast is next by default")
	state.choose_next_trip("route66")
	check(state.upcoming_trip().id == "route66", "chose Route 66 again")
	state.trip_at = Route.trip_feet(state.trip()) - 10
	state.add_feet(20)
	check(state.trip_id == "route66" and state.trip_at == 10, "back on Route 66")
	check(state.next_trip_id == "", "the choice is used up")
	check(state.trips_done.get("route66") == 1, "and counted")
	state.choose_next_trip("pacific")
	check(state.next_trip_id == "", "choosing the usual next trip stores nothing")
	state.free()


func test_long_jump_over_trips() -> void:
	var state := fresh()
	var total := 0
	for trip in Route.TRIPS:
		total += Route.trip_feet(trip)
	var reached := []
	state.stop_reached.connect(func(stop, _drive, _rewards): reached.append(stop.id))
	state.add_feet(total * 2 + 7 * MILE)
	for trip in Route.TRIPS:
		check(state.trips_done.get(trip.id) == 2, "%s driven twice" % trip.id)
	check(state.trip_id == Route.TRIPS[0].id and state.trip_at == 7 * MILE, "7 miles into the first trip again")
	var expected := 0
	for trip in Route.TRIPS:
		expected += (trip.stops.size() - 1) * 2
	expected += 1  # Cicero again
	check(reached.size() == expected, "every stop passed each time: %d of %d" % [reached.size(), expected])
	check(reached.count("cicero") == 3, "Cicero three times")
	check(state.stat_value("trips_seen") == Route.TRIPS.size(), "every trip seen")
	state.free()


func test_see_the_usa_needs_every_trip() -> void:
	var state := fresh()
	state.achievements.erase("all_trips")
	state.add_feet(Route.trip_feet(Route.TRIPS[0]))
	check(state.stat_value("trips_seen") == 1, "one trip seen")
	check(not state.achievements.has("all_trips"), "not yet See the USA")
	var rest := 0
	for trip in Route.TRIPS.slice(1):
		rest += Route.trip_feet(trip)
	state.add_feet(rest)
	check(state.stat_value("trips_seen") == Route.TRIPS.size(), "every trip seen")
	check(state.achievements.has("all_trips") and state.owns("hat_stars"), "See the USA earned, with its hat")
	check(Catalog.goal_of(Catalog.ACHIEVEMENTS.filter(func(a): return a.id == "all_trips")[0]) == Route.TRIPS.size(),
			"its goal is every trip")
	state.free()


# --- Saving ---------------------------------------------------------------------

func test_migrate_old_save() -> void:
	var r66 := Route.trip_feet(Route.find_trip("route66"))
	var pch := Route.trip_feet(Route.find_trip("pacific"))
	var state := fresh()
	state.feet = r66 + 455 * MILE
	state._load_trip({feet = state.feet})
	check(state.trip_id == "pacific" and state.trip_at == 455 * MILE, "on the coast at mile 455")
	check(state.trips_done == {"route66": 1}, "Route 66 done once: %s" % [state.trips_done])
	state.free()

	state = fresh()
	state.feet = (r66 + pch) * 2 + 100 * MILE
	state._load_trip({feet = state.feet})
	check(state.trip_id == "route66" and state.trip_at == 100 * MILE, "third time on Route 66")
	check(state.trips_done == {"route66": 2, "pacific": 2}, "each twice: %s" % [state.trips_done])
	state.free()


func test_remap_after_miles_change() -> void:
	var route66 := Route.find_trip("route66")
	var old: Array = Route.MILES_BEFORE_ROADS.route66
	check(old.size() == route66.stops.size(), "an old mile for every stop")
	# Halfway between Rolla and Springfield, MO in the old miles stays halfway.
	var rolla: int = route66.stops.find(Route.find("rolla"))
	var at: int = (old[rolla] + old[rolla + 1]) * MILE / 2
	var now := Route.remap_feet(route66, at, old)
	var expect := (Route.feet_at(route66.stops[rolla]) + Route.feet_at(route66.stops[rolla + 1])) / 2
	check(absi(now - expect) <= 1, "halfway stays halfway: %d vs %d" % [now, expect])
	check(Route.remap_feet(route66, 0, old) == 0, "the start stays the start")
	# An old save (no trip_miles) is moved; a new one isn't.
	var state := fresh()
	state._load_trip({trip_id = "route66", trip_at = at})
	check(state.trip_at == now, "an old save is moved: %d" % state.trip_at)
	var miles: Array = route66.stops.map(func(stop): return float(stop.miles))
	state._load_trip({trip_id = "route66", trip_at = 12345, trip_miles = miles})
	check(state.trip_at == 12345, "a save with today's miles stays put: %d" % state.trip_at)
	# A save from before Philadelphia began the New England trip: halfway
	# from New York to New Haven stays halfway between them.
	var newengland := Route.find_trip("newengland")
	var before: Array = newengland.stops.slice(1).map(func(stop): return stop.miles - newengland.stops[1].miles)
	state._load_trip({trip_id = "newengland", trip_at = before[1] * MILE / 2, trip_miles = before})
	var halfway := (Route.feet_at(newengland.stops[1]) + Route.feet_at(newengland.stops[2])) / 2
	check(absi(state.trip_at - halfway) <= 1, "a save from before Philadelphia keeps its place: %d vs %d" % [state.trip_at, halfway])
	state.free()


func test_settings_checkup() -> void:
	_cleanup()
	var garage: GDScript = load("res://scripts/garage.gd")
	var state := fresh()
	# Every on/off setting is somewhere on the Settings tab.
	var shown := {"muted": true, "engine_sounds": true, "high_contrast": true, "colour_blind": true, "check_updates": true,
			"stream_mode": true}  # stream_mode has a section of its own on the second page
	for group in garage.SETTING_GROUPS:
		for entry in group[1]:
			check(not shown.has(entry[0]), "%s is shown once" % entry[0])
			shown[entry[0]] = true
			check(state.settings.has(entry[0]) and state.settings[entry[0]] is bool, "%s is an on/off setting" % entry[0])
	for key in state.settings:
		if state.settings[key] is bool and key != "tour_done":
			check(shown.has(key), "the %s setting can be changed in Settings" % key)
	# Putting them back.
	for key in garage.SETTINGS_RESET:
		check(state.default_settings().has(key), "%s has a default to go back to" % key)
	state.settings.chatty = false
	state.settings.volume = 0.3
	check(state.default_settings(["chatty", "volume"]) == {"chatty": true, "volume": 1.0}, "the defaults")
	check(state.settings.chatty == false, "and asking for them changes nothing")
	# A save with odd values in it keeps the defaults for those.
	var file := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_string(JSON.stringify({feet = 10, settings = {chatty = "nope", roadside = false, volume = 3,
			ui_scale = [1], radio = 5, daily_goal = 5000}}))
	file.close()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.settings.chatty == true and loaded.settings.roadside == false, "a yes/no setting of the wrong sort is ignored")
	check(loaded.settings.volume == 1.0 and loaded.settings.ui_scale == 0.0 and loaded.settings.radio == "",
			"so are numbers and names that aren't: %s" % [loaded.settings])
	check(loaded.settings.daily_goal == 5000, "and good ones are kept")
	var odd := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	odd.store_string(JSON.stringify({feet = 10, settings = [1, 2]}))
	odd.close()
	var again := fresh()
	again.load_game()
	check(again.settings == again.default_settings(), "settings that aren't a list of settings are all the defaults")
	_cleanup()


func test_save_round_trip() -> void:
	_cleanup()
	var state := fresh()
	state.add_feet(Route.trip_feet(state.trip()) + 30 * MILE)
	state.choose_next_trip("route66")
	state.settings.daily_goal = 5000
	state.settings.ui_scale = 1.5
	state.settings.chatty = false
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.feet == state.feet, "feet")
	check(loaded.trip_id == "pacific" and loaded.trip_at == 30 * MILE, "trip and place")
	check(loaded.trips_done == {"route66": 1}, "trips done: %s" % [loaded.trips_done])
	check(loaded.next_trip_id == state.next_trip_id and loaded.upcoming_trip().id == "route66", "the chosen next trip")
	check(loaded.settings.daily_goal == 5000, "a number setting")
	check(loaded.settings.ui_scale == 1.5 and loaded.settings.ui_scale is float, "a fractional setting")
	check(loaded.settings.chatty == false, "a yes/no setting")
	check(loaded.postcards.has("santa_monica"), "postcards")
	check(loaded.owns("dragon") and loaded.owns("paint_sunset"), "rewards")
	check(not loaded.recovered_from_backup, "read the save itself")
	state.free()
	loaded.free()


func test_backup_recovery() -> void:
	_cleanup()
	var state := fresh()
	state.add_feet(100)
	state.save_game()
	state.add_feet(100)
	state.save_game()
	check(FileAccess.file_exists(TEST_SAVE + ".bak"), "the first save is kept as the backup")
	check(not FileAccess.file_exists(TEST_SAVE + ".tmp"), "no temporary file left")
	var file := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_string("{ \"feet\": 2")  # cut off mid-save
	file.close()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.recovered_from_backup, "loaded from the backup")
	check(loaded.feet == 100, "with the backup's distance, got %d" % loaded.feet)
	var kept := DirAccess.get_files_at("user://") as Array
	check(kept.any(func(name): return name.begins_with("test_save.json.damaged-")), "the damaged save is kept aside")
	state.free()
	loaded.free()


func test_export_import() -> void:
	_cleanup()
	var state := fresh()
	state.add_feet(40 * MILE)
	state.total_keys = 1234
	var copy := "user://test_export.json"
	check(state.export_save(copy), "exported")
	var about: Dictionary = state.describe_save(copy)
	check(about.get("miles") == 40 and about.get("keys") == 1234 and about.get("trip") == state.trip().name,
			"describes the export: %s" % [about])
	check(state.describe_save(TEST_SAVE + ".nothing").is_empty(), "no file isn't a save")
	var other := FileAccess.open("user://test_other.json", FileAccess.WRITE)
	other.store_string("{\"hello\": 1}")
	other.close()
	check(state.import_save("user://test_other.json") != "", "won't import a file that isn't a save")
	check(state.import_save(TEST_SAVE) != "", "won't import the save over itself")

	var elsewhere := fresh()  # another computer, further along
	elsewhere.save_path = "user://test_elsewhere.json"
	elsewhere.add_feet(90 * MILE)
	elsewhere.total_keys = 9999
	check(elsewhere.export_save(copy), "exported from elsewhere")
	check(state.import_save(copy) == "", "imported")
	check(FileAccess.file_exists(TEST_SAVE + ".before-import"), "the old save is kept")
	state.add_feet(MILE)
	state.save_game()  # locked: must not overwrite the imported save
	var loaded := fresh()
	loaded.load_game()
	check(loaded.feet == 90 * MILE and loaded.total_keys == 9999, "the import is what loads, got %d ft" % loaded.feet)
	for path in [copy, "user://test_other.json", "user://test_elsewhere.json", "user://test_elsewhere.json.bak", TEST_SAVE + ".before-import"]:
		DirAccess.remove_absolute(path)
	state.free()
	elsewhere.free()
	loaded.free()


func test_export_import_photos() -> void:
	_cleanup()
	var here := "user://test_photos_here"
	var there := "user://test_photos_there"
	for folder in [here, there]:
		DirAccess.make_dir_recursive_absolute(folder)
	# Two photos taken on the first computer.
	var elsewhere := fresh()
	elsewhere.save_path = "user://test_elsewhere.json"
	elsewhere.add_feet(70 * MILE)
	elsewhere.total_keys = 123456789
	for name in ["Joliet.png", "Pontiac.png"]:
		var image := Image.create(4, 4, false, Image.FORMAT_RGB8)
		image.fill(Color.RED if name == "Joliet.png" else Color.BLUE)
		image.save_png(there.path_join(name))
		elsewhere.add_photo({file = there.path_join(name), day = "2026-12-01", time = "10:00", trip = "route66", place = name.get_basename()})
	elsewhere.add_photo({file = there.path_join("Gone.png"), day = "2026-12-02", time = "11:00", trip = "route66", place = "Gone"})
	var copy := "user://test_export.zip"
	check(elsewhere.export_save(copy), "exported a zip")
	var about: Dictionary = elsewhere.describe_save(copy)
	check(about.get("miles") == 70 and about.get("photos") == 2, "describes the zip: %s" % [about])

	# On this computer a different picture already has one of the names.
	var clash := Image.create(4, 4, false, Image.FORMAT_RGB8)
	clash.fill(Color.GREEN)
	clash.save_png(here.path_join("Pontiac.png"))
	var state := fresh()
	check(state.import_save(copy, here) == "", "imported the zip")
	var loaded := fresh()
	loaded.load_game()
	check(loaded.feet == 70 * MILE and loaded.total_keys == 123456789, "the zip's save loads, got %d keys" % loaded.total_keys)
	var files := {}
	for photo in loaded.photos:
		files[photo.place] = photo.file
	check(files.get("Joliet") == here.path_join("Joliet.png") and FileAccess.file_exists(files.get("Joliet", "")),
			"photos are unpacked here: %s" % [files])
	check(files.get("Pontiac") == here.path_join("Pontiac (2).png") and FileAccess.file_exists(files.get("Pontiac", "")),
			"a photo doesn't overwrite a different one: %s" % [files])
	check(Image.load_from_file(here.path_join("Pontiac.png")).get_pixel(0, 0).g > 0.9, "the photo already here is untouched")
	check(files.has("Gone"), "a photo that was missing stays listed")

	# Importing the same zip again doesn't make more copies.
	var again := fresh()
	check(again.import_save(copy, here) == "", "imported again")
	check(DirAccess.get_files_at(here).size() == 3, "no extra copies: %s" % [DirAccess.get_files_at(here)])

	for folder in [here, there]:
		for name in DirAccess.get_files_at(folder):
			DirAccess.remove_absolute(folder.path_join(name))
		DirAccess.remove_absolute(folder)
	for path in [copy, "user://test_elsewhere.json", "user://test_elsewhere.json.bak", TEST_SAVE + ".before-import"]:
		DirAccess.remove_absolute(path)
	elsewhere.free()
	state.free()
	loaded.free()
	again.free()


func test_typing_speed() -> void:
	var state := fresh()
	var day: String = state.today()
	var records := []
	state.typing_record.connect(func(wpm): records.append(wpm))
	# Two minutes at 5 keys a second (60 wpm), reported every quarter second.
	var t := 1000.0
	for i in 480:
		state._time_typing(day, 1 if i % 4 else 2, t)  # 5 keys a second
		t += 0.25
	check(absf(state.typing[day].secs - 119.75) < 0.01, "time spent typing: %s" % state.typing[day].secs)
	check(state.wpm_on(day) == 60, "60 wpm, got %d" % state.wpm_on(day))
	check(state.typing[day].best == 60, "best minute, got %d" % state.typing[day].best)
	check(records.is_empty(), "no record without one to beat")
	# A long pause isn't counted; then a faster spell beats the record, once.
	t += 600.0
	for i in 400:
		state._time_typing(day, 2, t)  # 8 keys a second
		t += 0.25
	check(absf(state.typing[day].secs - (119.75 + 99.75)) < 0.01, "the pause isn't typing time")
	check(state.typing[day].best == 96, "the faster minute: %d" % state.typing[day].best)
	check(records.size() == 1 and records[0] > 60, "one record cheered: %s" % [records])
	check(state.wpm_over(7) == state.wpm_on(day), "the week is just today")
	check(state.wpm_on("2000-01-01") == 0, "no typing, no speed")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.typing[day].best == 96 and loaded.wpm_on(day) == state.wpm_on(day), "speed is saved")
	state.free()
	loaded.free()


func test_versions() -> void:
	var updates: GDScript = load("res://scripts/updates.gd")
	check(updates.is_newer("v1.1", "1.0"), "1.1 > 1.0")
	check(updates.is_newer("1.10", "1.9"), "1.10 > 1.9")
	check(updates.is_newer("1.2", "1.1.9"), "1.2 > 1.1.9")
	check(not updates.is_newer("1.1", "1.1"), "not newer than itself")
	check(not updates.is_newer("v1.0", "1.1"), "older isn't newer")
	check(not updates.is_newer("1.1", "1.1.0"), "1.1 is 1.1.0")
	check(updates.current() != "0", "the game has a version")


func test_palette() -> void:
	var normal_green := UiTheme.GREEN
	UiTheme.apply_palette(false, true)
	check(UiTheme.GREEN != normal_green, "colour-blind swaps the done colour")
	check(UiTheme.GREEN.b > UiTheme.GREEN.g, "done is blue for colour-blind")
	UiTheme.apply_palette(true, false)
	check(UiTheme.TEXT == Color.WHITE, "high contrast has white text")
	check(UiTheme.BACKGROUND.get_luminance() < 0.05, "high contrast has a near-black background")
	check(UiTheme.make().get_icon("checked", "CheckBox") != null, "tick boxes have icons")
	UiTheme.apply_palette(false, false)
	check(UiTheme.GREEN == normal_green, "the normal colours come back")
	var garage: GDScript = load("res://scripts/garage.gd")
	var tabs := {}
	for stop in garage.TOUR:
		tabs[stop[0]] = true
	check(tabs.size() == 9, "the tour shows where all 9 pages are")
	for stop in garage.TOUR.slice(1):
		var spot: Rect2 = garage.tour_spot(stop[3])
		check(spot.has_area() and Rect2(Vector2.ZERO, GarageRoom.DESIGN).encloses(spot), "the tour points at the %s in the room" % stop[3])


func test_rewards_from_earlier_stops() -> void:
	_cleanup()
	var state := fresh()
	state.add_feet(301 * MILE)
	state.owned.erase("boat")  # as if St. Louis's reward were added in an update
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.owns("boat"), "St. Louis's reward collected on load")
	check(not loaded.owns("suit_racer"), "but not Rolla's, still ahead")
	state.free()
	loaded.free()


# --- Typing -------------------------------------------------------------------

func test_daily_goal_once_a_day() -> void:
	var state := fresh()
	state.settings.daily_goal = 1000
	var bonuses := []
	state.daily_goal_reached.connect(func(bonus, _days): bonuses.append(bonus))
	state.add_keys(999)
	check(bonuses.is_empty(), "not yet")
	state.add_keys(1)
	check(bonuses.size() == 1 and bonuses[0] > 0, "goal reached once: %s" % [bonuses])
	state.add_keys(5000)
	check(bonuses.size() == 1, "and only once a day")
	check(state.goal_streak() == 1, "a streak of one day")
	state.free()


func test_roadside_event() -> void:
	var state := fresh()
	var events := []
	state.roadside_event.connect(func(event, _feet): events.append(event.id))
	state._keys_to_event = 1
	state.add_keys(5)
	check(events.size() == 1 and state.stats.roadside == 1, "one roadside event: %s" % [events])
	check(state._keys_to_event >= Roadside.EVERY_MIN_KEYS, "the next one a while off")
	state.settings.roadside = false
	state._keys_to_event = 1
	state.add_keys(5)
	check(events.size() == 1, "none when they're switched off")
	state.free()
	# Road works slow you down for a while, then the road's clear again.
	state = fresh()
	state.settings.roadside = true
	var works := []
	state.road_works_changed.connect(func(on): works.append(on))
	state._keys_to_works = 10
	state.add_keys(10)
	check(works == [true] and state.road_works == state.WORKS_KEYS, "road works start: %s" % [works])
	var before: int = state.feet
	state.add_keys(100)
	var slowed: int = state.feet - before
	check(slowed == int(100 * state.stride() * state.WORKS_PACE) or slowed == int(100 * state.stride() * state.WORKS_PACE) + 1,
			"slow going through the works: %d" % slowed)
	state.add_keys(state.WORKS_KEYS)
	check(works == [true, false] and state.road_works == 0, "and then they're done: %s" % [works])
	state.free()
	# Some only happen at their time of year.
	var october := {}
	var june := {}
	for i in 400:
		october[Roadside.pick("newengland", 10).id] = true
		june[Roadside.pick("newengland", 6).id] = true
	check(october.has("leaf_peepers") and october.has("cider_donuts"), "leaf peepers and cider donuts in October")
	check(not june.has("leaf_peepers") and not june.has("cider_donuts") and june.has("lobster_roll"), "but not in June")
	for event in Roadside.EVENTS:
		check(event.get("months", [1]).all(func(month): return month >= 1 and month <= 12), "%s's months are months" % event.id)


# --- Data -----------------------------------------------------------------------

## Every item can be won exactly once: no stop gives a reward another stop
## already gives, and nothing that isn't free is left with no way to get it.
func test_buddy_look() -> void:
	# Every choice on the Buddy tab sticks, whether it comes from a tile
	# (PARTS' StringName keys) or a save (Strings).
	for part in Look.PARTS:
		for id in Look.PARTS[part]:
			var picked := Look.cleaned({part: id})
			check(picked[part] == String(id) and picked[part] is String, "picking %s %s sticks" % [part, id])
			check(Look.cleaned({part: String(id)})[part] == String(id), "a saved %s %s loads" % [part, id])
	check(Look.cleaned({hair = "nonsense"}).hair == Look.DEFAULT.hair, "an unknown hair is dropped")
	for i in 20:
		var look := Look.random()
		check(Look.cleaned(look) == Look.cleaned(JSON.parse_string(JSON.stringify(look))), "a random look survives saving")


func test_every_item_obtainable() -> void:
	var given := {}
	for trip in Route.TRIPS:
		for stop in trip.stops:
			for id in stop.rewards:
				check(not given.has(id), "%s's reward %s isn't also given at %s" % [stop.id, id, given.get(id, "")])
				given[id] = stop.id
	for slot in Catalog.SLOTS:
		for item in Catalog.SLOTS[slot]:
			if not item.get("free", false):
				check(given.has(item.id) or not Catalog.achievement_for(item.id).is_empty()
						or not GiftShop.for_paint(item.id).is_empty(),
						"%s can be won at a stop or for an achievement, or bought" % item.id)
				check(not (given.has(item.id) and not GiftShop.for_paint(item.id).is_empty()),
						"%s isn't both won and sold" % item.id)


func test_every_trip_is_sound() -> void:
	var scenery: GDScript = load("res://scripts/scenery.gd")  # loaded late: it needs the autoloads
	var seen := {}
	for trip in Route.TRIPS:
		var miles := -1
		for stop in trip.stops:
			check(not seen.has(stop.id), "stop id %s is used once" % stop.id)
			seen[stop.id] = true
			check(stop.miles > miles, "%s comes after the stop before it" % stop.id)
			miles = stop.miles
			check(Route.STATE_NAMES.has(stop.state), "%s's state %s has a map name" % [stop.id, stop.state])
			for id in stop.rewards:
				check(not Catalog.find_any(id).is_empty(), "%s's reward %s is in the catalog" % [stop.id, id])
			if stop.get("major", false):
				check(ResourceLoader.exists("res://art/postcards/%s.png" % stop.id), "%s has a postcard" % stop.id)
		check(trip.stops[0].miles == 0, "%s starts at mile 0" % trip.id)
		check(scenery.PROPS.has(trip.sign), "%s's road sign %s is drawn" % [trip.id, trip.sign])
		check(Catalog.ACHIEVEMENTS.any(func(ach): return ach.stat == "drove_" + trip.id), "%s has an achievement" % trip.id)
		for stop in trip.stops:
			check(scenery.REGIONS.has(stop.region), "%s's region %s has scenery" % [stop.id, stop.region])
	for vehicle in Catalog.VEHICLES:
		var script: GDScript = load(vehicle.script)
		check(script != null and script.can_instantiate(), "%s's script loads" % vehicle.id)


func _cleanup() -> void:
	for name in DirAccess.get_files_at("user://"):
		if name.begins_with("test_save.json"):
			DirAccess.remove_absolute("user://" + name)


func test_weather() -> void:
	var scenery: GDScript = load("res://scripts/scenery.gd")
	var regions: Array = scenery.REGIONS.keys()
	var kinds := {}
	for month in range(1, 13):
		for day in range(1, 29, 3):
			for h in range(0, 24, 4):
				for region in regions:
					var w: String = scenery.weather(region, h + 1.0, {year = 2026, month = month, day = day})
					kinds[w] = true
					check(w in ["clear", "rain", "storm", "snow", "heat"], "weather %s is a kind of weather" % w)
					if w == "storm":
						check((region in scenery.MONSOON or region in scenery.MOUNTAIN_STORMS) and month in [7, 8, 9] and h + 1.0 >= 13.0,
								"storms only on summer afternoons in the Southwest and Colorado (%s %d %d)" % [region, month, h])
					if w == "snow":
						check((month in [11, 12, 1, 2, 3] or (region in scenery.NORTH and month in [10, 4])) and region != "desert", "snow only in winter, not in the desert (%s %d)" % [region, month])
					if w == "heat":
						check(region in scenery.HOT_REGIONS and month in [5, 6, 7, 8, 9], "heat only in a hot summer (%s %d)" % [region, month])
	check(kinds.size() == 5, "every kind of weather happens sometime (%s)" % [kinds.keys()])
	check(scenery.season(1) == "winter" and scenery.season(4) == "spring" and scenery.season(7) == "summer"
			and scenery.season(10) == "autumn", "the seasons")
	for prop in scenery.SEASONAL:
		for season in ["spring", "autumn", "winter"]:
			check(ResourceLoader.exists("res://art/scenery/%s_%s.png" % [prop, season]), "%s in %s" % [prop, season])
	for prop in scenery.PROPS:
		check(ResourceLoader.exists("res://art/scenery/%s_snow.png" % prop), "snow on %s" % prop)



func test_holidays() -> void:
	var scenery: GDScript = load("res://scripts/scenery.gd")
	var on := func(month, day): return scenery.holiday({year = 2026, month = month, day = day})
	check(on.call(12, 24) == "winter" and on.call(12, 15) == "winter" and on.call(1, 1) == "winter", "winter holidays")
	check(on.call(12, 14) == "" and on.call(1, 2) == "", "not before or after")
	check(on.call(10, 31) == "halloween" and on.call(10, 1) == "", "Halloween")
	check(on.call(7, 4) == "fourth" and on.call(7, 6) == "", "the Fourth")
	check(on.call(2, 14) == "valentine" and on.call(2, 10) == "valentine" and on.call(2, 15) == "", "Valentine's")
	check(on.call(3, 17) == "stpatricks" and on.call(3, 13) == "", "St. Patrick's")
	check(scenery.thanksgiving_day(2026) == 26 and scenery.thanksgiving_day(2025) == 27
			and scenery.thanksgiving_day(2024) == 28, "Thanksgiving is the fourth Thursday")
	check(on.call(11, 26) == "thanksgiving" and on.call(11, 23) == "thanksgiving" and on.call(11, 29) == "thanksgiving"
			and on.call(11, 22) == "" and on.call(11, 30) == "", "Thanksgiving week")
	var greet_day := func(month, day): return scenery.holiday_greeting({year = 2026, month = month, day = day})
	check(greet_day.call(11, 26) == "Happy Thanksgiving!" and greet_day.call(2, 14) == "Happy Valentine's Day!"
			and greet_day.call(3, 17) == "Happy St. Patrick's Day!", "the new holidays' days")
	# Your buddy's birthday: from a year after the first day you typed.
	scenery.birthday = "2025-06-12"
	check(on.call(6, 12) == "birthday" and scenery.holiday({year = 2025, month = 6, day = 12}) == "", "a birthday, a year on")
	check(scenery.birthday_years({year = 2027, month = 6, day = 12}) == 2
			and scenery.birthday_years({year = 2027, month = 6, day = 11}) == 1, "years on the road")
	check(greet_day.call(6, 12).begins_with("It's my birthday! A whole year"), "the birthday greeting")
	check(scenery.holiday_banner({year = 2026, month = 6, day = 12}).size() == 2, "a birthday banner")
	scenery.birthday = ""
	check(on.call(6, 12) == "", "no birthday till you've typed")
	for holiday in scenery.HOLIDAY_PROPS:
		var prop: String = scenery.HOLIDAY_PROPS[holiday]
		check(ResourceLoader.exists("res://art/scenery/%s.png" % prop), "%s art" % prop)
		check(ResourceLoader.exists("res://art/scenery/%s_snow.png" % prop), "snow on %s" % prop)
	var greet := func(month, day): return scenery.holiday_greeting({year = 2026, month = month, day = day})
	check(greet.call(12, 25) == "Merry Christmas!" and greet.call(12, 20) == "Happy holidays!", "winter greetings")
	check(greet.call(10, 31).begins_with("Happy Halloween") and greet.call(7, 4) == "Happy Fourth of July!", "the days")
	check(greet.call(3, 3) == "" and scenery.holiday_banner({year = 2026, month = 3, day = 3}).is_empty(), "no holiday")
	for holiday in scenery.HOLIDAY_PROPS:
		check(scenery.HOLIDAY_CHATTER.has(holiday), "chatter for %s" % holiday)
		if holiday == "birthday":
			continue
		var on_day: Array = {winter = [12, 20], halloween = [10, 20], fourth = [7, 4], valentine = [2, 12],
				stpatricks = [3, 16], thanksgiving = [11, 26]}[holiday]
		check(scenery.holiday_banner({year = 2026, month = on_day[0], day = on_day[1]}).size() == 2, "banner for %s" % holiday)
	# New Year's Eve: the countdown, and the first hour of the new year.
	var eve := {year = 2026, month = 12, day = 31}
	check(scenery.minutes_to_new_year(eve, 23.0) == 60 and scenery.minutes_to_new_year(eve, 23.5) == 30,
			"minutes to midnight")
	check(scenery.minutes_to_new_year(eve, 23.0 + 59.0 / 60.0) == 1, "a minute to go")
	check(scenery.minutes_to_new_year({year = 2026, month = 12, day = 30}, 23.5) == -1, "only on the 31st")
	check(scenery.countdown_line(60) != "" and scenery.countdown_line(1) != "" and scenery.countdown_line(7) == "",
			"what's said, and when")
	for minutes in scenery.COUNTDOWN:
		check(scenery.minutes_to_new_year(eve, 24.0 - minutes / 60.0) == minutes, "%d minutes is reached" % minutes)
	check(scenery.new_year_hour({year = 2027, month = 1, day = 1}, 0.2), "just after midnight")
	check(not scenery.new_year_hour({year = 2027, month = 1, day = 1}, 1.5) and not scenery.new_year_hour(eve, 0.2),
			"only the first hour of New Year's Day")
	var state := fresh()
	state.new_year_cheered = 2027
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.new_year_cheered == 2027, "the New Year cheer is saved")
	state.free()
	loaded.free()
	var bridges := 0
	for span in 400:
		if scenery.is_bridge(span * scenery.BRIDGE_SPAN + 1.0):
			bridges += 1
	check(bridges > 240 and bridges < 360, "most of the Keys road is bridges: %d of 400" % bridges)
	for prop in scenery.KEYS_WATER:
		check(prop == "sign" or ResourceLoader.exists("res://art/scenery/%s.png" % prop), "%s art" % prop)
	check(not scenery.name_is_ground("sign66") and not scenery.name_is_ground("barn") and scenery.name_is_ground("tree"),
			"holiday props replace trees, not signs or buildings")
	# The seasons: fairs and ice-cream stands in farm country in the summer,
	# kept apart, and blossom where the trees change.
	check(scenery.fair_country("plains") and scenery.fair_country("newengland"), "fairs in farm country")
	check(not scenery.fair_country("desert") and not scenery.fair_country("keys"), "no fairs in the desert or Keys")
	check(scenery.blossoms("plains") and not scenery.blossoms("desert") and not scenery.blossoms("everglades"),
			"blossom where the trees change")
	for prop in ["fair", "ice_cream"]:
		check(ResourceLoader.exists("res://art/scenery/%s.png" % prop), "%s art" % prop)
		check(not scenery.name_is_ground(prop), "%s isn't swapped for another" % prop)
	var season_of := func(month): return scenery.outdoor_season({year = 2026, month = month, day = 10})
	check(season_of.call(4) == "spring" and season_of.call(7) == "summer" and season_of.call(10) == "autumn",
			"seasons out of doors")
	check(season_of.call(1) == "snow" and season_of.call(3) == "winter", "snow from December to February")
	for season in ["spring", "summer", "autumn", "winter", "snow"]:
		check(not scenery.SEASON_CHATTER.get(season, []).is_empty(), "chatter for %s" % season)
	var road = scenery.new()
	var count := func(month: int, holiday: String, region: String) -> Dictionary:
		road._month = month
		road._holiday = holiday
		var found := {}
		var last_fair := -100
		for slot in 3000:
			var prop: String = road._prop_at(slot, region)
			found[prop] = found.get(prop, 0) + 1
			if prop == "fair":
				check(slot - last_fair > 2, "fairs are kept apart (slot %d)" % slot)
				last_fair = slot
		return found
	var july: Dictionary = count.call(7, "", "plains")
	check(july.get("fair", 0) > 10 and july.get("ice_cream", 0) > 30, "fairs and ice cream in July: %s" % [july])
	var january: Dictionary = count.call(1, "", "plains")
	check(not january.has("fair") and not january.has("ice_cream"), "none in January")
	check(not count.call(7, "", "desert").has("fair"), "none in the desert")
	check(not count.call(7, "fourth", "plains").has("ice_cream"), "the Fourth's flags instead")


func test_garage_filter() -> void:
	var garage_script: GDScript = load("res://scripts/garage.gd")
	check(garage_script.STATS_PAGES[garage_script.STATS_YEAR_PAGE] == "Year", "the year in review opens the Year page")
	var garage: GDScript = load("res://scripts/garage.gd")
	var options: Array = garage.filter_options()
	var gulf := 4 + Route.TRIPS.find(Route.find_trip("gulf"))
	check(options[gulf] == Route.find_trip("gulf").name, "a Show choice per trip")
	var airboat := Catalog.find_any("airboat")
	var feet := Catalog.find_any("feet")
	check(garage.filter_match(airboat, "", 0), "everything shows with no filter")
	check(garage.filter_match(airboat, "airb", 0) and not garage.filter_match(feet, "airb", 0), "search by name")
	check(garage.filter_match(airboat, "gulf", 0), "search by trip name")
	check(garage.filter_match(feet, "walks", 0), "search by description")
	check(garage.filter_match(airboat, "", gulf) and not garage.filter_match(feet, "", gulf), "one trip's items")
	check(garage.filter_match(feet, "", 3) and not garage.filter_match(airboat, "", 3), "items to start with")
	var neon := Catalog.find_any("paint_neonmotel")
	var shops := options.size() - 1
	check(options[shops] == "Gift shops", "a Show choice for the gift shops")
	check(garage.filter_match(neon, "", shops) and not garage.filter_match(airboat, "", shops), "the gift shops' paints")
	check(not garage.filter_match(neon, "", 3) and garage.filter_match(neon, "route 66", 0), "sold on a trip, not given")


func test_travel_map() -> void:
	var garage: GDScript = load("res://scripts/garage.gd")
	var travel = garage.TravelMap
	var route66 := Route.find_trip("route66")
	var start := Vector2(route66.stops[0].lon, route66.stops[0].lat)
	var whole: PackedVector2Array = travel.driven_line(route66, Route.trip_feet(route66))
	check(whole[0] == start and whole[-1] == Vector2(route66.stops[-1].lon, route66.stops[-1].lat), "the whole road")
	check(travel.driven_line(route66, 0).size() == 1, "nothing driven yet: just the start")
	var sl := Route.feet_at(Route.find("st_louis"))
	var st_louis: PackedVector2Array = travel.driven_line(route66, sl)
	check(st_louis[-1].distance_to(Vector2(-90.2, 38.63)) < 0.1, "St. Louis's mile ends at St. Louis: %s" % st_louis[-1])
	var halfway: PackedVector2Array = travel.driven_line(route66, sl + 10 * MILE)
	check(halfway.size() > st_louis.size() and halfway[-1].x < st_louis[-1].x, "a bit past St. Louis, heading west")
	# A stretch from part-way along (a drive of your own, or one driven backwards).
	check(Route.road_between(route66, 0, Route.trip_feet(route66)) == whole, "the stretch from end to end is the whole road")
	var stretch := Route.road_between(route66, sl, sl + 10 * MILE)
	check(stretch[0].is_equal_approx(st_louis[-1]) and stretch[-1].is_equal_approx(halfway[-1]),
			"the stretch from St. Louis runs from there to 10 miles on")
	check(stretch.size() <= halfway.size() - st_louis.size() + 2, "and leaves out the road before it")
	var middle := Route.road_between(route66, sl + 2 * MILE, sl + 4 * MILE)
	check(middle.size() >= 2 and middle[0].distance_to(middle[-1]) > 0.0, "a stretch inside one leg: %s" % middle)


func test_road_signs() -> void:
	var map := load("res://scripts/trip_map.gd")
	# The sticker book in the Postcards tab: every road once, with its trips.
	var book: Array = Route.all_roads()
	var names := book.map(func(entry): return entry.road)
	var unique := {}
	for name in names:
		unique[name] = true
	check(unique.size() == names.size() and book.size() == Catalog.goal_of(Catalog.ACHIEVEMENTS.filter(func(ach): return ach.id == "roads_all")[0]),
			"every road once in the sticker book (%d)" % book.size())
	check(names[0] == Route.road_marks(Route.TRIPS[0])[0][1] and book.all(func(entry): return not entry.trips.is_empty()),
			"in the order you meet them, each with its trips")
	var state := fresh()
	check(state.roads_driven_set().is_empty(), "no road signs at the start")
	state.add_feet(Route.feet_at(Route.TRIPS[0].stops[2]))
	check(state.roads_driven_set().has(names[0]) and state.roads_driven_set().size() == state.roads_driven(), "the first road's sign once you're on it")
	state.free()
	for case in [["I-15", "15", "interstate"], ["US 89", "89", "us"], ["UT 12", "12", "state"], ["CA 1", "1", "state"],
			["Historic 66", "66", "name"], ["Blue Ridge Parkway", "BRP", "name"], ["Great River Road", "GRR", "name"],
			["MA 1A", "1A", "state"], ["Park Loop Road", "PLR", "name"]]:
		check(map.road_sign_text(case[0]) == case[1] and map.road_sign_kind(case[0]) == case[2],
				"%s: %s on a %s sign, got %s %s" % [case[0], case[1], case[2], map.road_sign_text(case[0]), map.road_sign_kind(case[0])])
	# Every leg knows its roads, each a little way along it.
	for trip in Route.TRIPS:
		for stop in trip.stops.slice(1):
			var roads: Array = stop.get("roads", [])
			check(not roads.is_empty(), "roads into %s" % stop.id)
			for road in roads:
				check(road[0] is String and road[1] >= 0.0 and road[1] <= 1.0, "a road along the leg into %s" % stop.id)
	var towns := MapShapes.route_towns()
	check(towns.size() > 1000, "towns along the roads: %d" % towns.size())
	check(towns.any(func(town): return town[0] == "Tropic"), "Tropic, on the way to Bryce")


func test_camp() -> void:
	check(Camp.wanted(true, 0.8, false, true), "asleep on the ground after dark, the buddy camps")
	check(not Camp.wanted(true, 0.2, false, true), "but not in the daytime")
	check(not Camp.wanted(true, 0.8, true, true) and not Camp.wanted(true, 0.8, false, false),
			"nor afloat, nor up off the ground")
	check(not Camp.wanted(false, 0.8, false, true), "nor while awake")
	# Facing right: the tent behind the ride (past the companion), the buddy and the fire in front.
	var right := Camp.layout(40.0, 72.0, 48.0, 1.0, 14.0, 112.0)
	check(right.tent.end.x <= 40.0 - 14.0 and right.pilot.position.x >= 72.0 and right.fire.x > right.pilot.get_center().x,
			"facing right, the tent's behind and the fire's ahead")
	var left := Camp.layout(72.0, 40.0, 48.0, -1.0, 14.0, 112.0)
	check(left.tent.position.x >= 72.0 + 14.0 and left.pilot.end.x <= 40.0 and left.fire.x < left.pilot.get_center().x,
			"and the other way round facing left")
	for camp in [right, left]:
		check(camp.tent.position.x >= 0.0 and camp.tent.end.x <= 112.0 and camp.fire.x > 0.0 and camp.fire.x < 112.0,
				"the camp fits in the buddy's window")
		check(is_equal_approx(camp.tent.end.y, 48.0) and is_equal_approx(camp.pilot.end.y, 48.0), "standing on the ground")
	var flames := Camp.flames(Vector2(50, 48), 1.3)
	check(flames.size() == Camp.FLAME.size() and flames.all(func(f): return f[0].size() == 5), "the fire has its flames")


func test_passport() -> void:
	var book := Route.passport_pages()
	check(book.size() == 2 and book[0].size() == Passport.COLUMNS * Passport.ROWS, "the passport has two pages of stamps")
	var seen := {}
	for code in book[0]:
		seen[code] = true
	check(Route.passport_full_pages(seen) == 1 and Route.passport_full_pages({}) == 0, "a page counts once every stamp on it is in")
	for code in book[1]:
		seen[code] = true
	check(Route.passport_full_pages(seen) == 2 and Catalog.goal_of(Catalog.ACHIEVEMENTS.filter(func(a): return a.id == "passport_book")[0]) == 2,
			"and the whole book once every page is")
	var order := Passport.book_order()
	check(order.size() == Route.all_states().size(), "a page spot for every state: %d" % order.size())
	check(order[0] == "AL" and order.slice(order.size() - 5) == ["AB", "BC", "YT", "BW", "BY"],
			"states A to Z, then Canada, then Germany: %s" % [order])
	check(Passport.COLUMNS * Passport.ROWS * 2 >= order.size(), "they all fit on two pages")
	var days := Passport.first_days({"2026-12-02": {stops = ["tulsa"]}, "2026-12-01": {stops = ["chicago", "joplin"]}})
	check(days == {IL = "2026-12-01", MO = "2026-12-01", OK = "2026-12-02"}, "the first day in each state: %s" % [days])
	check(Passport._stamp_date("2026-12-07") == "7 DEC 2026" and Passport._stamp_date("") == "ADMITTED", "stamp dates")


func test_states() -> void:
	var state := fresh()
	for id in ["states_5", "states_10", "states_20", "states_all"]:
		state.achievements.erase(id)
	check(state.states_seen().keys() == ["IL"], "starting out: just Illinois, got %s" % [state.states_seen().keys()])
	check(Catalog.goal_of(Catalog.ACHIEVEMENTS.filter(func(a): return a.id == "states_all")[0]) == Route.all_states().size(),
			"every state: %d" % Route.all_states().size())
	state.add_feet(Route.feet_at(Route.find("tulsa")))
	check(state.states_seen().size() == 3, "Illinois, Missouri, Oklahoma: %s" % [state.states_seen().keys()])
	state.add_feet(Route.trip_feet(state.trip()) - state.trip_at)
	check(state.states_seen().size() == 7 and state.achievements.has("states_5"), "Route 66 done: %d states" % state.states_seen().size())
	check(not state.owns("decal_stickers") or state.states_seen().size() >= 10, "stickers only at 10 states")
	state.free()
	# Canyon country adds Nevada and Utah, and its stops climb into the parks.
	var southwest := Route.find_trip("southwest")
	check(southwest.id == "southwest" and southwest.stops[-1].id == "hoover_dam" and Route.find("sw_kingman").roads[0][0] == "Historic 66",
			"canyon country loops back on old 66 to Hoover Dam")
	check("NV" in Route.all_states() and "UT" in Route.all_states(), "Nevada and Utah on the map")
	var parks := ["zion", "bryce", "capitol_reef", "arches", "monument_valley", "grand_canyon"]
	check(southwest.stops.filter(func(stop): return stop.id in parks).size() == parks.size(), "every park is a stop")
	check(Route.find("moab").rewards.has("offroad") and Catalog.find_any("offroad").feet > 0, "the off-roader at Moab")
	# The New England coast adds four states and ends on top of Cadillac Mountain.
	var newengland := Route.find_trip("newengland")
	check(newengland.stops[0].id == "philadelphia" and newengland.stops[1].id == "ne_nyc" and newengland.stops[-1].id == "acadia", "New England runs Philadelphia by New York to Acadia")
	check(["CT", "RI", "NH", "ME"].all(func(code): return code in Route.all_states()), "New England's states on the map")
	check(Route.find("portland_me").rewards.has("lobsterboat") and Catalog.find_any("lobsterboat").feet > 0, "the lobster boat at Portland")
	check(Route.find("acadia").roads[-1][0] == "Cadillac Summit Road", "up the summit road to Acadia's end")


func test_year_review() -> void:
	_cleanup()
	var state := fresh()
	var year := int(state.today().left(4))
	var month := int(state.today().substr(5, 2))
	state.add_keys(400)
	state.add_feet(Route.trip_feet(state.trip()) + 30 * MILE)
	var review: Dictionary = state.year_review(year)
	check(review.keys == 400, "keys this year: %d" % review.keys)
	check(review.month_keys[month - 1] == 400 and review.busiest_month == month - 1, "this month's bar")
	check(review.feet == state.feet, "feet this year: %d of %d" % [review.feet, state.feet])
	check(review.trips == 1, "one trip finished: %d" % review.trips)
	check(review.stops == Route.TRIPS[0].stops.size() - 1 + Route.stops_between(Route.TRIPS[1], 0, 30 * MILE).size(),
			"every stop passed: %d" % review.stops)
	check(review.best_keys == 400 and review.best_day == state.today(), "best day")
	check(review.postcards >= 1, "postcards this year")
	check(review.favourite == state.loadout.vehicle and review.favourite_feet == state.feet, "favourite ride: %s" % review.favourite)
	check(review.streak == 0, "no streak from 400 keys")
	check(review.souvenirs == state.souvenirs_found().size() and review.souvenirs > 0, "souvenirs this year: %d" % review.souvenirs)
	check(review.new_trips == ["route66"], "Route 66 driven for the first time: %s" % [review.new_trips])
	state.add_keys(state.STREAK_MIN_KEYS)
	check(state.year_review(year).streak == 1, "a one-day streak")
	review = state.year_review(year)
	check(state.year_review(year - 1).keys == 0, "nothing last year")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.year_review(year) == review, "the year survives saving")
	state.free()
	loaded.free()


func test_stop_card() -> void:
	var card: Window = load("res://scripts/stop_card.gd").new()
	card.fill(Route.find("portland_me"), [Catalog.find_any("lobsterboat"), Catalog.find_any("paint_lobster")])
	var text: String = card.summary()
	check(text.contains("Portland, ME") and text.contains("Lobster Boat"), "the card names the stop and its unlocks")
	check(text.contains("Next stop: Freeport, ME, 16 miles") and text.contains("US 1"), "the card shows the road on to the next stop")
	var trip_end: Dictionary = Route.find("kipahulu")
	card.fill(trip_end, [], Route.after("hana"))
	check(card.summary().contains("End of Road to Hana!") and card.summary().contains("Next: Icefields Parkway"),
			"at the end of a trip the card names the next trip")
	card.fill(Route.find("jasper"), [], Route.after("icefields"))
	check(card.summary().contains("End of Icefields Parkway!") and card.summary().contains("Next: Death Valley to Yosemite"),
			"the Icefields Parkway leads on to the Sierra")
	card.fill(Route.find("yosemite_valley"), [], Route.after("sierra"))
	check(card.summary().contains("End of Death Valley to Yosemite!") and card.summary().contains("Next: Romantic Road"),
			"the Sierra leads on to the Romantic Road")
	card.fill(Route.find("fussen"), [], Route.after("romantic"))
	check(card.summary().contains("End of Romantic Road!") and card.summary().contains("Next: Route 66"),
			"and after the last trip, Route 66 again")
	card.fill(trip_end, [], Route.after("hana"), {miles = 645, days = 12, postcards = [5, 5], souvenirs = [4, 6]})
	check(card.summary().contains("645 miles in 12 days · 5 of 5 postcards · 4 of 6 souvenirs") and card.summary().contains("Choose another trip"),
			"the end-of-trip card sums up the trip: %s" % card.summary())
	card.fill(Route.find("philadelphia"), [])
	card.add_souvenir(Souvenirs.find("liberty_bell"))
	check(card.summary().contains("Philadelphia") and card.summary().contains("Souvenir: Liberty Bell"),
			"a souvenir picked up at a stop joins its card: %s" % card.summary())
	var ferry: GDScript = load("res://scripts/vehicles/ferry.gd")  # loaded late: it needs the autoloads
	check(ferry.should_horn(true, 4.0, 200.0), "the ferry sounds its horn leaving the dock")
	check(not ferry.should_horn(true, 1.0, 200.0) and not ferry.should_horn(true, 4.0, 30.0) and not ferry.should_horn(false, 9.0, 200.0),
			"but not after a short pause, nor twice in a row")
	card.fill_souvenir(Souvenirs.find("marmot"))
	check(card.summary() == "Souvenir: " + Souvenirs.find("marmot").name, "a souvenir on the road gets a card of its own")
	card.free()


func test_change_trip() -> void:
	_cleanup()
	var state := fresh()
	check(not state.can_change_trip(), "the first trip can't be swapped (nothing finished yet)")
	state.trip_id = "newengland"
	state._collect_postcard(state.trip().stops[0])
	state.add_feet(Route.trip_feet(state.trip()))
	check(state.trip_id == "colorado" and state.trip_began == state.today(), "finishing a trip starts the next today")
	var recap: Dictionary = state.trip_recap(Route.find_trip("newengland"))
	check(recap.miles == Route.find_trip("newengland").stops[-1].miles and recap.postcards[0] == recap.postcards[1]
			and recap.souvenirs[0] == recap.souvenirs[1] and recap.souvenirs[1] > 0, "the recap counts the trip's postcards and souvenirs: %s" % recap)
	check(state.can_change_trip(), "the trip just begun can be swapped")
	check(state.postcards.has("co_denver"), "setting off gives the start's postcard")
	state.change_trip("gulf")
	check(state.trip_id == "gulf" and state.trip_at == 0 and state.postcards.has(Route.find_trip("gulf").stops[0].id),
			"swapped to the Gulf Coast, at its start")
	check(not state.postcards.has("co_denver"), "and the postcard from the trip not taken goes back")
	state.add_feet(state.CHANGE_TRIP_MILES * Route.FEET_PER_MILE)
	check(not state.can_change_trip(), "a way down the road, the trip is set")
	state.change_trip("route66")
	check(state.trip_id == "gulf", "so it can't be swapped any more")
	state.free()


func test_key_calendar() -> void:
	var calendar = load("res://scripts/garage.gd").KeyCalendar  # loaded late: it needs the autoloads
	var state: Node = root.get_node("GameState")
	var saved_history: Dictionary = state.history.duplicate()
	var saved_goals: Dictionary = state.goal_days.duplicate()
	var saved_goal: int = state.settings.daily_goal
	# Thursday 17 December 2026: its week is the last column, Monday on top.
	check(calendar.day_at(calendar.WEEKS - 1, 3, "2026-12-17") == "2026-12-17", "today is in the last week, on its weekday")
	check(calendar.day_at(calendar.WEEKS - 1, 0, "2026-12-17") == "2026-12-14", "each week starts on a Monday")
	check(calendar.day_at(0, 0, "2026-12-17") == "2025-12-15", "and the calendar goes back a year")
	check(calendar.day_at(calendar.WEEKS - 1, 6, "2026-12-20") == "2026-12-20", "a Sunday is the bottom of its week")
	state.history = {"2026-12-01": 100, "2026-12-02": 900, "2026-12-03": 1500, "2026-12-04": 2500}
	state.goal_days = {"2026-12-04": true}
	state.settings.daily_goal = 2000
	check([calendar.level("2026-11-30"), calendar.level("2026-12-01"), calendar.level("2026-12-02"),
			calendar.level("2026-12-03"), calendar.level("2026-12-04")] == [0, 1, 2, 3, 4], "greener the more you type, full on the goal")
	var text: String = calendar.summary("2026-12-17")
	check(text.contains("4 days typed") and text.contains("1 day on goal") and text.contains("longest streak 3 days"),
			"the calendar sums up the year: %s" % text)
	state.history = saved_history
	state.goal_days = saved_goals
	state.settings.daily_goal = saved_goal


func test_journal() -> void:
	var journal: GDScript = load("res://scripts/journal.gd")  # loaded late: it needs the autoloads
	var state := fresh()
	state.trip_id = "southwest"
	state.loadout.vehicle = "offroad"
	state.add_feet(Route.feet_at(Route.find("bluff")) - 10)
	var day: String = state.today()
	var entry: Dictionary = state.trip_log[day]
	check(entry.stops.has("moab") and entry.unlocked.has("offroad") and entry.vehicles.has("offroad"),
			"the day's log keeps stops, unlocks and rides")
	state.note_weather("storm")
	state.note_weather("storm")
	check(entry.weather == ["storm"], "each kind of weather is noted once")
	var text: String = journal.day_text(entry, 1234)
	check(text.contains("by the Off-Roader, from Las Vegas, NV to Monticello, UT"), "the journal says how far and on what (%s)" % text)
	check(text.contains("Stopped in St. George, UT. Red cliffs rising over the town.") and text.contains("more stops"),
			"the journal writes up the first stops and counts the rest")
	check(text.contains("Unlocked the Slickrock paint") and text.contains("thunderstorm") and text.contains("1,234 keys"),
			"the journal lists unlocks, weather and keys")
	check(journal.title("2026-12-14") == "Monday, December 14, 2026", "the journal's dates")
	state.save_game()
	var again := fresh()
	again.load_game()
	check(again.trip_log[day].get("to_stop", "") == entry.to_stop and again.trip_log[day].unlocked == entry.unlocked,
			"the journal's facts survive a save and load")
	check(journal.as_text(again.trip_log, again.history).contains(journal.title(day)), "the journal as text")
	state.free()
	again.free()


func test_roads_and_towns() -> void:
	var state := fresh()
	check(state.roads_driven() == 0 and state.towns_passed() <= 3, "no roads yet, and only the towns where you start")
	state.trip_id = "southwest"
	state.add_feet(Route.feet_at(Route.find("bryce")))
	# Las Vegas to Bryce Canyon: I-15, UT 9, US 89 and UT 12.
	check(state.roads_driven() == 4, "four roads to Bryce Canyon (%d)" % state.roads_driven())
	var towns: int = state.towns_passed()
	check(towns > 5, "towns passed on the way to Bryce (%d)" % towns)
	state.add_feet(Route.feet_at(Route.find("escalante")) - state.trip_at)
	check(state.roads_driven() == 4 and state.towns_passed() >= towns, "no new road on UT 12, and towns keep adding up")
	state.trips_done = {route66 = 1}
	state.add_feet(1)
	check(state.roads_driven() > 4 and state.towns_passed() > towns + 100, "a finished trip's roads and towns count in full")
	var total := Catalog.goal_of(Catalog.ACHIEVEMENTS.filter(func(ach): return ach.id == "roads_all")[0])
	check(total > 40, "every numbered road on the map (%d)" % total)
	state.free()

	# The marks read at start-up agree with the towns' own passes.
	var towns_data := MapShapes.route_towns()
	var marks := Route.town_marks()
	var agree := marks.size() == Route.TRIPS.size()
	var count := 0
	for id in marks:
		for mark in marks[id]:
			count += 1
			var passes: Array = towns_data[mark[1]][5].filter(func(each): return each[0] == id)
			agree = agree and passes.size() == 1 and mark[0] == int(float(passes[0][1]) * Route.FEET_PER_MILE)
	var expected := 0
	for town in towns_data:
		expected += town[5].size()
	check(agree and count == expected, "route_town_marks.json matches route_towns.json (%d passes)" % count)

	# The big map's label boxes, filed by grid square.
	var boxes = load("res://scripts/trip_map.gd").Boxes.new()
	boxes.append(Rect2(10, 10, 20, 10))
	boxes.append(Rect2(100, 100, 80, 80))  # across several squares
	check(boxes.hits(Rect2(25, 15, 10, 10)) and not boxes.hits(Rect2(40, 40, 10, 10)), "boxes: overlaps found, others not")
	check(not boxes.hits(Rect2(30, 10, 5, 5)), "boxes: only touching isn't covering")
	check(is_equal_approx(boxes.cover(Rect2(90, 90, 200, 200)), 6400.0), "boxes: a box in several squares counts once")
	boxes.erase(Rect2(10, 10, 20, 10))
	check(not boxes.hits(Rect2(25, 15, 10, 10)), "boxes: an erased box is gone")
	boxes.clear()
	check(boxes.size() == 0 and not boxes.hits(Rect2(120, 120, 5, 5)), "boxes: cleared")


func test_town_signs() -> void:
	check(MapShapes.state_at(41.88, -87.63) == "ILLINOIS" and MapShapes.state_at(44.39, -68.2) == "MAINE",
			"states from a place: Chicago, Bar Harbor")
	check(MapShapes.state_at(30.0, -40.0) == "", "no state in the middle of the Atlantic")
	check(Route.state_code("MAINE") == "ME" and Route.state_code("ATLANTIS") == "", "a state's two letters")
	var unknown := 0
	var started := Time.get_ticks_msec()
	for i in MapShapes.route_towns().size():
		if Route.town_info(i).state == "":
			unknown += 1
	check(unknown * 100 < MapShapes.route_towns().size(), "nearly every town along the road has its state (%d don't)" % unknown)
	print("  states for every town: %d ms" % (Time.get_ticks_msec() - started))
	var buddy := load("res://scripts/buddy.gd")
	check(buddy.town_sign_text({name = "Wiscasset", state = "ME", population = 3732}) == "WISCASSET, ME", "a town's sign")
	check(buddy.town_sign_text({name = "Somewhere", state = "", population = 0}) == "SOMEWHERE", "a town's sign with no state")

	var state := fresh()
	var passed := []
	state.town_reached.connect(func(town): passed.append(town))
	var marks: Array = Route.town_marks()[state.trip_id]
	# Past the towns where you start, up to just beyond one along the road.
	var target: Array = []
	for i in range(1, marks.size() - 1):
		if marks[i][0] > 5 * Route.FEET_PER_MILE and marks[i][0] - marks[i - 1][0] > 2100 and marks[i + 1][0] - marks[i][0] > 2100:
			target = marks[i]
			break
	state.add_feet(target[0] - 2000)
	passed.clear()
	state.add_feet(2001)
	check(passed.size() == 1 and passed[0].name == MapShapes.route_towns()[target[1]][0],
			"passing %s tells of it: %s" % [MapShapes.route_towns()[target[1]][0], passed])
	passed.clear()
	state.add_feet(1)
	check(passed.is_empty() or passed[0].name != MapShapes.route_towns()[target[1]][0], "and only once")
	var stop_names := Route.TRIPS[0].stops.map(func(stop): return stop.name)
	var town_names := []
	state.town_reached.connect(func(town): town_names.append(town.name))
	state.add_feet(Route.feet_at(Route.TRIPS[0].stops[3]) - state.trip_at)
	check(town_names.all(func(name): return not stop_names.has(name)), "towns named like a stop are left to the stop")
	state.free()


func test_award_order() -> void:
	var garage := load("res://scripts/garage.gd")
	var rows := [{done = true, share = 1.0}, {done = false, share = 0.2}, {done = false, share = 0.9},
			{done = true, share = 1.0}, {done = false, share = 0.2}]
	check(garage.award_order(rows) == [2, 1, 4, 0, 3], "awards: nearest to done first, ties in order, earned last (%s)" % [garage.award_order(rows)])


func test_souvenirs() -> void:
	var started := Time.get_ticks_msec()
	var ids := {}
	for souvenir in Souvenirs.LIST:
		check(not ids.has(souvenir.id), "souvenir %s is listed once" % souvenir.id)
		ids[souvenir.id] = true
		check(Souvenirs.texture(souvenir.id) != null, "souvenir %s has its art" % souvenir.id)
		check(souvenir.name != "" and souvenir.place != "" and souvenir.desc != "", "souvenir %s is described" % souvenir.id)
	check(Souvenirs.reachable().size() == Souvenirs.LIST.size(), "every souvenir is on some trip's road (%d of %d)" % [
			Souvenirs.reachable().size(), Souvenirs.LIST.size()])
	for trip in Route.TRIPS:
		var marks := Souvenirs.marks(trip)
		for i in marks.size():
			check(marks[i][0] >= 0 and marks[i][0] <= Route.trip_feet(trip), "%s's souvenirs are on the trip" % trip.id)
			check(i == 0 or marks[i - 1][0] <= marks[i][0], "%s's souvenirs are in order" % trip.id)
	print("  souvenir marks for every trip: %d ms" % (Time.get_ticks_msec() - started))
	var salem: Array = Souvenirs.marks(Route.find_trip("newengland")).filter(func(mark): return mark[1] == "witch_hat")
	check(salem.size() == 1 and absf(salem[0][0] / float(Route.FEET_PER_MILE) - Route.find("salem").miles) < 3.0,
			"the witch hat is picked up at Salem")

	var state := fresh()
	var found := []
	state.souvenir_found.connect(func(souvenir): found.append(souvenir.id))
	var first: Array = Souvenirs.marks(state.trip())[0]
	state.add_feet(first[0] - 10)
	check(not state.souvenirs_found().has(first[1]), "not picked up before you get there")
	state.add_feet(20)
	check(found == [first[1]] and state.souvenirs_found().has(first[1]), "picked up driving past: %s" % [found])
	check(state.stat_value("souvenirs") == 1, "souvenirs are counted for the awards")
	check(load("res://scripts/journal.gd").day_text(state.trip_log[state.today()], 0).contains(Souvenirs.find(first[1]).place),
			"the journal tells of the souvenir")
	check(state.souvenir_day(first[1]) == state.today() and state.souvenir_day("crab") == "", "the souvenir card knows the day")
	state.free()
	check(Catalog.goal_of(Catalog.ACHIEVEMENTS.filter(func(a): return a.id == "souvenirs_all")[0]) == Souvenirs.LIST.size(),
			"the last souvenir award is for all of them")


func test_terrain() -> void:
	# The terrain map goes dark at night, by the same clock as the road.
	var trip_map = load("res://scripts/trip_map.gd")
	OS.set_environment("DESKTOP_BUDDY_HOUR", "23")
	check(trip_map.night_level() > 0.9, "the terrain is dark at 11 pm")
	OS.set_environment("DESKTOP_BUDDY_HOUR", "13")
	check(trip_map.night_level() == 0.0, "and light at 1 pm")
	OS.unset_environment("DESKTOP_BUDDY_HOUR")
	# Each picture is imported compressed for the graphics card, with mipmaps,
	# so it stays smooth zoomed out (a new trip's picture needs this set).
	for name in ["us"] + Route.TRIPS.map(func(trip): return trip.id):
		var settings := FileAccess.get_file_as_string("res://art/terrain/%s.jpg.import" % name)
		check(settings.contains("compress/mode=2") and settings.contains("mipmaps/generate=true"),
				"the %s terrain picture is compressed, with mipmaps" % name)
		check(ResourceLoader.exists("res://art/terrain/%s_snow.png" % name), "the %s terrain has its winter snow" % name)
	var map_script: GDScript = load("res://scripts/trip_map.gd")
	for weather in ["clear", "rain", "storm", "snow", "heat"]:
		check(map_script.CLOUDS.has(weather), "the terrain map has clouds for %s weather" % weather)
	var places = JSON.parse_string(FileAccess.get_file_as_string("res://data/terrain.json"))
	check(places is Dictionary and places.has("us"), "the terrain pictures are listed")
	for trip in Route.TRIPS:
		check(places.has(trip.id), "trip %s has its terrain picture" % trip.id)
		if not places.has(trip.id):
			continue
		var box: Array = places[trip.id]
		var bounds: Array = trip.bounds
		check(box[0] <= bounds[0] and box[1] >= bounds[1] and box[2] >= bounds[2] and box[3] <= bounds[3],
				"trip %s's terrain covers its map" % trip.id)
		var texture: Texture2D = load("res://art/terrain/%s.jpg" % trip.id)
		check(texture != null and texture.get_width() >= 2048, "trip %s's terrain picture loads" % trip.id)


## Every unlockable has its own id, and no two in a slot share a name.
func test_catalog_unique() -> void:
	var catalog = load("res://scripts/catalog.gd")
	var ids := {}
	for slot in catalog.SLOTS:
		var names := {}
		for item in catalog.SLOTS[slot]:
			check(not ids.has(item.id), "catalog id %s is used once" % item.id)
			check(not names.has(item.name), "%s name %s is used once" % [slot, item.name])
			ids[item.id] = true
			names[item.name] = true
	# The lookups kept by id agree with a search through the lists.
	for slot in catalog.SLOTS:
		for item in catalog.SLOTS[slot]:
			check(catalog.find_any(item.id) == item, "find_any finds %s" % item.id)
			var from := {}
			for ach in catalog.ACHIEVEMENTS:
				if ach.get("item", "") == item.id:
					from = ach
					break
			check(catalog.achievement_for(item.id) == from, "achievement_for %s" % item.id)
			var stop := {}
			for trip in Route.TRIPS:
				for each in trip.stops:
					if stop.is_empty() and item.id in each.rewards:
						stop = each
			check(Route.stop_for(item.id) == stop, "stop_for %s" % item.id)
	for level in catalog.ENGINE_LEVELS:
		check(catalog.find_any(level.id) == level, "find_any finds %s" % level.id)
	check(catalog.find_any("no_such_thing").is_empty(), "find_any of nothing")
	for trip in Route.TRIPS:
		for each in trip.stops:
			check(Route.trip_of(each).id == trip.id, "%s is on %s" % [each.id, trip.id])


## Seated in a ride, things in the front hand are held up over its side, and
## ones that hang from it are put away; nothing else moves.
func test_held_extras() -> void:
	var catalog = load("res://scripts/catalog.gd")
	for item in catalog.EXTRAS:
		var hold: String = item.get("hold", "")
		check(hold in ["", "up", "stow"], "%s holds %s" % [item.id, hold])
		check(hold == "" or not item.get("behind", false), "%s is held in front" % item.id)
	var drawn := func(extra: String, hold_up: Vector2) -> Array:
		var calls := []
		var record := func(tex: Texture2D, at: Vector2, _c: Color) -> void:
			calls.append([tex, at])
		var outfit := Look.outfit_of([catalog.find("extra", extra)])
		Look.draw_pilot(record, Look.DEFAULT,
				Look.BODY, Vector2.ZERO, Vector2.ZERO, false, outfit, hold_up)
		var at := []
		for c in calls:
			if c[0] == outfit.extra:
				at.append(c[1])
		return at
	var up := Vector2(1, -5)
	check(drawn.call("extra_coffee", Vector2.ZERO) == [Vector2.ZERO], "coffee in the hand on foot")
	check(drawn.call("extra_coffee", up) == [up], "coffee held up in a ride")
	check(drawn.call("extra_lantern", up) == [], "the lantern is put away in a ride")
	check(drawn.call("extra_lantern", Vector2.ZERO) == [Vector2.ZERO], "and carried on foot")
	check(drawn.call("extra_camera", up) == [Vector2.ZERO], "a camera round the neck stays put")


## Each finished drive goes in the trip log, and keeps across a save.
func test_trip_runs() -> void:
	_cleanup()
	var state := fresh()
	var length: int = Route.trip_feet(state.trip())
	state.add_feet(length / 2)
	state.add_feet(length - length / 2 + 30 * MILE)
	var runs: Array = state.runs_of("route66")
	check(runs.size() == 1 and state.trip_runs.size() == 1, "one drive logged: %s" % [state.trip_runs])
	var run: Dictionary = runs[0] if runs.size() == 1 else {}
	check(run.get("drive") == 1 and run.get("ended") == state.today(), "drive 1, ended today: %s" % [run])
	check(run.get("best_day") == state.today() and run.get("best_miles") >= Route.find_trip("route66").stops[-1].miles - 1,
			"the whole trip on its best day: %s" % [run])
	check(run.get("ride") == state.loadout.vehicle, "the ride is the one driven: %s" % [run.get("ride")])
	check("santa_monica" in run.get("postcards", []), "Santa Monica's postcard was got on it")
	var trip_souvenirs := {}
	for mark in Souvenirs.marks(Route.find_trip("route66")):
		trip_souvenirs[mark[1]] = true
	check(run.get("souvenirs", []).size() == trip_souvenirs.size(), "every Route 66 souvenir: %s" % [run.get("souvenirs")])
	check(not run.get("unlocked", []).is_empty(), "the rewards unlocked on it")
	check(state.trip_run.days.values().reduce(func(a, b): return a + b, 0) == 30 * MILE, "the next drive starts counting")
	check(state.trip_run.souvenirs.all(func(id): return not trip_souvenirs.has(id) or not id in run.souvenirs),
			"a souvenir isn't counted on both drives")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.trip_runs == state.trip_runs, "the trip log keeps: %s" % [loaded.trip_runs])
	check(loaded.trip_run.days == state.trip_run.days and loaded.trip_run.rides == state.trip_run.rides, "the drive under way keeps")
	check(loaded.souvenir_day(run.souvenirs[0]) == state.today() if not run.souvenirs.is_empty() else true,
			"the day a souvenir was picked up keeps")
	state.free()
	loaded.free()


## A trip of your own: part of a trip, from one stop to a later one.
func test_own_trip() -> void:
	_cleanup()
	var state := fresh()
	state.trip_id = "greatlakes"
	state.trip_at = 0
	state.plan_trip("greatlakes", "marquette", "houghton")
	check(state.upcoming_trip().id == "greatlakes" and state.next_from == "marquette" and state.next_to == "houghton",
			"planned for the next drive")
	check(state.next_drive_text() == "Great Lakes, from Marquette to Houghton", state.next_drive_text())
	state.add_feet(Route.trip_feet(state.trip()))
	check(state.trips_done.get("greatlakes", 0) == 1, "the whole trip before it counts")
	var marquette := Route.find("marquette")
	var houghton := Route.find("houghton")
	check(state.trip_id == "greatlakes" and state.trip_at == Route.feet_at(marquette), "sets off from Marquette: %d" % state.trip_at)
	check(state.is_part_trip() and state.drive_end_feet() == Route.feet_at(houghton), "ends at Houghton")
	check(state.drive_name() == "Great Lakes, Marquette to Houghton", state.drive_name())
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.drive_from == "marquette" and loaded.drive_to == "houghton" and loaded.trip_at == state.trip_at,
			"a trip of your own is saved")
	var ends := []
	state.stop_reached.connect(func(stop, _drive, _rewards): if state.ends_drive(stop): ends.append(stop.id))
	state.next_trip_id = "route66"
	state.add_feet(Route.feet_at(houghton) - state.trip_at + 5 * MILE)
	check(ends == ["houghton"], "it ends at Houghton: %s" % [ends])
	check(state.trips_done.get("greatlakes", 0) == 1, "part of a trip doesn't count as driving it")
	check(state.trip_id == "route66" and state.trip_at == 5 * MILE, "then on to the next trip: %s %d" % [state.trip_id, state.trip_at])
	check(state.trip_runs[-1].part == ["marquette", "houghton"], "the log says which part: %s" % [state.trip_runs[-1]])
	# Just after setting off, a plan changes the drive begun.
	check(state.can_change_trip(), "can still change")
	state.plan_trip("route66", "amarillo", "")
	check(state.trip_id == "route66" and state.trip_at == Route.feet_at(Route.find("amarillo")) and state.drive_to == "",
			"set off from Amarillo at once")
	check(state.can_change_trip(), "the first miles count from the new start")
	state.plan_trip("route66", "flagstaff", "amarillo")
	check(state.drive_from == "" and state.drive_to == "" and state.trip_at == 0, "an end before the start: the whole trip")
	state.free()
	loaded.free()


func test_backwards() -> void:
	_cleanup()
	var state := fresh()
	state.trip_id = "greatlakes"
	state.trip_at = 0
	var trip := Route.find_trip("greatlakes")
	var length := Route.trip_feet(trip)
	state.plan_trip("greatlakes", "", "", true)
	check(state.next_back and state.next_from == "" and state.next_to == "", "planned backwards for next time")
	check(state.next_drive_text() == "Great Lakes backwards, from %s to %s" % [trip.stops[-1].name, trip.stops[0].name],
			state.next_drive_text())
	state.add_feet(length)
	check(state.trips_done.get("greatlakes", 0) == 1, "the forward drive counts")
	check(state.drive_back and state.trip_at == length, "sets off from the far end: %d of %d" % [state.trip_at, length])
	check(not state.is_part_trip(), "the whole trip backwards isn't part of it")
	check(state.next_stop().id == trip.stops[-2].id, "the next stop is the one before the end: %s" % state.next_stop().id)
	check(state.feet_to(state.next_stop()) == length - Route.feet_at(trip.stops[-2]), "distance to it counts down")
	var seen := []
	var ends := []
	state.stop_reached.connect(func(stop, _drive, _rewards):
		seen.append(stop.id)
		if state.ends_drive(stop):
			ends.append(stop.id))
	state.add_feet(length / 2)
	check(state.trip_at == length - length / 2, "drives back down the trip: %d" % state.trip_at)
	check(state.driven_over(length - 10) and not state.driven_over(10), "driven over behind, not ahead")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.drive_back and loaded.trip_at == state.trip_at, "a backwards drive is saved")
	state.next_trip_id = "route66"
	state.add_feet(length - (length - state.trip_at) + 3 * MILE)
	var expected := []
	for i in range(trip.stops.size() - 2, -1, -1):
		expected.append(trip.stops[i].id)
	check(seen == expected, "stops in reverse order: %s" % [seen])
	check(ends == [trip.stops[0].id], "it ends at the first stop: %s" % [ends])
	check(state.trips_done.get("greatlakes", 0) == 2, "the whole trip backwards counts as driving it")
	check(state.trip_runs[-1].part == [trip.stops[-1].id, trip.stops[0].id], "the log says it was backwards: %s" % [state.trip_runs[-1].part])
	check(not state.drive_back and state.trip_at == 3 * MILE, "then on to the next trip forwards: %s %d" % [state.trip_id, state.trip_at])
	# Part of a trip backwards, changed to just after setting off.
	var amarillo := Route.find("amarillo")
	var tulsa := Route.find("tulsa")
	check(state.trip_id == "route66" and not amarillo.is_empty() and not tulsa.is_empty(), "on Route 66 with Amarillo and Tulsa")
	state.plan_trip("route66", "amarillo", "tulsa", true)
	check(state.drive_back and state.trip_at == Route.feet_at(amarillo), "sets off from Amarillo backwards")
	check(state.drive_name() == "Route 66 backwards, Amarillo to Tulsa", state.drive_name())
	check(state.is_part_trip(), "Amarillo to Tulsa is part of the trip")
	state.plan_trip("route66", "tulsa", "amarillo", true)
	check(state.drive_back and state.drive_from == "" and state.trip_at == Route.trip_feet(state.trip()),
			"backwards the wrong way round: the whole trip backwards")
	state.free()
	loaded.free()


func test_award_badges() -> void:
	for ach in Catalog.ACHIEVEMENTS:
		var look := AwardBadge.look_of(ach)
		check(look[0] != Color("777777"), "%s has a sticker of its own" % ach.id)
		var tier := AwardBadge.tier_of(ach)
		check(tier.x >= 1 and tier.x <= tier.y, "%s is on its ladder: %s" % [ach.id, tier])
	check(AwardBadge.look_of(Catalog.ACHIEVEMENTS.filter(func(a): return a.id == "trip_12")[0])[2] == 12, "the twelfth trip's shield says 12")


## The little US maps on the trip cards and the "Where I've been" map fill
## every state: none is left a hole showing the sea (as Alabama and West
## Virginia were, their thinned outlines crossing themselves).
func test_card_maps() -> void:
	var garage_script = load("res://scripts/garage.gd")
	for card in [garage_script.TripCard, garage_script.TravelMap]:
		var outlines: Array = card._outlines()
		var all_fill := outlines.all(func(o): return not Geometry2D.triangulate_polygon(o).is_empty())
		check(all_fill, "every outline on the %s fills" % card)
		for place in [["Alabama", 32.8, -86.8], ["West Virginia", 38.6, -80.6], ["Ohio", 40.3, -82.8]]:
			var at: Vector2 = card._at(place[2], place[1])
			check(outlines.any(func(o): return Geometry2D.is_point_in_polygon(at, o)), "%s is filled in" % place[0])


## The garage room: every souvenir has a spot of its own, every vehicle a
## bay, and nothing sits on top of anything else.
func test_saved_postcard() -> void:
	var garage: GDScript = load("res://scripts/garage.gd")
	var lines: Array = garage.SavedPostcard.wrapped("Dear you, greetings from Lone Pine! Wish you were here.", UiTheme.FONT, 11, 120.0)
	check(lines.size() > 1 and " ".join(lines) == "Dear you, greetings from Lone Pine! Wish you were here.",
			"the note on the back wraps without losing a word: %s" % [lines])
	var face: Vector2 = garage.SavedPostcard.face_size()
	check(garage.SavedPostcard.card_size().x > face.x * 2.0 and garage.SavedPostcard.card_size().y > face.y,
			"the saved postcard has room for its front and its back")


func test_trip_page() -> void:
	var garage: GDScript = load("res://scripts/garage.gd")
	var state := fresh()
	# A drive of the Sierra trip over three days, with a photo on it, a
	# dish at Bishop and a roadrunner met on the way.
	state.history = {"2026-12-01": 900, "2026-12-02": 4000, "2026-12-03": 1200, "2026-12-09": 7777}
	state.typing = {"2026-12-02": {keys = 4000, secs = 600.0, best = 71}, "2026-12-09": {keys = 7777, secs = 900.0, best = 99}}
	state.photos = [{file = "/nowhere/a.png", day = "2026-12-02", time = "", trip = "Death Valley to Yosemite", place = "", caption = ""},
			{file = "/nowhere/b.png", day = "2026-12-09", time = "", trip = "Death Valley to Yosemite", place = "", caption = ""},
			{file = "/nowhere/c.png", day = "2026-12-02", time = "", trip = "Route 66", place = "", caption = ""}]
	var run := {trip = "sierra", drive = 1, began = "2026-12-01", ended = "2026-12-03", days = 3, best_day = "2026-12-02",
			best_miles = 210, ride = "buggy", postcards = ["badwater"], souvenirs = [], unlocked = ["pet_roadrunner", "paint_dunes"],
			part = [], dishes = ["sheepherder_bread"]}
	var facts: Dictionary = state.run_page(run)
	check(facts.keys == 6100, "keys typed on the drive's days: %d" % facts.keys)
	check(facts.wpm == 71, "the best typing speed on them: %d" % facts.wpm)
	check(facts.photos.size() == 1 and facts.photos[0].file == "/nowhere/a.png", "only the drive's own photos")
	check(facts.pets == ["pet_roadrunner"], "the companion met: %s" % [facts.pets])
	check(facts.miles == Route.find_trip("sierra").stops[-1].miles, "the whole trip's miles")
	var lines: Array = garage.TripPage.lines(run, facts)
	var said := {}
	for line in lines:
		said[line[0]] = line[1]
	check(said.get("Met", "") == "Roadrunner" and said.get("Ate", "").contains("sheepherder"), "who you met and what you ate: %s" % [lines])
	check(said.get("Typed", "").contains("6,100") and said.get("Typed", "").contains("71"), "your typing: %s" % said.get("Typed", ""))
	check(said.get("Mostly by", "") == "Dune Buggy", "the ride: %s" % said.get("Mostly by", ""))
	check(lines.size() * 22 + 92 < 270, "the facts fit above the photos: %d lines" % lines.size())
	# Your own stretch of a trip: its own miles, and named for its ends.
	var stops: Array = Route.find_trip("sierra").stops
	var part := run.duplicate()
	part.part = [stops[2].id, stops[5].id]
	check(state.run_page(part).miles == stops[5].miles - stops[2].miles, "a part trip's miles")
	check(garage.TripPage.run_title(part).begins_with("Your own trip, %s" % stops[2].name), garage.TripPage.run_title(part))
	part.part = [stops[-1].id, stops[0].id]
	check(garage.TripPage.run_title(part) == "Drive 1, backwards", garage.TripPage.run_title(part))
	# Dishes eaten on the drive are kept with it, and saved.
	state.trip_id = "sierra"
	state._eat_at(Route.find("bishop"), "2026-12-02")
	check("sheepherder_bread" in state.trip_run.dishes, "the drive remembers the dish")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check("sheepherder_bread" in loaded.trip_run.dishes, "and so does the save")
	state.free()
	loaded.free()


func test_garage_room() -> void:
	var room: GDScript = load("res://scripts/garage_room.gd")
	# The wall map is quick to draw: long roads thinned to a point every
	# so often (keeping their ends), and dots worked out once.
	var long := PackedVector2Array()
	for i in 1000:
		long.append(Vector2(i * 0.1, sin(i * 0.01) * 20.0))
	var thin: PackedVector2Array = room.thinned(long)
	check(thin.size() < 200 and thin[0] == long[0] and thin[-1] == long[-1], "a thinned road keeps its ends: %d points" % thin.size())
	for i in range(1, thin.size() - 1):
		check(thin[i].distance_to(thin[i - 1]) >= 0.8 - 0.001, "thinned points are apart")
	var dotted := UsMap.dots_along(PackedVector2Array([Vector2.ZERO, Vector2(10, 0), Vector2(10, 10)]), 4.5)
	check(dotted.size() == 5 and dotted[0] == Vector2.ZERO and dotted[2].distance_to(Vector2(9, 0)) < 0.01
			and dotted[3].distance_to(Vector2(10, 3.5)) < 0.01, "dots every 4.5 along the road, round corners: %s" % [dotted])
	for trip in Route.TRIPS:
		check(room.trip_line(trip).size() >= 2, "%s is on the wall map" % trip.id)
	# The Christmas tree's lights are on the tree, and it stands clear of
	# the bench's leg and the parking spot.
	var tree_h: float = room.TREE_HEIGHT
	for at in room.tree_lights():
		var tier_half: float = 0.42 * at.y * tree_h
		check(absf(at.x * tree_h) <= tier_half + 0.5 and at.y > 0.0 and at.y < 0.95, "a light on the tree: %s" % at)
	check(room.TREE_AT.x + 0.42 * tree_h < room.BENCH.position.x + 10.0, "the tree stands clear of the bench's leg")
	# A rainy day: left standing, your buddy potters off to the window.
	OS.set_environment("DESKTOP_BUDDY_WEATHER", "rain")
	var potter: Control = room.new()
	potter.set_walker(Control.new())
	potter._potter_tick(1.0)
	check(potter._pottering == -1, "no pottering straight away")
	potter._potter_tick(room.POTTER_AFTER)
	check(potter._pottering == 0 and potter._walk_to == room.POTTERING[0][0], "then off to the window")
	potter._walk_x = potter._walk_to
	potter._potter_tick(0.1)
	check(potter._potter_line == "*watches the rain run down the glass*", "watching the rain: %s" % potter._potter_line)
	potter.walk_to(500.0)
	check(potter._potter_line == "" and potter._pottering == -1, "walking somewhere else stops the pottering")
	check(room.potter_line(0, "snow") == "*watches the snow come down*" and room.potter_line(1, "rain").begins_with("*"),
			"what they say depends on the weather")
	var wash := -1
	for i in room.POTTERING.size():
		if room.POTTERING[i][1] == "wash":
			wash = i
	check(wash > 0 and room.potter_line(wash, "rain", "buggy") == "*gives the dune buggy a good wash*",
			"washing the ride: %s" % room.potter_line(maxi(wash, 0), "rain", "buggy"))
	check(room.potter_line(wash, "rain", "feet") == "*mops up the drips from the roof*", "nothing to wash on foot")
	for vehicle in Catalog.VEHICLES:
		var said: String = room.potter_line(wash, "rain", vehicle.id)
		check(UiTheme.FONT.get_string_size(said, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x < room.DESIGN.x - 40.0,
				"the wash line fits for %s" % vehicle.id)
	OS.set_environment("DESKTOP_BUDDY_WEATHER", "clear")
	potter._potter_tick(room.POTTER_AFTER * 2.0)
	check(potter._pottering == -1, "no pottering on a dry day")
	OS.unset_environment("DESKTOP_BUDDY_WEATHER")
	potter.queue_free()
	var places: Array = room.souvenir_places()
	var souvenirs: Array = Souvenirs.reachable()
	check(places.size() == souvenirs.size(), "a spot for each of the %d souvenirs (%d)" % [souvenirs.size(), places.size()])
	var whole := Rect2(Vector2.ZERO, room.DESIGN)
	var things: Array = room.hotspots().map(func(h): return h[1]) + [room.FRAME]
	var clash := false
	for i in places.size():
		var rect: Rect2 = places[i][1]
		clash = clash or not whole.encloses(rect) or things.any(func(t): return t.intersects(rect))
		for j in i:
			clash = clash or rect.intersects(places[j][1])
	check(not clash, "souvenirs sit apart, clear of the map and the things on the wall")
	check(room.souvenir_places() == places, "and in the same spots every time")
	check(whole.encloses(room.SPOT) and room.SPOT.position.y > room.WALK_Y, "the parking spot is on the floor, in front of your buddy")
	var rides: Array = room.choices()
	check(rides.size() == Catalog.VEHICLES.size(), "the picker has a spot for every ride")
	var cells_apart := true
	var paged := []
	for page in room.picker_pages():
		var on_page: Array = room.picker_range(page)
		paged.append_array(on_page)
		check(on_page.size() <= room.PICKER_PAGE, "page %d holds at most a page of rides" % page)
		for i in on_page:
			var cell: Rect2 = room.picker_cell(i)
			cells_apart = cells_apart and room.PICKER.encloses(cell) and not cell.intersects(room.picker_close()) \
					and not cell.intersects(room.picker_more()) and not cell.intersects(room.picker_turn(-1)) \
					and not cell.intersects(room.picker_turn(1))
			for j in on_page:
				cells_apart = cells_apart and (j >= i or not cell.intersects(room.picker_cell(j)))
	check(paged == range(rides.size()), "the picker's pages show every ride once, in order")
	check(cells_apart, "the picker's spots fit inside it, apart, clear of its buttons")
	check(not room.picker_turn(-1).intersects(room.picker_turn(1)) and not room.picker_turn(1).intersects(room.picker_more()),
			"the page buttons sit apart, beside the button to every vehicle")
	check(whole.encloses(room.PICKER.grow(9)) and room.PICKER.encloses(room.picker_more()), "the picker fits in the garage")
	for part in room.DECOR_AREAS:
		var area: Rect2 = room.DECOR_AREAS[part]
		check(whole.encloses(area) and not area.intersects(room.SPOT), "the %s is in the garage, off the spot" % part)
		for spot in room.hotspots():
			check(not area.intersects(spot[1]), "the %s is clear of the %s" % [part, spot[0]])
		check(Decor.KINDS.has(part) and room.decor_thing(part).rect == area, "clicking the %s does it up" % part)
	var shelves: Array = room.shelves()
	check(shelves.all(func(r): return not room.hotspots().any(func(h): return h[1].intersects(r)) and not r.intersects(room.FRAME)),
			"the shelves (a way to the Collection) are clear of the other things on the wall")
	# The newest postcards hang along the top, clear of everything below.
	var cards := {chicago = "2026-01-02", joliet = "2026-03-05", pontiac = "2026-03-05", springfield_il = "2025-12-30"}
	for i in 10:
		cards["nowhere_%d" % i] = "2027-01-01"  # not a stop: skipped
	var hung: Array = room.postcard_places(cards)
	check(hung.map(func(p): return p[0].id) == ["joliet", "pontiac", "chicago", "springfield_il"], "newest postcards first")
	var many := {}
	for stop in Route.ROUTE_66:
		many[stop.id] = "2026-01-01"
	hung = room.postcard_places(many)
	check(hung.size() == room.POSTCARDS_SHOWN, "only the newest %d hang up" % room.POSTCARDS_SHOWN)
	check(hung.all(func(p): return p[1].end.y < room.TOP - 4 and not room.WINDOWS.any(func(w): return w.grow(6).intersects(p[1]))),
			"the postcards hang between the windows, above the beam")
	for trip in Route.TRIPS:
		var line: PackedVector2Array = room.trip_line(trip)
		if not room.MAP.grow(1).has_point(line[0]) or not room.MAP.grow(1).has_point(line[-1]):
			check(false, "%s is on the wall map" % trip.name)


func test_autostart_files() -> void:
	var args := PackedStringArray(["/Apps/My \"Buddy\"/run $HOME", "--path", "/a b"])
	var plist := Autostart.mac_plist(args)
	check(plist.contains("<string>/Apps/My &quot;Buddy&quot;/run $HOME</string>"), "the plist escapes the program's path")
	check(plist.contains("<key>RunAtLoad</key>") and plist.contains(Autostart.MAC_LABEL), "the plist starts at login")
	var entry := Autostart.linux_entry(args)
	check(entry.contains("Exec=\"/Apps/My \\\"Buddy\\\"/run \\$HOME\" \"--path\" \"/a b\""), "the .desktop line quotes each argument")
	check(entry.begins_with("[Desktop Entry]\nType=Application"), "the .desktop file is a desktop entry")
	check(Autostart.label() == ("Start with Windows" if OS.get_name() == "Windows" else "Start when I log in"), "the setting's name fits the computer")
	# The file is written and removed again.
	var path := OS.get_user_data_dir().path_join("test_autostart/buddy.desktop")
	check(Autostart._set_file(path, entry, true) and FileAccess.get_file_as_string(path) == entry, "the login file is written")
	check(Autostart._set_file(path, entry, false) and not FileAccess.file_exists(path), "and removed")
	check(Autostart._set_file(path, entry, false), "removing it twice is fine")
	DirAccess.remove_absolute(path.get_base_dir())


func test_volume_setting() -> void:
	var state := fresh()
	check(state.settings.volume == 1.0, "sounds start at full volume")
	state.set_setting("volume", 0.4)
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(is_equal_approx(loaded.settings.volume, 0.4), "the volume is saved")
	var file := FileAccess.open(TEST_SAVE, FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	data.settings.volume = 7.0
	file = FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	loaded.free()
	loaded = fresh()
	loaded.load_game()
	check(loaded.settings.volume == 1.0, "a volume out of range is kept in range")
	state.free()
	loaded.free()


func test_buddy_size() -> void:
	var scales: Array = _game_state.BUDDY_SCALES
	check(Buddy.DEFAULT_SCALE == 4.0 and Buddy.DEFAULT_SCALE in scales, "the usual buddy size is the one it always was")
	check(scales[0] == 0.0, "the first buddy size is Match the screen")
	check(scales.all(func(scale): return fmod(scale, Buddy.ART_RES) == 0.0), "every buddy size keeps the art's pixels whole")
	check(load("res://scripts/garage.gd").BUDDY_SIZE_NAMES.size() == scales.size(), "every buddy size has a name")
	check(Vector2(Buddy.PHOTO_SIZE) == Buddy.ART_SIZE * Buddy.DEFAULT_SCALE, "photos are the size of the usual window")
	var state := fresh()
	check(state.settings.buddy_scale == 0.0, "a new save matches the screen")
	state.set_setting("buddy_scale", 6.0)
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.settings.buddy_scale == 6.0 and loaded.settings.buddy_scale is float, "the buddy size is saved")
	for bad in [5, 3.0, 100.0, "big"]:
		var file := FileAccess.open(TEST_SAVE, FileAccess.READ)
		var data: Dictionary = JSON.parse_string(file.get_as_text())
		file.close()
		data.settings.buddy_scale = bad
		file = FileAccess.open(TEST_SAVE, FileAccess.WRITE)
		file.store_string(JSON.stringify(data))
		file.close()
		loaded.free()
		loaded = fresh()
		loaded.load_game()
		check(loaded.settings.buddy_scale == 0.0, "a buddy size that isn't offered (%s) goes back to matching the screen" % str(bad))
	# A shot at size 6 shrinks to a photo with every half art pixel 2 pixels wide.
	var shot := Image.create(int(Buddy.ART_SIZE.x * 6), int(Buddy.ART_SIZE.y * 6), false, Image.FORMAT_RGBA8)
	for x in shot.get_width():
		var on := int(x / 3) % 2 == 0
		for y in shot.get_height():
			shot.set_pixel(x, y, Color.WHITE if on else Color.BLACK)
	shot.resize(Buddy.PHOTO_SIZE.x, Buddy.PHOTO_SIZE.y, Image.INTERPOLATE_NEAREST)
	var even := true
	for x in shot.get_width():
		if (shot.get_pixel(x, 0) == Color.WHITE) != (int(x / 2) % 2 == 0):
			even = false
	check(even, "a Big buddy's photo stays crisp")
	# Its own width and height.
	check(state.settings.buddy_width == 0.0 and state.settings.buddy_height == 0.0, "a new save's buddy is the same shape as ever")
	check(load("res://scripts/garage.gd").BUDDY_SHAPE_NAMES.size() == scales.size(), "every width and height has a name")
	state.set_setting("buddy_width", 8.0)
	state.set_setting("buddy_height", 2.0)
	state.save_game()
	loaded.free()
	loaded = fresh()
	loaded.load_game()
	check(loaded.settings.buddy_width == 8.0 and loaded.settings.buddy_height == 2.0, "the buddy's width and height are saved")
	var file := FileAccess.open(TEST_SAVE, FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	data.settings.buddy_width = 5.0
	data.settings.buddy_height = "tall"
	file = FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	loaded.free()
	loaded = fresh()
	loaded.load_game()
	check(loaded.settings.buddy_width == 0.0 and loaded.settings.buddy_height == 0.0, "a width or height that isn't offered goes back to the size's")
	state.free()
	loaded.free()


func test_scrapbook() -> void:
	var photos := []
	for trip in ["Route 66", "Route 66", "Route 66", "Road to Hana", "Route 66"]:
		photos.append({file = "/p.png", trip = trip, place = "At Paia, HI", day = "2026-12-15"})
	var pages := Scrapbook.pages_for(photos)
	check(pages.size() == 5 and pages[0].get("title", false), "a title page, then the photos' pages")
	check(pages[1].first and pages[1].photos.size() == Scrapbook.PER_PAGE, "a trip's first page is full before the next")
	check(not pages[2].first and pages[2].trip == "Route 66", "a trip's later page carries on under it")
	check(pages[3].first and pages[3].trip == "Road to Hana", "a new trip starts a new page")
	check(pages[4].first and pages[4].trip == "Route 66", "back on an earlier trip starts a page again")
	check(Scrapbook.pages_for([]).size() == 1, "an empty album is just the title page")


func test_photos() -> void:
	# Loaded here, not named: Photo uses the GameState autoload, which a test script can't see when it's compiled.
	var Photo: GDScript = load("res://scripts/photo.gd")
	check(Photo.file_name("Near Joliet, IL", "2026-12-15", "14-03") == "Near Joliet, IL 2026-12-15 14-03.png", "a photo is named for where and when")
	check(Photo.file_name("A/B: \"C\"?", "2026-12-15", "09-00") == "A-B C 2026-12-15 09-00.png", "a photo's name has nothing a file name can't")
	check(Photo.caption_line("Route 66", "2025-07-04") == "Route 66 · Jul 4, 2025", "the caption has the trip and the date")
	check(Photo.caption_line("", "") == "", "and nothing if there's neither")
	check(Photo.long_date(_game_state.today()).ends_with(_game_state.today().left(4)), "a photo keeps its year, even this year")
	check(Photo.size_for(Vector2i(384, 192)) == Vector2i(384 * Photo.ZOOM + Photo.BORDER * 2, 192 * Photo.ZOOM + Photo.BORDER + Photo.CAPTION), "the frame fits the shot")
	var day: Array = Photo.sky(13.0)
	var night: Array = Photo.sky(1.0)
	check(day[0].v > night[0].v, "the sky is lighter by day")
	var state := fresh()
	state.trip_id = "route66"
	state.trip_at = Route.feet_at(Route.find("joliet")) + 2000
	check(state.place_now() == "At Joliet, IL", "a photo by a stop is taken at it")
	state.trip_at = Route.feet_at(Route.find("joliet")) + 8 * MILE
	var off: String = state.place_now()
	check((off.begins_with("Near ") or off.begins_with("At ")) and off != "At Joliet, IL", "a little way off, it's somewhere else: %s" % off)
	var taken := []
	state.photo_taken.connect(func(photo): taken.append(photo))
	for i in Photo.KEPT + 3:
		state.add_photo({file = "/photos/%d.png" % i, day = "2026-12-15", time = "10:00", trip = "Route 66", place = "At Joliet, IL"})
	check(taken.size() == Photo.KEPT + 3, "each photo is announced")
	check(state.photos.size() == Photo.KEPT and state.photos[0].file == "/photos/3.png", "only the newest photos are kept")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.photos == state.photos, "photos are saved")
	state.set_photo_caption("/photos/5.png", "  Our first stop!  ")
	state.save_game()
	loaded = fresh()
	loaded.load_game()
	check(loaded.photos[2].caption == "Our first stop!", "a photo's caption is kept, trimmed")
	state.set_photo_caption("/photos/5.png", "x".repeat(200))
	check(state.photos[2].caption.length() == state.CAPTION_LENGTH, "and cut to length")
	var stick_pages := Scrapbook.pages_for([{file = "a", trip = "Route 66"}, {file = "b", trip = "Route 66"},
			{file = "c", trip = "Route 66"}, {file = "d", trip = "Road to Hana"}])
	var found := {}
	for mark in Souvenirs.marks(Route.TRIPS[0]):
		found[mark[1]] = true
	var stuck := Scrapbook.stickers_for(stick_pages, found)
	check(stuck.get(1, []).size() == 2 and stuck.get(2, []).size() == 2 and not stuck.has(3),
			"each trip's pages get two of its souvenirs as stickers, and other trips' pages none")
	state.free()
	loaded.free()


func test_weekly() -> void:
	var Weekly: GDScript = load("res://scripts/weekly.gd")
	var GarageRoom: GDScript = load("res://scripts/garage_room.gd")
	check(Weekly.week_of("2026-12-16") == "2026-12-14", "a Wednesday's week starts on the Monday before")
	check(Weekly.week_of("2026-12-14") == "2026-12-14", "a Monday starts its own week")
	check(Weekly.week_of("2026-12-20") == "2026-12-14", "a Sunday ends the week")
	check(Weekly.week_of("2027-01-01") == "2026-12-28", "weeks run over the new year")
	var days: Array = Weekly.days_of("2026-12-14")
	check(days.size() == 7 and days[0] == "2026-12-14" and days[6] == "2026-12-20", "seven days: %s" % [days])
	check(Weekly.days_left("2026-12-14") == 7 and Weekly.days_left("2026-12-20") == 1, "days left in the week")
	# The same challenge all week, and every kind comes up some week.
	var kinds := {}
	var week := "2026-01-05"
	for i in 60:
		var picked: Dictionary = Weekly.pick(week, 2500)
		check(picked == Weekly.pick(week, 2500), "the challenge stays put all week")
		check(picked.target > 0 and picked.text != "", "a challenge to do: %s" % [picked])
		kinds[picked.kind] = true
		week = _game_state.shift_day(week, 7)
	check(kinds.size() == Weekly.KINDS.size(), "every kind of challenge comes up: %s" % [kinds.keys()])
	# Each season names its weeks, and has an award with a paint.
	check(Weekly.season_of("2026-04-06") == "spring" and Weekly.season_of("2026-07-13") == "summer"
			and Weekly.season_of("2026-10-05") == "autumn" and Weekly.season_of("2026-12-14") == "winter", "the weeks' seasons")
	check(Weekly.pick("2026-04-06", 2500).name == "Petal Sprint" and Weekly.pick("2026-12-14", 2500).name == "Snow Day",
			"a challenge is named for its season")
	var scenery: GDScript = load("res://scripts/scenery.gd")
	for month in range(1, 13):
		check(Weekly.season_of("2026-%02d-01" % month) == scenery.season(month), "month %d is in the same season as outdoors" % month)
	for season in Weekly.SEASONS:
		var award: Dictionary = Catalog.achievement_for(Weekly.SEASONS[season].paint)
		check(award.get("stat", "") == "weeks_" + season, "%s's paint is won by a week in %s" % [season, season])
	check(Weekly.done_in("winter", {"2026-12-14": true, "2027-01-04": true, "2026-07-13": true}) == 2, "weeks done each season")

	# Progress counts only the days of the week.
	var history := {"2026-12-13": 9000, "2026-12-14": 3000, "2026-12-15": 400, "2026-12-16": 6000, "2026-12-21": 9000}
	var goals := {"2026-12-13": true, "2026-12-14": true, "2026-12-16": true}
	var w := "2026-12-14"
	check(Weekly.progress({kind = "keys"}, w, history, goals) == 9400, "keys this week")
	check(Weekly.progress({kind = "goal_days"}, w, history, goals) == 2, "goal days this week")
	check(Weekly.progress({kind = "busy_days"}, w, history, goals) == 2, "days of 500 keys or more")
	check(Weekly.progress({kind = "big_day"}, w, history, goals) == 6000, "the week's best day")
	check(Weekly.progress_text({kind = "goal_days", target = 4}, 2) == "2 of 4 days", "progress text")

	# Doing it: a bonus once a week, an award, and it's saved.
	_cleanup()
	var state := fresh()
	state.achievements.erase("weeks_1")
	state.settings.daily_goal = 1000
	var challenge: Dictionary = state.weekly()
	var bonuses := []
	state.weekly_done.connect(func(bonus, weeks): bonuses.append([bonus, weeks]))
	var this_week: Array = Weekly.days_of(challenge.week)
	for day in this_week:
		if day < _game_state.today():
			state.history[day] = 2000
			state.goal_days[day] = true
	var needed := {"keys": 5000, "goal_days": 1000, "busy_days": 500, "big_day": 2000}
	state.add_keys(needed[challenge.kind])
	if state.weekly().progress >= challenge.target:
		check(bonuses.size() == 1 and bonuses[0][0] == challenge.bonus and bonuses[0][1] == 1,
				"the challenge pays out once done: %s %s" % [challenge.kind, bonuses])
		check(state.achievements.has("weeks_1"), "and wins Challenge Accepted")
		state.add_keys(5000)
		check(bonuses.size() == 1, "only once a week")
		check(state.weekly().done, "marked done")
	else:
		# Early in the week a days challenge can't be done in one day.
		check(bonuses.is_empty() and challenge.kind in ["goal_days", "busy_days"],
				"not done yet: %s %s" % [challenge.kind, state.weekly().progress])
		state.weeks_done[challenge.week] = true
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.weeks_done.has(challenge.week), "weeks done are saved: %s" % [loaded.weeks_done])
	check(loaded.stat_value("weeks") == 1, "and counted")
	state.free()
	loaded.free()
	_cleanup()
	# The share picture is the whole room, with your buddy.
	var room: Control = load("res://scripts/garage.gd").garage_picture()
	check(room.size == GarageRoom.DESIGN and room.get_children().filter(func(c): return c is Control).size() == 2, "the garage picture has the room and your buddy")
	room.free()


func _pixel_art() -> bool:
	return ResourceLoader.exists("res://art/garage/fixtures_workshop.png")


func test_odometer() -> void:
	var Odo: GDScript = load("res://scripts/odometer.gd")
	check(Odo.reading(1234.0, 0) == [4, 0.0] and Odo.reading(1234.0, 1) == [3, 0.0] and Odo.reading(1234.0, 3) == [1, 0.0],
			"each wheel shows its digit")
	check(Odo.reading(1234.5, 0) == [4, 0.5] and Odo.reading(1234.5, 1) == [3, 0.0], "the ones wheel rolls on its own")
	check(Odo.reading(1299.5, 1) == [9, 0.5] and Odo.reading(1299.5, 2) == [2, 0.5] and Odo.reading(1299.5, 3) == [1, 0.0],
			"a wheel turns over with the one to its right going from 9 to 0")
	var odometer: HBoxContainer = Odo.new()
	odometer.value = 1234567890.0
	check(odometer.get_children().filter(func(c): return c.custom_minimum_size == Odo.WHEEL).size() == 10, "more wheels for a longer number")
	odometer.free()


func test_decor() -> void:
	var Decor: GDScript = load("res://scripts/decor.gd")
	var GarageRoom: GDScript = load("res://scripts/garage_room.gd")
	check(Decor.cleaned(null, 10) == Decor.DEFAULT, "no decor saved: the default")
	var odd: Dictionary = Decor.cleaned({wall = "marble", floor = "checker", frame = "../etc", spots = {a = 3, b = 3, c = 99}}, 10)
	check(odd.wall == "rusty" and odd.floor == "checker" and odd.frame == "", "unknown looks and frames are dropped: %s" % [odd])
	check(odd.spots == {"a": 3}, "spots must be real and different: %s" % [odd.spots])
	check(Decor.unlocked(Decor.find(Decor.WALLS, "rusty"), 0, 0), "a new garage starts rusty")
	check(not Decor.unlocked(Decor.find(Decor.WALLS, "planks"), 2, 99) and Decor.unlocked(Decor.find(Decor.WALLS, "planks"), 3, 0),
			"others take finished trips")
	check(Decor.hint(Decor.find(Decor.WALLS, "teal")) == "Do 3 weekly challenges", "and say what it takes")
	check(Decor.grime(0) == 1.0 and Decor.grime(Decor.CLEAN_TRIPS / 2) == 0.5 and Decor.grime(999) == 0.0,
			"the grime wears off slowly over the trips")
	for kind in Decor.KINDS:
		var starters: Array = Decor.KINDS[kind].filter(func(look): return Decor.unlocked(look, 0, 0))
		check(starters.size() == 1, "a new garage has only the shabby %s" % kind)
		for look in Decor.KINDS[kind]:
			check(look.get("trips", 0) == 0 or look.trips >= 2, "%s takes a while to earn" % look.id)
			if kind in ["wall", "floor", "rug", "left", "right"] and _pixel_art():
				check(ResourceLoader.exists("res://art/garage/%s_%s.png" % [kind, look.id]), "art for %s %s" % [kind, look.id])
			if kind == "bench" and _pixel_art():
				check(ResourceLoader.exists("res://art/garage/fixtures_%s.png" % look.id), "art for the %s bench" % look.id)
	# What you've earned, and what you haven't looked at yet.
	check(Decor.earned(0, 0).is_empty(), "nothing earned at the start")
	var at_four: Array = Decor.earned(4, 0)
	check("wall:planks" in at_four and "bench:workshop" in at_four and "floor:concrete" in at_four and not "wall:brick" in at_four,
			"four trips earn a few looks: %s" % [at_four])
	check(Decor.by_key("bench:workshop").name == "Pine Workbench" and Decor.by_key("bench:workshop").kind == "bench", "looks by key")
	var seen: Dictionary = Decor.cleaned({seen = ["wall:planks", "wall:nope", 5, "moon:x"]}, 10)
	check(seen.seen == ["wall:planks"], "only real looks are remembered as seen: %s" % [seen.seen])
	for kind in Decor.KINDS:
		var ids := {}
		for look in Decor.KINDS[kind]:
			check(not ids.has(look.id), "%s looks are unique" % kind)
			ids[look.id] = true
		check(Decor.KINDS[kind][0].id == Decor.DEFAULT[kind], "the first %s is the default" % kind)
	# Moving souvenirs: chosen spots win, the rest fill what's left in order.
	var list := [{id = "a"}, {id = "b"}, {id = "c"}]
	var spots: Dictionary = Decor.arrange(list, [5, 6, 7, 8], {"c": 5})
	check(spots == {"c": 5, "a": 6, "b": 7}, "arranged: %s" % [spots])
	# The room has a spot for every souvenir with room to spare, and uses the saved spots.
	var all: Array = GarageRoom.souvenir_spots()
	check(all.size() >= Souvenirs.reachable().size() + 5, "room on the shelves: %d spots for %d souvenirs" % [all.size(), Souvenirs.reachable().size()])
	var before: Dictionary = GarageRoom.souvenir_spot_indexes()
	var first: String = Souvenirs.reachable()[0].id
	var second: String = Souvenirs.reachable()[1].id
	var moved := before.duplicate()
	moved[first] = before[second]
	moved[second] = before[first]
	var state: Node = root.get_node("GameState")
	var saved_decor: Dictionary = state.decor.duplicate(true)
	state.decor.spots = moved
	var after: Dictionary = GarageRoom.souvenir_spot_indexes()
	check(after[first] == before[second] and after[second] == before[first], "two souvenirs swapped places")
	var used := {}
	for id in after:
		check(not used.has(after[id]), "one souvenir to a spot")
		used[after[id]] = true
	state.decor = saved_decor
	check(GarageRoom.souvenir_spot_indexes() == before, "and back again")
	for spot in all:
		check(not spot.intersects(GarageRoom.PICTURE) and spot.end.y <= GarageRoom.FLOOR_Y - 8,
				"souvenir spots clear of the frame and above the floor: %s" % [spot])


func test_companions() -> void:
	var catalog = load("res://scripts/catalog.gd")
	check(catalog.DEFAULT_LOADOUT.pet == "pet_none" and catalog.find("pet", "pet_none").get("free", false), "no companion to start")
	for item in catalog.PETS:
		if item.kind == "":
			continue
		check(not Route.stop_for(item.id).is_empty(), "%s is found at a stop" % item.id)
		check(Companion.VOICES.has(item.kind), "%s has a voice" % item.kind)
		var sound: String = Companion.VOICES.get(item.kind, ["", ""])[1]
		check(("\t\t%s = func" % sound) in FileAccess.get_file_as_string("res://scripts/sfx.gd"), "%s's %s sound is made" % [item.kind, sound])
		for pose in ["sit", "sleep"] + range(Buddy.PET_RUN_FRAMES).map(func(i): return "run%d" % i):
			check(ResourceLoader.exists("res://art/pets/%s_%s.png" % [item.kind, pose]), "%s has a %s picture" % [item.kind, pose])
	_cleanup()
	var state := fresh()
	state.add_feet(Route.feet_at(Route.find("pontiac")) + 10)
	check(state.owns("pet_dog"), "the dog comes along at Pontiac")
	state.equip("pet", "pet_dog")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.loadout.pet == "pet_dog", "and stays with you: %s" % [loaded.loadout])
	# Your friendship grows with the miles, and is kept.
	check(Companion.level_for(0) == 0 and Companion.level_for(50 * Route.FEET_PER_MILE) == 1
			and Companion.level_for(5000 * Route.FEET_PER_MILE) == Companion.LEVELS.size() - 1, "friendship levels by the miles")
	var befriended := []
	state.companion_befriended.connect(func(pet, level): befriended.append([pet.id, level]))
	var had: int = state.feet_with("pet_dog")
	state.add_feet(60 * Route.FEET_PER_MILE)
	check(state.feet_with("pet_dog") == had + 60 * Route.FEET_PER_MILE, "the dog's miles count up with yours")
	check(befriended.has(["pet_dog", 1]), "and it's your pal after 50: %s" % [befriended])
	check(state.feet_with("pet_cat") == 0, "not the cat's, who stayed home")
	# The bowl empties as you drive, and fills when you click it.
	state.fill_bowl()
	check(is_equal_approx(state.bowl_level(), 1.0), "a filled bowl is full")
	state.add_feet(int(state.settings.daily_goal * state.stride() / 2.0))
	check(state.bowl_level() > 0.4 and state.bowl_level() < 0.6, "half a day's goal later it's half empty: %s" % state.bowl_level())
	state.add_feet(int(state.settings.daily_goal * state.stride()))
	check(state.bowl_level() == 0.0, "and then empty")
	state.save_game()
	var reloaded := fresh()
	reloaded.load_game()
	check(reloaded.feet_with("pet_dog") == state.feet_with("pet_dog"), "the miles together are saved")
	check(reloaded.bowl_level() == 0.0, "and so is the empty bowl")
	reloaded.free()
	# Every diner dish is served at a big stop, once each, and has its picture;
	# reaching the stop has your buddy try it, and it's kept.
	var served := {}
	for dish in Diners.all():
		var stop := Route.find(dish.stop)
		check(not stop.is_empty() and stop.get("major", false), "%s is served at a big stop" % dish.id)
		check(not served.has(dish.stop), "one dish at %s" % dish.stop)
		served[dish.stop] = true
		check(ResourceLoader.exists("res://art/food/%s.png" % dish.id), "%s has a picture" % dish.id)
	for trip in Route.TRIPS:
		check(Diners.all().any(func(dish): return Route.trip_of(Route.find(dish.stop)).id == trip.id), "%s has a diner" % trip.id)
	var eaten := []
	state.dish_eaten.connect(func(dish, first): eaten.append([dish.id, first]))
	state.add_feet(Route.feet_at(Route.find("albuquerque")) - state.trip_at + 5)
	check(eaten.has(["green_chile_stew", true]), "green chile stew in Albuquerque: %s" % [eaten])
	check(state.dishes.has("green_chile_stew"), "and it's on the menu")
	# Typing challenges: type enough in time, or keep going without stopping.
	var ended := []
	state.challenge_ended.connect(func(id, won): ended.append([id, won]))
	var boost_before: int = state.boost_keys
	state.start_challenge("hill", 0.0)
	state._challenge_keys(60, 5.0)
	check(not state.challenge.is_empty() and is_equal_approx(state.challenge_progress(5.0), 0.5), "halfway up the hill")
	state._challenge_keys(70, 10.0)
	check(ended.back() == ["hill", true] and state.challenge.is_empty(), "over the top: %s" % [ended])
	check(state.boost_keys == boost_before + Challenges.REWARD_KEYS and state.stats.challenges == 1, "and the next keys count double")
	# Set for your typing speed: more keys for a fast typist, fewer for a
	# slow one, the same with no speed known yet, and never for keep-going.
	check(Challenges.keys_for("hill", 0) == 120, "the usual keys with no speed known")
	check(Challenges.keys_for("hill", 100) > 200 and Challenges.keys_for("hill", 25) < 100,
			"more for a fast typist, fewer for a slow one: %d, %d" % [Challenges.keys_for("hill", 100), Challenges.keys_for("hill", 25)])
	check(Challenges.keys_for("hill", 1000) <= 120 * Challenges.SCALE.y and Challenges.keys_for("hill", 1) >= 120 * Challenges.SCALE.x - 10,
			"but within bounds")
	check(Challenges.keys_for("tunnel", 90) == 0, "keep-going challenges have no keys")
	for id in Challenges.ALL:
		for wpm in [0, 20, 46, 80, 140]:
			var keys := Challenges.keys_for(id, wpm)
			var it: Dictionary = Challenges.ALL[id]
			check(it.keys == 0 or wpm == 0 or (keys % 10 == 0 and (float(keys) / it.seconds <= wpm * 5.0 / 60.0
					or keys <= it.keys * Challenges.SCALE.x)),
					"%s at %d wpm can be won: %d keys" % [id, wpm, keys])
	check(Challenges.text("hill", 200).begins_with("200 keys"), Challenges.text("hill", 200))
	# A practice run: asked for, not counted towards the day, and just for fun.
	var on_today: int = state._challenges_on.get(state.today(), 0)
	var boost_now: int = state.boost_keys
	var wins: int = state.stats.challenges
	check(state.start_practice(0.0) and state.challenge.practice and state.challenge.keys > 0, "a practice run starts")
	check(not state.start_practice(0.0), "but not over another")
	state._challenge_keys(state.challenge.keys, 1.0)
	check(state.challenge.is_empty() and state.last_practice and ended.back()[1], "and can be won")
	check(state.boost_keys == boost_now and state.stats.challenges == wins and state._challenges_on.get(state.today(), 0) == on_today,
			"without double keys, awards or using up the day's challenges")
	state.start_challenge("storm", 0.0)
	state._challenge_keys(100, 10.0)
	state.update_challenge(61.0)
	check(ended.back() == ["storm", false] and state.stats.challenges == 1, "too slow for the storm")
	state.start_challenge("tunnel", 0.0)
	for t in range(1, 41, 2):
		state._challenge_keys(5, float(t))
	state.update_challenge(41.0)
	check(ended.back() == ["tunnel", true], "through the tunnel without stopping: %s" % [ended])
	state.start_challenge("tunnel", 0.0)
	state._challenge_keys(5, 1.0)
	state.update_challenge(5.0)
	check(ended.back() == ["tunnel", false], "stalled in the tunnel")
	# Paused, a challenge waits; switched off, it's called off.
	var count_before := ended.size()
	state.start_challenge("tunnel", state._now())
	var ends: float = state.challenge.ends
	state.settings.paused = true
	state._autosave_timer = 0.0
	state._process(5.0)
	check(not state.challenge.is_empty() and is_equal_approx(state.challenge.ends, ends + 5.0),
			"a paused challenge waits")
	state.settings.paused = false
	state.set_setting("challenges", false)
	check(state.challenge.is_empty() and ended.size() == count_before, "switched off, it's called off quietly")
	state.set_setting("challenges", true)
	for id in Challenges.ALL:
		check(Challenges.text(id).length() > 10 and Challenges.ALL[id].seconds > 0, "%s says what to do" % id)
	# The year in review is due at the turn of the year, for a year you drove in.
	var year := int(state.today().left(4))
	check(state.review_due("%d-12-27" % year) == year, "the year in review is due after Christmas")
	check(state.review_due("%d-01-03" % (year + 1)) == year, "and into the new year")
	check(state.review_due("%d-06-10" % year) == 0, "but not in June")
	check(state.review_due("%d-12-27" % (year - 5)) == 0, "nor for a year you didn't drive in")
	# Every companion has a trick, a head to wear things on in each picture,
	# and its moves all take time.
	for item in catalog.PETS:
		if item.kind == "":
			continue
		var trick: Dictionary = Companion.trick(item.kind)
		check(Companion.TRICKS.has(item.kind) and Companion.MOVE_TIME.has(trick.move), "%s has a trick" % item.kind)
		for pose in ["sit", "sleep"] + range(Buddy.PET_RUN_FRAMES).map(func(i): return "run%d" % i):
			check(CompanionAnchors.HEADS.has("%s_%s" % [item.kind, pose]), "%s's head is known in its %s picture" % [item.kind, pose])
		for region in Scenery.REGIONS:
			var it: Dictionary = Companion.reaction(item.kind, region)
			check(Companion.MOVE_TIME.has(it.move) and it.text != "", "%s takes to %s" % [item.kind, region])
	for kind in Companion.LOVES:
		for region in Companion.LOVES[kind][0]:
			check(Scenery.REGIONS.has(region), "%s loves a real place: %s" % [kind, region])
	for move in Companion.MOVE_TIME:
		for p in [0.0, 0.5, 1.0]:
			var shape: Dictionary = Companion.shape(move, p)
			check(shape.sink >= 0.0 and shape.sink <= 1.0, "%s's shape at %s" % [move, p])
		check(Companion.shape(move, 1.0).sink == 0.0 and Companion.shape(move, 0.0).sink == 0.0, "%s starts and ends above ground" % move)
	state.free()
	loaded.free()
	_cleanup()


## Thrown, bounced or hopped backwards, the buddy turns round to face along
## the road again, so it never stands facing backwards while the road goes by.
func test_stream_mode() -> void:
	var state := fresh()
	check(state.settings.stream_mode == false and state.settings.stream_colour == "green", "off to start with, green ready")
	check(StreamMode.colour("green") == Color(0, 1, 0) and StreamMode.colour("black") == Color.BLACK, "the colours")
	check(StreamMode.colour("plaid") == Color(0, 1, 0) and StreamMode.index_of("plaid") == 0, "an odd colour is green")
	for each in StreamMode.COLOURS:
		check(StreamMode.obs_filter(each[0]) != "", "says how to key out %s" % each[0])
	# A full-screen game hides the buddy as before, unless it's streaming:
	# then it goes behind the game instead, where OBS can still capture it.
	check(StreamMode.hides_for_fullscreen(true, true, false), "hides as before")
	check(not StreamMode.hides_for_fullscreen(true, false, false), "not with the setting off")
	check(not StreamMode.hides_for_fullscreen(true, true, true), "never while streaming")
	check(StreamMode.goes_behind(true, true) and not StreamMode.goes_behind(true, false) and not StreamMode.goes_behind(false, true),
			"behind a full-screen game only while streaming")


func test_faces_forward() -> void:
	var back := -Vehicle.FORWARD
	check(Vehicle.should_face_forward(back, true, 0.0), "facing backwards and typed at: turns round straight away")
	check(not Vehicle.should_face_forward(back, false, 0.2), "just landed backwards: a moment before turning round")
	check(Vehicle.should_face_forward(back, false, Vehicle.TURN_FORWARD_AFTER), "settled facing backwards: turns round")
	check(not Vehicle.should_face_forward(Vehicle.FORWARD, true, 5.0), "already facing forward: stays put")


func test_pointer_play() -> void:
	var head := Vector2(56, 20)
	var buddy_box := Rect2()
	const STEP := 1.0 / 60.0
	# The eyes follow a pointer that's moving nearby, and not one far off or left alone.
	var play := PointerPlay.new()
	play.update(STEP, head + Vector2(30, 0), Vector2(1, 0), head, 1.0, buddy_box)
	check(play.glance == Vector2(1, 0), "looks right at a pointer on the right")
	play.update(STEP, head + Vector2(30, 0), Vector2(1, 0), head, -1.0, buddy_box)
	check(play.glance == Vector2(-1, 0), "facing left, the art's eyes look the other way")
	play.update(STEP, head + Vector2(2, 30), Vector2(0, 1), head, 1.0, buddy_box)
	check(play.glance == Vector2(0, 1), "looks down at a pointer below")
	play.update(STEP, head + Vector2(0, -30), Vector2(0, 1), head, 1.0, buddy_box)
	check(play.glance == Vector2.ZERO, "never looks up (the brows are there)")
	play.update(STEP, head + Vector2(PointerPlay.WATCH_RADIUS + 5.0, 0), Vector2(1, 0), head, 1.0, buddy_box)
	check(play.glance == Vector2.ZERO, "doesn't see a pointer far away")
	play.update(STEP, head + Vector2(30, 0), Vector2(1, 0), head, 1.0, buddy_box)
	for i in int(PointerPlay.WATCH_FOR / 0.1) + 2:
		play.update(0.1, head + Vector2(30, 0), Vector2.ZERO, head, 1.0, buddy_box)
	check(play.glance == Vector2.ZERO, "loses interest in a pointer left alone")
	# Rest it by the head and it's booped, once, till the pointer goes away and comes back.
	play = PointerPlay.new()
	var events := []
	for i in 120:
		events.append(play.update(STEP, head + Vector2(3, -2), Vector2.ZERO, head, 1.0, buddy_box))
	check(events.count("boop") == 1, "one boop for a pointer resting by the head")
	check(events.find("boop") >= int(PointerPlay.BOOP_HOLD / STEP) - 1, "only after it's held there a moment")
	play.update(STEP, head + Vector2(40, 0), Vector2(37, 2), head, 1.0, buddy_box)
	events.clear()
	for i in 120:
		events.append(play.update(STEP, head + Vector2(3, -2), Vector2.ZERO, head, 1.0, buddy_box))
	check(events.count("boop") == 1, "booped again once it's come back")
	# A drifting pointer isn't resting.
	play = PointerPlay.new()
	events.clear()
	for i in 120:
		var at := head + Vector2(-6.0 + (i % 6) * 2.0, 0)
		events.append(play.update(STEP, at, Vector2(2, 0), head, 1.0, buddy_box))
	check(not "boop" in events, "no boop while it's moving about")
	# Wiggle it by your companion and it pounces, at the side the pointer's on.
	var pet := Rect2(20, 30, 10, 10)
	play = PointerPlay.new()
	events.clear()
	for i in 60:
		events.append(play.update(STEP, Vector2(36, 34), Vector2(4 if i % 2 else -4, 0), head, 1.0, pet))
	check(events.count("pounce") == 1, "a wiggle by the companion: one pounce (then a rest)")
	check(play.pounce_side == 1.0, "at the pointer, on its right")
	play = PointerPlay.new()
	events.clear()
	for i in 60:
		events.append(play.update(STEP, Vector2(36, 34), Vector2(4, 0), head, 1.0, pet, true))
	check(not "pounce" in events, "rubbing the ride is petting, not playing")
	events.clear()
	for i in 60:
		events.append(play.update(STEP, Vector2(36, 34), Vector2(4, 0), head, 1.0, Rect2()))
	check(not "pounce" in events, "nobody to pounce without a companion")
	# Whizz it past the head and they duck; slowly past, or stopping on them, they don't.
	play = PointerPlay.new()
	check(play.update(STEP, head + Vector2(30, 0), Vector2(60, 0), head, 1.0, buddy_box) == "whoa", "ducks a pointer whizzing past")
	check(play.update(STEP, head + Vector2(-30, 0), Vector2(-60, 0), head, 1.0, buddy_box) == "", "but not again straight away")
	play = PointerPlay.new()
	check(play.update(STEP, head + Vector2(30, 0), Vector2(5, 0), head, 1.0, buddy_box) == "", "not one going slowly")
	check(play.update(STEP, head + Vector2(2, 0), Vector2(60, 0), head, 1.0, buddy_box) == "", "nor one coming to a stop on them")
	# Stopping play puts the eyes back.
	play.update(STEP, head + Vector2(30, 0), Vector2(1, 0), head, 1.0, buddy_box)
	play.reset()
	check(play.glance == Vector2.ZERO, "eyes front when play stops")
	# The pounce moves start and end in the companion's own spot, the right way round.
	for move in ["pounce", "pounce_back"]:
		check(Companion.MOVE_TIME.has(move), "%s takes a while" % move)
		check(Companion.shape(move, 0.0).nudge == 0.0 and absf(Companion.shape(move, 1.0).nudge) < 0.01, "%s ends where it began" % move)
	check(Companion.shape("pounce", 0.62).nudge > 0.0 and Companion.shape("pounce_back", 0.62).nudge < 0.0, "pounces go the right way")
	check(Companion.shape("pounce_back", 0.62).scale.x < 0.0, "and turns round to pounce back")
	check(fresh().settings.pointer_play == true, "pointer play on to start with")


func test_mouse_counts() -> void:
	_cleanup()
	var state := fresh()
	check(state.settings.mouse_counts == true, "mouse use counts to start with")
	var keys_before: int = state.total_keys
	state.add_mouse(10, 5)  # 2 steps for the seconds, 1 for the clicks, with some left over
	check(state.total_keys - keys_before == 3, "steps from the mouse: %d" % (state.total_keys - keys_before))
	check(state.mouse_steps() == 3, "counted for today")
	state.add_mouse(2, 3)  # the leftovers make up another step of each
	check(state.mouse_steps() == 5, "leftovers carry over: %d" % state.mouse_steps())
	state.add_mouse(100000, 0)
	check(state.mouse_steps() == state.MOUSE_DAY_CAP, "no more than the cap a day")
	check(state.MOUSE_DAY_CAP < state.settings.daily_goal, "the mouse alone can't meet the daily goal")
	var capped: int = state.total_keys
	state.add_mouse(400, 400)
	check(state.total_keys == capped, "nothing more today")
	state.mouse_day = "2000-01-01"  # a new day
	check(state.mouse_steps() == 0, "a new day starts again")
	state.add_mouse(8, 0)
	check(state.mouse_steps() == 2, "and counts again")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.mouse_steps() == 2 and loaded.mouse_day == state.today(), "today's mouse steps are saved")
	var before: int = state.total_keys
	state.settings.mouse_counts = false
	state.add_mouse(400, 400)
	check(state.total_keys == before, "turned off, the mouse doesn't count")
	state.settings.mouse_counts = true
	state.settings.paused = true
	state.add_mouse(400, 400)
	check(state.total_keys == before, "nor while the trip is paused")
	# What the key counter says: amounts only.
	var heard := KeyCounter.read_lines(["mouse 12 3", "5", "mouse 1 0", "mouse x 2", "mouse 1"])
	check(heard.keys == 5 and heard.mouse_seconds == 13 and heard.mouse_clicks == 3,
			"mouse lines read: %s" % [heard])
	check(KeyCounter.read_lines(["7"]).mouse_seconds == 0, "none said, none used")
	state.free()
	loaded.free()


func test_radio() -> void:
	var songs = load("res://scripts/radio_songs.gd")
	# Every scenery region has a station, and only one.
	var regions := {}
	for trip in Route.TRIPS:
		for stop in trip.stops:
			regions[stop.region] = true
	for region in regions:
		var count := 0
		for station in songs.STATIONS:
			count += 1 if region in station.regions else 0
		check(count == 1, "%s is on one station" % region)
	# Round the dial: off, local, each station, off again.
	var setting := ""
	var seen := []
	for i in songs.STATIONS.size() + 2:
		setting = songs.next_setting(setting)
		seen.append(setting)
	check(seen[0] == "local" and seen.back() == "" and seen.size() == songs.STATIONS.size() + 2, "the dial goes round")
	# Songs: the same seed gives the same song, another seed another, and each
	# is a sensible length and never silent.
	# (Made side by side on threads, as the radio does on a worker thread, to
	# keep the tests quick.)
	var jobs := []
	for station in songs.STATIONS:
		jobs.append([station, 7])
	jobs.append([songs.find("waltz"), 7])
	jobs.append([songs.find("waltz"), 8])
	var threads := []
	for job in jobs:
		var thread := Thread.new()
		thread.start(songs.song.bind(job[0], job[1]))
		threads.append(thread)
	var made := threads.map(func(thread): return thread.wait_to_finish())
	for n in songs.STATIONS.size():
		var station: Dictionary = songs.STATIONS[n]
		var song: PackedByteArray = made[n]
		var seconds: float = song.size() / 2.0 / songs.RATE
		check(seconds > 20.0 and seconds < 70.0, "%s plays for %.0f s" % [station.id, seconds])
		var loud := 0
		for i in range(0, song.size(), 2000):
			loud = maxi(loud, absi(song.decode_s16(i)))
		check(loud > 5000, "%s isn't silent" % station.id)
		if station.id == "waltz":
			check(made[-2] == song, "the same seed, the same song")
			check(made[-1] != song, "another seed, another song")
	# The setting is saved, and a station that's gone is switched off.
	_cleanup()
	var state := fresh()
	state.settings.radio = "bayou"
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.settings.radio == "bayou", "the radio station is saved")
	loaded.settings.radio = "no_such_station"
	loaded.save_game()
	var again := fresh()
	again.load_game()
	check(again.settings.radio == "", "an unknown station is switched off")
	for each in [state, loaded, again]:
		each.free()
	_cleanup()
	# The radio sits on the bench clear of the souvenir spots.
	var room_script = load("res://scripts/garage_room.gd")
	for spot in room_script.souvenir_spots():
		check(not spot.intersects(room_script.RADIO), "a souvenir spot is clear of the radio")


# --- Fishing and the night sky -------------------------------------------------

func test_fishing() -> void:
	# Every fish has a shape, colours, sizes and somewhere to live, and every
	# water has at least two kinds to catch.
	var seen := {}
	var regions := {}
	for trip in Route.TRIPS:
		for stop in trip.stops:
			regions[stop.region] = true
	for fish in Fishing.all():
		check(not seen.has(fish.id), "fish %s is listed once" % fish.id)
		seen[fish.id] = true
		check(Fishing.FISH_SHAPES.has(fish.shape), "%s's shape" % fish.id)
		check(fish.colours.size() == 3 and fish.rarity in [1, 2, 3], "%s's colours and rarity" % fish.id)
		check(fish.sizes[0] > 0 and fish.sizes[0] < fish.sizes[1], "%s's sizes" % fish.id)
		for region in fish.regions:
			check(Fishing.water(region) != "", "%s lives in %s, which has water" % [fish.id, region])
	for shape in Fishing.FISH_SHAPES.values():
		for row in shape:
			check(row.length() == shape[0].length(), "a fish shape's rows are all as wide")
	for region in Fishing.WATERS:
		check(regions.has(region), "%s is a region on a trip" % region)
		check(Fishing.here(region).size() >= 2, "%s has at least two kinds of fish" % region)
	check(Fishing.water("deathvalley") == "" and Fishing.here("deathvalley").is_empty(), "no fishing in Death Valley")
	# Picking: only fish from there, a size in range, rare ones now and then.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var counts := {}
	for i in 2000:
		var catch := Fishing.pick("keys", rng)
		check("keys" in catch.fish.regions, "a fish from the Keys")
		check(catch.inches >= catch.fish.sizes[0] and catch.inches <= catch.fish.sizes[1], "a size in range")
		counts[catch.fish.rarity] = counts.get(catch.fish.rarity, 0) + 1
	check(counts.get(1, 0) > counts.get(3, 0) and counts.get(3, 0) > 0, "common fish bite more than rare: %s" % [counts])
	check(Fishing.pick("deathvalley", rng).is_empty(), "nothing on the line without water")
	# A line: cast, wait, bite, hook, reel, caught.
	var line := Fishing.Line.new("plains", rng)
	check(line.update(Fishing.CAST_TIME) == "landed" and line.phase == "wait", "the bobber lands")
	check(line.hook() == "early" and line.phase == "wait", "clicking too soon puts the fish off")
	var event := ""
	for i in 200:
		event = line.update(0.1)
		if event != "":
			break
	check(event == "bite" and not line.catch.is_empty(), "a bite, with a fish on")
	line.update(0.2)
	check(line.dip() > 0.9, "the bobber goes under")
	check(line.hook() == "hooked" and line.phase == "reel", "hooked")
	check(line.update(Fishing.REEL_TIME) == "caught" and line.result == "caught", "landed")
	# Missing every bite: they stop biting.
	line = Fishing.Line.new("plains", rng)
	var misses := 0
	for i in 2000:
		event = line.update(0.1)
		if event == "missed":
			misses += 1
		if event == "gone":
			break
	check(event == "gone" and misses == Fishing.MAX_MISSES - 1, "they stop biting after %d misses" % Fishing.MAX_MISSES)
	# The log: the first of a kind gives feet, a bigger one is a record, and
	# it's all saved.
	_cleanup()
	var state := fresh()
	for id in ["fish_1", "fish_10", "fish_all"]:
		state.achievements.erase(id)
	var feet: int = state.feet
	var how: Dictionary = state.land_fish("bluegill", 6)
	check(how.first and not how.record, "the first bluegill")
	check(state.feet == feet + Fishing.FIRST_CATCH_FEET + 1000, "first catch and Gone Fishin' feet: %d" % (state.feet - feet))
	check(state.achievements.has("fish_1"), "Gone Fishin'")
	how = state.land_fish("bluegill", 9)
	check(not how.first and how.record and state.fish_caught.bluegill.best == 9, "a bigger one is the biggest yet")
	how = state.land_fish("bluegill", 5)
	check(not how.record and state.fish_caught.bluegill.times == 3, "a small one isn't a record")
	check(state.land_fish("goldfish", 3).first == false and not state.fish_caught.has("goldfish"), "no such fish")
	for fish in Fishing.all().slice(0, 10):
		state.land_fish(fish.id, fish.sizes[0])
	check(state.achievements.has("fish_10") and state.owns("paint_bassboat"), "Tackle Box gives its paint")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.fish_caught.size() == state.fish_caught.size() and loaded.fish_caught.bluegill.best == 9,
			"the fish log is saved")
	state.free()
	loaded.free()


func test_night_sky() -> void:
	# The moon: full on 25 January 2024 (17:54 UTC), new on 11 January 2024.
	var full := Time.get_unix_time_from_datetime_string("2024-01-25T17:54:00")
	check(NightSky.is_full(NightSky.moon_phase(full)), "full moon: %s" % NightSky.moon_phase(full))
	check(NightSky.lit(NightSky.moon_phase(full)) > 0.98, "a full moon's all lit")
	var new_moon := Time.get_unix_time_from_datetime_string("2024-01-11T11:57:00")
	check(NightSky.moon_phase(new_moon) < 0.01 or NightSky.moon_phase(new_moon) > 0.99, "new moon")
	check(NightSky.days_to_full(new_moon) in [14, 15], "a fortnight from new to full")
	check(NightSky.days_to_full(full) == 0, "full now")
	# Meteor showers on their dates, across the turn of the year too.
	check(NightSky.shower_on({year = 2026, month = 8, day = 12}).get("id") == "perseids", "the Perseids")
	check(NightSky.shower_on({year = 2026, month = 8, day = 14}).get("id") == "perseids", "the Perseids go on a day or two")
	check(NightSky.shower_on({year = 2026, month = 8, day = 20}).is_empty(), "not a week later")
	check(NightSky.shower_on({year = 2027, month = 1, day = 2}).get("id") == "quadrantids", "the Quadrantids, at New Year")
	check(NightSky.shower_on({year = 2026, month = 12, day = 14}).get("id") == "geminids", "the Geminids")
	var coming := NightSky.coming_showers({year = 2026, month = 12, day = 20})
	check(coming[0].shower.id == "quadrantids" and coming[0].year == 2027 and coming[0].days == 14,
			"after the Geminids, the Quadrantids: %s" % [coming[0]])
	check(NightSky.sky_entries().size() == NightSky.SHOWERS.size() + 12 + 1, "the whole sky log")
	# Shooting stars: more in a shower, in the sky above the road, and
	# clickable round their head.
	check(NightSky.star_chance(1.0, true, false) > NightSky.star_chance(1.0, false, false), "more in a shower")
	check(NightSky.star_chance(1.0, false, true) > NightSky.star_chance(1.0, false, false), "more by the campfire")
	check(not NightSky.starry(0.9, "rain") and NightSky.starry(0.9, "clear") and not NightSky.starry(0.2, "clear"),
			"stars on clear dark nights")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 50:
		var star := NightSky.new_star(112.0, 46.0, rng)
		check(star.from.y < 46.0 and star.from.y >= 2.0, "a star in the sky")
		check(NightSky.star_box(star).has_point(NightSky.star_head(star)), "click a star's head")
	# Wishes and the log.
	_cleanup()
	var state := fresh()
	for id in ["wishes_1", "wishes_25", "sky_5", "sky_all"]:
		state.achievements.erase(id)
	var boost: int = state.boost_keys
	var wish: String = state.make_wish()
	check(wish in NightSky.WISHES and state.boost_keys == boost + NightSky.WISH_KEYS, "a wish doubles some keys")
	check(state.stats.wishes == 1 and state.achievements.has("wishes_1"), "Wish Upon a Star")
	check(state.see_sky("aurora") and not state.see_sky("aurora"), "the northern lights, logged once")
	check(not state.see_sky("comet"), "only things in the log")
	for month in [1, 2, 3, 4]:
		state.see_sky("moon:%d" % month)
	check(state.achievements.has("sky_5"), "Stargazer")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.sky_log.size() == 5 and loaded.stats.wishes == 1, "the sky log and wishes are saved")
	state.free()
	loaded.free()


func test_little_things_settings() -> void:
	_cleanup()
	var state := fresh()
	for key in ["sky_show", "kites", "beachcombing", "fireflies", "stands", "road_games"]:
		check(state.settings.get(key) == true, "%s on to start with" % key)
	# Bingo squares go with what's turned off (the real GameState is what Bingo reads).
	var gs = root.get_node("GameState")
	var had: Dictionary = gs.settings.duplicate()
	var before: Array = Bingo.candidates(["gulf", "plains"], ["TX", "LA"], true, true).dos
	check("do:shell" in before and "do:kite" in before and "do:ispy" in before, "all the squares on")
	for key in Bingo.OFF_WITH:
		gs.settings[key] = false
	var after: Array = Bingo.candidates(["gulf", "plains"], ["TX", "LA"], true, true).dos
	for key in Bingo.OFF_WITH:
		for square in Bingo.OFF_WITH[key]:
			check(square not in after, "%s goes with %s" % [square, key])
	gs.settings = had
	# No car washes, no dirt.
	state.dirt = 0.5
	state.set_setting("stands", false)
	check(state.dirt == 0.0, "dirt washed off with the stands")
	state._get_dirty(100000)
	check(state.dirt == 0.0, "and none gathers")
	state.free()
	_cleanup()


func test_collection_sections() -> void:
	var garage: GDScript = load("res://scripts/garage.gd")
	var sections: Array = garage.get_script_constant_map().COLLECTION_SECTIONS
	var last: int = garage.get_script_constant_map().SHELLS_PAGE
	var seen := {}
	for section in sections:
		check(section[1].size() >= 2 and section[1].size() <= 6, "%s is a handy size" % section[0])
		for i in section[1]:
			check(not seen.has(i), "page %d in one section" % i)
			seen[i] = true
	for i in last + 1:
		check(seen.has(i), "page %d has a section" % i)


func test_seashells() -> void:
	for id in Seashells.SHELLS:
		var shell: Dictionary = Seashells.SHELLS[id]
		var width: int = shell.art[0].length()
		for row in shell.art:
			check(row.length() == width, "%s's picture is square" % id)
			for key in row:
				check(key == "." or shell.colors.has(key), "%s's colours: %s" % [id, key])
		for region in shell.regions:
			check(Scenery.REGIONS.has(region), "%s washes up in a real region: %s" % [id, region])
		check(shell.weight > 0 and shell.fact != "" and shell.where != "", "%s is whole" % id)
	check(Seashells.pick("desert", 12345) == "" and "desert" not in Seashells.regions(), "no shells in the desert")
	# Every shell turns up somewhere, and the junonia is rare.
	var seen := {}
	var junonias := 0
	for n in 4000:
		for region in Seashells.regions():
			var id := Seashells.pick(region, Seashells.roll(n, region))
			check(id != "" and region in Seashells.SHELLS[id].regions, "a shell from %s" % region)
			seen[id] = true
			if region == "gulf" and id == "junonia":
				junonias += 1
	check(seen.size() == Seashells.SHELLS.size(), "every shell can wash up")
	check(junonias > 20 and junonias < 200, "junonias are rare (%d in 4000)" % junonias)
	_cleanup()
	var state := fresh()
	var feet: int = state.feet
	check(state.pick_shell("scallop") > 0 and state.feet > feet, "feet for a new shell")
	state.pick_shell("scallop")
	check(state.shell_box.scallop.times == 2 and state.stat_value("shells") == 2 and state.stat_value("shell_kinds") == 1,
			"counted")
	check(state.pick_shell("nope") == 0, "only real shells")
	state.pick_shell("junonia")
	check(state.stat_value("junonia") == 1 and state.achievements.has("junonia"), "in the paper")
	state.save_game()
	state.free()
	state = fresh()
	state.load_game()
	check(state.shell_box.has("junonia") and state.shell_box.scallop.times == 2, "shells saved")
	state.free()
	_cleanup()


func test_kites() -> void:
	var ids := {}
	for kite in Kites.KITES:
		check(not ids.has(kite.id), "one kite per id: %s" % kite.id)
		ids[kite.id] = true
		check(kite.colors.size() == 2 and kite.tail in ["", "bows", "ribbons", "dragon"], "a whole kite: %s" % kite.id)
	check(not Kites.find(Kites.FIRST).is_empty(), "the first kite is real")
	for region in Kites.WINDY:
		check(Scenery.REGIONS.has(region), "wind in a real region: %s" % region)
	# Breezy only by day in fair weather, and some days more than others.
	var date := {year = 2026, month = 6, day = 1}
	check(not Kites.breezy("plains", 13.0, date, "rain") and not Kites.breezy("plains", 1.0, date, "clear"),
			"no kites at night or in the rain")
	var windy := 0
	var calm := 0
	for day in range(1, 29):
		for spell in [9.0, 12.0, 15.0]:
			date.day = day
			windy += int(Kites.breezy("prairie", spell, date, "clear"))
			calm += int(Kites.breezy("rockies", spell, date, "clear"))
	check(windy > calm and windy > 20 and calm > 3 and windy < 70, "windier on the prairie (%d to %d)" % [windy, calm])
	_cleanup()
	var state := fresh()
	check(state.kites.has(Kites.FIRST) and state.kite == Kites.FIRST, "everyone starts with a kite")
	check(not state.choose_kite("dragon"), "can't fly a kite you haven't got")
	var feet: int = state.feet
	check(state.catch_stray("dragon") > 0 and state.kites.has("dragon") and state.feet > feet, "a stray caught is yours")
	check(state.catch_stray("dragon") > 0 and state.stat_value("strays") == 2, "and another for feet")
	check(state.catch_stray("nope") == 0, "only real kites")
	check(state.choose_kite("dragon") and state.kite == "dragon", "fly the dragon")
	state.kite_trick()
	check(state.stat_value("kite_tricks") == 1 and state.stat_value("kites") == 2, "counted")
	check(not Kites.strays(state.kites).has("dragon") and Kites.strays(state.kites).size() == Kites.KITES.size() - 2,
			"strays are kites you haven't got")
	state.save_game()
	state.free()
	state = fresh()
	state.load_game()
	check(state.kites.has("dragon") and state.kite == "dragon" and state.kites.has(Kites.FIRST), "kites saved")
	var all := {}
	for kite in Kites.KITES:
		all[kite.id] = true
	check(Kites.strays(all).size() == Kites.KITES.size(), "with every kite, any can blow by")
	state.free()
	_cleanup()


func test_firefly_jar() -> void:
	for region in FireflyJar.REGIONS:
		check(Scenery.REGIONS.has(region), "fireflies in a real region: %s" % region)
	check(FireflyJar.out("blueridge", 7) and not FireflyJar.out("blueridge", 12) and not FireflyJar.out("desert", 7),
			"summer, and the right places")
	_cleanup()
	var state := fresh()
	for i in 3:
		state.catch_firefly()
	var feet: int = state.feet
	check(state.release_jar() > 0 and state.feet > feet, "feet for a full jar")
	check(state.stat_value("fireflies") == 3 and state.stat_value("jars") == 1, "counted")
	state.free()
	_cleanup()


func test_marshmallows() -> void:
	check(Marshmallows.stage(0.0) == "raw" and Marshmallows.stage(Marshmallows.WARM) == "raw", "raw")
	check(Marshmallows.stage(0.6) == "golden" and Marshmallows.stage(0.8) == "toasty" and Marshmallows.stage(1.2) == "burnt",
			"golden, toasty, burnt")
	for stage in ["raw", "golden", "toasty", "burnt"]:
		check(Marshmallows.SAY.has(stage) and Marshmallows.SAY[stage].size() >= 3, "something to say when %s" % stage)
	check(Marshmallows.colour(0.0).get_luminance() > Marshmallows.colour(0.6).get_luminance()
			and Marshmallows.colour(0.6).get_luminance() > Marshmallows.colour(1.0).get_luminance(), "darker as it toasts")
	# The golden window: long enough to catch, at the fastest toasting.
	var window := (Marshmallows.TOASTY - Marshmallows.GOLDEN) / Marshmallows.RATE.y
	check(window > 1.5 and window < 4.0, "a fair golden window (%.1f s)" % window)
	_cleanup()
	var state := fresh()
	var feet: int = state.feet
	check(state.roast_marshmallow("golden") > 0 and state.feet > feet, "a s'more's worth of feet")
	state.roast_marshmallow("golden")
	check(state.stats.roast_streak == 2 and state.stats.roast_best == 2, "a streak")
	check(state.roast_marshmallow("burnt") == 0 and state.stats.roast_streak == 0 and state.stats.burnt == 1, "burnt ends it")
	state.roast_marshmallow("raw")
	check(state.stats.marshmallows == 4 and state.stat_value("smores") == 2 and state.stat_value("roast_best") == 2, "counted")
	check(state.roast_marshmallow("nonsense") == 0 and state.stats.marshmallows == 4, "no made-up stages")
	state.free()
	_cleanup()


func test_rainbows() -> void:
	var kinds := {}
	var days_with := 0
	for month in range(1, 13):
		for day in range(1, 29, 3):
			var date := {year = 2026, month = month, day = day}
			var any := false
			for quarter in 96:
				var at := quarter / 4.0
				var kind := Rainbows.now("cascades", at, date, 0.5)
				if kind == "":
					continue
				any = true
				kinds[kind] = true
				var dark := Scenery.darkness(at)
				check(dark < Rainbows.DAY if kind != "moonbow" else dark > Rainbows.NIGHT, "%s at the right time of day" % kind)
				check(Scenery.weather("cascades", at, date) in Rainbows.DRY or kind != "moonbow", "moonbows after the rain")
			if any:
				days_with += 1
	check(days_with > 6 and days_with < 100, "rainbows some days in the rainy northwest (%d of 108)" % days_with)
	check(kinds.has("rainbow") and kinds.has("double"), "rainbows and doubles: %s" % [kinds.keys()])
	for quarter in 96:
		check(Rainbows.now("cascades", quarter / 4.0, {year = 2026, month = 7, day = 1}, 0.0) != "moonbow", "no moonbow without a moon")
	check(Rainbows.key(13.5, {year = 2026, month = 3, day = 4}) == Rainbows.key(15.9, {year = 2026, month = 3, day = 4})
			and Rainbows.key(13.5, {year = 2026, month = 3, day = 4}) != Rainbows.key(16.1, {year = 2026, month = 3, day = 4}),
			"one rainbow a spell")
	check(Rainbows.pot_at(44.0).x < Buddy.ART_SIZE.x - 18.0, "the pot's clear of the faded edge")
	_cleanup()
	var state := fresh()
	var cash: int = state.road_cash
	check(state.find_pot("double", "2026-03-04 3") == Rainbows.GOLD.double and state.road_cash == cash + Rainbows.GOLD.double,
			"a pot of gold")
	check(state.find_pot("double", "2026-03-04 3") == 0, "only once a rainbow")
	check(state.find_pot("moonbow", "2026-03-05 1") == Rainbows.GOLD.moonbow, "and the next one")
	check(state.stat_value("rainbows") == 2 and state.stat_value("doubles") == 1 and state.stat_value("moonbows") == 1, "counted")
	state.save_game()
	state.free()
	state = fresh()
	state.load_game()
	check(state.rainbow_key == "2026-03-05 1", "kept after a restart")
	state.free()
	_cleanup()


func test_clouds() -> void:
	for id in Clouds.SHAPES:
		var shape: Dictionary = Clouds.SHAPES[id]
		var wide: int = shape.art[0].length()
		check((shape.name as String).begins_with("a ") or (shape.name as String).begins_with("an "), "%s's name" % id)
		check(Clouds.art_size(shape.art).x <= 30 and shape.art.size() <= 14, "%s fits in the sky" % id)
		for row in shape.art:
			check(row.length() == wide and row.replace("#", "").replace(".", "") == "", "%s's rows" % id)
	for seed in 50:
		var art := Clouds.puff(seed)
		check(art.size() >= 5 and art[0].length() >= 12 and "#" in art[art.size() - 1], "puff %d has a flat bottom" % seed)
	check(Clouds.puff(7) == Clouds.puff(7), "the same puff for the same seed")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var seen := {}
	for id in Clouds.SHAPES:
		if id != "whale":
			seen[id] = {}
	var whales := 0
	for i in 600:
		if Clouds.pick_shape(rng, seen) == "whale":
			whales += 1
	check(whales > 600 * 3 / (Clouds.SHAPES.size() + 2) / 2, "unspotted shapes come up more (%d)" % whales)
	_cleanup()
	var state := fresh()
	var feet: int = state.feet
	check(state.spot_cloud("duck") > 0 and state.feet > feet, "feet for a new shape")
	check(state.spot_cloud("duck") == 0 and state.cloud_shapes.duck.times == 2, "seen again")
	check(state.spot_cloud("nonsense") == 0 and state.stat_value("clouds") == 1, "counted")
	state.save_game()
	state.free()
	state = fresh()
	state.load_game()
	check(state.cloud_shapes.has("duck"), "kept after a restart")
	state.free()
	_cleanup()


func test_drive_in() -> void:
	var ids := {}
	var scenes := {}
	for film in DriveIn.FILMS:
		check(not ids.has(film.id), "%s once" % film.id)
		ids[film.id] = true
		scenes[film.scene] = true
		check(film.stars >= 1 and film.stars <= 5 and film.review != "" and film.title != "", "%s has a review" % film.id)
	check(scenes.size() == DriveIn.FILMS.size(), "a scene for every film")
	check(DriveIn.part(0.0) == "title" and DriveIn.part(DriveIn.TITLE_TIME + 1.0) == "scene"
			and DriveIn.part(DriveIn.RUN - 0.1) == "end", "title, picture, THE END")
	check(DriveIn.SCREEN.end.x <= Buddy.ART_SIZE.x - 18.0 and DriveIn.SCREEN.position.x >= 18.0, "the screen's clear of the faded edges")
	var drive_ins := 0
	for slot in 6000:
		if DriveIn.has_drive_in(slot, "plains"):
			drive_ins += 1
	check(drive_ins > 10 and drive_ins < 50, "a drive-in now and then (%d)" % drive_ins)
	var seen := {}
	for film in DriveIn.FILMS:
		if film.id != "blob":
			seen[film.id] = {}
	check(DriveIn.showing(7, "plains", seen).id == "blob", "a film you haven't seen")
	seen.blob = {}
	check(not DriveIn.showing(7, "plains", seen).is_empty(), "a rerun when you've seen them all")
	_cleanup()
	var state := fresh()
	state.road_cash = DriveIn.TICKET_CASH - 1
	check(not state.buy_ticket() and state.road_cash == DriveIn.TICKET_CASH - 1, "no ticket without the Road Cash")
	state.road_cash = DriveIn.TICKET_CASH
	check(state.buy_ticket() and state.road_cash == 0, "a ticket")
	var feet: int = state.feet
	check(state.see_film("moobeam") > 0 and state.feet > feet, "feet for a new film")
	feet = state.feet
	check(state.see_film("moobeam") == 0 and state.feet == feet and state.stubs.moobeam.times == 2, "a rerun")
	check(state.see_film("nonsense") == 0 and state.stat_value("stubs") == 1, "counted")
	state.save_game()
	state.free()
	state = fresh()
	state.load_game()
	check(state.stubs.has("moobeam") and state.stubs.moobeam.times == 2, "kept after a restart")
	state.free()
	_cleanup()


func test_car_wash() -> void:
	for region in CarWash.DUSTY:
		check(Scenery.REGIONS.has(region), "dusty %s is a real region" % region)
	check(is_equal_approx(CarWash.dirt_for(CarWash.DIRT_FEET, "forest"), 1.0), "filthy after DIRT_FEET")
	check(is_equal_approx(CarWash.dirt_for(CarWash.DIRT_FEET, "desert"), 2.0), "twice as fast in the desert")
	check(CarWash.shine_keys(1.0) == CarWash.SHINE_KEYS and CarWash.shine_keys(0.0) == 0, "more shine for more dirt")
	var washes := 0
	for slot in 6000:
		if CarWash.has_wash(slot, "plains"):
			washes += 1
			check(not YardSale.has_sale(slot, "plains") and not YardSale.has_sale(slot + 1, "plains"),
					"not on top of a yard sale")
	check(washes > 8 and washes < 50, "a car wash now and then (%d)" % washes)
	for c in "WASH ME CAR":
		check(c == " " or CarWash.GLYPHS.has(c), "the font has %s" % c)
	check(CarWash.writing_size("WASH ME") == Vector2i(25, 5), "WASH ME's size")
	var car: Texture2D = load("res://art/vehicles/car_front0_paint.png") if ResourceLoader.exists(
			"res://art/vehicles/car_front0_paint.png") else null
	if car:
		check(CarWash.writing_for(car) != "", "something fits on the car")
		var specks := 0
		for level in range(1, CarWash.LEVELS + 1):
			var image := CarWash.specks(car, level).get_image()
			for y in image.get_height():
				for x in image.get_width():
					if image.get_pixel(x, y).a > 0.0:
						specks += 1
		check(specks > 50, "dust on the car (%d specks)" % specks)
	_cleanup()
	var state := fresh()
	state.dirt = 0.0
	state.add_feet(int(CarWash.DIRT_FEET / 4.0))
	check(state.dirt > 0.2 and state.dirt < 0.6, "dusty after a bit (%.2f)" % state.dirt)
	state.add_feet(int(CarWash.DIRT_FEET * 3.0))
	check(state.dirt == 1.0 and state.stats.filthy == 1, "filthy, and counted")
	state.rinse(0.9, CarWash.RAIN_FLOOR)
	check(state.dirt == CarWash.RAIN_FLOOR, "rain only gets you so clean")
	state.dirt = 1.0
	state.road_cash = CarWash.WASH_CASH - 1
	check(state.wash() == -1 and state.dirt == 1.0, "no wash without the Road Cash")
	state.road_cash = CarWash.WASH_CASH + 2
	var boost: int = state.boost_keys
	check(state.wash() == CarWash.SHINE_KEYS and state.dirt == 0.0 and state.road_cash == 2, "washed")
	check(state.boost_keys == boost + CarWash.SHINE_KEYS and state.stat_value("washes") == 1, "the shine bonus")
	state.dirt = 0.4
	state.save_game()
	state.free()
	state = fresh()
	state.load_game()
	check(is_equal_approx(state.dirt, 0.4), "dirt kept after a restart")
	state.free()
	_cleanup()


func test_yard_sales() -> void:
	var ids := {}
	for trinket in YardSale.TRINKETS:
		check(not ids.has(trinket.id), "%s once" % trinket.id)
		ids[trinket.id] = true
		check(trinket.price > 0 and trinket.price <= 60 and trinket.about != "", "%s has a price and a word" % trinket.id)
		var wide: int = trinket.art[0].length()
		for row in trinket.art:
			check(row.length() == wide, "%s's rows line up" % trinket.id)
			for c in row:
				check(c == "." or c == "k" or trinket.colours.has(c), "%s's colour %s is known" % [trinket.id, c])
		check(YardSale.art_size(trinket).x <= 12 and YardSale.art_size(trinket).y <= 12, "%s fits the shelf" % trinket.id)
	var sales := 0
	for slot in 6000:
		if YardSale.has_sale(slot, "plains"):
			sales += 1
	check(sales > 6 and sales < 40, "a yard sale now and then (%d)" % sales)
	var owned := {}
	for trinket in YardSale.TRINKETS:
		if trinket.id != "duck":
			owned[trinket.id] = {}
	check(YardSale.offer(3, "plains", owned).id == "duck", "always something you haven't got")
	owned.duck = {}
	check(YardSale.offer(3, "plains", owned).is_empty(), "nothing when you've got them all")
	_cleanup()
	var state := fresh()
	var duck := YardSale.find("duck")
	state.road_cash = duck.price - 1
	check(not state.buy_trinket("duck") and state.trinkets.is_empty(), "not without the Road Cash")
	state.road_cash = duck.price + 5
	check(state.buy_trinket("duck") and state.road_cash == 5 and state.trinkets.has("duck"), "bought")
	check(not state.buy_trinket("duck") and state.road_cash == 5, "not twice")
	check(not state.buy_trinket("nonsense"), "no made-up things")
	check(state.stat_value("trinkets") == 1, "counted")
	state.save_game()
	state.free()
	state = fresh()
	state.load_game()
	check(state.trinkets.has("duck") and state.trinkets.duck.price == duck.price, "kept after a restart")
	state.free()
	_cleanup()


func test_state_quiz() -> void:
	for code in Plates.codes():
		check(code == "DC" or StateQuiz.CAPITALS.has(code), "a capital for %s" % code)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var kinds := {}
	for code in Plates.codes():
		for i in 12:
			var q := StateQuiz.question(code, rng)
			kinds[q.kind] = true
			check(q.answers.size() == 3 and q.answers[q.right] == q.answer, "%s: the right answer is there" % code)
			check(q.answers[0] != q.answers[1] and q.answers[1] != q.answers[2] and q.answers[0] != q.answers[2],
					"%s: three different answers" % code)
			match q.kind:
				"capital":
					check(q.answer == StateQuiz.CAPITALS[code], "%s's capital" % code)
				"town":
					check(q.answer in StateQuiz.towns_in(code), "%s's town" % code)
					for other in q.answers:
						check(other == q.answer or other not in StateQuiz.towns_in(code), "%s: only one is there" % code)
				"slogan":
					check(q.answer == Plates.find(code).nickname, "%s's slogan" % code)
			check(Plates.find(code).name not in q.answers or q.kind == "slogan", "%s: the name gives nothing away" % code)
	check(kinds.size() == 3, "three kinds of question")
	for i in 30:
		check(StateQuiz.question("IL", rng, "Chicago").get("answer", "") != "Chicago", "not the town you're in")
	check(StateQuiz.question("ZZ", rng).is_empty(), "no made-up places")
	var firsts := {}
	for i in 60:
		firsts[StateQuiz.question("KS", rng).right] = true
	check(firsts.size() == 3, "the right answer isn't always in the same place")
	check(StateQuiz.reward_keys(0) == StateQuiz.RIGHT_KEYS and StateQuiz.reward_keys(10) == StateQuiz.reward_keys(4),
			"a bit more on a streak, up to a cap")
	_cleanup()
	var state := fresh()
	var feet: int = state.feet
	var first: int = state.answer_quiz(true)
	var second: int = state.answer_quiz(true)
	check(first > 0 and second > first and state.feet == feet + first + second, "right answers, on a streak")
	check(state.answer_quiz(false) == 0 and state.stats.quiz_streak == 0 and state.stats.quiz_best == 2, "a wrong one ends it")
	check(state.stat_value("quiz_right") == 2, "counted")
	state.free()
	_cleanup()


func test_i_spy() -> void:
	var colours := ["", "red", "blue", "yellow", "green", "white", "orange", "purple", "grey", "brown", "pink", "black"]
	var every := {}
	for region in Scenery.REGIONS:
		for prop in Scenery.REGIONS[region]:
			every[prop] = true
	for holiday in Scenery.HOLIDAY_PROPS:
		every[Scenery.HOLIDAY_PROPS[holiday]] = true
	for prop in ["wildflowers", "maple", "fair"]:
		every[prop] = true
	for prop in every:
		check(ISpy.PROPS.has(prop), "I Spy knows the %s" % prop)
	for prop in ISpy.PROPS:
		check(ISpy.PROPS[prop][0] != "" and ISpy.PROPS[prop][1] in colours, "%s has a name and a colour" % prop)
	for colour in ISpy.CAR_COLOURS:
		check(colour in colours, "a car colour: %s" % colour)
	var windmill := ISpy.prop_thing("windmill", Rect2(10, 10, 5, 10))
	var barn := ISpy.prop_thing("barn", Rect2(30, 10, 8, 8))
	var red_car := ISpy.car_thing("sedan", 0, Rect2(50, 30, 10, 4))
	var deer := ISpy.critter_thing(Wildlife.find("deer"), Rect2(70, 30, 7, 6))
	check(deer.name == "deer" and red_car.name == "car" and red_car.colour == "red", "names and colours")
	var by_w := {by = "letter", value = "W"}
	var red := {by = "colour", value = "red"}
	check(ISpy.fits(by_w, windmill) and not ISpy.fits(by_w, barn), "beginning with W")
	check(ISpy.fits(red, barn) and ISpy.fits(red, red_car) and not ISpy.fits(red, windmill), "anything red counts")
	check(ISpy.clue_text(by_w) == "something beginning with W" and ISpy.clue_text(red) == "something red", "the clues")
	check(ISpy.a("elk") == "an elk" and ISpy.a("barn") == "a barn" and ISpy.a("RV") == "an RV" and ISpy.a("grass") == "some grass", "a and an")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var by_colour := 0
	for i in 200:
		var clue := ISpy.clue_for(barn, rng)
		check(ISpy.fits(clue, barn), "the clue fits what was spied")
		if clue.by == "colour":
			by_colour += 1
	check(by_colour > 60 and by_colour < 140, "colours about half the time (%d)" % by_colour)
	check(ISpy.clue_for(windmill, rng).by == "letter", "by its letter when it has no plain colour")
	_cleanup()
	var state := fresh()
	var feet: int = state.feet
	var won: int = state.win_ispy()
	check(won > 0 and state.feet == feet + won and state.stat_value("ispy") == 1, "a win")
	state.free()
	_cleanup()


func test_banner_planes() -> void:
	var context := {you = "Sam", buddy = "Biscuit", next = "Amarillo", miles = 212, goal_left = 1250, bingo_left = 1,
			rider = "Grandma Bea", holiday = "Happy holidays!"}
	var said := BannerPlanes.messages(context)
	for line in ["GO SAM GO!", "BISCUIT + SAM ROAD TRIP", "AMARILLO: 212 MILES", "1,250 KEYS TO TODAY'S GOAL",
			"BINGO: ONE TO GO!", "WELCOME ABOARD, GRANDMA BEA!", "HAPPY HOLIDAYS!"]:
		check(line in said, "the banner might say %s" % line)
	for line in said:
		check(line == line.to_upper(), "banners are in capitals: %s" % line)
	var plain := BannerPlanes.messages({})
	check(plain == BannerPlanes.ADS, "just the ads with nothing else to say")
	check("GOAL MET TODAY. NICE!" in BannerPlanes.messages({goal_left = 0}), "the goal met")
	check("AMARILLO: 1 MILE" in BannerPlanes.messages({next = "Amarillo", miles = 1}), "one mile")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var own := 0
	var kinds := {}
	for i in 1000:
		if BannerPlanes.pick(context, rng) not in BannerPlanes.ADS:
			own += 1
		kinds[BannerPlanes.package_kind(rng)] = true
	check(own > 700, "mostly about your trip (%d of 1000)" % own)
	check(kinds.keys().size() == 3, "feet, cash and tailwinds in the packages")
	check(BannerPlanes.package_box(Vector2(50, 40), 0.0).has_point(Vector2(50, 37)), "click the crate to catch it")
	# Catching one.
	_cleanup()
	var state := fresh()
	var feet: int = state.feet
	var cash: int = state.road_cash
	check(state.open_package("feet") > 0 and state.feet > feet, "a shortcut")
	check(state.open_package("cash") == BannerPlanes.PACKAGE_CASH and state.road_cash == cash + BannerPlanes.PACKAGE_CASH,
			"Road Cash")
	var boost: int = state.boost_keys
	check(state.open_package("boost") == BannerPlanes.BOOST_KEYS and state.boost_keys == boost + BannerPlanes.BOOST_KEYS,
			"a tailwind")
	check(state.open_package("socks") == 0, "nothing made up")
	check(state.stat_value("packages") == 3, "counted")
	state.free()
	_cleanup()


func test_hitchhikers() -> void:
	var ids := {}
	for person in Hitchhikers.PEOPLE:
		check(not ids.has(person.id), "one %s" % person.id)
		ids[person.id] = true
		check(person.name != "" and person.about != "" and person.thanks != "" and person.chat.size() >= 3, "%s talks" % person.id)
		check("%s" in person.hello, "%s says where they're going" % person.id)
		for region in person.regions:
			check(Scenery.REGIONS.has(region), "%s hitches in a real place: %s" % [person.id, region])
		for gear in person.gear:
			check(Hitchhikers.GEAR.has(gear), "%s's %s" % [person.id, gear])
			for row in Hitchhikers.GEAR[gear]:
				check(row.length() == Hitchhikers.STAND[0].length(), "%s fits" % gear)
				for c in row:
					check(c in ".hk" or person.colours.has(c), "%s has a colour for %s's %s" % [person.id, gear, c])
		for c in "shcpb":
			check(person.colours.has(c), "%s has %s" % [person.id, c])
	for region in Scenery.REGIONS:
		check(not Hitchhikers.for_region(region, false).is_empty(), "someone hitches in %s" % region)
	check(Hitchhikers.for_region("plains", true).is_empty(), "nobody hitches after dark")
	check(Hitchhikers.for_region("desert", true).map(func(p): return p.id) == ["zib"], "except Zib")
	var found := 0
	var hanks := 0
	for slot in 200000:
		var person := Hitchhikers.at_slot(slot, "prairie", false)
		if not person.is_empty():
			found += 1
			if person.id == "hank":
				hanks += 1
			check(person.regions.is_empty() or "prairie" in person.regions, "only who hitches there")
	check(found > 200000 / Hitchhikers.ONE_IN * 0.8 and found < 200000 / Hitchhikers.ONE_IN * 1.2, "now and then (%d)" % found)
	check(hanks > found / 8, "the locals more often (%d of %d)" % [hanks, found])
	var view := Hitchhikers.in_view("prairie", 0.0, 112.0 * 300.0, 44.0, false, 11.0)
	check(not view.is_empty(), "someone by the road")
	for hitcher in view:
		check(hitcher.at.y + hitcher.size.y == 44.0 - 1.5, "standing on the verge")
		check(Hitchhikers.box(hitcher).has_point(hitcher.at + hitcher.size / 2.0), "clicking them picks them up")
	# Giving a lift.
	_cleanup()
	var state := fresh()
	var heard := []
	state.rider_picked.connect(func(person): heard.append(["in", person.id]))
	state.rider_dropped.connect(func(person, stop, feet): heard.append(["out", person.id, stop.id, feet]))
	check(not state.pick_up("nobody"), "no made-up people")
	check(state.pick_up("jun") and state.rider.id == "jun", "Jun's riding")
	check(not state.pick_up("bea"), "one at a time")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.rider.get("id", "") == "jun", "still riding after a restart")
	loaded.free()
	var feet: int = state.feet
	var stop: Dictionary = state.next_stop()
	state.add_feet(Route.feet_at(stop) - state.trip_at + 10)
	check(state.rider.is_empty(), "dropped off at the next stop")
	check(state.guests.has("jun") and state.guests.jun.times == 1 and state.guests.jun.to == stop.name, "signed the Guestbook")
	check(heard.size() == 2 and heard[1][1] == "jun" and heard[1][3] > 0, "and thanked you: %s" % [heard])
	check(state.feet > feet + heard[1][3] - 1, "with bonus feet")
	check(state.stat_value("guests") == 1, "counted")
	state.drop_rider(stop)
	check(state.guests.jun.times == 1, "no one to drop off")
	state.save_game()
	loaded = fresh()
	loaded.load_game()
	check(loaded.guests.has("jun") and loaded.rider.is_empty(), "the Guestbook is saved")
	state.free()
	loaded.free()
	_cleanup()


func test_bingo() -> void:
	check(Bingo.LINES.size() == 12 and Bingo.LINES.all(func(line): return line.size() == 5), "12 lines of 5")
	var traffic: GDScript = load("res://scripts/traffic.gd")  # loaded late: it needs the autoloads
	check(Bingo.CAR_REGIONS == traffic.MORE, "the cars' regions match the traffic's")
	var route66: Array = Route.find_trip("route66").stops
	var regions := ["plains", "prairie"]
	var card := Bingo.make_card(42, regions, ["IL", "MO"], true, true)
	check(card.size() == 25 and card[Bingo.FREE] == "free", "25 squares, free in the middle")
	check(card == Bingo.make_card(42, regions, ["IL", "MO"], true, true), "the same day, the same card")
	check(card != Bingo.make_card(43, regions, ["IL", "MO"], true, true), "a new day, a new card")
	var seen := {}
	for id in card:
		check(not seen.has(id), "no square twice (%s)" % id)
		seen[id] = true
		check(Bingo.label(id) != "" and Bingo.label(id) != id, "%s has words" % id)
		var bits: PackedStringArray = id.split(":")
		match bits[0]:
			"prop":
				check(regions.any(func(r): return Scenery.REGIONS[r].has(bits[1])), "%s grows by this road" % id)
			"critter":
				check(regions.any(func(r): return r in Wildlife.find(bits[1]).regions), "%s lives here" % id)
			"plate":
				check(bits[1] in ["IL", "MO"], "%s is from along the way" % id)
	check(card.any(func(id): return id.begins_with("do:")), "things to do as well")
	var quiet := Bingo.make_card(42, regions, ["IL"], false, false)
	var noisy := quiet.filter(_is_traffic_or_fix)
	check(noisy.is_empty(), "no cars without traffic, no mishaps when they're off: %s" % [noisy])
	for trip in Route.TRIPS:
		for stop in trip.stops:
			var one := Bingo.make_card(stop.miles, [stop.region], [stop.state], false, false)
			check(one.size() == 25 and Array(one).filter(func(id): return id != "free").size() == 24,
					"a full card even at %s" % stop.id)
	check(Bingo.label("critter:armadillo") == "An armadillo" and Bingo.label("prop:windmill") == "A windmill"
			and Bingo.label("plate:TX") == "A Texas plate" and Bingo.label("colour:0") == "A red car", "what squares say")
	var marked := []
	marked.resize(25)
	marked.fill(false)
	check(Bingo.lines_done(marked).is_empty() and not Bingo.one_away(marked), "an empty card")
	for i in [0, 6, 18, 24]:
		marked[i] = true
	marked[12] = true
	check(Bingo.lines_done(marked) == [[0, 6, 12, 18, 24]], "corner to corner")
	# On today's card.
	_cleanup()
	var state := fresh()
	var won := []
	state.bingo_won.connect(func(lines, feet, blackout): won.append([lines, feet, blackout]))
	var today: Dictionary = state.bingo_card()
	check(today.day == state.today() and today.card.size() == 25 and today.marked.count(true) == 1, "today's card, free marked")
	check(not state.mark_bingo("prop:no_such_thing"), "only what's on the card")
	var row: Array = today.card.slice(0, 5)
	var feet: int = state.feet
	for id in row.slice(0, 4):
		check(state.mark_bingo(id), "marked %s" % id)
	check(not state.mark_bingo(row[0]), "once")
	check(won.is_empty(), "no line yet")
	var before: int = state.feet
	state.mark_bingo(row[4])
	check(won.size() >= 1 and won[0][0] >= 1 and state.stats.bingos >= 1, "BINGO!")
	check(state.feet > before, "worth feet")
	for id in today.card:
		state.mark_bingo(id)
	check(won[-1][2] and state.stats.blackouts == 1, "blackout")
	check(state.stats.bingos == 12, "every line once: %d" % state.stats.bingos)
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.bingo.card == today.card and loaded.bingo.marked.all(func(m): return m), "the card is saved")
	check(loaded.bingo_card().card == today.card, "and kept for the day")
	loaded.bingo.day = "2001-01-01"
	check(loaded.bingo_card().marked.count(true) == 1, "a new card on a new day")
	state.free()
	loaded.free()
	_cleanup()
	# Keys mark their squares.
	var typist := fresh()
	typist.bingo = {day = typist.today(), card = Bingo.make_card(1, ["plains"], ["IL"], false, false), marked = []}
	typist.bingo.card[0] = "do:keys1000"
	typist.bingo.marked = typist.bingo.card.map(func(id): return id == "free")
	typist.add_keys(999)
	check(not typist.bingo.marked[0], "not yet")
	typist.add_keys(5)
	check(typist.bingo.marked[0], "1,000 keys marks it")
	typist.record_pet()
	typist.free()
	_cleanup()


func _is_traffic_or_fix(id: String) -> bool:
	return id.begins_with("car:") or id.begins_with("colour:") or id.begins_with("plate:") or id == "do:fix"


func test_wildlife() -> void:
	var ids := {}
	for kind in Wildlife.KINDS:
		check(not ids.has(kind.id), "one %s" % kind.id)
		ids[kind.id] = true
		check(kind.name != "" and kind.about != "" and Wildlife.WEIGHT.has(kind.rarity), "%s is described" % kind.id)
		for region in kind.regions:
			check(Scenery.REGIONS.has(region), "%s lives in a real place: %s" % [kind.id, region])
		check(Wildlife.where(kind) != "", "%s can be found on a trip" % kind.id)
		var wide := 0
		for row in kind.art:
			wide = maxi(wide, row.length())
			for c in row:
				check(c == "." or (c == "k" and not kind.colours.has("k")) or kind.colours.has(c),
						"%s's picture has its colours (%s)" % [kind.id, c])
		check(Wildlife.art_size(kind) == Vector2(wide, kind.art.size()) * Wildlife.PX, "%s's size" % kind.id)
	for region in Scenery.REGIONS:
		check(not Wildlife.for_region(region, false).is_empty(), "something lives in %s" % region)
	check(Wildlife.legends().size() == 2, "two legends of the road")
	# How often they turn up, and which.
	var counts := {}
	var found := 0
	for slot in 40000:
		var kind := Wildlife.at_slot(slot, "forest", false)
		if not kind.is_empty():
			found += 1
			counts[kind.id] = counts.get(kind.id, 0) + 1
	check(found > 40000 / Wildlife.ONE_IN * 0.8 and found < 40000 / Wildlife.ONE_IN * 1.2, "now and then (%d)" % found)
	check(counts.get("bigfoot", 0) < found * 0.05, "Bigfoot is hardly ever seen (%d of %d)" % [counts.get("bigfoot", 0), found])
	check(not counts.has("owl"), "no owls by day")
	check(counts.keys().all(func(id): return "forest" in Wildlife.find(id).regions), "only what lives there")
	check(Wildlife.at_slot(123, "forest", false) == Wildlife.at_slot(123, "forest", false), "the same one in the same place")
	var owls := 0
	for slot in 40000:
		if Wildlife.at_slot(slot, "forest", true).get("id", "") == "owl":
			owls += 1
	check(owls > 0, "owls at night")
	var view := Wildlife.in_view("plains", 0.0, 112.0 * 40.0, 44.0, false, 11.0)
	check(not view.is_empty(), "animals by the road")
	for critter in view:
		check(critter.at.y + critter.size.y == 44.0 - 2.5, "standing on the verge")
		check(Wildlife.box(critter).has_point(critter.at + critter.size / 2.0), "clicking one spots it")
	# Logging them.
	_cleanup()
	var state := fresh()
	var heard := []
	state.critter_seen.connect(func(kind): heard.append(kind.id))
	var feet: int = state.feet
	check(state.see_critter("bison"), "a new animal")
	check(state.feet == feet + Wildlife.FEET.uncommon, "bonus feet by rarity")
	check(not state.see_critter("bison") and state.feet == feet + Wildlife.FEET.uncommon, "only once")
	check(not state.see_critter("unicorn") and not state.critters.has("unicorn"), "no made-up animals")
	check(heard == ["bison"], "each new one is told")
	state.see_critter("bigfoot")
	check(state.stat_value("critters") == 2 and state.stat_value("legends") == 1, "counted, legends too")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.critters.has("bigfoot") and loaded.critters.size() == 2, "the field guide is saved")
	state.free()
	loaded.free()
	_cleanup()


func test_letters() -> void:
	var context := {you = "Sam", buddy = "Biscuit", place = "Springfield", sight = "", water = "Lake Springfield",
			weather = "rain", season = "summer", hours = 30.0, pet = "Rex", next_place = "St. Louis", next_miles = 98,
			holiday = ""}
	var letter := Letters.write(context, 7)
	check(letter == Letters.write(context, 7), "the same day writes the same letter")
	check(letter.begins_with("Dear Sam,") and letter.ends_with("Biscuit"), "to you, from your buddy: %s" % letter)
	check("Springfield" in letter and "a whole day" in letter, "where and how long")
	check("Lake Springfield" in letter, "by the water there")
	check("Rex" in letter and "St. Louis" in letter and "98" in letter, "the companion and the road ahead")
	check(Letters.WEATHER.rain.any(func(line): return line in letter), "the weather")
	var different := 0
	for seed in 20:
		if Letters.write(context, seed) != letter:
			different += 1
	check(different > 12, "letters vary (%d of 20 differ)" % different)
	var plain := context.duplicate()
	plain.merge({you = "you", pet = "", water = "", sight = "The Gateway Arch", next_place = "", weather = "clear"}, true)
	var other := Letters.write(plain, 3)
	check(other.begins_with("Dear you,") and "The Gateway Arch" in other and not "Rex" in other, "no pet, a sight: %s" % other)
	check(Letters.away_words(3.5) == "a few hours" and Letters.away_words(80.0) == "3 days" and Letters.away_words(500.0) == "ages",
			"how long you were away")
	# Away a while: a letter, the first time you type.
	_cleanup()
	var state := fresh()
	var came := []
	state.letter_arrived.connect(func(l): came.append(l))
	var now := Time.get_unix_time_from_system()
	state.last_active = 0.0
	state.add_keys(1)
	check(came.is_empty(), "no letter the very first time")
	state.last_active = now - 3600.0
	state.add_keys(1)
	check(came.is_empty(), "nor after an hour")
	state.last_active = now - 5.0 * 3600.0
	state.add_keys(1)
	check(came.size() == 1 and state.letters.size() == 1 and state.unread_letters() == 1, "away five hours: a letter")
	check(state.letters[0].day == state.today() and state.letters[0].text.begins_with("Dear "), "dated, and written")
	state.last_active = now - 6.0 * 3600.0
	state.add_keys(1)
	check(came.size() == 1, "one a day")
	var read := []
	state.letters_read.connect(func(): read.append(true))
	state.read_letters()
	check(state.unread_letters() == 0 and read.size() == 1, "read")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.letters.size() == 1 and loaded.letters[0].text == state.letters[0].text and loaded.letters[0].read,
			"letters are saved")
	check(absf(loaded.last_active - state.last_active) < 1.0, "and when you last typed")
	for i in Letters.KEPT + 5:
		loaded.letters.append({day = "2020-01-01", place = "", text = "x", read = true})
	loaded.write_letter(10.0)
	check(loaded.letters.size() == Letters.KEPT and not loaded.letters[-1].read, "the newest are kept")
	state.free()
	loaded.free()
	_cleanup()


func test_birthday() -> void:
	var scenery: GDScript = load("res://scripts/scenery.gd")
	_cleanup()
	var state := fresh()
	state.first_day = ""
	state.settings.paused = false
	state.add_keys(5)
	check(state.first_day == state.today() and scenery.birthday == state.today(), "the first day you type is the birthday")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.first_day == state.first_day, "the birthday is saved")
	# On the day, a present once a year.
	var now: Dictionary = scenery.date_now()
	loaded.first_day = "%d-%02d-%02d" % [now.year - 2, now.month, now.day]
	scenery.birthday = loaded.first_day
	var feet: int = loaded.feet
	check(loaded.birthday_present() == loaded.BIRTHDAY_FEET and loaded.feet == feet + loaded.BIRTHDAY_FEET, "a birthday present")
	check(loaded.birthday_present() == 0, "once a year")
	check(scenery.holiday(now) == "birthday", "and it's a holiday")
	scenery.birthday = ""
	state.free()
	loaded.free()
	_cleanup()


func test_mishaps() -> void:
	var ids := {}
	for kind in Mishaps.KINDS:
		check(not ids.has(kind.id), "one mishap called %s" % kind.id)
		ids[kind.id] = true
		check(not kind.rides.is_empty(), "%s happens to some ride" % kind.id)
		for ride in kind.rides:
			check(not Catalog.find("vehicle", ride).is_empty(), "%s's ride %s is a vehicle" % [kind.id, ride])
		check(kind.start != "" and kind.fix != "", "%s has its lines" % kind.id)
	check(Mishaps.for_ride("spaceship").size() >= 1 and Mishaps.for_ride("nothing").is_empty(), "mishaps by ride")
	var rng := RandomNumberGenerator.new()
	check(Mishaps.pick("feet", rng).id in ["shoelace", "pebble"], "on foot, a shoelace or a pebble")
	# Typing fixes it, and the miles come back with a bonus.
	_cleanup()
	var state := fresh()
	var twin := fresh()
	for each in [state, twin]:
		each.settings.roadside = false
		each.settings.challenges = false
		each.settings.mishaps = false  # none at random; this one's started by hand
		each.loadout.vehicle = "car"
	var started := []
	var fixed := []
	state.mishap_started.connect(func(kind): started.append(kind.id))
	state.mishap_fixed.connect(func(kind, feet): fixed.append([kind.id, feet]))
	check(not state.start_mishap("nope") and state.mishap.is_empty(), "no made-up mishaps")
	check(state.start_mishap("flat") and started == ["flat"], "a flat tire")
	check(not state.start_mishap("gas"), "one at a time")
	var feet: int = state.feet
	state.add_keys(100)
	twin.add_keys(100)
	check(state.feet == feet, "stopped while it's fixed")
	check(is_equal_approx(state.mishap_progress(), 100.0 / Mishaps.FIX_KEYS), "the fix is two thirds done")
	state.work_on_mishap(Mishaps.CLICK_KEYS)
	twin.add_keys(Mishaps.CLICK_KEYS)
	check(state.mishap.left == Mishaps.FIX_KEYS - 100 - Mishaps.CLICK_KEYS, "clicking helps")
	var rest: int = state.mishap.left
	state.add_keys(rest + 40)
	twin.add_keys(rest + 40)
	check(state.mishap.is_empty() and fixed.size() == 1 and fixed[0][0] == "flat", "fixed")
	check(state.feet == twin.feet + Mishaps.BONUS_FEET - int(Mishaps.CLICK_KEYS * twin.stride()) or
			absi(state.feet - (twin.feet + Mishaps.BONUS_FEET - int(Mishaps.CLICK_KEYS * twin.stride()))) <= 1,
			"no miles lost, and a bonus: %d vs %d" % [state.feet, twin.feet])
	check(state.stat_value("fixes") == 1 and state.stat_value("fix_kinds") == 1, "fixes counted")
	# They come by themselves, if they're on, a couple a day at most.
	state.settings.mishaps = true
	for i in Mishaps.MAX_PER_DAY + 1:
		state._keys_to_mishap = 1
		state.add_keys(2)
		if not state.mishap.is_empty():
			state.work_on_mishap(Mishaps.FIX_KEYS)
	check(started.size() == Mishaps.MAX_PER_DAY, "at most %d a day: %d" % [Mishaps.MAX_PER_DAY, started.size()])
	state.settings.mishaps = false
	state.trip_log[state.today()].mishaps = 0
	state._keys_to_mishap = 1
	state.add_keys(2)
	check(state.mishap.is_empty(), "none when they're off")
	state.loadout.vehicle = "nothing"
	state.settings.mishaps = true
	state._keys_to_mishap = 1
	state.add_keys(2)
	check(state.mishap.is_empty(), "none for a ride nothing can happen to")
	# A mishap half fixed is still there tomorrow.
	state.start_mishap("cows")
	state.add_keys(30)
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.mishap.get("id", "") == "cows" and loaded.mishap.left == state.mishap.left
			and loaded.mishap.held == state.mishap.held, "a mishap is saved")
	check(loaded.fixes == state.fixes and loaded.fixes.get("flat", 0) >= 1, "and the fixes: %s vs %s" % [loaded.fixes, state.fixes])
	state.free()
	twin.free()
	loaded.free()
	_cleanup()


func test_plates() -> void:
	var codes := Plates.codes()
	var seen := {}
	for plate in Plates.PLATES:
		check(not seen.has(plate[0]), "one plate for %s" % plate[0])
		seen[plate[0]] = true
		check(Route.STATE_NAMES.has(plate[0]), "%s is a place on the map" % plate[0])
		var found := Plates.find(plate[0])
		check(found.name != "" and found.nickname != "", "%s has a name and a nickname" % plate[0])
	for trip in Route.TRIPS:
		for stop in trip.stops:
			check(stop.state in codes, "%s's state %s has a plate" % [stop.id, stop.state])
	check(codes.size() == 56, "50 states, DC, 3 from Canada and 2 from Germany: %d" % codes.size())
	check(Plates.number("VT") == Plates.number("VT") and Plates.number("VT").length() == 7, "a plate number: %s" % Plates.number("VT"))
	# Which plates turn up where.
	var route66: Array = Route.find_trip("route66").stops.map(func(s): return s.state)
	var counts := {}
	var with_plates := 0
	for roll in range(0, 2000000, 997):
		if Plates.has_plate(roll):
			with_plates += 1
		var code := Plates.for_car(roll, "IL", route66)
		check(code in codes, "a real plate")
		counts[code] = counts.get(code, 0) + 1
	var total := 0
	for code in counts:
		total += counts[code]
	check(with_plates > total * 0.08 and with_plates < total * 0.17, "about one car in eight has a plate you can read")
	check(counts.get("IL", 0) > total * 0.4, "most plates are from where you are (%d of %d)" % [counts.get("IL", 0), total])
	check(counts.get("CA", 0) > counts.get("ME", 0), "more from along the trip than from far away")
	check(counts.get("HI", 0) < total * 0.004, "Hawaii plates are rare on Route 66 (%d)" % counts.get("HI", 0))
	check(counts.size() > 40, "but plenty of places turn up (%d)" % counts.size())
	var hana: Array = Route.find_trip("hana").stops.map(func(s): return s.state)
	var hi := 0
	for roll in range(0, 200000, 997):
		if Plates.for_car(roll, "HI", hana) == "HI":
			hi += 1
	check(hi > 100, "Hawaii plates in Hawaii (%d)" % hi)
	# The cars on the road.
	var traffic: GDScript = load("res://scripts/traffic.gd")  # loaded late: it needs the autoloads
	var found_car := {}
	var t := 0.0
	while t < 600.0 and found_car.is_empty():
		for car in traffic.cars_now(t, "plains", 40.0, 112.0, 0.0):
			check(car.plate == "" or car.plate in codes, "a car's plate is a real one")
			if car.plate != "":
				found_car = car
		t += 0.5
	check(not found_car.is_empty(), "cars with plates come by")
	if not found_car.is_empty():
		var again: Array = traffic.cars_now(t - 0.5, "plains", 40.0, 112.0, 0.0).filter(func(c): return c.n == found_car.n)
		check(again.size() == 1 and again[0].at == found_car.at and again[0].plate == found_car.plate, "the same car at the same time")
		check(traffic.car_box(found_car).has_point(found_car.at + Vector2(found_car.length / 2.0, -found_car.height / 2.0)),
				"clicking the middle of the car spots it")
	# The board.
	_cleanup()
	var state := fresh()
	var heard := []
	state.plate_spotted.connect(func(plate, first): heard.append([plate.code, first]))
	var feet: int = state.feet
	check(state.spot_plate("VT"), "a new plate")
	check(state.feet == feet + Plates.FIRST_PLATE_FEET, "a new plate gives bonus feet")
	check(not state.spot_plate("VT") and state.plates.VT.times == 2, "a plate seen again is counted")
	check(state.feet == feet + Plates.FIRST_PLATE_FEET, "but no more feet")
	check(not state.spot_plate("ZZ") and not state.plates.has("ZZ"), "no made-up plates")
	check(heard == [["VT", true], ["VT", false]], "each spot is told: %s" % [heard])
	state.spot_plate("TX")
	check(state.stat_value("plates") == 2, "plates counted")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.plates.size() == 2 and loaded.plates.VT.times == 2, "the board is saved")
	state.free()
	loaded.free()
	_cleanup()


func test_gift_shop() -> void:
	var trips := {}
	for shop in GiftShop.SHOPS:
		check(not Route.find_trip(shop[0]).is_empty(), "the %s shop is on a trip" % shop[0])
		check(not trips.has(shop[0]), "one shop for %s" % shop[0])
		trips[shop[0]] = true
		var paint := Catalog.find("paint", shop[1])
		check(not paint.is_empty(), "%s is a paint" % shop[1])
		check(Catalog.paint_moves(paint.get("color", "")), "%s has a finish" % shop[1])
	check(trips.size() == Route.TRIPS.size(), "every trip has a gift shop (%d of %d)" % [trips.size(), Route.TRIPS.size()])
	check(GiftShop.items().size() == GiftShop.SHOPS.size() * 2, "a pennant and a paint in each")
	# The finishes.
	var shift_a := Catalog.paint_now("shift:ff0000:0000ff", 0.0)
	var shift_b := Catalog.paint_now("shift:ff0000:0000ff", PI / 0.6)
	check(shift_a.is_equal_approx(Color("ff0000").lerp(Color("0000ff"), 0.5)), "a shift starts halfway")
	check(shift_b.is_equal_approx(Color("ff0000").lerp(Color("0000ff"), 0.5)) and Catalog.paint_now("shift:ff0000:0000ff", PI / 1.2).b > 0.99,
			"and turns all the way")
	check(Catalog.paint_now("glow:40a040", 0.0, 1.0).v > Catalog.paint_now("glow:40a040", 0.0, 0.0).v, "glow paint glows at night")
	var glints := 0
	for k in 200:
		if Catalog.paint_now("flake:808080", k * 0.05).v > 0.6:
			glints += 1
	check(glints > 0 and glints < 60, "metal flake glints now and then (%d of 200)" % glints)
	check(Catalog.paint_now("2f8a5a", 3.0) == Color("2f8a5a") and not Catalog.paint_moves("2f8a5a"), "plain paint stays put")
	check(Catalog.paint_moves("rainbow"), "the rainbow moves")
	# Road Cash.
	_cleanup()
	var state := fresh()
	check(state.road_cash == 0, "no cash to start")
	state.add_feet(Route.FEET_PER_MILE * 2 + Route.FEET_PER_MILE / 2)
	check(state.road_cash == 2, "$1 a mile: %d" % state.road_cash)
	state.add_feet(Route.FEET_PER_MILE / 2)
	check(state.road_cash == 3, "the part miles add up")
	var first: String = Route.TRIPS[0].id
	var other: String = Route.TRIPS[5].id
	check(state.shop_open(first) and not state.shop_open(other), "only the trip you're on has its shop open")
	var pennant := "pennant_" + first
	check(state.cant_buy(pennant) == "$%d more Road Cash" % (GiftShop.PENNANT_PRICE - 3), "not enough cash")
	check(not state.buy_gift(pennant) and state.road_cash == 3, "and nothing bought")
	state.road_cash = 500
	var feet_before: int = state.feet
	var bought := []
	state.gift_bought.connect(func(item): bought.append(item.id))
	check(state.buy_gift(pennant), "bought a pennant")
	check(state.road_cash == 500 - GiftShop.PENNANT_PRICE and state.feet == feet_before, "paid in cash, not miles")
	check(not state.buy_gift(pennant), "a pennant's bought once")
	check(state.pennants_hung() == [first], "it hangs on the beam")
	var paint_id: String = GiftShop.SHOPS.filter(func(s): return s[0] == first)[0][1]
	check(not state.owns(paint_id) and state.unlock_hint(paint_id).begins_with("From the gift shop on"), "where a shop paint comes from")
	check(state.buy_gift(paint_id) and state.owns(paint_id), "a bought paint goes in the garage")
	var other_paint: String = GiftShop.SHOPS.filter(func(s): return s[0] == other)[0][1]
	check(state.cant_buy(other_paint).begins_with("Drive ") and not state.buy_gift(other_paint), "closed shops sell nothing")
	state.trips_done[other] = 1
	check(state.buy_gift("pennant_" + other), "a trip you've driven has its shop open")
	check(state.pennants_hung() == [first, other] or state.pennants_hung() == [other, first], "two pennants")
	check(bought.size() == 3, "each sale is told")
	check(state.stat_value("gifts") == 3, "gifts counted")
	state.add_feet(Route.FEET_PER_MILE / 4)
	var cash: int = state.road_cash
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.road_cash == cash and loaded.cash_feet == state.cash_feet and loaded.gifts.size() == 3, "the shop's saved")
	_cleanup()


func test_names() -> void:
	var state_script: GDScript = _game_state
	check(state_script.clean_name("  Biscuit  ") == "Biscuit", "spaces trimmed")
	check(state_script.clean_name("Sir\nHonks\ta  Lot") == "Sir Honks a Lot", "no line breaks or tabs, single spaces")
	check(state_script.clean_name("A".repeat(40)).length() == state_script.NAME_LENGTH, "names are kept short")
	check(state_script.clean_name(42) == "" and state_script.clean_name(null) == "", "only text is a name")
	_cleanup()
	var state := fresh()
	check(state.to_you("Good morning!") == "Good morning!", "no name, no change")
	check(state.buddy_called() == "your buddy", "unnamed buddy")
	var dog := Catalog.find("pet", "pet_dog")
	check(state.pet_called(dog) == "Road Dog", "an unnamed companion goes by its kind")
	var heard := []
	state.name_changed.connect(func(who): heard.append(who))
	state.set_buddy_name(" Biscuit ")
	state.set_your_name("Sam")
	state.set_pet_name("pet_dog", "Rex")
	state.set_pet_name("pet_none", "Nobody")
	state.set_buddy_name("Biscuit")
	check(heard == ["buddy", "you", "pet_dog"], "each change is told once: %s" % [heard])
	check(state.buddy_called() == "Biscuit" and state.pet_called(dog) == "Rex", "named")
	check(not state.pet_names.has("pet_none"), "no companion, no name")
	check(state.to_you("Good morning!") == "Good morning, Sam!", "a hello with your name")
	check(state.to_you("Up late, huh?") == "Up late, huh, Sam?", "a question with your name")
	check(state.to_you("Five more minutes...") == "Five more minutes, Sam...", "trailing dots")
	check(state.to_you("Hi") == "Hi, Sam", "no punctuation")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.buddy_name == "Biscuit" and loaded.your_name == "Sam" and loaded.pet_names == {"pet_dog": "Rex"},
			"names are saved")
	state.set_pet_name("pet_dog", "")
	check(state.pet_called(dog) == "Road Dog", "clearing a name goes back to the kind")
	state.free()
	loaded.free()


func test_out_of_the_way() -> void:
	_cleanup()
	# What the key counter says: key counts, and (only when asked) a yes or
	# no on whether a full-screen program is in front.
	var counter: GDScript = load("res://scripts/key_counter.gd")
	var heard: Dictionary = counter.read_lines(["3", "fullscreen 1", "4"])
	check(heard.keys == 7 and heard.fullscreen == true, "keys and a full-screen program: %s" % [heard])
	heard = counter.read_lines(["fullscreen 1", "0", "fullscreen 0"])
	check(heard.keys == 0 and heard.fullscreen == false, "the last word on it counts: %s" % [heard])
	heard = counter.read_lines(["12", "0"])
	check(heard.keys == 12 and heard.fullscreen == null, "just keys, as before: %s" % [heard])
	heard = counter.read_lines(["", "nonsense", "-5", "2"])
	check(heard.keys == 2, "odd lines count no keys: %s" % [heard])
	var state := fresh()
	check(state.settings.fullscreen_hide == true, "on to start with")
	check(not state.quiet(), "not quiet to start with")
	state.out_of_the_way = true
	check(state.quiet(), "out of the way, it's quiet")
	state.out_of_the_way = false
	state.settings.muted = true
	check(state.quiet(), "and muted, of course")
	state.settings.muted = false
	# Keys still count while it's out of the way.
	var feet_before: int = state.feet
	state.out_of_the_way = true
	state.add_keys(100)
	check(state.feet > feet_before and state.history.get(state.today(), 0) == 100, "keys still move you along")
	# No typing challenge starts, and one that's on waits for you.
	state._keys_to_challenge = 1
	state._challenge_keys(5, 0.0)
	check(state.challenge.is_empty(), "no challenge starts while it's out of the way")
	state.start_challenge("hill", state._now())
	var ends: float = state.challenge.ends
	state._autosave_timer = 0.0
	state._process(5.0)
	check(not state.challenge.is_empty() and is_equal_approx(state.challenge.ends, ends + 5.0), "its clock waits")
	state._challenge_keys(500, state._now())
	check(not state.challenge.is_empty() and state.challenge.done == 0, "and the keys you type elsewhere don't win it")
	state.out_of_the_way = false
	state._challenge_keys(500, state._now())
	check(state.challenge.is_empty(), "back again, it goes on")
	state.free()


func test_hide_for_a_while() -> void:
	var hiding := Hiding.new()
	check(not hiding.hidden() and not hiding.tick(1000.0), "not hidden to start with")
	hiding.hide_for(15, 100.0)
	check(hiding.hidden() and hiding.minutes_left(100.0) == 15, "hidden for 15 minutes")
	check(hiding.minutes_left(100.0 + 14 * 60.0 + 1.0) == 1, "a last minute, rounded up")
	check(not hiding.tick(100.0 + 15 * 60.0 - 1.0) and hiding.hidden(), "still hidden just before")
	check(hiding.tick(100.0 + 15 * 60.0), "back when the time's up")
	check(not hiding.hidden() and not hiding.tick(100.0 + 16 * 60.0), "and only once")
	hiding.hide_for(0, 100.0)
	check(hiding.hidden() and hiding.minutes_left(100.0) == -1, "until you bring it back")
	check(not hiding.tick(100.0 + 24 * 3600.0) and hiding.hidden(), "however long that is")
	hiding.come_back()
	check(not hiding.hidden(), "brought back")
	check(hiding.toggle(5.0) and hiding.hidden(), "the shortcut hides it")
	check(not hiding.toggle(6.0) and not hiding.hidden(), "and brings it back")
	check(Hiding.CHOICES.size() == 4 and Hiding.choice_text(0) == "Until I bring it back", "the menu's choices")
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_B
	key.ctrl_pressed = true
	check(not Hiding.is_shortcut(key), "Ctrl+B isn't it")
	key.alt_pressed = true
	check(Hiding.is_shortcut(key), "Ctrl+Alt+B is")
	key.echo = true
	check(not Hiding.is_shortcut(key), "a held key doesn't repeat it")
	# What the key counter says about the shortcut: only that it was pressed.
	var counter: GDScript = load("res://scripts/key_counter.gd")
	var heard: Dictionary = counter.read_lines(["2", "hide_shortcut", "hide_shortcut ok", "hide_shortcut", "3"])
	check(heard.keys == 5 and heard.shortcut == 2 and heard.shortcut_taken == false, "pressed twice: %s" % [heard])
	heard = counter.read_lines(["hide_shortcut taken"])
	check(heard.shortcut == 0 and heard.shortcut_taken == true, "another program has it: %s" % [heard])
	heard = counter.read_lines(["4"])
	check(heard.shortcut == 0 and heard.shortcut_taken == null, "nothing said about it: %s" % [heard])
	var state := fresh()
	check(state.settings.hide_shortcut == true, "the shortcut's on to start with")
	state.free()


func test_town_weather() -> void:
	var tw: GDScript = load("res://scripts/town_weather.gd")
	# Weather codes (WMO, as Open-Meteo gives them) to what the windows show.
	var kinds := {0: "clear", 1: "clear", 2: "cloudy", 3: "cloudy", 45: "fog", 48: "fog", 51: "rain", 61: "rain",
			66: "rain", 80: "rain", 71: "snow", 77: "snow", 85: "snow", 95: "storm", 99: "storm"}
	for code in kinds:
		check(tw.kind_for(code, 15.0) == kinds[code], "code %d is %s, not %s" % [code, kinds[code], tw.kind_for(code, 15.0)])
	check(tw.kind_for(0, 35.0) == "heat" and tw.kind_for(3, 33.0) == "heat", "a hot dry day is a heat wave")
	check(tw.kind_for(61, 35.0) == "rain" and tw.kind_for(71, -5.0) == "snow", "but rain is rain whatever the heat")
	# Reading the forecast answer.
	var answer = JSON.parse_string('{"latitude":39.8,"longitude":-89.6,"current":{"time":"2026-12-25T03:00",'
			+ '"temperature_2m":-2.4,"weather_code":73}}')
	var read: Dictionary = tw.read_weather(answer)
	check(read.kind == "snow" and read.code == 73 and is_equal_approx(read.temp, -2.4), "read the weather: %s" % read)
	check(tw.read_weather(null).is_empty() and tw.read_weather({}).is_empty() and tw.read_weather({current = {}}).is_empty(),
			"no weather from an answer without any")
	check(tw.temperature_text(-2.4, false) == "-2°C" and tw.temperature_text(12.5, true) == "55°F"
			and tw.temperature_text(0.0, true) == "32°F", "temperatures in °C and °F")
	# Picking the town that was meant.
	var found = JSON.parse_string('{"results":['
			+ '{"name":"Springfield","latitude":37.2,"longitude":-93.3,"country_code":"US","country":"United States","admin1":"Missouri"},'
			+ '{"name":"Springfield","latitude":39.8,"longitude":-89.6,"country_code":"US","country":"United States","admin1":"Illinois"},'
			+ '{"name":"Springfield","latitude":-27.6,"longitude":152.9,"country_code":"AU","country":"Australia","admin1":"Queensland"}]}').results
	check(tw.pick_place(found, "Springfield").admin1 == "Missouri", "the first one by default")
	check(tw.pick_place(found, "springfield, illinois").admin1 == "Illinois", "or the one in the state typed")
	check(tw.pick_place(found, "Springfield, Ill").admin1 == "Illinois", "the start of the state's name is enough")
	check(tw.pick_place(found, "Springfield, AU").admin1 == "Queensland", "or the country's code")
	check(tw.pick_place(found, "Springfield, Ohio").is_empty(), "none if none is in that state")
	check(tw.pick_place([], "Nowhere").is_empty() and tw.pick_place(null, "x").is_empty(), "none if nothing was found")
	check(tw.place_name(found[1]) == "Springfield, Illinois, US" and tw.short_name("Springfield, Illinois, US") == "Springfield",
			"the town's names")
	check(tw.place_name({name = "Monaco", admin1 = "Monaco", country_code = "MC"}) == "Monaco, MC", "no name twice")
	# Off by default: no town, and the windows show the road's weather.
	check(GameState.default_settings(["weather_town"]).weather_town == "", "off until a town is typed")
	check(TownWeather.kind() == "", "no town, no town weather")
	# With a town and its weather, the garage windows show it.
	var saved: Dictionary = GameState.settings.duplicate()
	GameState.settings.weather_town = "Springfield, Illinois, US"
	TownWeather.now = {kind = "fog", code = 45, temp = 3.0, at = Time.get_unix_time_from_system()}
	TownWeather._for = GameState.settings.weather_town
	var room: Control = load("res://scripts/garage_room.gd").new()
	check(room._outside_weather(12.0) == "fog", "the town's fog out of the windows")
	check(TownWeather.summary().begins_with("Springfield: foggy, "), "and in Settings: %s" % TownWeather.summary())
	TownWeather.now.at = Time.get_unix_time_from_system() - tw.STALE - 60
	check(room._outside_weather(12.0) == Scenery.weather(GameState.current_stop().get("region", ""), 12.0),
			"old weather (offline) goes back to the road's")
	room.free()
	GameState.settings = saved
	TownWeather.now = {}
	TownWeather._for = ""


func test_breaks() -> void:
	var breaks := Breaks.new()
	check(breaks.tick(0.0, 60) == "", "nothing before any typing")
	check(breaks.typed(10.0) == "", "typing starts a stretch")
	# Typing every minute for an hour: one reminder, on the hour.
	var said := []
	var now := 10.0
	while now < 10.0 + 3600.0 + 120.0:
		now += 60.0
		breaks.typed(now)
		var event := breaks.tick(now, 60)
		if event != "":
			said.append([event, now])
	check(said.size() == 1 and said[0][0] == "remind" and said[0][1] >= 3610.0 and said[0][1] < 3700.0,
			"reminded once, after an hour: %s" % [said])
	check(breaks.reminder_text(60) != "", "with words")
	# Keep going and it reminds again after the snooze.
	var again := 0
	for i in 15:
		now += 60.0
		breaks.typed(now)
		if breaks.tick(now, 60) == "remind":
			again += 1
	check(again == 1 and breaks.reminded == 2, "reminded again after %d minutes" % int(Breaks.SNOOZE / 60.0))
	# Resting: no more reminders, and a welcome back.
	check(breaks.tick(now + Breaks.REST_COUNTS + 1.0, 60) == "", "no reminders while resting")
	check(breaks.typed(now + Breaks.REST_COUNTS + 5.0) == "back", "welcome back after the break")
	check(breaks.reminded == 0, "a fresh stretch")
	check(breaks.typed(now + Breaks.REST_COUNTS + 10.0) == "", "only once")
	# A short pause doesn't count as a break.
	var short := Breaks.new()
	short.typed(0.0)
	short.typed(Breaks.REST_COUNTS - 10.0)
	check(short.stretch_start == 0.0, "a short pause is part of the stretch")
	for minute in range(8, 30, 4):
		short.typed(minute * 60.0)
	check(short.tick(1800.0 - 1.0, 30) == "" and short.typed(1800.0 - 1.0) == "" and short.stretch_start == 0.0, "not yet")
	check(short.tick(1800.0, 30) == "remind", "after half an hour, with a short pause in it")
	# Nobody's told to come back from a break they took on their own.
	var own := Breaks.new()
	own.typed(0.0)
	check(own.typed(Breaks.REST_COUNTS * 2.0) == "", "no welcome back without a reminder")
	# Off.
	var off := Breaks.new()
	off.typed(0.0)
	off.typed(7200.0 - 60.0)
	for minute in 130:
		off.typed(minute * 60.0)
		check(off.tick(minute * 60.0, 0) == "", "never with reminders off")
	# Focus sessions: no reminders meanwhile, then a break, then back.
	var focus := Breaks.new()
	focus.typed(0.0)
	focus.start_focus(0.0, 25)
	check(focus.focusing() and focus.menu_text(25) == "Stop the focus session", "focusing")
	check(Breaks.clock(focus.left(0.5)) == "25:00" and Breaks.clock(focus.left(61.0)) == "23:59", "the countdown")
	check(is_equal_approx(focus.progress(750.0), 0.5), "half way")
	for minute in range(1, 25):
		focus.typed(minute * 60.0)
		check(focus.tick(minute * 60.0, 15) == "", "no reminders while focusing (minute %d)" % minute)
	check(focus.tick(1500.0, 15) == "focus_done" and focus.on_break(), "then a break")
	check(Breaks.break_length(1500.0) == 300.0 and Breaks.break_length(900.0) == Breaks.MIN_FOCUS_BREAK, "5 minutes after 25")
	check(Breaks.clock(focus.left(1500.0)) == "5:00" and focus.menu_text(25) == "Skip the break", "the break's countdown")
	check(focus.tick(1799.0, 15) == "" and focus.tick(1800.0, 15) == "break_over", "and it's over")
	check(not focus.focusing() and not focus.on_break() and focus.menu_text(25) == "Start a 25-minute focus session", "done")
	focus.start_focus(2000.0, 50)
	focus.stop_focus()
	check(not focus.focusing() and focus.tick(10000.0, 0) == "", "stopped")
	# Words.
	check(Breaks.minutes_text(45) == "45 minutes" and Breaks.minutes_text(60) == "an hour"
			and Breaks.minutes_text(90) == "1 hour 30 minutes" and Breaks.minutes_text(120) == "2 hours", "how long")
	for minutes in Breaks.BREAK_CHOICES:
		if minutes > 0:
			var text := Breaks.new()
			text.reminded = 1
			for i in 10:
				var line := text.reminder_text(minutes)
				check(line != "" and "%" not in line and not line.begins_with("an "), "a reminder: %s" % line)
	# Settings: on to start with, an hour; and no challenges start while focusing.
	_cleanup()
	var state := fresh()
	check(state.settings.break_every == 60 and state.settings.focus_minutes == 25, "the defaults")
	check(state.settings.break_every in Breaks.BREAK_CHOICES and state.settings.focus_minutes in Breaks.FOCUS_CHOICES,
			"the defaults are choices")
	state.focusing = true
	state._keys_to_challenge = 1
	state._challenge_keys(5, 0.0)
	check(state.challenge.is_empty(), "no typing challenge while focusing")
	state.focus_session_done()
	check(not state.focusing and state.stats.focus_sessions == 1, "a focus session counted")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.stats.focus_sessions == 1, "and saved")
	state.free()
	loaded.free()
	_cleanup()


func test_window_ledges() -> void:
	_cleanup()
	# What the key counter says about other windows' top edges.
	var counter: GDScript = load("res://scripts/key_counter.gd")
	var heard: Dictionary = counter.read_lines(["3", "ledges 11,100,900,200 12,-40,300,0", "2"])
	check(heard.keys == 5, "keys still count: %s" % [heard])
	check(heard.ledges == [{id = 11, left = 100.0, right = 900.0, y = 200.0}, {id = 12, left = -40.0, right = 300.0, y = 0.0}],
			"the edges: %s" % [heard.ledges])
	heard = counter.read_lines(["ledges 1,0,10,5", "ledges"])
	check(heard.ledges == [], "the last word counts, and none is none: %s" % [heard])
	check(counter.read_lines(["4"]).ledges == null, "nothing said, nothing changes")
	check(counter.read_ledges("ledges 1,0,10 2,a,3,4 3,50,20,9 4,0,64,7") == [{id = 4, left = 0.0, right = 64.0, y = 7.0}],
			"odd entries are left out")
	# Landing on one.
	var ledges := [{id = 1, left = 100.0, right = 500.0, y = 300.0}, {id = 2, left = 400.0, right = 800.0, y = 600.0},
			{id = 3, left = 0.0, right = 1920.0, y = 20.0}]
	check(Ledges.caught(ledges, 450.0, 250.0, 320.0, 100.0, 1000.0).get("id") == 1, "falls onto the edge it passes")
	check(Ledges.caught(ledges, 450.0, 250.0, 700.0, 100.0, 1000.0).get("id") == 1, "the top one, falling fast past two")
	check(Ledges.caught(ledges, 450.0, 320.0, 700.0, 100.0, 1000.0).get("id") == 2, "from below one, onto the next")
	check(Ledges.caught(ledges, 450.0, 303.0, 320.0, 100.0, 1000.0).get("id") == 1, "dropped a touch too low still lands")
	check(Ledges.caught(ledges, 50.0, 250.0, 320.0, 100.0, 1000.0).is_empty(), "past the window's end: no")
	check(Ledges.caught(ledges, 450.0, 250.0, 290.0, 100.0, 1000.0).is_empty(), "not there yet")
	check(Ledges.caught(ledges, 450.0, 0.0, 320.0, 100.0, 1000.0).get("id") == 1,
			"an edge with no room above for the buddy is passed by")
	check(Ledges.caught(ledges, 450.0, 250.0, 320.0, 100.0, 300.0).is_empty(), "nor one down at the road")
	# Staying on it.
	check(Ledges.find(ledges, 2, 700.0).get("y") == 600.0, "found again")
	check(Ledges.find(ledges, 2, 300.0).is_empty(), "off its end")
	check(Ledges.find(ledges, 5, 300.0).is_empty(), "gone")
	var old := {id = 1, left = 100.0, right = 500.0, y = 300.0}
	check(Ledges.shift(old, {id = 1, left = 130.0, right = 530.0, y = 280.0}) == Vector2(30, -20), "rides along")
	check(Ledges.shift(old, {id = 1, left = 100.0, right = 350.0, y = 300.0}) == Vector2.ZERO,
			"another window covering an end doesn't move it")
	var state := fresh()
	check(state.settings.window_ledges == true, "on to start with")
	state.free()


func test_languages() -> void:
	var placeholder := RegEx.create_from_string("%(?:\\d+\\$)?[-+ 0]*\\d*(?:\\.\\d+)?([sdif])")
	var kinds := func(text: String) -> Array:
		var found := placeholder.search_all(text).map(func(m): return "d" if m.get_string(1) == "i" else m.get_string(1))
		found.sort()
		return found
	for language in Lang.LANGUAGES:
		if language[0] in ["", "en"]:
			continue
		var path := "res://translations/%s.po" % language[0]
		check(ResourceLoader.exists(path), "%s has a translation file" % language[1])
		var file: Translation = load(path)
		check(file.locale == language[0], "%s's file says which language it is" % language[1])
		for english in file.get_message_list():
			var translated := String(file.get_message(english))
			check(translated == "" or kinds.call(String(english)) == kinds.call(translated),
					"%s fills in the same gaps as the English: %s" % [language[1], english])
	var es := Lang.wrap(load("res://translations/es.po"))
	check(es._get_message(&"Garage", &"") == &"Garaje", "a piece of text is translated")
	check(es._get_message(&"Nothing like this is in the file", &"") == &"", "text that isn't translated is left as it is")
	check(es._get_message(&"Now 2,500 keys a day.", &"") == &"Ahora 2,500 teclas al día.",
			"text built from a pattern is translated, with its number")
	check(es._get_message(&"Daily goal done! +1,200 ft", &"") == &"¡Meta diaria cumplida! +1,200 pies", "a pattern ending in a number")
	check(es._get_message(&"Next stop: Joliet, IL!", &"") == &"Próxima parada: ¡Joliet, IL!", "a name in a pattern stays as it is")
	check(es._get_message(&"Today: 300 / 2,500 keys · Done!", &"") == &"Hoy: 300 / 2,500 teclas · ¡Hecho!",
			"a piece put into a pattern is translated too")
	check(Lang.fill("%2$s, %1$s", ["a", "b"]) == "b, a", "a translation can put the gaps in another order")
	check(Lang.fill("%s¡Un %3$s de %2$d!", ["", 9, "pez"]) == "¡Un pez de 9!", "numbered gaps after one in order")
	check(es._get_message(&"Postcard from Tulsa, Mar 4\nClick to see it.", &"") == &"Postal desde Tulsa, 4 mar\nHaz clic para verla.",
			"a date in a pattern is translated")
	check(es._get_message(&"Shelves: your souvenirs. Click for your whole Collection (postcards, road signs, photos)\nDriven 3 times",
			&"").begins_with("Estanterías"), "text put together from lines is translated a line at a time")
	check(es._get_message(&"1,200", &"") == &"" and es._get_message(&"Tulsa to Joliet", &"") != &"",
			"only text with words goes through the patterns")
	check(es._get_message(&"Next stop: Peaks of Otter, VA, 12 miles", &"") == &"Próxima parada: Peaks of Otter, VA, 12 millas"
			and es._get_message(&"Next stop: Ho'okipa, HI, 3 miles", &"") == &"Próxima parada: Ho'okipa, HI, 3 millas",
			"a name with a small word or an apostrophe in it stays a name")
	check(es._get_message(&"New on this drive: 2 postcards, 1 souvenir and 1 reward.", &"")
			== &"Nuevo en este recorrido: 2 postales, 1 recuerdo y 1 premio.", "a list joined with 'and' is translated")
	var state := fresh()
	check(state.settings.language == "", "a new save speaks the computer's language")
	state.set_setting("language", "es")
	check(TranslationServer.translate("Garage") == "Garaje", "picking a language switches to it")
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.settings.language == "es", "the language is saved")
	for bad in ["xx", 3]:
		var file := FileAccess.open(TEST_SAVE, FileAccess.READ)
		var data: Dictionary = JSON.parse_string(file.get_as_text())
		file.close()
		data.settings.language = bad
		file = FileAccess.open(TEST_SAVE, FileAccess.WRITE)
		file.store_string(JSON.stringify(data))
		file.close()
		loaded.free()
		loaded = fresh()
		loaded.load_game()
		check(loaded.settings.language == "", "a language that isn't offered (%s) goes back to the computer's" % str(bad))
	state.set_setting("language", "en")
	check(TranslationServer.translate("Garage") == "Garage" and Lang.showing() == "en", "back to English")
	state.free()
	loaded.free()


## More than one screen: which is next to which, how far across the buddy
## may go, and where a drive to the next screen goes and stops.
func test_monitors() -> void:
	var screen := func(x: float, y: float, w: float, h: float, taskbar := 48.0) -> Dictionary:
		return {rect = Rect2(x, y, w, h), usable = Rect2(x, y, w, h - taskbar)}
	# A laptop on the left and a bigger monitor on its right, lower down.
	var laptop: Dictionary = screen.call(0, 0, 1440, 960)
	var monitor: Dictionary = screen.call(1440, 200, 2560, 1440)
	var two := [laptop, monitor]
	check(Monitors.touching(laptop, monitor), "side by side, edge to edge")
	check(not Monitors.touching(monitor, laptop), "the monitor isn't left of the laptop")
	check(Monitors.touching(laptop, screen.call(1444, 0, 800, 600)), "a few px apart still counts")
	check(not Monitors.touching(laptop, screen.call(1600, 0, 800, 600)), "a gap doesn't")
	check(not Monitors.touching(laptop, screen.call(1440, 960, 800, 600)), "corner to corner doesn't")
	check(not Monitors.touching(laptop, screen.call(0, 960, 1440, 900)), "one under the other doesn't")
	check(Monitors.beside(two, 0, 1) == 1 and Monitors.beside(two, 1, -1) == 0, "each beside the other")
	check(Monitors.beside(two, 0, -1) == -1 and Monitors.beside(two, 1, 1) == -1, "nothing beyond them")
	check(Monitors.under(two, Vector2(100, 900)) == 0 and Monitors.under(two, Vector2(2000, 1500)) == 1, "which screen")
	check(Monitors.under(two, Vector2(1300, 1500)) == 1, "under the laptop, off every screen: the nearest")
	check(Monitors.under([], Vector2.ZERO) == -1, "no screens")
	check(Monitors.reach(two, 0) == Vector2(0, 4000) and Monitors.reach(two, 1) == Vector2(0, 4000),
			"thrown or flown, the buddy goes on across into the other")
	check(Monitors.reach([laptop], 0) == Vector2(0, 1440), "one screen: just its width")
	# Driving to the next one: right, then round from the right-most to the left-most.
	check(Monitors.next(two, 0) == 1 and Monitors.next(two, 1) == 0, "to the right, then round again")
	check(Monitors.next([laptop], 0) == -1, "nowhere to go with one screen")
	var three := [monitor, laptop, screen.call(-1920, 0, 1920, 1080)]  # numbered out of order
	check(Monitors.next(three, 2) == 1 and Monitors.next(three, 1) == 0 and Monitors.next(three, 0) == 2,
			"left to right across the desk, whatever the numbers")
	check(Monitors.straight_across(two, 0, 1), "laptop to monitor: straight over the edge")
	check(not Monitors.straight_across(two, 1, 0), "monitor to laptop: off the right, on at the left")
	# Where it stops: as far across as it was, never right at an edge.
	var at := Monitors.stop_x(laptop.usable, monitor.usable, 0.5 * (1440 - 448), 448)
	check(is_equal_approx(at, 1440 + 0.5 * (2560 - 448)), "halfway across stays halfway across: %s" % at)
	check(is_equal_approx(Monitors.stop_x(laptop.usable, monitor.usable, 0, 448), 1440 + 0.15 * (2560 - 448)),
			"from the far left, not right at the edge")
	check(is_equal_approx(Monitors.stop_x(laptop.usable, monitor.usable, 1440, 448), 1440 + 0.85 * (2560 - 448)),
			"from the far right, not right at the edge")
	check(Monitors.stop_x(laptop.usable, Rect2(0, 0, 300, 300), 500, 448) == 0.0, "a screen narrower than the buddy")
	var state := fresh()
	check(state.settings.screen_trips == true, "on to start with")
	state.free()


func test_friend_visits() -> void:
	_cleanup()
	var them := fresh()
	them.buddy_name = "Zoe"
	them.your_name = "Sam | the \"best\""
	them.look = Look.cleaned({skin = 5, hair_color = 9, clothes = 3, hair = "afro", eyes = "big", glasses = "shades",
			blush = false})
	them.owned["car"] = true
	them.owned["hat_cowboy"] = true
	them.loadout.vehicle = "car"
	them.loadout.hat = "hat_cowboy"
	them.loadout.pet = "pet_dog"
	them.pet_names["pet_dog"] = "Biscuit"
	them.add_feet(120 * MILE)
	var code: String = them.visit_code()
	check(code.begins_with(Friends.PREFIX) and code.length() < 400, "a short code: %s" % code)
	check(Friends.is_id(them.friend_id), "a friend id made for the save")
	var card := Friends.read(code)
	check(not card.has("error"), "reads back: %s" % [card])
	check(card.get("buddy_name") == "Zoe" and card.get("your_name") == "Sam | the \"best\"", "names, | and quotes too")
	check(card.get("skin") == 5 and card.get("hair") == "afro" and card.get("glasses") == "shades" and card.get("blush") == false,
			"their look")
	check(card.get("vehicle") == "car" and card.get("hat") == "hat_cowboy" and card.get("pet") == "pet_dog"
			and card.get("pet_name") == "Biscuit", "their ride, hat and companion")
	check(card.get("miles") == 120 and card.get("trip") == them.trip_id and card.get("stop") == them.current_stop().id,
			"where they are")
	check(Friends.whereabouts(card).get("place") == Route.label(them.current_stop())
			and Friends.whereabouts(card).get("trip") == them.trip().name, "says where: %s" % [Friends.whereabouts(card)])
	# Pasted in a chat message, broken over lines, it still reads.
	var chopped := "Hey! Here's mine:\n" + code.substr(0, 40) + "\n " + code.substr(40) + "\nsee you on the road"
	check(Friends.read(chopped).get("id") == card.id, "read from a message")
	# Damaged codes don't read.
	var flipped := code.substr(0, 20) + ("A" if code[20] != "A" else "B") + code.substr(21)
	check(Friends.read(flipped).get("error") == "damaged", "a changed letter")
	check(Friends.read(code.substr(0, code.length() - 6)).get("error") == "damaged", "cut short")
	check(Friends.read("hello there").get("error") == "none", "no code")
	check(Friends.read(null).get("error") == "none", "not text")
	check(Friends.read("BUDDY-" + "A".repeat(20000)).get("error") == "none", "too long to look at")
	# A made-up code: unknown things become the defaults, names are tidied,
	# numbers are kept in range, and nothing's unlocked.
	var fields := []
	for field in Friends.FIELDS:
		fields.append({version = "1", id = "0123456789ab", buddy_name = "Evil\nName\u0001 with a very very long name indeed",
				skin = "-40", hair_color = "999", clothes = "x", hair = "../../etc", vehicle = "rocket", hat = "res://x",
				paint = "<b>", pet = "pet_none", pet_name = "Ghost", trip = "nowhere", stop = "santa_monica",
				miles = "1e99"}.get(field, ""))
	var body := Marshalls.raw_to_base64("|".join(fields.map(func(f): return str(f).uri_encode())).to_utf8_buffer())
	body = body.replace("+", "-").replace("/", "_").replace("=", "")
	var forged := Friends.read(Friends.PREFIX + body + "-" + Friends._check(body))
	check(not forged.has("error"), "a made-up code reads: %s" % [forged])
	check(forged.get("buddy_name") == GameState.clean_name("Evil\nName\u0001 with a very very long name indeed")
			and "\n" not in forged.get("buddy_name", "\n"), "names tidied")
	check(forged.get("skin") == 0 and forged.get("hair_color") == Look.HAIR_COLORS.size() - 1
			and forged.get("clothes") == Look.DEFAULT.clothes, "numbers kept in range: %s" % [forged])
	check(forged.get("hair") == Look.DEFAULT.hair and forged.get("vehicle") == "feet" and forged.get("hat") == "hat_none"
			and forged.get("paint") == "paint_red", "unknown things are the defaults")
	check(forged.get("pet_name") == "" and forged.get("trip") == "" and forged.get("miles") == 0, "nothing made up kept")
	var version2 := []
	for f in fields:
		version2.append(f)
	version2[0] = "2"
	body = Marshalls.raw_to_base64("|".join(version2).to_utf8_buffer()).replace("+", "-").replace("/", "_").replace("=", "")
	check(Friends.read(Friends.PREFIX + body + "-" + Friends._check(body)).get("error") == "newer", "from a newer game")

	# Adding friends.
	var me := fresh()
	var visits := []
	me.friend_visiting.connect(func(friend): visits.append(friend.card.id))
	check(me.add_friend(me.visit_code()).get("error") == "own", "not your own code")
	var added: Dictionary = me.add_friend(chopped)
	check(added.has("friend") and not added.updated and me.friends.size() == 1, "added")
	check(visits == [card.id], "and they come by")
	check(not me.owns("car") and not me.owns("hat_cowboy") and me.loadout.vehicle == "feet", "nothing of theirs is yours")
	them.loadout.hat = "hat_none"
	var again: Dictionary = me.add_friend(them.visit_code())
	check(again.get("updated") == true and me.friends.size() == 1 and me.friends[0].card.hat == "hat_none",
			"the same friend again is brought up to date")
	me.record_visit(card.id)
	check(me.friends[0].visits == 1 and me.friends[0].last > 0.0, "visits counted")
	check(me.add_friend(forged_code(fields)).has("friend") and me.friends.size() == 2, "a second friend")
	check(Friends.next_visitor(me.friends) == 1, "the one who's not been yet comes next")
	me.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.friend_id == me.friend_id and loaded.friends.size() == 2, "friends saved")
	check(loaded.friends[0].card.buddy_name == "Zoe" and loaded.friends[0].visits == 1, "with their visits")
	loaded.remove_friend(card.id)
	check(loaded.friends.size() == 1 and loaded.find_friend(card.id) == -1, "removed")
	for i in Friends.MAX_FRIENDS + 3:
		fields[1] = "%012x" % (i + 1000)
		loaded.add_friend(forged_code(fields))
	check(loaded.friends.size() == Friends.MAX_FRIENDS, "no more than %d friends" % Friends.MAX_FRIENDS)

	# Where the visitor is: in from behind, beside you, then off ahead.
	var start: Dictionary = Friends.place(0.0, Buddy.ART_SIZE.x)
	var beside: Dictionary = Friends.place(Friends.ARRIVE + 10.0, Buddy.ART_SIZE.x)
	var gone: Dictionary = Friends.place(Friends.ARRIVE + Friends.RIDE + Friends.LEAVE, Buddy.ART_SIZE.x)
	check(start.x + 48.0 * Friends.SCALE <= 0.0 and start.alpha == 0.0, "starts out of sight behind")
	check(beside.x > 0.0 and beside.x + 48.0 * Friends.SCALE < Buddy.ART_SIZE.x and beside.alpha == 1.0, "beside you")
	check(gone.x >= Buddy.ART_SIZE.x and gone.alpha <= 0.0, "gone ahead")

	# Every ride can be drawn (boats and trains come on foot on the road).
	for vehicle in Catalog.VEHICLES:
		var them_card: Dictionary = card.duplicate()
		them_card.vehicle = vehicle.id
		for moving in [false, true]:
			var drawn := [0]
			var ride := Friends.ride_of(them_card, false, false)
			check(ride.vehicle != null and not ride.vehicle.afloat and not ride.vehicle.on_rails, "%s on the road" % vehicle.id)
			Friends.draw_buddy(func(tex, _at, _c): drawn[0] += 1 if tex is Texture2D else 0, them_card, ride, 3.3, moving)
			check(drawn[0] >= 4, "%s drawn (%d layers)" % [vehicle.id, drawn[0]])
			check(Friends.own_ride(them_card).id == vehicle.id, "%s in the Garage" % vehicle.id)
		check(Friends.pet_picture(Friends.pet_pictures(them_card), 1.0, true) != null, "their companion")
	them.free()
	me.free()
	loaded.free()
	_cleanup()


func forged_code(fields: Array) -> String:
	var body := Marshalls.raw_to_base64("|".join(fields.map(func(f): return str(f).uri_encode())).to_utf8_buffer())
	body = body.replace("+", "-").replace("/", "_").replace("=", "")
	return Friends.PREFIX + body + "-" + Friends._check(body)


func test_ghost_race() -> void:
	var day := GhostRace.empty_day()
	check(day.size() == GhostRace.SLOTS and GhostRace.total(day) == 0, "a day starts empty")
	GhostRace.record(day, 9 * 3600.0, 600)  # 9:00-9:10
	GhostRace.record(day, 9 * 3600.0 + 700.0, 300)  # 9:10-9:20
	check(GhostRace.total(day) == 900, "keys add up")
	check(GhostRace.keys_by(day, 8 * 3600.0) == 0.0, "nothing before the first key")
	check(is_equal_approx(GhostRace.keys_by(day, 9 * 3600.0 + 300.0), 300.0), "half way through a slot, half its keys")
	check(is_equal_approx(GhostRace.keys_by(day, 9 * 3600.0 + 600.0), 600.0), "a whole slot")
	check(GhostRace.keys_by(day, 86399.0) == 900.0, "the whole day by midnight")
	check(GhostRace.seconds_of_day({hour = 13, minute = 30, second = 5}) == 48605.0, "time of day")
	check(GhostRace.slot_of(86399.0) == GhostRace.SLOTS - 1 and GhostRace.slot_of(-5.0) == 0, "slots stay in the day")

	var small := GhostRace.empty_day()
	GhostRace.record(small, 10 * 3600.0, GhostRace.MIN_RIVAL_KEYS - 1)
	var big := GhostRace.empty_day()
	GhostRace.record(big, 10 * 3600.0, 5000)
	var days := {"2026-12-20": big, "2026-12-23": small, "2026-12-24": day, "2026-12-25": GhostRace.empty_day()}
	check(GhostRace.rival_day(days, "2026-12-25", "best") == "2026-12-20", "best: the day with the most keys")
	check(GhostRace.rival_day(days, "2026-12-25", "yesterday") == "2026-12-24", "yesterday")
	check(GhostRace.rival_day(days, "2026-12-24", "yesterday") == "", "a quiet yesterday isn't worth racing")
	check(GhostRace.rival_day(days, "2026-12-25", "") == "", "off")
	var today_best := {"2026-12-25": big}
	check(GhostRace.rival_day(today_best, "2026-12-25", "best") == "", "today isn't its own ghost")
	check(GhostRace.rival_day({}, "2026-12-25", "best") == "", "no days yet")
	var kept := GhostRace.keep(days, "2026-12-26")
	check(kept.keys().size() == 2 and kept.has("2026-12-25") and kept.has("2026-12-20"),
			"keeps yesterday and the best day: %s" % [kept.keys()])
	var cleaned := GhostRace.cleaned({"2026-12-20": big.map(func(keys): return float(keys)), "bad": big,
			"2026-12-21": [1, 2], "2026-12-22": "x"})
	check(cleaned.keys() == ["2026-12-20"] and cleaned["2026-12-20"][60] == 5000 and cleaned["2026-12-20"][60] is int,
			"a save's days, checked")
	check(GhostRace.cleaned(null).is_empty(), "no days in an old save")
	check(GhostRace.offset(0.0) == 0.0 and GhostRace.offset(400.0) > 0.0 and GhostRace.offset(-400.0) < 0.0, "ahead and behind")
	check(absf(GhostRace.offset(1e9)) <= GhostRace.MAX_OFFSET, "never off the road")

	_cleanup()
	var state := fresh()
	state.ghost_days = {"2026-12-24": day.duplicate()}
	check(state.ghost_race(9 * 3600.0, "2026-12-25").is_empty() == false, "races your best day by default")
	state._ghost_keys("2026-12-25", 9 * 3600.0 + 60.0, 100)
	var race: Dictionary = state.ghost_race(9 * 3600.0 + 300.0, "2026-12-25")
	check(race.day == "2026-12-24" and race.mine == 100 and is_equal_approx(race.lead, 200.0), "the ghost's ahead: %s" % [race])
	check(GhostPart.status_text(race).contains("ahead"), "clicking it says it's ahead")
	state._ghost_keys("2026-12-25", 9 * 3600.0 + 120.0, 1000)
	race = state.ghost_race(9 * 3600.0 + 300.0, "2026-12-25")
	check(race.lead < 0.0 and GhostPart.status_text(race).contains("behind"), "passed it")
	state.settings.ghost = ""
	check(state.ghost_race(9 * 3600.0, "2026-12-25").is_empty(), "turned off")
	state.settings.ghost = "yesterday"
	state.save_game()
	var loaded := fresh()
	loaded.load_game()
	check(loaded.settings.ghost == "yesterday", "the setting is saved")
	check(loaded.ghost_days.has(GameState.today()) == state.ghost_days.has(GameState.today()), "the days are saved")
	state.free()
	loaded.free()
	var file := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_string(JSON.stringify({total_keys = 5, settings = {ghost = "nonsense"}}))
	file.close()
	loaded = fresh()
	loaded.load_game()
	check(loaded.settings.ghost == "best" and loaded.ghost_days.is_empty(), "a bad choice goes back to the best day")
	loaded.free()
	_cleanup()


## Typing right around a combo threshold used to flick the tier on and off
## many times a second, and each change was cheered with a coin sound.
func test_combo_steady() -> void:
	var state := fresh()
	var changes := []
	state.combo_changed.connect(func(tier): changes.append(tier))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var now := 1000.0
	var next_batch := now
	for frame in 60 * 60:  # a minute at 60 frames a second, about 6 keys a second
		now += 1.0 / 60.0
		if now >= next_batch:
			state._combo_samples.append([now, rng.randi_range(0, 2)])
			next_batch += 0.17
		state._update_combo(1.0 / 60.0, now)
	check(changes.size() <= 2, "a steady pace changes the combo at most twice, not %d times" % changes.size())
	check(state.combo_tier > 0, "still cruising")
	# Stop typing: it ends within a few seconds.
	for frame in 60 * 7:
		now += 1.0 / 60.0
		state._update_combo(1.0 / 60.0, now)
	check(state.combo_tier == 0, "stopping ends the combo")
	state.free()

	var sfx: Node = load("res://scripts/sfx.gd").new()
	check(sfx.may_play("coin", 5000), "a sound plays")
	sfx._last_played["coin"] = 5000
	check(not sfx.may_play("coin", 5050), "not again straight away")
	check(sfx.may_play("coin", 5200), "again a moment later")
	check(sfx.may_play("pick", 5050), "other sounds aren't held up")
	sfx.free()


func test_unfolding() -> void:
	var last := 0
	var seen := {}
	for step in Unfolding.STEPS:
		check(step.keys > last, "%s comes after the one before" % step.id)
		check(not seen.has(step.id), "one step called %s" % step.id)
		seen[step.id] = true
		last = step.keys
	check(last <= 500000, "everything's come along by half a million keys (%d)" % last)
	check(Unfolding.keys_for("not a step") == 0, "anything not held back is there from the start")
	var state := fresh()
	state.total_keys = 0
	for step in Unfolding.STEPS:
		check(step.setting == "" or state.settings.has(step.setting), "%s's setting %s is a real one" % [step.id, step.setting])
		check(not state.road_has(step.id), "a new game hasn't got %s yet" % step.id)
	# Typing brings them along, one at a time, and says so once each.
	var opened := []
	state.road_opened.connect(func(step): opened.append(step.id))
	state.add_keys(Unfolding.keys_for("clouds") - 1)
	check(state.road_has("challenges") and not state.road_has("clouds"), "challenges first, then clouds")
	state.add_keys(1)
	check(state.road_has("clouds"), "clouds at their keys")
	check(opened == ["challenges", "clouds"], "each said once: %s" % [opened])
	# Nothing lost: something already collected keeps it on the road.
	var old := fresh()
	old.total_keys = 0
	old.critters["jackrabbit"] = "2026-12-01"
	old.kites["box"] = {day = "2026-12-01", place = ""}
	check(old.road_has("wildlife") and old.road_has("kites"), "what's in the collections stays on the road")
	check(not old.road_has("hitchhikers"), "but the rest still waits")
	opened.clear()
	old.road_opened.connect(func(step): opened.append(step.id))
	old.add_keys(Unfolding.keys_for("wildlife"))
	check(not "wildlife" in opened, "no news of animals already in the field guide: %s" % [opened])
	# Held back: no roadside events, challenges, mishaps or bingo yet.
	var quiet := fresh()
	quiet.total_keys = 0
	var events := []
	quiet.roadside_event.connect(func(event, _feet): events.append(event.id))
	quiet._keys_to_event = 1
	quiet._keys_to_challenge = 1
	quiet._keys_to_mishap = 1
	quiet.add_keys(5)
	check(events.is_empty() and quiet.challenge.is_empty() and quiet.mishap.is_empty(), "a new game's road is quiet")
	check(not quiet.mark_bingo(quiet.bingo_card().card[0]), "no bingo yet")
