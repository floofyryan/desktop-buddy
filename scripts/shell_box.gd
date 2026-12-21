class_name ShellBox
extends Control
## The Shell box page on the Garage's Collection tab: a wooden box with a
## compartment for every kind of shell (Seashells.SHELLS) lined with sand.
## The ones you've found sit in theirs, with where and how many; the rest
## are faint shapes. Hovering says a word about each, or where to look.

const COLUMNS := 6
const CELL := Vector2(138, 150)
const TOP := 84.0
const SIDE := 26.0
const WOOD := Color("9a6a3a")
const SAND := Color("eadcb4")
const INK := Color("3a2a1a")
## Page px per character of a shell's picture.
const PX := 7.0


func _ready() -> void:
	var rows := ceili(_ids().size() / float(COLUMNS))
	custom_minimum_size = Vector2(SIDE * 2.0 + COLUMNS * CELL.x, TOP + rows * CELL.y + 22.0)
	if not GameState.shell_found.is_connected(_on_found):
		GameState.shell_found.connect(_on_found)
	visibility_changed.connect(queue_redraw)


func _on_found(_id: String, _new: bool) -> void:
	queue_redraw()


func _ids() -> Array:
	return Seashells.SHELLS.keys()


func _cell(i: int) -> Rect2:
	return Rect2(Vector2(SIDE + (i % COLUMNS) * CELL.x, TOP + (i / COLUMNS) * CELL.y), CELL)


func _draw() -> void:
	var font: Font = UiTheme.FONT
	var bold: Font = UiTheme.FONT_BOLD
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, WOOD.darkened(0.35))
	draw_rect(r.grow(-6), WOOD)
	for i in 30:
		var y := 10.0 + i * (size.y - 20.0) / 30.0
		draw_line(Vector2(10, y), Vector2(size.x - 10, y + 2.0), WOOD.darkened(0.08), 1.0)
	var ids := _ids()
	var found := ids.filter(func(id): return GameState.shell_box.has(id)).size()
	draw_string(bold, Vector2(0, 46), "SHELL BOX", HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, Color("fff6e0"))
	draw_string(font, Vector2(0, 66), "%d of %d kinds found" % [found, ids.size()], HORIZONTAL_ALIGNMENT_CENTER,
			size.x, 12, Color(1, 0.97, 0.9, 0.85))
	var rows := ceili(ids.size() / float(COLUMNS))
	for i in rows * COLUMNS:
		var cell := _cell(i).grow(-5)
		# The compartment: sunk in, lined with sand.
		draw_rect(cell, WOOD.darkened(0.45))
		draw_rect(Rect2(cell.position + Vector2(3, 3), cell.size - Vector2(4, 4)), SAND)
		for n in 24:
			var at := cell.position + Vector2(6 + absi(hash(i * 31 + n)) % int(cell.size.x - 12),
					6 + absi(hash(i * 17 + n * 3)) % int(cell.size.y - 12))
			draw_rect(Rect2(at, Vector2(2, 2)), SAND.darkened(0.08 + (n % 3) * 0.05))
		if i >= ids.size():
			continue
		var id: String = ids[i]
		var shell: Dictionary = Seashells.SHELLS[id]
		var got: bool = GameState.shell_box.has(id)
		var foot := cell.position + Vector2(cell.size.x / 2.0, 78.0)
		if got:
			draw_rect(Rect2(foot + Vector2(-Seashells.art_size(id).x * PX * 0.45, -3), Vector2(
					Seashells.art_size(id).x * PX * 0.9, 5)), Color(0, 0, 0, 0.12))
			Seashells.draw(self, id, foot, PX)
		else:
			Seashells.draw(self, id, foot, PX, Color(0.55, 0.5, 0.4, 0.3))
		var title := "???"
		if got:
			title = shell.name.trim_prefix("a ").trim_prefix("an ")
			title = title[0].to_upper() + title.substr(1)
		draw_string(bold, Vector2(cell.position.x, cell.position.y + 104), title, HORIZONTAL_ALIGNMENT_CENTER,
				cell.size.x, 12, INK if got else Color(INK, 0.4))
		var line := ""
		if got:
			var had: Dictionary = GameState.shell_box[id]
			line = had.place + (" · x%d" % had.times if had.times > 1 else "")
		else:
			line = shell.where
		draw_string(font, Vector2(cell.position.x + 4, cell.position.y + 122), line, HORIZONTAL_ALIGNMENT_CENTER,
				cell.size.x - 8, 9, Color(INK, 0.7 if got else 0.45))
		if got and id == "junonia":
			draw_string(bold, Vector2(cell.position.x, cell.position.y + 20), "RARE!", HORIZONTAL_ALIGNMENT_CENTER,
					cell.size.x, 10, Color("c8382a"))


## A word about a shell you've found, or where to look for one you haven't.
func _get_tooltip(at: Vector2) -> String:
	var ids := _ids()
	for i in ids.size():
		if _cell(i).has_point(at):
			var shell: Dictionary = Seashells.SHELLS[ids[i]]
			if GameState.shell_box.has(ids[i]):
				return shell.fact
			return "Look for it: %s" % shell.where
	return ""
