class_name KnickKnacks
extends Control
## The Knick-knacks cabinet on the Garage's Collection tab: everything you've
## bought at yard sales (YardSale.TRINKETS), on glass shelves, with where you
## found it. The ones you haven't found yet are shadows.

const COLUMNS := 4
const CELL := Vector2(190, 150)
const TOP := 92.0
const SIDE := 26.0
const PX := 5.0
const WOOD := Color("6a4228")
const BACK := Color("2e2a3a")
const GLASS := Color("cfe6f0")
const LABEL := Color("f2ead0")


func _ready() -> void:
	var rows := ceili(YardSale.TRINKETS.size() / float(COLUMNS))
	custom_minimum_size = Vector2(SIDE * 2.0 + COLUMNS * CELL.x, TOP + rows * CELL.y + 24.0)
	if not GameState.trinket_bought.is_connected(_on_bought):
		GameState.trinket_bought.connect(_on_bought)
	visibility_changed.connect(queue_redraw)


func _on_bought(_trinket: Dictionary) -> void:
	queue_redraw()


func _cell(i: int) -> Rect2:
	return Rect2(Vector2(SIDE + (i % COLUMNS) * CELL.x, TOP + (i / COLUMNS) * CELL.y), CELL)


func _draw() -> void:
	var font: Font = UiTheme.FONT
	var bold: Font = UiTheme.FONT_BOLD
	var r := Rect2(Vector2.ZERO, size)
	# The cabinet: a wooden case with a dark back and a carved top.
	draw_rect(r, WOOD.darkened(0.3))
	draw_rect(r.grow(-6), WOOD)
	var inside := Rect2(Vector2(SIDE - 8.0, TOP - 14.0), Vector2(size.x - (SIDE - 8.0) * 2.0, size.y - TOP - 2.0))
	draw_rect(inside, BACK)
	draw_rect(Rect2(inside.position, Vector2(inside.size.x, 6.0)), Color(0, 0, 0, 0.3))
	var found := YardSale.TRINKETS.filter(func(trinket): return GameState.trinkets.has(trinket.id)).size()
	draw_string(bold, Vector2(0, 44), "KNICK-KNACKS", HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, LABEL)
	draw_string(font, Vector2(0, 64), "%d of %d found at yard sales" % [found, YardSale.TRINKETS.size()],
			HORIZONTAL_ALIGNMENT_CENTER, size.x, 12, Color(LABEL, 0.7))
	for i in YardSale.TRINKETS.size():
		var trinket: Dictionary = YardSale.TRINKETS[i]
		var cell := _cell(i)
		var got: bool = GameState.trinkets.has(trinket.id)
		# A glass shelf under each row.
		var shelf_y := cell.position.y + 92.0
		if i % COLUMNS == 0:
			draw_rect(Rect2(inside.position.x, shelf_y, inside.size.x, 4.0), Color(GLASS, 0.55))
			draw_rect(Rect2(inside.position.x, shelf_y + 4.0, inside.size.x, 2.0), Color(0, 0, 0, 0.35))
		var art := YardSale.art_size(trinket) * PX
		var at := Vector2(cell.position.x + (cell.size.x - art.x) / 2.0, shelf_y - art.y).floor()
		if got:
			draw_rect(Rect2(at + Vector2(-2, art.y - 3.0), Vector2(art.x + 4.0, 3.0)), Color(0, 0, 0, 0.35))
			YardSale.draw_trinket(self, trinket, at, PX)
		else:
			YardSale.draw_trinket(self, trinket, at, PX, Color.WHITE, Color(1, 1, 1, 0.08))
		var width := cell.size.x - 12.0
		var x := cell.position.x + 6.0
		if not got:
			draw_string(font, Vector2(x, shelf_y + 24.0), "? ? ?", HORIZONTAL_ALIGNMENT_CENTER, width, 14, Color(LABEL, 0.35))
			continue
		var had: Dictionary = GameState.trinkets[trinket.id]
		draw_string(bold, Vector2(x, shelf_y + 22.0), trinket.name, HORIZONTAL_ALIGNMENT_CENTER, width, 14, LABEL)
		draw_string(font, Vector2(x, shelf_y + 38.0), had.place, HORIZONTAL_ALIGNMENT_CENTER, width, 10, Color(LABEL, 0.7))
		draw_string(font, Vector2(x, shelf_y + 52.0), "%s · %d Road Cash" % [Fmt.date_text(had.day), had.price],
				HORIZONTAL_ALIGNMENT_CENTER, width, 10, Color(LABEL, 0.5))


## The words for a knick-knack under the mouse: what it is and what it's about.
func _get_tooltip(at: Vector2) -> String:
	for i in YardSale.TRINKETS.size():
		if _cell(i).has_point(at):
			var trinket: Dictionary = YardSale.TRINKETS[i]
			return "%s: %s" % [trinket.name, trinket.about] if GameState.trinkets.has(trinket.id) else ""
	return ""
