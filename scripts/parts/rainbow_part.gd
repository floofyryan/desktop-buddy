class_name RainbowPart
extends BuddyPart
## Rainbows over the road after the rain (Rainbows), and the pot of gold.

## The bow up now ("" for none, or Rainbows.now's kind), which one it is,
## and how far it's faded in.
var kind := ""
var key := ""
var alpha := 0.0
var _check := 0.0
var _up := false
var _said := ""


func update(delta: float) -> void:
	# Look at the sky every few seconds; the bow fades in and out.
	_check -= delta
	if _check <= 0.0:
		_check = 5.0
		var now := ""
		if GameState.settings.get("weather", true) and GameState.settings.sky_show and RoadUnlocks.open("rainbows") \
				and not buddy.vehicle.afloat:
			now = Rainbows.now(GameState.current_stop().region, Scenery.hour(), Scenery.date_now(),
					NightSky.moon_phase(NightSky.unix_now()))
		_up = now != ""
		if _up:
			kind = now
			key = Rainbows.key(Scenery.hour(), Scenery.date_now())
	alpha = move_toward(alpha, 1.0 if _up else 0.0, delta * 0.25)
	if not _up and alpha <= 0.0:
		kind = ""
	# A word when one comes out (it says where the pot is, so not a remark).
	if kind != "" and alpha > 0.5 and _said != key and buddy.state == Buddy.State.ACTIVE \
			and buddy._speech_time <= 0.0 and buddy._quiz.is_empty() and buddy._movie.is_empty():
		_said = key
		match kind:
			"double":
				buddy.say("Whoa! A DOUBLE rainbow! All the way across the sky!", 4.0)
			"moonbow":
				buddy.say("Is that... a rainbow at night? A moonbow!", 4.0)
			_:
				buddy.say("Look, a rainbow! I bet there's a pot of gold at the end...", 4.0)


## Whether the pot of gold's there to click: the rainbow's well out, and
## its pot not found yet.
func pot_showing() -> bool:
	return kind != "" and alpha > 0.6 and GameState.rainbow_key != key and buddy.state != Buddy.State.DRAG


func targets() -> Array:
	if not pot_showing():
		return []
	return [{box = Rainbows.pot_box(buddy.floor_y()), click = find_pot}]


func find_pot() -> void:
	var cash := GameState.find_pot(kind, key)
	if cash <= 0:
		return
	var at := Rainbows.pot_at(buddy.floor_y()) + Vector2(0, -5)
	for i in 24:
		buddy._particles.append({pos = at, vel = Vector2(randf_range(-14, 14), randf_range(-28, -12)), age = 0.0,
				life = randf_range(0.7, 1.2), color = Color("f2c838") if i % 3 else Color("fff3a0"), size = 0.75,
				grow = 0.0, gravity = 50.0, front = true, glow = i % 3 == 0})
	var text: String = {
		double = "A double pot of gold, for a double rainbow! +%d Road Cash.",
		moonbow = "A pot of silver-gold at the end of the moonbow! +%d Road Cash.",
	}.get(kind, "A pot of gold at the end of the rainbow! +%d Road Cash.")
	buddy.say(text % cash, 4.0)
	Sfx.play("coin")


func draw_sky(layer: CanvasItem) -> void:
	if kind == "" or alpha <= 0.0:
		return
	Rainbows.draw(layer, kind, buddy.floor_y(), alpha)
	if GameState.rainbow_key != key:
		Rainbows.draw_pot(layer, Rainbows.pot_at(buddy.floor_y()), clampf(alpha * 1.5 - 0.5, 0.0, 1.0), buddy.anim_time)


## Loaded by path, not by class name, so they work even before Godot has
## noticed the new scripts (an out-of-date class list broke the game).
const RoadUnlocks := preload("res://scripts/road_unlocks.gd")
