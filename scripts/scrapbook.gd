class_name Scrapbook
extends Control
## The Photos page as a scrapbook: an open album, two pages at a time, with
## your snapshots taped in by trip (oldest first, a new trip starting a new
## page under its name) and where and when written underneath each one.
## It opens on the newest page; turn the pages with the corner arrows, and
## click a photo to open it. Click under a photo to write a caption for it,
## and the souvenirs you picked up on each trip are stuck in as stickers in
## the bottom corners of its pages.

const WIDTH := 760.0
const HEIGHT := 496.0
const COVER := Color("6b4230")
const COVER_DARK := Color("4a2c20")
const PAPER := Color("fbf3e2")
const PAPER_EDGE := Color("e9dcc1")
const DOTS := Color(0.55, 0.45, 0.35, 0.16)
const INK := Color("3a2c46")
const INK_DIM := Color("7d6c77")
const TAPES := [Color(0.96, 0.62, 0.62, 0.72), Color(0.58, 0.8, 0.95, 0.72), Color(0.98, 0.84, 0.45, 0.75),
		Color(0.66, 0.88, 0.6, 0.72), Color(0.8, 0.68, 0.94, 0.72)]
const PER_PAGE := 2
const PHOTO_WIDTH := 262.0
const CACHE := 16  ## photo pictures kept loaded at once

var spread := 0  ## which two pages are open: pages spread * 2 and spread * 2 + 1
var _pages: Array = []  ## [{trip, first: bool, photos: [photo dicts]}]
var _built_for := ""
var _textures := {}  # file -> Texture2D, for the pages open now (and a few before)
var _hits: Array = []  ## [Rect2, file] of the photos drawn, for clicks and tooltips
var _hover := ""  ## "prev", "next", a photo's file, "caption:<file>" or "sticker:<id>" under the mouse
var _stickers := {}  ## page index -> souvenir ids stuck on it
var _sticker_art := {}  ## souvenir id -> its picture, scaled up crisp
var _editor: LineEdit  ## the caption being written, while it is
var _editing := ""  ## the file of the photo whose caption that is
## Which spread to open at (-1: the newest), and whether captions can be
## written (not on a copy drawn to save as a picture).
var open_at := -1
var editable := true

const STICKER := 48.0  ## a sticker's picture's size on the page
const CAPTION_FONT := 15


