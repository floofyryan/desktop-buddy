extends Node
## A check of full-screen hiding on a real Windows desktop (a CI runner):
## put a full-screen window up, see that the buddy hides; take it down, see
## that the buddy comes back without taking the focus; and see that a
## maximised window leaves it be. Added as an autoload only on the runner.

var _thread := Thread.new()
var _out := []
var _t0 := Time.get_ticks_msec()


func _log(text: String) -> void:
	print("FSCHECK %6.1fs %s" % [(Time.get_ticks_msec() - _t0) / 1000.0, text])


func _ready() -> void:
	KeyCounter.connection_changed.connect(func(on): _log("key counter connected: %s" % on))
	KeyCounter.fullscreen_changed.connect(func(on): _log("counter says full screen: %s" % on))
	_run.call_deferred()


func _run() -> void:
	for i in 80:
		if KeyCounter.connected:
			break
		await get_tree().create_timer(0.5).timeout
	if not KeyCounter.connected:
		_log("RESULT key counter never connected")
		get_tree().quit()
		return
	await get_tree().create_timer(3.0).timeout
	var buddy = get_tree().root.get_node_or_null("Buddy")
	if buddy:
		buddy.get_window().visibility_changed.connect(func(): _log("godot window visible: %s" % buddy.get_window().visible))
	var hwnd := DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)
	_log("buddy hwnd %d at %s" % [hwnd, DisplayServer.window_get_position()])
	var script := ProjectSettings.globalize_path("res://fullscreen_check.ps1")
	_thread.start(func():
		OS.execute("powershell", ["-NoProfile", "-ExecutionPolicy", "Bypass", "-File", script, "-buddy", str(hwnd),
				"-out", OS.get_environment("FSCHECK_OUT")], _out, true))
	var last := false
	var started := Time.get_ticks_msec()
	while _thread.is_alive() and Time.get_ticks_msec() - started < 120000:
		await get_tree().create_timer(0.25).timeout
		var now: bool = buddy.is_out_of_the_way() if buddy else false
		if now != last:
			last = now
			_log("buddy out of the way: %s (quiet: %s)" % [now, GameState.quiet()])
	if _thread.is_alive():
		_log("RESULT the check script didn't finish; see results.txt in the artifact")
		get_tree().quit()
		return
	_thread.wait_to_finish()
	for chunk in _out:
		for line in str(chunk).split("\n"):
			if line.strip_edges() != "":
				_log("ps: " + line.strip_edges())
	get_tree().quit()
