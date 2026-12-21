class_name GarageRoom
extends Control
## The Garage itself, the first thing you see when it opens: a workshop with
## a map of every trip on the back wall to plan the next one, the ride
## you're on in its parking spot (click it to pick another), the
## souvenirs you've picked up on the shelves and the bench, and things to
## click for everything else: the mirror for your buddy's look, the coat
## hooks for outfits, the trophy board, the calendar for stats, the photos,
## the paint cans and the toolbox for settings. Up high, your newest
## postcards hang on a string between two windows; the windows follow the
## clock, the lamps come on after dark, and it's decorated for the holidays.
## Pick a ride and your buddy hops in and it rolls out.
##
## It's drawn at one fixed size (DESIGN) and scaled to fit, so everything
## stays where it is whatever the window's size.

## Asks the Garage to show a page: "trip", "plan", "buddy", "outfits",
## "vehicles", "paint", "collection", "photos", "awards", "stats", "settings".
signal go(place: String)
signal trip_picked(trip: Dictionary)
signal souvenir_picked(souvenir: Dictionary)
signal postcard_picked(stop: Dictionary)
## The framed picture on the bench was clicked with nothing in it.
signal decorate_requested(part: String)

const DESIGN := Vector2(960, 744)
const FLOOR_Y := 456.0
## High on the back wall, above a beam: two windows, two lamps and the
## postcards you've got most lately, pegged on a string.
const TOP := 64.0
const WINDOWS := [Rect2(24, 8, 196, 46), Rect2(740, 8, 196, 46)]
const LAMPS := [Vector2(240, 40), Vector2(720, 40)]
const POSTCARDS_SHOWN := 7
## The back wall.
const CALENDAR := Rect2(18, 78, 84, 92)
const TROPHIES := Rect2(110, 78, 138, 92)
const MIRROR := Rect2(714, 76, 66, 98)
const HOOKS := Rect2(788, 78, 52, 92)
const PHOTOS := Rect2(848, 78, 100, 92)
## The mailbox on its post on the floor, left of the spot (letters from your buddy).
const MAILBOX := Rect2(96, 476, 46, 78)
const FRAME := Rect2(256, 72, 448, 300)
const MAP := Rect2(268, 108, 424, 236)
## The workbench under the map, and what's on it.
const BENCH := Rect2(256, 414, 448, 12)
const TOOLBOX := Rect2(266, 382, 64, 32)
const CLIPBOARD := Rect2(338, 376, 34, 38)
const PAINT := Rect2(636, 386, 60, 28)
## A picture frame standing on the bench (Decor's "frame").
const PICTURE := Rect2(380, 362, 58, 52)
const RADIO := Rect2(594, 380, 38, 34)
## Shelves either side of the map: the top of each plank.
const SHELF_YS := [218.0, 255.0, 292.0, 329.0, 366.0, 403.0, 440.0]
const SHELF_SIDES := [Vector2(14, 250), Vector2(710, 946)]
const PER_SHELF := 7
const SOUVENIR_SIZE := 32.0
## Souvenirs that don't fit on the shelves or the bench stand on the window sills.
const SILL_SPOTS := 5
## The parking spot on the floor, where the ride you're on is parked.
const SPOT := Rect2(288, 492, 384, 240)
const PLATE_HEIGHT := 32.0  ## the name plate along the front of the spot
## The ride picker, over the room: a spot for every vehicle, in rows.
const PICKER := Rect2(96, 56, 768, 632)
const PICKER_COLUMNS := 7
const PICKER_CELL := Vector2(108, 122)
const PICKER_TOP := 76.0  ## from the picker's top to its first row
const PICKER_ROWS := 4  ## rows on a page of the picker
const PICKER_PAGE := PICKER_COLUMNS * PICKER_ROWS  ## rides on a page
const VIEW := [-125.0, -66.5, 49.6, 24.0]  ## the map's [west, east, north, south]

const WALL := Color("5a3f2e")
const WALL_LINE := Color("4a3324")
const WOOD := Color("8a5a34")
const WOOD_DARK := Color("5e3b22")
const FLOOR := Color("6b7075")
const FLOOR_FRONT := Color("80868b")
const STRIPE := Color("e0b23a")
const LAND := Color("efe2c4")
const LAND_EDGE := Color("c9b48f")
const SEA := Color("9fc9d4")
const ROAD := Color("d8343b")
const DONE := Color("8a5a3a")
const TO_DRIVE := Color("6b5a4c")
const TARP := Color("4d6a7d")
## Tarps over the rides still to unlock, in a mix of colours.
const LABEL := Color("f3e6c8")

static var _trip_lines := {}  # trip id -> the whole road, in room coordinates
var _driven := PackedVector2Array()  # the road driven on this drive, on the map
var _driven_key := ""  # what it's for: the trip, where the drive set off and where you are
static var _souvenir_places: Array = []
static var _places_for := -1  # the hash of the decor spots _souvenir_places was made for

var _hover := {}  # what the mouse is over (see _hit)
## A trip just picked on the wall map: its name, and when, for the
## "Next trip" flash over the map.
var _picked_name := ""
var _picked_ms := -100000
const PICKED_FLASH_MS := 1800
## The radio on the bench: plays while the Garage is open (see listen).
var radio := Radio.new()
var _photo_textures := {}  # file -> texture, the newest few photos
var _reflection: Control
var _vehicle_frames := {}  # vehicle id -> _layers
var _postcard_textures := {}  # stop id -> texture
var _keyboard := false  # moving round with the arrow keys (shows a focus ring and a caption)
var _focused := {}  # the target the keys are on (see targets)
var _walker: Control
var _walk_x := 480.0
var _walk_to := 480.0
var _walk_time := 0.0  # how long they've been walking (for the bob of their steps)
var _facing := 1.0
var _pet_in_bed := false  # your companion's gone to its bed
var _bed_token := 0  # moves on each walk, so an old bedtime timer is ignored
var _bed_armed := false
var _boarding := ""  # the ride your buddy is walking to, to roll it out
## On a rainy day your buddy potters about the garage once left standing a
## while: [where to stand, what they say there] ("window" says what the
## weather's doing; "wash" washes your ride, with soap suds, and it shines
## for a while after).
const POTTERING := [
	[122.0, "window"],
	[404.0, "wash"],
	[298.0, "*tightens a few bolts in the toolbox*"],
	[828.0, "*dusts the souvenirs*"],
	[480.0, "*traces a sunny-day drive on the map*"],
	[613.0, "*tunes the radio to the weather*"],
	[355.0, "*makes a list of places to go*"],
]
const POTTER_AFTER := 12.0
const POTTER_SAY := 4.0
const POTTER_PAPER := Color("fff8e8")
var _pottering := -1  # the spot your buddy's pottering over to
var _potter_next := 0
var _potter_wait := 0.0
var _potter_say := 0.0
var _potter_line := ""
var _wash_until := 0.0  # soap suds on the parked ride till then (see _now())
var _shine_until := 0.0  # and then it shines till then
const WASH_SHINE := 40.0
const WALK_Y := 462.0  # where your buddy's feet are
## The room's pixel art (art/garage, painted by tools/make_garage.py) is a
## third of the room's size: each pixel is drawn ART units across.
const ART := 3.0
const RUG_AT := Vector2(85, 152)  ## where the rug goes, in art pixels
const BED_AT := Vector2(236, 147)  ## where your companion's bed goes, in art pixels
## How long your buddy stands still before your companion goes to its bed.
const BED_AFTER := 8.0
## The food bowl by the bed: click it to fill it, and your companion comes to eat.
const BOWL := Rect2(772, 458, 46, 32)
const EAT_AT := Vector2(832, 486)  ## where your companion stands to eat (its feet), right of the bowl
const EAT_TIME := 4.0
const PET_SPEED := 320.0
var _pet_at := Vector2(-1, -1)  # where your companion is (its feet), once it's been out
var _pet_moving := 0.0  # how long it's been trotting (for its run)
var _eating := 0.0  # seconds of eating left
var _art := {}  # name -> texture (or null when there's no such art)
var _pixel := false  # whether the room is drawn from its pixel art (see _draw)
const WALK_SPEED := 260.0
## The walk cycle (the on-foot ride's) and its steps a second.
const WALK_CYCLE := [preload("res://art/pilot_walk.png"), null, preload("res://art/pilot_walk2.png"), null]
const WALK_STEPS := 10.0
var _rolling := ""  # the vehicle rolling out of its spot, just picked
var picking := false  # the ride picker is open
var picker_page := 0  # the page of the picker that's showing
var _night: Texture2D = null
var _night_key := ""
var _rolling_ms := 0
const ROLL_MS := 1200


func _init() -> void:
	radio.station = GameState.settings.radio
	radio.name = "Radio"  # the buddy looks for it before freeing the Garage
	add_child(radio)


func _ready() -> void:
	custom_minimum_size = Vector2(480, 340)
	focus_mode = Control.FOCUS_ALL
	focus_exited.connect(func():
		_keyboard = false
		queue_redraw())
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	for changed in [GameState.feet_shown, GameState.loadout_changed, GameState.settings_changed,
			GameState.look_changed]:
		changed.connect(_redraw)
	GameState.achievement_unlocked.connect(func(_a): _redraw())
	GameState.photo_taken.connect(func(_p): _redraw())
	GameState.decor_changed.connect(_redraw)
	GameState.letter_arrived.connect(func(_letter): _redraw())
	GameState.letters_read.connect(_redraw)
	resized.connect(_place_reflection)
	resized.connect(_place_walker)
	# The windows and lamps follow the clock.
	var clock := Timer.new()
	clock.wait_time = 60.0
	clock.autostart = true
	clock.timeout.connect(_redraw)
	add_child(clock)
	# And little things move: dust in the sunbeams, the arcade, the lantern.
	var life := Timer.new()
	life.wait_time = LIFE_STEP
	life.autostart = true
	life.timeout.connect(_redraw)
	life.timeout.connect(func(): _potter_tick(LIFE_STEP))
	add_child(life)
	set_process(false)
	mouse_exited.connect(func():
		_hover = {}
		queue_redraw())


func _process(delta: float) -> void:
	var busy := false
	if _rolling != "":
		if Time.get_ticks_msec() - _rolling_ms > ROLL_MS:
			_rolling = ""
			if _walker:
				_walker.visible = not picking  # and out they hop
		else:
			busy = true
		queue_redraw()
	if _walker:
		var gap := _walk_to - _walk_x
		if absf(gap) > 0.5:
			if _pet_in_bed or _bed_armed:
				# Up it gets, to follow along.
				_pet_in_bed = false
				_bed_armed = false
				_bed_token += 1
			_walk_x = move_toward(_walk_x, _walk_to, WALK_SPEED * delta)
			_walk_time += delta
			_facing = signf(gap)
			busy = true
		elif _boarding != "":
			# At the bay: in they get, and it rolls out.
			_rolling = _boarding
			_rolling_ms = Time.get_ticks_msec()
			_boarding = ""
			_walker.visible = false
			Sfx.play("honk")
			busy = true
		else:
			_walk_time = 0.0
			_arm_bedtime()
		_place_walker()
	if _update_pet(delta):
		busy = true
	if Time.get_ticks_msec() - _picked_ms < PICKED_FLASH_MS:
		busy = true
		queue_redraw()
	if not busy:
		set_process(false)


## Your buddy, walking along the front of the back wall to whatever you
## point at (the Garage's buddy preview).
func set_walker(control: Control) -> void:
	_walker = control
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.size = Vector2(32, 46)  # the pilot at 1x, scaled up in _place_walker
	add_child(control)
	_place_walker()
	_arm_bedtime()


func _place_walker() -> void:
	if _walker == null:
		return
	var zoom := _zoom() * 2.0
	# The same walk as on the road: stride, pass (up an image pixel), the
	# other stride, pass.
	var bob := 0.0
	var legs: Texture2D = null
	if _walk_time > 0.0:
		legs = WALK_CYCLE[int(_walk_time * WALK_STEPS) % WALK_CYCLE.size()]
		if legs == null:
			bob = -2.0  # an image pixel of the pilot, in room units
	if "body" in _walker and _walker.body != legs:
		_walker.body = legs
		_walker.queue_redraw()
	_walker.pivot_offset = Vector2(16, 0)
	_walker.scale = Vector2(zoom * (-1.0 if _facing < 0.0 else 1.0), zoom)
	# The pivot (the top middle of the pilot) lands on the point above their feet.
	_walker.position = _offset() + Vector2(_walk_x, WALK_Y + bob - 46.0 * 2.0) * _zoom() - _walker.pivot_offset


## Sends your buddy walking towards `x` (room coordinates).
func walk_to(x: float) -> void:
	if _walker == null or _boarding != "":
		return
	_stop_pottering()
	_walk_to = clampf(x, 40.0, DESIGN.x - 40.0)
	set_process(true)


## Whether it's a day for staying in: raining, storming or snowing outside.
func rainy_day() -> bool:
	return _outside_weather(Scenery.hour()) in ["rain", "storm", "snow"]


func _stop_pottering() -> void:
	_pottering = -1
	_potter_wait = 0.0
	if _potter_line != "":
		_potter_line = ""
		queue_redraw()


## Pottering about on a rainy day: after POTTER_AFTER seconds standing
## still, off your buddy goes to the next thing in POTTERING, says what
## they're up to for POTTER_SAY seconds, and then waits again.
func _potter_tick(step: float) -> void:
	if _walker == null or not _walker.visible or picking or _boarding != "" or not visible \
			or not rainy_day():
		_stop_pottering()
		return
	if absf(_walk_to - _walk_x) > 0.5:
		return  # still on the way
	if _pottering >= 0:
		_potter_line = potter_line(_pottering, _outside_weather(Scenery.hour()), GameState.loadout.vehicle)
		_potter_say = POTTER_SAY
		if POTTERING[_pottering][1] == "wash" and GameState.loadout.vehicle != "feet":
			_wash_until = _now() + POTTER_SAY
			_shine_until = _wash_until + WASH_SHINE
		_pottering = -1
		queue_redraw()
		return
	if _potter_say > 0.0:
		_potter_say -= step
		if _potter_say <= 0.0:
			_potter_line = ""
			queue_redraw()
		return
	_potter_wait += step
	if _potter_wait >= POTTER_AFTER:
		_potter_wait = 0.0
		_pottering = _potter_next % POTTERING.size()
		_potter_next += 1
		_walk_to = POTTERING[_pottering][0]
		set_process(true)


## What your buddy says at pottering spot `index`, in `weather` outside,
## with `ride` parked.
static func potter_line(index: int, weather: String, ride := "feet") -> String:
	var line: String = POTTERING[index][1]
	if line == "window":
		return {storm = "*counts the seconds after the lightning*", snow = "*watches the snow come down*"}.get(
				weather, "*watches the rain run down the glass*")
	if line == "wash":
		var item := Catalog.find("vehicle", ride)
		if ride == "feet" or item.is_empty():
			return "*mops up the drips from the roof*"
		return "*gives the %s a good wash*" % String(item.name).to_lower().replace("ufo", "UFO")
	return line


## Soap suds over the parked ride while your buddy washes it, and a few
## glints on it for a while after.
func _draw_wash(at: Rect2) -> void:
	var now := _now()
	if now < _wash_until:
		# A bucket of suds at your buddy's feet.
		var foot := Vector2(_walk_x + 24.0, WALK_Y + 2.0)
		draw_colored_polygon(PackedVector2Array([foot + Vector2(-9, -16), foot + Vector2(9, -16), foot + Vector2(7, 0),
				foot + Vector2(-7, 0)]), Color("3f7fc4"))
		draw_line(foot + Vector2(-9, -16), foot + Vector2(9, -16), Color("2a5a90"), 2.0)
		draw_arc(foot + Vector2(0, -16), 8.0, PI, TAU, 10, Color("8a8f99"), 1.5)
		for k in 3:
			draw_circle(foot + Vector2(-5 + k * 5, -18 - (k % 2) * 2), 3.5, Color(1, 1, 1, 0.9))
		for k in 14:
			var phase := fmod(now * 0.6 + k * 0.37, 1.0)
			var x := at.position.x + at.size.x * fmod(k * 0.618, 1.0)
			var p := Vector2(x + sin(now * 2.0 + k) * 6.0, at.position.y + at.size.y * 0.7 - phase * at.size.y * 0.8)
			var r := 3.0 + (k % 3) * 2.0
			draw_circle(p, r, Color(1, 1, 1, 0.35 * (1.0 - phase)))
			draw_arc(p, r, 0.0, TAU, 12, Color(0.75, 0.9, 1.0, 0.7 * (1.0 - phase)), 1.0)
		for k in 9:
			var x := at.position.x + 8.0 + (at.size.x - 16.0) * k / 8.0
			draw_circle(Vector2(x, at.end.y - 6.0 + sin(k * 2.3) * 3.0), 5.0 + (k % 2) * 2.0, Color(1, 1, 1, 0.7))
	elif now < _shine_until:
		var fade := clampf((_shine_until - now) / 6.0, 0.0, 1.0)
		for k in 4:
			var twinkle := maxf(sin(now * 2.5 + k * 1.9), 0.0)
			var p := at.position + at.size * Vector2(fmod(0.2 + k * 0.29, 0.9) + 0.05, 0.25 + 0.15 * (k % 3))
			var arm := 3.0 + 6.0 * twinkle
			var c := Color(1, 1, 0.92, 0.9 * twinkle * fade)
			draw_line(p - Vector2(arm, 0), p + Vector2(arm, 0), c, 1.5)
			draw_line(p - Vector2(0, arm), p + Vector2(0, arm), c, 1.5)


