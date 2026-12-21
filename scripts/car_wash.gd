class_name CarWash
## Road dirt and car washes. Your ride gets dustier the further you drive
## (GameState.dirt, 0 clean to 1 filthy), faster in dusty country, and
## shows it: specks of dust over the paint, thicker low down, and at its
## worst someone writes WASH ME in it. Rain rinses some of it off, and
## water rides stay clean. Now and then there's a car wash by the road:
## click it to pay a few Road Cash and come out shining, with a bonus.

## A car wash every this many scenery slots, about.
const ONE_IN := 240
## How big the stand is, in art px.
const STAND := Vector2(18, 14)
## Feet driven to go from clean to filthy (in dusty country, half that).
const DIRT_FEET := 150000.0
## Dirt from here up shows WASH ME, if there's room for it.
const WASH_ME := 0.85
## What a wash costs, in Road Cash.
const WASH_CASH := 5
## Keys of double distance for coming out of the wash shiny: this many for
## a filthy ride, less the cleaner it was going in.
const SHINE_KEYS := 400
## How long the wash takes, in seconds.
const WASH_TIME := 3.0
## Rain rinses dust off, but only this far down, at this much a second.
const RAIN_FLOOR := 0.35
const RAIN_RATE := 0.004
## On the water, it all comes off, at this much a second.
const WATER_RATE := 0.02
## How many layers of specks the dirt is drawn in.
const LEVELS := 4

## Where the dust flies: deserts, badlands and dry plains.
const DUSTY := ["desert", "badlands", "redrock", "sanddunes", "highdesert", "transpecos", "chihuahuan", "plains",
		"canyon", "sagebrush", "deathvalley", "eastsierra", "hillcountry"]

const DUST := [Color("8a7050"), Color("9a8462"), Color("6e5a42"), Color("a8916a")]

## A tiny pixel font, 3 wide and 5 tall, for WASH ME and the sign.
const GLYPHS := {
	W = ["x.x", "x.x", "x.x", "xxx", "x.x"],
	A = [".x.", "x.x", "xxx", "x.x", "x.x"],
	S = [".xx", "x..", ".x.", "..x", "xx."],
	H = ["x.x", "x.x", "xxx", "x.x", "x.x"],
	M = ["x.x", "xxx", "xxx", "x.x", "x.x"],
	E = ["xxx", "x..", "xx.", "x..", "xxx"],
	C = [".xx", "x..", "x..", "x..", ".xx"],
	R = ["xx.", "x.x", "xx.", "x.x", "x.x"],
}

static var _speck_cache := {}
static var _spot_cache := {}


## How much dirt `feet` of driving in `region` puts on.
static func dirt_for(feet: float, region: String) -> float:
	return feet / DIRT_FEET * (2.0 if region in DUSTY else 1.0)


## Double-distance keys for washing a ride this dirty.
static func shine_keys(dirt: float) -> int:
	return int(round(SHINE_KEYS * clampf(dirt, 0.0, 1.0) / 10.0)) * 10


static func _noise(x: int, y: int, salt: int) -> float:
	return (absi(hash(Vector3i(x, y, salt))) % 1000) / 1000.0


## The specks of dust for one layer (1 to LEVELS) of a paint image: each
## painted pixel gets a speck in one of the layers, the lower ones sooner.
static func specks(paint: Texture2D, level: int) -> Texture2D:
	var key := "%s %d" % [paint.get_rid(), level]
	if _speck_cache.has(key):
		return _speck_cache[key]
	var image := paint.get_image()
	if image == null:
		return null
	if image.is_compressed():
		image.decompress()
	var w := image.get_width()
	var h := image.get_height()
	var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
	# Only where there's paint: find its top and bottom, for the bias.
	var top := h
	var bottom := 0
	for y in h:
		for x in w:
			if image.get_pixel(x, y).a > 0.5:
				top = mini(top, y)
				bottom = maxi(bottom, y)
	var tall := maxf(1.0, bottom - top)
	for y in h:
		var low := (y - top) / tall  # 0 at the top of the paint, 1 at the bottom
		for x in w:
			if image.get_pixel(x, y).a <= 0.5:
				continue
			# Dust gathers low down and comes in blotches: a coarse noise
			# (2x2 pixels) and a fine one.
			var n := _noise(x / 3, y / 3, 7) * 0.45 + _noise(x, y, 3) * 0.55 - low * 0.35 + 0.15
			var layer := clampi(int(n * LEVELS) + 1, 1, LEVELS)
			if layer != level:
				continue
			var colour: Color = DUST[absi(hash(Vector2i(x, y))) % DUST.size()]
			out.set_pixel(x, y, Color(colour, 0.85 if low > 0.5 else 0.7))
	var texture := ImageTexture.create_from_image(out)
	_speck_cache[key] = texture
	return texture


