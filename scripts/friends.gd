class_name Friends
extends RefCounted
## Friend visits: swap visit codes with a friend, and their buddy comes to
## see you on your road now and then, riding along beside you for a while.
## No server: a visit code is just text (or a little .txt file) that you
## send each other however you like.
##
## A code carries a picture of your buddy, not your save: their look, what
## they wear and ride, their companion, their name and yours, and where
## they are on the trip. It's "BUDDY-" + the fields (FIELDS, each
## percent-encoded, joined with |) in URL-safe base64 + "-" + a check of
## four letters that catches a code that's been cut short or mistyped.
##
## A code comes from someone else, so read() trusts none of it: it's
## capped in size, the check has to match, and every field is checked
## against the game's own lists (an unknown hat is no hat, a name is
## tidied like one typed in). Nothing in it can unlock anything or change
## your trip: a visitor only ever shows up and says hello.

const PREFIX := "BUDDY-"
const VERSION := "1"
## The most friends kept; adding one more drops the one added longest ago.
const MAX_FRIENDS := 20
## Text longer than this isn't looked at (a code is about 250 letters).
const MAX_TEXT := 8000
const MAX_CODE := 1200
## The fields of a code, in order.
const FIELDS := ["version", "id", "buddy_name", "your_name", "skin", "hair_color", "clothes", "hair", "eyes", "brows",
		"mouth", "beard", "glasses", "blush", "vehicle", "hat", "suit", "extra", "paint", "decal", "pet", "pet_name",
		"trip", "stop", "miles"]
const LOADOUT_SLOTS := ["vehicle", "hat", "suit", "extra", "paint", "decal", "pet"]
## Friend ids: 12 hex digits, made once for each save.
const ID_LENGTH := 12

## How long a visit lasts: driving in, riding along, driving off (seconds).
const ARRIVE := 5.0
const RIDE := 150.0
const LEAVE := 5.0
## Seconds between visits on their own (at random in this range), counted
## while the buddy's awake on the road.
const VISIT_GAP := Vector2(50.0 * 60.0, 100.0 * 60.0)
## A friend just added comes by after this long.
const FIRST_VISIT := 4.0
## The visitor is drawn this big, in the far lane, this far behind you.
const SCALE := 0.8
const LANE_UP := 3.0
const BESIDE := -28.0

static var _code_pattern := RegEx.create_from_string("BUDDY-[A-Za-z0-9_-]+-[A-Za-z0-9]{4}")
static var _id_pattern := RegEx.create_from_string("^[0-9a-f]{%d}$" % ID_LENGTH)


## Whether `id` looks like a friend id.
static func is_id(id: String) -> bool:
	return _id_pattern.search(id) != null


## A new friend id, for your save.
static func new_id() -> String:
	var out := ""
	for i in ID_LENGTH:
		out += "0123456789abcdef"[randi() % 16]
	return out


## The visit code for `card` (see card_of).
static func code(card: Dictionary) -> String:
	var parts := PackedStringArray()
	for field in FIELDS:
		parts.append(str(card.get(field, "")).uri_encode())
	var body := Marshalls.raw_to_base64("|".join(parts).to_utf8_buffer())
	body = body.replace("+", "-").replace("/", "_").replace("=", "")
	return PREFIX + body + "-" + _check(body)


## Everything a visit code says about your buddy, from the game.
static func card_of(state: Node) -> Dictionary:
	var card := {
		version = VERSION, id = state.own_friend_id(), buddy_name = state.buddy_name, your_name = state.your_name,
		trip = state.trip_id, stop = state.current_stop().get("id", ""), miles = int(state.feet / Route.FEET_PER_MILE),
	}
	var look: Dictionary = Look.cleaned(state.look)
	for key in ["skin", "hair_color", "clothes", "hair", "eyes", "brows", "mouth", "beard", "glasses"]:
		card[key] = look[key]
	card.blush = 1 if look.blush else 0
	for slot in LOADOUT_SLOTS:
		card[slot] = state.loadout.get(slot, Catalog.DEFAULT_LOADOUT.get(slot, ""))
	var pet: Dictionary = Catalog.find("pet", str(card.pet))
	card.pet_name = state.pet_names.get(card.pet, "") if pet.get("kind", "") != "" else ""
	return card


