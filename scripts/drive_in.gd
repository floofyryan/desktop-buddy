class_name DriveIn
## Drive-in movies. After dark you'll sometimes pass a drive-in by the road,
## its marquee lit up. Click it to buy a ticket and a film plays on a little
## screen in the sky: a title card, a short animated scene, THE END. Your
## buddy munches popcorn and gives a review after, and the ticket stub goes
## in the Ticket stubs page of the Collection.

## A drive-in every this many scenery slots, about.
const ONE_IN := 220
## How big the drive-in is, in art px.
const STAND := Vector2(22, 16)
## What a ticket costs, in Road Cash.
const TICKET_CASH := 3
## How long a film runs, in seconds: the title, the picture, THE END.
const TITLE_TIME := 3.0
const SCENE_TIME := 16.0
const END_TIME := 2.5
const RUN := TITLE_TIME + SCENE_TIME + END_TIME
## The screen in the sky, in art px.
const SCREEN := Rect2(36, 1.5, 40, 22.5)
## Feet for each film you haven't seen before, as keys' worth.
const NEW_FILM_KEYS := 150

## Every film: its title, what kind it is (its scene), whether it's in
## black and white, and the buddy's review: stars out of 5 and a line.
const FILMS := [
	{id = "gorgonzilla", title = "Gorgonzilla Eats Ohio", scene = "lizard", mono = true, stars = 4,
		review = "The cheese monster was scary. And a bit smelly, somehow."},
	{id = "moobeam", title = "Moo-Beam from Mars", scene = "ufo", mono = false, stars = 5,
		review = "The cow was the real star. Robbed at the Oscars."},
	{id = "highnoon", title = "High Noon at Low Rock", scene = "western", mono = true, stars = 3,
		review = "A lot of squinting. A LOT of squinting."},
	{id = "plaid", title = "Rocket to Planet Plaid", scene = "rocket", mono = false, stars = 4,
		review = "Planet Plaid looked cozy. I'd visit."},
	{id = "erie", title = "Jaws of Lake Erie", scene = "shark", mono = false, stars = 3,
		review = "Pretty sure there aren't sharks in Lake Erie. Pretty sure."},
	{id = "firstexit", title = "Love at First Exit", scene = "romance", mono = false, stars = 4,
		review = "I'm not crying, there's popcorn in my eye."},
	{id = "toaster", title = "I Was a Teenage Toaster", scene = "robot", mono = true, stars = 2,
		review = "Toast-y. Not my favourite. Still ate all the popcorn."},
	{id = "hauntedhill", title = "Motel on Haunted Hill", scene = "haunted", mono = true, stars = 5,
		review = "I'm never staying in a motel again. (I'll stay in a motel again.)"},
	{id = "drivethru", title = "Dinosaur Drive-Thru", scene = "dino", mono = false, stars = 4,
		review = "Would order the Brontoburger. Would not order the volcano."},
	{id = "blob", title = "The Blob from Boise", scene = "blob", mono = false, stars = 3,
		review = "It just kept growing! Like my popcorn bill."},
	{id = "beachfoot", title = "Beach Party Bigfoot", scene = "surf", mono = false, stars = 5,
		review = "Bigfoot can really hang ten. Who knew?"},
	{id = "turnpike", title = "Ten-Lane Turnpike Chase", scene = "chase", mono = false, stars = 4,
		review = "Never use your blinker. Wait, no. Always use your blinker."},
]


static func find(id: String) -> Dictionary:
	for film in FILMS:
		if film.id == id:
			return film
	return {}


static func _roll(slot: int, region: String) -> int:
	return absi(hash("drive-in %d %s" % [slot, region]))


static func has_drive_in(slot: int, region: String) -> bool:
	return RoadUnlocks.open("drive_ins") and _roll(slot, region) % Pace.one_in(ONE_IN) == 0


## What's showing at a slot's drive-in: a film you haven't seen (`seen` is
## GameState.stubs) if there's one left, otherwise any of them.
static func showing(slot: int, region: String, seen: Dictionary) -> Dictionary:
	var left := FILMS.filter(func(film): return not seen.has(film.id))
	if left.is_empty():
		left = FILMS
	return left[(_roll(slot, region) / Pace.one_in(ONE_IN)) % left.size()]


