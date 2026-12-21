class_name OneCopy
extends Node
## Only one copy of the game runs at a time. A copy left running (say from
## an earlier run in Godot that never closed) would get all your typing and
## its window would catch clicks over the screen, so the newest copy takes
## over: it writes when it started (and its process id) to a file, and a
## copy that finds a copy started after it there quits (saving as it goes).
## A copy never closes for one that started before it, so a claim that
## couldn't be written, or one left by a copy that's gone, can't close the
## copy you've just started.

const PATH := "user://running.txt"
## How often a running copy checks whether a newer one has started.
const CHECK_EVERY := 2.0

var path := PATH
var _me := {}


func _ready() -> void:
	_me = {started = int(Time.get_unix_time_from_system() * 1000.0), pid = OS.get_process_id()}
	claim(path, _me)
	var timer := Timer.new()
	timer.wait_time = CHECK_EVERY
	timer.autostart = true
	timer.timeout.connect(_check)
	add_child(timer)


func _check() -> void:
	var other := read(path)
	if newer(other, _me):
		print("[one copy] a newer copy of the game (process %d) has started, so this one is closing" % other.pid)
		get_tree().quit()  # GameState saves on the way out
	elif other != _me:
		claim(path, _me)  # missing, older or never written: it's ours


## Marks `me` ({started (unix ms), pid}) as the copy that's running.
static func claim(at: String, me: Dictionary) -> void:
	var file := FileAccess.open(at, FileAccess.WRITE)
	if file:
		file.store_string("%d %d" % [me.started, me.pid])


## The copy that last claimed it ({started, pid}), or {} if none.
static func read(at: String) -> Dictionary:
	if not FileAccess.file_exists(at):
		return {}
	var parts := FileAccess.get_file_as_string(at).strip_edges().split(" ")
	if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
		return {}
	return {started = parts[0].to_int(), pid = parts[1].to_int()}


## Whether `other` is a different copy that started after `me`.
static func newer(other: Dictionary, me: Dictionary) -> bool:
	if other.is_empty() or other.pid == me.pid:
		return false
	if other.started != me.started:
		return other.started > me.started
	return other.pid > me.pid
