class_name Vehicle
extends RefCounted
## Base class for everything the pilot can ride, including going on foot.
##
## A vehicle decides how the buddy moves (by changing `buddy.pos`, the OS
## window's position) and how it's drawn. Drawing happens in "art pixels":
## the window is a 48x48 grid of them, always drawn facing right; the buddy
## mirrors it when facing left and rotates it around `pivot`. Images have
## Buddy.ART_RES pixels per art pixel, so draw them with buddy.draw_art().
##
## This base class implements ground movement (idle, drive, fall, bounce),
## which the on-foot, car and boat vehicles use as is.

enum Motion { IDLE, MOVE, FALL }

const GRAVITY := 2000.0
const BOUNCE := 0.35
const MIN_BOUNCE_SPEED := 600.0
const JUMP_VELOCITY := Vector2(200.0, -900.0)
const SMOKE := Color(0.85, 0.85, 0.9, 0.8)

var buddy: Buddy
var info: Dictionary

# Layout in art pixels, facing right. Set these in setup().
var origin := Vector2.ZERO  ## top-left of the vehicle sprites
var pilot_at := Vector2.ZERO  ## top-left of the pilot canvas (16x22 art px)
## Where the front hand and anything it holds move to, seated, so they show
## over the side of the ride rather than hide behind it (zero: stays put).
var hold_up := Vector2.ZERO
var body := Rect2()  ## visible area: keeps it on screen and is the clickable area
var pivot := Vector2(24, 24)  ## rotation centre
var exhaust := Vector2.ZERO  ## where smoke and boost flames come out
var afloat := false  ## on water: the scenery shows a riverbank instead of the road
var on_rails := false  ## a train: the scenery lays track instead of the road
var headlight := Vector2.ZERO  ## where its headlight shines from after dark, if it has one
var taillight := Vector2.ZERO  ## where its red tail lamp glows after dark, if it has one
## Small lamps lit after dark: [where (art px), colour, glow radius, how],
## where how is STEADY, BLINK (a quick flash now and then), FLICKER (a
## flame) or 0 and up (a chase: the lamps light in turn, in that order).
var lamps: Array = []
var lit_windows: Array = []  ## Rect2s (art px) that glow warm after dark
const STEADY := -1
const BLINK := -2
const FLICKER := -3
const WINDOW_LIGHT := Color(1.0, 0.86, 0.45)
var speed := 60.0  ## base speed in screen pixels per second

var motion := Motion.FALL
var motion_time := 0.0
var motion_duration := 0.0
## The way the trip goes: the road scrolls this way and the buddy faces it.
const FORWARD := 1.0
## Left facing back the way it came (thrown, bounced or hopped that way, or an
## airboat spun round), it turns round to face along the road again after
## this long settled, or straight away once typed at, so it never stands
## facing backwards while the road goes by.
const TURN_FORWARD_AFTER := 1.0
var _backwards_for := 0.0
var rotation := 0.0  ## radians; negative tips the nose up
var offset := Vector2.ZERO  ## visual-only offset such as bobbing, art px
var frame := 0

var back: Array = []  ## frames drawn behind the pilot: [{paint, lines}]
var front: Array = []  ## frames drawn in front of the pilot


## Set up layout and load art.
func setup() -> void:
	pass


## Called when the loadout changes but the vehicle stays the same (e.g. a new decal).
func refresh() -> void:
	pass


## Called once the vehicle is placed on screen.
func start() -> void:
	set_motion(Motion.IDLE if buddy.on_floor() else Motion.FALL)


## Called every frame while awake and not being dragged.
func process(delta: float) -> void:
	motion_time += delta
	match motion:
		Motion.IDLE:
			if not buddy.on_floor():
				set_motion(Motion.FALL)
				return
			_backwards_for = _backwards_for + delta if buddy.facing != FORWARD else 0.0
			if should_face_forward(buddy.facing, buddy.heat > 0.0, _backwards_for):
				buddy.facing = FORWARD
				_backwards_for = 0.0
				buddy.squash(-0.08)  # a little hop round
			if buddy.heat > 0.4:
				set_motion(Motion.MOVE)  # only ever moves when typed at
		Motion.MOVE:
			drive(delta)
		Motion.FALL:
			fall(delta)


## Whether a buddy settled on the ground, facing `facing`, turns round to face
## along the road: when it faces backwards and is being typed at (so the road
## is moving), or has been facing backwards for `backwards_for` seconds.
static func should_face_forward(facing: float, typed_at: bool, backwards_for: float) -> bool:
	return facing != FORWARD and (typed_at or backwards_for >= TURN_FORWARD_AFTER)


## Called every frame, even while dragged or asleep. For animation only.
func animate(_delta: float) -> void:
	pass


func on_release(velocity: Vector2) -> void:
	buddy.velocity = velocity
	set_motion(Motion.FALL)


func on_double_click() -> void:
	jump()


## Asked to settle down so the buddy can sleep. Flying vehicles should land.
func rest() -> void:
	if motion == Motion.MOVE:
		set_motion(Motion.IDLE)


func is_resting() -> bool:
	return motion == Motion.IDLE and buddy.on_floor()


func is_moving() -> bool:
	return motion == Motion.MOVE


## Things the buddy might say while using this vehicle.
func chatter() -> Array:
	return []


func current_speed() -> float:
	return speed * GameState.speed_multiplier() * (1.0 + buddy.heat * 0.6)


func draw() -> void:
	draw_layer(back)
	buddy.draw_pilot(pilot_at)
	draw_layer(front)


func draw_layer(frames: Array, at := origin) -> void:
	if frames.is_empty():
		return
	var f: Dictionary = frames[frame % frames.size()]
	if f.paint:
		buddy.draw_art(f.paint, at, buddy.paint)
		buddy.draw_dirt(f.paint, at)
	if f.lines:
		buddy.draw_art(f.lines, at)