## The drive-ins in view: {n (the slot), at (art px, top-left), size}.
static func in_view(region: String, left: float, width: float, floor_y: float, slot_size: float) -> Array:
	var out := []
	for slot in range(floori((left - 26.0) / slot_size), floori((left + width) / slot_size) + 1):
		if not has_drive_in(slot, region):
			continue
		var x := slot * slot_size + 1.0 - left
		out.append({n = slot, at = Vector2(snappedf(x, 0.5), floor_y - 2.5 - STAND.y), size = STAND})
	return out


static func box(drive_in: Dictionary) -> Rect2:
	return Rect2(drive_in.at, drive_in.size).grow(1.0)


## Where a film is: "title", "scene" or "end", by how long it's been on.
static func part(time: float) -> String:
	if time < TITLE_TIME:
		return "title"
	if time < TITLE_TIME + SCENE_TIME:
		return "scene"
	return "end"


static func stars_text(film: Dictionary) -> String:
	return "★".repeat(film.stars) + "☆".repeat(5 - film.stars)


## The drive-in by the road at night: a big screen on posts (with a bit of
## the picture flickering on it), a marquee in neon, and the back of a car.
static func draw_stand(canvas: CanvasItem, at: Vector2, alpha: float, time := 0.0) -> void:
	var c := func(hex: String, a := 1.0) -> Color:
		return Color(Color(hex), alpha * a)
	# The screen on its posts.
	canvas.draw_rect(Rect2(at + Vector2(3.0, 6.0), Vector2(0.75, 10.0)), c.call("3a3440"))
	canvas.draw_rect(Rect2(at + Vector2(17.5, 6.0), Vector2(0.75, 10.0)), c.call("3a3440"))
	canvas.draw_rect(Rect2(at + Vector2(1.5, 0.0), Vector2(18.5, 10.0)), c.call("4a4450"))
	var flicker := 0.85 + 0.15 * sin(time * 23.0) * sin(time * 7.0)
	canvas.draw_rect(Rect2(at + Vector2(2.0, 0.5), Vector2(17.5, 9.0)), c.call("d8e4f0", flicker))
	# A shape moving on the screen.
	var x := 4.0 + fmod(time * 3.0, 12.0)
	canvas.draw_rect(Rect2(at + Vector2(x, 4.5), Vector2(3.0, 4.0)), c.call("5a6a8a", 0.8))
	# The light from the projector, faint.
	canvas.draw_colored_polygon(PackedVector2Array([at + Vector2(21.5, 12.5), at + Vector2(19.5, 0.5),
			at + Vector2(19.5, 9.5)]), c.call("fff3c0", 0.15))
	# The marquee: a sign on a pole with neon round the edge.
	canvas.draw_rect(Rect2(at + Vector2(20.5, 10.0), Vector2(0.75, 6.0)), c.call("3a3440"))
	canvas.draw_rect(Rect2(at + Vector2(15.5, 9.0), Vector2(6.5, 3.5)), c.call("2a1a3a"))
	var on := int(time * 4.0) % 2 == 0
	canvas.draw_rect(Rect2(at + Vector2(15.5, 9.0), Vector2(6.5, 0.5)), c.call("ff4a8a" if on else "c83a6a"))
	canvas.draw_rect(Rect2(at + Vector2(15.5, 12.0), Vector2(6.5, 0.5)), c.call("ff4a8a" if not on else "c83a6a"))
	canvas.draw_rect(Rect2(at + Vector2(16.5, 10.25), Vector2(4.5, 0.5)), c.call("6ae0f0"))
	canvas.draw_rect(Rect2(at + Vector2(16.5, 11.0), Vector2(3.0, 0.5)), c.call("6ae0f0"))
	# The back of a parked car, its tail lights on.
	canvas.draw_rect(Rect2(at + Vector2(6.0, 13.0), Vector2(7.0, 3.0)), c.call("3a5a8a"))
	canvas.draw_rect(Rect2(at + Vector2(7.0, 11.5), Vector2(5.0, 1.5)), c.call("2a3a5a"))
	canvas.draw_rect(Rect2(at + Vector2(6.0, 13.5), Vector2(1.0, 0.75)), c.call("ff3a3a"))
	canvas.draw_rect(Rect2(at + Vector2(12.0, 13.5), Vector2(1.0, 0.75)), c.call("ff3a3a"))


