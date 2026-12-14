extends Node
## Autoload: the road trip, unlocks, loadout, typing stats and achievements.
## Every key typed moves you along the trip (scripts/route.gd) by your stride:
## the feet per key of the best vehicle you've unlocked.
## Everything is saved to user://save.json.

signal feet_changed
signal loadout_changed
## The character's skin, hair or face changed (see scripts/look.gd).
signal look_changed
signal settings_changed
## After each batch of keystrokes.
signal keys_counted(keys: int)
signal combo_changed(tier: int)
## An item unlocked by an achievement (trip rewards come with stop_reached).
signal item_unlocked(item: Dictionary)
## Arrived at a stop on the trip; `rewards` are the items it just unlocked.
signal stop_reached(stop: Dictionary, lap: int, rewards: Array)
signal achievement_unlocked(achievement: Dictionary)
signal daily_bonus_awarded(amount: int)
## Typed half of today's goal (settings.daily_goal keys).
signal goal_halfway
## Typed today's goal: `bonus` feet, and `streak` days in a row now.
signal daily_goal_reached(bonus: int, streak: int)
## Got the postcard of one of the trip's big (major) stops.
signal postcard_collected(stop: Dictionary)
## Something happened by the road (see scripts/roadside.gd); `feet` is its bonus.
signal roadside_event(event: Dictionary, feet: int)

const SAVE_PATH := "user://save.json"
const AUTOSAVE_INTERVAL := 10.0
const HISTORY_DAYS := 60

const DAILY_BONUS_KEYS := 1000
const DAILY_BONUS_FEET := 1000
const STREAK_MIN_KEYS := 500
## The daily goals you can pick in the Stats tab, in keys.
const DAILY_GOALS := [1000, 2500, 5000, 10000, 20000]
## Reaching the goal is worth this share of its keys in feet, plus 10% more
## for each day in a row (up to double).
const GOAL_BONUS_SHARE := 0.1

## Typing combos: keep up COMBO_KPS keys/second for COMBO_WARMUP seconds to
## start cruising (tier 1), and COMBO_KPS_2 for full throttle (tier 2).
## They don't add distance; they make the buddy go faster and shoot flames.
const COMBO_WINDOW := 3.0
const COMBO_WARMUP := 4.0
const COMBO_KPS := 3.0
const COMBO_KPS_2 := 6.0
const COMBO_NAMES := ["", "Cruising", "Full throttle"]

## Feet travelled on the trip: your stride per key typed, plus bonuses.
var feet := 0
## Feet travelled today, for the Garage.
var feet_today := 0
var feet_today_day := ""
var total_keys := 0
var owned := {}  # item id -> true (only items that aren't free)
var loadout := Catalog.DEFAULT_LOADOUT.duplicate()
var look := Look.DEFAULT.duplicate()
var engine_level := 0
var history := {}  # "YYYY-MM-DD" -> keys typed that day
var achievements := {}  # achievement id -> true
var stats := {throws = 0, max_combo = 0, pets = 0, roadside = 0}
var settings := {muted = false, paused = false, autostart = false, daily_goal = 2500, engine_sounds = true}
var last_bonus_day := ""
## Postcards from the big stops: stop id -> the day it was collected ("" if unknown).
var postcards := {}
## The trip day by day: "YYYY-MM-DD" -> {start, end (feet), stops (ids passed)}.
var trip_log := {}
## Days the daily goal was met: "YYYY-MM-DD" -> true.
var goal_days := {}
## Keys left that go twice as far, from a roadside boost.
var boost_keys := 0
## Where the buddy window was, so it comes back to the same spot. null = never saved.
var window_position = null
var combo_tier := 0

var _combo_samples: Array = []  # [seconds, count]
var _combo_time := 0.0
var _dirty := false
var _autosave_timer := 0.0
## The part of a foot left over when the stride isn't a whole number.
var _feet_fraction := 0.0
var _keys_to_event := Roadside.next_gap()


func _ready() -> void:
	load_game()
	# The first postcard comes with the start of the trip.
	var start: Dictionary = Route.TRIPS[0].stops[0]
	if not postcards.has(start.id):
		postcards[start.id] = today()
	KeyCounter.keys_typed.connect(add_keys)
	_check_achievements()


func _process(delta: float) -> void:
	_update_combo(delta)
	_autosave_timer += delta
	if _dirty and _autosave_timer >= AUTOSAVE_INTERVAL:
		save_game()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_EXIT_TREE:
		if _dirty:
			save_game()


