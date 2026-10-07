extends Node
## Autoload: receives keystroke *counts* from tools/key_counter.py.
##
## Godot only sees keys typed while its own window is focused, so a small
## helper process listens system-wide and reports how many keys were pressed
## (never which ones) over a localhost TCP connection. We start the helper
## ourselves unless one is already running and connects on its own.
##
## On Windows the helper also hides the buddy's window from the taskbar and
## Alt-Tab, which Godot can't do by itself.

signal keys_typed(count: int)
signal connection_changed(connected: bool)

const PORT := 47811
const HELPER_SCRIPT := "key_counter.py"
const HELPER_EXE := "key_counter.exe"
## Give a manually started helper (which retries every 2 s) a chance to connect
## before we launch our own, so keys aren't counted twice.
const LAUNCH_DELAY := 3.0

var connected := false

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
		return

	_set_connected(true)
	var available := _peer.get_available_bytes()
	if available > 0:
		_buffer += _peer.get_utf8_string(available)
		var lines := _buffer.split("\n")
		_buffer = lines[-1]  # Keep any partial line for next time.
		var total := 0
		for i in lines.size() - 1:
			total += lines[i].to_int()
		if total > 0:
			keys_typed.emit(total)


func helper_path() -> String:
	if OS.has_feature("editor"):
		return ProjectSettings.globalize_path("res://tools/" + HELPER_SCRIPT)
	# Exported builds: ship key_counter.py next to the executable.
	return OS.get_executable_path().get_base_dir().path_join(HELPER_SCRIPT)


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


func send_command(command: String) -> void:
	if _peer:
		_peer.put_data((command + "\n").to_utf8_buffer())
