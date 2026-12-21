class_name FireflyPart
extends BuddyPart
## Catching fireflies in a jar on summer nights (FireflyJar; the scenery
## draws them blinking over the fields).

## Fireflies in the jar, and seconds till a full one's let go.
var jar := 0
var _release := 0.0


func targets() -> Array:
	if buddy.state == Buddy.State.DRAG or jar >= FireflyJar.FULL:
		return []
	var out := []
	for firefly in buddy._scenery.fireflies:
		out.append({box = FireflyJar.box(firefly.at), click = _catch.bind(firefly)})
	return out


func _catch(firefly: Dictionary) -> void:
	buddy._scenery.caught_fireflies[firefly.slot] = true
	jar += 1
	GameState.catch_firefly()
	sparkle(firefly.at, 6, 5.0, 0.35, FireflyJar.GLOW)
	Sfx.play("pick")
	if jar >= FireflyJar.FULL:
		_release = 1.5
		buddy.say("The jar's full! Look how it glows...", 2.0)
	elif jar == 1 or jar % 4 == 0:
		buddy.say("%s (%d in the jar)" % [FireflyJar.SAY_CATCH.pick_random(), jar], 2.0)


func update(delta: float) -> void:
	if jar <= 0:
		return
	var out_now := Scenery.darkness(Scenery.hour()) > 0.5 and FireflyJar.out(GameState.current_stop().region,
			Scenery.date_now().month)
	if _release > 0.0:
		_release -= delta
		if _release <= 0.0:
			_let_go(true)
	elif not out_now:
		_let_go(false)


## Opens the jar: a swirl of lights rising up and away.
func _let_go(full: bool) -> void:
	var from := _spot() + Vector2(0, -6)
	for i in jar * 3:
		buddy._particles.append({pos = from, vel = Vector2.from_angle(randf_range(PI * 1.1, PI * 1.9)) * randf_range(6, 16),
				age = 0.0, life = randf_range(1.2, 2.2), color = FireflyJar.GLOW, size = 0.5, grow = 0.0, gravity = -2.0,
				front = true, glow = true})
	jar = 0
	if full:
		GameState.release_jar()
		buddy.say(FireflyJar.SAY_RELEASE.pick_random(), 3.0)
		Sfx.play("wish")
	else:
		buddy.say("Time to let the fireflies go home.", 2.5)


## Where the jar's held: up by the buddy's head, or by the fire at camp.
func _spot() -> Vector2:
	if buddy._can_roast():
		var camp := buddy._camp_layout()
		var pilot: Rect2 = camp.pilot
		var side := 1.0 if buddy.facing >= 0.0 else -1.0
		return pilot.position + Vector2(pilot.size.x / 2.0 + 5.5 * side, 16.0)
	return buddy._head_position() + Vector2(-7.0 * buddy.facing, 4.0)


func draw_front(canvas: CanvasItem) -> void:
	if jar <= 0 or buddy._taking_photo:
		return
	FireflyJar.draw(canvas, _spot(), jar, buddy.anim_time)