# --- Ground movement --------------------------------------------------------

func set_motion(new_motion: Motion) -> void:
	motion = new_motion
	motion_time = 0.0
	match new_motion:
		Motion.IDLE:
			buddy.velocity = Vector2.ZERO
			motion_duration = randf_range(1.5, 4.0)
		Motion.MOVE:
			motion_duration = randf_range(3.0, 8.0)
			buddy.facing = FORWARD


## Going along the road: always forward, and in place, with the road
## scrolling past underneath, so the buddy stays where you put them.
func drive(_delta: float) -> void:
	if not buddy.on_floor():
		set_motion(Motion.FALL)
		return
	buddy.facing = FORWARD
	# Keep going while being typed at, and stop soon after.
	if motion_time > 0.5 and buddy.heat < 0.2:
		set_motion(Motion.IDLE)


func fall(delta: float) -> void:
	# Falls, bounces and jumps are as high as ever next to the buddy,
	# whatever its size, and take as long.
	var size := Buddy.size_ratio().y
	buddy.velocity.y += GRAVITY * size * delta
	var from := buddy.pos
	buddy.pos += buddy.velocity * delta
	buddy.catch_ledge(from)  # onto another window's top edge, if it passes one
	if keep_on_screen():
		landed(buddy.velocity.y / size)
		if buddy.velocity.y > MIN_BOUNCE_SPEED * size:
			buddy.velocity.y = -buddy.velocity.y * BOUNCE
			buddy.velocity.x *= 0.7
		else:
			set_motion(Motion.IDLE)
	if absf(buddy.velocity.x) > 1.0:
		buddy.facing = signf(buddy.velocity.x)
	buddy.apply_position()


## Bounces off the screen edges and ceiling. Returns true if it hit the floor
## (the road, or the top of the window it's landed on).
func keep_on_screen() -> bool:
	var bounds := buddy.bounds()
	if buddy.pos.x < bounds.position.x:
		buddy.pos.x = bounds.position.x
		buddy.velocity.x = absf(buddy.velocity.x) * BOUNCE
	elif buddy.pos.x > bounds.end.x:
		buddy.pos.x = bounds.end.x
		buddy.velocity.x = -absf(buddy.velocity.x) * BOUNCE
	if buddy.pos.y < bounds.position.y:
		buddy.pos.y = bounds.position.y
		buddy.velocity.y = absf(buddy.velocity.y) * BOUNCE
	if buddy.pos.y >= bounds.end.y:
		buddy.pos.y = bounds.end.y
		return true
	return false


func jump(sound := "jump") -> void:
	buddy.velocity = Vector2(JUMP_VELOCITY.x * buddy.facing, JUMP_VELOCITY.y) * Buddy.size_ratio()
	buddy.squash(-0.18)
	set_motion(Motion.FALL)
	Sfx.play(sound)


## Hit the ground at `impact` px/s (at the usual size).
func landed(impact: float) -> void:
	if impact < 150.0:
		return
	Sfx.play("land")
	buddy.squash(clampf(impact / 3000.0, 0.08, 0.25))
	var feet := Vector2(body.get_center().x, body.end.y - 1)
	for dir in [-1.0, 1.0]:
		buddy.spawn(feet + Vector2(dir * 4, 0), Vector2(dir * 14, -3), SMOKE, 0.6, 1.0, 2.0)


# --- Art --------------------------------------------------------------------

## Loads art/vehicles/<name>_<layer><n>_{paint,lines}.png for n = 0, 1, ...
## Lights that come on after dark (window lights, wing lights), drawn over
## the vehicle in its own coordinates. `strength` is 0 at dusk to 1 at night.
func draw_lights(strength: float) -> void:
	if taillight != Vector2.ZERO and motion != Motion.FALL:
		draw_light(taillight + offset, Color(1.0, 0.22, 0.18), strength, 2.0)
	for window in lit_windows:
		buddy.draw_rect(Rect2(window.position + offset, window.size), Color(WINDOW_LIGHT, 0.85 * strength))
	var chase := 0
	for lamp in lamps:
		chase += 1 if lamp[3] >= 0 else 0
	var t: float = buddy.anim_time
	for lamp in lamps:
		var power := strength
		match lamp[3]:
			STEADY:
				pass
			BLINK:
				if fmod(t + lamp[0].x * 0.03, 1.4) > 0.22:
					power *= 0.25
			FLICKER:
				power *= 0.75 + 0.25 * sin(t * 11.0) * sin(t * 7.3)
			_:
				power *= 1.0 if int(t * 5.0) % chase == lamp[3] else 0.35
		draw_light(lamp[0] + offset, lamp[1], power, lamp[2])


## A small light: a bright pixel with a soft glow round it.
func draw_light(at: Vector2, color: Color, strength: float, glow := 1.6) -> void:
	buddy.draw_circle(at, glow, Color(color, 0.3 * strength))
	buddy.draw_rect(Rect2(at - Vector2(0.4, 0.4), Vector2(0.8, 0.8)), Color(color, strength))


static func load_frames(vehicle_name: String, layer: String) -> Array:
	var frames := []
	while true:
		var base := "res://art/vehicles/%s_%s%d" % [vehicle_name, layer, frames.size()]
		var paint: Texture2D = load(base + "_paint.png") if ResourceLoader.exists(base + "_paint.png") else null
		var lines: Texture2D = load(base + "_lines.png") if ResourceLoader.exists(base + "_lines.png") else null
		if paint == null and lines == null:
			break
		frames.append({paint = paint, lines = lines})
	return frames
