class_name KitePart
extends BuddyPart
## Flying a kite on breezy days (Kites), loop-the-loops, and catching the
## strays that blow by.

## How far out the kite is (0 in the hand, 1 all the way up), seconds left
## of a loop, and whether the buddy's said it's up.
var out := 0.0
var loop := 0.0
var _said := false
## Kites blowing loose: {id, x, y, time, caught}.
var strays: Array = []
var _stray_gap := Kites.FIRST_STRAY
var _rng := RandomNumberGenerator.new()


func _breezy() -> bool:
	return GameState.settings.kites and RoadUnlocks.open("kites") and Kites.breezy(GameState.current_stop().region, Scenery.hour(),
			Scenery.date_now(), buddy._scenery.weather_now())


## Whether the buddy can be flying the kite now: up and about, not camping
## or at the movies.
func _can_fly() -> bool:
	return buddy.state != Buddy.State.ASLEEP and not buddy.is_camping() and buddy._movie.is_empty()


func update(delta: float) -> void:
	var breezy := _breezy()
	var up := breezy and _can_fly()
	out = move_toward(out, 1.0 if up else 0.0, delta * (0.5 if up else 0.8))
	loop = maxf(loop - delta, 0.0)
	GameState.kite_up = flying()
	if up and not _said and out > 0.3:
		_said = true
		buddy.remark(Kites.SAY_UP.pick_random(), 2.5)
	elif not breezy and _said and out < 0.9:
		_said = false
		if out > 0.0:
			buddy.remark(Kites.SAY_DOWN.pick_random(), 2.5)
	# Kites blowing loose, right to left on the wind.
	for stray in strays:
		stray.time += delta
		stray.x -= Kites.STRAY_SPEED * delta
		stray.y += sin(stray.time * 1.7) * 2.0 * delta + 0.25 * delta
	strays = strays.filter(func(stray): return stray.x > -12.0 and not stray.caught)
	if not breezy or buddy.state == Buddy.State.ASLEEP:
		return
	_stray_gap -= delta
	if _stray_gap <= 0.0 and not buddy.road_quiet():
		_stray_gap = Buddy.WAIT_YOUR_TURN
	elif _stray_gap <= 0.0:
		_stray_gap = Pace.gap(Kites.STRAY_GAP, _rng)
		buddy.happened()
		strays.append({id = Kites.strays(GameState.kites).pick_random(), x = Buddy.ART_SIZE.x + 8.0,
				y = _rng.randf_range(6.0, 13.0), time = 0.0, caught = false})
		buddy.remark(Kites.SAY_STRAY.pick_random(), 2.5)


func calm() -> bool:
	return loop <= 0.0


## The hand holding the string, in window art px.
func _hand() -> Vector2:
	return buddy._head_position() + Vector2(-6.0 * buddy.facing, 7.0)


## Where the kite is, in window art px: up and behind the ride, bobbing on
## the wind, or looping the loop.
func kite_at() -> Vector2:
	var hand := _hand()
	var facing := buddy.facing
	var sky := Vector2(clampf(hand.x - 30.0 * facing, 8.0, Buddy.ART_SIZE.x - 8.0), 9.0)
	sky += Vector2(sin(buddy.anim_time * 0.9) * 2.0, sin(buddy.anim_time * 1.6) * 1.5)
	if loop > 0.0:
		var turn := (1.0 - loop / Kites.LOOP_TIME) * TAU
		sky += Vector2(sin(turn) * 5.0 * facing, (1.0 - cos(turn)) * -3.5)
	return hand.lerp(sky, out)


func _angle() -> float:
	var tilt := sin(buddy.anim_time * 1.3) * 0.15 - 0.2 * buddy.facing
	if loop > 0.0:
		tilt += (1.0 - loop / Kites.LOOP_TIME) * TAU * buddy.facing
	return tilt


func flying() -> bool:
	return out > 0.95 and buddy.state != Buddy.State.DRAG


func targets() -> Array:
	var list := []
	if buddy.state != Buddy.State.DRAG:
		for stray in strays:
			list.append({box = Kites.box(Vector2(stray.x, stray.y)), click = _catch.bind(stray)})
	if flying():
		list.append({box = Kites.box(kite_at()), click = trick})
	return list


func trick() -> void:
	if loop > 0.0:
		return
	loop = Kites.LOOP_TIME
	GameState.kite_trick()
	Sfx.play("pick")
	if buddy._speech_time <= 0.0 and randf() < 0.6:
		buddy.say(Kites.SAY_LOOP.pick_random(), 1.5)


func _catch(stray: Dictionary) -> void:
	stray.caught = true
	var kite := Kites.find(stray.id)
	var new := not GameState.kites.has(stray.id)
	GameState.catch_stray(stray.id)
	if new:
		buddy.say("Got it! A %s! Finders keepers... it's in the kite shed now." % kite.name, 3.5)
		Sfx.play("coin")
	else:
		buddy.say("Caught it! Another %s for the shed." % kite.name, 2.5)
		Sfx.play("pick")
	for i in 12:
		buddy._particles.append({pos = Vector2(stray.x, stray.y), vel = Vector2.from_angle(TAU * i / 12.0) * 7.0,
				age = 0.0, life = 0.6, color = Color(kite.colors[i % 2]), size = 0.5, grow = -0.3, gravity = 0.0,
				front = true})


## The kite on its string, from the buddy's hand.
func draw_ride(canvas: CanvasItem) -> void:
	if out <= 0.0:
		return
	var kite := Kites.find(GameState.kite)
	if kite.is_empty():
		return
	var at := kite_at()
	var size := lerpf(0.5, 1.0, out)
	Kites.draw_string(canvas, _hand(), at + Vector2(0, 2.0 * size))
	Kites.draw(canvas, kite, at, _angle(), buddy.anim_time, -buddy.facing, size)


## The strays, in the sky behind the scenery: a broken string trailing.
func draw_sky(layer: CanvasItem) -> void:
	for stray in strays:
		var kite := Kites.find(stray.id)
		var at := Vector2(stray.x, stray.y)
		var tumble := sin(stray.time * 2.3) * 0.5
		var end := at + Vector2(6.0 + sin(stray.time * 3.0), 7.0)
		Kites.draw_string(layer, at + Vector2(0, 2), end)
		Kites.draw(layer, kite, at, tumble, buddy.anim_time, 1.0)


## Loaded by path, not by class name, so they work even before Godot has
## noticed the new scripts (an out-of-date class list broke the game).
const Pace := preload("res://scripts/pace.gd")
const RoadUnlocks := preload("res://scripts/road_unlocks.gd")