func _draw_potter_line() -> void:
	if _potter_line == "" or _walker == null or not _walker.visible:
		return
	var font := _font()
	var width := font.get_string_size(_potter_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	var x := clampf(_walk_x, width / 2.0 + 10.0, DESIGN.x - width / 2.0 - 10.0)
	var box := Rect2(x - width / 2.0 - 7.0, WALK_Y - 126.0, width + 14.0, 22.0)
	draw_rect(box, Color(POTTER_PAPER, 0.95))
	draw_rect(box, UiTheme.OUTLINE, false, 2.0)
	draw_colored_polygon(PackedVector2Array([Vector2(_walk_x - 5, box.end.y), Vector2(_walk_x + 5, box.end.y),
			Vector2(_walk_x, box.end.y + 7)]), Color(POTTER_PAPER, 0.95))
	draw_string(font, Vector2(box.position.x + 7.0, box.end.y - 6.0), _potter_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 13,
			UiTheme.INK)


func _redraw() -> void:
	if is_visible_in_tree():
		queue_redraw()


## A control shown in the mirror (the Garage's buddy preview).
func set_reflection(control: Control) -> void:
	_reflection = control
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(control)
	_place_reflection()


func _place_reflection() -> void:
	if _reflection == null:
		return
	var inner := MIRROR.grow(-8)
	_reflection.position = _offset() + inner.position * _zoom()
	_reflection.size = inner.size * _zoom()


# --- Where things are ---------------------------------------------------------

func _zoom() -> float:
	return minf(size.x / DESIGN.x, size.y / DESIGN.y)


func _offset() -> Vector2:
	return ((size - DESIGN * _zoom()) / 2.0).floor()


## A point in the control to the room's own coordinates.
func to_room(at: Vector2) -> Vector2:
	return (at - _offset()) / maxf(_zoom(), 0.001)


static func map_at(lon: float, lat: float) -> Vector2:
	return MAP.position + Vector2((lon - VIEW[0]) / (VIEW[1] - VIEW[0]) * MAP.size.x,
			(VIEW[2] - lat) / (VIEW[2] - VIEW[3]) * MAP.size.y)


static func outlines() -> Array:
	return UsMap.outlines(MAP, VIEW)


static func _project(points: PackedVector2Array) -> PackedVector2Array:
	return UsMap.project(MAP, VIEW, points)


static func trip_line(trip: Dictionary) -> PackedVector2Array:
	if not _trip_lines.has(trip.id):
		_trip_lines[trip.id] = thinned(_project(Route.road_line(trip, Route.trip_feet(trip))))
	return _trip_lines[trip.id]


const ROAD_EXTRA := 0.6


## A line with the points closer than `step` to the last one kept left out
## (but never its ends), so a long road draws quickly on the small map.
static func thinned(line: PackedVector2Array, step := 0.8) -> PackedVector2Array:
	if line.size() <= 2:
		return line
	var out := PackedVector2Array([line[0]])
	for i in range(1, line.size() - 1):
		if line[i].distance_to(out[-1]) >= step:
			out.append(line[i])
	out.append(line[-1])
	return out


## A road on the wall map: one line, with round ends (a little wider than
## `width`, as the old way of drawing it, a short line and a dot at every
## bend, made it look).
func _draw_road(line: PackedVector2Array, color: Color, width: float) -> void:
	if line.size() < 2:
		return
	width += ROAD_EXTRA
	draw_polyline(line, color, width, true)
	draw_circle(line[0], width / 2.0, color, true, -1.0, true)
	draw_circle(line[-1], width / 2.0, color, true, -1.0, true)


## Every spot a souvenir can sit: along the shelves, then on the bench,
## then (once all those are full) on the window sills.
static func souvenir_spots() -> Array:
	var spots := []
	for side in SHELF_SIDES:
		var step: float = (side.y - side.x) / PER_SHELF
		for y in SHELF_YS:
			for i in PER_SHELF:
				spots.append(Rect2(side.x + step * i + (step - SOUVENIR_SIZE) / 2.0, y - SOUVENIR_SIZE,
						SOUVENIR_SIZE, SOUVENIR_SIZE))
	var bench_from := PICTURE.end.x + 8
	var bench_to := RADIO.position.x - 4
	var x := bench_from
	while x + SOUVENIR_SIZE <= bench_to:
		spots.append(Rect2(x, BENCH.position.y - SOUVENIR_SIZE, SOUVENIR_SIZE, SOUVENIR_SIZE))
		x += SOUVENIR_SIZE + 4
	for window in WINDOWS:
		for i in SILL_SPOTS:
			spots.append(Rect2(window.position.x + 8 + i * (SOUVENIR_SIZE + 6), window.end.y - SOUVENIR_SIZE,
					SOUVENIR_SIZE, SOUVENIR_SIZE))
	return spots


## The souvenirs and where each sits: [[souvenir, Rect2], ...]. They're
## scattered (the same way every time) rather than in the order of the list.
static func souvenir_places() -> Array:
	var chosen: Dictionary = GameState.decor.spots
	if not _souvenir_places.is_empty() and _places_for == chosen.hash():
		return _souvenir_places
	var spots := souvenir_spots()
	var sills := WINDOWS.size() * SILL_SPOTS
	var order := range(spots.size() - sills)
	var dice := RandomNumberGenerator.new()
	dice.seed = 66
	for i in range(order.size() - 1, 0, -1):
		var j := dice.randi_range(0, i)
		var keep = order[i]
		order[i] = order[j]
		order[j] = keep
	order.append_array(range(spots.size() - sills, spots.size()))
	var places := []
	var list := Souvenirs.reachable()
	var valid := {}
	for id in chosen:
		if chosen[id] < spots.size():
			valid[id] = chosen[id]
	var arranged := Decor.arrange(list, order, valid)
	for souvenir in list:
		if arranged.has(souvenir.id):
			places.append([souvenir, spots[arranged[souvenir.id]]])
	_souvenir_places = places
	_places_for = chosen.hash()
	return places


## Where each souvenir is now, as id -> spot index (for moving them).
static func souvenir_spot_indexes() -> Dictionary:
	var spots := souvenir_spots()
	var indexes := {}
	for place in souvenir_places():
		indexes[place[0].id] = spots.find(place[1])
	return indexes


## The newest postcards (`postcards`: stop id -> day), pegged on the string
## along the top: [[stop, Rect2], ...], newest first.
static func postcard_places(postcards: Dictionary) -> Array:
	var ids := postcards.keys()
	ids.sort_custom(func(a, b): return str(postcards[a]) > str(postcards[b]) \
			or str(postcards[a]) == str(postcards[b]) and str(a) < str(b))
	var places := []
	for id in ids:
		var stop := Route.find(id)
		if stop.is_empty():
			continue
		var x := 266.0 + places.size() * 62.0
		places.append([stop, Rect2(x, 15.0 + _sag(x + 26.0), 52, 33)])
		if places.size() == POSTCARDS_SHOWN:
			break
	return places


## How far the postcard string hangs down at `x`.
static func _sag(x: float) -> float:
	return 7.0 * sin(PI * clampf((x - 248.0) / 464.0, 0.0, 1.0))


## Every ride, in the order the picker shows them (on foot first).
static func choices() -> Array:
	return Catalog.VEHICLES


## How many pages the picker has.
static func picker_pages() -> int:
	return maxi(1, ceili(choices().size() / float(PICKER_PAGE)))


## The choices (as indexes into choices()) on page `page`.
static func picker_range(page: int) -> Array:
	return range(page * PICKER_PAGE, mini((page + 1) * PICKER_PAGE, choices().size()))


## The buttons to turn the picker's pages: -1 back, 1 on.
static func picker_turn(dir: int) -> Rect2:
	var more := picker_more()
	return Rect2(more.position.x - (124.0 if dir < 0 else 48.0), more.position.y, 36, more.size.y)


## The picker's spot for choice `index` (on its own page).
static func picker_cell(index: int) -> Rect2:
	index = index % PICKER_PAGE
	var columns := PICKER_COLUMNS
	var left := PICKER.position.x + (PICKER.size.x - PICKER_CELL.x * columns) / 2.0
	return Rect2(left + PICKER_CELL.x * (index % columns), PICKER.position.y + PICKER_TOP + PICKER_CELL.y * (index / columns),
			PICKER_CELL.x, PICKER_CELL.y).grow(-4)


## The picker's close button.
static func picker_close() -> Rect2:
	return Rect2(PICKER.end.x - 44, PICKER.position.y + 14, 30, 30)


## The picker's button to the page with every vehicle, paint and engine.
static func picker_more() -> Rect2:
	return Rect2(PICKER.end.x - 280, PICKER.end.y - 34, 260, 26)


## The shelves either side of the map (with the souvenirs on them): a way
## to the whole Collection.
static func shelves() -> Array:
	return SHELF_SIDES.map(func(side): return Rect2(side.x, SHELF_YS[0] - 40.0, side.y - side.x, SHELF_YS[-1] - SHELF_YS[0] + 48.0))


## Opens or closes the ride picker. Your buddy (and their reflection) step
## out of sight while it's open, as they'd be drawn over it.
func set_picking(on: bool) -> void:
	picking = on
	if on:
		# Open on the page with the ride you're on.
		var at := choices().map(func(item): return item.id).find(GameState.loadout.vehicle)
		picker_page = clampi(maxi(at, 0) / PICKER_PAGE, 0, picker_pages() - 1)
	_hover = {}
	_focused = {}
	if _walker:
		_walker.visible = not on and _rolling == ""
	if _reflection:
		_reflection.visible = not on
	queue_redraw()


## The hotspots: [kind, rect, place, tip].
static func hotspots() -> Array:
	var review := GameState.review_due()
	return [
		["calendar", CALENDAR, "review", "Calendar: your %d in review is ready! Click to look back on your year" % review]
				if review else ["calendar", CALENDAR, "stats", "Calendar: your typing stats, daily goal, journal and year in review"],
		["trophies", TROPHIES, "awards", "Trophy board: the awards you've earned and the ones to go for"],
		["mirror", MIRROR, "buddy", "Mirror: change how your buddy looks"],
		["hooks", HOOKS, "outfits", "Coat hooks: hats, outfits and extras to wear"],
		["photos", PHOTOS, "photos", "Photos you've taken on the road"],
		["toolbox", TOOLBOX, "settings", "Toolbox: settings (sound, text size, colours, your save)"],
		["clipboard", CLIPBOARD, "plan", "Trip planner: pick your next trip, where to start and end, or drive it backwards"],
		["paint", PAINT, "paint", "Paint cans: paint colours, decals and engine upgrades"],
		["picture", PICTURE, "picture", "A picture frame: put a postcard or a photo in it with Decorate"],
		["radio", RADIO, "radio", "Radio: tunes for the road while you're in the Garage"],
		["mailbox", MAILBOX, "letters", mailbox_tip()],
	]


## The mailbox's tooltip: whether there's a letter in it.
static func mailbox_tip() -> String:
	var unread := GameState.unread_letters()
	if unread > 0:
		return "Mailbox: %s from %s! Click to read it." % ["a letter" if unread == 1 else "%d letters" % unread,
				GameState.buddy_called("your buddy")]
	if GameState.letters.is_empty():
		return "Mailbox: your buddy writes you a letter when you've been away a while (%d hours or more)" % Letters.AWAY_HOURS
	return "Mailbox: the letters from %s (%d). Click to read them again." % [GameState.buddy_called("your buddy"),
			GameState.letters.size()]


# --- Mouse --------------------------------------------------------------------

## What's at `at` (room coordinates): {kind, ...} or {}.
func hit(at: Vector2) -> Dictionary:
	if picking:
		if picker_close().grow(4).has_point(at):
			return {kind = "close"}
		if picker_more().has_point(at):
			return {kind = "more", place = "vehicles"}
		for dir in [-1, 1]:
			if picker_pages() > 1 and picker_turn(dir).has_point(at):
				return {kind = "turn", dir = dir}
		var all := choices()
		for i in picker_range(picker_page):
			if picker_cell(i).has_point(at):
				return {kind = "choice", item = all[i]}
		return {kind = "panel"} if PICKER.has_point(at) else {kind = "outside"}
	if at.y < TOP:
		for place in postcard_places(GameState.postcards):
			if place[1].grow(2).has_point(at):
				return {kind = "postcard", stop = place[0]}
		return {}
	for place in pennant_places():
		if place[1].has_point(at):
			var trip := Route.find_trip(place[0])
			return {kind = "pennant", place = "shop", trip = trip, tip = "A %s pennant from its gift shop.\n" % trip.name
					+ "Click for the Gift shop (Road Cash: $%d)." % GameState.road_cash}
	for spot in hotspots():
		if spot[1].has_point(at):
			return {kind = spot[0], place = spot[2], tip = spot[3]}
	if MAP.grow(4).has_point(at):
		var best := {}
		var nearest := 7.0
		for trip in Route.TRIPS:
			var line := trip_line(trip)
			for i in range(1, line.size()):
				var away := at.distance_to(Geometry2D.get_closest_point_to_segment(at, line[i - 1], line[i]))
				if away < nearest:
					nearest = away
					best = trip
		if not best.is_empty():
			return {kind = "trip", trip = best}
		return {kind = "map"}
	var found := GameState.souvenirs_found()
	if arranging:
		var spots := souvenir_spots()
		for i in spots.size():
			if spots[i].grow(1).has_point(at):
				var here := {}
				for place in souvenir_places():
					if place[1] == spots[i]:
						here = place[0]
				return {kind = "spot", index = i, souvenir = here, found = found.has(here.get("id", ""))}
	for place in souvenir_places():
		if place[1].grow(1).has_point(at):
			return {kind = "souvenir", souvenir = place[0], found = found.has(place[0].id)}
	if BOWL.has_point(at):
		return bowl_thing()
	if SPOT.has_point(at):
		return {kind = "parking"}
	for part in DECOR_AREAS:
		if DECOR_AREAS[part].has_point(at):
			return decor_thing(part)
	for side in shelves():
		if side.has_point(at):
			return {kind = "shelves", place = "collection", side = side,
					tip = "Shelves: your souvenirs. Click for your whole Collection (postcards, road signs, photos)"}
	return {}


## What you can do up by clicking it: the rug, what stands either side of
## the parking spot, and your companion's bed.
const DECOR_AREAS := {left = Rect2(12, 560, 262, 176), right = Rect2(686, 560, 262, 176),
		rug = Rect2(264, 456, 432, 36), petbed = Rect2(712, 444, 112, 48)}


## The rug or a corner, as hit gives it, with a tip saying what's next.
static func decor_thing(part: String) -> Dictionary:
	var looks: Array = Decor.KINDS[part]
	var now := Decor.find(looks, GameState.decor.get(part, ""))
	var trips := GameState.trips_completed()
	var weeks := GameState.weeks_done.size()
	var tip := "%s.\nClick to do up the garage." % now.name
	for look in looks:
		if not Decor.unlocked(look, trips, weeks):
			tip += "\nNext to earn: %s (%s)." % [look.name, Decor.hint(look).to_lower()]
			break
	return {kind = "decor", part = part, rect = DECOR_AREAS[part], tip = tip}


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var now := hit(to_room(event.position))
		if not _same(now, _hover):
			_hover = now
			if not now.is_empty() and not picking:
				walk_to(to_room(event.position).x)
			mouse_default_cursor_shape = Control.CURSOR_ARROW if _clickable(now).is_empty() \
					else Control.CURSOR_POINTING_HAND
			queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_keyboard = false
		click(to_room(event.position))
		accept_event()
	elif event is InputEventKey and event.pressed:
		for each in [["ui_left", Vector2.LEFT], ["ui_right", Vector2.RIGHT], ["ui_up", Vector2.UP],
				["ui_down", Vector2.DOWN]]:
			if event.is_action_pressed(each[0], true):
				move_focus(each[1])
				accept_event()
				return
		if event.is_action_pressed("ui_cancel") and picking:
			set_picking(false)
			accept_event()
			return
		if event.is_action_pressed("ui_accept") and not _focused.is_empty():
			_keyboard = true
			click(_focused.at)
			accept_event()


## Everything the keys can move between: [{thing (as hit gives), at, rect}].
func targets() -> Array:
	var list := []
	if picking:
		var all := choices()
		for i in picker_range(picker_page):
			list.append({thing = {kind = "choice", item = all[i]}, at = picker_cell(i).get_center(), rect = picker_cell(i)})
		if picker_pages() > 1:
			for dir in [-1, 1]:
				list.append({thing = {kind = "turn", dir = dir}, at = picker_turn(dir).get_center(), rect = picker_turn(dir)})
		list.append({thing = {kind = "more", place = "vehicles"}, at = picker_more().get_center(), rect = picker_more()})
		list.append({thing = {kind = "close"}, at = picker_close().get_center(), rect = picker_close()})
		return list
	for spot in hotspots():
		list.append({thing = {kind = spot[0], place = spot[2], tip = spot[3]}, at = spot[1].get_center(), rect = spot[1]})
	for place in postcard_places(GameState.postcards):
		list.append({thing = {kind = "postcard", stop = place[0]}, at = place[1].get_center(), rect = place[1]})
	for trip in Route.TRIPS:
		var line := trip_line(trip)
		var middle: Vector2 = line[line.size() / 2]
		list.append({thing = {kind = "trip", trip = trip}, at = middle, rect = Rect2(middle - Vector2(5, 5), Vector2(10, 10))})
	var found := GameState.souvenirs_found()
	for place in souvenir_places():
		list.append({thing = {kind = "souvenir", souvenir = place[0], found = found.has(place[0].id)},
				at = place[1].get_center(), rect = place[1]})
	list.append({thing = {kind = "parking"}, at = SPOT.get_center(), rect = SPOT})
	list.append({thing = bowl_thing(), at = BOWL.get_center(), rect = BOWL})
	for part in DECOR_AREAS:
		list.append({thing = decor_thing(part), at = DECOR_AREAS[part].get_center(), rect = DECOR_AREAS[part]})
	list.append({thing = {kind = "shelves", place = "collection", side = shelves()[0],
			tip = "Shelves: your souvenirs. Click for your whole Collection (postcards, road signs, photos)"},
			at = shelves()[0].get_center() + Vector2(0, 60), rect = shelves()[0]})
	return list


## Moves the keys' focus to the nearest thing in `direction` (first press:
## the trip planner on the bench).
func move_focus(direction: Vector2) -> void:
	var all := targets()
	if not _keyboard or _focused.is_empty():
		_keyboard = true
		_focused = all.filter(func(t): return t.thing.kind == "clipboard")[0]
	else:
		var best := {}
		var best_score := INF
		for target in all:
			var step: Vector2 = target.at - _focused.at
			var ahead := step.dot(direction)
			if ahead <= 1.0:
				continue
			var aside := absf(step.cross(direction))
			if aside > ahead * 2.0:
				continue
			var score := ahead + aside * 2.5
			if score < best_score:
				best_score = score
				best = target
		if not best.is_empty():
			_focused = best
	_hover = _focused.thing
	walk_to(_focused.at.x)
	Sfx.play("pick")
	queue_redraw()


## A strip along the bottom saying what the keys are on (tooltips are only
## for the mouse).
func _draw_caption() -> void:
	if arranging:
		var how := "Arranging: click a souvenir, then the spot to put it" if picked == "" \
				else "Now click where it goes (it swaps with anything there)"
		var strip := Rect2(0, DESIGN.y - 30, DESIGN.x, 30)
		draw_rect(strip, Color(UiTheme.OUTLINE, 0.88))
		draw_string(_font(), Vector2(12, strip.position.y + 20), how, HORIZONTAL_ALIGNMENT_LEFT, DESIGN.x - 24, 15, UiTheme.GOLD)
		return
	if not _keyboard or _focused.is_empty() or not has_focus():
		return
	draw_rect(_focused.rect.grow(5), Color.WHITE, false, 3.0)
	draw_rect(_focused.rect.grow(3), UiTheme.GOLD, false, 2.0)
	var text := tip(_focused.thing).replace("\n", " · ")
	# At the bottom, or the top if what's picked is down there.
	var bar := Rect2(0, 0.0 if _focused.at.y > DESIGN.y / 2.0 else DESIGN.y - 30, DESIGN.x, 30)
	draw_rect(bar, Color(UiTheme.OUTLINE, 0.88))
	draw_string(_font(), Vector2(12, bar.position.y + 20), text, HORIZONTAL_ALIGNMENT_LEFT, DESIGN.x - 220, 15,
			UiTheme.TEXT)
	draw_string(_font(), Vector2(12, bar.position.y + 20), "Arrows move · Enter picks", HORIZONTAL_ALIGNMENT_RIGHT,
			DESIGN.x - 24, 13, Color(UiTheme.DIM_TEXT, 0.9))


static func _same(a: Dictionary, b: Dictionary) -> bool:
	if a.get("kind") != b.get("kind"):
		return false
	match a.get("kind"):
		"decor":
			return a.part == b.part
		"trip":
			return a.trip.id == b.trip.id
		"souvenir":
			return a.souvenir.id == b.souvenir.id
		"postcard":
			return a.stop.id == b.stop.id
		"pennant":
			return a.trip.id == b.trip.id
		"choice":
			return a.item.id == b.item.id
		"turn":
			return a.dir == b.dir
		"spot":
			return a.index == b.index
	return a.get("place") == b.get("place")


## What clicking `thing` does, or "" if nothing.
func _clickable(thing: Dictionary) -> String:
	match thing.get("kind", ""):
		"":
			return ""
		"souvenir":
			return "open"
		"spot":
			return "move"
		"choice":
			return "ride" if GameState.owns(thing.item.id) and GameState.loadout.vehicle != thing.item.id else ""
		"panel", "outside":
			return ""
	return "go"


func click(at: Vector2) -> void:
	var thing := hit(at)
	match thing.get("kind", ""):
		"spot":
			_arrange_click(thing)
		"radio":
			var next := RadioSongs.next_setting(radio.station)
			GameState.set_setting("radio", next)
			radio.set_station(next)
			Sfx.play("pick")
		"picture":
			var frame: String = GameState.decor.frame
			if frame.begins_with("postcard:") and not Route.find(frame.trim_prefix("postcard:")).is_empty():
				postcard_picked.emit(Route.find(frame.trim_prefix("postcard:")))
			elif frame.begins_with("photo:"):
				go.emit("photos")
			else:
				decorate_requested.emit("frame")
		"trip":
			if thing.trip.id == GameState.trip_id:
				go.emit("trip")
			else:
				trip_picked.emit(thing.trip)
				_picked_name = thing.trip.name
				_picked_ms = Time.get_ticks_msec()
				Sfx.play("coin")
				set_process(true)
		"map":
			go.emit("trip")
		"souvenir":
			if thing.found:
				souvenir_picked.emit(thing.souvenir)
			else:
				go.emit("collection")
		"postcard":
			postcard_picked.emit(thing.stop)
		"parking":
			Sfx.play("pick")
			set_picking(true)
		"bowl":
			feed()
		"decor":
			Sfx.play("pick")
			decorate_requested.emit(thing.part)
		"close", "outside":
			set_picking(false)
		"more":
			set_picking(false)
			go.emit("vehicles")
		"turn":
			picker_page = posmod(picker_page + thing.dir, picker_pages())
			_hover = {}
			Sfx.play("paper")
		"panel":
			pass
		"choice":
			if not GameState.owns(thing.item.id):
				Sfx.play("nope")
			else:
				set_picking(false)
				if GameState.loadout.vehicle != thing.item.id:
					ride(thing.item.id)
		"":
			pass
		_:
			go.emit(thing.place)
	queue_redraw()


## Equips `id` and rolls it out: your buddy walks over and gets in (on
## foot, they just set off).
func ride(id: String) -> void:
	GameState.equip("vehicle", id)
	if id == "feet":
		Sfx.play("pick")
		return
	if _walker:
		walk_to(SPOT.get_center().x)
		_boarding = id
	else:
		Sfx.play("honk")
		_rolling = id
		_rolling_ms = Time.get_ticks_msec()
	set_process(true)


## Arranging the souvenirs: the first click picks one up, the next puts it
## down (swapping places with whatever was there).
func _arrange_click(thing: Dictionary) -> void:
	if picked == "":
		if not thing.souvenir.is_empty():
			picked = thing.souvenir.id
			Sfx.play("pick")
		return
	var spots := souvenir_spot_indexes()
	var from: int = spots[picked]
	if not thing.souvenir.is_empty():
		spots[thing.souvenir.id] = from
	spots[picked] = thing.index
	picked = ""
	Sfx.play("paper")
	GameState.set_decor("spots", spots)


## Moving souvenirs about (Decorate's Arrange souvenirs): clicks pick one up
## and put it down instead of opening things.
var arranging := false:
	set(value):
		arranging = value
		picked = ""
		_hover = {}
		queue_redraw()
## The souvenir picked up to move, while arranging.
var picked := ""


func _get_tooltip(at_position: Vector2) -> String:
	return tip(hit(to_room(at_position)))


func tip(thing: Dictionary) -> String:
	match thing.get("kind", ""):
		"":
			return ""
		"trip":
			var trip: Dictionary = thing.trip
			var text := "%s: %s to %s, %s miles" % [trip.name, trip.from, trip.to,
					Fmt.with_commas(Route.trip_feet(trip) / Route.FEET_PER_MILE)]
			var times: int = GameState.trips_done.get(trip.id, 0)
			if times > 0:
				text += "\nDriven %s" % ("once" if times == 1 else "%d times" % times)
			if trip.id == GameState.trip_id:
				return text + "\nYou're on it now. Click for the trip map."
			if trip.id == GameState.upcoming_trip().id:
				return text + "\nYour next trip."
			return text + "\nClick to make it your next trip."
		"calendar":
			var week := GameState.weekly()
			return "Calendar: your stats, daily goal, journal and year in review.\nThis week's %s: %s (%s%s)\nClick for your stats." \
					% [week.name, week.text, Weekly.progress_text(week, week.progress), ", done!" if week.done else ""]
		"trophies":
			var finished := Route.TRIPS.filter(func(t): return GameState.trips_done.get(t.id, 0) > 0).size()
			return "Trophy board: a ribbon for each trip you've finished (%d of %d) and your awards (%d of %d).\n" \
					% [finished, Route.TRIPS.size(), GameState.achievements.size(), Catalog.ACHIEVEMENTS.size()] \
					+ "Click for the awards."
		"map":
			return "Every trip: driven roads solid, the rest dotted, your next trip in gold.\n" \
					+ "Click a road to drive it next, or here for the trip map."
		"postcard":
			return "Postcard from %s, %s\nClick to see it." % [Route.label(thing.stop),
					Fmt.date_text(str(GameState.postcards.get(thing.stop.id, "")))]
		"souvenir":
			var souvenir: Dictionary = thing.souvenir
			if thing.found:
				return "%s, from %s\nClick for a closer look." % [souvenir.name, souvenir.place]
			var trips := Souvenirs.trips_passing(souvenir.id).map(func(t): return t.name)
			return "A souvenir still to find, on %s\nClick for your Collection." % ", ".join(trips)
		"spot":
			var name: String = thing.souvenir.get("name", "") if thing.found else ("a souvenir still to find" if not thing.souvenir.is_empty() else "")
			if picked != "":
				return "Put it here" + (", swapping with %s" % name if name != "" else "")
			return "Click to pick up %s and move it" % name if name != "" else "An empty spot"
		"radio":
			var on := radio.playing()
			if on.is_empty():
				return "The radio's off.\nClick to turn it on: it plays the station for where you are."
			var text := "%s, %s%s" % [on.name, on.dial, " (your local station)" if radio.station == "local" else ""]
			if radio.tuning():
				text += "\nTuning in..."
			var next := RadioSongs.next_setting(radio.station)
			return text + "\nClick for " + ("off." if next == "" else RadioSongs.find(next).name + ".")
		"picture":
			var frame: String = GameState.decor.frame
			if frame.begins_with("postcard:"):
				return "Your framed postcard from %s.\nClick to see it; change it with Decorate." % Route.label(Route.find(frame.trim_prefix("postcard:")))
			if frame.begins_with("photo:"):
				return "Your framed photo.\nClick for your photos; change it with Decorate."
			return "An empty picture frame.\nClick to choose a postcard or photo to put in it."
		"parking":
			var riding := Catalog.find("vehicle", GameState.loadout.vehicle)
			if riding.is_empty() or riding.id == "feet":
				return "Your parking spot, empty while you're on foot.\nClick to pick a ride."
			return "%s · %s ft per key\nClick to pick a different ride." % [riding.name, Fmt.number(riding.feet)]
		"choice":
			var item: Dictionary = thing.item
			if not GameState.owns(item.id):
				return "An empty spot, for a ride still to unlock.\n%s" % GameState.unlock_hint(item.id)
			var text := "%s · %s ft per key" % [item.name, Fmt.number(item.feet)]
			if GameState.loadout.vehicle == item.id:
				return text + "\nYou're riding it."
			return text + "\nClick to ride it."
		"close":
			return "Close (Esc)"
		"turn":
			return "Page %d of %d" % [posmod(picker_page + thing.dir, picker_pages()) + 1, picker_pages()]
		"more":
			return "Every vehicle with how to unlock it, and paint, decals and engines"
		"panel", "outside":
			return ""
	return thing.tip


# --- Drawing ------------------------------------------------------------------

func _draw() -> void:
	# Photos are cached for a few draws; trimmed here, before any is drawn,
	# so none drawn this frame is freed under it.
	if _photo_textures.size() > 6:
		_photo_textures.clear()
	draw_rect(Rect2(Vector2.ZERO, size), Color(Decor.find(Decor.WALLS, GameState.decor.wall).line))
	draw_set_transform(_offset(), 0.0, Vector2.ONE * _zoom())
	var hour := Scenery.hour()
	var holiday := Scenery.holiday(Scenery.date_now())
	if _reflection:
		# The buddy in the mirror dims at night like the rest of the room.
		_reflection.modulate = Color.WHITE.lerp(Color(0.35, 0.35, 0.55), Scenery.darkness(hour))
	if _walker:
		# Your buddy is lit by whatever lamp they're standing under.
		var lit := light_at(Vector2(_walk_x, WALK_Y - 30))
		var dark := Scenery.darkness(hour) * (1.0 - lit * 0.85)
		var sun := sun_at(hour, _outside_weather(hour))
		_walker.modulate = Color.WHITE.lerp(Color(0.32, 0.32, 0.55), dark) * Color(1, 1, 1).lerp(Color(1.08, 0.97, 0.85),
				lit * Scenery.darkness(hour)) * Color.WHITE.lerp(sun.color, 0.3 * sun.day * (0.4 + 0.6 * sun.low))
	_pixel = _art_texture("fixtures_workshop") != null
	if _pixel:
		_draw_beyond()
	_draw_wall()
	_draw_floor()
	if _pixel:
		_blit("fixtures_" + Decor.find(Decor.BENCHES, GameState.decor.get("bench", "")).id, Vector2.ZERO)
		_draw_wear()
	_draw_map()
	if not _pixel:
		_draw_shelves()
		_draw_bench()
	_draw_hotspots()
	_draw_souvenirs()
	_draw_parking()
	_draw_pet_bed()
	_draw_companion()
	_draw_tree(holiday)
	_draw_top()
	if _pixel:
		_blit("front", Vector2.ZERO)
	_draw_pennants()
	_draw_life()
	_draw_light(hour)
	_draw_night(hour)
	# The windows and lights aren't dimmed at night.
	for window in WINDOWS:
		_draw_window(window, hour, holiday)
	_draw_lamps(hour)
	_draw_glow(hour)
	_draw_holiday(holiday, hour)
	_draw_season(holiday, hour)
	_draw_labels()
	_draw_trip_hover()
	_draw_picker()
	_draw_caption()
	_draw_potter_line()
	_draw_spotlight()
	draw_set_transform(Vector2.ZERO)


## What the tour is pointing at (in the room's own coordinates), or an
## empty rect for nothing. The rest of the room dims round it.
var spotlight := Rect2():
	set(value):
		spotlight = value
		queue_redraw()


## Where a rect in the room's coordinates is in this control's.
func from_room(rect: Rect2) -> Rect2:
	return Rect2(_offset() + rect.position * _zoom(), rect.size * _zoom())


func _draw_spotlight() -> void:
	if not spotlight.has_area():
		return
	var lit := spotlight.grow(8)
	var shade := Color(0.03, 0.02, 0.02, 0.55)
	var top_left := Vector2(-_offset().x / _zoom() - 2, -_offset().y / _zoom() - 2)
	var far := Vector2(size.x / _zoom() + 4, size.y / _zoom() + 4)
	draw_rect(Rect2(top_left, Vector2(far.x, lit.position.y - top_left.y)), shade)
	draw_rect(Rect2(Vector2(top_left.x, lit.end.y), Vector2(far.x, far.y)), shade)
	draw_rect(Rect2(Vector2(top_left.x, lit.position.y), Vector2(lit.position.x - top_left.x, lit.size.y)), shade)
	draw_rect(Rect2(Vector2(lit.end.x, lit.position.y), Vector2(far.x, lit.size.y)), shade)
	# A gold ring that breathes, so the eye goes straight to it.
	var pulse := 0.5 + 0.5 * sin(_now() * 3.2)
	draw_rect(lit.grow(1.5 + pulse * 2.0), Color(UiTheme.GOLD, 0.35 + 0.35 * pulse), false, 2.0)
	draw_rect(lit, UiTheme.GOLD, false, 3.0)


func _font() -> Font:
	return UiTheme.FONT_BOLD


## Past the room's edges (when the window is wider than the room): more
## wall and floor, fading into shadow, so the garage carries on.
func _draw_beyond() -> void:
	var wall := _art_texture("wall_" + Decor.find(Decor.WALLS, GameState.decor.wall).id)
	var floor := _art_texture("floor_" + Decor.find(Decor.FLOORS, GameState.decor.floor).id)
	if wall == null or floor == null:
		return
	var reach := ceilf(_offset().x / _zoom() / DESIGN.x)
	for k in range(1, int(reach) + 1):
		for side: float in [-1.0, 1.0]:
			var x := side * DESIGN.x * k
			draw_texture_rect(wall, Rect2(x, 0, DESIGN.x, FLOOR_Y), false, Color(0.62, 0.58, 0.62))
			draw_texture_rect(floor, Rect2(x, FLOOR_Y, DESIGN.x, DESIGN.y - FLOOR_Y), false, Color(0.62, 0.58, 0.62))
	# Shadow deepening away from the room, in steps (it's pixel art).
	for side: float in [-1.0, 1.0]:
		var w := 15.0
		for k in 8:
			var x := -w * (k + 1) if side < 0.0 else DESIGN.x + w * k
			draw_rect(Rect2(x, 0, w, DESIGN.y), Color(0.06, 0.03, 0.08, 0.1 + k * 0.1))
		var far := DESIGN.x * (reach + 1) - 8 * w
		draw_rect(Rect2(-DESIGN.x * (reach + 1) if side < 0.0 else DESIGN.x + 8 * w, 0, far, DESIGN.y),
				Color(0.06, 0.03, 0.08, 0.85))
	# Above the room the wall goes up into the dark under the roof, and below
	# it the floor carries on, both darker the further they are.
	var up := ceilf(_offset().y / _zoom())
	if up > 0.0:
		var across := Rect2(-DESIGN.x * (reach + 1), 0, DESIGN.x * (2 * reach + 3), 0)
		var wall_color := Color(Decor.find(Decor.WALLS, GameState.decor.wall).line).darkened(0.35)
		var floor_color := Color(Decor.find(Decor.FLOORS, GameState.decor.floor).base).darkened(0.25)
		draw_rect(Rect2(across.position.x, -up - 1, across.size.x, up + 1), wall_color)
		draw_rect(Rect2(across.position.x, DESIGN.y, across.size.x, up + 1), floor_color)
		var w := 12.0
		for k in 8:
			var shade := Color(0.06, 0.03, 0.08, 0.12 + k * 0.1)
			draw_rect(Rect2(across.position.x, -w * (k + 1), across.size.x, w), shade)
			draw_rect(Rect2(across.position.x, DESIGN.y + w * k, across.size.x, w), shade)
		draw_rect(Rect2(across.position.x, -up - 1, across.size.x, up + 1 - 8 * w), Color(0.06, 0.03, 0.08, 0.85))
		draw_rect(Rect2(across.position.x, DESIGN.y + 8 * w, across.size.x, up + 1), Color(0.06, 0.03, 0.08, 0.85))
		# A roof beam along the top, and the floor's edge along the bottom.
		draw_rect(Rect2(across.position.x, -9, across.size.x, 9), Color("2e1a1e"))
		draw_rect(Rect2(across.position.x, -9, across.size.x, 3), Color("5a2f26"))
		draw_rect(Rect2(across.position.x, DESIGN.y, across.size.x, 3), Color(0.06, 0.03, 0.08, 0.5))
	# A post at each edge of the room.
	for x: float in [-6.0, DESIGN.x]:
		draw_rect(Rect2(x, 0, 6, DESIGN.y), Color("2e1a1e"))
		draw_rect(Rect2(x + (4.0 if x < 0.0 else 0.0), 0, 2, DESIGN.y), Color("7d4630"))


## A picture from art/garage, or null if there's none by that name.
func _art_texture(name: String) -> Texture2D:
	if not _art.has(name):
		var path := "res://art/garage/%s.png" % name
		_art[name] = load(path) if ResourceLoader.exists(path) else null
	return _art[name]


## Draws art/garage/<name> with its top left at `at` (in art pixels);
## false if there's no such art.
func _blit(name: String, at: Vector2) -> bool:
	var texture := _art_texture(name)
	if texture == null:
		return false
	draw_texture_rect(texture, Rect2(at * ART, texture.get_size() * ART), false)
	return true


## Cobwebs, rust stains, dust and litter: thick in a new garage, and wearing
## away over the first trips (Decor.grime).
func _draw_wear() -> void:
	var grime := Decor.grime(GameState.trips_completed())
	var texture := _art_texture("wear")
	if grime > 0.0 and texture:
		draw_texture_rect(texture, Rect2(Vector2.ZERO, texture.get_size() * ART), false, Color(1, 1, 1, grime))


## `r` with its edges moved onto the art's pixel grid.
static func _snap(r: Rect2) -> Rect2:
	var start := (r.position / ART).round() * ART
	return Rect2(start, (r.end / ART).round() * ART - start)


func _text(at: Vector2, text: String, font_size: int, color: Color, width := -1.0,
		align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var font := _font()
	if width < 0.0:
		width = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		at.x -= width / 2.0 if align == HORIZONTAL_ALIGNMENT_CENTER else 0.0
	draw_string_outline(font, at, text, align, width, font_size, 4, Color(UiTheme.OUTLINE, 0.8))
	draw_string(font, at, text, align, width, font_size, color)


func _draw_wall() -> void:
	var look := Decor.find(Decor.WALLS, GameState.decor.wall)
	if _pixel and _blit("wall_" + look.id, Vector2.ZERO):
		return
	var base := Color(look.base)
	var line := Color(look.line)
	draw_rect(Rect2(0, 0, DESIGN.x, FLOOR_Y), base)
	match look.id:
		"brick":
			var row := 0
			var y := 0.0
			while y < FLOOR_Y:
				var x := -24.0 if row % 2 else 0.0
				while x < DESIGN.x:
					draw_rect(Rect2(x + 1, y + 1, 46, 16), base.lerp(Color("a0574a"), 0.15 * ((int(x) / 48 + row) % 3)))
					x += 48.0
				draw_line(Vector2(0, y), Vector2(DESIGN.x, y), line, 2.0)
				y += 18.0
				row += 1
		"pegboard":
			for y in range(10, int(FLOOR_Y), 14):
				for x in range(8, int(DESIGN.x), 14):
					draw_circle(Vector2(x, y), 1.6, line)
		"teal":
			draw_rect(Rect2(0, 300, DESIGN.x, FLOOR_Y - 300), Color("f0e8d8"))
			for x in range(0, int(DESIGN.x), 16):
				draw_line(Vector2(x, 300), Vector2(x, FLOOR_Y), Color("d8cfbd"), 1.0)
			draw_rect(Rect2(0, 296, DESIGN.x, 6), Color("c8463c"))
		"logs":
			var y := 0.0
			while y < FLOOR_Y:
				draw_rect(Rect2(0, y, DESIGN.x, 24), base)
				draw_rect(Rect2(0, y + 2, DESIGN.x, 5), base.lightened(0.12))
				draw_rect(Rect2(0, y + 19, DESIGN.x, 5), line)
				y += 24.0
		"stripes":
			for x in range(0, int(DESIGN.x), 24):
				draw_rect(Rect2(x, 0, 10, FLOOR_Y), base.lightened(0.1))
				draw_line(Vector2(x + 17, 0), Vector2(x + 17, FLOOR_Y), Color("d9b26b", 0.35), 1.0)
		_:
			# Planks, each its own shade, with grain, a knot or two and nails.
			var x := 0.0
			var i := 0
			while x < DESIGN.x:
				var tone := base.lerp(Color("7a5236") if _h(i, 1) > 0.5 else Color("3e2a1e"), absf(_h(i, 1) - 0.5) * 0.5)
				draw_rect(Rect2(x, 0, 40, FLOOR_Y), tone)
				draw_rect(Rect2(x + 2, 0, 4, FLOOR_Y), Color(1, 0.9, 0.7, 0.05))
				draw_rect(Rect2(x + 34, 0, 5, FLOOR_Y), Color(0, 0, 0, 0.08))
				for g in 4:
					var gx := x + 8 + g * 7 + _h(i, g + 10) * 4
					var grain := PackedVector2Array()
					var y := 0.0
					while y <= FLOOR_Y:
						grain.append(Vector2(gx + 1.5 * sin(y * 0.03 + _h(i, g) * 6.0), y))
						y += 24.0
					draw_polyline(grain, Color(line, 0.35), 1.0)
				for k in 2:
					if _h(i, 20 + k) < 0.55:
						var knot := Vector2(x + 10 + _h(i, 30 + k) * 20, 40 + _h(i, 40 + k) * (FLOOR_Y - 90))
						draw_set_transform(_offset() + knot * _zoom(), 0.0, Vector2(_zoom() * 0.7, _zoom()))
						draw_circle(Vector2.ZERO, 4.5, Color(line, 0.7))
						draw_circle(Vector2.ZERO, 2.5, tone.darkened(0.15))
						draw_set_transform(_offset(), 0.0, Vector2.ONE * _zoom())
				draw_line(Vector2(x, 0), Vector2(x, FLOOR_Y), line, 2.0)
				for y in [30.0 + (i % 3) * 40.0, 210.0 + (i % 2) * 60.0]:
					draw_circle(Vector2(x + 6, y), 1.6, Color("2a1d16"))
					draw_circle(Vector2(x + 5.5, y - 0.5), 0.7, Color(1, 1, 1, 0.35))
				x += 40.0
				i += 1
	# A skirting board along the bottom of the wall.
	draw_rect(Rect2(0, FLOOR_Y - 14, DESIGN.x, 14), Color("3b2a20"))
	draw_rect(Rect2(0, FLOOR_Y - 14, DESIGN.x, 3), Color("5a4030"))
	draw_line(Vector2(0, FLOOR_Y - 14), Vector2(DESIGN.x, FLOOR_Y - 14), Color(1, 0.9, 0.7, 0.18), 1.0)


func _draw_floor() -> void:
	var look := Decor.find(Decor.FLOORS, GameState.decor.floor)
	if _pixel and _blit("floor_" + look.id, Vector2(0, FLOOR_Y / ART)):
		_blit("rug_" + Decor.find(Decor.RUGS, GameState.decor.rug).id, RUG_AT)
		return
	var back := Color(look.base)
	var front := Color(look.front)
	var depth := DESIGN.y - FLOOR_Y
	match look.id:
		"checker", "redtile":
			var light := front if look.id == "checker" else Color("e8dcc8")
			var dark := back
			var size := 48.0 if look.id == "checker" else 32.0
			var row := 0
			var y := FLOOR_Y
			while y < DESIGN.y:
				var x := 0.0
				var col := 0
				while x < DESIGN.x:
					var c: Color = light if (row + col) % 2 == 0 else dark
					draw_rect(Rect2(x, y, size, size), c.darkened(0.25 * (1.0 - (y - FLOOR_Y) / depth)))
					x += size
					col += 1
				y += size
				row += 1
		"boards":
			var y := FLOOR_Y
			var row := 0
			while y < DESIGN.y:
				var t := (y - FLOOR_Y) / depth
				draw_rect(Rect2(0, y, DESIGN.x, 18), back.lerp(front, t))
				draw_line(Vector2(0, y), Vector2(DESIGN.x, y), back.darkened(0.3), 1.0)
				var x := 60.0 + (row % 3) * 90.0
				while x < DESIGN.x:
					draw_line(Vector2(x, y), Vector2(x, y + 18), back.darkened(0.3), 1.0)
					x += 270.0
				y += 18.0
				row += 1
		_:
			var rows := 12
			for r in rows:
				var t := float(r) / rows
				draw_rect(Rect2(0, FLOOR_Y + depth * t, DESIGN.x, depth / rows + 1), back.lerp(front, t))
			if look.id == "epoxy":
				for x in range(40, int(DESIGN.x), 120):
					draw_line(Vector2(x, FLOOR_Y), Vector2(x - 30, DESIGN.y), Color(1, 1, 1, 0.06), 12.0)
	# Wear: mottled patches, specks, a few hairline cracks and joints in
	# concrete, tyre marks, and oil stains, always in the same places.
	for k in 70:
		var at := Vector2(_h(k, 1) * DESIGN.x, FLOOR_Y + _h(k, 2) * depth)
		var light := _h(k, 3) > 0.5
		draw_set_transform(_offset() + at * _zoom(), 0.0, Vector2(_zoom() * 1.6, _zoom() * 0.7))
		draw_circle(Vector2.ZERO, 6.0 + _h(k, 4) * 16.0, Color(1, 0.95, 0.85, 0.035) if light else Color(0.1, 0.05, 0.0, 0.05))
		draw_set_transform(_offset(), 0.0, Vector2.ONE * _zoom())
	for k in 260:
		var at := Vector2(_h(k, 5) * DESIGN.x, FLOOR_Y + _h(k, 6) * depth)
		draw_rect(Rect2(at, Vector2(1.5, 1.5)), Color(0, 0, 0, 0.12) if _h(k, 7) > 0.4 else Color(1, 1, 1, 0.1))
	if look.id == "concrete" or look.id == "epoxy":
		for x in range(160, int(DESIGN.x), 320):
			draw_line(Vector2(x, FLOOR_Y), Vector2(x - (x - DESIGN.x / 2.0) * 0.12, DESIGN.y), Color(0, 0, 0, 0.16), 1.5)
		for crack in [[Vector2(60, 610), 5], [Vector2(700, 520), 4], [Vector2(420, 720), 6]]:
			var at: Vector2 = crack[0]
			var line := PackedVector2Array([at])
			for k in crack[1]:
				at += Vector2(8 + _h(k, int(at.x)) * 10, (_h(k, int(at.y)) - 0.5) * 10)
				line.append(at)
			draw_polyline(line, Color(0, 0, 0, 0.22), 1.0)
	for track in [[Vector2(-20, 700), Vector2(300, 600)], [Vector2(980, 610), Vector2(640, 560)]]:
		for side in [0.0, 16.0]:
			draw_line(track[0] + Vector2(0, side), track[1] + Vector2(0, side), Color(0, 0, 0, 0.06), 7.0)
	for spot in [Vector2(120, 534), Vector2(560, 684), Vector2(800, 584), Vector2(330, 624)]:
		draw_set_transform(_offset() + spot * _zoom(), 0.0, Vector2(_zoom() * 1.5, _zoom() * 0.8))
		draw_circle(Vector2.ZERO, 11.0, Color(0.05, 0.03, 0.05, 0.14))
		draw_circle(Vector2(5, 2), 6.0, Color(0.05, 0.03, 0.05, 0.1))
		draw_arc(Vector2(-2, -2), 6.0, PI * 1.1, PI * 1.6, 6, Color(0.6, 0.5, 0.9, 0.2), 1.5)
		draw_set_transform(_offset(), 0.0, Vector2.ONE * _zoom())
	_draw_clutter()


## Bits and bobs on the floor between the bays: nuts, bolts, washers, a
## spanner, a rag, a screwdriver. Parked rides sit on top of them.
func _draw_clutter() -> void:
	var metal := Color("b8bcc4")
	var shade := Color("6a6e78")
	var things := [["nut", Vector2(150, 548)], ["bolt", Vector2(402, 545)], ["washer", Vector2(610, 642)],
			["spanner", Vector2(250, 738)], ["rag", Vector2(910, 548)], ["nut", Vector2(890, 736)],
			["screwdriver", Vector2(520, 548)], ["washer", Vector2(46, 640)], ["bolt", Vector2(770, 645)],
			["paper", Vector2(668, 738)], ["nut", Vector2(300, 642)], ["washer", Vector2(462, 738)]]
	for thing in things:
		var at: Vector2 = thing[1]
		draw_set_transform(_offset() + at * _zoom(), 0.0, Vector2(_zoom() * 1.6, _zoom() * 0.6))
		draw_circle(Vector2(1, 2), 5.0, Color(0, 0, 0, 0.18))
		draw_set_transform(_offset(), 0.0, Vector2.ONE * _zoom())
		match thing[0]:
			"nut":
				var hexagon := PackedVector2Array()
				for k in 6:
					hexagon.append(at + Vector2(cos(k * TAU / 6.0), sin(k * TAU / 6.0) * 0.6) * 4.0)
				draw_colored_polygon(hexagon, metal)
				draw_polyline(hexagon + PackedVector2Array([hexagon[0]]), shade, 1.0)
				draw_circle(at, 1.4, shade)
			"washer":
				draw_set_transform(_offset() + at * _zoom(), 0.0, Vector2(_zoom(), _zoom() * 0.6))
				draw_circle(Vector2.ZERO, 4.0, metal)
				draw_arc(Vector2.ZERO, 4.0, 0.0, TAU, 12, shade, 1.0)
				draw_circle(Vector2.ZERO, 1.6, Color("4a4038"))
				draw_set_transform(_offset(), 0.0, Vector2.ONE * _zoom())
			"bolt":
				draw_line(at, at + Vector2(10, -2), shade, 3.0)
				draw_line(at, at + Vector2(10, -2), metal, 1.5)
				draw_rect(Rect2(at - Vector2(3, 3), Vector2(4, 6)), metal)
				draw_rect(Rect2(at - Vector2(3, 3), Vector2(4, 6)), shade, false, 1.0)
			"spanner":
				draw_line(at, at + Vector2(26, -6), shade, 4.0)
				draw_line(at, at + Vector2(26, -6), metal, 2.0)
				for end in [at, at + Vector2(26, -6)]:
					draw_circle(end, 4.0, metal)
					draw_circle(end + Vector2(1.5, -1), 1.8, Color("4a4038"))
			"screwdriver":
				draw_line(at, at + Vector2(12, 1), metal, 1.5)
				draw_line(at + Vector2(12, 1), at + Vector2(22, 2), Color("d8343b"), 4.0)
				draw_line(at + Vector2(13, 0), at + Vector2(21, 1), Color("f06a5d"), 1.0)
			"rag":
				var cloth := PackedVector2Array([at + Vector2(-10, 0), at + Vector2(-4, -5), at + Vector2(8, -4),
						at + Vector2(12, 1), at + Vector2(3, 5), at + Vector2(-7, 4)])
				draw_colored_polygon(cloth, Color("c8463c"))
				draw_line(at + Vector2(-6, -2), at + Vector2(6, 2), Color("8c2f2a"), 1.5)
				draw_line(at + Vector2(-2, -4), at + Vector2(2, 4), Color("e07a6e"), 1.0)
			"paper":
				var sheet := PackedVector2Array([at + Vector2(-8, -4), at + Vector2(7, -6), at + Vector2(9, 4),
						at + Vector2(-6, 6)])
				draw_colored_polygon(sheet, Color("efe6d2"))
				for k in 3:
					draw_line(at + Vector2(-5, -2 + k * 3), at + Vector2(5, -3 + k * 3), Color("a8a090"), 1.0)


func _draw_map() -> void:
	var font := _font()
	if not _pixel:
		draw_rect(FRAME.grow(3), WOOD_DARK)
		draw_rect(FRAME, WOOD)
		for y in [FRAME.position.y + 4, FRAME.end.y - 6]:
			draw_line(Vector2(FRAME.position.x + 4, y), Vector2(FRAME.end.x - 4, y), Color(1, 1, 1, 0.12), 1.0)
	_text(Vector2(MAP.position.x + 2, FRAME.position.y + 24), "Where to next?", 18, UiTheme.GOLD, MAP.size.x / 2.0,
			HORIZONTAL_ALIGNMENT_LEFT)
	var upcoming := GameState.upcoming_trip()
	_text(Vector2(MAP.position.x + MAP.size.x / 2.0, FRAME.position.y + 23), "Next: " + upcoming.name, 13, LABEL,
			MAP.size.x / 2.0 - 2, HORIZONTAL_ALIGNMENT_RIGHT)

	draw_rect(MAP, SEA)
	UsMap.draw_land(self, MAP, VIEW, LAND, LAND_EDGE)
	UsMap.draw_inset(self, MAP, SEA, LAND, LAND_EDGE, UiTheme.OUTLINE)
	var hovered: Dictionary = _hover.get("trip", {}) if _hover.get("kind") == "trip" else {}
	if not hovered.is_empty():
		_draw_road(trip_line(hovered), Color(1, 1, 1, 0.85), 7.0)
	# Roads still to drive dotted, driven ones solid, the next trip in gold.
	for trip in Route.TRIPS:
		if trip.id == GameState.trip_id or trip.id == upcoming.id:
			continue
		if GameState.trips_done.get(trip.id, 0) > 0:
			_draw_road(trip_line(trip), DONE, 2.0)
		else:
			UsMap.draw_dots(self, UsMap.dots("room " + trip.id, trip_line(trip), DOT_STEP), TO_DRIVE, DOT_SIZE)
	if upcoming.id != GameState.trip_id:
		_draw_road(trip_line(upcoming), Color(UiTheme.OUTLINE, 0.85), 4.5)
		_draw_road(trip_line(upcoming), UiTheme.GOLD, 2.6)
	var current := GameState.trip()
	UsMap.draw_dots(self, UsMap.dots("room " + current.id, trip_line(current), DOT_STEP), ROAD, DOT_SIZE)
	# The road driven on this drive, which may have set off part-way along
	# or from the far end.
	var start := GameState.drive_start_feet()
	var key := "%s %d %d" % [current.id, start, GameState.trip_at]
	if key != _driven_key:
		_driven_key = key
		_driven = thinned(_project(Route.road_between(current, mini(start, GameState.trip_at), maxi(start, GameState.trip_at))))
	var driven := _driven
	if driven.size() >= 2:
		_draw_road(driven, Color(UiTheme.OUTLINE, 0.85), 4.5)
		_draw_road(driven, ROAD, 2.8)
	# A flag at the end of every trip you've finished, in its colour.
	for i in Route.TRIPS.size():
		var trip: Dictionary = Route.TRIPS[i]
		var times: int = GameState.trips_done.get(trip.id, 0)
		if times <= 0:
			continue
		var end: Vector2 = trip_line(trip)[-1]
		var c: Color = AwardBadge.TRIP_COLOURS[i % AwardBadge.TRIP_COLOURS.size()]
		var flag := PackedVector2Array([end + Vector2(0, -17), end + Vector2(12, -13), end + Vector2(0, -9)])
		draw_line(end, end + Vector2(0, -17), UiTheme.OUTLINE, 2.0)
		draw_colored_polygon(flag, c.lightened(0.1))
		draw_polyline(flag, UiTheme.OUTLINE, 1.0)
		if times > 1:
			_text(end + Vector2(17, -10), "x%d" % times, 10, Color.WHITE)
	# A pin where your buddy is: the far end of the driven road, which is
	# its start when driving a trip backwards.
	var here: Vector2 = driven[0] if GameState.drive_back else driven[-1]
	draw_line(here, here + Vector2(3, -10), Color("3a3a3a"), 1.5)
	draw_circle(here + Vector2(3, -12), 5.0, UiTheme.OUTLINE)
	draw_circle(here + Vector2(3, -12), 4.0, ROAD)
	draw_circle(here + Vector2(2, -13.5), 1.3, Color(1, 1, 1, 0.8))
	if not hovered.is_empty():
		var line := trip_line(hovered)
		for end in [line[0], line[-1]]:
			draw_circle(end, 4.0, UiTheme.OUTLINE)
			draw_circle(end, 2.6, Color.WHITE)
		_text(Vector2(MAP.get_center().x, MAP.end.y - 8), hovered.name, 15, Color.WHITE)
	draw_rect(MAP, UiTheme.OUTLINE, false, 1.5)
	# The key, on the frame.
	var y := FRAME.end.y - 10
	draw_line(Vector2(272, y - 4), Vector2(290, y - 4), ROAD, 3.0)
	draw_string(font, Vector2(294, y), "This trip", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, LABEL)
	draw_line(Vector2(356, y - 4), Vector2(374, y - 4), UiTheme.GOLD, 3.0)
	draw_string(font, Vector2(378, y), "Next", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, LABEL)
	draw_line(Vector2(416, y - 4), Vector2(434, y - 4), DONE.lightened(0.3), 3.0)
	draw_string(font, Vector2(438, y), "Driven", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, LABEL)
	_draw_dots(PackedVector2Array([Vector2(484, y - 4), Vector2(502, y - 4)]), LABEL)
	draw_string(font, Vector2(506, y), "Still to drive", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, LABEL)


## A little card over the wall map for the trip under the mouse: its
## first postcard, where it goes, how long it is, what you've collected
## from it and how many times you've driven it. And, just after you pick
## one, a gold "Next trip" flash across the map.
func _draw_trip_hover() -> void:
	if picking:
		return
	var since := Time.get_ticks_msec() - _picked_ms
	if since < PICKED_FLASH_MS and _picked_name != "":
		var fade := clampf((PICKED_FLASH_MS - since) / 400.0, 0.0, 1.0)
		var pop := 1.0 + 0.08 * maxf(0.0, 1.0 - since / 200.0)
		var band := Rect2(MAP.position.x, MAP.get_center().y - 22 * pop, MAP.size.x, 44 * pop)
		draw_rect(band, Color(UiTheme.OUTLINE, 0.82 * fade))
		draw_rect(Rect2(band.position, Vector2(band.size.x, 2)), Color(UiTheme.GOLD, fade))
		draw_rect(Rect2(band.position + Vector2(0, band.size.y - 2), Vector2(band.size.x, 2)), Color(UiTheme.GOLD, fade))
		_text(Vector2(MAP.get_center().x, band.position.y + 18), "NEXT TRIP SET", 11, Color(UiTheme.GOLD, fade))
		_text(Vector2(MAP.get_center().x, band.position.y + 36), _picked_name, 17, Color(1, 1, 1, fade))
		return
	if _hover.get("kind") != "trip":
		return
	var trip: Dictionary = _hover.trip
	var line := trip_line(trip)
	var middle: Vector2 = line[line.size() / 2]
	var card_size := Vector2(262, 84)
	# On the side of the map away from the road, so it doesn't hide it.
	var x := MAP.position.x + 8 if middle.x > MAP.get_center().x else MAP.end.x - card_size.x - 8
	var y := MAP.position.y + 8 if middle.y > MAP.get_center().y else MAP.end.y - card_size.y - 30
	var card := Rect2(Vector2(x, y), card_size)
	draw_rect(Rect2(card.position + Vector2(3, 4), card.size), Color(0, 0, 0, 0.3))
	draw_rect(card, Color("f6ecd2"))
	draw_rect(card, UiTheme.OUTLINE, false, 1.5)
	var picture: Texture2D = null
	for stop in trip.stops:
		picture = _postcard_texture(stop.id)
		if picture:
			break
	var photo := Rect2(card.position + Vector2(7, 7), Vector2(80, 50))
	if picture:
		draw_rect(photo.grow(2), Color.WHITE)
		draw_texture_rect(picture, photo, false)
		draw_rect(photo.grow(2), Color(UiTheme.OUTLINE, 0.4), false, 1.0)
	var ink := Color("3a2a1e")
	var left := photo.end.x + 8
	var width := card.end.x - left - 6
	_text(Vector2(left, card.position.y + 19), trip.name, _fit(trip.name, 13, width), ink, width, HORIZONTAL_ALIGNMENT_LEFT)
	var ends := "%s to %s" % [trip.from, trip.to]
	_text(Vector2(left, card.position.y + 35), ends, _fit(ends, 10, width), Color(ink, 0.75), width, HORIZONTAL_ALIGNMENT_LEFT)
	_text(Vector2(left, card.position.y + 50), "%s miles" % Fmt.with_commas(Route.trip_feet(trip) / Route.FEET_PER_MILE),
			10, Color(ink, 0.75), width, HORIZONTAL_ALIGNMENT_LEFT)
	var rewards := 0
	var owned := 0
	for stop in trip.stops:
		for id in stop.rewards:
			rewards += 1
			if GameState.owns(id):
				owned += 1
	_text(Vector2(left, card.position.y + 65), "%d of %d rewards" % [owned, rewards], 10,
			Color("2f7a3a") if owned == rewards else Color(ink, 0.75), width, HORIZONTAL_ALIGNMENT_LEFT)
	# A tape-measure bar of the rewards collected.
	var bar := Rect2(Vector2(left, card.position.y + 69), Vector2(width, 4))
	draw_rect(bar, Color(ink, 0.15))
	if rewards > 0:
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * owned / rewards, bar.size.y)), UiTheme.GOLD)
	var times: int = GameState.trips_done.get(trip.id, 0)
	var status := "You're on it" if trip.id == GameState.trip_id else ("Up next" if trip.id == GameState.upcoming_trip().id \
			else "Click to drive it next")
	if times > 0:
		status = "Driven %s · %s" % ["once" if times == 1 else "%d times" % times, status]
	_text(Vector2(card.position.x + 7, card.end.y - 6), status, 10, UiTheme.ACCENT if trip.id == GameState.trip_id else ink,
			card.size.x - 14, HORIZONTAL_ALIGNMENT_LEFT)


