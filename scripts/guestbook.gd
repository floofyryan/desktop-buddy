class_name Guestbook
extends Control
## The Guestbook on the Garage's Collection tab: everyone you've given a
## lift (Hitchhikers.PEOPLE), each with where you took them and what they
## said. The ones you haven't met yet are shadows.

const COLUMNS := 2
const CELL := Vector2(380, 112)
const TOP := 88.0
const SIDE := 24.0
const COVER := Color("7a2e2a")
const PAPER := Color("f6eedb")
const INK := Color("2a2a4a")


func _ready() -> void:
	var rows := ceili(Hitchhikers.PEOPLE.size() / float(COLUMNS))
	custom_minimum_size = Vector2(SIDE * 2.0 + COLUMNS * CELL.x, TOP + rows * CELL.y + 20.0)
	if not GameState.rider_dropped.is_connected(_on_dropped):
		GameState.rider_dropped.connect(_on_dropped)
	visibility_changed.connect(queue_redraw)


func _on_dropped(_person: Dictionary, _stop: Dictionary, _feet: int) -> void:
	queue_redraw()


func _cell(i: int) -> Rect2:
	return Rect2(Vector2(SIDE + (i % COLUMNS) * CELL.x + 6.0, TOP + (i / COLUMNS) * CELL.y), CELL - Vector2(12, 10))


func _draw() -> void:
	var font: Font = UiTheme.FONT
	var bold: Font = UiTheme.FONT_BOLD
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, COVER.darkened(0.35))
	draw_rect(r.grow(-4), COVER)
	var paper := r.grow(-12)
	draw_rect(paper, PAPER)
	# The spine down the middle of the open book.
	var middle := size.x / 2.0
	draw_rect(Rect2(middle - 6.0, paper.position.y, 12.0, paper.size.y), Color(0, 0, 0, 0.06))
	draw_line(Vector2(middle, paper.position.y), Vector2(middle, paper.end.y), Color(0, 0, 0, 0.18), 1.0)
	var met := Hitchhikers.PEOPLE.filter(func(person): return GameState.guests.has(person.id)).size()
	draw_string(bold, Vector2(0, 50), "GUESTBOOK", HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, INK)
	draw_string(font, Vector2(0, 70), "%d of %d riders" % [met, Hitchhikers.PEOPLE.size()], HORIZONTAL_ALIGNMENT_CENTER,
			size.x, 12, Color(INK, 0.6))
	for i in Hitchhikers.PEOPLE.size():
		var person: Dictionary = Hitchhikers.PEOPLE[i]
		var cell := _cell(i)
		var got: bool = GameState.guests.has(person.id)
		draw_line(Vector2(cell.position.x, cell.end.y + 2.0), Vector2(cell.end.x, cell.end.y + 2.0), Color(INK, 0.15), 1.0)
		var at := cell.position + Vector2(4, 22)
		if got:
			Hitchhikers.draw(self, person, at, 4.0, false, 1.0)
		else:
			Hitchhikers.draw(self, person, at, 4.0, false, 1.0, Color.WHITE, Color(INK, 0.18))
		var x := cell.position.x + 60.0
		var width := cell.size.x - 62.0
		if not got:
			draw_string(font, Vector2(x, cell.position.y + 30), "? ? ?", HORIZONTAL_ALIGNMENT_LEFT, width, 16, Color(INK, 0.4))
			draw_string(font, Vector2(x, cell.position.y + 50), "Not met yet." + (" Only out after dark." if person.get("night", false) else ""),
					HORIZONTAL_ALIGNMENT_LEFT, width, 12, Color(INK, 0.4))
			continue
		var had: Dictionary = GameState.guests[person.id]
		draw_string(bold, Vector2(x, cell.position.y + 26), person.name, HORIZONTAL_ALIGNMENT_LEFT, width, 17, INK)
		draw_string(font, Vector2(x, cell.position.y + 44), person.about, HORIZONTAL_ALIGNMENT_LEFT, width, 11, Color(INK, 0.7))
		var ride := "Rode from %s to %s" % [had.from, had.to] if had.from != "" and had.to != "" else "Rode along"
		if had.times > 1:
			ride += " (%d rides)" % had.times
		draw_string(font, Vector2(x, cell.position.y + 62), ride, HORIZONTAL_ALIGNMENT_LEFT, width, 12, Color(INK, 0.85))
		# Their thanks, in "handwriting": a slanted line in blue ink.
		draw_set_transform(Vector2(x, cell.position.y + 84), 0.0, Vector2.ONE)
		draw_string(font, Vector2.ZERO, "\"%s\"" % person.thanks, HORIZONTAL_ALIGNMENT_LEFT, width, 12, Color("2a4aa8"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_string(font, Vector2(x, cell.position.y + 98), "First ride %s" % Fmt.date_text(had.day), HORIZONTAL_ALIGNMENT_LEFT,
				width, 10, Color(INK, 0.5))
