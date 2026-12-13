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

## Each part: id -> name shown in the Garage.
const PARTS := {
	"hair": {short = "Short", buzz = "Buzz cut", spiky = "Spiky", mohawk = "Mohawk", sidepart = "Side part",
			curly = "Curly", afro = "Afro", bob = "Bob", long = "Long", ponytail = "Ponytail", buns = "Space buns",
			bald = "Bald"},
	"eyes": {dot = "Bright", big = "Big", round = "Round", wide = "Wide", happy = "Happy", sleepy = "Sleepy"},
	"brows": {normal = "Normal", thick = "Thick", arched = "Arched", serious = "Serious", none = "None"},
	"mouth": {smile = "Smile", grin = "Grin", open = "Open", smirk = "Smirk", neutral = "Neutral"},
	"beard": {none = "None", stubble = "Stubble", mustache = "Mustache", goatee = "Goatee", beard = "Full beard"},
	"glasses": {none = "None", round = "Round", square = "Square", shades = "Shades"},
}

const DEFAULT := {
	skin = 2, hair_color = 2, hair = "short", eyes = "dot", brows = "normal", mouth = "smile",
	beard = "none", glasses = "none", blush = true,
}

const BLINK := preload("res://art/pilot_blink.png")

static var _textures := {}


## The texture for art/look/<name>.png, or null if that part has none.
static func texture(name: String) -> Texture2D:
	if not _textures.has(name):
		var path := "res://art/look/%s.png" % name
		_textures[name] = load(path) if ResourceLoader.exists(path) else null
	return _textures[name]


static func skin_color(look: Dictionary) -> Color:
	return Color(SKIN_TONES[clampi(look.skin, 0, SKIN_TONES.size() - 1)])


static func hair_color(look: Dictionary) -> Color:
	return Color(HAIR_COLORS[clampi(look.hair_color, 0, HAIR_COLORS.size() - 1)])


## A look with anything missing or unknown replaced by the default.
static func cleaned(look) -> Dictionary:
	var out := DEFAULT.duplicate()
	if not look is Dictionary:
		return out
	for key in ["skin", "hair_color"]:
		if look.has(key):
			out[key] = int(look[key])
	for part in PARTS:
		if look.get(part) is String and PARTS[part].has(look[part]):
			out[part] = look[part]
	if look.has("blush"):
		out.blush = bool(look.blush)
	return out


static func random() -> Dictionary:
	var look := DEFAULT.duplicate()
	look.skin = randi() % SKIN_TONES.size()
	look.hair_color = randi() % HAIR_COLORS.size()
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
## breathing). outfit: {hat, suit, extra: Texture2D or null, extra_behind: bool}.
static func draw_pilot(draw: Callable, look: Dictionary, body: Texture2D, at: Vector2, worn: Vector2,
		blinking: bool, outfit: Dictionary) -> void:
	var skin := skin_color(look)
	var hair := hair_color(look)
	var white := Color.WHITE
	var style: String = look.hair
	var hat: Texture2D = outfit.get("hat")
	if outfit.get("extra") and outfit.get("extra_behind", false):
		draw.call(outfit.extra, worn, white)
	_part(draw, "hair_%s_back" % style, worn, hair)
	draw.call(body, at, skin)
	_part(draw, "glasses_%s_lens" % look.glasses, worn, white)
	if blinking:
		draw.call(BLINK, worn, white)
	else:
		_part(draw, "eyes_" + look.eyes, worn, white)
	_part(draw, "brows_" + look.brows, worn, white)
	_part(draw, "beard_" + look.beard, worn, hair)
	_part(draw, "mouth_" + look.mouth, worn, white)
	if look.blush:
		_part(draw, "blush", worn, white)
	if outfit.get("suit"):
		draw.call(outfit.suit, worn, white)
	_part(draw, "glasses_" + look.glasses, worn, white)
	if outfit.get("extra") and not outfit.get("extra_behind", false):
		draw.call(outfit.extra, worn, white)
	_part(draw, "hair_%s%s" % [style, "_hat" if hat else ""], worn, hair)
	if hat:
		draw.call(hat, worn, white)


static func _part(draw: Callable, name: String, at: Vector2, color: Color) -> void:
	var tex := texture(name)
	if tex:
		draw.call(tex, at, color)