## The biggest font size, up to `largest`, that fits `text` in `width`.
func _fit(text: String, largest: int, width: float) -> int:
	var font_size := largest
	while font_size > 8 and _font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width:
		font_size -= 1
	return font_size


## How far apart the dots of a road still to drive are, and how big.
const DOT_STEP := 4.5
const DOT_SIZE := 2.2


func _draw_dots(line: PackedVector2Array, color: Color) -> void:
	UsMap.draw_dots(self, UsMap.dots_along(line, DOT_STEP), color, DOT_SIZE)


func _draw_shelves() -> void:
	for side in SHELF_SIDES:
		for y in SHELF_YS:
			draw_rect(Rect2(side.x - 4, y, side.y - side.x + 8, 7), WOOD)
			draw_rect(Rect2(side.x - 4, y, side.y - side.x + 8, 1.5), Color(1, 0.9, 0.7, 0.3))
			draw_line(Vector2(side.x + 20, y + 3), Vector2(side.y - 40, y + 3.5), Color(WOOD_DARK, 0.5), 1.0)
			draw_rect(Rect2(side.x - 4, y + 5, side.y - side.x + 8, 2), WOOD_DARK)
			draw_rect(Rect2(side.x - 4, y + 7, side.y - side.x + 8, 5), Color(0, 0, 0, 0.12))
			var drop := minf(13.0, FLOOR_Y - 8.0 - y - 7.0)
			if drop < 4.0:
				continue
			for bx in [side.x + 10, side.y - 16]:
				draw_colored_polygon(PackedVector2Array([Vector2(bx, y + 7), Vector2(bx + 6, y + 7),
						Vector2(bx + 6, y + 7 + drop)]), WOOD_DARK)


