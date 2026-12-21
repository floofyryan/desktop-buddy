class_name FieldGuide
extends Control
## The field guide on the Garage's Collection tab: a ranger's notebook with
## a page square for every animal (Wildlife.KINDS). The ones you've logged
## are drawn in their colours with the day you saw them; the rest are
## shadows with where to look. Hover over one to read about it.

const COLUMNS := 4
const CELL := Vector2(176, 112)
const TOP := 88.0
const SIDE := 24.0
const COVER := Color("3f5a34")
const PAPER := Color("f3ecd6")
const RULE := Color(0.45, 0.6, 0.75, 0.35)
const INK := Color("2e3a26")
const SHADOW := Color(0.2, 0.26, 0.16, 0.5)


func _ready() -> void:
	var rows := ceili(Wildlife.KINDS.size() / float(COLUMNS))
	custom_minimum_size = Vector2(SIDE * 2.0 + COLUMNS * CELL.x, TOP + rows * CELL.y + 20.0)
	tooltip_text = " "  # each animal gives its own (_get_tooltip)
	if not GameState.critter_seen.is_connected(_on_seen):
		GameState.critter_seen.connect(_on_seen)
	visibility_changed.connect(queue_redraw)


func _on_seen(_kind: Dictionary) -> void:
	queue_redraw()


func _cell(i: int) -> Rect2:
	return Rect2(Vector2(SIDE + (i % COLUMNS) * CELL.x + 4.0, TOP + (i / COLUMNS) * CELL.y), CELL - Vector2(8, 10))


func _get_tooltip(at: Vector2) -> String:
	for i in Wildlife.KINDS.size():
		if _cell(i).has_point(at):
			var kind: Dictionary = Wildlife.KINDS[i]
			var rarity: String = Wildlife.RARITY_NAME[kind.rarity].to_lower()
			if not GameState.critters.has(kind.id):
				return "Not seen yet (%s%s). Look along %s." % [rarity, ", out after dark" if kind.get("night", false) else "",
						Wildlife.where(kind)]
			return "%s (%s)\n%s\nFirst seen on %s." % [kind.name, rarity, kind.about, Fmt.date_text(GameState.critters[kind.id])]
	return ""


func _draw() -> void:
	var font: Font = UiTheme.FONT
	var bold: Font = UiTheme.FONT_BOLD
	var r := Rect2(Vector2.ZERO, size)
	# A canvas cover, with the notebook's paper inside.
	draw_rect(r, COVER.darkened(0.35))
	draw_rect(r.grow(-4), COVER)
	var paper := r.grow(-12)
	draw_rect(paper, PAPER)
	var y := paper.position.y + 22.0
	while y < paper.end.y:
		draw_line(Vector2(paper.position.x, y), Vector2(paper.end.x, y), RULE, 1.0)
		y += 22.0
	draw_line(Vector2(paper.position.x + 14.0, paper.position.y), Vector2(paper.position.x + 14.0, paper.end.y),
			Color(0.8, 0.35, 0.35, 0.4), 1.0)
	var seen := Wildlife.KINDS.filter(func(kind): return GameState.critters.has(kind.id)).size()
	# A label on the cover, like a park sign.
	var sign := Rect2(size.x / 2.0 - 160.0, 22.0, 320.0, 50.0)
	draw_rect(sign.grow(3), Color("6a4a2a"))
	draw_rect(sign, Color("8a5e34"))
	draw_rect(Rect2(sign.position, Vector2(sign.size.x, 3)), Color("a87a4a"))
	draw_string(bold, Vector2(sign.position.x, sign.position.y + 28), "FIELD GUIDE", HORIZONTAL_ALIGNMENT_CENTER,
			sign.size.x, 21, Color("f2e6c0"))
	draw_string(font, Vector2(sign.position.x, sign.position.y + 44), "%d of %d animals seen" % [seen, Wildlife.KINDS.size()],
			HORIZONTAL_ALIGNMENT_CENTER, sign.size.x, 12, Color("e8d8a8"))
	for i in Wildlife.KINDS.size():
		var kind: Dictionary = Wildlife.KINDS[i]
		var cell := _cell(i)
		var got: bool = GameState.critters.has(kind.id)
		# A taped-in snapshot square.
		var snap := Rect2(cell.position + Vector2((cell.size.x - 92.0) / 2.0, 4.0), Vector2(92, 62))
		draw_rect(snap.grow(3), Color(1, 1, 1, 0.9) if got else Color(INK, 0.12))
		draw_rect(snap, Color("cfe0c0") if got else Color(INK, 0.08))
		if got:
			draw_rect(Rect2(snap.position + Vector2(0, snap.size.y * 0.72), Vector2(snap.size.x, snap.size.y * 0.28)),
					Color("a8c088"))
			draw_rect(Rect2(snap.position + Vector2(snap.size.x / 2.0 - 14.0, -7.0), Vector2(28, 9)), Color(0.95, 0.9, 0.6, 0.7))
		var art := Wildlife.art_size(kind) / Wildlife.PX
		var px := floorf(minf(80.0 / art.x, 52.0 / art.y))
		var at := (snap.position + Vector2((snap.size.x - art.x * px) / 2.0, snap.size.y - 5.0 - art.y * px)).round()
		if got:
			Wildlife.draw(self, kind, at, px)
		else:
			Wildlife.draw(self, kind, at, px, 1.0, Color.WHITE, Color(INK, 0.35))
		var text_y := snap.end.y + 18.0
		draw_string(bold if got else font, Vector2(cell.position.x, text_y), kind.name if got else "? ? ?",
				HORIZONTAL_ALIGNMENT_CENTER, cell.size.x, 14, INK if got else Color(INK, 0.5))
		var line: String = Fmt.date_text(GameState.critters[kind.id]) if got else Wildlife.RARITY_NAME[kind.rarity]
		if not got and kind.get("night", false):
			line += " · at night"
		draw_string(font, Vector2(cell.position.x, text_y + 15.0), line, HORIZONTAL_ALIGNMENT_CENTER, cell.size.x, 11,
				Color(INK, 0.7 if got else 0.45))
		if kind.rarity in ["rare", "legendary"]:
			var colour := Color("b8862a") if got else Color(INK, 0.3)
			_draw_star(snap.position + Vector2(snap.size.x + 9.0, 6.0), 5.0, colour)
			if kind.rarity == "legendary":
				_draw_star(snap.position + Vector2(snap.size.x + 9.0, 19.0), 5.0, colour)


func _draw_star(at: Vector2, radius: float, colour: Color) -> void:
	var points := PackedVector2Array()
	for i in 10:
		var r := radius if i % 2 == 0 else radius * 0.45
		points.append(at + Vector2.from_angle(-PI / 2.0 + TAU * i / 10.0) * r)
	draw_colored_polygon(points, colour)
