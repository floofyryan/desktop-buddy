extends Vehicle
## Sails along the bottom of the screen on its own patch of sea.

const WATER := Color("3f8fd9")
const WATER_DARK := Color("2f6cb8")
const WATER_LIGHT := Color("7cc4f0")
const FOAM := Color("eaf8ff")
const SEA_LEFT := 4
const SEA_RIGHT := 44
const SEA_LEVEL := 43

var _foam_timer := 0.0


func setup() -> void:
	back = load_frames("boat", "back")
	front = load_frames("boat", "front")
	origin = Vector2(8, 24)
	pilot_at = Vector2(26, 22)
	hold_up = Vector2(1, -5)  # the front hand, over the side
	body = Rect2(4, 23, 40, 25)
	pivot = Vector2(24, 40)
	exhaust = Vector2(9, 42)
	speed = 55.0
	afloat = true
	lamps = [[Vector2(21.0, 24.5), Color(1.0, 0.97, 0.85), 1.6, STEADY]]
	lit_windows = [Rect2(14.5, 39.0, 1.0, 1.0), Rect2(19.5, 39.0, 1.0, 1.0)]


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
	buddy.squash(0.15)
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


## Little waves around the hull, in half art pixels like the art. The boat
## bobs but the sea doesn't, so undo the offset.
func _draw_sea() -> void:
	var t := buddy.anim_time
	var px := 1.0 / Buddy.ART_RES
	var bottom := 48.0 - offset.y
	for i in int((SEA_RIGHT - SEA_LEFT) * Buddy.ART_RES):
		var x := SEA_LEFT + i * px
		var top := SEA_LEVEL - offset.y + snappedf(sin(x * 0.6 + t * 3.0) * 0.75, px)
		var edge := minf(x - SEA_LEFT, SEA_RIGHT - px - x)  # taper the ends
		top += snappedf(maxf(0.0, 3.0 - edge), px)
		buddy.draw_rect(Rect2(x, top, px, px), FOAM)
		buddy.draw_rect(Rect2(x, top + px, px, px), WATER_LIGHT)
		buddy.draw_rect(Rect2(x, top + px * 2, px, bottom - top - px * 2), WATER)
		# Glints drifting across the water.
		var glint := int(i + t * 6.0) % 23
		if glint == 0:
			buddy.draw_rect(Rect2(x, top + px * 4, px * 2, px), WATER_LIGHT)
		elif glint == 11:
			buddy.draw_rect(Rect2(x, top + px * 6, px * 3, px), WATER_DARK)