func _draw_bench() -> void:
	draw_rect(Rect2(BENCH.position.x, BENCH.end.y, BENCH.size.x, FLOOR_Y - BENCH.end.y), Color(0, 0, 0, 0.15))
	for x in [BENCH.position.x + 10, BENCH.end.x - 22]:
		draw_rect(Rect2(x, BENCH.end.y, 12, FLOOR_Y - BENCH.end.y + 4), WOOD_DARK)
	draw_rect(Rect2(BENCH.position.x + 22, BENCH.end.y + 18, BENCH.size.x - 44, 5), WOOD_DARK)
	# Stored under the bench: a crate, paint tins and a stack of tyres.
	var floor_y := FLOOR_Y - 2
	var crate := Rect2(BENCH.position.x + 196, floor_y - 22, 34, 22)
	draw_rect(crate, Color("a0703f"))
	draw_rect(crate, Color("5e3b22"), false, 2.0)
	for k in 3:
		draw_line(Vector2(crate.position.x, crate.position.y + 6 + k * 6), Vector2(crate.end.x, crate.position.y + 6 + k * 6),
				Color("7a5030"), 1.0)
	draw_line(crate.position, crate.end, Color("6e4626"), 2.0)
	for k in 3:
		var tin := Rect2(BENCH.position.x + 240 + k * 15, floor_y - 14 - (k % 2) * 2, 12, 14 + (k % 2) * 2)
		var c: Color = [Color("4466cc"), Color("e5a530"), Color("4ba65a")][k]
		draw_rect(tin, c)
		draw_rect(Rect2(tin.position, Vector2(tin.size.x, 3)), Color("c1c4d8"))
		draw_rect(Rect2(tin.position.x + 2, tin.position.y + 6, tin.size.x - 4, 4), Color(1, 1, 1, 0.5))
		draw_rect(tin, UiTheme.OUTLINE, false, 1.0)
	for k in 3:
		var tyre := Rect2(BENCH.position.x + 140, floor_y - 8 - k * 8, 46, 9)
		draw_rect(tyre, Color("1f1c2e"))
		draw_rect(Rect2(tyre.position.x + 3, tyre.position.y + 2, tyre.size.x - 6, 2), Color("3d3956"))
		draw_rect(Rect2(tyre.get_center().x - 7, tyre.position.y, 14, 3), Color("54506f"))
	draw_rect(BENCH.grow(2), WOOD_DARK)
	draw_rect(BENCH, WOOD)
	draw_line(BENCH.position + Vector2(0, 2), Vector2(BENCH.end.x, BENCH.position.y + 2), Color(1, 0.9, 0.7, 0.25), 1.0)
	for k in 6:
		var gx := BENCH.position.x + 30 + k * 75
		draw_line(Vector2(gx, BENCH.position.y + 5), Vector2(gx + 40, BENCH.position.y + 6), Color(WOOD_DARK, 0.6), 1.0)


func _draw_hotspots() -> void:
	_draw_calendar()
	_draw_trophies()
	_draw_mirror()
	_draw_hooks()
	_draw_photos()
	_draw_toolbox()
	_draw_clipboard()
	_draw_paint()
	_draw_picture()
	_draw_radio()
	_draw_mailbox()
	for spot in hotspots():
		var rect: Rect2 = spot[1]
		if _hover.get("kind") == spot[0]:
			draw_rect(rect.grow(4), UiTheme.GOLD, false, 2.5)
	if _hover.get("kind") == "shelves":
		draw_rect(_hover.side.grow(2), UiTheme.GOLD, false, 2.5)


## Names under the wall's things (the bench's are on the tooltips), drawn
## over the night so they can always be read.
func _draw_labels() -> void:
	if _hover.get("kind") == "decor":
		draw_rect(_snap(_hover.rect), UiTheme.GOLD, false, 2.5)
	for each in [[CALENDAR, "Stats"], [TROPHIES, "Awards"], [MIRROR, "Look"], [HOOKS, "Outfits"],
			[PHOTOS, "Photos"], [MAILBOX, "Mail"]]:
		_text(Vector2(each[0].get_center().x, each[0].end.y + 13), each[1], 12, LABEL)
	_text(Vector2(TOOLBOX.get_center().x, BENCH.end.y + 14), "Settings", 11, LABEL)
	_text(Vector2(CLIPBOARD.get_center().x + 6, BENCH.end.y + 14), "Plan", 11, LABEL)
	_text(Vector2(PAINT.get_center().x, BENCH.end.y + 14), "Paint", 11, LABEL)
	_text(Vector2(RADIO.get_center().x, BENCH.end.y + 14), "Radio", 11, LABEL)


## A rural mailbox on a post, its red flag up while there's a letter in it.
func _draw_mailbox() -> void:
	var r := MAILBOX
	var ink := Color("2a1d36")
	var post := Rect2(r.get_center().x - 4, r.position.y + 26, 8, r.size.y - 26)
	draw_rect(post.grow(1.5), ink)
	draw_rect(post, Color("8a5a36"))
	draw_rect(Rect2(post.position, Vector2(3, post.size.y)), Color("a8754a"))
	draw_rect(Rect2(r.get_center().x - 10, r.end.y - 3, 20, 3), Color(0, 0, 0, 0.25))  # its shadow
	# The box: a long body with a rounded top, seen from the side, door on the left.
	var box := Rect2(r.position.x + 2, r.position.y + 10, r.size.x - 4, 18)
	draw_rect(box.grow(1.5), ink)
	draw_circle(Vector2(box.get_center().x, box.position.y + 2), box.size.x / 2.0 + 1.5, ink, true, -1.0, true)
	draw_rect(Rect2(box.position.x - 1.5, box.position.y + 2, box.size.x + 3, box.size.y), ink)
	var metal := Color("9aa0ac")
	draw_rect(box, metal)
	draw_circle(Vector2(box.get_center().x, box.position.y + 2), box.size.x / 2.0, metal, true, -1.0, true)
	draw_rect(Rect2(box.position.x, box.position.y + 2, box.size.x, box.size.y - 2), metal)
	draw_rect(Rect2(box.position.x, box.position.y + 4, box.size.x, 2), Color("c4c9d2"))
	draw_rect(Rect2(box.position.x, box.end.y - 3, box.size.x, 3), Color("7a808c"))
	draw_line(Vector2(box.position.x + 3, box.position.y - 4), Vector2(box.position.x + 3, box.end.y), ink, 1.0)
	var unread := GameState.unread_letters() > 0
	if unread:
		# A letter sticking out of the door.
		draw_rect(Rect2(box.position.x - 7, box.position.y + 6, 9, 6), ink)
		draw_rect(Rect2(box.position.x - 6, box.position.y + 7, 8, 4), Color("f4ecd8"))
		draw_line(Vector2(box.position.x - 6, box.position.y + 7), Vector2(box.position.x - 2, box.position.y + 9.5),
				Color("c89a6a"), 1.0)
	# The flag on the far side: up with mail in, down without.
	var pivot := Vector2(box.end.x - 4, box.get_center().y + 2)
	var arm := Vector2(0, -16) if unread else Vector2(9, 0)
	var wave := sin(_now() * 3.0) * 0.8 if unread else 0.0
	draw_line(pivot, pivot + arm, ink, 4.0)
	draw_line(pivot, pivot + arm, Color("d8382e"), 2.0)
	var tip := pivot + arm
	var flag := Rect2(tip + (Vector2(0, 0) if unread else Vector2(-2, -1)), Vector2(7, 5) if unread else Vector2(5, 6))
	flag.position.x += wave
	draw_rect(flag.grow(1.0), ink)
	draw_rect(flag, Color("e84a3a"))
	draw_circle(pivot, 1.5, ink)