## The friend in `text`: a visit code on its own, or anywhere in a message
## or a file. {} if there isn't one, or it's damaged; {error = why} says
## which, for the Garage.
static func read(text) -> Dictionary:
	if not text is String:
		return {error = "none"}
	var typed: String = text
	if typed.length() > MAX_TEXT:
		return {error = "none"}
	# Chat apps break long text over lines and add spaces: take them out.
	var squashed := ""
	for i in typed.length():
		var c := typed[i]
		if c != " " and c != "\n" and c != "\r" and c != "\t":
			squashed += c
	var found := _code_pattern.search(squashed)
	if found == null:
		return {error = "damaged" if PREFIX in squashed else "none"}
	var whole := found.get_string()
	if whole.length() > MAX_CODE:
		return {error = "damaged"}
	var body := whole.substr(PREFIX.length(), whole.length() - PREFIX.length() - 5)
	if whole.right(4) != _check(body) or body.length() % 4 == 1:
		return {error = "damaged"}
	var padded := body.replace("-", "+").replace("_", "/")
	while padded.length() % 4 != 0:
		padded += "="
	var raw := Marshalls.base64_to_raw(padded)
	var fields := raw.get_string_from_utf8().split("|")
	if fields.size() < FIELDS.size():
		return {error = "damaged"}
	var given := {}
	for i in FIELDS.size():
		given[FIELDS[i]] = fields[i].uri_decode()
	if given.version != VERSION:
		return {error = "newer"}
	return cleaned(given)


## A friend's card with everything checked: unknown ids are the defaults,
## numbers are in range, names are tidied. {error} if it has no friend id.
static func cleaned(given: Dictionary) -> Dictionary:
	var id := str(given.get("id", ""))
	if not is_id(id):
		return {error = "damaged"}
	var card := {version = VERSION, id = id}
	var look_given := {}
	var palettes := {skin = Look.SKIN_TONES, hair_color = Look.HAIR_COLORS, clothes = Look.CLOTHES_COLORS}
	for key in palettes:
		var number := str(given.get(key, ""))
		if number.is_valid_int():
			look_given[key] = clampi(number.to_int(), 0, palettes[key].size() - 1)
	for key in Look.PARTS:
		look_given[key] = str(given.get(key, ""))
	look_given.blush = str(given.get("blush", "1")) == "1"
	var look := Look.cleaned(look_given)
	for key in look:
		card[key] = look[key]
	for slot in LOADOUT_SLOTS:
		var item_id := str(given.get(slot, ""))
		card[slot] = item_id if not Catalog.find(slot, item_id).is_empty() else Catalog.DEFAULT_LOADOUT.get(slot, "")
	if card.pet == "":
		card.pet = "pet_none"
	card.buddy_name = GameState.clean_name(str(given.get("buddy_name", "")))
	card.your_name = GameState.clean_name(str(given.get("your_name", "")))
	card.pet_name = GameState.clean_name(str(given.get("pet_name", "")))
	if Catalog.find("pet", card.pet).get("kind", "") == "":
		card.pet_name = ""
	# Where they are: a stop on one of the trips, or nowhere in particular.
	card.trip = ""
	card.stop = ""
	var trip_id := str(given.get("trip", ""))
	var trip := Route.find_trip(trip_id)
	if trip.id == trip_id:
		for stop in trip.stops:
			if stop.id == str(given.get("stop", "")):
				card.trip = trip_id
				card.stop = stop.id
	var miles := str(given.get("miles", "0"))
	card.miles = clampi(miles.to_int(), 0, 99999999) if miles.is_valid_int() else 0
	return card


