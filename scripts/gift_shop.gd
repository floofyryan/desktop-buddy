class_name GiftShop
## The gift shops along the way. Every mile your buddy goes earns a dollar
## of Road Cash (it's kept apart from the miles, so spending it never sets
## the trip back). Each trip has its own gift shop, open once you've been
## on that trip, selling a felt pennant to hang along the garage's beam and
## a paint job with a special finish you can't get anywhere else: colours
## that shift, pearl that shimmers, metal flake that glints, and paint that
## glows after dark (see Catalog.paint_now).

const PENNANT_PRICE := 25
const PAINT_PRICE := 120

## [trip id, its paint's id, the paint's name, its finish ("shift:a:b",
## "pearl:c", "flake:c" or "glow:c"), a line about it].
const SHOPS := [
	["route66", "paint_neonmotel", "Neon Motel", "shift:ff4a8a:3ad8e0", "Pink to teal and back, like a VACANCY sign buzzing at dusk."],
	["pacific", "paint_abalone", "Abalone", "pearl:8fc8c0", "The shimmer inside a shell off Big Sur."],
	["river", "paint_brass", "Riverboat Brass", "flake:c8a040", "Polished like the bell on a paddle steamer."],
	["i90", "paint_chrome", "Chrome Bumper", "flake:c4c9d2", "Bright as a bumper on a summer road trip."],
	["blueridge", "paint_firefly", "Firefly", "glow:c8e85a", "Glows after dark, like the fireflies over the hollows."],
	["gulf", "paint_nacre", "Mother of Pearl", "pearl:f0e2dc", "Soft and shimmering, from the shell shops on the Keys."],
	["southwest", "paint_desertheat", "Desert Heat", "shift:e0582e:f0b040", "Red rock to gold, the way the canyon walls change all day."],
	["newengland", "paint_foliage", "Fall Foliage", "shift:d43c28:e8a030", "Turns from maple red to gold and back."],
	["colorado", "paint_panning", "Pay Dirt", "flake:dcae2c", "Glints like a nugget in a pan."],
	["cascades", "paint_lavaflow", "Lava Flow", "glow:e4502a", "Glows like a volcano after dark."],
	["hillcountry", "paint_bluebonnet", "Bluebonnet Pearl", "pearl:5a78d8", "The blue of the spring wildflowers, with a shimmer."],
	["greatlakes", "paint_lighthouse", "Lighthouse Lamp", "glow:f0dc48", "Lights up the road after dark."],
	["pioneer", "paint_twilight", "Prairie Twilight", "shift:e8a070:6a5aa8", "Sunset peach to dusk purple over the open plains."],
	["bigsky", "paint_geyserbasin", "Geyser Basin", "shift:2fb4c8:e8b440", "The blue and gold rings of Yellowstone's biggest hot spring."],
	["atlantic", "paint_biolume", "Bioluminescence", "glow:42dccb", "Glows in the dark like the waves on a summer night."],
	["lincoln", "paint_timessquare", "Times Square", "shift:ff3a6a:ffcc33", "Flashes between the colours of the signs."],
	["alaska", "paint_dancinglights", "Dancing Lights", "shift:36dc86:a04ae0", "Green to violet, like the northern lights."],
	["hana", "paint_hibiscus", "Hibiscus Pearl", "pearl:e4567a", "Pink as the flowers by the waterfalls, with a shimmer."],
	["icefields", "paint_icepearl", "Ice Pearl", "pearl:bde6f2", "Pale glacier blue that shimmers."],
	["sierra", "paint_graniteflake", "Granite Flake", "flake:a6a69c", "Speckled and glinting like the face of Half Dome."],
	["romantic", "paint_fairytale", "Fairy Tale", "shift:f2c4cf:6a8ad8", "Rococo pink to castle blue, like the end of a bedtime story."],
]


## Every item in every shop: {id, kind ("pennant" or "paint"), trip (id),
## name, price}, in trip order, the pennant first.
static func items() -> Array:
	var out := []
	for shop in SHOPS:
		var trip := Route.find_trip(shop[0])
		out.append({id = "pennant_" + shop[0], kind = "pennant", trip = shop[0], name = "%s pennant" % trip.name,
				price = PENNANT_PRICE, about = "A felt pennant to hang along the garage's beam."})
		out.append({id = shop[1], kind = "paint", trip = shop[0], name = shop[2], price = PAINT_PRICE, about = shop[4]})
	return out