## A little tabletop radio: speaker, dial and knobs, lit when it's on.
func _draw_radio() -> void:
	var r := RADIO
	var on := radio.station != ""
	if _pixel:
		# The body's in the art: light the dial, and move its needle.
		var window := Rect2(615, 387, 15, 9)
		if on:
			draw_rect(window, Color("ffd98a"))
		var tuned := radio.playing()
		var along := 0.5
		if not tuned.is_empty():
			along = (RadioSongs.STATIONS.find(tuned) + 0.5) / RadioSongs.STATIONS.size()
		draw_rect(_snap(Rect2(window.position.x + along * (window.size.x - 3), window.position.y, 3, window.size.y)), ROAD)
		_draw_notes(on)
		return
	draw_line(r.position + Vector2(r.size.x - 8, 2), r.position + Vector2(r.size.x + 4, -18), Color("9a9a9a"), 1.5)
	draw_circle(r.position + Vector2(r.size.x + 4, -18), 1.8, Color("9a9a9a"))
	draw_rect(r.grow(1), UiTheme.OUTLINE)
	draw_rect(r, Color("c2593b"))
	draw_rect(Rect2(r.position.x, r.end.y - 4, r.size.x, 4), Color("8f3a26"))
	# The speaker.
	var grille := Rect2(r.position + Vector2(4, 5), Vector2(14, 21))
	draw_rect(grille, Color("e8dcc0"))
	for y in range(int(grille.position.y) + 2, int(grille.end.y) - 1, 3):
		draw_line(Vector2(grille.position.x + 2, y), Vector2(grille.end.x - 2, y), Color("8f7a5a"), 1.0)
	# The dial, with its needle on the station.
	var dial := Rect2(r.position + Vector2(21, 5), Vector2(13, 10))
	draw_rect(dial, Color("ffd98a") if on else Color("d8cfb4"))
	var playing := radio.playing()
	var at := 0.5
	if not playing.is_empty():
		at = (RadioSongs.STATIONS.find(playing) + 0.5) / RadioSongs.STATIONS.size()
	var needle_x := dial.position.x + 1 + at * (dial.size.x - 2)
	draw_line(Vector2(needle_x, dial.position.y + 1), Vector2(needle_x, dial.end.y - 1), ROAD, 1.0)
	for k in [Vector2(24, 22), Vector2(31, 22)]:
		draw_circle(r.position + k, 3.0, Color("2b2140"))
		draw_circle(r.position + k, 1.2, Color("c9c2b0"))
	_draw_notes(on)


## Notes drifting up from the radio's speaker while it plays.
func _draw_notes(on: bool) -> void:
	if not on:
		return
	for note in [[Vector2(-6, -6), 1.0], [Vector2(-14, -16), 0.7]]:
		var p: Vector2 = RADIO.position + note[0]
		draw_circle(p, 2.2 * note[1] + 0.6, Color(LABEL, 0.85))
		draw_line(p + Vector2(2.2 * note[1], 0), p + Vector2(2.2 * note[1], -7 * note[1]), Color(LABEL, 0.85), 1.2)


func _draw_calendar() -> void:
	var r := CALENDAR
	if not _pixel:
		draw_rect(r.grow(1), UiTheme.OUTLINE)
		draw_rect(r, Color("fbf6ea"))
		draw_rect(Rect2(r.position, Vector2(r.size.x, 22)), ROAD)
	var date := Scenery.date_now()
	var months := ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
	var font := _font()
	draw_string(font, r.position + Vector2(0, 17), months[date.month - 1], HORIZONTAL_ALIGNMENT_CENTER,
			r.size.x, 15, Color.WHITE)
	draw_string(font, r.position + Vector2(0, 60), str(date.day), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 34,
			Color("2b2140"))
	# A tick for each day you met your goal this week (the streak).
	var streak := mini(GameState.goal_streak(), 7)
	for d in 7:
		var box := Rect2(r.position.x + 8 + d * 10, r.end.y - 18, 8, 8)
		draw_rect(box, Color("d9cfbd"), false, 1.0)
		if d < streak:
			draw_line(box.position + Vector2(1, 4), box.position + Vector2(3, 7), UiTheme.GREEN.darkened(0.2), 2.0)
			draw_line(box.position + Vector2(3, 7), box.position + Vector2(8, 0), UiTheme.GREEN.darkened(0.2), 2.0)
	if not _pixel:
		draw_circle(Vector2(r.get_center().x, r.position.y - 2), 2.5, Color("9a9a9a"))
	# At the turn of the year, a gold ribbon pinned across it: your year in review.
	var review := GameState.review_due()
	if review:
		var band := Rect2(r.position.x - 6, r.end.y - 21, r.size.x + 12, 17)
		draw_rect(Rect2(band.position + Vector2(2, 2), band.size), Color(0, 0, 0, 0.3))
		draw_colored_polygon(PackedVector2Array([band.position, band.position + Vector2(-6, band.size.y / 2.0),
				Vector2(band.position.x, band.end.y)]), UiTheme.GOLD.darkened(0.3))
		draw_colored_polygon(PackedVector2Array([Vector2(band.end.x, band.position.y),
				Vector2(band.end.x + 6, band.position.y + band.size.y / 2.0), band.end]), UiTheme.GOLD.darkened(0.3))
		draw_rect(band, UiTheme.GOLD)
		draw_rect(Rect2(band.position, Vector2(band.size.x, 2)), UiTheme.GOLD.lightened(0.4))
		draw_string(font, Vector2(band.position.x, band.end.y - 4), "%d IN REVIEW" % review, HORIZONTAL_ALIGNMENT_CENTER,
				band.size.x, 11, Color("3b2a1e"))
		var star := Vector2(r.end.x - 4, r.position.y + 4)
		draw_circle(star, 5.0, UiTheme.GOLD)
		draw_circle(star, 2.0, Color.WHITE)


func _draw_trophies() -> void:
	var r := TROPHIES
	if not _pixel:
		draw_rect(r.grow(3), WOOD_DARK)
		draw_rect(r, Color("b88a58"))
		for spot in [Vector2(14, 12), Vector2(60, 30), Vector2(100, 10), Vector2(30, 64), Vector2(118, 70)]:
			draw_circle(r.position + spot, 1.5, Color("8f6a40"))
	# A ribbon for each trip you've finished, in the trip's colour; a ring
	# where one's still to win.
	var finished := 0
	for i in Route.TRIPS.size():
		var at := r.position + Vector2(12 + (i % 8) * 16.0, 16 + (i / 8) * 32.0)
		var c: Color = AwardBadge.TRIP_COLOURS[i % AwardBadge.TRIP_COLOURS.size()]
		if GameState.trips_done.get(Route.TRIPS[i].id, 0) <= 0:
			draw_arc(at, 6.5, 0.0, TAU, 16, Color(0.2, 0.12, 0.05, 0.35), 1.2)
			continue
		finished += 1
		draw_colored_polygon(PackedVector2Array([at + Vector2(-5, 3), at + Vector2(-1, 3), at + Vector2(-4, 16),
				at + Vector2(-7, 14)]), c.darkened(0.3))
		draw_colored_polygon(PackedVector2Array([at + Vector2(1, 3), at + Vector2(5, 3), at + Vector2(7, 14),
				at + Vector2(4, 16)]), c.darkened(0.3))
		draw_circle(at, 7.5, UiTheme.OUTLINE)
		draw_circle(at, 6.5, c)
		draw_circle(at, 3.0, c.lightened(0.4))
	draw_string(_font(), r.position + Vector2(0, r.size.y - 6), "%s · %s" % [Fmt.count(finished, "trip"),
			Fmt.count(GameState.achievements.size(), "award")], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 12, Color("2b2140"))


func _draw_mirror() -> void:
	if _pixel:
		return
	var r := MIRROR
	draw_rect(r, Color("c79a4a"))
	draw_rect(r.grow(-2), Color("8a6a2a"))
	var glass := r.grow(-6)
	draw_rect(glass, Color("a9c6d8"))
	draw_colored_polygon(PackedVector2Array([glass.position + Vector2(6, 0), glass.position + Vector2(18, 0),
			glass.position + Vector2(0, 26), glass.position + Vector2(0, 10)]), Color(1, 1, 1, 0.35))
	draw_colored_polygon(PackedVector2Array([glass.end - Vector2(0, 30), glass.end - Vector2(0, 18),
			glass.end - Vector2(14, 0), glass.end - Vector2(24, 0)]), Color(1, 1, 1, 0.2))


func _draw_hooks() -> void:
	if _pixel:
		return
	var r := HOOKS
	draw_rect(Rect2(r.position.x - 2, r.position.y + 4, r.size.x + 4, 8), WOOD)
	for x in [10.0, 26.0, 42.0]:
		draw_rect(Rect2(r.position.x + x - 2, r.position.y + 8, 4, 10), Color("a0a0a0"))
	# A jacket on one hook, a cap on another.
	var j := r.position + Vector2(10, 16)
	draw_colored_polygon(PackedVector2Array([j + Vector2(-9, 4), j + Vector2(9, 4), j + Vector2(13, 52),
			j + Vector2(-13, 52)]), Color("3d6b8c"))
	draw_line(j + Vector2(0, 6), j + Vector2(0, 52), Color("2a4a62"), 1.5)
	var c := r.position + Vector2(42, 22)
	draw_circle(c, 8.0, ROAD)
	draw_rect(Rect2(c.x - 8, c.y, 16, 8), Color(0, 0, 0, 0))
	draw_rect(Rect2(c.x - 9, c.y + 1, 16, 4), ROAD.darkened(0.3))
	draw_colored_polygon(PackedVector2Array([Vector2(r.position.x + 30, r.position.y + 40),
			Vector2(r.position.x + 52, r.position.y + 40), Vector2(r.position.x + 48, r.position.y + 86),
			Vector2(r.position.x + 32, r.position.y + 86)]), Color("d9a441"))


func _draw_photos() -> void:
	var r := PHOTOS
	if not _pixel:
		draw_rect(r.grow(2), WOOD_DARK)
		draw_rect(r, Color("b88a58"))
	var newest := GameState.photos.slice(maxi(0, GameState.photos.size() - 3))
	newest.reverse()
	var spots := [Rect2(6, 8, 44, 40), Rect2(52, 14, 44, 40), Rect2(26, 46, 44, 40)]
	for i in range(spots.size() - 1, -1, -1):
		var at: Rect2 = spots[i]
		at.position += r.position
		draw_rect(at.grow(1), Color(0, 0, 0, 0.3))
		draw_rect(at, Color("fbf6ea"))
		var picture := Rect2(at.position + Vector2(3, 3), at.size - Vector2(6, 12))
		var texture: Texture2D = _photo_texture(newest[i].get("file", "")) if i < newest.size() else null
		if texture:
			draw_texture_rect(texture, picture, false)
		else:
			draw_rect(picture, Color("c9d8de") if i < newest.size() else Color("e7dcc8"))
		draw_circle(Vector2(at.get_center().x, at.position.y + 1), 1.8, ROAD)


func _photo_texture(file: String) -> Texture2D:
	if file == "" or not FileAccess.file_exists(file):
		return null
	if not _photo_textures.has(file):
		var image := Image.load_from_file(file)
		_photo_textures[file] = ImageTexture.create_from_image(image) if image else null
	return _photo_textures[file]


func _draw_toolbox() -> void:
	if _pixel:
		return
	var r := TOOLBOX
	draw_rect(Rect2(r.position + Vector2(18, -8), Vector2(28, 10)), UiTheme.OUTLINE, false, 3.0)
	draw_rect(r.grow(1), UiTheme.OUTLINE)
	draw_rect(r, Color("c0392b"))
	draw_rect(Rect2(r.position.x, r.position.y + 10, r.size.x, 3), Color("8e2a20"))
	draw_rect(Rect2(r.get_center().x - 5, r.position.y + 8, 10, 7), Color("d0d0d0"))


func _draw_clipboard() -> void:
	if _pixel:
		return
	var r := CLIPBOARD
	draw_rect(r.grow(1), UiTheme.OUTLINE)
	draw_rect(r, Color("a87a4a"))
	var paper := r.grow(-4)
	paper.position.y += 4
	paper.size.y -= 4
	draw_rect(paper, Color("fbf6ea"))
	for k in 4:
		var y := paper.position.y + 7 + k * 6
		draw_line(Vector2(paper.position.x + 3, y), Vector2(paper.end.x - 3 - (k % 2) * 6, y), Color("8a8a9a"), 1.0)
	draw_line(Vector2(paper.position.x + 4, paper.end.y - 5), Vector2(paper.end.x - 6, paper.position.y + 9),
			ROAD, 1.5)
	draw_rect(Rect2(r.get_center().x - 7, r.position.y - 2, 14, 7), Color("b0b0b0"))


## The food bowl, as hit gives it, with a tip saying how full it is.
static func bowl_thing() -> Dictionary:
	var level := GameState.bowl_level()
	var how := "full" if level > 0.67 else ("half full" if level > 0.34 else ("nearly empty" if level > 0.0 else "empty"))
	var who: String = GameState.equipped("pet").get("name", "")
	return {kind = "bowl", rect = BOWL, tip = "The food bowl: %s.\nClick to fill it up%s." % [how,
			", and %s comes over to eat" % who if who != "" and GameState.equipped("pet").kind != "" else ""]}


## Fills the bowl, and over your companion trots to eat.
func feed() -> void:
	GameState.fill_bowl()
	Sfx.play("kibble")
	if GameState.equipped("pet").get("kind", "") != "":
		_eating = EAT_TIME
		_pet_in_bed = false
		_bed_armed = false
		_bed_token += 1
		set_process(true)
	queue_redraw()


## Moves your companion: to its bowl to eat, else after your buddy.
## True while it's on the go.
func _update_pet(delta: float) -> bool:
	if GameState.equipped("pet").get("kind", "") == "":
		return false
	if _companion_in_bed():
		_pet_at = BED_AT * ART + Vector2(38, 40)
		_pet_moving = 0.0
		return false
	var target := EAT_AT if _eating > 0.0 else _follow_at()
	if _pet_at.x < 0.0:
		_pet_at = target
	var gap := target - _pet_at
	var busy := false
	if gap.length() > 0.5:
		if absf(gap.x) > 0.5:
			_pet_face = signf(gap.x)
		_pet_at = _pet_at.move_toward(target, PET_SPEED * delta)
		_pet_moving += delta
		busy = true
	else:
		_pet_moving = 0.0
		if _eating > 0.0:
			_pet_face = -1.0  # facing the bowl
			var before := _eating
			_eating -= delta
			if int(before * 2.0) != int(_eating * 2.0) and _eating > 0.8:
				Sfx.play("munch")
			if _eating <= 0.0:
				_eating = 0.0
				Sfx.play(Companion.VOICES.get(GameState.equipped("pet").kind, ["", "pick"])[1])
				_arm_bedtime()
			busy = true
		elif _walker:
			_pet_face = _facing
	queue_redraw()
	return busy


## Where your companion goes to be a step behind your buddy (its feet).
func _follow_at() -> Vector2:
	return Vector2(clampf(_walk_x - _facing * 52.0, 28.0, DESIGN.x - 28.0), WALK_Y + 2.0)


var _pet_face := 1.0


## Once your buddy's been standing still BED_AFTER seconds, off your
## companion goes to its bed (a walk in between cancels it).
func _arm_bedtime() -> void:
	if _bed_armed or not is_inside_tree():
		return
	_bed_armed = true
	var token := _bed_token
	get_tree().create_timer(BED_AFTER).timeout.connect(func():
		if token == _bed_token and _bed_armed and is_instance_valid(self):
			_pet_in_bed = true
			queue_redraw())


## Whether your companion's curled up in its bed: once your buddy's been
## standing still a while, or while they're out on a ride.
func _companion_in_bed() -> bool:
	return _eating <= 0.0 and (_pet_in_bed or _walker == null or not _walker.visible)


## Your companion's bed and bowl, right of the rug, with your companion
## curled up asleep in it when it's there.
func _draw_pet_bed() -> void:
	var look := Decor.find(Decor.PET_BEDS, GameState.decor.get("petbed", ""))
	if not _blit("petbed_%s_back" % look.id, BED_AT):
		return
	var kind: String = GameState.equipped("pet").get("kind", "")
	if kind != "" and _companion_in_bed():
		var texture := _companion_texture(kind, "sleep")
		if texture:
			var spot := BED_AT * ART + Vector2(10, -4)
			draw_texture_rect(texture, Rect2(spot, texture.get_size() * 2.0), false)
			draw_set_transform(_offset() + spot * _zoom(), 0.0, Vector2.ONE * _zoom())
			Companion.draw_gear(self, kind, "sleep", Companion.level_for(GameState.feet_with(GameState.loadout.pet)), 2.0)
			draw_set_transform(_offset(), 0.0, Vector2.ONE * _zoom())
	_blit("petbed_%s_front" % look.id, BED_AT)
	# A named companion has its name painted on a little sign by the bed.
	var pet := GameState.equipped("pet")
	if kind != "" and GameState.pet_names.has(pet.id):
		_text((BED_AT + Vector2(18, 23)) * ART, GameState.pet_called(pet), 11, LABEL)
	_draw_food()


## Your companion, a step behind your buddy: trotting when it's on the
## move, sitting when it stops, and dipping its head into the bowl to eat.
func _draw_companion() -> void:
	var kind: String = GameState.equipped("pet").get("kind", "")
	if kind == "" or _companion_in_bed():
		return
	if _walker == null and _eating <= 0.0:
		return
	var at := _pet_at if _pet_at.x >= 0.0 else _follow_at()
	var pose := "run%d" % (int(_pet_moving * Buddy.PET_RUN_FPS) % Buddy.PET_RUN_FRAMES) if _pet_moving > 0.0 else "sit"
	var texture := _companion_texture(kind, pose)
	if texture == null:
		return
	var art := texture.get_size() * 2.0
	var eating := _eating > 0.0 and _pet_moving == 0.0
	# Eating, it bobs its head down to the bowl and up again.
	var dip := (0.22 + absf(sin(_eating * 6.0)) * 0.12) if eating else 0.0
	var feet := at * _zoom() + _offset()
	var face := -1.0 if _pet_face < 0.0 else 1.0
	var t := Transform2D(dip * face, Vector2(face, 1.0) * _zoom(), 0.0, feet) * Transform2D(0.0, Vector2(-art.x / 2.0, -art.y + 2.0))
	draw_set_transform_matrix(t)
	draw_texture_rect(texture, Rect2(Vector2.ZERO, art), false)
	Companion.draw_gear(self, kind, pose, Companion.level_for(GameState.feet_with(GameState.loadout.pet)), 2.0)
	draw_set_transform(_offset(), 0.0, Vector2.ONE * _zoom())
	if eating and _eating < 1.2:
		_text(at + Vector2(0, -art.y - 4), "Yum!", 14, Color("fff3e0"))


func _companion_texture(kind: String, pose: String) -> Texture2D:
	var key := kind + "_" + pose
	if not _companion_art.has(key):
		_companion_art[key] = load("res://art/pets/%s.png" % key)
	return _companion_art[key]


## The food in the bowl, as full as it is (it empties as you drive).
func _draw_food() -> void:
	var level := GameState.bowl_level()
	if level <= 0.0:
		return
	# Kibble in three rows, a pixel of the art each: the bottom row first,
	# heaped up when it's full.
	var rows := [[12, [28, 29, 30]], [11, [27, 28, 29, 30, 31]], [10, [28, 29, 30]]]
	var shades := [Color("6a4020"), Color("9a6534"), Color("b88048")]
	var filled := ceili(level * 3.0)
	for r in filled:
		for x in rows[r][1]:
			var colour: Color = shades[(x + r) % 3]
			draw_rect(Rect2((BED_AT + Vector2(x, rows[r][0])) * ART, Vector2(ART, ART)), colour)


var _companion_art := {}  # "dog_sit" -> texture (kept, so it isn't freed while drawn)


func _draw_picture() -> void:
	var r := PICTURE
	if not _pixel:
		draw_rect(Rect2(r.position + Vector2(4, r.size.y - 2), Vector2(r.size.x - 8, 3)), Color(0, 0, 0, 0.25))
		draw_rect(r.grow(1), UiTheme.OUTLINE)
		draw_rect(r, Color("c9a06a"))
	var inner := _snap(r.grow(-6)) if _pixel else r.grow(-5)
	draw_rect(inner, Color("fbf6ea"))
	var frame: String = GameState.decor.frame
	var texture: Texture2D = null
	if frame.begins_with("postcard:"):
		texture = _postcard_texture(frame.trim_prefix("postcard:"))
	elif frame.begins_with("photo:"):
		texture = _photo_texture(frame.trim_prefix("photo:"))
	var picture := inner.grow(-2)
	if texture:
		# Fitted inside, keeping its shape.
		var scale := minf(picture.size.x / texture.get_width(), picture.size.y / texture.get_height())
		var fit := Vector2(texture.get_width(), texture.get_height()) * scale
		draw_texture_rect(texture, Rect2(picture.get_center() - fit / 2.0, fit), false)
	else:
		draw_rect(picture, Color("e7dcc8"))
		_text(picture.get_center() + Vector2(0, 5), "?", 16, Color("b8a888"))


func _draw_paint() -> void:
	var colours := [GameState.paint_color(Time.get_ticks_msec() / 1000.0), Color("3d7fbf"), Color("e8c040")]
	for i in 3:
		var can := Rect2(PAINT.position.x + i * 20, PAINT.position.y + (4 if i == 1 else 0), 18, 28 - (4 if i == 1 else 0))
		if _pixel:
			# The cans are in the art; their labels are the colours.
			var label := _snap(Rect2(can.position.x, can.position.y + 9, can.size.x, can.size.y - 15))
			draw_rect(label, colours[i])
			draw_rect(Rect2(label.position, Vector2(label.size.x, 3)), Color(1, 1, 1, 0.3))
			draw_rect(Rect2(label.position.x, label.end.y - 3, label.size.x, 3), Color(0, 0, 0, 0.25))
			continue
		draw_rect(can.grow(1), UiTheme.OUTLINE)
		draw_rect(can, Color("b8bcc0"))
		draw_rect(Rect2(can.position.x, can.position.y + 6, can.size.x, can.size.y - 12), colours[i])
		draw_rect(Rect2(can.position.x, can.position.y, can.size.x, 3), Color("8a8e92"))


