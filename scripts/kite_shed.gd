class_name KiteShed
extends Control
## The Kites page on the Garage's Collection tab: every kite (Kites.KITES)
## hung on the boards of a shed wall, the ones you have in their colours
## with where you caught them, the rest as outlines. Click one you have to
## fly it; the one your buddy flies has a tag.

const COLUMNS := 4
const CELL := Vector2(190, 168)
const TOP := 84.0
const SIDE := 22.0
const BOARD := Color("8a6a4a")
const INK := Color("fff6e0")
## How big a kite's drawn here: art px to page px.
const KITE_SCALE := 5.0


func _ready() -> void:
	var rows := ceili(Kites.KITES.size() / float(COLUMNS))
	custom_minimum_size = Vector2(SIDE * 2.0 + COLUMNS * CELL.x, TOP + rows * CELL.y + 16.0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	for sig in [GameState.kite_caught, GameState.kite_chosen]:
		if not sig.is_connected(_on_changed):
			sig.connect(_on_changed)
	visibility_changed.connect(queue_redraw)
	set_process(true)


func _on_changed(_id: String, _new := false) -> void:
	queue_redraw()


func _process(_delta: float) -> void:
	if is_visible_in_tree():
		queue_redraw()  # the tails flap


func _cell(i: int) -> Rect2:
	return Rect2(Vector2(SIDE + (i % COLUMNS) * CELL.x, TOP + (i / COLUMNS) * CELL.y), CELL)


func _draw() -> void:
	var font: Font = UiTheme.FONT
	var bold: Font = UiTheme.FONT_BOLD
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Color("4a3424"))
	# Boards, with the grain and nails.
	var board_h := 28.0
	var y := 8.0
	var row := 0
	while y < size.y - 8.0:
		var h := minf(board_h, size.y - 8.0 - y)
		var shade := BOARD.darkened(0.06 * (row % 3))
		draw_rect(Rect2(8, y, size.x - 16, h - 2), shade)
		draw_line(Vector2(8, y + h * 0.4), Vector2(size.x - 8, y + h * 0.45), shade.darkened(0.12), 1.0)
		y += board_h
		row += 1
	var have := Kites.KITES.filter(func(kite): return GameState.kites.has(kite.id)).size()
	draw_string(bold, Vector2(0, 46), "KITES", HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, INK)
	draw_string(font, Vector2(0, 66), "%d of %d kites" % [have, Kites.KITES.size()], HORIZONTAL_ALIGNMENT_CENTER,
			size.x, 12, Color(INK, 0.8))
	var time := Time.get_ticks_msec() / 1000.0
	for i in Kites.KITES.size():
		var kite: Dictionary = Kites.KITES[i]
		var cell := _cell(i)
		var got: bool = GameState.kites.has(kite.id)
		var middle := cell.position + Vector2(cell.size.x / 2.0, 46.0)
		# The nail it hangs from.
		draw_circle(middle + Vector2(0, -36), 3.0, Color("b8b0a0"))
		draw_line(middle + Vector2(0, -36), middle + Vector2(0, -28), Color(1, 1, 1, 0.5), 1.0)
		if got:
			Kites.draw(self, kite, middle, 0.0, time + i, -1.0, KITE_SCALE)
		else:
			_draw_outline(kite, middle)
		if got and GameState.kite == kite.id:
			var tag := Rect2(cell.position + Vector2(cell.size.x - 70, 8), Vector2(56, 18))
			draw_rect(tag, Color("f8e8a8"))
			draw_string(bold, tag.position + Vector2(0, 13), "FLYING" if GameState.kite_up else "PICKED",
					HORIZONTAL_ALIGNMENT_CENTER, tag.size.x, 10,
					Color("3a2030"))
		var name_y := cell.position.y + cell.size.y - 26.0
		draw_string(bold, Vector2(cell.position.x, name_y), kite.name if got else "???", HORIZONTAL_ALIGNMENT_CENTER,
				cell.size.x, 13, INK if got else Color(INK, 0.45))
		var where := ""
		if got:
			var had: Dictionary = GameState.kites[kite.id]
			where = "Caught near %s" % had.place if had.place != "" else "Your first kite"
		else:
			where = "Blowing loose somewhere"
		draw_string(font, Vector2(cell.position.x, name_y + 16), where, HORIZONTAL_ALIGNMENT_CENTER, cell.size.x, 10,
				Color(INK, 0.65 if got else 0.35))


## A kite you don't have yet: its shape, faint, by drawing it in shadow.
func _draw_outline(kite: Dictionary, middle: Vector2) -> void:
	var ghost := kite.duplicate()
	ghost.colors = ["2a1c12", "2a1c12"]
	ghost.tail = ""
	Kites.draw(self, ghost, middle, 0.0, 0.0, -1.0, KITE_SCALE, 0.45)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for i in Kites.KITES.size():
			var kite: Dictionary = Kites.KITES[i]
			if _cell(i).has_point(event.position) and GameState.kites.has(kite.id):
				if GameState.choose_kite(kite.id):
					Sfx.play("pick")
				accept_event()
				return


func _get_tooltip(at: Vector2) -> String:
	for i in Kites.KITES.size():
		var kite: Dictionary = Kites.KITES[i]
		if _cell(i).has_point(at):
			if not GameState.kites.has(kite.id):
				return "Catch one blowing by on a breezy day"
			if GameState.kite != kite.id:
				return "Click to fly the %s" % kite.name
			return "Up in the sky now" if GameState.kite_up else "Your buddy flies this one when the wind's up"
	return ""
