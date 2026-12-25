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
## Asked to (watch_windows), it also says where other windows' top edges can
## be seen ("ledges", positions only), for the buddy to land and sit on.
##
## Asked to (hide_shortcut 1), it also listens for the shortcut that hides
## the buddy for a while (Hiding.shortcut_text()) and says "hide_shortcut"
## when it's pressed: on Windows, Windows itself tells it (RegisterHotKey),
## so it still never looks at which keys you press. It says "hide_shortcut
## taken" if another program has the shortcut already.
##
## Asked to (watch_mouse), it also says how much the mouse was used ("mouse
## <seconds> <clicks>", amounts only: never where, or what was clicked).

signal keys_typed(count: int)
signal connection_changed(connected: bool)
## Another program went full screen on the buddy's screen, or stopped.
signal fullscreen_changed(on: bool)
## Where other windows' top edges can be seen changed (see `ledges`).
signal ledges_changed()
## The shortcut that hides the buddy for a while was pressed.
signal hide_shortcut_pressed()
## The mouse was used in this many seconds, with this many clicks (only
## while watch_mouse is on).
signal mouse_used(seconds: int, clicks: int)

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
## The stretches of other windows' top edges that can be seen, as the helper
## last said: [{id, left, right, y}] in screen pixels (Godot's, the same as
## the buddy window's position). Empty unless watching (Windows only).
var ledges: Array = []
var _watching_windows := false
## Whether another program has the hide shortcut already (so the helper
## can't hear it).
var shortcut_taken := false
var _hide_shortcut := false
var _watching_mouse := false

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
		_set_ledges([])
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
		if heard.ledges != null:
			_set_ledges(heard.ledges)
		if heard.shortcut_taken != null:
			shortcut_taken = heard.shortcut_taken
		for i in heard.shortcut:
			hide_shortcut_pressed.emit()
		if heard.keys > 0:
			keys_typed.emit(heard.keys)
		if heard.mouse_seconds > 0 or heard.mouse_clicks > 0:
			mouse_used.emit(heard.mouse_seconds, heard.mouse_clicks)


## What whole lines from the helper say: {keys (how many were typed),
## fullscreen (true or false if it said, otherwise null), ledges (the
## latest [{id, left, right, y}] if it said, otherwise null), mouse_seconds
## and mouse_clicks (how much the mouse was used), shortcut (how many times
## the hide shortcut was pressed), shortcut_taken (true or false if it said
## whether another program has the shortcut, otherwise null)}.
static func read_lines(lines: Array) -> Dictionary:
	var heard := {keys = 0, fullscreen = null, ledges = null, mouse_seconds = 0, mouse_clicks = 0, shortcut = 0,
			shortcut_taken = null}
	for line: String in lines:
		if line == "hide_shortcut":
			heard.shortcut += 1
		elif line.begins_with("hide_shortcut "):
			heard.shortcut_taken = line.get_slice(" ", 1) == "taken"
		elif line.begins_with("mouse "):
			var parts := line.split(" ", false)
			if parts.size() == 3 and parts[1].is_valid_int() and parts[2].is_valid_int():
				heard.mouse_seconds += maxi(parts[1].to_int(), 0)
				heard.mouse_clicks += maxi(parts[2].to_int(), 0)
		elif line.begins_with("fullscreen "):
			heard.fullscreen = line.get_slice(" ", 1) == "1"
		elif line == "ledges" or line.begins_with("ledges "):
			heard.ledges = read_ledges(line)
		elif line.is_valid_int():
			heard.keys += maxi(line.to_int(), 0)
	return heard


## A "ledges id,left,right,y ..." line as [{id, left, right, y}], leaving
## out anything that doesn't read right.
static func read_ledges(line: String) -> Array:
	var found := []
	for entry in line.split(" ", false).slice(1):
		var parts := entry.split(",")
		if parts.size() != 4 or not Array(parts).all(func(part: String): return part.is_valid_int()):
			continue
		var ledge := {id = parts[0].to_int(), left = parts[1].to_float(), right = parts[2].to_float(),
				y = parts[3].to_float()}
		if ledge.right > ledge.left:
			found.append(ledge)
	return found


func _set_ledges(value: Array) -> void:
	if value == ledges:
		return
	ledges = value
	ledges_changed.emit()


## Starts or stops hearing where other windows' top edges are (`ledges`).
## Only on Windows, through the helper.
func watch_windows(on: bool) -> void:
	if on == _watching_windows:
		return
	_watching_windows = on
	_send_watch_windows()
	if not on:
		_set_ledges([])


func _send_watch_windows() -> void:
	if _peer == null or OS.get_name() != "Windows":
		return
	send_command("watch_windows %d" % (DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)
			if _watching_windows else 0))


## Starts or stops listening for the hide shortcut everywhere (through the
## helper; see Hiding).
func listen_for_hide_shortcut(on: bool) -> void:
	if on == _hide_shortcut:
		return
	_hide_shortcut = on
	if not on:
		shortcut_taken = false
	send_command("hide_shortcut %d" % int(on))
## Starts or stops hearing how much the mouse is used (`mouse_used`). Off,
## the helper throws away what it counted.
func watch_mouse(on: bool) -> void:
	if on == _watching_mouse:
		return
	_watching_mouse = on
	send_command("watch_mouse %d" % int(on))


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


## Whether the buddy's window shows in the taskbar (stream mode: OBS's
## Window Capture only lists windows that do). Out of it otherwise, as a
## desktop pet should be. Windows only, through the helper.
var in_taskbar := false


func set_in_taskbar(on: bool) -> void:
	if on == in_taskbar:
		return
	in_taskbar = on
	_send_taskbar()


func _send_taskbar() -> void:
	if _peer == null or OS.get_name() != "Windows":
		return
	send_command("%s %d" % ["show_in_taskbar" if in_taskbar else "hide_from_taskbar",
			DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)])


## Puts the buddy's window behind every other window, no longer on top (it
## goes back on top when Godot's always_on_top is set again). Windows only.
func send_to_back() -> void:
	if _peer == null or OS.get_name() != "Windows":
		return
	send_command("send_to_back %d" % DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE))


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
	if value and _hide_shortcut:
		send_command("hide_shortcut 1")
	if not value:
		shortcut_taken = false
	if value:
		send_command("watch_mouse %d" % int(_watching_mouse))
	if value and OS.get_name() == "Windows":
		var hwnd := DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)
		_send_taskbar()
		send_command("watch_fullscreen %d" % hwnd)
		if _watching_windows:
			_send_watch_windows()


func send_command(command: String) -> void:
	if _peer:
		_peer.put_data((command + "\n").to_utf8_buffer())