func _draw_souvenirs() -> void:
	var found := GameState.souvenirs_found()
	if arranging:
		# Every spot, so you can see where there's room.
		for spot in souvenir_spots():
			draw_rect(spot.grow(1), Color(1, 1, 1, 0.18), false, 1.0)
		if _hover.get("kind") == "spot":
			draw_rect(souvenir_spots()[_hover.index].grow(3), Color.WHITE, false, 2.0)
	for place in souvenir_places():
		var rect: Rect2 = place[1]
		var texture := Souvenirs.texture(place[0].id)
		if found.has(place[0].id):
			# A shadow on the wall behind, and a dark line where it sits on the shelf.
			draw_texture_rect(texture, Rect2(rect.position + Vector2(3, -1), rect.size), false, Color(0.05, 0.02, 0.08, 0.28))
			draw_rect(_snap(Rect2(rect.position.x + 2, rect.end.y - 1, rect.size.x, 3)), Color(0.05, 0.02, 0.08, 0.3))
			draw_texture_rect(texture, rect, false)
		else:
			draw_texture_rect(texture, rect, false, Color(0.12, 0.08, 0.06, 0.16))
		if _hover.get("kind") == "souvenir" and _hover.souvenir.id == place[0].id:
			draw_rect(rect.grow(3), UiTheme.GOLD, false, 2.0)
		if picked == place[0].id:
			draw_rect(rect.grow(4), UiTheme.GOLD, false, 3.0)


## The parking spot, with the ride you're on in it (empty on foot), and
## what stands round it.
## The most a ride's art is blown up in the spot, and how tall (image
## pixels) a ride is to get all of it.
const PARK_ZOOM := 4.5
const PARK_TALL := 36.0


func _draw_parking() -> void:
	var floor_at := Vector2(0, FLOOR_Y / ART)
	if _pixel:
		_blit("left_" + Decor.find(Decor.LEFT, GameState.decor.left).id, floor_at)
		_blit("right_" + Decor.find(Decor.RIGHT, GameState.decor.right).id, floor_at)
	else:
		for x in [SPOT.position.x, SPOT.end.x - 4]:
			draw_rect(Rect2(x, SPOT.position.y, 4, SPOT.size.y), STRIPE)
	var id: String = GameState.loadout.vehicle
	if _hover.get("kind") == "parking":
		draw_rect(SPOT.grow(-2), UiTheme.GOLD, false, 2.5)
	var layers := _layers(id) if id != "feet" else []
	var plate := Rect2(SPOT.get_center().x - 92, SPOT.end.y - PLATE_HEIGHT - 4, 184, PLATE_HEIGHT)
	if layers.is_empty():
		_draw_plate(plate, "ON FOOT", "Click to pick a ride")
	else:
		var first: Texture2D = layers[0].lines if layers[0].lines else layers[0].paint
		var art := first.get_size()
		# As big as fits: the spot's floor, above its name plate.
		var room := Vector2(SPOT.size.x - 24, plate.position.y - SPOT.position.y - 10)
		# Rides you stand on (a skateboard, a surfboard) are low and flat: blown
		# up to fill the spot they'd look as big as a car, so they're shown
		# at their size next to the others.
		var zoom := minf(PARK_ZOOM * minf(1.0, sqrt(art.y / PARK_TALL)), minf(room.x / art.x, room.y / art.y))
		var shown := (art * zoom).round()
		var at := Rect2(Vector2(SPOT.get_center().x - shown.x / 2.0, plate.position.y - 6 - shown.y).floor(), shown)
		# A warm pool of light under it, as if from a lamp overhead.
		for k in 4:
			var glow := Vector2(SPOT.get_center().x, at.end.y - 4)
			draw_set_transform(_offset() + glow * _zoom(), 0.0, Vector2(_zoom() * (1.0 + k * 0.25), _zoom() * (0.22 + k * 0.06)))
			draw_circle(Vector2.ZERO, shown.x * 0.42, Color(1, 0.85, 0.55, 0.05))
			draw_set_transform(_offset(), 0.0, Vector2.ONE * _zoom())
		if id == _rolling:
			# Out of the spot and back in again, with a puff of dust behind.
			var t := clampf(float(Time.get_ticks_msec() - _rolling_ms) / ROLL_MS, 0.0, 1.0)
			at.position.x += roundf(sin(PI * t) * SPOT.size.x * 0.6)
			for k in 3:
				var puff := Vector2(at.position.x - 6 - k * 12, at.end.y - 8 - k * 4)
				draw_circle(puff, (8.0 - k * 2) * sin(PI * t), Color(0.85, 0.82, 0.75, 0.5 * sin(PI * t)))
		_draw_vehicle(layers, at, GameState.paint_color(Time.get_ticks_msec() / 1000.0))
		_draw_wash(at)
		var item := Catalog.find("vehicle", id)
		_draw_plate(plate, String(item.get("name", "")).to_upper(), "%s ft per key" % Fmt.number(item.get("feet", 0)))
	if _walker and _walker.visible:
		draw_set_transform(_offset() + Vector2(_walk_x, WALK_Y) * _zoom(), 0.0, Vector2(_zoom() * 2.2, _zoom() * 0.6))
		draw_circle(Vector2.ZERO, 8.0, Color(0, 0, 0, 0.28))
		draw_set_transform(_offset(), 0.0, Vector2.ONE * _zoom())


## A licence plate along the front of the spot: the ride's name, and a
## smaller line under it.
func _draw_plate(r: Rect2, name: String, line: String) -> void:
	r = _snap(r)
	draw_rect(Rect2(r.position + Vector2(3, 3), r.size), Color(0.07, 0.04, 0.1, 0.45))
	draw_rect(r.grow(3), UiTheme.OUTLINE)
	draw_rect(r, Color("ecd8b0"))
	draw_rect(Rect2(r.position, Vector2(r.size.x, 3)), Color("fff6e3"))
	draw_rect(Rect2(r.position.x, r.end.y - 3, r.size.x, 3), Color("c9a27e"))
	draw_rect(Rect2(r.position.x, r.position.y, 6, r.size.y), Color("d8343b"))
	draw_rect(Rect2(r.end.x - 6, r.position.y, 6, r.size.y), Color("d8343b"))
	for x in [r.position.x + 12, r.end.x - 15]:
		draw_rect(Rect2(x, r.get_center().y - 2, 3, 3), Color("9496b0"))
	var font := _font()
	var width := r.size.x - 36
	draw_string(font, Vector2(r.position.x + 18, r.position.y + 16), name, HORIZONTAL_ALIGNMENT_CENTER, width, 14,
			Color("2a1d36"))
	draw_string(font, Vector2(r.position.x + 18, r.position.y + 27), line, HORIZONTAL_ALIGNMENT_CENTER, width, 10,
			Color("7d4630"))


## The ride picker: a spot for every ride, with the ones you've unlocked
## parked in theirs and the rest empty.
func _draw_picker() -> void:
	if not picking:
		return
	draw_rect(Rect2(Vector2.ZERO, DESIGN), Color(0.04, 0.02, 0.07, 0.72))
	var p := PICKER
	draw_rect(p.grow(9), UiTheme.OUTLINE)
	draw_rect(p.grow(6), Color("7d4630"))
	draw_rect(Rect2(p.position - Vector2(6, 6), Vector2(p.size.x + 12, 3)), Color("c4845a"))
	draw_rect(Rect2(p.position.x - 6, p.end.y + 3, p.size.x + 12, 3), Color("5a2f26"))
	draw_rect(p.grow(3), Color("2e1a1e"))
	draw_rect(p, Color("3d3842"))
	draw_rect(Rect2(p.position, Vector2(p.size.x, 60)), Color("2a2430"))
	draw_rect(Rect2(p.position.x, p.position.y + 60, p.size.x, 3), Color("e0b23a"))
	var all := choices()
	var owned := all.filter(func(item): return GameState.owns(item.id)).size()
	_text(Vector2(p.position.x + 24, p.position.y + 40), "Pick a ride", 26, UiTheme.GOLD, p.size.x / 2.0,
			HORIZONTAL_ALIGNMENT_LEFT)
	_text(Vector2(p.get_center().x, p.position.y + 38), "%d of %d unlocked" % [owned, all.size()], 14, LABEL,
			p.size.x / 2.0 - 70, HORIZONTAL_ALIGNMENT_RIGHT)
	var close := picker_close()
	draw_rect(close.grow(2), UiTheme.OUTLINE)
	draw_rect(close, Color("d8343b") if _hover.get("kind") == "close" else Color("a8282e"))
	draw_rect(Rect2(close.position, Vector2(close.size.x, 3)), Color("f06a5d"))
	draw_line(close.position + Vector2(9, 9), close.end - Vector2(9, 9), Color.WHITE, 3.0)
	draw_line(Vector2(close.end.x - 9, close.position.y + 9), Vector2(close.position.x + 9, close.end.y - 9), Color.WHITE, 3.0)
	var paint := GameState.paint_color(Time.get_ticks_msec() / 1000.0)
	for i in picker_range(picker_page):
		var item: Dictionary = all[i]
		var cell := picker_cell(i)
		var mine := GameState.owns(item.id)
		var hovered: bool = _hover.get("kind") == "choice" and _hover.item.id == item.id
		# A little parking spot of its own.
		draw_rect(cell, Color("4f4852") if mine else Color("35303a"))
		draw_rect(Rect2(cell.position.x, cell.position.y, cell.size.x, 4), Color(0, 0, 0, 0.25))
		var line := STRIPE if mine else Color(STRIPE, 0.3)
		draw_rect(Rect2(cell.position.x, cell.position.y, 3, cell.size.y), line)
		draw_rect(Rect2(cell.end.x - 3, cell.position.y, 3, cell.size.y), line)
		if not mine:
			if hovered:
				draw_rect(cell.grow(2), Color(1, 1, 1, 0.35), false, 2.0)
			continue
		if item.id == "feet":
			# Your buddy, in what they're wearing: on foot.
			var z := 1.5
			var origin := Vector2(cell.get_center().x - 16 * z, cell.end.y - 24 - 44 * z).floor()
			var stamp := func(tex: Texture2D, at: Vector2, color: Color) -> void:
				draw_texture_rect(tex, Rect2(origin + at * Buddy.ART_RES * z, tex.get_size() * z), false, color)
			var outfit := Look.outfit_of(["hat", "suit", "extra"].map(func(slot): return GameState.equipped(slot)))
			Look.draw_pilot(stamp, GameState.look, Look.BODY, Vector2.ZERO, Vector2.ZERO, false, outfit)
		else:
			var layers := _layers(item.id)
			if not layers.is_empty():
				var first: Texture2D = layers[0].lines if layers[0].lines else layers[0].paint
				var art := first.get_size()
				var room := cell.size - Vector2(16, 44)
				var zoom := minf(2.0, minf(room.x / art.x, room.y / art.y))
				var shown := art * zoom
				_draw_vehicle(layers, Rect2(Vector2(cell.get_center().x - shown.x / 2.0, cell.end.y - 26 - shown.y).floor(),
						shown), paint)
		_text(Vector2(cell.get_center().x, cell.end.y - 7), item.name, 12, LABEL)
		if GameState.loadout.vehicle == item.id:
			draw_rect(cell.grow(3), UiTheme.GOLD, false, 3.0)
			_text(Vector2(cell.get_center().x, cell.position.y + 18), "Riding", 12, UiTheme.GOLD)
		elif hovered:
			draw_rect(cell.grow(3), Color.WHITE, false, 2.5)
	var paged := picker_pages() > 1
	_text(Vector2(p.position.x + 24, p.end.y - 16), "Finish trips and weekly challenges to unlock more rides · Esc closes",
			12, Color(LABEL, 0.7), p.size.x - (460 if paged else 320), HORIZONTAL_ALIGNMENT_LEFT)
	if paged:
		for dir in [-1, 1]:
			var turn := picker_turn(dir)
			var on: bool = _hover.get("kind") == "turn" and _hover.dir == dir
			draw_rect(turn.grow(2), UiTheme.OUTLINE)
			draw_rect(turn, Color("5a4a6a") if on else Color("44384f"))
			draw_rect(Rect2(turn.position, Vector2(turn.size.x, 2)), Color(1, 1, 1, 0.15))
			_text(Vector2(turn.get_center().x, turn.position.y + 19), "‹" if dir < 0 else "›", 20,
					UiTheme.GOLD if on else LABEL)
		_text(Vector2((picker_turn(-1).end.x + picker_turn(1).position.x) / 2.0, picker_turn(1).position.y + 18),
				"%d/%d" % [picker_page + 1, picker_pages()], 12, LABEL)
	var more := picker_more()
	var lit: bool = _hover.get("kind") == "more"
	draw_rect(more.grow(2), UiTheme.OUTLINE)
	draw_rect(more, Color("5a4a6a") if lit else Color("44384f"))
	draw_rect(Rect2(more.position, Vector2(more.size.x, 2)), Color(1, 1, 1, 0.15))
	_text(Vector2(more.get_center().x, more.position.y + 18), "Paint, decals and engines  ›", 13,
			UiTheme.GOLD if lit else LABEL)


func _draw_vehicle(layers: Array, at: Rect2, paint: Color) -> void:
	_draw_cast_shadow(layers, at)
	draw_rect(Rect2(at.position.x + 6, at.end.y - 4, at.size.x - 12, 5), Color(0, 0, 0, 0.25))
	for frame in layers:
		if frame.paint:
			draw_texture_rect(frame.paint, at, false, paint)
		if frame.lines:
			draw_texture_rect(frame.lines, at, false)


## The vehicle's shadow on the floor, thrown back and to the right by the
## light from the windows: the vehicle laid down behind itself, squashed flat.
func _draw_cast_shadow(layers: Array, at: Rect2) -> void:
	const LEAN := 0.55
	const SQUASH := 0.28
	var base := at.end.y - 3.0
	var lay := Transform2D(Vector2(1, 0), Vector2(-LEAN, SQUASH), Vector2(LEAN * base, base * (1.0 - SQUASH)))
	draw_set_transform_matrix(Transform2D(0.0, Vector2.ONE * _zoom(), 0.0, _offset()) * lay)
	for frame in layers:
		for texture in [frame.paint, frame.lines]:
			if texture:
				draw_texture_rect(texture, at, false, Color(0.05, 0.02, 0.08, 0.42))
	draw_set_transform(_offset(), 0.0, Vector2.ONE * _zoom())


## A parked vehicle's first frame, back and front: [{paint, lines}, ...].
## Kept, as a drawing only holds on to a texture while something else does.
func _layers(id: String) -> Array:
	if not _vehicle_frames.has(id):
		var layers := []
		for layer in ["back", "front"]:
			var frames := Vehicle.load_frames(id, layer)
			if not frames.is_empty():
				layers.append(frames[0])
		_vehicle_frames[id] = layers
	return _vehicle_frames[id]


# --- Up high: windows, lamps and postcards -------------------------------------

func _draw_top() -> void:
	if not _pixel:
		draw_rect(Rect2(0, 0, DESIGN.x, TOP), Color(0, 0, 0, 0.12))
		draw_rect(Rect2(0, TOP - 6, DESIGN.x, 10), WOOD_DARK)
		draw_line(Vector2(0, TOP - 5), Vector2(DESIGN.x, TOP - 5), Color(1, 1, 1, 0.1), 1.0)
	# The postcard string, and the newest postcards pegged on it.
	var places := postcard_places(GameState.postcards)
	if places.is_empty():
		return
	var string := PackedVector2Array()
	var x := 248.0
	while x <= 712.0:
		string.append(Vector2(x, 13.0 + _sag(x)))
		x += 16.0
	draw_polyline(string, Color("d9cfbd"), 1.2)
	for end in [string[0], string[-1]]:
		draw_circle(end, 2.5, Color("9a9a9a"))
	for place in places:
		var rect: Rect2 = place[1]
		draw_rect(rect.grow(3), Color(0, 0, 0, 0.25))
		draw_rect(rect.grow(2), Color("fbf6ea"))
		var texture := _postcard_texture(place[0].id)
		if texture:
			draw_texture_rect(texture, rect, false)
		draw_rect(Rect2(rect.get_center().x - 2, rect.position.y - 5, 4, 8), Color("c9a06a"))
		if _hover.get("kind") == "postcard" and _hover.stop.id == place[0].id:
			draw_rect(rect.grow(4), UiTheme.GOLD, false, 2.0)


## The pennants hanging from the beam (bought in the gift shops), spread
## evenly along it in trip order: [trip id, rect]. They're taken down for the
## Fourth of July, when the bunting goes up.
const PENNANT_SIZE := Vector2(22, 34)


static func pennant_places() -> Array:
	if Scenery.holiday(Scenery.date_now()) == "fourth":
		return []
	var hung := GameState.pennants_hung()
	var out := []
	for i in hung.size():
		var x := DESIGN.x * (i + 1) / (hung.size() + 1)
		out.append([hung[i], Rect2(x - PENNANT_SIZE.x / 2.0, TOP + 2.0, PENNANT_SIZE.x, PENNANT_SIZE.y)])
	return out


func _draw_pennants() -> void:
	var places := pennant_places()
	if places.is_empty():
		return
	# The string they hang from, looping down between them.
	var pins := [Vector2(6, TOP + 2.0)]
	for place in places:
		pins.append(Vector2(place[1].get_center().x, TOP + 2.0))
	pins.append(Vector2(DESIGN.x - 6, TOP + 2.0))
	var string := PackedVector2Array()
	for i in range(1, pins.size()):
		var from: Vector2 = pins[i - 1]
		var to: Vector2 = pins[i]
		var sag := minf(8.0, (to.x - from.x) * 0.06)
		for k in 9:
			var f := k / 8.0
			string.append(from.lerp(to, f) + Vector2(0, sag * sin(PI * f)))
	draw_polyline(string, Color("d9cfbd"), 1.2)
	var k := 0
	for place in places:
		var rect: Rect2 = place[1]
		var sway := sin(_now() * 1.1 + k * 1.9) * 1.2
		GiftShop.draw_hanging(self, place[0], Vector2(rect.get_center().x, rect.position.y), rect.size.x, rect.size.y, sway)
		draw_circle(Vector2(rect.get_center().x, rect.position.y), 1.6, Color("c9a06a"))
		if _hover.get("kind") == "pennant" and _hover.trip.id == place[0]:
			draw_rect(rect.grow(3), UiTheme.GOLD, false, 1.5)
		k += 1


func _postcard_texture(id: String) -> Texture2D:
	if not _postcard_textures.has(id):
		var path := "res://art/postcards/%s.png" % id
		_postcard_textures[id] = load(path) if ResourceLoader.exists(path) else null
	return _postcard_textures[id]


## A window onto the sky at this hour: sun by day, moon and stars at night,
## hills (snowy at Christmas) along the bottom.
func _draw_window(r: Rect2, hour: float, holiday: String) -> void:
	var dark := Scenery.darkness(hour)
	if not (_pixel and _art_texture("window")):
		draw_rect(r.grow(5), WOOD_DARK)
	var sky: Array = Photo.sky(hour)
	draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
			PackedColorArray([sky[0], sky[0], sky[1], sky[1]]))
	var first: bool = r == WINDOWS[0]
	if dark > 0.5:
		var dice := RandomNumberGenerator.new()
		dice.seed = int(r.position.x)
		for k in 14:
			var star := r.position + Vector2(dice.randf() * r.size.x, dice.randf() * r.size.y * 0.6)
			draw_rect(Rect2(star, Vector2(1.5, 1.5)), Color(1, 1, 0.9, (dark - 0.5) * 2.0 * dice.randf_range(0.5, 1.0)))
	if dark < 0.7 and first == (hour < 13.0):
		# The sun: low in the morning window, high at noon, low again in the evening one.
		var t := clampf((hour - 6.0) / 12.0, 0.0, 1.0)
		var across := t * 2.0 if first else t * 2.0 - 1.0
		var sun := Vector2(r.position.x + r.size.x * clampf(across, 0.1, 0.9), r.end.y - 10 - 26 * sin(PI * t))
		draw_circle(sun, 9.0, Color(1, 0.95, 0.6, 0.3 * (1.0 - dark)))
		draw_circle(sun, 6.0, Color("fff1a8").lerp(Color("f6a96b"), dark))
	elif dark >= 0.7 and not first:
		# The moon in its real phase (NightSky).
		NightSky.draw_moon(self, r.position + Vector2(r.size.x * 0.3, 14), 6.0, NightSky.moon_phase(NightSky.unix_now()),
				1.0, 1.0, Color(sky[0].lightened(0.12), 0.9))
	var hills := PackedVector2Array([Vector2(r.position.x, r.end.y)])
	var x := r.position.x
	while x <= r.end.x:
		hills.append(Vector2(x, r.end.y - 9 - 5 * sin(x * 0.045)))
		x += 6.0
	hills.append(Vector2(r.end.x, r.end.y - 9 - 5 * sin(r.end.x * 0.045)))
	hills.append(r.end)
	var season := Scenery.outdoor_season()
	var ground: Color = Color("e8eef2") if holiday == "winter" else SEASON_GROUND[season]
	draw_colored_polygon(hills, ground.lerp(Color("1a2430"), dark * 0.8))
	_draw_window_trees(r, season, dark)
	var weather := _outside_weather(hour)
	_draw_window_weather(r, weather, dark)
	var pane := "window_broken" if GameState.trips_completed() < Decor.WINDOW_TRIPS else "window"
	if _pixel and _blit(pane, (r.position / ART).round() - Vector2(2, 2)):
		pass
	else:
		_draw_window_frame(r)
	if weather == "snow":
		# A little drift of snow on the outside of the sill.
		draw_rect(Rect2(r.position.x + 2, r.end.y - 3, r.size.x - 4, 3), Color("eef4fa").lerp(Color("7a8696"), dark * 0.6))
	_draw_curtains(r, dark)


