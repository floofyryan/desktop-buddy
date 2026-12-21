class_name AwardBadge
extends Control
## An award's sticker: a round badge in the colour of what it's for, with a
## little picture in the middle (a key cap for typing, a flame for streaks, a
## numbered road shield for each trip...) and dots underneath for how far up
## its ladder it is. Not yet earned, it's a faint dashed outline to fill in.
## Earned ones sit a little crooked, like stuck on by hand.

## The award (one of Catalog.ACHIEVEMENTS).
var achievement: Dictionary = {}:
	set(value):
		achievement = value
		queue_redraw()
var earned := false:
	set(value):
		earned = value
		queue_redraw()

## The colour and picture for each kind of award, by its stat.
const KINDS := {
	total_keys = [Color("4f7cc9"), "key"],
	best_day = [Color("e0a030"), "sun"],
	streak = [Color("d9573b"), "flame"],
	max_combo = [Color("c8452f"), "bolt"],
	pets = [Color("d65c8c"), "heart"],
	throws = [Color("3f9ea6"), "arrow"],
	goal_streak = [Color("6b9a3c"), "target"],
	weeks = [Color("4f9a8c"), "calendar"],
	weeks_spring = [Color("d97a9a"), "calendar"],
	weeks_summer = [Color("d9a02e"), "calendar"],
	weeks_autumn = [Color("c0642a"), "calendar"],
	weeks_winter = [Color("5a8ac0"), "calendar"],
	roadside = [Color("c98a2e"), "sign"],
	challenges = [Color("d06a2a"), "bolt"],
	items_owned = [Color("8a5cc2"), "gift"],
	trips_seen = [Color("c49a2a"), "star"],
	states = [Color("3d8f6a"), "pin"],
	passport_pages = [Color("2b4a86"), "book"],
	roads = [Color("2f6fb0"), "shield"],
	souvenirs = [Color("b5487a"), "pennant"],
	towns = [Color("9a6a3e"), "house"],
	vehicles_owned = [Color("4b6f8f"), "car"],
	fish = [Color("2f8a8a"), "fish"],
	gifts = [Color("c2603a"), "gift"],
	plates = [Color("3a6a8c"), "plate"],
	critters = [Color("5a7a3a"), "paw"],
	bingos = [Color("8a4fb0"), "bingo"],
	guests = [Color("2f8a9a"), "thumb"],
	packages = [Color("c8502a"), "parachute"],
	ispy = [Color("3a7a8a"), "eye"],
	trinkets = [Color("9a6a8a"), "gift"],
	washes = [Color("2a6ab8"), "drop"],
	stubs = [Color("c83a6a"), "star"],
	clouds = [Color("5a9ad8"), "cloud"],
	rainbows = [Color("e8403a"), "rainbow"],
	smores = [Color("c8945a"), "flame"],
	fireflies = [Color("6a8a2a"), "star"],
	kites = [Color("2a8ad8"), "kite"],
	shells = [Color("e89a6a"), "shell"],
	shell_kinds = [Color("3aa898"), "shell"],
	junonia = [Color("8a4a2a"), "shell"],
	strays = [Color("e8503a"), "kite"],
	kite_tricks = [Color("8a4ab8"), "kite"],
	jars = [Color("3a6a5a"), "star"],
	roast_best = [Color("e8b860"), "flame"],
	burnt = [Color("3a2a24"), "flame"],
	doubles = [Color("5ab84a"), "rainbow"],
	moonbows = [Color("3a3a6a"), "moon"],
	filthy = [Color("8a7050"), "drop"],
	quiz_right = [Color("2f4a3a"), "book"],
	quiz_best = [Color("8a6a2a"), "star"],
	blackouts = [Color("6a2a8a"), "bingo"],
	legends = [Color("4a3a2a"), "paw"],
	fixes = [Color("8a6a2a"), "wrench"],
	fix_kinds = [Color("5a5a6a"), "wrench"],
	wishes = [Color("5a4a9c"), "shooting"],
	sky = [Color("2a3a6e"), "moon"],
}
## Each trip's award gets its own colour round this wheel.
const TRIP_COLOURS := [Color("b4473a"), Color("2e7fa8"), Color("3c7d5a"), Color("7a55a8"),
		Color("b8752c"), Color("2f9a8f"), Color("a8513a"), Color("3a5f9e"),
		Color("6f8a32"), Color("9c4a78"), Color("c0892f"), Color("3b8bb0"), Color("a0703a"),
		Color("4a7a9c"), Color("c46a5a"), Color("3f5f9a"), Color("2f8a7a"), Color("c8507a"), Color("3a9ab8"), Color("c9783a")]
