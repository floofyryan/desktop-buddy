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
	draw_rect(picture, Color(INK, 0.5), false, 2.0)
	var font: Font = UiTheme.FONT_BOLD
	var line := Vector2(BORDER, picture.end.y + 34)
	draw_string(font, line, place, HORIZONTAL_ALIGNMENT_LEFT, size.x - BORDER * 2, 24, INK)
	var under := caption_line(trip_name, day)
	draw_string(UiTheme.FONT, line + Vector2(0, 28), under, HORIZONTAL_ALIGNMENT_LEFT, size.x - BORDER * 2, 18, FADED)
