extends Node
## Autoload: coins, unlocks and the equipped loadout, saved to user://save.json.

signal coins_changed
signal loadout_changed

const SAVE_PATH := "user://save.json"
const AUTOSAVE_INTERVAL := 10.0

var coins := 0
var total_keys := 0
var owned := {}  # item id -> true
var loadout := Catalog.DEFAULT_LOADOUT.duplicate()
var engine_level := 0

var _dirty := false
var _autosave_timer := 0.0


func _ready() -> void:
	load_game()
	KeyCounter.keys_typed.connect(add_keys)


func _process(delta: float) -> void:
	_autosave_timer += delta
	if _dirty and _autosave_timer >= AUTOSAVE_INTERVAL:
		save_game()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_EXIT_TREE:
		if _dirty:
			save_game()


func add_keys(count: int) -> void:
	total_keys += count
	add_coins(count)


func add_coins(amount: int) -> void:
	coins += amount
	_dirty = true
	coins_changed.emit()


func owns(id: String) -> bool:
	return owned.has(id) or Catalog.find_any(id).get("price", -1) == 0


func can_afford(price: int) -> bool:
	return coins >= price


func buy(slot: String, id: String) -> bool:
	var item := Catalog.find(slot, id)
	if item.is_empty() or owns(id) or not can_afford(item.price):
		return false
	coins -= item.price
	owned[id] = true
	_dirty = true
	coins_changed.emit()
	equip(slot, id)
	return true


func equip(slot: String, id: String) -> void:
	if not owns(id):
		return
	loadout[slot] = id
	_dirty = true
	loadout_changed.emit()


func equipped(slot: String) -> Dictionary:
	return Catalog.find(slot, loadout[slot])


func buy_engine_upgrade() -> bool:
	var next := engine_level + 1
	if not owns("car") or next >= Catalog.ENGINE_LEVELS.size():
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


func car_speed() -> float:
	return Catalog.ENGINE_LEVELS[engine_level].speed


func save_game() -> void:
	var data := {
		coins = coins,
		total_keys = total_keys,
		owned = owned.keys(),
		loadout = loadout,
		engine_level = engine_level,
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
	engine_level = clampi(int(data.get("engine_level", 0)), 0, Catalog.ENGINE_LEVELS.size() - 1)

	# Ignore anything in the save that no longer exists in the catalog.
	var saved_loadout: Dictionary = data.get("loadout", {})
	for slot in loadout:
		var id = saved_loadout.get(slot, "")
		if id is String and not Catalog.find(slot, id).is_empty() and owns(id):
			loadout[slot] = id