## The dusty writing, longest first: whichever fits the paint.
const WRITING := ["WASH ME", "WASH"]


## Where `text` fits on a paint image (image px, top-left), or (-1, -1):
## a low, middle spot that's nearly all paint (the letters skip the rest).
static func spot(paint: Texture2D, text := "WASH ME") -> Vector2i:
	var key := "%s %s" % [paint.get_rid(), text]
	if _spot_cache.has(key):
		return _spot_cache[key]
	var found := Vector2i(-1, -1)
	var image := _image(paint)
	if image != null:
		var size := writing_size(text)
		var w := image.get_width()
		var best := INF
		for y in range(0, image.get_height() - size.y + 1):
			for x in range(0, w - size.x + 1):
				var covered := _covered(image, Rect2i(x, y, size.x, size.y))
				# Nearly all paint, and the first and last letters all on it.
				if covered < 0.88 or _covered(image, Rect2i(x, y, 3, size.y)) < 1.0 \
						or _covered(image, Rect2i(x + size.x - 3, y, 3, size.y)) < 1.0:
					continue
				# Covered, low and in the middle is best.
				var score := absf(x + size.x / 2.0 - w / 2.0) - y * 1.5 - covered * 40.0
				if score < best:
					best = score
					found = Vector2i(x, y)
	_spot_cache[key] = found
	return found


static var _image_cache := {}


static func _image(paint: Texture2D) -> Image:
	var key := str(paint.get_rid())
	if not _image_cache.has(key):
		var image := paint.get_image()
		if image != null and image.is_compressed():
			image.decompress()
		_image_cache[key] = image
	return _image_cache[key]


static func _covered(image: Image, rect: Rect2i) -> float:
	var painted := 0
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			if image.get_pixel(x, y).a > 0.5:
				painted += 1
	return painted / float(rect.size.x * rect.size.y)


## What's written in the dust on a paint image (WRITING), or "" if nothing fits.
static func writing_for(paint: Texture2D) -> String:
	for text in WRITING:
		if spot(paint, text).x >= 0:
			return text
	return ""


## Writes WASH ME (or what fits) in the dust on a paint image, `at` being
## where the image is drawn (art px); only where there's paint under it.
static func write_wash_me(canvas: CanvasItem, paint: Texture2D, at: Vector2, px: float, colour: Color) -> void:
	var text := writing_for(paint)
	if text == "":
		return
	var where := spot(paint, text)
	var image := _image(paint)
	var x := 0
	for c in text:
		if c == " ":
			x += 2
			continue
		var glyph: Array = GLYPHS[c]
		for row in glyph.size():
			for col in glyph[row].length():
				var pixel := where + Vector2i(x + col, row)
				if glyph[row][col] == "x" and image.get_pixel(pixel.x, pixel.y).a > 0.5:
					canvas.draw_rect(Rect2(at + Vector2(pixel) * px, Vector2(px, px)), colour)
		x += 4


## The size of some writing in the pixel font, in its pixels.
static func writing_size(text: String) -> Vector2i:
	var wide := 0
	for c in text:
		wide += 2 if c == " " else 4
	return Vector2i(maxi(0, wide - 1), 5)


## Writes `text` in the pixel font, `px` art px to a pixel.
static func write(canvas: CanvasItem, text: String, at: Vector2, px: float, colour: Color) -> void:
	var x := 0.0
	for c in text:
		if c == " ":
			x += 2.0
			continue
		var glyph: Array = GLYPHS.get(c, [])
		for row in glyph.size():
			for col in glyph[row].length():
				if glyph[row][col] == "x":
					canvas.draw_rect(Rect2(at + Vector2(x + col, row) * px, Vector2(px, px)), colour)
		x += 4.0


static func _roll(slot: int, region: String) -> int:
	return absi(hash("wash %d %s" % [slot, region]))


