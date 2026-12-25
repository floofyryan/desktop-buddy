class_name VisitorPart
extends BuddyPart
## Friend visits (Friends): now and then one of your friends' buddies comes
## by. They drive up from behind in the far lane, ride along beside you for
## a couple of minutes, then pull ahead and away. Your buddy says hello,
## where they are on their own trip and how far they've come. Click them
## and they wave.
##
## A visit only goes on while there's road to see them on: it waits while
## you're up in the air, on the water or on the rails, picked up, camping,
## or tucked out of the way.

## The friend visiting ({} for none), how far into the visit (seconds), and
## their ride (Friends.ride_of).
var friend := {}
var t := 0.0
var ride := {}
var _pet := {}  ## their companion's pictures (Friends.pet_pictures)
## Friends waiting to come by (one at a time), and the seconds before the
## next comes on their own.
var _waiting := []
var _wait := Friends.FIRST_VISIT
var _gap := randf_range(Friends.VISIT_GAP.x, Friends.VISIT_GAP.y)
## What the buddy's said this visit, so each line is said once.
var _said := {}
var _wave := 0.0


func _init(owner: Buddy) -> void:
	super(owner)
	GameState.friend_visiting.connect(_on_friend_visiting)
	GameState.friends_changed.connect(_on_friends_changed)


func _on_friend_visiting(who: Dictionary) -> void:
	if not friend.is_empty() and friend.card.id == who.card.id:
		return
	for waiting in _waiting:
		if waiting.card.id == who.card.id:
			return
	_waiting.append(who)
	_wait = minf(_wait, Friends.FIRST_VISIT) if friend.is_empty() else _wait


## A friend taken off the list leaves (straight away if they hadn't come yet).
func _on_friends_changed() -> void:
	_waiting = _waiting.filter(func(who): return GameState.find_friend(who.card.id) >= 0)
	if not friend.is_empty() and GameState.find_friend(friend.card.id) < 0 and t < Friends.ARRIVE + Friends.RIDE:
		t = Friends.ARRIVE + Friends.RIDE


## Whether there's road to show a visitor on now.
func road_showing() -> bool:
	return not buddy.vehicle.afloat and not buddy.vehicle.on_rails and buddy.state != Buddy.State.DRAG \
			and not buddy.is_camping() and not buddy._out_of_the_way and buddy.road_y() <= Buddy.ART_SIZE.y + 1.0


func update(delta: float) -> void:
	_wave = maxf(_wave - delta, 0.0)
	var on: bool = GameState.settings.get("friend_visits", true)
	if friend.is_empty():
		if not on:
			_waiting.clear()
			return
		if not road_showing() or buddy.state != Buddy.State.ACTIVE:
			return
		if _waiting.is_empty() and not GameState.friends.is_empty():
			_gap -= delta
			if _gap <= 0.0:
				_gap = randf_range(Friends.VISIT_GAP.x, Friends.VISIT_GAP.y)
				_waiting.append(GameState.friends[Friends.next_visitor(GameState.friends)])
		if _waiting.is_empty():
			return
		_wait -= delta
		if _wait > 0.0:
			return
		_start(_waiting.pop_front())
		return
	if not on and t < Friends.ARRIVE + Friends.RIDE:
		t = Friends.ARRIVE + Friends.RIDE  # turned off: they head off now
	if not road_showing():
		return  # they wait for you
	t += delta
	_talk()
	if t >= Friends.ARRIVE + Friends.RIDE + Friends.LEAVE:
		friend = {}
		_wait = 8.0  # anyone else waiting comes along a little after


func _start(who: Dictionary) -> void:
	friend = who
	t = 0.0
	_said = {}
	ride = Friends.ride_of(who.card, false, false)
	_pet = Friends.pet_pictures(who.card)
	GameState.record_visit(who.card.id)