## The screen in the sky: its frame, and the picture for `time` into the
## film (a title card and THE END are left dark for the words on top).
static func draw_screen(canvas: CanvasItem, film: Dictionary, time: float, fade := 1.0) -> void:
	var r := SCREEN
	canvas.draw_rect(r.grow(1.0), Color(0.08, 0.06, 0.1, 0.95 * fade))
	canvas.draw_rect(r.grow(0.5), Color(0.75, 0.72, 0.7, fade))
	canvas.draw_rect(r, Color(0.06, 0.06, 0.08, fade))
	if part(time) != "scene":
		# The projector's flicker, and a scratch or two.
		if int(time * 12.0) % 5 == 0:
			canvas.draw_rect(Rect2(r.position + Vector2(fmod(time * 97.0, r.size.x), 0), Vector2(0.25, r.size.y)),
					Color(1, 1, 1, 0.25 * fade))
		return
	var t := time - TITLE_TIME
	var screen := _Screen.new(canvas, r, film.mono, fade)
	match film.scene:
		"lizard": _lizard(screen, t)
		"ufo": _ufo(screen, t)
		"western": _western(screen, t)
		"rocket": _rocket(screen, t)
		"shark": _shark(screen, t)
		"romance": _romance(screen, t)
		"robot": _robot(screen, t)
		"haunted": _haunted(screen, t)
		"dino": _dino(screen, t)
		"blob": _blob(screen, t)
		"surf": _surf(screen, t)
		"chase": _chase(screen, t)
	# Old film: a flicker over everything.
	var flicker := 0.06 + 0.05 * sin(time * 31.0)
	canvas.draw_rect(r, Color(1, 1, 1, flicker * fade * (1.5 if film.mono else 0.6)))


## Draws on the screen in its own art px (0, 0 at its top-left), clipped to
## it, in grey if the film's black and white.
class _Screen:
	var canvas: CanvasItem
	var r: Rect2
	var mono: bool
	var fade: float

	func _init(on: CanvasItem, rect: Rect2, black_and_white: bool, alpha: float) -> void:
		canvas = on
		r = rect
		mono = black_and_white
		fade = alpha

	func colour(hex: String, a := 1.0) -> Color:
		var c := Color(hex)
		if mono:
			var v := c.get_luminance()
			c = Color(v, v, v * 1.04)
		return Color(c, a * fade)

	func rect(x: float, y: float, w: float, h: float, hex: String, a := 1.0) -> void:
		var box := Rect2(r.position + Vector2(x, y), Vector2(w, h)).intersection(r)
		if box.has_area():
			canvas.draw_rect(box, colour(hex, a))

	func dot(x: float, y: float, radius: float, hex: String, a := 1.0) -> void:
		if x > -radius and x < r.size.x + radius and y > -radius and y < r.size.y + radius:
			canvas.draw_circle(r.position + Vector2(x, y), radius, colour(hex, a))

	func sky(top: String, bottom: String) -> void:
		for i in 6:
			rect(0, i * r.size.y / 6.0, r.size.x, r.size.y / 6.0 + 0.1, Color(top).lerp(Color(bottom), i / 5.0).to_html(false))


static func _lizard(s: _Screen, t: float) -> void:
	s.sky("1a2a4a", "4a5a7a")
	# The city: blocks with lit windows.
	for i in 7:
		var h := 5.0 + (i * 37 % 5) * 1.5
		s.rect(i * 6.0, 22.5 - h, 5.0, h, "3a3a4a")
		for k in int(h / 2.0):
			if (i + k) % 2 == 0:
				s.rect(i * 6.0 + 1.5, 22.5 - h + 1.0 + k * 2.0, 1.0, 0.75, "f0d870")
	# The monster stomping across, bobbing with each step.
	var x := fmod(t * 3.0, 52.0) - 12.0
	var bob := absf(sin(t * 4.0)) * 0.8
	s.rect(x, 9.0 - bob, 8.0, 9.0, "3a7a3a")
	s.rect(x + 6.0, 6.0 - bob, 5.0, 4.0, "3a7a3a")
	s.rect(x + 9.5, 7.0 - bob, 1.0, 0.75, "f0e040")
	s.rect(x + 1.0, 18.0 - bob, 2.0, 4.5, "2a5a2a")
	s.rect(x + 5.0, 18.0 + bob - 0.8, 2.0, 4.5, "2a5a2a")
	for k in 4:
		s.rect(x - 1.0 + k * 2.0, 8.0 - bob - (k % 2), 1.0, 1.0, "f0d870")  # spines of cheese
	# A little plane buzzing it.
	s.rect(fmod(t * 9.0, 50.0) - 5.0, 3.0 + sin(t * 3.0), 2.5, 0.75, "e8e8f0")


