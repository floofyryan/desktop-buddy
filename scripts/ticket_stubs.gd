class_name TicketStubs
extends Control
## The Ticket stubs page on the Garage's Collection tab: a stub for every
## film you've seen at a drive-in (DriveIn.FILMS), pinned to a corkboard,
## with where you saw it, your buddy's stars and review. The films you
## haven't seen yet are "Coming soon" cards.

const COLUMNS := 3
const CELL := Vector2(250, 128)
const TOP := 84.0
const SIDE := 22.0
const CORK := Color("b08a5a")
const INK := Color("3a2030")
const COLOURS := [Color("f0c8d0"), Color("f8e8a8"), Color("c8e0f0"), Color("d0f0c8"), Color("f8d0a8"), Color("e0d0f0")]


func _ready() -> void:
	var rows := ceili(DriveIn.FILMS.size() / float(COLUMNS))
	custom_minimum_size = Vector2(SIDE * 2.0 + COLUMNS * CELL.x, TOP + rows * CELL.y + 16.0)
	if not GameState.film_seen.is_connected(_on_seen):
		GameState.film_seen.connect(_on_seen)
	visibility_changed.connect(queue_redraw)


func _on_seen(_film: Dictionary) -> void:
	queue_redraw()


func _cell(i: int) -> Rect2:
	return Rect2(Vector2(SIDE + (i % COLUMNS) * CELL.x, TOP + (i / COLUMNS) * CELL.y), CELL)


func _draw() -> void:
	var font: Font = UiTheme.FONT
	var bold: Font = UiTheme.FONT_BOLD
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Color("6a4228"))
	draw_rect(r.grow(-8), CORK)
	# Cork speckles.
	for i in 400:
		var at := Vector2(absi(hash(i * 3)) % int(size.x - 20) + 10, absi(hash(i * 7 + 1)) % int(size.y - 20) + 10)
		draw_rect(Rect2(at, Vector2(2, 2)), CORK.darkened(0.15 + (i % 3) * 0.08))
	var seen := DriveIn.FILMS.filter(func(film): return GameState.stubs.has(film.id)).size()
	draw_string(bold, Vector2(0, 46), "TICKET STUBS", HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, Color("fff6e0"))
	draw_string(font, Vector2(0, 66), "%d of %d films seen at the drive-in" % [seen, DriveIn.FILMS.size()],
			HORIZONTAL_ALIGNMENT_CENTER, size.x, 12, Color(1, 0.97, 0.9, 0.8))
	for i in DriveIn.FILMS.size():
		var film: Dictionary = DriveIn.FILMS[i]
		var cell := _cell(i)
		var got: bool = GameState.stubs.has(film.id)
		var tilt := ((absi(hash(film.id)) % 7) - 3) * 0.012
		var stub := Rect2(Vector2(-cell.size.x / 2.0 + 10.0, -cell.size.y / 2.0 + 10.0), cell.size - Vector2(20, 22))
		draw_set_transform(cell.get_center(), tilt, Vector2.ONE)
		if not got:
			draw_rect(stub, Color(1, 1, 1, 0.12))
			draw_rect(stub, Color(1, 1, 1, 0.3), false, 1.0)
			draw_string(bold, stub.position + Vector2(0, 46), "COMING SOON", HORIZONTAL_ALIGNMENT_CENTER, stub.size.x, 15,
					Color(1, 1, 1, 0.5))
			draw_string(font, stub.position + Vector2(0, 66), "Drive-ins open after dark", HORIZONTAL_ALIGNMENT_CENTER,
					stub.size.x, 10, Color(1, 1, 1, 0.4))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			continue
		var had: Dictionary = GameState.stubs[film.id]
		var paper: Color = COLOURS[i % COLOURS.size()]
		draw_rect(Rect2(stub.position + Vector2(3, 4), stub.size), Color(0, 0, 0, 0.25))
		draw_rect(stub, paper)
		# The perforated tear down the right side, and the notches.
		var tear := stub.end.x - 46.0
		for y in range(int(stub.position.y) + 4, int(stub.end.y) - 2, 6):
			draw_circle(Vector2(tear, y), 1.3, paper.darkened(0.3))
		for side in [stub.position.y, stub.end.y]:
			draw_circle(Vector2(tear, side), 5.0, CORK)
		draw_string(bold, Vector2(tear + 2, stub.position.y + 24), "ADMIT", HORIZONTAL_ALIGNMENT_CENTER, 44, 10, INK)
		draw_string(bold, Vector2(tear + 2, stub.position.y + 44), "ONE", HORIZONTAL_ALIGNMENT_CENTER, 44, 14, INK)
		draw_string(font, Vector2(tear + 2, stub.position.y + 62), "x%d" % had.times if had.times > 1 else "",
				HORIZONTAL_ALIGNMENT_CENTER, 44, 11, Color(INK, 0.6))
		var x := stub.position.x + 10.0
		var width := tear - x - 8.0
		draw_string(font, Vector2(x, stub.position.y + 16), "DRIVE-IN THEATRE" + (" · B&W" if film.mono else ""),
				HORIZONTAL_ALIGNMENT_LEFT, width, 9, Color(INK, 0.55))
		draw_string(bold, Vector2(x, stub.position.y + 34), film.title, HORIZONTAL_ALIGNMENT_LEFT, width, 13, INK)
		draw_string(font, Vector2(x, stub.position.y + 52), DriveIn.stars_text(film), HORIZONTAL_ALIGNMENT_LEFT, width, 13,
				Color("c8382a"))
		draw_string(font, Vector2(x, stub.position.y + 70), had.place, HORIZONTAL_ALIGNMENT_LEFT, width, 10, Color(INK, 0.75))
		draw_string(font, Vector2(x, stub.position.y + 84), Fmt.date_text(had.day), HORIZONTAL_ALIGNMENT_LEFT, width, 10,
				Color(INK, 0.55))
		# A pin.
		draw_circle(Vector2(stub.get_center().x - 20.0, stub.position.y + 2.0), 4.0, Color("c8382a"))
		draw_circle(Vector2(stub.get_center().x - 21.0, stub.position.y + 1.0), 1.5, Color(1, 1, 1, 0.6))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A seen film's review, under the mouse.
func _get_tooltip(at: Vector2) -> String:
	for i in DriveIn.FILMS.size():
		if _cell(i).has_point(at):
			var film: Dictionary = DriveIn.FILMS[i]
			return "%s: \"%s\"" % [film.title, film.review] if GameState.stubs.has(film.id) else ""
	return ""
