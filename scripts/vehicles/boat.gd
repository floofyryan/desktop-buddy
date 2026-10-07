extends Vehicle
## Sails along the bottom of the screen on its own patch of sea.

const WATER := Color("3b8fd8")
const WATER_DARK := Color("2a6fb0")
const FOAM := Color("e0f4ff")
const SEA_LEFT := 4
const SEA_RIGHT := 44
const SEA_LEVEL := 43

var _foam_timer := 0.0


func setup() -> void:
	back = load_frames("boat", "back")
	front = load_frames("boat", "front")
	origin = Vector2(8, 24)
	pilot_at = Vector2(26, 22)
	body = Rect2(4, 23, 40, 25)
	pivot = Vector2(24, 40)
	exhaust = Vector2(9, 42)
	speed = 55.0


func chatter() -> Array:
	return ["Ahoy!", "Land ho!", "Smooth sailing.", "Yo ho ho!"]


func on_double_click() -> void:
	jump("horn")


func animate(delta: float) -> void:
	var afloat := motion != Motion.FALL
	offset.y = roundf(sin(buddy.anim_time * 2.5)) if afloat else 0.0
	if motion == Motion.MOVE:
		_foam_timer -= delta
		if _foam_timer <= 0.0:
			_foam_timer = 0.12
			buddy.spawn(Vector2(9, 42), Vector2(-12, -6), FOAM, 0.5, 1.0, 0.5, 40.0)


func landed(impact: float) -> void:
	if impact < 150.0:
		return
	Sfx.play("land")
	for i in 10:
		var dir := -1.0 if i % 2 == 0 else 1.0
		buddy.spawn(Vector2(24 + dir * randf_range(8, 18), 42), Vector2(dir * randf_range(5, 20), randf_range(-40, -20)),
				FOAM if i % 3 else WATER, 0.7, 1.0, 0.0, 120.0)


func draw() -> void:
	draw_layer(back)
	buddy.draw_pilot(pilot_at)
	draw_layer(front)
	if motion != Motion.FALL:
		_draw_sea()


## Little waves around the hull. The boat bobs but the sea doesn't, so undo the offset.
func _draw_sea() -> void:
	var t := buddy.anim_time
	for x in range(SEA_LEFT, SEA_RIGHT):
		var top := SEA_LEVEL - offset.y + roundf(sin(x * 0.6 + t * 3.0) * 0.6)
		var edge := minf(x - SEA_LEFT, SEA_RIGHT - 1 - x)  # taper the ends
		top += maxf(0.0, 3.0 - edge)
		buddy.draw_rect(Rect2(x, top, 1, 1), FOAM)
		buddy.draw_rect(Rect2(x, top + 1, 1, 48 - top - offset.y), WATER if (x + int(t * 4)) % 7 else WATER_DARK)