## The buddy's lines on a visit, each at its moment (put off while they're
## saying something else, and dropped if that goes on too long; hello and
## goodbye are said whatever).
func _talk() -> void:
	var card: Dictionary = friend.card
	var name := Friends.buddy_called(card)
	var lines := [[Friends.ARRIVE * 0.6, "hello", "Look who's here: %s!" % name if friend.visits <= 1
			else "%s's back to see us!" % name]]
	var where := Friends.whereabouts(card)
	if not where.is_empty():
		lines.append([Friends.ARRIVE + 15.0, "where", "%s says hi from %s, on %s." % [name, where.place, where.trip]])
	if card.miles > 0:
		lines.append([Friends.ARRIVE + 50.0, "miles", "%s has come %s miles on the road trip so far!" % [name,
				Fmt.with_commas(card.miles)]])
	if card.pet_name != "":
		lines.append([Friends.ARRIVE + 90.0, "pet", "%s brought %s along!" % [name, card.pet_name]])
	lines.append([Friends.ARRIVE + Friends.RIDE, "bye", "Bye, %s! See you down the road!" % name])
	for line in lines:
		if t < line[0] or _said.has(line[1]):
			continue
		if t > line[0] + 15.0:
			_said[line[1]] = true  # missed it
		elif (buddy._speech_time <= 0.0 or line[1] in ["hello", "bye"]) and buddy._quiz.is_empty():
			_said[line[1]] = true
			buddy.say(line[2], 4.0)


## Their 48x48 grid's top left in the window (art px), how big, how
## see-through: {at, alpha}.
func _where() -> Dictionary:
	var place := Friends.place(t, Buddy.ART_SIZE.x)
	var top: float = buddy.road_y() - Friends.LANE_UP - 48.0 * Friends.SCALE
	return {at = Vector2(snappedf(place.x, 0.25), snappedf(top, 0.25)), alpha = place.alpha}


func box() -> Rect2:
	var where := _where()
	var body: Rect2 = ride.vehicle.body
	return Rect2(where.at + body.position * Friends.SCALE, body.size * Friends.SCALE)


func targets() -> Array:
	if friend.is_empty() or not road_showing() or t < Friends.ARRIVE * 0.5:
		return []
	return [{box = box(), click = _on_click}]


func _on_click() -> void:
	_wave = 1.2
	buddy.say(["%s waves hello!", "%s honks hello!", "%s gives you a big thumbs up!"].pick_random()
			% Friends.buddy_called(friend.card), 2.5)
	sparkle(box().get_center(), 8, 14.0, 0.6, Buddy.HEART, false)
	Sfx.play("pick")


func calm() -> bool:
	return friend.is_empty() or (t > Friends.ARRIVE and t < Friends.ARRIVE + Friends.RIDE)


## On the buddy's canvas behind your ride and companion: they're in the far lane.
func draw_behind(canvas: CanvasItem) -> void:
	if friend.is_empty() or not road_showing():
		return
	var where := _where()
	var alpha: float = where.alpha
	if alpha <= 0.0:
		return
	var moving: bool = buddy.vehicle.is_moving() or t < Friends.ARRIVE or t > Friends.ARRIVE + Friends.RIDE
	var at: Vector2 = where.at
	if _wave > 0.0:
		at.y -= absf(sin(_wave * 10.0)) * 1.5  # a little hop
	var to_window := Transform2D(0.0, Buddy.SCALE, 0.0, Vector2.ZERO)
	var draw := func(tex: Texture2D, spot: Vector2, color: Color) -> void:
		canvas.draw_texture_rect(tex, Rect2(spot, tex.get_size() / Buddy.ART_RES), false,
				Color(color.r, color.g, color.b, color.a * alpha))
	# Their companion trots along on the ground behind them.
	var pet := Friends.pet_picture(_pet, buddy.anim_time, moving)
	if pet:
		var size := pet.get_size() / Buddy.ART_RES * Friends.SCALE
		var ground: float = buddy.road_y() - Friends.LANE_UP
		var left: float = at.x + ride.vehicle.body.position.x * Friends.SCALE - size.x + 1.0
		canvas.draw_set_transform_matrix(to_window * Transform2D(0.0, Vector2.ONE * Friends.SCALE, 0.0,
				Vector2(snappedf(left, 0.25), snappedf(ground - size.y, 0.25))))
		draw.call(pet, Vector2.ZERO, Color.WHITE)
	canvas.draw_set_transform_matrix(to_window * Transform2D(0.0, Vector2.ONE * Friends.SCALE, 0.0, at))
	Friends.draw_buddy(draw, friend.card, ride, buddy.anim_time, moving)
	canvas.draw_set_transform_matrix(to_window)