# --- Typing -----------------------------------------------------------------

func add_keys(count: int) -> void:
	if settings.paused or count <= 0:
		return
	total_keys += count
	var day := today()
	history[day] = history.get(day, 0) + count
	_combo_samples.append([_now(), count])
	_dirty = true
	keys_counted.emit(count)
	var boosted := mini(count, boost_keys)
	boost_keys -= boosted
	_feet_fraction += (count + boosted) * stride()
	var gained := int(_feet_fraction)
	_feet_fraction -= gained
	add_feet(gained)

	_keys_to_event -= count
	if _keys_to_event <= 0:
		_keys_to_event = Roadside.next_gap()
		_roadside_event()

	_check_goal(day, history[day] - count, history[day])

	if last_bonus_day != day and history[day] >= DAILY_BONUS_KEYS:
		last_bonus_day = day
		daily_bonus_awarded.emit(DAILY_BONUS_FEET)
		add_feet(DAILY_BONUS_FEET)
	_check_achievements()


func _update_combo(delta: float) -> void:
	var now := _now()
	while not _combo_samples.is_empty() and now - _combo_samples[0][0] > COMBO_WINDOW:
		_combo_samples.pop_front()
	var keys := 0
	for sample in _combo_samples:
		keys += sample[1]
	var kps := keys / COMBO_WINDOW

	_combo_time = _combo_time + delta if kps >= COMBO_KPS else 0.0
	var tier := 0
	if _combo_time >= COMBO_WARMUP:
		tier = 2 if kps >= COMBO_KPS_2 else 1
	if tier != combo_tier:
		combo_tier = tier
		combo_changed.emit(tier)
		if tier > stats.max_combo:
			stats.max_combo = tier
			_dirty = true
			_check_achievements()


func _check_goal(day: String, before: int, now: int) -> void:
	var goal: int = settings.daily_goal
	if before < goal / 2 and now >= goal / 2 and now < goal:
		goal_halfway.emit()
	if now >= goal and not goal_days.has(day):
		goal_days[day] = true
		var days := goal_streak()
		var bonus := int(goal * GOAL_BONUS_SHARE * stride() * minf(1.0 + 0.1 * (days - 1), 2.0))
		daily_goal_reached.emit(bonus, days)
		add_feet(bonus)


## Days in a row the daily goal was met, counting today once it's met.
func goal_streak() -> int:
	var day := today()
	if not goal_days.has(day):
		day = shift_day(day, -1)
	var n := 0
	while goal_days.has(day):
		n += 1
		day = shift_day(day, -1)
	return n


func keys_today() -> int:
	return history.get(today(), 0)


func best_day() -> int:
	var best := 0
	for day in history:
		best = maxi(best, history[day])
	return best


## Consecutive days with at least STREAK_MIN_KEYS keys. Today only counts once
## it qualifies, so the streak isn't broken first thing in the morning.
func streak() -> int:
	var day := today()
	if history.get(day, 0) < STREAK_MIN_KEYS:
		day = shift_day(day, -1)
	var n := 0
	while history.get(day, 0) >= STREAK_MIN_KEYS:
		n += 1
		day = shift_day(day, -1)
	return n


static func today() -> String:
	return Time.get_date_string_from_system()


static func shift_day(day: String, days: int) -> String:
	# Noon avoids daylight-saving edge cases.
	var t := Time.get_unix_time_from_datetime_string(day + "T12:00:00")
	return Time.get_date_string_from_unix_time(t + days * 86400)


static func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


# --- The trip -----------------------------------------------------------------

## Feet per key: the stride of the best vehicle you've unlocked, times the
## engine upgrade.
func stride() -> float:
	return best_vehicle().feet * speed_multiplier()


func best_vehicle() -> Dictionary:
	var best: Dictionary = Catalog.VEHICLES[0]
	for vehicle in Catalog.VEHICLES:
		if owns(vehicle.id) and vehicle.feet > best.feet:
			best = vehicle
	return best


