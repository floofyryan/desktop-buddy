class_name MonitorPart
extends BuddyPart
## Visiting your other screens (Monitors): with more than one screen, every
## so often while you type, the buddy drives off the right of the screen
## it's on and on to the next (round to the left-most from the right-most,
## since the road only goes forward), and stops about as far across it as it
## was. The right-click menu's "Drive to the next screen" goes straight away.
## Picking the buddy up, or a full-screen program, calls a drive off.
## The "screen_trips" setting turns off the drives it takes by itself, and
## in stream mode it stays put (so it doesn't drive out of the stream).

enum Leg { OUT, IN }

## Seconds on one screen (awake) before driving to the next.
const STAY := Vector2(15.0 * 60.0, 30.0 * 60.0)
## How long a drive takes (seconds), and how fast it may go (px/s at the
## usual size), so a drive across a big screen doesn't crawl or a small one rush.
const DRIVE_TIME := 7.0
const SPEED := Vector2(220.0, 1100.0)
const LEAVE_LINES := ["Road trip to the next screen!", "Off to see the other screen!", "See you on the other side!",
		"New screen, here I come!"]
const ARRIVE_LINES := ["Made it! Nice screen.", "Ooh, a new view!", "Hello over here!", "What's on this screen?"]

## The drive under way: {from, to (screens), across (straight over the edge
## between them), stop (where the ride's left end stops, screen px), speed, leg, fall (px/s down), asked
## (from the menu)}, or {}.
var trip := {}
## Seconds spent awake on this screen, and how long to stay on it.
var stayed := 0.0
var stay := randf_range(STAY.x, STAY.y)
var _screen := -1


func update(delta: float) -> void:
	if not trip.is_empty():
		return
	var screen := buddy.road_screen()
	if screen != _screen:
		_screen = screen
		stayed = 0.0
	if buddy.state == Buddy.State.ACTIVE:
		stayed += delta
	if stayed >= stay and buddy.heat > 0.4 and GameState.settings.get("screen_trips", true) \
			and not GameState.settings.paused and not GameState.settings.get("stream_mode", false) and can_go():
		go(false)


## Whether the buddy can set off now: more than one screen, awake and
## settled on the road, and nothing else going on that it would walk out on.
func can_go() -> bool:
	return buddy.screens().size() > 1 and buddy.state == Buddy.State.ACTIVE and not buddy.is_out_of_the_way() \
			and buddy.ledge.is_empty() and buddy.on_floor() and buddy._trick.is_empty() and buddy._line == null \
			and buddy._quiz.is_empty() and buddy._movie.is_empty() and not buddy._taking_photo \
			and (buddy.vehicle.is_resting() or buddy.vehicle.motion == Vehicle.Motion.MOVE)


func travelling() -> bool:
	return not trip.is_empty()


## Sets off for the next screen; `asked` from the menu (it always says so).
func go(asked: bool) -> bool:
	if not trip.is_empty() or not can_go():
		return false
	var screens := buddy.screens()
	var from := buddy.road_screen()
	var to := Monitors.next(screens, from)
	if to < 0:
		return false
	var body := _body()
	var from_usable: Rect2 = screens[from].usable
	var to_usable: Rect2 = screens[to].usable
	var across := Monitors.straight_across(screens, from, to)
	var stop := Monitors.stop_x(from_usable, to_usable, buddy.pos.x + body.position.x, body.size.x)
	# Off this screen, then on to that one as far as `stop`.
	var distance := (from_usable.end.x - buddy.pos.x - body.position.x) + (stop + body.size.x - to_usable.position.x)
	var ratio := Buddy.size_ratio().x
	trip = {from = from, to = to, across = across, stop = stop, leg = Leg.OUT, fall = 0.0, asked = asked,
			speed = clampf(distance / DRIVE_TIME, SPEED.x * ratio, SPEED.y * ratio)}
	buddy.velocity = Vector2.ZERO
	buddy.facing = Vehicle.FORWARD
	buddy.vehicle.set_motion(Vehicle.Motion.MOVE)
	var line: String = LEAVE_LINES.pick_random()
	if asked:
		buddy.say(line, 2.5)
	else:
		buddy.remark(line, 2.5)
	Sfx.play("honk")
	return true


## The screen whose road the buddy's on while driving between them.
func screen() -> int:
	return trip.from if trip.leg == Leg.OUT else trip.to


## Called instead of the vehicle's own moving while a drive's under way.
func drive(delta: float) -> void:
	var screens := buddy.screens()
	if trip.from >= screens.size() or trip.to >= screens.size():
		stop()  # a screen's been unplugged
		return
	var body := _body()
	buddy.facing = Vehicle.FORWARD
	buddy.vehicle.motion = Vehicle.Motion.MOVE  # the wheels turn, the smoke puffs
	buddy.pos.x += trip.speed * delta
	var to_usable: Rect2 = screens[trip.to].usable
	if trip.leg == Leg.OUT:
		if trip.across and buddy.pos.x + body.get_center().x >= to_usable.position.x:
			trip.leg = Leg.IN  # over the edge, on to the next screen's road
		elif not trip.across and buddy.pos.x + body.position.x >= screens[trip.from].usable.end.x:
			# Right off this screen: on again at the left of the next.
			trip.leg = Leg.IN
			buddy.pos.x = to_usable.position.x - body.end.x
			buddy.pos.y = buddy.road_bounds().end.y
			trip.fall = 0.0
	# Down the road (a taskbar further down drops the buddy, one higher up bumps it up).
	var road := buddy.road_bounds().end.y
	if buddy.pos.y < road:
		trip.fall += Vehicle.GRAVITY * Buddy.size_ratio().y * delta
		buddy.pos.y = minf(buddy.pos.y + trip.fall * delta, road)
		if buddy.pos.y >= road:
			buddy.vehicle.landed(trip.fall / Buddy.size_ratio().y)
			trip.fall = 0.0
	elif buddy.pos.y > road + 0.5:
		buddy.pos.y = road
		buddy.squash(-0.12)
	if trip.leg == Leg.IN and buddy.pos.x + body.position.x >= trip.stop:
		buddy.pos.x = trip.stop - body.position.x
		_arrive()
	buddy.apply_position()


func _arrive() -> void:
	var asked: bool = trip.asked
	trip = {}
	stayed = 0.0
	stay = randf_range(STAY.x, STAY.y)
	_screen = buddy.road_screen()
	buddy.vehicle.start()
	var line: String = ARRIVE_LINES.pick_random()
	buddy.get_tree().create_timer(0.6).timeout.connect(func():
		if asked:
			buddy.say(line, 2.5)
		else:
			buddy.remark(line, 2.5))


## Calls a drive off (picked up, or out of the way of a full-screen program),
## back on a screen wherever it's got to.
func stop() -> void:
	if trip.is_empty():
		return
	trip = {}
	stayed = 0.0
	var bounds := buddy.bounds()
	buddy.pos = buddy.pos.clamp(bounds.position, bounds.end)
	buddy.apply_position()
	buddy.vehicle.start()


func calm() -> bool:
	return trip.is_empty()


## The ride's body in the window, facing forward, in screen px.
func _body() -> Rect2:
	var body := buddy.vehicle.body
	body.position += Buddy.DESIGN_OFFSET
	return Rect2(body.position * Buddy.SCALE, body.size * Buddy.SCALE)
