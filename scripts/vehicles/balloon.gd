extends "res://scripts/vehicles/spaceship.gd"
## Drifts slowly around the screen on the breeze, swaying a little, and
## sometimes floats over to your mouse. The burner fires now and then, lighting
## up the envelope from inside. Double-click to fire it.

const FLAME := Color("ffb347")
const FLAME_CORE := Color("fff1a8")
const GLOW := Color("ffd04a")

var _burn := 0.0
var _next_burn := 2.0


func setup() -> void:
	back = load_frames("balloon", "back")
	front = load_frames("balloon", "front")
	origin = Vector2(12, 4)
	pilot_at = Vector2(16, 22)
	hold_up = Vector2(1, -5)  # the front hand, over the side
	body = Rect2(12, 4, 24, 40)
	pivot = Vector2(24, 24)
	exhaust = Vector2(24, 25)
	speed = 55.0
	lamps = [[Vector2(24.0, 23.5), Color(1.0, 0.6, 0.25), 4.5, FLICKER]]


func chatter() -> Array:
	return ["Up, up and away!", "What a view.", "Hold on to your hat!", "Just going where the wind goes.",
		"Hello down there!"]


func on_double_click() -> void:
	Sfx.play("burner")
	_burn = 1.2
	buddy.velocity.y -= 60.0


func animate(delta: float) -> void:
	frame = 0
	var flying := phase != Phase.LANDED
	offset.y = roundf(sin(buddy.anim_time * 1.3) * 1.2) if flying else 0.0
	# A gentle sway, leaning a little into the way it's drifting.
	var lean := clampf(buddy.velocity.x / 400.0, -0.05, 0.05) * buddy.facing
	rotation = (sin(buddy.anim_time * 0.9) * 0.035 + lean) if flying else 0.0
	if not flying:
		_burn = 0.0
		return
	_next_burn -= delta
	if _next_burn <= 0.0:
		_next_burn = randf_range(3.0, 7.0)
		_burn = 0.5
	if _burn > 0.0:
		_burn -= delta
		for i in 2:
			var color := FLAME_CORE if randf() < 0.4 else FLAME
			buddy.spawn(Vector2(randf_range(23, 25), 25), Vector2(randf_range(-4, 4), -30), color, 0.3, 1.0, 0.0, 0.0, true)


## While the burner fires, the envelope glows from inside: faintly by day,
## brightly after dark.
func draw() -> void:
	draw_layer(back)
	if _burn > 0.0:
		var flicker := 0.8 + 0.2 * sin(buddy.anim_time * 40.0)
		var dark := Scenery.darkness(Scenery.hour())
		var glow := minf(_burn, 0.4) / 0.4 * flicker * lerpf(0.55, 0.85, dark)
		# Kept inside the envelope: its lower half, round the burner.
		buddy.draw_circle(Vector2(24, 15), 7.5, Color(GLOW, glow * 0.4))
		buddy.draw_circle(Vector2(24, 18.5), 4.5, Color(FLAME_CORE, glow * 0.55))
	buddy.draw_pilot(pilot_at)
	draw_layer(front)