## Moves along the trip, stopping off at every stop passed on the way.
func add_feet(amount: int) -> void:
	if amount <= 0:
		return
	var from := feet
	feet += amount
	var day := today()
	if feet_today_day != day:
		feet_today_day = day
		feet_today = 0
	feet_today += amount
	_dirty = true
	if not trip_log.has(day):
		trip_log[day] = {start = from, end = from, stops = []}
	trip_log[day].end = feet
	for passed in Route.stops_between(from, feet):
		trip_log[day].stops.append(passed.stop.id)
		var rewards := []
		for id in passed.stop.rewards:
			if not owns(id):
				_unlock(id, false)
				rewards.append(Catalog.find_any(id))
		stop_reached.emit(passed.stop, passed.lap, rewards)
		if passed.stop.get("major", false) and not postcards.has(passed.stop.id):
			postcards[passed.stop.id] = day
			postcard_collected.emit(passed.stop)
	feet_changed.emit()
	_check_achievements()


func _roadside_event() -> void:
	var event := Roadside.pick(Route.current_stop(feet).region)
	stats.roadside += 1
	var bonus := 0
	if event.kind == "boost":
		boost_keys += event.keys
	else:
		bonus = int(event.keys * stride())
	roadside_event.emit(event, bonus)
	add_feet(bonus)


func trips_completed() -> int:
	return Route.trips_completed(feet)


func today_feet() -> int:
	return feet_today if feet_today_day == today() else 0


func owns(id: String) -> bool:
	return owned.has(id) or Catalog.find_any(id).get("free", false)


## What it takes to unlock an item, e.g. "Reach Tulsa, OK" or "Achievement: Legend".
func unlock_hint(id: String) -> String:
	var stop := Route.stop_for(id)
	if not stop.is_empty():
		return "Unlocks in %s" % Route.label(stop)
	var ach := Catalog.achievement_for(id)
	if not ach.is_empty():
		return "Achievement: %s" % ach.name
	return ""


func equip(slot: String, id: String) -> void:
	if not owns(id) or loadout[slot] == id:
		return
	loadout[slot] = id
	_dirty = true
	loadout_changed.emit()


## Changes one part of the character's look, e.g. set_look("hair", "afro").
func set_look(part: String, value) -> void:
	look[part] = value
	look = Look.cleaned(look)
	_dirty = true
	look_changed.emit()


func replace_look(new_look: Dictionary) -> void:
	look = Look.cleaned(new_look)
	_dirty = true
	look_changed.emit()


func equipped(slot: String) -> Dictionary:
	return Catalog.find(slot, loadout[slot])


func speed_multiplier() -> float:
	return Catalog.ENGINE_LEVELS[engine_level].multiplier


## The equipped paint colour; the rainbow paint shifts over time.
func paint_color(time: float) -> Color:
	var color: String = equipped("paint").color
	if color == "rainbow":
		return Color.from_hsv(fmod(time * 0.15, 1.0), 0.65, 0.95)
	return Color(color)


func _unlock(id: String, announce := true) -> void:
	owned[id] = true
	_dirty = true
	# Engines install themselves.
	for level in Catalog.ENGINE_LEVELS.size():
		if Catalog.ENGINE_LEVELS[level].id == id:
			engine_level = maxi(engine_level, level)
			loadout_changed.emit()
	if announce:
		item_unlocked.emit(Catalog.find_any(id))


# --- Achievements -------------------------------------------------------------

func record_pet() -> void:
	stats.pets += 1
	_dirty = true
	_check_achievements()


func record_throw() -> void:
	stats.throws += 1
	_dirty = true
	_check_achievements()


func stat_value(stat: String) -> int:
	match stat:
		"total_keys":
			return total_keys
		"best_day":
			return best_day()
		"streak":
			return streak()
		"max_combo":
			return stats.max_combo
		"throws":
			return stats.throws
		"pets":
			return stats.pets
		"roadside":
			return stats.roadside
		"goal_streak":
			return goal_streak()
		"items_owned":
			return owned.keys().filter(func(id): return not id.begins_with("engine_")).size()
		"trips":
			return trips_completed()
		"vehicles_owned":
			return Catalog.VEHICLES.filter(func(v): return owns(v.id)).size()
	return 0


func _check_achievements() -> void:
	# Rewards can complete other achievements (e.g. Collector), so repeat until stable.
	var changed := true
	while changed:
		changed = false
		for ach in Catalog.ACHIEVEMENTS:
			if achievements.has(ach.id) or stat_value(ach.stat) < Catalog.goal_of(ach):
				continue
			achievements[ach.id] = true
			_dirty = true
			changed = true
			if ach.has("item"):
				_unlock(ach.item)
			achievement_unlocked.emit(ach)
			if ach.has("feet"):
				add_feet(ach.feet)


