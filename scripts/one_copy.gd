class_name OneCopy
extends Node
## Only one copy of the game runs at a time. A copy left running (say from
## an earlier run in Godot that never closed) would get all your typing and
## its window would catch clicks over the screen, so the newest copy takes
## over: it writes its process id to a file, and an older copy that sees
## someone else's id there quits (saving as it goes).

const PATH := "user://running.txt"
## How often a running copy checks whether a newer one has started.
const CHECK_EVERY := 2.0

var path := PATH
var _me := str(OS.get_process_id())


func _ready() -> void:
	claim(path, _me)
	var timer := Timer.new()
	timer.wait_time = CHECK_EVERY
	timer.autostart = true
	timer.timeout.connect(_check)
	add_child(timer)


func _check() -> void:
	if taken_over(path, _me):
		print("[one copy] a newer copy of the game has started, so this one is closing")
		get_tree().quit()  # GameState saves on the way out
	elif not FileAccess.file_exists(path):
		claim(path, _me)


## Marks `me` as the copy that's running.
static func claim(at: String, me: String) -> void:
	var file := FileAccess.open(at, FileAccess.WRITE)
	if file:
		file.store_string(me)


## Whether another copy has claimed it since `me` did.
static func taken_over(at: String, me: String) -> bool:
	if not FileAccess.file_exists(at):
		return false
	var who := FileAccess.get_file_as_string(at).strip_edges()
	return who != "" and who != me