static func find(id: String) -> Dictionary:
	for item in items():
		if item.id == id:
			return item
	return {}


## The shop's item for a gift-shop paint (Catalog id), or {} if it isn't one.
static func for_paint(paint_id: String) -> Dictionary:
	for shop in SHOPS:
		if shop[1] == paint_id:
			return find(paint_id)
	return {}


## A trip's colour, for its pennant (the same as its award's).
static func trip_colour(trip_id: String) -> Color:
	var index := 0
	for trip in Route.TRIPS:
		if trip.id == trip_id:
			break
		index += 1
	return AwardBadge.TRIP_COLOURS[index % AwardBadge.TRIP_COLOURS.size()]


## Draws a trip's pennant hanging point down from the middle of its top edge
## at `top`, `width` wide and `length` long, its road number down the middle.
static func draw_hanging(canvas: CanvasItem, trip_id: String, top: Vector2, width: float, length: float,
		sway := 0.0) -> void:
	var colour := trip_colour(trip_id)
	var left := top - Vector2(width / 2.0, 0)
	var right := top + Vector2(width / 2.0, 0)
	var tip := top + Vector2(sway, length)
	canvas.draw_colored_polygon(PackedVector2Array([left + Vector2(1, 1.5), right + Vector2(1, 1.5), tip + Vector2(1, 1.5)]),
			Color(0, 0, 0, 0.25))
	canvas.draw_colored_polygon(PackedVector2Array([left, right, tip]), colour)
	var band := length * 0.16
	var inset := width / 2.0 * band / length
	canvas.draw_colored_polygon(PackedVector2Array([left, right, right + Vector2(-inset + sway * band / length, band),
			left + Vector2(inset + sway * band / length, band)]), Color("f4ead2"))
	var text: String = Route.find_trip(trip_id).get("shield", "")
	if text.length() > 3 or width < 12.0:
		return
	var font: Font = UiTheme.FONT_BOLD
	var size := maxi(6, int(width * 0.42))
	var y := band + 1.0
	for letter in text:
		var w := font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		y += font.get_ascent(size) * 0.8
		var x := sway * y / length
		canvas.draw_string(font, top + Vector2(x - w / 2.0, y), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color("fff8e8"))


## Draws a trip's felt pennant pointing right, its hoist (the wide end) at
## `at` (the top corner), `length` long and `height` tall: the trip's colour
## with a cream band at the hoist and its road number on it.
static func draw_pennant(canvas: CanvasItem, trip_id: String, at: Vector2, length: float, height: float,
		sway := 0.0) -> void:
	var colour := trip_colour(trip_id)
	var tip := at + Vector2(length, height / 2.0 + sway)
	var shadow := PackedVector2Array([at + Vector2(1, 1.5), tip + Vector2(1, 1.5), at + Vector2(1, height + 1.5)])
	canvas.draw_colored_polygon(shadow, Color(0, 0, 0, 0.25))
	canvas.draw_colored_polygon(PackedVector2Array([at, tip, at + Vector2(0, height)]), colour)
	var band := length * 0.14
	canvas.draw_colored_polygon(PackedVector2Array([at, at + Vector2(band, height * band / length / 2.0),
			at + Vector2(band, height - height * band / length / 2.0), at + Vector2(0, height)]), Color("f4ead2"))
	# The stitched edge along the top.
	canvas.draw_line(at + Vector2(band, 1.0), tip.lerp(at + Vector2(band, 1.0), 0.15), Color(colour.lightened(0.3), 0.7), 1.0)
	var trip := Route.find_trip(trip_id)
	var font: Font = UiTheme.FONT_BOLD
	var text: String = trip.get("shield", "")
	var size := clampi(int(height * 0.55), 6, 28)
	var room := length * 0.5
	while size > 6 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > room:
		size -= 1
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var mid := at + Vector2(band + (length * 0.55 - band) / 2.0, height / 2.0 + sway * 0.3)
	canvas.draw_string(font, mid + Vector2(-width / 2.0, font.get_ascent(size) * 0.36), text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color("fff8e8"))
