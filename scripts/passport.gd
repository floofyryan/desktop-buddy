class_name Passport
extends Control
## Your road-trip passport: an open passport book with a rubber stamp for
## every state and province the trips pass through, inked the first time
## you pass a stop there, with the day it happened. The ones still to visit
## are faint outlines; hover over one to see which trips go there.

const WIDTH := 760.0
const HEIGHT := 500.0
const COVER := Color("1f2f55")
const GOLD := Color("d9b45a")
const PAPER := Color("f1f2e6")
const WAVES := Color(0.45, 0.6, 0.55, 0.13)
const INK_TEXT := Color("3a2c46")
const FAINT := Color(0.42, 0.42, 0.5, 0.28)
const INKS := [Color("c0392b"), Color("2856a8"), Color("2e7d4f"), Color("6c3fa0"), Color("8a4b22"), Color("1f6f8b")]
const COLUMNS := 4
const ROWS := 6
const TOP := 58.0

var _states: Array = []  ## state codes, in the order they're stamped in the book
var _trips := {}  ## state code -> names of the trips through it
var _cells: Array = []  ## [Rect2, code], for tooltips


func _ready() -> void:
	custom_minimum_size = Vector2(WIDTH, HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	tooltip_text = " "  # each stamp says its own (_get_tooltip)
	_states = book_order()
	for trip in Route.TRIPS:
		for stop in trip.stops:
			var names: Array = _trips.get(stop.state, [])
			if not trip.name in names:
				names.append(trip.name)
			_trips[stop.state] = names
	visibility_changed.connect(queue_redraw)


## Every state and province on the trips: the states A to Z, then Canada.
static func book_order() -> Array:
	return Route.passport_order()


static func pages() -> Array:
	return Route.passport_pages()


static func state_name(code: String) -> String:
	return str(Route.STATE_NAMES.get(code, code)).to_upper()


## The day you first passed a stop in each state, from the trip log
## (states you reached before the log kept stops have no day).
static func first_days(log: Dictionary) -> Dictionary:
	var days := log.keys()
	days.sort()
	var first := {}
	for day in days:
		for id in log[day].get("stops", []):
			var stop := Route.find(id)
			if not stop.is_empty() and not first.has(stop.state):
				first[stop.state] = day
	return first


func _cell(index: int) -> Rect2:
	var side := index / (COLUMNS * ROWS)
	var at := index % (COLUMNS * ROWS)
	var page := _page_rect(side)
	var width := (page.size.x - 20.0) / COLUMNS
	var height := (page.size.y - TOP - 14.0) / ROWS
	return Rect2(page.position.x + 10.0 + (at % COLUMNS) * width, page.position.y + TOP + (at / COLUMNS) * height,
			width, height)


func _page_rect(side: int) -> Rect2:
	return Rect2(18.0 + side * (WIDTH / 2.0 - 18.0), 16.0, WIDTH / 2.0 - 18.0, HEIGHT - 32.0)


func _draw() -> void:
	var seen: Dictionary = GameState.states_seen()
	var days := first_days(GameState.trip_log)
	var bold := UiTheme.FONT_BOLD
	var font := UiTheme.FONT
	# The cover, open, and its two pages.
	draw_rect(Rect2(Vector2(4, 6), Vector2(WIDTH - 4, HEIGHT - 4)), Color(0, 0, 0, 0.25))
	draw_rect(Rect2(Vector2.ZERO, Vector2(WIDTH, HEIGHT)).grow(-2), COVER)
	draw_rect(Rect2(Vector2(7, 7), Vector2(WIDTH - 14, HEIGHT - 14)), Color(GOLD, 0.55), false, 1.5)
	for side in 2:
		var page := _page_rect(side)
		draw_rect(page, PAPER)
		# Fine wavy lines across the paper, like a real passport's.
		for k in range(0, int(page.size.y), 9):
			var wave := PackedVector2Array()
			for x in range(0, int(page.size.x) + 1, 12):
				wave.append(page.position + Vector2(x, k + sin((x + k * 3.0) * 0.05) * 3.0))
			draw_polyline(wave, WAVES, 1.0)
		for k in 8:
			var x := page.end.x - k - 1 if side == 0 else page.position.x + k
			draw_rect(Rect2(x, page.position.y, 1, page.size.y), Color(0.1, 0.15, 0.2, 0.1 * (1.0 - k / 8.0)))
	draw_line(Vector2(WIDTH / 2.0, 16), Vector2(WIDTH / 2.0, HEIGHT - 16), Color(0.1, 0.12, 0.25, 0.6), 2.0)
	# The headings.
	var left := _page_rect(0)
	draw_string(bold, Vector2(left.position.x, left.position.y + 28), "ROAD TRIP PASSPORT", HORIZONTAL_ALIGNMENT_CENTER,
			left.size.x, 17, COVER)
	draw_string(font, Vector2(left.position.x, left.position.y + 46), "VISAS · ENTRIES · STAMPS", HORIZONTAL_ALIGNMENT_CENTER,
			left.size.x, 11, Color(COVER, 0.6))
	var right := _page_rect(1)
	var count := _states.filter(func(code): return seen.has(code)).size()
	draw_string(bold, Vector2(right.position.x, right.position.y + 28), "%d of %d stamped" % [count, _states.size()],
			HORIZONTAL_ALIGNMENT_CENTER, right.size.x, 17, COVER)
	draw_string(font, Vector2(right.position.x, right.position.y + 46), "States, then Canada", HORIZONTAL_ALIGNMENT_CENTER,
			right.size.x, 11, Color(COVER, 0.6))
	_cells = []
	for i in _states.size():
		var code: String = _states[i]
		var cell := _cell(i)
		_cells.append([cell, code])
		if seen.has(code):
			_draw_stamp(code, cell, days.get(code, ""))
		else:
			_draw_blank(code, cell)
	# A gold seal on each full page, and a ribbon and medal on the book once
	# every page is.
	var book := pages()
	var full := 0
	for side in book.size():
		if book[side].all(func(code): return seen.has(code)):
			full += 1
			var page := _page_rect(side)
			_draw_seal(Vector2(page.end.x - 32.0, page.position.y + 30.0), "PAGE\nDONE")
	if full == book.size():
		_draw_ribbon()


## A gold foil seal with a scalloped edge and two lines of text.
func _draw_seal(at: Vector2, text: String, radius := 24.0) -> void:
	var points := PackedVector2Array()
	for k in 41:
		var a := TAU * k / 40.0
		points.append(at + Vector2.from_angle(a) * (radius if k % 2 == 0 else radius - 2.5))
	draw_colored_polygon(points, GOLD)
	draw_polyline(points, Color("8a6a22"), 1.0, true)
	draw_arc(at, radius - 6.0, 0, TAU, 40, Color("fff2c0", 0.8), 1.0, true)
	var lines := text.split("\n")
	var size := roundi(radius * 0.36)
	for i in lines.size():
		_text_centered(UiTheme.FONT_BOLD, lines[i], at + Vector2(0, (i - (lines.size() - 1) / 2.0) * (size + 1) + size * 0.35),
				size, Color("5a4210"), radius * 1.5)


## A red ribbon bookmark down the middle with a gold medal: every page full.
func _draw_ribbon() -> void:
	var x := WIDTH / 2.0
	draw_colored_polygon(PackedVector2Array([Vector2(x - 7, 0), Vector2(x + 7, 0), Vector2(x + 7, HEIGHT - 20),
			Vector2(x, HEIGHT - 28), Vector2(x - 7, HEIGHT - 20)]), Color("b8322c"))
	draw_line(Vector2(x - 4, 0), Vector2(x - 4, HEIGHT - 24), Color(1, 1, 1, 0.2), 1.0)
	_draw_seal(Vector2(x, HEIGHT / 2.0), "WELL\nTRAVELLED", 34.0)


## A faint dotted ring with the state's code, for a state still to visit.
func _draw_blank(code: String, cell: Rect2) -> void:
	var center := cell.get_center()
	var radius := minf(cell.size.x, cell.size.y) / 2.0 - 6.0
	for k in 24:
		var a := TAU * k / 24.0
		draw_arc(center, radius, a, a + TAU / 48.0, 3, FAINT, 1.5)
	_text_centered(UiTheme.FONT_BOLD, code, center + Vector2(0, 6), 17, FAINT, radius * 1.6)


## The rubber stamp for a state you've been to: its own shape, ink and tilt,
## a bit worn, with its code, name and the day.
func _draw_stamp(code: String, cell: Rect2, day: String) -> void:
	var roll := absi(hash(code + "stamp"))
	var ink: Color = INKS[roll % INKS.size()]
	ink.a = 0.82
	var angle := deg_to_rad(float((roll / 7) % 25) - 12.0)
	var center := cell.get_center() + Vector2((roll / 31) % 5 - 2.0, (roll / 97) % 5 - 2.0)
	var w := cell.size.x - 10.0
	var h := cell.size.y - 10.0
	draw_set_transform(center, angle, Vector2.ONE)
	var shape := (roll / 13) % 4
	var name := state_name(code)
	var date := _stamp_date(day)
	match shape:
		0:  # a round postmark
			var r := minf(w, h) / 2.0 + 2.0
			draw_arc(Vector2.ZERO, r, 0, TAU, 40, ink, 2.0)
			draw_arc(Vector2.ZERO, r - 4.0, 0, TAU, 40, ink, 1.0)
			_text_centered(UiTheme.FONT_BOLD, code, Vector2(0, 4), 17, ink, r * 1.4)
			_text_centered(UiTheme.FONT_BOLD, name, Vector2(0, -r + 13), 8, ink, r * 1.5)
			_text_centered(UiTheme.FONT, date, Vector2(0, r - 7), 7, ink, r * 1.3)
		1:  # a box with a double border
			var box := Rect2(-w / 2.0, -h / 2.0 + 4.0, w, h - 8.0)
			draw_rect(box, ink, false, 2.0)
			draw_rect(box.grow(-3.0), ink, false, 1.0)
			_text_centered(UiTheme.FONT_BOLD, name, Vector2(0, box.position.y + 13), 8, ink, w - 10.0)
			_text_centered(UiTheme.FONT_BOLD, code, Vector2(0, 7), 16, ink, w - 10.0)
			_text_centered(UiTheme.FONT, date, Vector2(0, box.end.y - 6), 7, ink, w - 10.0)
		2:  # an eight-sided one
			var points := PackedVector2Array()
			for k in 9:
				var a := TAU * (k + 0.5) / 8.0
				points.append(Vector2(cos(a) * w / 2.0, sin(a) * h / 2.0))
			draw_polyline(points, ink, 2.0)
			_text_centered(UiTheme.FONT_BOLD, code, Vector2(0, 2), 16, ink, w * 0.7)
			_text_centered(UiTheme.FONT_BOLD, name, Vector2(0, -h / 2.0 + 13), 8, ink, w * 0.62)
			_text_centered(UiTheme.FONT, date, Vector2(0, h / 2.0 - 7), 7, ink, w * 0.6)
		_:  # an oval with a band across
			var points := PackedVector2Array()
			for k in 41:
				var a := TAU * k / 40.0
				points.append(Vector2(cos(a) * w / 2.0, sin(a) * (h / 2.0 - 2.0)))
			draw_polyline(points, ink, 2.0)
			draw_rect(Rect2(-w / 2.0 + 4.0, -7.0, w - 8.0, 14.0), ink)
			_text_centered(UiTheme.FONT_BOLD, name, Vector2(0, 4), 9, PAPER, w - 14.0)
			_text_centered(UiTheme.FONT_BOLD, code, Vector2(0, -10), 11, ink, w * 0.5)
			_text_centered(UiTheme.FONT, date, Vector2(0, 17), 7, ink, w * 0.6)
	# Worn spots, where the ink didn't take.
	for k in 14:
		var spot := Vector2(float(absi(hash(code + str(k))) % int(w)) - w / 2.0,
				float(absi(hash(str(k) + code)) % int(h)) - h / 2.0)
		draw_rect(Rect2(spot, Vector2(1.5, 1.5)), Color(PAPER, 0.85))
	draw_set_transform_matrix(Transform2D.IDENTITY)


## "2026-12-14" -> "14 DEC 2026", as a stamp would have it.
static func _stamp_date(day: String) -> String:
	var parts := day.split("-")
	if parts.size() != 3:
		return "ADMITTED"
	const MONTHS := ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
	return "%d %s %s" % [int(parts[2]), MONTHS[clampi(int(parts[1]) - 1, 0, 11)], parts[0]]


## Draws `text` centred on `at` (the baseline), shrinking it to fit `width`.
func _text_centered(font: Font, text: String, at: Vector2, size: int, color: Color, width: float) -> void:
	var fitted := size
	while fitted > 5 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fitted).x > width:
		fitted -= 1
	var text_width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fitted).x
	draw_string(font, Vector2(at.x - text_width / 2.0, at.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fitted, color)


func _get_tooltip(at: Vector2) -> String:
	for cell in _cells:
		if cell[0].has_point(at):
			var code: String = cell[1]
			var name := str(Route.STATE_NAMES.get(code, code)).capitalize()
			var trips: Array = _trips.get(code, [])
			if GameState.states_seen().has(code):
				var day: String = first_days(GameState.trip_log).get(code, "")
				return "%s: stamped%s" % [name, " " + Fmt.date_text(day) if day != "" else ""]
			return "%s: not yet. On %s." % [name, ", ".join(trips)]
	return ""
