class_name CloudLog
extends Control
## The Cloud spotting log on the Garage's Collection tab: a page of sky with
## every shape in the clouds (Clouds.SHAPES), the ones you've spotted drawn
## in white with where you saw them first, the rest just faint outlines.

const COLUMNS := 4
const CELL := Vector2(190, 132)
const TOP := 84.0
const SIDE := 24.0
const PX := 5.0
const INK := Color("1a3a5a")


func _ready() -> void:
	var rows := ceili(Clouds.SHAPES.size() / float(COLUMNS))
	custom_minimum_size = Vector2(SIDE * 2.0 + COLUMNS * CELL.x, TOP + rows * CELL.y + 16.0)
	if not GameState.cloud_spotted.is_connected(_on_spotted):
		GameState.cloud_spotted.connect(_on_spotted)
	visibility_changed.connect(queue_redraw)


func _on_spotted(_id: String) -> void:
	queue_redraw()


func _cell(i: int) -> Rect2:
	return Rect2(Vector2(SIDE + (i % COLUMNS) * CELL.x, TOP + (i / COLUMNS) * CELL.y), CELL)


func _draw() -> void:
	var font: Font = UiTheme.FONT
	var bold: Font = UiTheme.FONT_BOLD
	# A sky, bluer at the top.
	var bands := 12
	for k in bands:
		draw_rect(Rect2(0, size.y * k / bands, size.x, size.y / bands + 1.0), Color("4a8ad0").lerp(Color("a8d4f4"), k / float(bands - 1)))
	draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.5), false, 3.0)
	var ids := Clouds.ids()
	var spotted := ids.filter(func(id): return GameState.cloud_shapes.has(id)).size()
	draw_string(bold, Vector2(0, 46), "CLOUD SPOTTING", HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, Color.WHITE)
	draw_string(font, Vector2(0, 66), "%d of %d shapes spotted" % [spotted, ids.size()], HORIZONTAL_ALIGNMENT_CENTER,
			size.x, 12, Color(1, 1, 1, 0.85))
	for i in ids.size():
		var id: String = ids[i]
		var shape: Dictionary = Clouds.SHAPES[id]
		var cell := _cell(i)
		var got: bool = GameState.cloud_shapes.has(id)
		var art := Clouds.art_size(shape.art) * PX
		var at := Vector2(cell.position.x + (cell.size.x - art.x) / 2.0, cell.position.y + 66.0 - art.y).floor()
		if got:
			Clouds.draw(self, shape.art, at, PX, 1.0)
		else:
			Clouds.draw(self, shape.art, at, PX, 0.18)
		var width := cell.size.x - 8.0
		var x := cell.position.x + 4.0
		if not got:
			draw_string(font, Vector2(x, cell.position.y + 90), "? ? ?", HORIZONTAL_ALIGNMENT_CENTER, width, 14, Color(1, 1, 1, 0.6))
			continue
		var had: Dictionary = GameState.cloud_shapes[id]
		var name := (shape.name as String).split(" ", true, 1)[1].capitalize()
		draw_string(bold, Vector2(x, cell.position.y + 88), name, HORIZONTAL_ALIGNMENT_CENTER, width, 14, INK)
		draw_string(font, Vector2(x, cell.position.y + 104), had.place, HORIZONTAL_ALIGNMENT_CENTER, width, 10, Color(INK, 0.8))
		draw_string(font, Vector2(x, cell.position.y + 118), Fmt.date_text(had.day) + (" · seen %d times" % had.times
				if had.times > 1 else ""), HORIZONTAL_ALIGNMENT_CENTER, width, 10, Color(INK, 0.6))