func _ready() -> void:
	custom_minimum_size = Vector2(WIDTH, HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tooltip_text = " "  # each part says its own (_get_tooltip)
	refresh()


## Lays the photos out in pages again if they've changed, opening the album
## at the newest page when a photo has been added.
func refresh() -> void:
	var newest: String = GameState.photos[-1].file if not GameState.photos.is_empty() else ""
	# Souvenirs found change the stickers, so they're in it too.
	var key := "%d %s %d" % [GameState.photos.size(), newest, GameState.souvenirs_found().size()]
	if key == _built_for:
		return
	_built_for = key
	_pages = pages_for(GameState.photos.filter(func(photo): return FileAccess.file_exists(photo.file)))
	_stickers = stickers_for(_pages, GameState.souvenirs_found())
	spread = clampi(open_at, 0, last_spread()) if open_at >= 0 else last_spread()
	queue_redraw()


## Which souvenirs go on which page: those picked up on each trip, in the
## order you pass them, two to a page across that trip's pages (the rest
## don't fit). Page index -> [souvenir id, ...].
static func stickers_for(pages: Array, found: Dictionary) -> Dictionary:
	var out := {}
	var by_trip := {}  # trip name -> its page indices
	for i in pages.size():
		if pages[i].get("title", false) or pages[i].trip == "":
			continue
		var list: Array = by_trip.get(pages[i].trip, [])
		list.append(i)
		by_trip[pages[i].trip] = list
	for trip in Route.TRIPS:
		if not by_trip.has(trip.name):
			continue
		var ids := []
		for mark in Souvenirs.marks(trip):
			if found.has(mark[1]) and not mark[1] in ids:
				ids.append(mark[1])
		var slots: Array = by_trip[trip.name]
		for k in mini(ids.size(), slots.size() * 2):
			var page: int = slots[k / 2]
			var on: Array = out.get(page, [])
			on.append(ids[k])
			out[page] = on
	return out


## The album's pages for `photos` (oldest first): the title page, then up to
## PER_PAGE photos a page, each trip starting a new page that has its name
## at the top (`first`).
static func pages_for(photos: Array) -> Array:
	var pages: Array = [{trip = "", first = false, photos = [], title = true}]
	var trip := ""
	for photo in photos:
		var name: String = photo.get("trip", "")
		var new_trip := name != trip or pages.size() == 1
		if new_trip or pages[-1].photos.size() >= PER_PAGE:
			pages.append({trip = name, first = new_trip, photos = []})
			trip = name
		pages[-1].photos.append(photo)
	return pages


## How many photos are in the album (those whose files are still there).
func photo_count() -> int:
	var count := 0
	for page in _pages:
		count += page.photos.size()
	return count


func last_spread() -> int:
	return maxi(0, (_pages.size() - 1) / 2)


func turn(by: int) -> void:
	_close_editor(true)
	var to := clampi(spread + by, 0, last_spread())
	if to != spread:
		spread = to
		Sfx.play("paper")
		queue_redraw()


func _page_rect(side: int) -> Rect2:
	return Rect2(22.0 + side * (WIDTH / 2.0 - 22.0), 18.0, WIDTH / 2.0 - 22.0, HEIGHT - 36.0)


func _arrow_rect(next: bool) -> Rect2:
	return Rect2(WIDTH - 74.0 if next else 30.0, HEIGHT - 52.0, 44.0, 30.0)


func _texture(file: String) -> Texture2D:
	if _textures.has(file):
		return _textures[file]
	if _textures.size() >= CACHE:
		_textures.clear()
	var image := Image.load_from_file(file)
	var texture: Texture2D = ImageTexture.create_from_image(image) if image else null
	_textures[file] = texture
	return texture


## A small fixed tilt for each photo, so they look stuck in by hand.
static func _tilt(file: String) -> float:
	return deg_to_rad(float(absi(hash(file)) % 7 - 3) * 0.8)


func _draw() -> void:
	_hits = []
	var font := UiTheme.FONT
	var bold := UiTheme.FONT_BOLD
	# The cover, and the pages lying open on it.
	draw_rect(Rect2(Vector2(4, 6), Vector2(WIDTH - 4, HEIGHT - 4)), Color(0, 0, 0, 0.25))
	draw_rect(Rect2(Vector2.ZERO, Vector2(WIDTH, HEIGHT)).grow(-2), COVER)
	draw_rect(Rect2(Vector2.ZERO, Vector2(WIDTH, HEIGHT)).grow(-2), COVER_DARK, false, 3.0)
	for corner in [Vector2(10, 10), Vector2(WIDTH - 10, 10), Vector2(10, HEIGHT - 10), Vector2(WIDTH - 10, HEIGHT - 10)]:
		draw_circle(corner, 4.0, Color("c9a45c"))
	for side in 2:
		var page := _page_rect(side)
		# The edges of the pages underneath, at the outer sides.
		for k in range(3, 0, -1):
			var x := page.position.x - k * 2.0 if side == 0 else page.end.x + k * 2.0 - 2.0
			draw_rect(Rect2(x, page.position.y + k, 2.0, page.size.y - k), PAPER_EDGE.darkened(0.06 * k))
		draw_rect(page.grow(2), PAPER_EDGE)
		draw_rect(page, PAPER)
		for y in range(int(page.position.y) + 16, int(page.end.y) - 8, 16):
			for x in range(int(page.position.x) + 14, int(page.end.x) - 8, 16):
				draw_rect(Rect2(x, y, 1.5, 1.5), DOTS)
		# Shade into the spine.
		for k in 10:
			var x := page.end.x - k - 1 if side == 0 else page.position.x + k
			draw_rect(Rect2(x, page.position.y, 1, page.size.y), Color(0.35, 0.22, 0.12, 0.13 * (1.0 - k / 10.0)))
	draw_line(Vector2(WIDTH / 2.0, 18), Vector2(WIDTH / 2.0, HEIGHT - 18), Color(0.3, 0.18, 0.1, 0.5), 2.0)
	if _pages.size() == 1:
		var page := _page_rect(1)
		var lines := ["No photos yet!", "", "Press Take a photo, or right-click", "your buddy on the road, and", "they'll be taped in here."]
		for i in lines.size():
			draw_string(bold if i == 0 else font, Vector2(page.position.x, page.position.y + 150 + i * 22), lines[i],
					HORIZONTAL_ALIGNMENT_CENTER, page.size.x, 20 if i == 0 else 15, INK if i == 0 else INK_DIM)
		_draw_camera(page.position + Vector2(page.size.x / 2.0, 100))
		_draw_title(_page_rect(0))
		return
	for side in 2:
		var index := spread * 2 + side
		if index < _pages.size():
			_draw_page(_pages[index], _page_rect(side), index)
		else:
			var page := _page_rect(side)
			draw_string(font, Vector2(page.position.x, page.position.y + page.size.y / 2.0), "to be continued...",
					HORIZONTAL_ALIGNMENT_CENTER, page.size.x, 16, Color(INK_DIM, 0.6))
	# Page numbers and the corner arrows.
	for side in 2:
		var index := spread * 2 + side
		if index > 0 and index < _pages.size():
			var page := _page_rect(side)
			draw_string(font, Vector2(page.position.x, page.end.y - 12), str(index), HORIZONTAL_ALIGNMENT_CENTER,
					page.size.x, 13, INK_DIM)
	for next in [false, true]:
		var can := spread < last_spread() if next else spread > 0
		if not can:
			continue
		var box := _arrow_rect(next)
		var hot := _hover == ("next" if next else "prev")
		draw_rect(box, Color(INK, 0.16 if hot else 0.08))
		draw_string(bold, Vector2(box.position.x, box.position.y + 22), "›" if next else "‹", HORIZONTAL_ALIGNMENT_CENTER,
				box.size.x, 26, INK if hot else INK_DIM)


func _draw_page(page: Dictionary, area: Rect2, index: int) -> void:
	if page.get("title", false):
		_draw_title(area)
		return
	var font := UiTheme.FONT
	var bold := UiTheme.FONT_BOLD
	var y := area.position.y + 16.0
	var trip: String = page.trip if page.trip != "" else "On the road"
	var color: Color = TAPES[absi(hash(trip)) % TAPES.size()]
	if page.first:
		draw_string(bold, Vector2(area.position.x, y + 20), trip, HORIZONTAL_ALIGNMENT_CENTER, area.size.x, 21, INK)
		var width := minf(bold.get_string_size(trip, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x, area.size.x - 40.0)
		var x0 := area.position.x + (area.size.x - width) / 2.0
		var squiggle := PackedVector2Array()
		for k in 25:
			squiggle.append(Vector2(x0 + width * k / 24.0, y + 29 + sin(k * 1.3) * 1.5))
		draw_polyline(squiggle, Color(color, 1.0).darkened(0.15), 2.0)
		y += 40.0
	else:
		draw_string(font, Vector2(area.position.x, y + 12), trip + " (cont.)", HORIZONTAL_ALIGNMENT_CENTER, area.size.x, 13,
				INK_DIM)
		y += 22.0
	for photo in page.photos:
		var texture := _texture(photo.file)
		if texture == null:
			continue
		var size := Vector2(PHOTO_WIDTH, PHOTO_WIDTH * texture.get_height() / texture.get_width())
		var center := Vector2(area.position.x + area.size.x / 2.0, y + size.y / 2.0 + 8.0)
		var angle := _tilt(photo.file)
		var hot: bool = _hover == photo.file
		# The photo, tilted, on a soft shadow, lifted a little under the mouse.
		draw_set_transform(center + (Vector2(0, -2) if hot else Vector2.ZERO), angle, Vector2.ONE)
		var rect := Rect2(-size / 2.0, size)
		draw_rect(Rect2(rect.position + Vector2(3, 4), rect.size).grow(1.0), Color(0, 0, 0, 0.22 if hot else 0.15))
		draw_texture_rect(texture, rect, false)
		# Two strips of washi tape over the top corners.
		for corner in [-1.0, 1.0]:
			draw_set_transform(center + Vector2(corner * (size.x / 2.0 - 6.0), -size.y / 2.0 + 2.0).rotated(angle),
					angle + corner * 0.7, Vector2.ONE)
			draw_rect(Rect2(-16, -6, 32, 12), color)
			for k in 4:
				draw_rect(Rect2(-16 + k * 9, -6, 4, 12), Color(1, 1, 1, 0.14))
		draw_set_transform_matrix(Transform2D.IDENTITY)
		_hits.append([Rect2(center - size / 2.0, size), photo.file])
		y += size.y + 18.0
		# Your caption, if you've written one, then where and when.
		var caption: String = photo.get("caption", "")
		var caption_box := Rect2(area.position.x + 24, y - 10, area.size.x - 48, 20)
		if _editing != photo.file:
			if caption != "":
				draw_string(bold, Vector2(area.position.x + 10, y + 6), caption, HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 20,
						CAPTION_FONT, INK)
			elif editable and (_hover == photo.file or _hover == "caption:" + photo.file):
				draw_string(font, Vector2(area.position.x + 10, y + 6), "+ write a caption", HORIZONTAL_ALIGNMENT_CENTER,
						area.size.x - 20, 13, Color(INK_DIM, 0.75))
		if editable:
			_hits.append([caption_box, "caption:" + photo.file])
		var day: String = Fmt.date_text(photo.day) if photo.get("day", "") != "" else ""
		var line: String = photo.place + (" · " + day if day != "" else "")
		draw_string(font, Vector2(area.position.x + 10, y + 22), line, HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 20, 12, INK_DIM)
		y += 36.0
	for k in _stickers.get(index, []).size():
		_draw_sticker(_stickers[index][k], area, k)
	if index == _pages.size() - 1 and page.photos.size() < PER_PAGE and y < area.end.y - 120:
		draw_string(font, Vector2(area.position.x, y + 40), "(room for your next photo)", HORIZONTAL_ALIGNMENT_CENTER,
				area.size.x, 13, Color(INK_DIM, 0.7))


## A souvenir stuck on as a sticker in a bottom corner of the page (`slot`
## 0 left, 1 right), with a white border and a little tilt.
func _draw_sticker(id: String, area: Rect2, slot: int) -> void:
	var art := _sticker_texture(id)
	if art == null:
		return
	var center := Vector2(area.position.x + 34.0 if slot == 0 else area.end.x - 34.0, area.end.y - 84.0)
	var angle := deg_to_rad(float(absi(hash(id)) % 21) - 10.0)
	draw_set_transform(center + (Vector2(0, -2) if _hover == "sticker:" + id else Vector2.ZERO), angle, Vector2.ONE)
	var size := art.get_size()
	draw_texture_rect(art, Rect2(-size / 2.0 + Vector2(1, 2), size), false, Color(0, 0, 0, 0.18))
	draw_texture_rect(art, Rect2(-size / 2.0, size), false)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_hits.append([Rect2(center - Vector2(STICKER, STICKER) / 2.0, Vector2(STICKER, STICKER)), "sticker:" + id])


## A souvenir's picture scaled up with sharp pixels (the album draws
## smooth), cut out with a white border like a sticker.
func _sticker_texture(id: String) -> Texture2D:
	if _sticker_art.has(id):
		return _sticker_art[id]
	var source := Souvenirs.texture(id)
	var image: Image = source.get_image() if source else null
	if image == null:
		_sticker_art[id] = null
		return null
	image = image.duplicate()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	image.resize(int(STICKER), int(STICKER), Image.INTERPOLATE_NEAREST)
	const BORDER := 3
	var out := Image.create(int(STICKER) + BORDER * 2, int(STICKER) + BORDER * 2, false, Image.FORMAT_RGBA8)
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a < 0.6:
				continue
			for dy in range(-BORDER, BORDER + 1):
				for dx in range(-BORDER, BORDER + 1):
					if dx * dx + dy * dy <= BORDER * BORDER + 1:
						out.set_pixel(x + BORDER + dx, y + BORDER + dy, Color.WHITE)
	for y in image.get_height():
		for x in image.get_width():
			var pixel := image.get_pixel(x, y)
			if pixel.a >= 0.6:
				out.set_pixel(x + BORDER, y + BORDER, Color(pixel, 1.0))
	_sticker_art[id] = ImageTexture.create_from_image(out)
	return _sticker_art[id]


## Opens a box over the caption line to write in.
func _edit_caption(file: String) -> void:
	var box := Rect2()
	for hit in _hits:
		if hit[1] == "caption:" + file:
			box = hit[0]
	var photo: Dictionary = {}
	for each in GameState.photos:
		if each.file == file:
			photo = each
	if box.size == Vector2.ZERO or photo.is_empty():
		return
	_close_editor(true)
	_editing = file
	_editor = LineEdit.new()
	_editor.text = photo.get("caption", "")
	_editor.placeholder_text = "Write a caption…"
	_editor.max_length = GameState.CAPTION_LENGTH
	_editor.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_editor.position = box.position + Vector2(0, -4)
	_editor.size = Vector2(box.size.x, 28)
	_editor.text_submitted.connect(func(_text): _close_editor(true))
	_editor.focus_exited.connect(func(): _close_editor(true))
	_editor.gui_input.connect(func(event):
		if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
			_close_editor(false)
			accept_event())
	add_child(_editor)
	_editor.grab_focus()
	_editor.select_all()
	queue_redraw()


## Closes the caption box, keeping what was written (`keep`) or not.
func _close_editor(keep: bool) -> void:
	if _editor == null:
		return
	var editor := _editor
	_editor = null
	if keep:
		GameState.set_photo_caption(_editing, editor.text)
		Sfx.play("paper")
	_editing = ""
	editor.queue_free()
	queue_redraw()


## The album's title page, with a little road winding down it.
func _draw_title(area: Rect2) -> void:
	var middle := area.position.x + area.size.x / 2.0
	draw_string(UiTheme.FONT_BOLD, Vector2(area.position.x, area.position.y + 120), "Road Trip", HORIZONTAL_ALIGNMENT_CENTER,
			area.size.x, 30, INK)
	draw_string(UiTheme.FONT_BOLD, Vector2(area.position.x, area.position.y + 158), "Scrapbook", HORIZONTAL_ALIGNMENT_CENTER,
			area.size.x, 30, INK)
	var road := PackedVector2Array()
	for k in 21:
		road.append(Vector2(middle + sin(k * 0.45) * 40.0, area.position.y + 200 + k * 9.0))
	draw_polyline(road, Color("8a7b6f"), 14.0)
	for k in range(0, 20, 3):
		draw_line(road[k], road[k + 1], Color("f2c94c"), 2.0)
	for k in 3:
		var tape: Color = TAPES[k]
		draw_rect(Rect2(middle - 70 + k * 48, area.position.y + 60, 40, 10), tape)


## A little camera doodle for the empty album.
func _draw_camera(at: Vector2) -> void:
	draw_rect(Rect2(at + Vector2(-34, -20), Vector2(68, 44)), INK, false, 2.5)
	draw_rect(Rect2(at + Vector2(-14, -28), Vector2(26, 8)), INK, false, 2.5)
	draw_arc(at + Vector2(0, 2), 14.0, 0, TAU, 28, INK, 2.5)
	draw_arc(at + Vector2(0, 2), 7.0, 0, TAU, 20, Color(INK, 0.5), 2.0)
	draw_circle(at + Vector2(24, -12), 2.5, Color("e85d5d"))


func _part_at(at: Vector2) -> String:
	for next in [false, true]:
		var can := spread < last_spread() if next else spread > 0
		if can and _arrow_rect(next).grow(4).has_point(at):
			return "next" if next else "prev"
	for hit in _hits:
		if hit[0].has_point(at):
			return hit[1]
	return ""


func _get_tooltip(at: Vector2) -> String:
	match _part_at(at):
		"":
			return ""
		"prev":
			return "Turn back a page"
		"next":
			return "Turn to the next page"
		var part:
			if part.begins_with("caption:"):
				return "Click to write a caption"
			if part.begins_with("sticker:"):
				var souvenir := Souvenirs.find(part.trim_prefix("sticker:"))
				return "%s, from %s" % [souvenir.get("name", ""), souvenir.get("place", "")]
			return "Open this photo"


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var part := _part_at(event.position)
		if part != _hover:
			_hover = part
			mouse_default_cursor_shape = Control.CURSOR_ARROW if part == "" else Control.CURSOR_POINTING_HAND
			queue_redraw()
	elif event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				var part := _part_at(event.position)
				if part == "prev":
					turn(-1)
				elif part == "next":
					turn(1)
				elif part.begins_with("caption:"):
					_edit_caption(part.trim_prefix("caption:"))
				elif part.begins_with("sticker:"):
					pass
				elif part != "":
					OS.shell_open(part)
				accept_event()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _hover != "":
		_hover = ""
		queue_redraw()
