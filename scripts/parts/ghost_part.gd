class_name GhostPart
extends BuddyPart
## The ghost race (GhostRace): a faded ghost of your buddy floats along the
## road, ahead where your best day (or yesterday) was further along by this
## time of day, behind where you're ahead of it. Click it to hear how the
## race is going. Behind costs nothing; passing it gets a cheer.

## Pale blue-white and see-through (above 1, the colours wash out towards white).
const TINT := Color(1.5, 1.7, 1.9, 0.45)
const CHECK_EVERY := 0.5
## How fast (art px a second) the ghost glides to where it should be.
const GLIDE := 30.0
const SIZE := Vector2(16, 22)  ## the pilot's canvas, art px

## The race now (GameState.ghost_race), checked every CHECK_EVERY seconds.
var race := {}
var alpha := 0.0
var _offset := 0.0
var _check := 0.0
var _time := 0.0
## The day the ghost was ahead of you, the day passing it was cheered, and
## the day a new best was.
var _led_on := ""
var _passed_on := ""
var _best_on := ""


func update(delta: float) -> void:
	_time += delta
	_check -= delta
	if _check <= 0.0:
		_check = CHECK_EVERY
		race = GameState.ghost_race(GhostRace.seconds_of_day(Time.get_time_dict_from_system()))
		_cheer()
	var target := GhostRace.offset(race.lead) if not race.is_empty() else _offset
	_offset = move_toward(_offset, target, GLIDE * delta) if alpha > 0.0 else target
	alpha = move_toward(alpha, 1.0 if _showing() else 0.0, delta * 1.5)


## A cheer when you pass the ghost, and when you beat its whole day.
func _cheer() -> void:
	if race.is_empty():
		return
	var today := GameState.today()
	if race.lead > 0.0 and race.ghost_keys > 0.0:
		_led_on = today
	if race.choice == "best" and race.mine > race.ghost_total and _best_on != today:
		if buddy.remark(GhostRace.NEW_BEST.pick_random(), 4.0):
			_best_on = today
			_passed_on = today
		return
	if race.lead < 0.0 and _led_on == today and _passed_on != today and race.mine >= GhostRace.PASS_MIN_KEYS:
		var lines := GhostRace.PASSED_YESTERDAY if race.choice == "yesterday" else GhostRace.PASSED
		if buddy.remark(lines.pick_random(), 3.5):
			_passed_on = today


func _showing() -> bool:
	if race.is_empty() or (race.ghost_keys <= 0.0 and race.mine == 0):
		return false  # neither of you has set off yet today
	if buddy._taking_photo or buddy.is_camping() or buddy.is_out_of_the_way() or buddy.state == Buddy.State.DRAG:
		return false
	var ground := buddy.road_y()
	return ground <= Buddy.ART_SIZE.y + 0.5 and ground >= SIZE.y + 2.0


## Where the ghost is (window art px): its pilot canvas, beside your buddy
## along the road, ahead the way the ride goes.
func box() -> Rect2:
	var t := buddy.art_transform(0.0, Vector2.ZERO, false)
	var middle: float = (t * Vector2(buddy.vehicle.body.get_center().x, 0.0)).x
	var x := clampf(middle + _offset * buddy.facing - SIZE.x / 2.0, 1.0, Buddy.ART_SIZE.x - SIZE.x - 1.0)
	var bob := sin(_time * 2.2) * 1.0 - 2.0
	return Rect2(Vector2(snappedf(x, 0.5), snappedf(buddy.road_y() - SIZE.y + bob, 0.5)), SIZE)


func targets() -> Array:
	if alpha < 0.5:
		return []
	var ghost := box()
	var body := buddy.art_transform(buddy.vehicle.rotation, buddy.vehicle.offset, false) * buddy.vehicle.body
	if ghost.intersects(body):
		return []  # right by your buddy, a click is for your buddy
	return [{box = ghost, click = _tell}]


func _tell() -> void:
	buddy.say(status_text(race), 4.0)


## What clicking the ghost says.
static func status_text(now: Dictionary) -> String:
	var who := "Yesterday's us" if now.choice == "yesterday" else "Our best day (%s)" % Fmt.date_text(now.day)
	var lead := int(round(now.lead))
	if now.ghost_keys <= 0.0:
		return "%s hadn't set off yet at this time." % who
	if absi(lead) < 10:
		return "%s is neck and neck with us!" % who
	var feet := Fmt.with_commas(int(absi(lead) * GameState.stride()))
	if lead > 0:
		return "%s is %s ft ahead. No rush!" % [who, feet]
	return "%s is %s ft behind us!" % [who, feet]


## Behind the ride: your buddy, see-through and floating, in your look.
func draw_back(canvas: CanvasItem) -> void:
	if alpha <= 0.0:
		return
	var at := box().position
	var tint := Color(TINT, TINT.a * alpha)
	if buddy.facing < 0.0:  # the art faces right: mirror it round its middle
		var mirror := Transform2D(Vector2(-1, 0), Vector2(0, 1), Vector2(at.x * 2.0 + SIZE.x, 0))
		canvas.draw_set_transform_matrix(Transform2D(0.0, Buddy.SCALE, 0.0, Vector2.ZERO) * mirror)
	var draw := func(texture: Texture2D, where: Vector2, color: Color) -> void:
		canvas.draw_texture_rect(texture, Rect2(where, texture.get_size() / Buddy.ART_RES), false, color * tint)
	Look.draw_pilot(draw, GameState.look, Buddy.PILOT_IDLE, at, at, false, buddy._outfit)
	canvas.draw_set_transform_matrix(Transform2D(0.0, Buddy.SCALE, 0.0, Vector2.ZERO))
