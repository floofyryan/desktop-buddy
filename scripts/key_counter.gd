extends Node
## Autoload: receives keystroke *counts* from tools/key_counter.py.
##
## Godot only sees keys typed while its own window is focused, so a small
## helper process listens system-wide and reports how many keys were pressed
## (never which ones) over a localhost TCP connection. We start the helper
## ourselves unless one is already running and connects on its own.
##
## On Windows the helper also hides the buddy's window from the taskbar and
## Alt-Tab, which Godot can't do by itself, and tells us when another program
## is running full screen on the buddy's screen ("fullscreen 1" / "fullscreen
## 0", only a yes or no), so the buddy can get out of the way. It hides and
## shows the buddy's window for us too: Godot can't hide its main window.

signal keys_typed(count: int)
signal connection_changed(connected: bool)
## Another program went full screen on the buddy's screen, or stopped.
signal fullscreen_changed(on: bool)

const PORT := 47811
const HELPER_SCRIPT := "key_counter.py"
const HELPER_EXE := "key_counter.exe"
## Give a manually started helper (which retries every 2 s) a chance to connect
## before we launch our own, so keys aren't counted twice.
const LAUNCH_DELAY := 3.0

var connected := false
## Whether another program is running full screen on the buddy's screen
## (as the helper last said; false while it isn't connected).
var other_app_fullscreen := false

var _server := TCPServer.new()
var _peer: StreamPeerTCP
var _buffer := ""
var _helper_pid := -1


func _ready() -> void:
	var err := _server.listen(PORT, "127.0.0.1")
	if err != OK:
		push_warning("Key counter: could not listen on port %d (%s)." % [PORT, error_string(err)])
		return
	get_tree().create_timer(LAUNCH_DELAY).timeout.connect(_launch_helper_if_needed)


func _exit_tree() -> void:
	if _helper_pid > 0:
		OS.kill(_helper_pid)


func _process(_delta: float) -> void:
	if _server.is_connection_available():
		var incoming := _server.take_connection()
		if _peer == null:
			_peer = incoming
		else:
			incoming.disconnect_from_host()  # Only one helper at a time.

	if _peer == null:
		return

	_peer.poll()
	if _peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
		_peer = null
		_set_connected(false)
		_set_fullscreen(false)
		return

	_set_connected(true)
	var available := _peer.get_available_bytes()
	if available > 0:
		_buffer += _peer.get_utf8_string(available)
		var lines := _buffer.split("\n")
		_buffer = lines[-1]  # Keep any partial line for next time.
		var heard := read_lines(lines.slice(0, lines.size() - 1))
		if heard.fullscreen != null:
			_set_fullscreen(heard.fullscreen)
		if heard.keys > 0:
			keys_typed.emit(heard.keys)


## What whole lines from the helper say: {keys (how many were typed),
## fullscreen (true or false if it said, otherwise null)}.
static func read_lines(lines: Array) -> Dictionary:
	var heard := {keys = 0, fullscreen = null}
	for line: String in lines:
		if line.begins_with("fullscreen "):
			heard.fullscreen = line.get_slice(" ", 1) == "1"
		elif line.is_valid_int():
			heard.keys += maxi(line.to_int(), 0)
	return heard


func _set_fullscreen(value: bool) -> void:
	if other_app_fullscreen == value:
		return
	other_app_fullscreen = value
	fullscreen_changed.emit(value)


## Hides the buddy's window (or shows it again, without taking the focus).
## Only on Windows, through the helper; true if it was asked.
func show_window(show: bool) -> bool:
	if _peer == null or OS.get_name() != "Windows":
		return false
	send_command("%s %d" % ["show_window" if show else "hide_window",
			DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)])
	return true


func helper_path() -> String:
	if OS.has_feature("editor"):
		return ProjectSettings.globalize_path("res://tools/" + HELPER_SCRIPT)
	# Exported builds: ship key_counter.py next to the executable, or on a
	# Mac next to the app (the executable is inside it, in Contents/MacOS).
	var beside := OS.get_executable_path().get_base_dir().path_join(HELPER_SCRIPT)
	if OS.get_name() == "macOS" and not FileAccess.file_exists(beside):
		return OS.get_executable_path().get_base_dir().path_join("../../..").simplify_path().path_join(HELPER_SCRIPT)
	return beside


## Release builds ship a standalone key_counter.exe (no Python needed).
func helper_exe_path() -> String:
	return OS.get_executable_path().get_base_dir().path_join(HELPER_EXE)


func _launch_helper_if_needed() -> void:
	if connected:
		return
	var helper_args := ["--port", str(PORT), "--exit-with-game"]
	if not OS.has_feature("editor") and FileAccess.file_exists(helper_exe_path()):
		_helper_pid = OS.create_process(helper_exe_path(), helper_args)
		if _helper_pid > 0:
			return

	var script := helper_path()
	if not FileAccess.file_exists(script):
		push_warning("Key counter: helper not found at %s" % script)
		return
	# pythonw/pyw run without opening a console window on Windows.
	var pythons := ["pythonw", "pyw", "python"] if OS.get_name() == "Windows" else ["python3", "python"]
	if OS.get_name() == "macOS":
		# An app opened from the Finder doesn't get the Terminal's PATH, and
		# starting a program that isn't there still "works" (it fails after),
		# so use the first Python that's there.
		for path in ["/opt/homebrew/bin/python3", "/usr/local/bin/python3", "/usr/bin/python3"]:
			if FileAccess.file_exists(path):
				pythons = [path]
				break
	for python in pythons:
		_helper_pid = OS.create_process(python, [script] + helper_args)
		if _helper_pid > 0:
			return
	push_warning("Key counter: could not start Python. See README.md.")


func _set_connected(value: bool) -> void:
	if connected == value:
		return
	connected = value
	connection_changed.emit(value)
	if value and OS.get_name() == "Windows":
		var hwnd := DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)
		send_command("hide_from_taskbar %d" % hwnd)
		send_command("watch_fullscreen %d" % hwnd)


func send_command(command: String) -> void:
	if _peer:
		_peer.put_data((command + "\n").to_utf8_buffer())