const CREAM := Color("fff8e8")
const INK := Color("2a2238")


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS


## The badge's colour and picture: [Color, String], and for a trip's award
## its number on the road shield.
static func look_of(ach: Dictionary) -> Array:
	var stat: String = ach.get("stat", "")
	if stat.begins_with("drove_"):
		var index := 0
		for trip in Route.TRIPS:
			if "drove_" + trip.id == stat:
				break
			index += 1
		return [TRIP_COLOURS[index % TRIP_COLOURS.size()], "trip", index + 1]
	var kind: Array = KINDS.get(stat, [Color("777777"), "star"])
	return [kind[0], kind[1], 0]


## How far up the ladder of awards for the same thing this one is (1 for
## the first), and how many rungs there are.
static func tier_of(ach: Dictionary) -> Vector2i:
	if _tiers.has(ach.id):
		return _tiers[ach.id]
	var goals := []
	for each in Catalog.ACHIEVEMENTS:
		if each.stat == ach.stat:
			goals.append(each.goal if each.goal > 0 else 1 << 40)
	goals.sort()
	var goal: int = ach.goal if ach.goal > 0 else 1 << 40
	_tiers[ach.id] = Vector2i(goals.find(goal) + 1, goals.size())
	return _tiers[ach.id]


static var _tiers := {}  # tier_of, worked out once for each award


