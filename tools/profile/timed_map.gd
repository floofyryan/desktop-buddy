extends "res://scripts/trip_map.gd"
var draw_us := []
func _draw() -> void:
	var t := Time.get_ticks_usec()
	super()
	draw_us.append(Time.get_ticks_usec() - t)
