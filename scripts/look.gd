class_name Look
extends RefCounted
## The character's look: skin tone, hair and face, chosen in the Garage's
## Character tab. Everything here is free, so anyone can make their own buddy.
##
## The pilot is drawn in layers (made by tools/make_sprites.py):
##   art/pilot_*.png              body and bald head; skin is in greys
##   art/look/hair_<style>.png    hair in greys (_back: behind the body,
##                                _hat: what shows under a hat)
##   art/look/eyes_, brows_, mouth_, beard_, glasses_<id>.png, blush.png
## Grey pixels are recoloured by the paint shader (scripts/paint.gdshader)
## with the colour they're drawn with: the skin tone or the hair colour.

const SKIN_TONES := ["ffe0c4", "f6c39d", "f6b994", "e8a87c", "c98a5e", "a86b45", "8a5235", "6b3d26", "4a2a1c"]
const HAIR_COLORS := ["2a2633", "4a3026", "8f4d34", "a8452f", "d9733a", "e8c25e", "f0e6c8", "a9a6b5",
		"f27ab8", "e84855", "4466cc", "3fb5c9", "8a5ad6", "4ba65a"]
## For clothes drawn in greys (the Hoodie, Overalls...: `tint` in Catalog.SUITS).
const CLOTHES_COLORS := ["d6404c", "ec8233", "f5c542", "5cc45a", "2e7349", "3fb5c9", "4466cc", "2f3a7a",
		"8a5ad6", "f27ab8", "eeeae0", "9496b0", "3a3550", "9a5636"]
## How far (image pixels) hats that sit on the hair, like crowns, are raised
## for each hair style.
const HAT_LIFT := {afro = 6, spiky = 3, curly = 2, buns = 1, short = 1, sidepart = 1, topbun = 5}

## Each part: id -> name shown in the Garage.
const PARTS := {
	"hair": {short = "Short", buzz = "Buzz cut", spiky = "Spiky", mohawk = "Mohawk", sidepart = "Side part",
			curly = "Curly", afro = "Afro", bob = "Bob", long = "Long", wavy = "Long waves", ponytail = "Ponytail",
			pigtails = "Pigtails", braid = "Side braid", pixie = "Pixie cut", topbun = "Top knot", buns = "Space buns",
			bald = "Bald"},
	"eyes": {dot = "Bright", big = "Big", round = "Round", wide = "Wide", happy = "Happy", sleepy = "Sleepy", lashes = "Lashes"},
	"brows": {normal = "Normal", thick = "Thick", arched = "Arched", serious = "Serious", none = "None"},
	"mouth": {smile = "Smile", grin = "Grin", open = "Open", smirk = "Smirk", neutral = "Neutral", lips = "Lips"},
	"beard": {none = "None", stubble = "Stubble", mustache = "Mustache", goatee = "Goatee", beard = "Full beard"},
	"glasses": {none = "None", round = "Round", square = "Square", shades = "Shades"},
}

const DEFAULT := {
	skin = 2, hair_color = 2, hair = "short", eyes = "dot", brows = "normal", mouth = "smile",
	beard = "none", glasses = "none", blush = true, clothes = 6,
}

const BLINK := preload("res://art/pilot_blink.png")
const BODY := preload("res://art/pilot_idle.png")
const HANDS := preload("res://art/look/hands.png")
## The back hand alone, and the front one outlined all round, for holding
## things up while seated (see hold_up in draw_pilot).
const HAND_BACK := preload("res://art/look/hand_back.png")
const HAND_UP := preload("res://art/look/hand_up.png")

static var _textures := {}


## The texture for art/look/<name>.png, or null if that part has none.
static func texture(name: String) -> Texture2D:
	return _load("res://art/look/%s.png" % name)


## Loads (once) every part and outfit texture. Textures loaded for the first
## time in the middle of drawing can show up blank, so call this early.
static func load_all() -> void:
	for part in PARTS:
		for id in PARTS[part]:
			for suffix in ["", "_back", "_hat", "_lens"]:
				texture("%s_%s%s" % [part, id, suffix])
	texture("blush")
	for slot in ["hat", "suit", "extra"]:
		for item in Catalog.SLOTS[slot]:
			if item.texture:
				_load(item.texture)


static func _load(path: String) -> Texture2D:
	if not _textures.has(path):
		_textures[path] = load(path) if ResourceLoader.exists(path) else null
	return _textures[path]


