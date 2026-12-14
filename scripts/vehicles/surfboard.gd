extends "res://scripts/vehicles/boat.gd"
## Surfs along the bottom of the screen on its own wave, with the swell
## curling up behind. Double-click to hop.

const CURL := Color("5aa9e6")

var _spray_timer := 0.0


func setup() -> void:
	front = load_frames("surfboard", "front")
	origin = Vector2(8, 40)
	pilot_at = Vector2(17, 19)
	body = Rect2(8, 19, 32, 29)
	pivot = Vector2(24, 42)
	exhaust = Vector2(9, 43)
	speed = 65.0
	afloat = true


func chatter() -> Array:
	return ["Cowabunga!", "Surf's up!", "Hang ten!", "Gnarly wave!", "Totally tubular!"]


func on_double_click() -> void:
	jump()


func animate(delta: float) -> void:
	var afloat := motion != Motion.FALL
	# Rides up and down the swell, more than a boat bobs.
	offset.y = roundf(sin(buddy.anim_time * 1.8) * 1.5) if afloat else 0.0
	if motion == Motion.MOVE:
		_spray_timer -= delta
		if _spray_timer <= 0.0:
			_spray_timer = 0.08
			buddy.spawn(Vector2(10, 42), Vector2(randf_range(-20, -8), randf_range(-24, -10)),
					FOAM if randf() < 0.7 else WATER_LIGHT, 0.5, 1.0, 0.0, 60.0)


func draw() -> void:
	if motion != Motion.FALL:
		_draw_curl()
	buddy.draw_pilot(pilot_at)
	draw_layer(front)
	if motion != Motion.FALL:
		_draw_sea()


## The wave rising behind the board to a steep face, with its foamy lip
## curling forward over the top. Doesn't bob with the board.
func _draw_curl() -> void:
	var t := buddy.anim_time
	var px := 1.0 / Buddy.ART_RES
	var width := 15.0
	var peak := 17.0 * (0.92 + 0.08 * sin(t * 2.0))
	var base := SEA_LEVEL - offset.y + px * 2
	for i in int(width * Buddy.ART_RES):
		var x := SEA_LEFT + i * px
		var f := i / (width * Buddy.ART_RES)  # 0 at the back, 1 at the face
		var top := snappedf(SEA_LEVEL - offset.y - peak * pow(f, 1.6), px)
		buddy.draw_rect(Rect2(x, top, px, base - top), CURL)
		buddy.draw_rect(Rect2(x, top, px, px * 2), FOAM)
		if int(i + t * 8.0) % 7 == 0:
			buddy.draw_rect(Rect2(x, top + px * 5, px, px * 4), WATER_LIGHT)
	# The lip spilling forward and down over the face.
	var crest := Vector2(SEA_LEFT + width - px, SEA_LEVEL - offset.y - peak)
	for k in 10:
		var a := k / 9.0 * PI * 0.8
		var at := crest + Vector2(sin(a) * 4.0, (1.0 - cos(a)) * 4.0)
		buddy.draw_rect(Rect2(at.snapped(Vector2(px, px)), Vector2(px * 4, px * 4)), FOAM if k % 3 else WATER_LIGHT)
