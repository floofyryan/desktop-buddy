class_name FishLog
extends Control
## The Fish log on the Garage's Collection tab: a pine board in a lodge
## frame with every kind of fish (Fishing.FISH) mounted on it. The ones
## you've caught are in their colours with the biggest you've had; the rest
## are dark shapes with where to find them. Hover over one to read about it.

const COLUMNS := 3
const CELL := Vector2(240, 74)
const TOP := 84.0
const SIDE := 22.0
const FISH_PX := 4.0
const BOARD := Color("c99a62")
const BOARD_DARK := Color("a87a46")
const FRAME := Color("5a3a22")
const INK := Color("3a2614")
const SHADOW := Color(0.24, 0.16, 0.08, 0.55)


func _ready() -> void:
	var rows := ceili(Fishing.FISH.size() / float(COLUMNS))
	custom_minimum_size = Vector2(SIDE * 2.0 + COLUMNS * CELL.x, TOP + rows * CELL.y + 22.0)
	tooltip_text = " "  # each fish gives its own (_get_tooltip)
	if not GameState.fish_landed.is_connected(_on_landed):
		GameState.fish_landed.connect(_on_landed)
	visibility_changed.connect(queue_redraw)


func _on_landed(_fish: Dictionary, _inches: int, _first: bool, _record: bool) -> void:
	queue_redraw()


func _cell(i: int) -> Rect2:
	return Rect2(Vector2(SIDE + (i % COLUMNS) * CELL.x, TOP + (i / COLUMNS) * CELL.y), CELL - Vector2(10, 8))


## Where a fish lives, in words: the waters of its first few regions.
static func where(fish: Dictionary) -> String:
	var waters := []
	for region in fish.regions:
		var water := Fishing.water(region)
		if water and water not in waters:
			waters.append(water)
	var shown := waters.slice(0, 3)
	return ", ".join(shown) + (" and more" if waters.size() > 3 else "")


func _get_tooltip(at: Vector2) -> String:
	var all := Fishing.all()
	for i in all.size():
		if _cell(i).has_point(at):
			var fish: Dictionary = all[i]
			if not GameState.fish_caught.has(fish.id):
				return "Not caught yet (%s). Try %s." % [Fishing.RARITY_NAME[fish.rarity].to_lower(), where(fish)]
			var had: Dictionary = GameState.fish_caught[fish.id]
			return "%s (%s)\n%s\nFirst caught on %s. Biggest: %d inches%s." % [fish.name,
					Fishing.RARITY_NAME[fish.rarity].to_lower(), fish.about, Fmt.date_text(had.day), had.best,
					"" if had.times < 2 else ", %d caught in all" % had.times]
	return ""


func _draw() -> void:
	var font: Font = UiTheme.FONT
	var bold: Font = UiTheme.FONT_BOLD
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, FRAME.darkened(0.3))
	draw_rect(r.grow(-4), FRAME)
	var board := r.grow(-12)
	draw_rect(board, BOARD)
	# Planks, with their grain.
	var plank := 38.0
	var y := board.position.y
	var k := 0
	while y < board.end.y:
		var h := minf(plank, board.end.y - y)
		if k % 2 == 1:
			draw_rect(Rect2(board.position.x, y, board.size.x, h), BOARD_DARK.lerp(BOARD, 0.6))
		draw_line(Vector2(board.position.x, y), Vector2(board.end.x, y), BOARD_DARK.darkened(0.2), 1.0)
		for g in 3:
			var gy := y + 8.0 + g * 11.0
			if gy < y + h:
				draw_line(Vector2(board.position.x + fmod(k * 97.0 + g * 41.0, 120.0), gy),
						Vector2(board.end.x - fmod(k * 53.0 + g * 29.0, 140.0), gy), Color(BOARD_DARK, 0.35), 1.0)
		y += plank
		k += 1
	var all := Fishing.all()
	var caught := all.filter(func(fish): return GameState.fish_caught.has(fish.id)).size()
	# A brass plate for the title.
	var plate := Rect2(size.x / 2.0 - 150.0, 22.0, 300.0, 44.0)
	draw_rect(plate.grow(2), Color("6a5020"))
	draw_rect(plate, Color("d8b04a"))
	draw_rect(Rect2(plate.position, Vector2(plate.size.x, 4)), Color("f0d27a"))
	draw_string(bold, Vector2(plate.position.x, plate.position.y + 26), "FISH LOG", HORIZONTAL_ALIGNMENT_CENTER,
			plate.size.x, 20, INK)
	draw_string(font, Vector2(plate.position.x, plate.position.y + 40), "%d of %d kinds caught" % [caught, all.size()],
			HORIZONTAL_ALIGNMENT_CENTER, plate.size.x, 12, Color(INK, 0.8))
	for i in all.size():
		var fish: Dictionary = all[i]
		var cell := _cell(i)
		var got: bool = GameState.fish_caught.has(fish.id)
		var art := Fishing.art_size(fish) * FISH_PX
		var scale := minf(1.0, 70.0 / art.x)
		var px := FISH_PX * scale
		art *= scale
		var at := (cell.position + Vector2((76.0 - art.x) / 2.0, (cell.size.y - 6.0 - art.y) / 2.0 + 2.0)).round()
		# Mounted on a little plaque.
		var plaque := Rect2(cell.position + Vector2(0, 4), Vector2(76, cell.size.y - 10.0))
		draw_rect(plaque.grow(2), Color(FRAME, 0.35))
		draw_rect(plaque, Color(BOARD_DARK.darkened(0.1), 0.6))
		draw_rect(Rect2(plaque.position, Vector2(plaque.size.x, 2)), Color(1, 1, 1, 0.12))
		if got:
			Fishing.draw_fish(self, fish, at + Vector2(2, 2), px, 1.0, SHADOW)
			Fishing.draw_fish(self, fish, at, px)
		else:
			Fishing.draw_fish(self, fish, at, px, 1.0, Color(0.32, 0.22, 0.12, 0.55))
		var text_x := cell.position.x + 82.0
		var width := cell.size.x - 84.0
		draw_string(bold if got else font, Vector2(text_x, cell.position.y + 22), fish.name if got else "? ? ?",
				HORIZONTAL_ALIGNMENT_LEFT, width, 15, INK if got else Color(INK, 0.5))
		var line: String = "Biggest: %d in" % GameState.fish_caught[fish.id].best if got else Fishing.RARITY_NAME[fish.rarity]
		draw_string(font, Vector2(text_x, cell.position.y + 40), line, HORIZONTAL_ALIGNMENT_LEFT, width, 12,
				Color(INK, 0.75 if got else 0.45))
		if fish.rarity == 3:
			_draw_star(Vector2(cell.end.x - 10.0, cell.position.y + 14.0), 5.0,
					Color("b8862a") if got else Color(INK, 0.3))


func _draw_star(at: Vector2, radius: float, colour: Color) -> void:
	var points := PackedVector2Array()
	for i in 10:
		var r := radius if i % 2 == 0 else radius * 0.45
		points.append(at + Vector2.from_angle(-PI / 2.0 + TAU * i / 10.0) * r)
	draw_colored_polygon(points, colour)
