extends "res://scripts/trip_map.gd"
## The trip map, timing how long each frame's drawing takes, all its layers
## together (see profile.gd).
var draw_us := []
var _frame_seen := -1
var _started := 0


func _begin() -> void:
	_started = Time.get_ticks_usec()


func _end() -> void:
	var spent := Time.get_ticks_usec() - _started
	if Engine.get_process_frames() != _frame_seen:
		_frame_seen = Engine.get_process_frames()
		draw_us.append(spent)
	else:
		draw_us[-1] += spent


func _draw() -> void:
	_begin()
	super()
	_end()


func _draw_sheet() -> void:
	_begin()
	super()
	_end()


func _draw_frame() -> void:
	_begin()
	super()
	_end()


func _draw_terrain_layer() -> void:
	_begin()
	super()
	_end()