static func skin_color(look: Dictionary) -> Color:
	return Color(SKIN_TONES[clampi(look.skin, 0, SKIN_TONES.size() - 1)])


static func hair_color(look: Dictionary) -> Color:
	return Color(HAIR_COLORS[clampi(look.hair_color, 0, HAIR_COLORS.size() - 1)])


static func clothes_color(look: Dictionary) -> Color:
	return Color(CLOTHES_COLORS[clampi(look.clothes, 0, CLOTHES_COLORS.size() - 1)])


## What draw_pilot needs to know about the hat, suit and extra items worn
## (Catalog entries; ones without a texture are skipped).
static func outfit_of(items: Array) -> Dictionary:
	var outfit := {}
	for item in items:
		if item.is_empty() or not item.get("texture"):
			continue
		var slot: String = item.id.get_slice("_", 0)
		outfit[slot] = _load(item.texture)
		match slot:
			"hat": outfit.perch = item.get("perch", false)
			"suit": outfit.suit_tint = item.get("tint", false)
			"extra":
				outfit.extra_behind = item.get("behind", false)
				outfit.extra_hold = item.get("hold", "")
	return outfit


## A look with anything missing or unknown replaced by the default.
static func cleaned(look) -> Dictionary:
	var out := DEFAULT.duplicate()
	if not look is Dictionary:
		return out
	for key in ["skin", "hair_color", "clothes"]:
		if look.has(key):
			out[key] = int(look[key])
	for part in PARTS:
		# PARTS' keys are StringNames and a save's are Strings: either will do.
		var value = look.get(part)
		if (value is String or value is StringName) and PARTS[part].has(StringName(value)):
			out[part] = String(value)
	if look.has("blush"):
		out.blush = bool(look.blush)
	return out


static func random() -> Dictionary:
	var look := DEFAULT.duplicate()
	look.skin = randi() % SKIN_TONES.size()
	look.hair_color = randi() % HAIR_COLORS.size()
	look.clothes = randi() % CLOTHES_COLORS.size()
	for part in PARTS:
		look[part] = PARTS[part].keys().pick_random()
	# Most people don't wear glasses or have a beard.
	if randf() < 0.5:
		look.glasses = "none"
	if randf() < 0.5:
		look.beard = "none"
	look.blush = randf() < 0.7
	return look


## Draws the pilot by calling draw(texture, at, colour) for each layer, back
## to front. `body` is the body frame (standing, breathing or walking), drawn
## at `at`; everything on the head is drawn at `worn` (which dips when
## breathing). outfit: from outfit_of(): {hat, suit, extra: Texture2D,
## perch, suit_tint, extra_behind: bool, extra_hold: String}, any of them
## missing. `hold_up` is where a ride (seated, hiding the hands) wants the
## front hand: an extra held "up" goes there with it, so it shows over the
## side, and one that's "stow"ed is put away.
static func draw_pilot(draw: Callable, look: Dictionary, body: Texture2D, at: Vector2, worn: Vector2,
		blinking: bool, outfit: Dictionary, hold_up := Vector2.ZERO, glance := Vector2.ZERO) -> void:
	var skin := skin_color(look)
	var hair := hair_color(look)
	var white := Color.WHITE
	var style: String = look.hair
	var hat: Texture2D = outfit.get("hat")
	# Hats like crowns sit on top of the hair instead of squashing it.
	var perch: bool = hat != null and outfit.get("perch", false)
	if outfit.get("extra") and outfit.get("extra_behind", false):
		draw.call(outfit.extra, worn, white)
	_part(draw, "hair_%s_back" % style, worn, hair)
	draw.call(body, at, skin)
	_part(draw, "glasses_%s_lens" % look.glasses, worn, white)
	if blinking:
		draw.call(BLINK, worn, white)
	else:
		# Looking about (see PointerPlay.glance): the eyes move an image pixel.
		_part(draw, "eyes_" + look.eyes, worn + glance / Buddy.ART_RES, white)
	_part(draw, "brows_" + look.brows, worn, white)
	_part(draw, "beard_" + look.beard, worn, hair)
	_part(draw, "mouth_" + look.mouth, worn, white)
	if look.blush:
		_part(draw, "blush", worn, white)
	if outfit.get("suit"):
		draw.call(outfit.suit, worn, clothes_color(look) if outfit.get("suit_tint", false) else white)
	_part(draw, "glasses_" + look.glasses, worn, white)
	var held: bool = outfit.get("extra") != null and not outfit.get("extra_behind", false)
	var hold: String = outfit.get("extra_hold", "") if hold_up != Vector2.ZERO else ""
	if held and hold == "stow":
		held = false
	if held and hold == "up":
		draw.call(HAND_BACK, worn, skin)
		draw.call(outfit.extra, worn + hold_up, white)
		draw.call(HAND_UP, worn + hold_up, skin)
	else:
		if held:
			draw.call(outfit.extra, worn, white)
		# The hands go over clothes and over anything held, so fingers wrap round it.
		if outfit.get("suit") or held:
			draw.call(HANDS, worn, skin)
	_part(draw, "hair_%s%s" % [style, "_hat" if hat and not perch else ""], worn, hair)
	if hat:
		var lift: float = HAT_LIFT.get(style, 0) if perch else 0
		draw.call(hat, worn - Vector2(0, lift / Buddy.ART_RES), white)


