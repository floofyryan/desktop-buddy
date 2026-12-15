extends SceneTree
## Times what grows with the trips' data: reading the towns and their marks,
## the achievement checks after each key, and the big map's draw at each zoom.
## From the project folder:
##
##     godot --headless --path . --script res://tools/profile/profile.gd
##
## Headless, frames are held to 60 a second, so the map is timed in _draw
## itself (timed_map.gd). Uses its own save, as the tests do.

func ms(t0: int) -> String:
	return "%.2f ms" % ((Time.get_ticks_usec() - t0) / 1000.0)


## A mouse move with the left button held down.
func _drag_event(by: Vector2) -> InputEventMouseMotion:
	var event := InputEventMouseMotion.new()
	event.relative = by
	event.position = Vector2(500, 300)
	event.button_mask = MOUSE_BUTTON_MASK_LEFT
	return event


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var GS = root.get_node("GameState")
	var MS = load("res://scripts/map_shapes.gd")
	var R = load("res://scripts/route.gd")
	# GameState._ready already ran _check_achievements, so the data is loaded:
	# time it again from cold by clearing the caches.
	MS._route_towns = []
	R._town_marks = {}
	R._road_marks = {}
	var t := Time.get_ticks_usec()
	R.town_marks()
	print("town_marks build: ", ms(t))
	t = Time.get_ticks_usec()
	MS.route_towns()
	print("route_towns.json parse (big map only): ", ms(t))
	t = Time.get_ticks_usec()
	for trip in R.TRIPS:
		R.road_marks(trip)
	print("road_marks all trips: ", ms(t))

	# Most of the way through: 7 trips done, on the last one.
	for trip in R.TRIPS:
		GS.trips_done[trip.id] = 1
	GS.trips_done.erase("newengland")
	GS.trip_id = "newengland"
	GS.trip_at = int(R.feet_at(R.TRIPS[-1].stops[-1]) * 0.5)
	GS._passed_cache = {}
	t = Time.get_ticks_usec()
	var towns: int = GS.towns_passed()
	var roads: int = GS.roads_driven()
	print("counts cold (", roads, " roads, ", towns, " towns): ", ms(t))
	t = Time.get_ticks_usec()
	for i in 1000:
		GS.towns_passed()
		GS.roads_driven()
	print("counts warm x1000: ", ms(t))
	var C = load("res://scripts/catalog.gd")
	var stats := {}
	for ach in C.ACHIEVEMENTS:
		stats[ach.stat] = true
	for stat in stats:
		t = Time.get_ticks_usec()
		for i in 100:
			GS.stat_value(stat)
		print("  stat ", stat, ": %.3f ms" % ((Time.get_ticks_usec() - t) / 100000.0))
	t = Time.get_ticks_usec()
	for i in 100:
		GS._check_achievements()
	print("_check_achievements: %.3f ms" % ((Time.get_ticks_usec() - t) / 100000.0))
	GS.settings.roadside = false
	t = Time.get_ticks_usec()
	for i in 1000:
		GS.add_keys(1)
	print("add_keys(1) x1000 (all achievement checks): ", ms(t))

	var win := Window.new()
	win.size = Vector2i(1100, 700)
	root.add_child(win)
	var map = load("res://tools/profile/timed_map.gd").new()
	map.zoomable = true
	map.size = Vector2(1100, 660)
	win.add_child(map)
	for i in 5:
		await process_frame
	# A frame with nothing to redraw, to take off.
	var base := 0
	for i in 10:
		t = Time.get_ticks_usec()
		await process_frame
		base += Time.get_ticks_usec() - t
	base /= 10
	print("idle frame: %.2f ms" % (base / 1000.0))
	map._following = true
	for zoom in [1.0, 2.0, 2.5, 3.0, 4.0, 6.0]:
		map._zoom = zoom
		map._base_cache = {}
		map._shape_cache = {}
		map.draw_us.clear()
		map.queue_redraw()
		await process_frame
		for i in 8:
			map.queue_redraw()
			await process_frame
		var first: int = map.draw_us[0]
		var rest: Array = map.draw_us.slice(1)
		rest.sort()
		print("map zoom %.1f: first %.1f ms, redraw median %.1f ms (%d draws)" % [zoom, first / 1000.0, rest[rest.size() / 2] / 1000.0, rest.size()])
	# Dragging: the map moves a little every frame.
	map._following = false
	for zoom in [1.0, 2.5, 4.0]:
		map._zoom = zoom
		map._pan = Vector2.ZERO
		map.queue_redraw()
		await process_frame
		map.draw_us.clear()
		map._dragging = true
		for i in 16:
			map._gui_input(_drag_event(Vector2(-6, -3)))
			await process_frame
		map._dragging = false
		var drags: Array = map.draw_us.duplicate()
		drags.sort()
		print("map drag at zoom %.1f: median %.1f ms, worst %.1f ms (%d draws)" % [zoom, drags[drags.size() / 2] / 1000.0,
				drags[-1] / 1000.0, drags.size()])
	print("static mem MB ", snappedf(OS.get_static_memory_usage() / 1048576.0, 0.1))
	quit()
