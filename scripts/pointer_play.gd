class_name PointerPlay
extends RefCounted
## Your buddy playing with the mouse pointer (the "pointer_play" setting).
## While you move the pointer near them, their eyes follow it. Rest it still
## right by their head and they boop it. Wiggle it by your companion and it
## pounces. Whizz it past their head and they duck. The pointer is never
## moved or held: it's only watched.
##
## Everything here is in window art px and seconds, so the tests can drive
## it without a window; PointerPart puts it on the buddy.

## The eyes follow the pointer within this far of the head, for this long
## after it last moved (so the buddy isn't staring at a pointer you've left).
const WATCH_RADIUS := 90.0
const WATCH_FOR := 4.0
## Closer than this sideways (or below), the eyes look straight on.
const GLANCE_DEAD := 3.0

## Held within BOOP_RADIUS of the head, drifting no more than BOOP_STILL, for
## BOOP_HOLD seconds: boop! The next needs the pointer to go BOOP_REARM away.
const BOOP_RADIUS := 9.0
const BOOP_STILL := 1.5
const BOOP_HOLD := 0.9
const BOOP_REARM := 16.0

## Moved this much (art px) round your companion, within POUNCE_REACH of it,
## and it pounces. The wiggle drains at POUNCE_DECAY a second.
const POUNCE_REACH := Vector2(20, 12)
const POUNCE_WIGGLE := 80.0
const POUNCE_DECAY := 50.0
const POUNCE_COOLDOWN := 4.0

## Faster than WHOA_SPEED (art px a second), passing within WHOA_RADIUS of
## the head and out the other side: the buddy ducks.
const WHOA_SPEED := 600.0
const WHOA_RADIUS := 14.0
const WHOA_COOLDOWN := 8.0

## Where the eyes look, in image px of the pilot's art (facing right):
## x -1, 0 or 1, y 0 or 1 (down; up would cover the brows).
var glance := Vector2.ZERO
## Which way (window x, -1 or 1) the pointer was from your companion when it
## pounced.
var pounce_side := 1.0

var _since_moved := INF
var _hold := 0.0
var _hold_at := Vector2.INF
var _boop_armed := true
var _wiggle := 0.0
var _pounce_wait := 0.0
var _whoa_wait := 0.0


## One frame. `mouse`: the pointer, in window art px; `moved`: how far it
## moved on the screen since the last frame (art px); `head`: the buddy's
## head; `facing`: 1 right, -1 left; `companion`: your companion's box (empty
## without one); `on_ride`: whether the pointer's on the ride (petting it,
## not playing). Returns what happens: "", "boop", "pounce" or "whoa".
func update(delta: float, mouse: Vector2, moved: Vector2, head: Vector2, facing: float, companion: Rect2,
		on_ride := false) -> String:
	_pounce_wait = maxf(_pounce_wait - delta, 0.0)
	_whoa_wait = maxf(_whoa_wait - delta, 0.0)
	_wiggle = maxf(_wiggle - POUNCE_DECAY * delta, 0.0)
	var distance := mouse.distance_to(head)
	if moved.length() > 0.01:
		_since_moved = 0.0
	else:
		_since_moved += delta
	_update_glance(mouse, head, facing, distance)
	if distance > BOOP_REARM:
		_boop_armed = true
		_hold = 0.0
		_hold_at = Vector2.INF

	# Whizzed past the head, fast.
	if delta > 0.0 and moved.length() / delta > WHOA_SPEED and _whoa_wait <= 0.0 and distance > WHOA_RADIUS:
		var nearest := Geometry2D.get_closest_point_to_segment(head, mouse - moved, mouse)
		if nearest.distance_to(head) < WHOA_RADIUS:
			_whoa_wait = WHOA_COOLDOWN
			return "whoa"

	# Resting still by the head.
	if _boop_armed and distance < BOOP_RADIUS:
		if mouse.distance_to(_hold_at) > BOOP_STILL:
			_hold_at = mouse
			_hold = 0.0
		else:
			_hold += delta
			if _hold >= BOOP_HOLD:
				_boop_armed = false
				_hold = 0.0
				return "boop"
	elif distance >= BOOP_RADIUS:
		_hold = 0.0
		_hold_at = Vector2.INF

	# Wiggled round your companion.
	if companion.size != Vector2.ZERO and not on_ride \
			and Rect2(companion.position - POUNCE_REACH, companion.size + POUNCE_REACH * 2.0).has_point(mouse):
		_wiggle += moved.length()
		if _wiggle >= POUNCE_WIGGLE and _pounce_wait <= 0.0:
			_wiggle = 0.0
			_pounce_wait = POUNCE_COOLDOWN
			pounce_side = 1.0 if mouse.x >= companion.get_center().x else -1.0
			return "pounce"
	return ""


## Stops playing (asleep, picked up, turned off): eyes front, nothing held.
func reset() -> void:
	glance = Vector2.ZERO
	_since_moved = INF
	_hold = 0.0
	_hold_at = Vector2.INF
	_boop_armed = true
	_wiggle = 0.0


func _update_glance(mouse: Vector2, head: Vector2, facing: float, distance: float) -> void:
	if _since_moved > WATCH_FOR or distance > WATCH_RADIUS:
		glance = Vector2.ZERO
		return
	var d := mouse - head
	var x := 0.0 if absf(d.x) < GLANCE_DEAD else signf(d.x) * signf(facing if facing != 0.0 else 1.0)
	var y := 1.0 if d.y > GLANCE_DEAD and d.y > absf(d.x) * 0.5 else 0.0
	glance = Vector2(x, y)