const SEASON_GROUND := {spring = Color("5f8f4a"), summer = Color("4a7044"), autumn = Color("8a7a3c"),
		winter = Color("7a7050"), snow = Color("e8eef2")}
## Each season's treetops out of the window: blossom, green, turning, bare.
const SEASON_TREES := {spring = [Color("f2b6cc"), Color("6a9a4a")], summer = [Color("3f6a3a"), Color("527f40")],
		autumn = [Color("d9652b"), Color("e8a32a")], winter = [], snow = []}


## A few trees on the hills out of a window, in the season's colours (only
## their bare trunks in the winter).
func _draw_window_trees(r: Rect2, season: String, dark: float) -> void:
	var night := Color("1a2430")
	var colors: Array = SEASON_TREES[season]
	for k in 3:
		var x := r.position.x + r.size.x * (0.18 + 0.3 * k) + 7.0 * sin(r.position.x + k)
		var base := Vector2(x, r.end.y - 9 - 5 * sin(x * 0.045) + 2)
		draw_line(base, base + Vector2(0, -9), Color("5a4030").lerp(night, dark * 0.8), 2.0)
		if colors.is_empty():
			for side in [-1.0, 1.0]:
				draw_line(base + Vector2(0, -6), base + Vector2(4.0 * side, -11), Color("5a4030").lerp(night, dark * 0.8), 1.0)
			continue
		for b in 3:
			var c: Color = colors[(k + b) % colors.size()]
			draw_circle(base + Vector2(-3.5 + 3.5 * b, -11 - (2.5 if b == 1 else 0.0)), 4.5, c.lerp(night, dark * 0.8))
		if season == "spring":
			for p in 3:
				draw_rect(Rect2(base + Vector2(-4 + 3 * p, -14 + 2 * (p % 2)), Vector2(1.5, 1.5)),
						Color("ffe3ec").lerp(night, dark * 0.8))


## Little touches for the season (not over a holiday's own): tulips on the
## window sills in the spring, sunflowers in the summer, and in the autumn a
## string of leaves along the beam and gourds on the sills.
func _draw_season(holiday: String, hour: float) -> void:
	var dark := Scenery.darkness(hour) * 0.6
	var night := Color(0.18, 0.2, 0.32)
	var season := Scenery.outdoor_season()
	var sills := holiday not in ["winter", "halloween"]
	match season:
		"spring":
			if sills:
				for window in WINDOWS:
					for x in [window.position.x + 22, window.end.x - 26]:
						_draw_pot(Vector2(x, window.end.y + 1), dark)
						for f in 3:
							var stem := Vector2(x - 4 + 4 * f, window.end.y - 7)
							var head := stem + Vector2(0, -6 - 2 * (f % 2))
							draw_line(stem, head, Color("4a7a3a").lerp(night, dark), 1.5)
							var bloom: Color = [Color("e8455a"), Color("f2c230"), Color("e86ab0")][f]
							draw_colored_polygon(PackedVector2Array([head + Vector2(-2.5, 0), head + Vector2(2.5, 0),
									head + Vector2(2.5, -4), head + Vector2(1, -2.5), head + Vector2(0, -4.5),
									head + Vector2(-1, -2.5), head + Vector2(-2.5, -4)]), bloom.lerp(night, dark))
		"summer":
			if sills:
				for window in WINDOWS:
					var x: float = window.end.x - 26
					_draw_pot(Vector2(x, window.end.y + 1), dark)
					var head := Vector2(x, window.end.y - 20)
					draw_line(Vector2(x, window.end.y - 7), head, Color("4a7a3a").lerp(night, dark), 2.0)
					draw_circle(head + Vector2(5, 7), 2.5, Color("5a8a3a").lerp(night, dark))
					for k in 10:
						var a := k * TAU / 10.0
						draw_circle(head + Vector2(cos(a), sin(a)) * 4.5, 2.2, Color("f2c230").lerp(night, dark))
					draw_circle(head, 3.0, Color("6a4020").lerp(night, dark))
		"autumn":
			if holiday == "":
				var k := 0
				for at in _garland(TOP + 2.0, 16.0):
					var c: Color = Scenery.LEAF_COLORS[k % Scenery.LEAF_COLORS.size()]
					var tilt := 0.5 * sin(k * 1.9)
					var leaf := PackedVector2Array()
					for p in [Vector2(0, -1), Vector2(4, 2), Vector2(2.5, 3), Vector2(3, 7), Vector2(0, 5.5),
							Vector2(-3, 7), Vector2(-2.5, 3), Vector2(-4, 2)]:
						leaf.append(at + p.rotated(tilt))
					draw_colored_polygon(leaf, c.lerp(night, dark))
					k += 1
			if sills:
				for window in WINDOWS:
					var x: float = window.end.x - 24
					draw_circle(Vector2(x, window.end.y - 3), 4.5, Color("e8862a").lerp(night, dark))
					draw_circle(Vector2(x + 8, window.end.y - 2.5), 3.5, Color("f2d27a").lerp(night, dark))
					draw_rect(Rect2(x - 0.5, window.end.y - 9, 1.5, 3), Color("4a6a2a").lerp(night, dark))
		"winter", "snow":
			if holiday == "":
				# Frost in the bottom corners of the panes.
				for window in WINDOWS:
					for corner in [Vector2(window.position.x + 4, window.end.y - 4), Vector2(window.end.x - 4, window.end.y - 4)]:
						draw_circle(corner, 7.0, Color(1, 1, 1, 0.22))
						draw_circle(corner, 4.0, Color(1, 1, 1, 0.25))


## A little clay flower pot on a window sill at `base`.
func _draw_pot(base: Vector2, dark: float) -> void:
	var clay := Color("c2643a").lerp(Color(0.18, 0.2, 0.32), dark)
	draw_colored_polygon(PackedVector2Array([base + Vector2(-6, -8), base + Vector2(6, -8), base + Vector2(4.5, 0),
			base + Vector2(-4.5, 0)]), clay)
	draw_rect(Rect2(base + Vector2(-7, -9), Vector2(14, 2.5)), clay.lightened(0.15))


func _outside_weather(hour: float) -> String:
	return Scenery.weather(GameState.current_stop().get("region", ""), hour)


## Weather stays outside: rain, storms and snow only ever show through the glass.
func _draw_window_weather(r: Rect2, weather: String, dark: float) -> void:
	if weather not in ["rain", "storm", "snow"]:
		return
	var now := Time.get_ticks_msec() / 1000.0
	var dice := RandomNumberGenerator.new()
	dice.seed = int(r.position.x) * 7 + 3
	draw_rect(r, Color(0.4, 0.44, 0.52, 0.7 if weather != "snow" else 0.4).lerp(Color(0.05, 0.07, 0.1, 0.5), dark))
	if weather == "snow":
		var flake := Color("ffffff").lerp(Color("aab4c4"), dark * 0.6)
		for k in 26:
			var speed := dice.randf_range(10.0, 22.0)
			var y := fposmod(dice.randf() * r.size.y + now * speed, r.size.y)
			var x := fposmod(dice.randf() * r.size.x + sin(now * 0.8 + k) * 4.0, r.size.x)
			var size := 1.5 if dice.randf() < 0.6 else 2.5
			draw_rect(Rect2(r.position + Vector2(x, y), Vector2(size, size)), flake)
		return
	if weather == "storm" and fposmod(now, 7.3) < 0.12:
		draw_rect(r, Color(0.9, 0.92, 1.0, 0.55))
	var streak := Color("e4eef8").lerp(Color("8090a8"), dark * 0.6)
	streak.a = 0.9
	var count := 34 if weather == "storm" else 22
	for k in count:
		var speed := dice.randf_range(150.0, 210.0)
		var y := fposmod(dice.randf() * r.size.y + now * speed, r.size.y + 10.0) - 10.0
		var x := fposmod(dice.randf() * r.size.x - (now * speed) * 0.25, r.size.x)
		var top := r.position + Vector2(x, y)
		var tail := top + Vector2(-3.5, 12.0)
		top.y = maxf(top.y, r.position.y)
		tail.y = minf(tail.y, r.end.y)
		if tail.y > top.y and tail.x > r.position.x:
			draw_line(top, tail, streak, 1.0)


func _draw_window_frame(r: Rect2) -> void:
	draw_line(Vector2(r.get_center().x, r.position.y), Vector2(r.get_center().x, r.end.y), WOOD_DARK, 3.0)
	draw_line(Vector2(r.position.x, r.get_center().y), Vector2(r.end.x, r.get_center().y), WOOD_DARK, 3.0)
	draw_rect(Rect2(r.position.x - 7, r.end.y + 3, r.size.x + 14, 5), WOOD)


func _draw_curtains(r: Rect2, dark: float) -> void:
	var curtain := Decor.find(Decor.CURTAINS, GameState.decor.curtains)
	if curtain.has("color"):
		var cloth := Color(curtain.color).lerp(Color("1a2030"), dark * 0.5)
		for side in [0, 1]:
			var x0 := r.position.x - 8 if side == 0 else r.end.x - 26
			var drape := PackedVector2Array([Vector2(x0, r.position.y - 6), Vector2(x0 + 34, r.position.y - 6),
					Vector2(x0 + (22 if side == 0 else 26), r.end.y + 2), Vector2(x0 + (8 if side == 0 else 12), r.end.y + 2)])
			if side == 1:
				drape = PackedVector2Array([Vector2(x0, r.position.y - 6), Vector2(x0 + 34, r.position.y - 6),
						Vector2(x0 + 26, r.end.y + 2), Vector2(x0 + 12, r.end.y + 2)])
			if curtain.id == "lace":
				cloth.a = 0.7
			draw_colored_polygon(drape, cloth)
			match curtain.id:
				"gingham":
					for k in range(0, 34, 8):
						draw_line(Vector2(x0 + k, r.position.y - 6), Vector2(x0 + k * 0.6 + 8, r.end.y + 2), Color(1, 1, 1, 0.35), 2.0)
				"velvet":
					# Deep folds and a gold tie-back.
					for k in range(3, 34, 9):
						draw_line(Vector2(x0 + k, r.position.y - 6), Vector2(x0 + k * 0.55 + 9, r.end.y + 2), Color(0, 0, 0, 0.3), 3.0)
						draw_line(Vector2(x0 + k + 3, r.position.y - 6), Vector2(x0 + k * 0.55 + 12, r.end.y + 2), Color(1, 0.7, 0.85, 0.18), 1.5)
					draw_rect(_snap(Rect2(x0 + 10 + side * 2, r.position.y + r.size.y * 0.55, 16, 3)), UiTheme.GOLD)
				"lace":
					for k in range(0, 34, 6):
						for y in range(int(r.position.y), int(r.end.y), 9):
							draw_circle(Vector2(x0 + k * (0.6 + 0.4 * (r.end.y - y) / r.size.y) + 6, y + 3), 1.5, Color(1, 1, 1, 0.6))
		draw_rect(Rect2(r.position.x - 10, r.position.y - 8, r.size.x + 20, 3), WOOD_DARK)


## Sunbeams from the windows with dust drifting in them by day, warm pools
## under the lamps, and soft shadow in the corners.
func _draw_light(hour: float) -> void:
	var sun := sun_at(hour, _outside_weather(hour))
	var day: float = sun.day
	var lean: float = sun.lean
	var color: Color = sun.color
	if day > 0.05:
		for window: Rect2 in WINDOWS:
			# The sun's side of the room gets the stronger beam; the beams lean
			# with the sun and reach further, fainter, as it gets low.
			var sunny := (window.position.x < DESIGN.x / 2.0) == (lean > 0.0)
			var strength := day * (1.0 if sunny else 0.45)
			var reach := 300.0 + 120.0 * absf(lean)
			var slant := lean * (140.0 + 160.0 * absf(lean))
			var fade := 1.0 - 0.35 * absf(lean)
			var beam: PackedVector2Array = PackedVector2Array([window.position + Vector2(0, window.size.y),
					window.end, window.end + Vector2(slant + 40, reach), window.position + Vector2(slant - 40, reach + 46)])
			draw_colored_polygon(beam, Color(color, 0.1 * strength * fade))
			var inner: PackedVector2Array = PackedVector2Array([window.position + Vector2(30, window.size.y),
					window.end - Vector2(30, 0), window.end + Vector2(slant, reach - 30), window.position + Vector2(slant, reach + 20)])
			draw_colored_polygon(inner, Color(color.lightened(0.2), 0.08 * strength * fade))
			for k in 10:
				# Dust hanging in the light, wandering a little, never falling.
				var t := _h(k, int(window.position.x))
				var at: Vector2 = window.position + Vector2(window.size.x * _h(k, 3), window.size.y) + Vector2(slant * t, reach * t)
				at += Vector2(sin(_now() * 0.4 + k) * 5.0, cos(_now() * 0.33 + k * 2.0) * 4.0)
				draw_rect(Rect2(at, Vector2(2, 2)), Color(color.lightened(0.5), 0.35 * strength * (1.0 - t)))
		_draw_sun_patch(hour, day)
		_draw_shadows(sun)
	for lamp in LAMPS.slice(0, 1) if GameState.decor.lamps == "bare" else LAMPS:
		for k in 5:
			draw_circle(lamp + Vector2(0, 26 + k * 10), 30.0 + k * 22.0, Color(1, 0.82, 0.5, 0.025))
	# The whole room takes the light's colour: gold when the sun's low, a
	# cooler blue at dawn and dusk, just warm at night under the lamps.
	draw_rect(Rect2(Vector2.ZERO, DESIGN), Color(1, 0.62, 0.3, 0.07))
	if day > 0.05:
		draw_rect(Rect2(Vector2.ZERO, DESIGN), Color(color, (0.03 + 0.09 * sun.low) * day))
		# The side away from the sun a little in shade.
		for k in 8:
			var w := DESIGN.x * (0.5 - k * 0.05)
			var x := 0.0 if lean < 0.0 else DESIGN.x - w
			draw_rect(Rect2(x, 0, w, DESIGN.y), Color(0.1, 0.06, 0.12, 0.018 * absf(lean) * day))
	if sun.twilight > 0.0:
		draw_rect(Rect2(Vector2.ZERO, DESIGN), Color(0.45, 0.42, 0.8, 0.08 * sun.twilight))
	# Corners in soft shadow.
	for k in 6:
		var inset := k * 14.0
		draw_rect(Rect2(inset, inset, DESIGN.x - inset * 2, DESIGN.y - inset * 2), Color(0.08, 0.04, 0.06, 0.05), false,
				14.0)


## The sun through the day: how much of it there is (day, 0..1, less when
## it's grey outside), which way it leans (+1 just after sunrise, light
## falling to the right; -1 at sunset), how low it is (0 at noon, 1 at
## sunrise and sunset), its colour, and how much of the blue of twilight.
static func sun_at(hour: float, weather := "clear") -> Dictionary:
	var dark := Scenery.darkness(hour)
	var day := 1.0 - dark
	var grey := weather in ["rain", "storm", "snow"]
	if grey:
		day *= 0.25
	var t := clampf((hour - 6.0) / 12.0, 0.0, 1.0)
	var lean := (0.5 - t) * 2.0
	var low := absf(lean)
	# Dawn rosy, then white-gold to noon, gold through the afternoon, and
	# deep orange at sunset.
	var stops := [[5.0, Color(1.0, 0.55, 0.5)], [7.0, Color(1.0, 0.74, 0.55)], [9.5, Color(1.0, 0.9, 0.7)],
			[12.5, Color(1.0, 0.96, 0.84)], [15.5, Color(1.0, 0.88, 0.6)], [17.5, Color(1.0, 0.68, 0.36)],
			[19.0, Color(1.0, 0.45, 0.3)], [21.0, Color(0.85, 0.4, 0.45)]]
	var color: Color = stops[0][1]
	for i in stops.size() - 1:
		if hour >= stops[i][0] and hour < stops[i + 1][0]:
			color = (stops[i][1] as Color).lerp(stops[i + 1][1], (hour - stops[i][0]) / (stops[i + 1][0] - stops[i][0]))
	if hour >= stops[-1][0]:
		color = stops[-1][1]
	if grey:
		color = color.lerp(Color(0.85, 0.88, 0.95), 0.7)
	# Twilight: the in-between light, neither day nor night.
	var twilight := clampf(1.0 - absf(dark - 0.5) * 2.0, 0.0, 1.0) if dark > 0.02 and dark < 0.98 else 0.0
	return {day = day, lean = lean, low = low, color = color, twilight = twilight}


## Shadows on the floor, cast away from the sun and longer as it gets low:
## your buddy, the mailbox, the companion's bowl and the bench.
func _draw_shadows(sun: Dictionary) -> void:
	var day: float = sun.day
	var strength := 0.22 * day
	var things := [[MAILBOX.get_center().x, MAILBOX.end.y, MAILBOX.size.x * 0.7, MAILBOX.size.y],
			[BOWL.get_center().x, BOWL.end.y, BOWL.size.x * 0.9, BOWL.size.y * 0.6],
			[BENCH.get_center().x, FLOOR_Y + 2.0, BENCH.size.x * 0.96, FLOOR_Y - BENCH.position.y]]
	if _walker and _walker.visible:
		things.append([_walk_x, WALK_Y, 26.0, 88.0])
	for thing in things:
		shadow(self, Vector2(thing[0], thing[1]), thing[2], thing[3], sun.lean, Color(0.08, 0.04, 0.1, strength))


## A shadow on the floor from something `tall` high standing `wide` across
## at `foot`, with the sun leaning `lean`: straight towards the front at
## noon, slanting off and stretching out towards sunrise and sunset.
static func shadow(canvas: CanvasItem, foot: Vector2, wide: float, tall: float, lean: float, color: Color) -> void:
	var reach := tall * (0.25 + 0.55 * absf(lean))
	var tip := foot + Vector2(lean * tall * (0.4 + 0.9 * absf(lean)), reach * 0.45)
	var half := wide / 2.0
	var tip_half := half * 0.85
	canvas.draw_colored_polygon(PackedVector2Array([foot + Vector2(-half, 0), foot + Vector2(half, 0),
			tip + Vector2(tip_half, 0), tip + Vector2(-tip_half, 0)]), color)
	# A darker contact shadow right under it.
	canvas.draw_colored_polygon(PackedVector2Array([foot + Vector2(-half, -1), foot + Vector2(half, -1),
			foot + Vector2(half * 0.9, 4), foot + Vector2(-half * 0.9, 4)]), Color(color, color.a * 1.4))


## The sun coming in through the window it's in (the left one in the
## morning, the right one after noon) and landing on the floor in a patch
## the shape of its panes, which slides across as the day goes on.
func _draw_sun_patch(hour: float, day: float) -> void:
	var t := clampf((hour - 6.0) / 12.0, 0.0, 1.0)
	var window: Rect2 = WINDOWS[0] if hour < 13.0 else WINDOWS[1]
	var lean := (0.5 - t) * 2.0  # +1 early (light falls to the right), -1 late
	var top := FLOOR_Y + 70.0 + 70.0 * absf(lean)
	var depth := 90.0 - 40.0 * absf(lean)
	var x0 := window.position.x + lean * 380.0 + (60.0 if hour < 13.0 else -60.0)
	var skew := lean * 70.0
	var warm := Color(sun_at(hour, _outside_weather(hour)).color, 0.13 * day)
	var pane := (window.size.x - 12.0) / 2.0
	for k in 2:
		var x := x0 + k * (pane + 12.0)
		draw_colored_polygon(PackedVector2Array([Vector2(x, top), Vector2(x + pane, top),
				Vector2(x + pane + skew, top + depth), Vector2(x + skew, top + depth)]), warm)
		draw_colored_polygon(PackedVector2Array([Vector2(x + 6, top + 4), Vector2(x + pane - 6, top + 4),
				Vector2(x + pane - 6 + skew, top + depth - 4), Vector2(x + 6 + skew, top + depth - 4)]), Color(warm, warm.a * 0.6))


## A repeatable "random" number in 0..1 for the room's scattered details.
static func _h(a: int, b: int) -> float:
	var n := (a * 73856093) ^ (b * 19349663) ^ 0x5bd1e995
	n = (n ^ (n >> 13)) * 1274126177
	return float((n ^ (n >> 16)) & 0xffff) / 65535.0


## After dark the garage dims, and the lamps throw pools of warm light.
func _draw_night(hour: float) -> void:
	var dark := Scenery.darkness(hour)
	if dark <= 0.01:
		return
	# Round the room, past its edges, it's simply dark.
	var night := Color(0.02, 0.02, 0.09, NIGHT * dark)
	var far := DESIGN.x * 4.0
	draw_rect(Rect2(-far, -far, far * 2.0 + DESIGN.x, far), night)
	draw_rect(Rect2(-far, DESIGN.y, far * 2.0 + DESIGN.x, far), night)
	draw_rect(Rect2(-far, 0, far, DESIGN.y), night)
	draw_rect(Rect2(DESIGN.x, 0, far, DESIGN.y), night)
	# In the room, the dark with the light of the lamps cut out of it.
	draw_texture_rect(_night_texture(dark), Rect2(Vector2.ZERO, DESIGN), false)


## How dark the garage gets at midnight, where no lamp reaches (0..1).
const NIGHT := 0.66
## The least light on the floor at night, from what bounces off the lamps.
const FLOOR_GLOW := 0.3
## How often the room's little moving things move on, in seconds.
const LIFE_STEP := 0.15
## Size of one cell of the night's light map, in room units, before it's
## smoothed up to the art's pixels.
const NIGHT_CELL := 12.0