static func has_wash(slot: int, region: String) -> bool:
	return RoadUnlocks.open("car_washes") and _roll(slot, region) % Pace.one_in(ONE_IN) == 0 and not YardSale.has_sale(slot, region) \
			and not YardSale.has_sale(slot - 1, region) and not YardSale.has_sale(slot + 1, region)


## The car washes in view: {n (the slot), at (art px, top-left), size}.
static func in_view(region: String, left: float, width: float, floor_y: float, slot_size: float) -> Array:
	var out := []
	for slot in range(floori((left - 24.0) / slot_size), floori((left + width) / slot_size) + 1):
		if not has_wash(slot, region):
			continue
		var x := slot * slot_size + 1.0 - left
		out.append({n = slot, at = Vector2(snappedf(x, 0.5), floor_y - 2.5 - STAND.y), size = STAND})
	return out


static func box(wash: Dictionary) -> Rect2:
	return Rect2(wash.at, wash.size).grow(1.0)


## A little car wash: a block-built bay with a sign on the roof, the
## brushes hanging in the doorway, and bubbles. Top-left at `at`, in art px.
static func draw_stand(canvas: CanvasItem, at: Vector2, tint: Color, time := 0.0) -> void:
	var lit := func(hex: String, alpha := 1.0) -> Color:
		var c := Color(hex)
		return Color(c.r * tint.r, c.g * tint.g, c.b * tint.b, tint.a * alpha)
	# The sign up top, on two posts.
	canvas.draw_rect(Rect2(at + Vector2(4.0, 3.0), Vector2(0.5, 1.5)), lit.call("5a5a62"))
	canvas.draw_rect(Rect2(at + Vector2(13.5, 3.0), Vector2(0.5, 1.5)), lit.call("5a5a62"))
	canvas.draw_rect(Rect2(at + Vector2(1.5, 0.0), Vector2(15.0, 3.5)), lit.call("2a6ab8"))
	canvas.draw_rect(Rect2(at + Vector2(1.5, 3.0), Vector2(15.0, 0.5)), lit.call("1a4a88"))
	write(canvas, "CAR WASH", at + Vector2(2.25, 0.5), 0.5, lit.call("f2f2ee"))
	# The bay: walls, a roof edge, and the dark doorway.
	canvas.draw_rect(Rect2(at + Vector2(0.0, 4.5), Vector2(18.0, 9.5)), lit.call("e8e0d0"))
	canvas.draw_rect(Rect2(at + Vector2(0.0, 4.5), Vector2(18.0, 1.0)), lit.call("c8382a"))
	for x in [0.0, 4.0, 8.0, 12.0, 16.0]:
		canvas.draw_rect(Rect2(at + Vector2(x, 4.5), Vector2(2.0, 1.0)), lit.call("f2f2ee"))
	canvas.draw_rect(Rect2(at + Vector2(3.0, 6.5), Vector2(12.0, 7.5)), lit.call("2a2a36"))
	# The brushes, swaying a little: blue and yellow strips in the door.
	var sway := sin(time * 3.0) * 0.4
	for i in 7:
		var x := 3.5 + i * 1.6 + sway * (1.0 if i % 2 == 0 else -1.0)
		canvas.draw_rect(Rect2(at + Vector2(x, 6.5), Vector2(0.8, 5.5)), lit.call("4a9ae8" if i % 2 == 0 else "f0c838"))
	canvas.draw_rect(Rect2(at + Vector2(3.0, 6.5), Vector2(12.0, 0.75)), lit.call("5a5a62"))
	# Wet ground out front.
	canvas.draw_rect(Rect2(at + Vector2(2.0, 13.5), Vector2(14.0, 0.5)), lit.call("8ac0e8", 0.6))
	# Bubbles drifting up out of the door.
	for i in 4:
		var t := fmod(time * 0.6 + i * 0.25, 1.0)
		var bubble := at + Vector2(4.5 + i * 3.0 + sin(t * 6.0 + i) * 0.8, 7.0 - t * 7.0)
		canvas.draw_circle(bubble, 0.55 + i % 2 * 0.2, lit.call("ffffff", 0.75 * (1.0 - t)))


## Loaded by path, not by class name, so they work even before Godot has
## noticed the new scripts (an out-of-date class list broke the game).
const Pace := preload("res://scripts/pace.gd")
const RoadUnlocks := preload("res://scripts/road_unlocks.gd")