func _draw() -> void:
	if achievement.is_empty():
		return
	var s := minf(size.x, size.y)
	var c := size / 2.0
	var r := s * 0.46
	var look := look_of(achievement)
	var colour: Color = look[0]
	if earned:
		# Stuck on at a slight angle, the same one each time.
		var tilt := deg_to_rad(float(hash(achievement.id) % 15 - 7))
		draw_set_transform(c, tilt, Vector2.ONE)
		draw_circle(Vector2(1.5, 2.5), r, Color(0, 0, 0, 0.25), true, -1.0, true)
		draw_circle(Vector2.ZERO, r, CREAM, true, -1.0, true)
		draw_circle(Vector2.ZERO, r * 0.86, colour.darkened(0.25), true, -1.0, true)
		draw_circle(Vector2.ZERO, r * 0.78, colour, true, -1.0, true)
		# A shine across the top.
		draw_arc(Vector2.ZERO, r * 0.66, PI * 1.15, PI * 1.6, 12, Color(1, 1, 1, 0.35), s * 0.04, true)
		_icon(look, r * 0.56, CREAM)
	else:
		draw_set_transform(c, 0.0, Vector2.ONE)
		var dashes := 20
		for i in dashes:
			var a := TAU * i / dashes
			draw_arc(Vector2.ZERO, r * 0.9, a, a + TAU / dashes * 0.55, 3, Color(UiTheme.DIM_TEXT, 0.6), 1.5, true)
		_icon(look, r * 0.56, Color(UiTheme.DIM_TEXT, 0.35))
	var tier := tier_of(achievement)
	if tier.y > 1:
		var gap := r * 0.2
		for i in tier.x:
			var x := (i - (tier.x - 1) / 2.0) * gap
			var dot := CREAM if earned else Color(UiTheme.DIM_TEXT, 0.45)
			draw_circle(Vector2(x, r * 0.66), r * 0.065, dot, true, -1.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The little picture in the middle, about `u` across from the centre.
func _icon(look: Array, u: float, ink: Color) -> void:
	var w := maxf(1.5, u * 0.16)
	var up := Vector2(0, -u * 0.12)
	match look[1]:
		"key":
			var box := Rect2(Vector2(-u * 0.6, -u * 0.7) + up, Vector2(u * 1.2, u * 1.1))
			draw_rect(box, ink, false, w, true)
			_text("A", Vector2(0, u * 0.05) + up, u * 0.8, ink)
		"sun":
			draw_circle(up, u * 0.35, ink, true, -1.0, true)
			for i in 8:
				var d := Vector2.from_angle(TAU * i / 8.0)
				draw_line(up + d * u * 0.5, up + d * u * 0.75, ink, w, true)
		"shell":
			draw_colored_polygon(_shape([[0, 0.6], [-0.65, -0.05], [-0.45, -0.5], [0, -0.7], [0.45, -0.5], [0.65, -0.05]],
					u, up), ink)
			var rib := Color(look[0]) if ink.a > 0.9 else Color(0, 0, 0, 0)
			for x in [-0.3, 0.0, 0.3]:
				draw_line(up + Vector2(0, 0.5) * u, up + Vector2(x * 1.4, -0.45) * u, rib, maxf(1.0, w * 0.5))
		"kite":
			draw_colored_polygon(_shape([[0.1, -0.85], [0.6, -0.25], [0.1, 0.4], [-0.4, -0.25]], u, up), ink)
			draw_polyline(_shape([[0.1, 0.4], [0.0, 0.55], [-0.2, 0.5], [-0.35, 0.7], [-0.55, 0.65]], u, up), ink, w)
		"flame":
			draw_colored_polygon(_shape([[0, -0.85], [0.35, -0.3], [0.5, 0.15], [0.3, 0.5], [0, 0.6],
					[-0.3, 0.5], [-0.5, 0.15], [-0.3, -0.15], [-0.15, 0.05], [-0.1, -0.4]], u, up), ink)
		"bolt":
			draw_colored_polygon(_shape([[0.15, -0.85], [-0.45, 0.1], [-0.05, 0.1], [-0.2, 0.75],
					[0.45, -0.2], [0.05, -0.2], [0.25, -0.85]], u, up), ink)
		"heart":
			draw_circle(up + Vector2(-u * 0.25, -u * 0.2), u * 0.3, ink, true, -1.0, true)
			draw_circle(up + Vector2(u * 0.25, -u * 0.2), u * 0.3, ink, true, -1.0, true)
			draw_colored_polygon(_shape([[-0.53, -0.1], [0.53, -0.1], [0, 0.6]], u, up), ink)
		"arrow":
			draw_line(up + Vector2(-u * 0.6, u * 0.45), up + Vector2(u * 0.4, -u * 0.45), ink, w * 1.2, true)
			draw_colored_polygon(_shape([[0.65, -0.7], [0.05, -0.55], [0.5, -0.1]], u, up), ink)
		"target":
			for k in [0.7, 0.42]:
				draw_arc(up, u * k, 0, TAU, 24, ink, w, true)
			draw_circle(up, u * 0.15, ink, true, -1.0, true)
		"calendar":
			var page := Rect2(up + Vector2(-u * 0.6, -u * 0.55), Vector2(u * 1.2, u * 1.15))
			draw_rect(page, ink, false, w, true)
			draw_rect(Rect2(page.position, Vector2(page.size.x, u * 0.3)), ink, true)
			for ring in [-0.3, 0.3]:
				draw_line(up + Vector2(u * ring, -u * 0.75), up + Vector2(u * ring, -u * 0.45), ink, w, true)
			draw_line(up + Vector2(-u * 0.3, u * 0.2), up + Vector2(-u * 0.05, u * 0.42), ink, w, true)
			draw_line(up + Vector2(-u * 0.05, u * 0.42), up + Vector2(u * 0.35, -u * 0.05), ink, w, true)
		"sign":
			draw_colored_polygon(_shape([[0, -0.75], [0.6, -0.15], [0, 0.45], [-0.6, -0.15]], u, up), ink)
			draw_line(up + Vector2(0, u * 0.45), up + Vector2(0, u * 0.8), ink, w, true)
		"gift":
			draw_rect(Rect2(up + Vector2(-u * 0.55, -u * 0.3), Vector2(u * 1.1, u * 0.95)), ink, true)
			var gap := Color(look[0]) if ink.a > 0.9 else Color(0, 0, 0, 0)
			draw_line(up + Vector2(0, -u * 0.3), up + Vector2(0, u * 0.65), gap, w, true)
			draw_line(up + Vector2(-u * 0.55, u * 0.05), up + Vector2(u * 0.55, u * 0.05), gap, w, true)
			draw_arc(up + Vector2(-u * 0.18, -u * 0.45), u * 0.17, 0, TAU, 12, ink, w * 0.8, true)
			draw_arc(up + Vector2(u * 0.18, -u * 0.45), u * 0.17, 0, TAU, 12, ink, w * 0.8, true)
		"star":
			draw_colored_polygon(_star(u * 0.75, u * 0.32, up), ink)
		"pin":
			draw_circle(up + Vector2(0, -u * 0.25), u * 0.42, ink, true, -1.0, true)
			draw_colored_polygon(_shape([[-0.36, -0.05], [0.36, -0.05], [0, 0.75]], u, up), ink)
			var hole := Color(look[0]) if ink.a > 0.9 else Color(0, 0, 0, 0)
			draw_circle(up + Vector2(0, -u * 0.25), u * 0.15, hole, true, -1.0, true)
		"shield", "trip":
			var shield := _shape([[-0.55, -0.7], [0.55, -0.7], [0.6, -0.1], [0.3, 0.5], [0, 0.7],
					[-0.3, 0.5], [-0.6, -0.1]], u, up)
			shield.append(shield[0])
			draw_polyline(shield, ink, w, true)
			_text(str(look[2]) if look[1] == "trip" else "#", up + Vector2(0, u * 0.02), u * 0.8, ink)
		"book":
			var cover := Rect2(up + Vector2(-u * 0.5, -u * 0.7), Vector2(u * 1.0, u * 1.3))
			draw_rect(cover, ink, false, w, true)
			draw_arc(up + Vector2(0, -u * 0.12), u * 0.28, 0, TAU, 16, ink, w * 0.8, true)
			draw_line(up + Vector2(-u * 0.28, -u * 0.12), up + Vector2(u * 0.28, -u * 0.12), ink, w * 0.6, true)
			draw_line(up + Vector2(-u * 0.3, u * 0.38), up + Vector2(u * 0.3, u * 0.38), ink, w * 0.8, true)
		"pennant":
			draw_line(up + Vector2(-u * 0.55, -u * 0.7), up + Vector2(-u * 0.55, u * 0.75), ink, w, true)
			draw_colored_polygon(_shape([[-0.5, -0.7], [0.7, -0.4], [-0.5, -0.05]], u, up), ink)
		"house":
			draw_colored_polygon(_shape([[-0.7, -0.05], [0, -0.7], [0.7, -0.05]], u, up), ink)
			draw_rect(Rect2(up + Vector2(-u * 0.5, -u * 0.05), Vector2(u, u * 0.65)), ink, true)
		"fish":
			draw_colored_polygon(_shape([[-0.45, 0], [-0.2, -0.38], [0.25, -0.38], [0.6, 0], [0.25, 0.38],
					[-0.2, 0.38]], u, up), ink)
			draw_colored_polygon(_shape([[-0.4, 0], [-0.8, -0.38], [-0.8, 0.38]], u, up), ink)
			var eye := Color(look[0]) if ink.a > 0.9 else Color(0, 0, 0, 0)
			draw_circle(up + Vector2(u * 0.32, -u * 0.08), u * 0.08, eye, true, -1.0, true)
		"shooting":
			draw_colored_polygon(_star(u * 0.42, u * 0.18, up + Vector2(u * 0.3, -u * 0.3)), ink)
			for k in 3:
				var off := Vector2(0, (k - 1) * u * 0.16)
				draw_line(up + Vector2(u * 0.05, -u * 0.05) + off, up + Vector2(-u * 0.6, u * 0.6) + off * 0.5,
						ink, w * (0.9 - k * 0.2), true)
		"moon":
			draw_circle(up, u * 0.6, ink, true, -1.0, true)
			var cut := Color(look[0]) if ink.a > 0.9 else Color(0, 0, 0, 0)
			draw_circle(up + Vector2(u * 0.3, -u * 0.2), u * 0.5, cut, true, -1.0, true)
		"wrench":
			draw_line(up + Vector2(-u * 0.5, u * 0.5), up + Vector2(u * 0.2, -u * 0.2), ink, w * 1.4, true)
			draw_circle(up + Vector2(u * 0.32, -u * 0.32), u * 0.32, ink, true, -1.0, true)
			var jaw := Color(look[0]) if ink.a > 0.9 else Color(0, 0, 0, 0)
			draw_colored_polygon(_shape([[0.3, -0.35], [0.75, -0.75], [0.75, -0.3], [0.45, -0.2]], u, up), jaw)
		"rainbow":
			for k in 3:
				var band: Color = [Color("f2d040"), Color("ffffff"), Color("5ab0f0")][k] if ink.a > 0.9 else ink
				draw_arc(up + Vector2(0, u * 0.35), u * (0.75 - k * 0.17), PI, TAU, 24, band, w * 1.2, true)
		"cloud":
			draw_circle(up + Vector2(-u * 0.35, u * 0.12), u * 0.3, ink, true, -1.0, true)
			draw_circle(up + Vector2(u * 0.05, -u * 0.12), u * 0.4, ink, true, -1.0, true)
			draw_circle(up + Vector2(u * 0.42, u * 0.12), u * 0.28, ink, true, -1.0, true)
			draw_rect(Rect2(up + Vector2(-u * 0.35, u * 0.12), Vector2(u * 0.77, u * 0.28)), ink)
		"drop":
			var drop := PackedVector2Array()
			for i in 17:
				var a := PI * i / 16.0
				drop.append(up + Vector2(cos(a) * u * 0.5, u * 0.25 + sin(a) * u * 0.5))
			drop.append(up + Vector2(0, -u * 0.8))
			draw_colored_polygon(drop, ink)
		"eye":
			var lid := PackedVector2Array()
			for i in 17:
				var a := TAU * i / 16.0
				lid.append(up + Vector2(cos(a) * u * 0.8, sin(a) * u * 0.42))
			draw_colored_polygon(lid, ink)
			var pupil := Color(look[0]) if ink.a > 0.9 else Color(0, 0, 0, 0)
			draw_circle(up, u * 0.28, pupil, true, -1.0, true)
			draw_circle(up, u * 0.12, ink, true, -1.0, true)
		"parachute":
			var dome := PackedVector2Array()
			for i in 9:
				var a := PI + PI * i / 8.0
				dome.append(up + Vector2(cos(a) * u * 0.75, sin(a) * u * 0.5 - u * 0.2))
			draw_colored_polygon(dome, ink)
			draw_line(up + Vector2(-u * 0.7, -u * 0.2), up + Vector2(-u * 0.2, u * 0.4), ink, w * 0.6, true)
			draw_line(up + Vector2(u * 0.7, -u * 0.2), up + Vector2(u * 0.2, u * 0.4), ink, w * 0.6, true)
			draw_rect(Rect2(up + Vector2(-u * 0.25, u * 0.35), Vector2(u * 0.5, u * 0.4)), ink, true)
		"thumb":
			draw_rect(Rect2(up + Vector2(-u * 0.55, -u * 0.1), Vector2(u * 0.9, u * 0.75)), ink, true)
			draw_rect(Rect2(up + Vector2(-u * 0.5, -u * 0.75), Vector2(u * 0.34, u * 0.75)), ink, true)
			draw_circle(up + Vector2(-u * 0.33, -u * 0.75), u * 0.17, ink, true, -1.0, true)
		"bingo":
			draw_rect(Rect2(up - Vector2(u * 0.7, u * 0.7), Vector2(u * 1.4, u * 1.4)), ink, false, w, true)
			for k in 3:
				draw_circle(up + Vector2(-u * 0.42 + k * u * 0.42, -u * 0.42 + k * u * 0.42), u * 0.2, ink, true, -1.0, true)
		"paw":
			draw_circle(up + Vector2(0, u * 0.25), u * 0.38, ink, true, -1.0, true)
			for toe in [[-0.48, -0.2], [-0.17, -0.5], [0.17, -0.5], [0.48, -0.2]]:
				draw_circle(up + Vector2(toe[0], toe[1]) * u, u * 0.16, ink, true, -1.0, true)
		"plate":
			draw_rect(Rect2(up + Vector2(-u * 0.75, -u * 0.45), Vector2(u * 1.5, u * 0.9)), ink, true)
			var hole := Color(look[0]) if ink.a > 0.9 else Color(0, 0, 0, 0)
			draw_rect(Rect2(up + Vector2(-u * 0.5, -u * 0.12), Vector2(u * 1.0, u * 0.3)), hole, true)
			draw_circle(up + Vector2(-u * 0.5, -u * 0.3), u * 0.07, hole, true, -1.0, true)
			draw_circle(up + Vector2(u * 0.5, -u * 0.3), u * 0.07, hole, true, -1.0, true)
		"car":
			draw_rect(Rect2(up + Vector2(-u * 0.75, -u * 0.05), Vector2(u * 1.5, u * 0.45)), ink, true)
			draw_colored_polygon(_shape([[-0.45, -0.05], [-0.25, -0.45], [0.3, -0.45], [0.5, -0.05]], u, up), ink)
			draw_circle(up + Vector2(-u * 0.4, u * 0.45), u * 0.18, ink, true, -1.0, true)
			draw_circle(up + Vector2(u * 0.4, u * 0.45), u * 0.18, ink, true, -1.0, true)


func _text(text: String, at: Vector2, height: float, ink: Color) -> void:
	var font: Font = UiTheme.FONT_BOLD
	var font_size := maxi(6, roundi(height))
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var ascent := font.get_ascent(font_size)
	draw_string(font, at + Vector2(-width / 2.0, ascent * 0.38), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ink)


static func _shape(points: Array, u: float, at: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in points:
		out.append(at + Vector2(p[0], p[1]) * u)
	return out


static func _star(outer: float, inner: float, at: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 10:
		var radius := outer if i % 2 == 0 else inner
		out.append(at + Vector2.from_angle(-PI / 2.0 + TAU * i / 10.0) * radius)
	return out