# --- Settings & saving ----------------------------------------------------------

func set_setting(key: String, value) -> void:
	settings[key] = value
	_dirty = true
	settings_changed.emit()


func save_game() -> void:
	var data := {
		feet = feet,
		feet_today = feet_today,
		feet_today_day = feet_today_day,
		total_keys = total_keys,
		owned = owned.keys(),
		loadout = loadout,
		look = look,
		engine_level = engine_level,
		history = history,
		achievements = achievements.keys(),
		stats = stats,
		settings = settings,
		last_bonus_day = last_bonus_day,
		boost_keys = boost_keys,
		goal_days = goal_days.keys(),
		postcards = postcards,
		trip_log = trip_log,
		window_position = [window_position.x, window_position.y] if window_position != null else null,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not save game: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(data, "\t"))
	_dirty = false
	_autosave_timer = 0.0


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not data is Dictionary:
		push_error("Save file is corrupt; starting fresh.")
		return

	total_keys = int(data.get("total_keys", 0))
	for id in data.get("owned", []):
		owned[id] = true
	feet = int(data.get("feet", 0))
	feet_today = int(data.get("feet_today", 0))
	feet_today_day = str(data.get("feet_today_day", ""))
	for id in data.get("achievements", []):
		achievements[id] = true
	engine_level = clampi(int(data.get("engine_level", 0)), 0, Catalog.ENGINE_LEVELS.size() - 1)
	last_bonus_day = str(data.get("last_bonus_day", ""))
	boost_keys = maxi(0, int(data.get("boost_keys", 0)))
	var saved_postcards = data.get("postcards", {})
	if saved_postcards is Dictionary:
		for id in saved_postcards:
			postcards[str(id)] = str(saved_postcards[id])
	var saved_position = data.get("window_position")
	if saved_position is Array and saved_position.size() == 2:
		window_position = Vector2(saved_position[0], saved_position[1])

	# JSON numbers load as floats; keep only recent days.
	var oldest := shift_day(today(), -HISTORY_DAYS)
	var saved_history: Dictionary = data.get("history", {})
	for day in saved_history:
		if day >= oldest:
			history[day] = int(saved_history[day])

	var saved_log = data.get("trip_log", {})
	if saved_log is Dictionary:
		for day in saved_log:
			var entry = saved_log[day]
			if day >= oldest and entry is Dictionary:
				trip_log[day] = {start = int(entry.get("start", 0)), end = int(entry.get("end", 0)),
						stops = Array(entry.get("stops", [])).map(func(id): return str(id))}

	var saved_stats: Dictionary = data.get("stats", {})
	for key in stats:
		stats[key] = int(saved_stats.get(key, stats[key]))
	var saved_settings: Dictionary = data.get("settings", {})
	for key in settings:
		var value = saved_settings.get(key, settings[key])
		settings[key] = int(value) if settings[key] is int else bool(value)
	if not settings.daily_goal in DAILY_GOALS:
		settings.daily_goal = 2500
	for day in data.get("goal_days", []):
		if str(day) >= oldest:
			goal_days[str(day)] = true

	look = Look.cleaned(data.get("look"))

	# Ignore anything in the save that no longer exists in the catalog.
	var saved_loadout: Dictionary = data.get("loadout", {})
	for slot in loadout:
		var id = saved_loadout.get(slot, "")
		if id is String and not Catalog.find(slot, id).is_empty() and owns(id):
			loadout[slot] = id

	# Older saves counted steps of 2.5 ft; before the road trip they had coins
	# instead, so start those off as far along the road as they've typed.
	if not data.has("feet"):
		add_feet(int(float(data.get("steps", total_keys)) * 2.5))
		feet_today = 0
	# Collect rewards from stops already passed that weren't there when they
	# went by (e.g. stops added in an update).
	for trip in Route.TRIPS:
		for stop in trip.stops:
			if not Route.passed(feet, stop):
				continue
			for id in stop.rewards:
				owned[id] = true
			if stop.get("major", false) and not postcards.has(stop.id):
				postcards[stop.id] = ""
	for level in Catalog.ENGINE_LEVELS.size():
		if level <= engine_level:
			owned[Catalog.ENGINE_LEVELS[level].id] = true  # bought before the road trip
		elif owns(Catalog.ENGINE_LEVELS[level].id):
			engine_level = level
