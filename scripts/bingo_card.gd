class_name BingoCard
extends Control
## Today's road bingo card (Bingo) on the Garage's Collection tab, with the
## lines got so far.

const CARD := Vector2(560, 600)


func _ready() -> void:
	custom_minimum_size = CARD + Vector2(40, 90)
	if not GameState.bingo_marked.is_connected(_on_marked):
		GameState.bingo_marked.connect(_on_marked)
	visibility_changed.connect(queue_redraw)


func _on_marked(_id: String) -> void:
	queue_redraw()


func _draw() -> void:
	var font: Font = UiTheme.FONT
	var bold: Font = UiTheme.FONT_BOLD
	var bingo := GameState.bingo_card()
	var rect := Rect2(Vector2(20, 54), CARD)
	draw_string(bold, Vector2(0, 26), "Road bingo for %s" % Fmt.date_text(bingo.day), HORIZONTAL_ALIGNMENT_CENTER,
			size.x, 20, UiTheme.GOLD)
	var lines := Bingo.lines_done(bingo.marked).size()
	var marked: int = bingo.marked.count(true) - 1
	var line := "%d of %d marked · %s" % [marked, bingo.card.size() - 1,
			"no lines yet" if lines == 0 else ("%d line%s" % [lines, "" if lines == 1 else "s"])]
	if bingo.marked.all(func(m): return m):
		line = "BLACKOUT! Every square marked."
	draw_string(font, Vector2(0, 46), line, HORIZONTAL_ALIGNMENT_CENTER, size.x, 13, UiTheme.DIM_TEXT)
	Bingo.draw_card(self, rect, bingo.card, bingo.marked, font, bold)
	draw_string(font, Vector2(0, rect.end.y + 30), "A new card every day. Lines so far: %s" % Fmt.with_commas(GameState.stats.bingos),
			HORIZONTAL_ALIGNMENT_CENTER, size.x, 13, UiTheme.DIM_TEXT)
