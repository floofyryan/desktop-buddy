class_name Photo
extends Control
## A snapshot of the buddy on the road, framed like an instant photo with
## where and when it was taken written underneath. The buddy takes it (right
## click, Take a photo); it's saved as a PNG in Pictures/Desktop Buddy/Photos
## and listed in the Garage's Collection tab.

const ZOOM := 2
const BORDER := 22
const CAPTION := 78
const PAPER := Color("fbf6ea")
const INK := Color("3a2c46")
const FADED := Color("8a7b8f")
const KEPT := 200  ## photos remembered in the save (the files stay either way)

## The shot of the buddy window (transparent where there's nothing).
var shot: Image
var place := ""
var trip_name := ""
var day := ""
var at_hour := 12.0
## Your companion, posing in the bottom corner (Catalog.PETS kind; "" for none),
## its name and its friendship level (Companion.LEVELS).
var cameo_kind := ""
var cameo_name := ""
var cameo_level := 0
var _cameo_texture: Texture2D  # kept, so it isn't freed before it's drawn
## How big your companion is in the corner: photo px per pixel of its picture.
const CAMEO_ZOOM := 6.0
var _texture: ImageTexture


## The size of a photo of a `shot_size` shot.
static func size_for(shot_size: Vector2i) -> Vector2i:
	return Vector2i(shot_size.x * ZOOM + BORDER * 2, shot_size.y * ZOOM + BORDER + CAPTION)


## The sky behind the buddy at an hour: blue by day, orange at dusk, navy
## at night. [top, bottom].
static func sky(hour: float) -> Array:
	var light := Scenery.daylight(hour)
	var dark := Scenery.darkness(hour)
	var top := Color("7cc0ea").lerp(Color("1b1f45"), dark)
	var bottom := Color("d6eef7").lerp(Color("3a3566"), dark)
	# Sunrise and sunset warm the bottom of the sky.
	var warm := clampf(1.0 - absf(dark - 0.45) / 0.3, 0.0, 1.0)
	bottom = bottom.lerp(Color("f6a96b"), warm * 0.7)
	return [top * light.lerp(Color.WHITE, 0.5), bottom]


## The file name for a photo taken at `place` on `day` at `time` ("14-03").
static func file_name(where: String, on_day: String, time: String) -> String:
	var safe := where.replace("/", "-").replace("\\", "-").replace(":", "").replace("*", "").replace("?", "") \
			.replace("\"", "").replace("<", "").replace(">", "").replace("|", "")
	return "%s %s %s.png" % [safe if safe else "On the road", on_day, time]


## "2026-12-15" -> "Dec 15, 2026" (a photo keeps its year).
static func long_date(on_day: String) -> String:
	var text := Fmt.date_text(on_day)
	return text if text.contains(",") or on_day.length() != 10 else "%s, %s" % [text, on_day.left(4)]


## The line under the place: "Route 66 · Dec 15, 2026".
static func caption_line(trip: String, on_day: String) -> String:
	var parts := PackedStringArray()
	for part in [trip, long_date(on_day) if on_day else ""]:
		if part:
			parts.append(part)
	return " · ".join(parts)


## The folder photos are saved in.
static func folder() -> String:
	var pictures := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	return pictures.path_join("Desktop Buddy").path_join("Photos") if pictures \
			else ProjectSettings.globalize_path("user://photos")


func _ready() -> void:
	size = size_for(shot.get_size())
	_texture = ImageTexture.create_from_image(shot)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), PAPER)
	draw_rect(Rect2(Vector2.ZERO, size), Color(INK, 0.25), false, 2.0)
	var picture := Rect2(Vector2(BORDER, BORDER), Vector2(shot.get_size() * ZOOM))
	var colours := sky(at_hour)
	var sky_strip := PackedColorArray([colours[0], colours[0], colours[1], colours[1]])
	draw_polygon(PackedVector2Array([picture.position, Vector2(picture.end.x, picture.position.y), picture.end,
			Vector2(picture.position.x, picture.end.y)]), sky_strip)
	draw_texture_rect(_texture, picture, false)
	_draw_cameo(picture)
	draw_rect(picture, Color(INK, 0.5), false, 2.0)
	var font: Font = UiTheme.FONT_BOLD
	var line := Vector2(BORDER, picture.end.y + 34)
	draw_string(font, line, place, HORIZONTAL_ALIGNMENT_LEFT, size.x - BORDER * 2, 24, INK)
	var under := caption_line(trip_name, day)
	if cameo_name:
		under += " · with %s" % cameo_name
	draw_string(UiTheme.FONT, line + Vector2(0, 28), under, HORIZONTAL_ALIGNMENT_LEFT, size.x - BORDER * 2, 18, FADED)


## Your companion, close up to the camera in the bottom right of the
## picture and turned to look into it, wearing what it's earned.
func _draw_cameo(picture: Rect2) -> void:
	if cameo_kind == "":
		return
	if _cameo_texture == null:
		_cameo_texture = load("res://art/pets/%s_sit.png" % cameo_kind)
	var texture := _cameo_texture
	if texture == null:
		return
	var art := texture.get_size() * CAMEO_ZOOM
	var corner := Vector2(picture.end.x - 10.0, picture.end.y - art.y)
	draw_set_transform(corner, 0.0, Vector2(-1.0, 1.0))
	draw_texture_rect(texture, Rect2(Vector2.ZERO, art), false)
	Companion.draw_gear(self, cameo_kind, "sit", cameo_level, CAMEO_ZOOM)
	draw_set_transform(Vector2.ZERO)