## What lights the garage after dark: [where, radius across, radius down,
## how bright], in room units. The lamps you've put up, a lamp or a glowing
## screen in the corners, the holiday lights, and a little moonlight.
func night_lights() -> Array:
	var lights := []
	match GameState.decor.lamps:
		"bare":
			lights.append([LAMPS[0] + Vector2(0, 120), 190.0, 250.0, 0.75])
			lights.append([LAMPS[0] + Vector2(0, 14), 50.0, 50.0, 0.5])
			lights.append([Vector2(LAMPS[0].x + 60, 620), 300.0, 200.0, 0.45])
		"lanterns":
			for lamp in LAMPS:
				lights.append([lamp + Vector2(0, 90), 250.0, 290.0, 0.85])
				lights.append([lamp, 60.0, 60.0, 0.5])
				lights.append([Vector2(lamp.x, 620), 300.0, 210.0, 0.6])
		"bulbs":
			var x := 228.0
			while x <= 732.0:
				lights.append([Vector2(x, 150), 170.0, 260.0, 0.4])
				lights.append([Vector2(x, 600), 180.0, 220.0, 0.3])
				x += 84.0
		_:
			for lamp in LAMPS:
				lights.append([lamp + Vector2(0, 200), 280.0, 340.0, 1.0])
				lights.append([lamp + Vector2(0, 20), 70.0, 70.0, 0.6])
				lights.append([Vector2(lamp.x, 630), 320.0, 220.0, 0.75])
	match GameState.decor.get("left", ""):
		"camping":
			lights.append([Vector2(213, 660), 130.0, 80.0, 0.8])
	match GameState.decor.get("right", ""):
		"reading":
			lights.append([Vector2(733, 600), 140.0, 150.0, 0.85])
		"arcade":
			lights.append([Vector2(736, 560), 90.0, 90.0, 0.55])
			lights.append([Vector2(814, 560), 90.0, 90.0, 0.55])
	if Scenery.holiday(Scenery.date_now()) == "winter":
		for x in range(60, 960, 120):
			lights.append([Vector2(x, 80), 110.0, 90.0, 0.3])
		lights.append([TREE_AT + Vector2(0, -TREE_HEIGHT * 0.5), 70.0, 60.0, 0.45])
	for window in WINDOWS:
		lights.append([window.get_center() + Vector2(0, 60), 160.0, 140.0, 0.25])
	return lights


## Seconds, for what moves.
static func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


## Little things that move in the room (dimmed at night like the rest):
## the spider in a new garage's cobwebs.
func _draw_life() -> void:
	var t := _now()
	var grime := Decor.grime(GameState.trips_completed()) if _pixel else 0.0
	if grime > 0.15:
		# The spider, letting itself down on its thread and climbing back up.
		var drop := 20.0 + 14.0 * sin(t * 0.6)
		var top := Vector2(42, 72)
		draw_line(top, top + Vector2(0, drop), Color(0.92, 0.9, 0.95, 0.6 * grime), 1.0)
		var body := _snap(Rect2(top + Vector2(-3, drop), Vector2(6, 6)))
		draw_rect(body, Color(0.1, 0.08, 0.14, grime))
		for side: float in [-1.0, 1.0]:
			for leg in 2:
				var at := body.get_center() + Vector2(side * 3, -1 + leg * 3)
				draw_line(at, at + Vector2(side * 4, 2 - leg), Color(0.1, 0.08, 0.14, grime), 1.5)


## What gives off its own light, drawn over the night: the arcade's screens,
## the campsite lantern's flame, and notes rising from the radio.
func _draw_glow(hour: float) -> void:
	if not _pixel:
		return
	var t := _now()
	var dark := Scenery.darkness(hour)
	if GameState.decor.get("right", "") == "arcade":
		var screens := [Rect2(720, 540, 36, 30), Rect2(798, 540, 36, 30)]
		# Left: a little muncher going along a row of dots. Right: blocks falling.
		var step := int(t * 4.0)
		var muncher: Rect2 = screens[0]
		for k in 6:
			var dot := muncher.position + Vector2(3 + k * 6, 15)
			if k > step % 7:
				draw_rect(_snap(Rect2(dot, Vector2(3, 3))), Color("f7cf4a"))
		draw_rect(_snap(Rect2(muncher.position + Vector2((step % 7) * 6, 12), Vector2(6, 6))), Color("fff06a"))
		var blocks: Rect2 = screens[1]
		for k in 3:
			var y := fposmod(t * 18.0 + k * 11.0, blocks.size.y - 6)
			draw_rect(_snap(Rect2(blocks.position + Vector2(6 + k * 9, y), Vector2(6, 6))),
					[Color("f06a5d"), Color("6cc0e6"), Color("4ba65a")][k])
		for screen: Rect2 in screens:
			draw_rect(screen.grow(6), Color(0.45, 0.75, 1.0, 0.06 + 0.1 * dark))
	if GameState.decor.get("left", "") == "camping" and dark > 0.05:
		var flicker := 0.8 + 0.2 * sin(t * 11.0) * sin(t * 7.3)
		draw_circle(Vector2(213, 666), 26.0 * flicker, Color(1, 0.75, 0.35, 0.18 * dark))
		draw_rect(_snap(Rect2(210, 660, 6, 9)), Color(1, 0.9, 0.5).lerp(Color.WHITE, flicker - 0.8))
	if not radio.playing().is_empty():
		for k in 3:
			var life := fposmod(t * 0.45 + k / 3.0, 1.0)
			var at := RADIO.get_center() + Vector2(-6 + k * 8 + sin(t * 2.0 + k) * 6, -14 - life * 70)
			var c := Color(1, 0.95, 0.75, 0.9 * (1.0 - life))
			draw_rect(_snap(Rect2(at, Vector2(6, 6))), c)
			draw_rect(_snap(Rect2(at + Vector2(3, -12), Vector2(3, 12))), c)
			if k % 2 == 0:
				draw_rect(_snap(Rect2(at + Vector2(3, -12), Vector2(6, 3))), c)


## How much lamplight reaches `at` at night (0..1).
func light_at(at: Vector2, lights: Array = []) -> float:
	# A little light bounces about the floor wherever the lamps are, so it's
	# never black down there.
	var lit := clampf((at.y - FLOOR_Y + 60.0) / 240.0, 0.0, 1.0) * FLOOR_GLOW
	for light in lights if lights else night_lights():
		var d: Vector2 = (at - light[0]) / Vector2(light[1], light[2])
		var near := 1.0 - d.length()
		if near > 0.0:
			lit += light[3] * near * near * (3.0 - 2.0 * near)
	return minf(lit, 1.0)


## The night's light map: dark where no light reaches, clear (and a little
## warm) under the lamps. Worked out on a coarse grid, then smoothed up to
## one cell per art pixel. Kept until the dark or the lights change.
func _night_texture(dark: float) -> Texture2D:
	var lights := night_lights()
	var level := snappedf(dark, 0.05)
	var key := "%s|%s" % [level, lights]
	if _night_key == key and _night:
		return _night
	var w := int(DESIGN.x / NIGHT_CELL)
	var h := int(DESIGN.y / NIGHT_CELL)
	var bytes := PackedByteArray()
	bytes.resize(w * h * 4)
	for y in h:
		for x in w:
			var lit := light_at(Vector2((x + 0.5) * NIGHT_CELL, (y + 0.5) * NIGHT_CELL), lights)
			var i := (y * w + x) * 4
			bytes[i] = int(lerpf(5.0, 255.0, lit * 0.9))
			bytes[i + 1] = int(lerpf(5.0, 170.0, lit * 0.9))
			bytes[i + 2] = int(lerpf(23.0, 70.0, lit * 0.9))
			bytes[i + 3] = int(255.0 * maxf(NIGHT * level * (1.0 - lit * 0.92), 0.1 * lit * level))
	var image := Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, bytes)
	image.resize(int(DESIGN.x / ART), int(DESIGN.y / ART), Image.INTERPOLATE_CUBIC)
	_night = ImageTexture.create_from_image(image)
	_night_key = key
	return _night


func _draw_lamps(hour: float) -> void:
	var on := Scenery.darkness(hour) > 0.25
	match GameState.decor.lamps:
		"bare":
			# Bare bulbs on flexes hanging from the beam; the right one has blown.
			for i in LAMPS.size():
				var bulb: Vector2 = LAMPS[i] + Vector2(0, 12)
				# Now and then the blown one flickers back to life for a moment.
				var lit := on and (i == 0 or fmod(_now(), 9.0) < 0.12 or absf(fmod(_now(), 9.0) - 0.3) < 0.05)
				if lit:
					for k in 3:
						draw_circle(bulb, 10.0 + k * 8.0, Color(1, 0.85, 0.5, 0.16 - k * 0.04))
				var state := "on" if lit else ("off" if i == 0 else "dead")
				if not (_pixel and _blit("bulb_" + state, ((bulb - Vector2(13, 52)) / ART).round())):
					draw_line(Vector2(bulb.x, 0), bulb, Color("2a2a2a"), 1.5)
					draw_circle(bulb, 6.0, Color("fff2b0") if lit else Color("bcb8a8"))
		"lanterns":
			for lamp in LAMPS:
				draw_line(Vector2(lamp.x, 0), lamp - Vector2(0, 12), Color("2a2a2a"), 1.5)
				if on:
					draw_circle(lamp, 14.0, Color(1, 0.75, 0.35, 0.3))
				draw_rect(Rect2(lamp - Vector2(7, 9), Vector2(14, 18)), Color("ffd98a") if on else Color("bfb59a"))
				draw_rect(Rect2(lamp - Vector2(7, 9), Vector2(14, 18)), Color("3a3a3a"), false, 2.0)
				draw_colored_polygon(PackedVector2Array([lamp + Vector2(-9, -9), lamp + Vector2(9, -9),
						lamp + Vector2(0, -15)]), Color("3a3a3a"))
				draw_rect(Rect2(lamp + Vector2(-9, 9), Vector2(18, 3)), Color("3a3a3a"))
		"bulbs":
			var colours := [Color("ffe08a"), Color("ffb070"), Color("fff4d0")]
			var x := 228.0
			var k := 0
			while x <= 732.0:
				var y := 50.0 + 5.0 * sin(PI * (x - 228.0) / 84.0) ** 2
				var c: Color = colours[k % 3]
				if on:
					draw_circle(Vector2(x, y + 3), 6.0, Color(c, 0.3))
				draw_circle(Vector2(x, y + 3), 3.0, c if on else c.darkened(0.35))
				x += 21.0
				k += 1
			var wire := PackedVector2Array()
			x = 228.0
			while x <= 732.0:
				wire.append(Vector2(x, 50.0 + 5.0 * sin(PI * (x - 228.0) / 84.0) ** 2))
				x += 7.0
			draw_polyline(wire, Color("2a2a2a"), 1.0)
		_:
			for lamp in LAMPS:
				draw_line(Vector2(lamp.x, 0), lamp - Vector2(0, 8), Color("2a2a2a"), 1.5)
				if on:
					draw_circle(lamp + Vector2(0, 4), 9.0, Color(1, 0.9, 0.6, 0.35))
				if _pixel and _blit("lamp_on" if on else "lamp_off", ((lamp - Vector2(21, 9)) / ART).round()):
					continue
				draw_colored_polygon(PackedVector2Array([lamp + Vector2(-6, -9), lamp + Vector2(6, -9),
						lamp + Vector2(15, 2), lamp + Vector2(-15, 2)]), Color("2f5a46"))
				draw_line(lamp + Vector2(-15, 2), lamp + Vector2(15, 2), Color("1f3a2e"), 1.5)
				draw_circle(lamp + Vector2(0, 4), 3.5, Color("fff2c0") if on else Color("cfc6ae"))


## String lights at Christmas, pumpkins and a cobweb at Halloween, and
## bunting for the Fourth of July.
func _draw_holiday(holiday: String, hour: float) -> void:
	var dark := Scenery.darkness(hour)
	match holiday:
		"winter":
			var colours := [Color("ff4a4a"), UiTheme.GOLD, Color("4ad36a"), Color("5aa8ff")]
			var k := 0
			for at in _garland(TOP + 2.0, 20.0):
				var c: Color = colours[k % colours.size()]
				var twinkle := 0.7 + 0.3 * sin(_now() * 2.3 + k * 1.7)
				draw_circle(at, 5.0 + 3.0 * dark, Color(c, (0.2 + 0.3 * dark) * twinkle))
				draw_circle(at + Vector2(0, 1), 2.6, c.lightened(0.2 * dark).darkened(0.3 * (1.0 - twinkle)))
				k += 1
			for window in WINDOWS:
				draw_rect(Rect2(window.position.x - 7, window.end.y + 1, window.size.x + 14, 3), Color("f4f8fb"))
			_draw_tree_lights(dark)
		"halloween":
			for window in WINDOWS:
				for x in [window.position.x + 22, window.end.x - 26]:
					_draw_pumpkin(Vector2(x, window.end.y + 1), dark)
			var corner := Vector2(0, TOP + 4)
			for k in 5:
				var angle := PI * 0.5 * k / 4.0
				draw_line(corner, corner + Vector2(cos(angle), sin(angle)) * 46, Color(1, 1, 1, 0.35), 1.0)
			for radius in [14.0, 26.0, 38.0]:
				draw_arc(corner, radius, 0.0, PI * 0.5, 8, Color(1, 1, 1, 0.3), 1.0)
		"fourth":
			var colours := [Color("d8343b"), Color("f4f4f4"), Color("2c4a9a")]
			var k := 0
			for at in _garland(TOP + 2.0, 22.0):
				draw_colored_polygon(PackedVector2Array([at + Vector2(-9, -2), at + Vector2(9, -2), at + Vector2(0, 14)]),
						colours[k % colours.size()])
				k += 1
		"valentine":
			var k := 0
			for at in _garland(TOP + 2.0, 24.0):
				var c: Color = [Color("e0364e"), Color("f08aa8"), Color("f4f0f0")][k % 3]
				_draw_heart(at + Vector2(0, 4), 5.0 + (k % 2), c.lerp(Color(0.2, 0.15, 0.3), dark * 0.4))
				k += 1
		"stpatricks":
			var k := 0
			for at in _garland(TOP + 2.0, 24.0):
				var c: Color = [Color("2e9a4a"), Color("7ad06a"), Color("e5b030")][k % 3]
				if k % 3 == 2:
					draw_circle(at + Vector2(0, 5), 3.5, c)  # a gold coin
					draw_circle(at + Vector2(0, 5), 2.2, c.lightened(0.3))
				else:
					for leaf in 3:
						var a := -PI / 2.0 + leaf * TAU / 3.0
						draw_circle(at + Vector2(0, 6) + Vector2(cos(a), sin(a)) * 3.0, 2.8, c.lerp(Color(0.1, 0.2, 0.15), dark * 0.4))
					draw_line(at + Vector2(0, 7), at + Vector2(1.5, 12), c.darkened(0.3), 1.2)
				k += 1
		"thanksgiving":
			var colours := [Color("c8602a"), Color("8a4a24"), Color("e5a830"), Color("a8342a")]
			var k := 0
			for at in _garland(TOP + 2.0, 20.0):
				draw_colored_polygon(PackedVector2Array([at + Vector2(-8, -2), at + Vector2(8, -2), at + Vector2(0, 13)]),
						(colours[k % colours.size()] as Color).lerp(Color(0.18, 0.2, 0.32), dark * 0.5))
				k += 1
		"birthday":
			var colours := [Color("e8455a"), Color("f2c230"), Color("4aa8e0"), Color("6ac060"), Color("b06ad8")]
			var k := 0
			for at in _garland(TOP + 2.0, 20.0):
				draw_colored_polygon(PackedVector2Array([at + Vector2(-8, -2), at + Vector2(8, -2), at + Vector2(0, 13)]),
						colours[k % colours.size()])
				k += 1
			# Balloons tied up in both corners, bobbing a little.
			for corner in [Vector2(14, TOP + 70), Vector2(DESIGN.x - 14, TOP + 70)]:
				for b in 3:
					var c: Color = colours[(b + int(corner.x)) % colours.size()]
					var at: Vector2 = corner + Vector2((b - 1) * 8.0, -26.0 - (b % 2) * 8.0 + sin(_now() * 1.4 + b) * 1.5)
					draw_line(at + Vector2(0, 7), corner + Vector2(0, 14), Color(0.9, 0.9, 0.95, 0.7), 1.0)
					draw_circle(at, 6.5, c.darkened(0.25))
					draw_circle(at, 5.8, c)
					draw_circle(at + Vector2(-2, -2.5), 1.6, c.lightened(0.45))


## A heart with its point at the bottom, `size` across from its middle.
func _draw_heart(centre: Vector2, size: float, colour: Color) -> void:
	draw_circle(centre + Vector2(-size * 0.45, -size * 0.2), size * 0.52, colour)
	draw_circle(centre + Vector2(size * 0.45, -size * 0.2), size * 0.52, colour)
	draw_colored_polygon(PackedVector2Array([centre + Vector2(-size * 0.95, 0), centre + Vector2(size * 0.95, 0),
			centre + Vector2(0, size * 1.0)]), colour)


## Where the little Christmas tree stands on the floor by the bench (the
## middle of its foot), and how tall it is.
const TREE_AT := Vector2(222, 478)
const TREE_HEIGHT := 66.0


## The tree's tiers, bottom first: [half width at the bottom, top, bottom]
## as fractions of its height above the pot.
const TREE_TIERS := [[0.42, 0.45, 0.92], [0.34, 0.22, 0.62], [0.24, 0.0, 0.36]]


## The lights on the tree, as fractions of its size, [across, up].
static func tree_lights() -> Array:
	var lights := []
	var rows := [[0.82, 5], [0.6, 4], [0.38, 3], [0.18, 2]]
	for row in rows:
		var down: float = row[0]
		var n: int = row[1]
		var half := 0.42 * down
		for i in n:
			lights.append(Vector2(-half + 2.0 * half * (i + 0.5) / n, down))
	return lights


## A little Christmas tree, with presents round it, from December 15 to New
## Year's Day. It's drawn under the night, so it dims with the room; its
## lights are drawn over the night in _draw_holiday().
func _draw_tree(holiday: String) -> void:
	if holiday != "winter":
		return
	var foot := TREE_AT
	var h := TREE_HEIGHT
	draw_rect(Rect2(foot + Vector2(-26, -2), Vector2(52, 5)), Color(0, 0, 0, 0.18))
	var pot := Rect2(foot + Vector2(-8, -10), Vector2(16, 10))
	draw_rect(Rect2(foot + Vector2(-2, -14), Vector2(4, 5)), Color("5a3a22"))
	draw_rect(pot, Color("b0402e"))
	draw_rect(Rect2(pot.position, Vector2(pot.size.x, 2)), Color("d65a42"))
	var top := foot + Vector2(0, -12 - h)
	var greens := [Color("1f5a32"), Color("26683a"), Color("2f7a44")]
	for i in TREE_TIERS.size():
		var tier: Array = TREE_TIERS[i]
		var half: float = tier[0] * h
		var y0: float = top.y + tier[1] * h
		var y1: float = top.y + tier[2] * h
		draw_colored_polygon(PackedVector2Array([Vector2(foot.x, y0), Vector2(foot.x + half, y1),
				Vector2(foot.x - half, y1)]), greens[i])
		draw_line(Vector2(foot.x - half, y1), Vector2(foot.x + half, y1), Color("173f24"), 1.5)
	# A string of tinsel round each tier.
	for k in 3:
		var y := top.y + (0.3 + 0.22 * k) * h
		var half := 0.42 * (0.3 + 0.22 * k + 0.08) * h
		draw_line(Vector2(foot.x - half, y + 3), Vector2(foot.x + half * 0.9, y - 2), Color(UiTheme.GOLD, 0.6), 1.0)
	# Presents.
	var boxes := [[Vector2(-30, -12), Vector2(16, 12), Color("c83c3c"), UiTheme.GOLD],
			[Vector2(14, -10), Vector2(14, 10), Color("3a6ab0"), Color("f4f4f4")],
			[Vector2(-16, -7), Vector2(10, 7), Color("e0b040"), Color("c83c3c")]]
	for box in boxes:
		var r := Rect2(foot + box[0], box[1])
		draw_rect(r, box[2])
		draw_rect(Rect2(r.position.x + r.size.x / 2.0 - 1, r.position.y, 2, r.size.y), box[3])
		draw_rect(Rect2(r.position.x, r.position.y + r.size.y / 2.0 - 1, r.size.x, 2), box[3])
		draw_rect(Rect2(r.position, Vector2(r.size.x, 1)), Color(1, 1, 1, 0.25))


## The tree's lights and star, over the night so they glow.
func _draw_tree_lights(dark: float) -> void:
	var foot := TREE_AT
	var h := TREE_HEIGHT
	var top := foot + Vector2(0, -12 - h)
	var colours := [Color("ff4a4a"), UiTheme.GOLD, Color("4ad36a"), Color("5aa8ff")]
	var k := 0
	for at in tree_lights():
		var p := Vector2(foot.x + at.x * h, top.y + at.y * h)
		var c: Color = colours[k % colours.size()]
		var twinkle := 0.6 + 0.4 * sin(_now() * 1.9 + k * 2.1)
		draw_circle(p, 3.0 + 3.0 * dark, Color(c, (0.15 + 0.35 * dark) * twinkle))
		draw_circle(p, 1.6, c.lightened(0.25 * twinkle))
		k += 1
	var star := top + Vector2(0, -1)
	draw_circle(star, 6.0 + 4.0 * dark, Color(UiTheme.GOLD, 0.2 + 0.3 * dark))
	var points := PackedVector2Array()
	for i in 10:
		var radius := 5.5 if i % 2 == 0 else 2.4
		var angle := -PI / 2.0 + i * PI / 5.0
		points.append(star + Vector2(cos(angle), sin(angle)) * radius)
	draw_colored_polygon(points, Color("ffe27a"))


## Points along a string hung from the beam in loops, `step` apart.
func _garland(y: float, step: float) -> Array:
	var points := []
	var x := step / 2.0
	while x < DESIGN.x:
		points.append(Vector2(x, y + 7.0 * sin(PI * fposmod(x, 120.0) / 120.0)))
		x += step
	return points


func _draw_pumpkin(base: Vector2, dark: float) -> void:
	var c := base + Vector2(0, -7)
	for dx in [-5.0, 5.0, 0.0]:
		draw_circle(c + Vector2(dx, 0), 6.5, Color("e07b1a").darkened(0.15 if dx != 0.0 else 0.0))
	draw_rect(Rect2(c + Vector2(-1, -9), Vector2(2.5, 4)), Color("4a6a2a"))
	var face := Color("ffd84a") if dark > 0.3 else Color("6a3a10")
	if dark > 0.3:
		draw_circle(c, 12.0, Color(1, 0.7, 0.2, 0.25))
	for eye in [-3.5, 3.5]:
		draw_colored_polygon(PackedVector2Array([c + Vector2(eye - 2, -1), c + Vector2(eye + 2, -1),
				c + Vector2(eye, -4)]), face)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-4, 2), c + Vector2(4, 2), c + Vector2(0, 4.5)]), face)
