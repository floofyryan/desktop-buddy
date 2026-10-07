extends Node
## Autoload: coins, unlocks, loadout, typing stats and achievements.
## Everything is saved to user://save.json.

signal coins_changed
signal loadout_changed
signal settings_changed
## After each batch of keystrokes: how many keys, coins earned, combo multiplier used.
signal keys_counted(keys: int, earned: int, multiplier: float)
signal combo_changed(tier: int)
signal item_unlocked(item: Dictionary)
signal achievement_unlocked(achievement: Dictionary)
signal daily_bonus_awarded(amount: int)

const SAVE_PATH := "user://save.json"
const AUTOSAVE_INTERVAL := 10.0
const HISTORY_DAYS := 60

const DAILY_BONUS_KEYS := 1000
const DAILY_BONUS_COINS := 500
const STREAK_MIN_KEYS := 500

## Typing combos: keep up COMBO_KPS keys/second for COMBO_WARMUP seconds for x1.5,
## and COMBO_KPS_2 for x2.
const COMBO_WINDOW := 3.0
const COMBO_WARMUP := 4.0
const COMBO_KPS := 3.0
const COMBO_KPS_2 := 6.0
const COMBO_MULTIPLIERS := [1.0, 1.5, 2.0]

var coins := 0
var total_keys := 0
var owned := {}  # item id -> true (only items that aren't free)
var loadout := Catalog.DEFAULT_LOADOUT.duplicate()
var engine_level := 0
var history := {}  # "YYYY-MM-DD" -> keys typed that day
var achievements := {}  # achievement id -> true
var stats := {throws = 0, max_combo = 0, pets = 0}
var settings := {muted = false, paused = false, autostart = false}
var last_bonus_day := ""
## Where the buddy window was, so it comes back to the same spot. null = never saved.
var window_position = null
var combo_tier := 0

var _coin_fraction := 0.0
var _combo_samples: Array = []  # [seconds, count]
var _combo_time := 0.0
var _dirty := false
var _autosave_timer := 0.0


func _ready() -> void:
	load_game()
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

	var multiplier: float = COMBO_MULTIPLIERS[combo_tier]
	var exact := count * multiplier + _coin_fraction
	var earned := int(exact)
	_coin_fraction = exact - earned
	coins += earned

	if last_bonus_day != day and history[day] >= DAILY_BONUS_KEYS:
		last_bonus_day = day
		coins += DAILY_BONUS_COINS
		daily_bonus_awarded.emit(DAILY_BONUS_COINS)

	_dirty = true
	keys_counted.emit(count, earned, multiplier)
	coins_changed.emit()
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


# --- Shop -------------------------------------------------------------------

func add_coins(amount: int) -> void:
	coins += amount
	_dirty = true
	coins_changed.emit()


func owns(id: String) -> bool:
	return owned.has(id) or Catalog.find_any(id).get("price", -1) == 0


func can_afford(price: int) -> bool:
	return price >= 0 and coins >= price


func buy(slot: String, id: String) -> bool:
	var item := Catalog.find(slot, id)
	if item.is_empty() or owns(id) or not can_afford(item.price):
		return false
	coins -= item.price
	_unlock(id)
	coins_changed.emit()
	equip(slot, id)
	_check_achievements()
	return true


func equip(slot: String, id: String) -> void:
	if not owns(id) or loadout[slot] == id:
		return
	loadout[slot] = id
	_dirty = true
	loadout_changed.emit()


func equipped(slot: String) -> Dictionary:
	return Catalog.find(slot, loadout[slot])


func has_vehicle() -> bool:
	for vehicle in Catalog.VEHICLES:
		if vehicle.price != 0 and owns(vehicle.id):
			return true
	return false


func buy_engine_upgrade() -> bool:
	var next := engine_level + 1
	if not has_vehicle() or next >= Catalog.ENGINE_LEVELS.size():
		return false
	var price: int = Catalog.ENGINE_LEVELS[next].price
	if not can_afford(price):
		return false
	coins -= price
	engine_level = next
	_dirty = true
	coins_changed.emit()
	loadout_changed.emit()
	return true


func speed_multiplier() -> float:
	return Catalog.ENGINE_LEVELS[engine_level].multiplier


## The equipped paint colour; the rainbow paint shifts over time.
func paint_color(time: float) -> Color:
	var color: String = equipped("paint").color
	if color == "rainbow":
		return Color.from_hsv(fmod(time * 0.15, 1.0), 0.65, 0.95)
	return Color(color)


func _unlock(id: String) -> void:
	owned[id] = true
	_dirty = true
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
		"items_owned":
			return owned.size()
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
			if ach.has("coins"):
				add_coins(ach.coins)
			if ach.has("item"):
				_unlock(ach.item)
			achievement_unlocked.emit(ach)


# --- Settings & saving ----------------------------------------------------------

func set_setting(key: String, value) -> void:
	settings[key] = value
	_dirty = true
	settings_changed.emit()


func save_game() -> void:
	var data := {
		coins = coins,
		total_keys = total_keys,
		owned = owned.keys(),
		loadout = loadout,
		engine_level = engine_level,
		history = history,
		achievements = achievements.keys(),
		stats = stats,
		settings = settings,
		last_bonus_day = last_bonus_day,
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

	coins = int(data.get("coins", 0))
	total_keys = int(data.get("total_keys", 0))
	for id in data.get("owned", []):
		owned[id] = true
	for id in data.get("achievements", []):
		achievements[id] = true
	engine_level = clampi(int(data.get("engine_level", 0)), 0, Catalog.ENGINE_LEVELS.size() - 1)
	last_bonus_day = str(data.get("last_bonus_day", ""))
	var saved_position = data.get("window_position")
	if saved_position is Array and saved_position.size() == 2:
		window_position = Vector2(saved_position[0], saved_position[1])

	# JSON numbers load as floats; keep only recent days.
	var oldest := shift_day(today(), -HISTORY_DAYS)
	var saved_history: Dictionary = data.get("history", {})
	for day in saved_history:
		if day >= oldest:
			history[day] = int(saved_history[day])

	var saved_stats: Dictionary = data.get("stats", {})
	for key in stats:
		stats[key] = int(saved_stats.get(key, stats[key]))
	var saved_settings: Dictionary = data.get("settings", {})
	for key in settings:
		settings[key] = bool(saved_settings.get(key, settings[key]))

	# Ignore anything in the save that no longer exists in the catalog.
	var saved_loadout: Dictionary = data.get("loadout", {})
	for slot in loadout:
		var id = saved_loadout.get(slot, "")
		if id is String and not Catalog.find(slot, id).is_empty() and owns(id):
			loadout[slot] = id