static func _ufo(s: _Screen, t: float) -> void:
	s.sky("0a0a2a", "2a1a4a")
	for i in 9:
		s.rect((i * 53) % 40, (i * 29) % 12, 0.5, 0.5, "ffffff", 0.8)
	s.rect(0, 18.5, 40, 4.0, "2a5a2a")
	var cycle := fmod(t, 8.0)
	var ufo := Vector2(18.0 + sin(t * 0.8) * 4.0, 4.0)
	# The beam, and the cow going up it (and gently back down).
	var lift := clampf(sin(cycle / 8.0 * PI) * 1.3, 0.0, 1.0) * 10.0
	if cycle > 0.5 and cycle < 7.5:
		for k in 6:
			s.rect(ufo.x - 1.0 - k * 0.6, ufo.y + 2.5 + k * 2.6, 6.0 + k * 1.2, 2.6, "a8f0a0", 0.25)
	var cow := Vector2(ufo.x - 1.0, 15.0 - lift)
	s.rect(cow.x, cow.y, 6.0, 3.0, "f2f2ee")
	s.rect(cow.x + 1.0, cow.y + 0.5, 1.5, 1.5, "2a2a2a")
	s.rect(cow.x + 4.0, cow.y + 1.0, 1.0, 1.0, "2a2a2a")
	s.rect(cow.x + 5.5, cow.y - 1.0, 2.0, 2.0, "f2f2ee")
	s.rect(cow.x + 0.5, cow.y + 3.0, 0.75, 1.5, "f2f2ee")
	s.rect(cow.x + 4.5, cow.y + 3.0, 0.75, 1.5, "f2f2ee")
	s.rect(ufo.x - 3.0, ufo.y, 10.0, 2.5, "a8b0c0")
	s.rect(ufo.x, ufo.y - 1.5, 4.0, 1.5, "6ae0f0")
	for k in 4:
		s.rect(ufo.x - 2.0 + k * 2.5, ufo.y + 1.0, 1.0, 0.75, "ff4a8a" if (int(t * 6.0) + k) % 2 == 0 else "f0e040")


static func _western(s: _Screen, t: float) -> void:
	s.sky("e8a050", "f0d0a0")
	s.dot(30, 6, 3.0, "fff0c0")
	s.rect(0, 17.0, 40, 5.5, "c89060")
	s.rect(2, 12.0, 6.0, 5.0, "a86a40")  # a mesa
	# Two cowboys, facing off.
	for side in [0, 1]:
		var x := 9.0 if side == 0 else 28.0
		s.rect(x, 11.0, 2.0, 6.0, "2a1a10")
		s.rect(x - 1.0, 10.0, 4.0, 0.75, "2a1a10")
		s.rect(x + 0.5, 8.5, 1.0, 1.5, "2a1a10")
	# A tumbleweed rolling between them, then the draw: a flash.
	var cycle := fmod(t, 8.0)
	s.dot(-3.0 + cycle * 6.0, 16.0 - absf(sin(cycle * 5.0)) * 1.5, 1.2, "8a6a3a")
	if cycle > 6.8 and cycle < 7.2:
		s.rect(0, 0, 40, 22.5, "ffffff", 0.7)