## Your buddy's head and shoulders as a 32x32 image (for the tray icon),
## coloured the way the paint shader would.
static func icon_image(look: Dictionary, outfit: Dictionary) -> Image:
	const PAD := 12  # room above the head for raised crowns
	var canvas := Image.create_empty(32, 44 + PAD, false, Image.FORMAT_RGBA8)
	var stamp := func(tex: Texture2D, at: Vector2, color: Color) -> void:
		var image := tex.get_image()
		if image.is_compressed():
			image.decompress()
		image.convert(Image.FORMAT_RGBA8)
		var offset := Vector2i((at * Buddy.ART_RES).round()) + Vector2i(0, PAD)
		for y in image.get_height():
			for x in image.get_width():
				var p := Vector2i(x, y) + offset
				if p.x < 0 or p.y < 0 or p.x >= canvas.get_width() or p.y >= canvas.get_height():
					continue
				var src := _shade(image.get_pixel(x, y), color)
				if src.a > 0.0:
					canvas.set_pixel(p.x, p.y, canvas.get_pixel(p.x, p.y).blend(src))
	draw_pilot(stamp, look, BODY, Vector2.ZERO, Vector2.ZERO, false, outfit)
	# Start at the top of the hair (or a crown), but never below the head.
	var top := PAD
	for y in PAD:
		for x in 32:
			if canvas.get_pixel(x, y).a > 0.0:
				top = mini(top, y)
	return canvas.get_region(Rect2i(0, top, 32, 32))


## The paint shader (scripts/paint.gdshader) for one pixel.
static func _shade(tex: Color, color: Color) -> Color:
	var grey := absf(tex.r - tex.g) < 0.01 and absf(tex.g - tex.b) < 0.01 and tex.r < 0.97
	var tinted := Vector3(color.r, color.g, color.b).distance_to(Vector3.ONE) > 0.01
	if grey and tinted:
		var t := clampf((tex.r - 92.0 / 255.0) / (145.0 / 255.0), 0.0, 1.0)
		var ramp := _ramp(color, t)
		return Color(ramp.r, ramp.g, ramp.b, tex.a * color.a)
	if tinted and tex.r < 0.97:
		return Color(tex.r, tex.g, tex.b, tex.a * color.a)
	return tex * color


static func _ramp(paint: Color, t: float) -> Color:
	var outline := (paint * 0.28).lerp(Color(0.13, 0.08, 0.2), 0.45)
	var shadow := (paint * 0.68).lerp(Color(0.25, 0.2, 0.45), 0.18)
	var light := paint.lerp(Color(1.0, 0.96, 0.85), 0.28)
	var highlight := paint.lerp(Color(1.0, 0.98, 0.92), 0.6)
	if t < 0.25:
		return outline.lerp(shadow, t / 0.25)
	if t < 0.5:
		return shadow.lerp(paint, (t - 0.25) / 0.25)
	if t < 0.75:
		return paint.lerp(light, (t - 0.5) / 0.25)
	return light.lerp(highlight, (t - 0.75) / 0.25)


static func _part(draw: Callable, name: String, at: Vector2, color: Color) -> void:
	var tex := texture(name)
	if tex:
		draw.call(tex, at, color)
