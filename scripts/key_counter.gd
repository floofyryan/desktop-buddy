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
## How long a Python gets to connect before the next one is tried.
const PYTHON_GRACE := 8.0

var connected := false
## The port the helper reports to: PORT, or another if that isn't free.
var port := PORT

var _server := TCPServer.new()
var _peer: StreamPeerTCP
var _buffer := ""
var _helper_pid := -1


func _ready() -> void:
	var err := _server.listen(PORT, "127.0.0.1")
	if err != OK:
		# Something else has it: Windows often reserves blocks of ports for
		# Hyper-V, WSL or Docker. Take any free port instead and tell the
		# helper we start which one (a helper you start yourself only knows
		# PORT, so it won't find us then).
		push_warning("Key counter: port %d isn't free (%s), using another." % [PORT, error_string(err)])
		err = _server.listen(0, "127.0.0.1")
		if err != OK:
			push_warning("Key counter: could not listen on any port (%s)." % error_string(err))
			return
	port = _server.get_local_port()
	get_tree().create_timer(LAUNCH_DELAY).timeout.connect(_launch_helper_if_needed)


func _exit_tree() -> void:
	stop_helper()


## Stops the helper we started, and on Windows anything it started too (the
## Python launcher, pyw, runs Python as a child of its own, which stopping
## the launcher alone would leave running).
func stop_helper() -> void:
	if _helper_pid <= 0:
		return
	if OS.get_name() == "Windows":
		OS.execute("taskkill", ["/PID", str(_helper_pid), "/T", "/F"])
	else:
		OS.kill(_helper_pid)
	_helper_pid = -1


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
	var helper_args := ["--port", str(port), "--exit-with-game", "--game-pid", str(OS.get_process_id())]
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
	_try_pythons(pythons, [script] + helper_args)


## Starts the helper with the first of `pythons` that runs and connects. On
## Windows "python" can be the Microsoft Store's stand-in, which starts and
## then does nothing, so one that hasn't connected after a while is stopped
## and the next one tried.
func _try_pythons(pythons: Array, args: Array) -> void:
	if connected:
		return
	stop_helper()
	for i in pythons.size():
		_helper_pid = OS.create_process(pythons[i], args)
		if _helper_pid > 0:
			var rest := pythons.slice(i + 1)
			if not rest.is_empty():
				get_tree().create_timer(PYTHON_GRACE).timeout.connect(_try_pythons.bind(rest, args))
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