static func _rocket(s: _Screen, t: float) -> void:
	s.sky("05051a", "10103a")
	for i in 14:
		s.rect(fposmod((i * 71) % 40 - t * (2.0 + i % 3), 40.0), (i * 37) % 22, 0.5, 0.5, "ffffff", 0.7)
	# Planet Plaid.
	s.dot(31, 15, 6.0, "c83a3a")
	for k in 3:
		s.rect(25, 11.0 + k * 3.0, 12, 0.75, "2a2a6a")
		s.rect(27.0 + k * 3.0, 9, 0.75, 12, "2a2a6a", 0.8)
	# The rocket, wobbling over, with its flame.
	var y := 7.0 + sin(t * 1.3) * 2.0
	var x := 6.0 + sin(t * 0.5) * 3.0
	s.rect(x, y, 8.0, 3.0, "e8e8f0")
	s.rect(x + 8.0, y + 0.5, 2.0, 2.0, "c83a3a")
	s.rect(x + 2.0, y - 1.5, 2.0, 1.5, "c83a3a")
	s.rect(x + 2.0, y + 3.0, 2.0, 1.5, "c83a3a")
	s.rect(x + 5.0, y + 1.0, 1.0, 1.0, "6ae0f0")
	s.rect(x - 2.0 - absf(sin(t * 20.0)), y + 0.5, 2.0 + absf(sin(t * 20.0)), 2.0, "f0a030")


static func _shark(s: _Screen, t: float) -> void:
	s.sky("6ab0e8", "b8e0f8")
	s.rect(0, 11.0, 40, 11.5, "2a6aa8")
	for k in 8:
		s.rect(fmod(k * 6.0 + t * 2.0, 42.0) - 2.0, 11.0 + sin(t * 2.0 + k) * 0.4, 3.0, 0.75, "e8f4ff", 0.8)
	# The swimmer, splashing, and the fin circling.
	s.dot(20, 13.5, 1.2, "f0c8a0")
	s.rect(17.5 + sin(t * 8.0), 13.0, 1.0, 0.75, "f0c8a0")
	var a := t * 0.9
	var fin := Vector2(20.0 + cos(a) * 13.0, 15.0 + sin(a) * 3.0)
	s.rect(fin.x, fin.y - 3.0, 1.0, 3.0, "4a5a6a")
	s.rect(fin.x + 1.0, fin.y - 2.0, 1.0, 2.0, "4a5a6a")
	s.rect(fin.x + 2.0, fin.y - 1.0, 1.0, 1.0, "4a5a6a")


static func _romance(s: _Screen, t: float) -> void:
	s.sky("1a1a4a", "6a3a7a")
	s.dot(31, 5, 3.0, "fff3d0")
	s.rect(0, 18.5, 40, 4.0, "2a2a3a")
	s.rect(0, 20.0, 40, 0.5, "f0d040", 0.6)  # the road
	# A highway sign: EXIT.
	s.rect(4, 8, 7, 4, "2a7a3a")
	s.rect(7, 12, 0.75, 6.5, "8a8a8a")
	# Two people walking towards each other, then hearts.
	var cycle := fmod(t, 8.0)
	var gap := maxf(0.0, 10.0 - cycle * 2.2)
	for side in [-1, 1]:
		var x: float = 20.0 + side * (gap + 1.5) - 1.0
		s.rect(x, 13.0, 2.0, 4.0, "e85a8a" if side < 0 else "4a6ab8")
		s.dot(x + 1.0, 12.0, 1.0, "f0c8a0")
		s.rect(x + 0.25, 17.0, 0.6, 1.5, "2a2a2a")
		s.rect(x + 1.15, 17.0, 0.6, 1.5, "2a2a2a")
	if gap == 0.0:
		for k in 3:
			var up := fmod(cycle * 3.0 + k * 1.3, 6.0)
			s.dot(20.0 + sin(up + k) * 3.0, 11.0 - up * 1.5, 0.8, "ff4a8a", 1.0 - up / 6.0)