## A short check of `body`: four letters from its characters, so a code
## that's been cut short or had a letter changed doesn't read.
static func _check(body: String) -> String:
	var a := 1
	var b := 0
	for i in body.length():
		a = (a + body.unicode_at(i)) % 65521
		b = (b + a) % 65521
	var value := (b << 16) | a
	const LETTERS := "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789"
	var out := ""
	for i in 4:
		out += LETTERS[value % LETTERS.length()]
		value /= LETTERS.length()
	return out


## What to call a friend's buddy: its name, or "<their name>'s buddy".
static func buddy_called(card: Dictionary) -> String:
	if card.get("buddy_name", "") != "":
		return card.buddy_name
	if card.get("your_name", "") != "":
		return "%s's buddy" % card.your_name
	return "A friend's buddy"


## Where they are on the trip: {place ("Tulsa, OK"), trip (its name)}, or
## {} if the code didn't say.
static func whereabouts(card: Dictionary) -> Dictionary:
	if card.get("trip", "") == "":
		return {}
	var trip := Route.find_trip(card.trip)
	for stop in trip.stops:
		if stop.id == card.stop:
			return {place = Route.label(stop), trip = trip.name}
	return {}


## The look part of a card, for Look.draw_pilot.
static func look_of(card: Dictionary) -> Dictionary:
	return Look.cleaned(card)


## What they're wearing, for Look.draw_pilot.
static func outfit_of(card: Dictionary) -> Dictionary:
	var items := []
	for slot in ["hat", "suit", "extra"]:
		items.append(Catalog.find(slot, card.get(slot, "")))
	return Look.outfit_of(items)


## Their ride, set up for drawing (on foot if they ride one that can't go
## where you are: a boat on the road, or a train). {vehicle (Vehicle, its
## layout and frames), id}.
static func ride_of(card: Dictionary, afloat: bool, on_rails: bool) -> Dictionary:
	var id: String = card.get("vehicle", "feet")
	var vehicle := _vehicle(id)
	if vehicle == null or vehicle.afloat != afloat or vehicle.on_rails != on_rails:
		id = "feet"
		vehicle = _vehicle(id)
	return _with_decal({vehicle = vehicle, id = id}, card)


## Their car's decal, loaded now: a texture loaded for the first time in the
## middle of drawing can show up blank.
static func _with_decal(ride: Dictionary, card: Dictionary) -> Dictionary:
	var decal: String = Catalog.find("decal", card.get("decal", "")).get("texture", "")
	ride.decal = load(decal) if ride.id == "car" and decal != "" and ResourceLoader.exists(decal) else null
	return ride


## Their ride as it is, whatever it is (for their picture in the Garage).
static func own_ride(card: Dictionary) -> Dictionary:
	var vehicle := _vehicle(card.get("vehicle", "feet"))
	return _with_decal({vehicle = vehicle, id = card.vehicle}, card) if vehicle else ride_of(card, false, false)


static var _vehicles := {}


## A vehicle of the kind `id`, set up but not driving: just its layout and
## its pictures, for drawing a visitor on it. Kept, one of each.
static func _vehicle(id: String) -> Vehicle:
	if _vehicles.has(id):
		return _vehicles[id]
	var item := Catalog.find("vehicle", id)
	if item.is_empty() or not ResourceLoader.exists(item.get("script", "")):
		return null
	var vehicle: Vehicle = load(item.script).new()
	vehicle.info = item
	vehicle.setup()
	_vehicles[id] = vehicle
	return vehicle


