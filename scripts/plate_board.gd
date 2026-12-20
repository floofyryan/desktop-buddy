class_name PlateBoard
extends Control
## The plate board on the Garage's Collection tab: a pegboard with a spot
## for every licence plate (Plates.PLATES). The ones you've spotted hang on
## it; the rest are chalk outlines with the place's name. Hover over one to
## read about it.

const COLUMNS := 6
const CELL := Vector2(128, 78)
const PLATE := Vector2(112, 56)
const TOP := 84.0
const SIDE := 22.0
const BOARD := Color("8a6a4a")
const HOLE := Color("4a3626")
const FRAME := Color("3e3e46")
const CHALK := Color(0.95, 0.93, 0.88, 0.45)


func _ready() -> void:
	var rows := ceili(Plates.PLATES.size() / float(COLUMNS))
	custom_minimum_size = Vector2(SIDE * 2.0 + COLUMNS * CELL.x, TOP + rows * CELL.y + 20.0)
	tooltip_text = " "  # each plate gives its own (_get_tooltip)
	if not GameState.plate_spotted.is_connected(_on_spotted):
		GameState.plate_spotted.connect(_on_spotted)
	visibility_changed.connect(queue_redraw)


func _on_spotted(_plate: Dictionary, _first: bool) -> void:
	queue_redraw()


func _cell(i: int) -> Rect2:
	return Rect2(Vector2(SIDE + (i % COLUMNS) * CELL.x + (CELL.x - PLATE.x) / 2.0, TOP + (i / COLUMNS) * CELL.y + 10.0), PLATE)


func _get_tooltip(at: Vector2) -> String:
	for i in Plates.PLATES.size():
		if _cell(i).has_point(at):
			var plate := Plates.find(Plates.PLATES[i][0])
			if not GameState.plates.has(plate.code):
				return "%s: not spotted yet.\nWatch for a glinting plate on the cars coming the other way." % plate.name
			var had: Dictionary = GameState.plates[plate.code]
			return "%s, \"%s\"\nFirst spotted on %s%s." % [plate.name, plate.nickname, Fmt.date_text(had.day),
					"" if had.times < 2 else ", %d times in all" % had.times]
	return ""


func _draw() -> void:
	var font: Font = UiTheme.FONT
	var bold: Font = UiTheme.FONT_BOLD
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, FRAME.darkened(0.3))
	draw_rect(r.grow(-4), FRAME)
	var board := r.grow(-12)
	draw_rect(board, BOARD)
	# Pegboard holes.
	var y := board.position.y + 9.0
	while y < board.end.y - 4.0:
		var x := board.position.x + 9.0
		while x < board.end.x - 4.0:
			draw_circle(Vector2(x, y), 1.6, HOLE)
			x += 18.0
		y += 18.0
	var got := GameState.plates.size()
	# A sign for the title, like a plate itself.
	var sign := Rect2(size.x / 2.0 - 160.0, 22.0, 320.0, 46.0)
	draw_rect(sign.grow(3), Color("1f3d7a"))
	draw_rect(sign, Color("f6f6f4"))
	draw_string(bold, Vector2(sign.position.x, sign.position.y + 27), "PLATES SPOTTED", HORIZONTAL_ALIGNMENT_CENTER,
			sign.size.x, 21, Color("1f3d7a"))
	draw_string(font, Vector2(sign.position.x, sign.position.y + 41), "%d of %d" % [got, Plates.PLATES.size()],
			HORIZONTAL_ALIGNMENT_CENTER, sign.size.x, 12, Color("8a1a2a"))
	for i in Plates.PLATES.size():
		var code: String = Plates.PLATES[i][0]
		var cell := _cell(i)
		if GameState.plates.has(code):
			# Hung on two pegs.
			for x in [cell.size.x * 0.22, cell.size.x * 0.78]:
				draw_circle(cell.position + Vector2(x, cell.size.y * 0.2 - 3.0), 2.2, Color("c8c8d0"))
			Plates.draw_plate(self, code, cell.position, cell.size, Plates.number(code))
		else:
			draw_rect(cell, Color(0, 0, 0, 0.08))
			draw_dashed_line(cell.position, Vector2(cell.end.x, cell.position.y), CHALK, 1.0, 4.0)
			draw_dashed_line(Vector2(cell.end.x, cell.position.y), cell.end, CHALK, 1.0, 4.0)
			draw_dashed_line(cell.end, Vector2(cell.position.x, cell.end.y), CHALK, 1.0, 4.0)
			draw_dashed_line(Vector2(cell.position.x, cell.end.y), cell.position, CHALK, 1.0, 4.0)
			draw_string(font, Vector2(cell.position.x, cell.get_center().y + 5.0), Plates.PLATES[i][1],
					HORIZONTAL_ALIGNMENT_CENTER, cell.size.x, 13, CHALK)