static func _robot(s: _Screen, t: float) -> void:
	s.sky("d0c8b8", "a8a090")
	s.rect(0, 18.5, 40, 4.0, "6a6058")
	# The toaster, walking along on little legs.
	var x := fmod(t * 2.5, 48.0) - 8.0
	var step := int(t * 4.0) % 2
	s.rect(x, 10.0, 8.0, 6.5, "b8c0c8")
	s.rect(x, 10.0, 8.0, 0.75, "8a9098")
	s.rect(x + 1.5, 10.0, 1.5, 0.75, "2a2a2a")
	s.rect(x + 5.0, 10.0, 1.5, 0.75, "2a2a2a")
	s.rect(x + 2.0, 12.5, 1.0, 1.0, "2a2a2a")
	s.rect(x + 5.0, 12.5, 1.0, 1.0, "2a2a2a")
	s.rect(x + 1.5 + step, 16.5, 1.0, 2.0, "4a4a4a")
	s.rect(x + 5.5 - step, 16.5, 1.0, 2.0, "4a4a4a")
	# Toast popping up now and then.
	var pop := fmod(t, 3.0)
	if pop < 1.2:
		var up := sin(pop / 1.2 * PI) * 6.0
		s.rect(x + 1.5, 9.0 - up, 2.0, 2.5, "c8904a")
		s.rect(x + 4.5, 9.5 - up, 2.0, 2.5, "c8904a")


static func _haunted(s: _Screen, t: float) -> void:
	s.sky("0a0a1a", "2a2a3a")
	var bolt := fmod(t, 5.0) < 0.15
	if bolt:
		s.rect(0, 0, 40, 22.5, "ffffff", 0.6)
	s.rect(0, 19.0, 40, 3.5, "1a1a1a")
	# The motel up on the hill: a long low block, a sign, flickering windows.
	s.rect(8, 11, 24, 8, "3a3a3a")
	s.rect(7, 10, 26, 1, "2a2a2a")
	for k in 5:
		var lit := (int(t * 3.0) + k * 7) % 5 != 0
		s.rect(10.0 + k * 4.5, 13.5, 2.0, 2.5, "f0e070" if lit else "1a1a1a")
	s.rect(28, 5, 6, 4, "4a4a4a")
	s.rect(29, 6, 4, 0.75, "e8e8e8", 0.5 + 0.5 * sin(t * 13.0))
	s.rect(30.5, 9, 0.75, 2, "4a4a4a")
	# The ghost, drifting about.
	var g := Vector2(14.0 + sin(t * 0.7) * 9.0, 5.0 + sin(t * 1.9) * 1.5)
	var a := 0.4 + 0.4 * absf(sin(t * 0.9))
	s.dot(g.x + 1.5, g.y + 1.5, 1.8, "f0f0f8", a)
	s.rect(g.x - 0.3, g.y + 1.5, 3.6, 2.5, "f0f0f8", a)
	s.rect(g.x + 0.6, g.y + 1.0, 0.6, 0.6, "1a1a1a", a)
	s.rect(g.x + 1.8, g.y + 1.0, 0.6, 0.6, "1a1a1a", a)


static func _dino(s: _Screen, t: float) -> void:
	s.sky("e86a3a", "f0b070")
	# The volcano, puffing.
	for k in 5:
		s.rect(24.0 - k * 2.0, 8.0 + k * 2.5, 4.0 + k * 4.0, 2.6, "5a3a2a")
	var puff := fmod(t, 4.0)
	s.dot(26.0 + puff, 6.0 - puff * 1.2, 1.5 + puff * 0.5, "8a7a7a", 1.0 - puff / 4.0)
	s.rect(25, 8, 2, 1, "f0a030")
	s.rect(0, 20.5, 40, 2.0, "4a6a2a")
	# The drive-thru: a booth with a sign, and the dinosaur leaning in.
	s.rect(2, 13, 7, 7.5, "e8d8b0")
	s.rect(2, 12, 7, 1, "c8382a")
	s.rect(3.5, 15, 3, 2.5, "6ab0e8")
	var lean := sin(t * 1.5) * 1.5
	s.rect(12.0, 14.0, 9.0, 6.5, "4a9a5a")
	s.rect(17.0, 18.0, 1.5, 2.5, "3a7a4a")
	s.rect(13.0, 18.0, 1.5, 2.5, "3a7a4a")
	for k in 6:
		s.rect(11.0 - k * 0.6 + lean * k / 6.0, 13.5 - k * 1.5, 1.5, 1.6, "4a9a5a")
	s.rect(6.0 + lean, 4.0, 4.0, 2.5, "4a9a5a")
	s.rect(7.0 + lean, 4.5, 0.75, 0.75, "1a1a1a")
	s.rect(21.0, 15.5, 4.0, 1.5, "4a9a5a")  # tail