## Draws a friend's buddy on their ride, facing along the road, by calling
## draw(texture, at, colour) for each layer like Look.draw_pilot (`at` in art
## px from the top left of the ride's 48x48 grid). `time` animates it:
## wheels and walking while `moving`, and blinking.
static func draw_buddy(draw: Callable, card: Dictionary, ride: Dictionary, time: float, moving: bool) -> void:
	var vehicle: Vehicle = ride.vehicle
	var paint := Catalog.paint_now(Catalog.find("paint", card.get("paint", "")).get("color", "ffffff"), time,
			Scenery.darkness(Scenery.hour()))
	var frame := int(time * 8.0) if moving else 0
	var bob := Vector2(0, frame % 2) if moving and ride.id != "feet" else Vector2.ZERO
	_draw_layer(draw, vehicle.back, frame, vehicle.origin, paint)
	var body: Texture2D = Buddy.PILOT_IDLE
	var at := vehicle.pilot_at + bob
	if ride.id == "feet" and moving:
		var walk: Array = vehicle.get_script().get_script_constant_map().get("WALK", [])
		if not walk.is_empty():
			var step = walk[int(time * 10.0) % walk.size()]
			if step == null:
				at.y -= 1.0 / Buddy.ART_RES
			else:
				body = step
	var blinking := fmod(time, 4.0) > 3.85
	Look.draw_pilot(draw, look_of(card), body, at, at, blinking, outfit_of(card),
			vehicle.hold_up)
	_draw_layer(draw, vehicle.front, frame, vehicle.origin, paint)
	if ride.get("decal"):
		draw.call(ride.decal, vehicle.origin, Color.WHITE)


static func _draw_layer(draw: Callable, frames: Array, frame: int, at: Vector2, paint: Color) -> void:
	if frames.is_empty():
		return
	var f: Dictionary = frames[frame % frames.size()]
	if f.paint:
		draw.call(f.paint, at, paint)
	if f.lines:
		draw.call(f.lines, at, Color.WHITE)


## Their companion's pictures, if they have one: {sit, run (frames)}, or
## {}. Load them before drawing: a texture loaded for the first time in the
## middle of drawing can show up blank.
static func pet_pictures(card: Dictionary) -> Dictionary:
	var kind: String = Catalog.find("pet", card.get("pet", "")).get("kind", "")
	var sit := "res://art/pets/%s_sit.png" % kind
	if kind == "" or not ResourceLoader.exists(sit):
		return {}
	var run := []
	for i in Buddy.PET_RUN_FRAMES:
		var path := "res://art/pets/%s_run%d.png" % [kind, i]
		run.append(load(path) if ResourceLoader.exists(path) else load(sit))
	return {sit = load(sit), run = run}


## The picture of their companion to draw now (from pet_pictures): sitting,
## or running while `moving`.
static func pet_picture(pictures: Dictionary, time: float, moving: bool) -> Texture2D:
	if pictures.is_empty():
		return null
	return pictures.run[int(time * Buddy.PET_RUN_FPS) % pictures.run.size()] if moving else pictures.sit


## Which friend comes next on their own: the one who's visited least
## lately (a friend who's never come first). -1 if there are none.
static func next_visitor(friends: Array) -> int:
	var best := -1
	for i in friends.size():
		if best < 0 or float(friends[i].get("last", 0)) < float(friends[best].get("last", 0)):
			best = i
	return best


## Where the visitor is across the window, `t` seconds into the visit
## (art px, the left of their 48-wide grid at SCALE), and how see-through.
## They come in from behind, ride beside you, then pull ahead and away.
static func place(t: float, window_width: float) -> Dictionary:
	var width := 48.0 * SCALE
	var beside := window_width / 2.0 + BESIDE - width / 2.0
	var behind := -width
	var ahead := window_width + 4.0
	if t < ARRIVE:
		var k := t / ARRIVE
		return {x = lerpf(behind, beside, 1.0 - (1.0 - k) * (1.0 - k)), alpha = minf(1.0, k * 2.5)}
	if t < ARRIVE + RIDE:
		# Drifting a little back and forth while riding along.
		return {x = beside + sin((t - ARRIVE) * 0.35) * 3.0, alpha = 1.0}
	var k := clampf((t - ARRIVE - RIDE) / LEAVE, 0.0, 1.0)
	return {x = lerpf(beside, ahead, k * k), alpha = clampf((1.0 - k) * 5.0, 0.0, 1.0)}