static func _blob(s: _Screen, t: float) -> void:
	s.sky("1a2a3a", "3a4a5a")
	s.rect(0, 19.0, 40, 3.5, "2a3a2a")
	# Little houses, and the blob growing over them, then starting again.
	for k in 4:
		var x := 4.0 + k * 9.0
		s.rect(x, 15.0, 5.0, 4.0, "c8b8a0")
		s.rect(x - 0.5, 14.0, 6.0, 1.0, "8a3a2a")
		s.rect(x + 2.0, 16.5, 1.0, 2.5, "4a3a2a")
	var grow := fmod(t, 8.0) / 8.0
	var size := 3.0 + grow * 14.0
	var x0 := 6.0 + grow * 10.0
	s.dot(x0, 19.0, size, "6ad86a", 0.85)
	s.dot(x0 + size * 0.5, 19.0 - size * 0.3, size * 0.6, "8ae88a", 0.7)
	s.rect(x0 - 1.0, 19.0 - size * 0.6, 0.75, 0.75, "1a1a1a")
	s.rect(x0 + 1.0, 19.0 - size * 0.6, 0.75, 0.75, "1a1a1a")


static func _surf(s: _Screen, t: float) -> void:
	s.sky("6ac0f0", "c0e8f8")
	s.dot(6, 5, 2.5, "fff0a0")
	# A big rolling wave, and Bigfoot riding it.
	s.rect(0, 13.0, 40, 9.5, "2a8ac8")
	var crest := fmod(t * 4.0, 40.0)
	for k in 10:
		var x := fmod(crest + k * 4.0, 40.0)
		s.rect(x, 12.0 + sin(t * 3.0 + k) * 0.8, 3.0, 1.0, "e8f8ff")
	var bob := sin(t * 2.5) * 1.5
	var x := 16.0 + sin(t * 0.6) * 8.0
	s.rect(x - 2.0, 12.5 + bob, 9.0, 1.0, "f0c838")
	s.rect(x + 1.0, 6.5 + bob, 3.5, 6.0, "6a4a2a")
	s.dot(x + 2.75, 5.5 + bob, 1.6, "6a4a2a")
	s.rect(x - 0.5, 8.0 + bob, 1.5, 0.8, "6a4a2a")
	s.rect(x + 4.5, 7.0 + bob, 1.5, 0.8, "6a4a2a")
	s.rect(x + 2.0, 5.0 + bob, 1.6, 0.6, "1a1a1a")  # shades


static func _chase(s: _Screen, t: float) -> void:
	s.sky("2a2a4a", "4a4a6a")
	s.rect(0, 12.0, 40, 10.5, "3a3a42")
	for lane in 3:
		for k in 6:
			s.rect(fposmod(k * 8.0 - t * 24.0, 48.0) - 4.0, 14.5 + lane * 2.8, 3.0, 0.4, "f0d040", 0.7)
	# The getaway car, swerving, and the police car after it.
	var swerve := sin(t * 1.7) * 2.5
	var lead := Vector2(24.0 + sin(t * 0.4) * 3.0, 14.5 + swerve)
	s.rect(lead.x, lead.y, 7.0, 2.5, "c83a3a")
	s.rect(lead.x + 1.5, lead.y - 1.5, 4.0, 1.5, "a82a2a")
	var cop := Vector2(lead.x - 13.0 + sin(t * 0.9) * 2.0, 14.5 + sin(t * 1.7 - 0.8) * 2.5)
	s.rect(cop.x, cop.y, 7.0, 2.5, "e8e8f0")
	s.rect(cop.x + 1.5, cop.y - 1.5, 4.0, 1.5, "1a1a2a")
	var blink := int(t * 6.0) % 2 == 0
	s.rect(cop.x + 2.5, cop.y - 2.2, 1.0, 0.7, "ff3a3a" if blink else "3a6aff")
	s.rect(cop.x + 3.5, cop.y - 2.2, 1.0, 0.7, "3a6aff" if blink else "ff3a3a")


## Loaded by path, not by class name, so they work even before Godot has
## noticed the new scripts (an out-of-date class list broke the game).
const Pace := preload("res://scripts/pace.gd")
const RoadUnlocks := preload("res://scripts/road_unlocks.gd")
