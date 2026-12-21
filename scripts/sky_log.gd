class_name SkyLog
extends Control
## The Night sky log on the Garage's Collection tab: a star chart in a navy
## frame. The meteor showers (NightSky.SHOWERS) you've wished on during, the
## full moons you've seen by name, the northern lights, how many wishes
## you've made, and what's coming up in the sky next.

const WIDTH := 760.0
const NAVY := Color("16203e")
const NAVY_LIGHT := Color("22305a")
const FRAME := Color("3a2a1a")
const INK := Color("f2ecd6")
const DIM := Color(0.95, 0.92, 0.84, 0.4)
const GOLD := Color("e8c25a")


func _ready() -> void:
	custom_minimum_size = Vector2(WIDTH, 590)
	tooltip_text = " "
	for sig in [GameState.sky_seen, GameState.wish_made]:
		if not sig.is_connected(_changed):
			sig.connect(_changed)
	visibility_changed.connect(queue_redraw)


func _changed(_what) -> void:
	queue_redraw()


func _shower_cell(i: int) -> Rect2:
	return Rect2(32.0 + (i % 4) * 176.0, 132.0 + (i / 4) * 58.0, 168.0, 52.0)


func _moon_cell(month: int) -> Rect2:
	var i := month - 1
	return Rect2(32.0 + (i % 6) * 117.0, 298.0 + (i / 6) * 74.0, 110.0, 68.0)


func _aurora_cell() -> Rect2:
	return Rect2(32.0, 490.0, 340.0, 64.0)


func _get_tooltip(at: Vector2) -> String:
	var showers := NightSky.showers()
	for i in showers.size():
		if _shower_cell(i).has_point(at):
			var shower: Dictionary = showers[i]
			var seen: String = GameState.sky_log.get("shower:" + shower.id, "")
			var when := "peaks around %s %d" % [_month_name(shower.month), shower.day]
			return "%s: %s, %s.\n%s" % [shower.name, when, shower.from,
					"Wished on one during it on %s." % Fmt.date_text(seen) if seen
					else "Wish on a shooting star while it's on to log it."]
	for month in range(1, 13):
		if _moon_cell(month).has_point(at):
			var seen: String = GameState.sky_log.get("moon:%d" % month, "")
			return "%s: the full moon in %s.\n%s" % [NightSky.MOON_NAMES[month], _month_name(month),
					"Seen on %s." % Fmt.date_text(seen) if seen else "Be out on a clear night when it's full."]
	if _aurora_cell().has_point(at):
		var seen: String = GameState.sky_log.get("aurora", "")
		return "The northern lights: on clear nights from August to April, up the Alaska Highway and the Icefields Parkway.\n%s" % (
				"Seen on %s." % Fmt.date_text(seen) if seen else "Not seen yet.")
	return ""


static func _month_name(month: int) -> String:
	return ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October",
			"November", "December"][month - 1]


func _draw() -> void:
	var font: Font = UiTheme.FONT
	var bold: Font = UiTheme.FONT_BOLD
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, FRAME.darkened(0.3))
	draw_rect(r.grow(-4), FRAME)
	var chart := r.grow(-12)
	draw_rect(chart, NAVY)
	# Faint stars all over, the same each time.
	var dice := RandomNumberGenerator.new()
	dice.seed = 66
	for i in 140:
		var at := chart.position + Vector2(dice.randf() * chart.size.x, dice.randf() * chart.size.y)
		var bright := dice.randf()
		draw_rect(Rect2(at, Vector2(1.5, 1.5) if bright > 0.85 else Vector2.ONE), Color(1, 1, 0.92, 0.15 + bright * 0.35))
	var entries := NightSky.sky_entries()
	draw_string(bold, Vector2(0, 46), "NIGHT SKY", HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, INK)
	draw_string(font, Vector2(0, 68), "%d of %d seen  ·  %d %s made" % [GameState.sky_log.size(), entries.size(),
			GameState.stats.wishes, "wish" if GameState.stats.wishes == 1 else "wishes"],
			HORIZONTAL_ALIGNMENT_CENTER, size.x, 13, Color(INK, 0.75))
	draw_string(font, Vector2(0, 88), _coming_up(), HORIZONTAL_ALIGNMENT_CENTER, size.x, 12, GOLD)

	_heading("Meteor showers", 118.0)
	var showers := NightSky.showers()
	for i in showers.size():
		var shower: Dictionary = showers[i]
		var cell := _shower_cell(i)
		var seen := GameState.sky_log.has("shower:" + shower.id)
		draw_rect(cell, Color(NAVY_LIGHT, 0.7 if seen else 0.35))
		# A little burst of streaks.
		var c := cell.position + Vector2(24, 26)
		for k in 4:
			var d := Vector2.from_angle(PI * 0.75 + k * 0.18)
			draw_line(c + d * 4.0, c + d * (12.0 + k * 2.0), Color(INK, (0.9 if seen else 0.25) - k * 0.12), 1.5)
		draw_circle(c, 2.5, Color(INK, 1.0 if seen else 0.3))
		draw_string(bold if seen else font, cell.position + Vector2(46, 22), shower.name, HORIZONTAL_ALIGNMENT_LEFT,
				cell.size.x - 50.0, 14, INK if seen else DIM)
		draw_string(font, cell.position + Vector2(46, 40), "%s %d" % [_month_name(shower.month).left(3), shower.day],
				HORIZONTAL_ALIGNMENT_LEFT, cell.size.x - 50.0, 12, Color(INK, 0.6) if seen else DIM)

	_heading("Full moons", 284.0)
	for month in range(1, 13):
		var cell := _moon_cell(month)
		var seen := GameState.sky_log.has("moon:%d" % month)
		NightSky.draw_moon(self, cell.position + Vector2(cell.size.x / 2.0, 22.0), 14.0, 0.5 if seen else 0.0, 2.0,
				1.0, Color(0.75, 0.78, 0.9, 0.18))
		draw_string(bold if seen else font, cell.position + Vector2(0, 54), NightSky.MOON_NAMES[month],
				HORIZONTAL_ALIGNMENT_CENTER, cell.size.x, 12, INK if seen else DIM)

	_heading("Northern lights", 474.0)
	var cell := _aurora_cell()
	var seen := GameState.sky_log.has("aurora")
	for i in int(cell.size.x / 2.0):
		var x := cell.position.x + i * 2.0
		var fold := 0.5 + 0.5 * sin(i * 0.11) * sin(i * 0.037 + 1.0)
		var tall := 14.0 + 26.0 * fold
		var foot := cell.end.y - 10.0
		var alpha := 0.55 if seen else 0.12
		draw_rect(Rect2(x, foot - tall, 2.0, tall), Color(0.35, 1.0, 0.55, alpha * (0.4 + 0.6 * fold)))
		draw_rect(Rect2(x, foot - tall - 8.0, 2.0, 8.0), Color(0.85, 0.4, 0.95, alpha * 0.4))
	draw_string(bold if seen else font, Vector2(cell.end.x + 16.0, cell.position.y + 30.0),
			"Seen!" if seen else "Not seen yet", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK if seen else DIM)
	draw_string(font, Vector2(cell.end.x + 16.0, cell.position.y + 50.0), "Up north, on clear winter nights",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 12, DIM)


func _heading(text: String, y: float) -> void:
	draw_string(UiTheme.FONT_BOLD, Vector2(32, y), text.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, GOLD)
	draw_line(Vector2(32, y + 5), Vector2(size.x - 32, y + 5), Color(GOLD, 0.35), 1.0)


## What's next in the sky: a shower on now or coming, and the next full moon.
func _coming_up() -> String:
	var date := Scenery.date_now()
	var parts := []
	var on := NightSky.shower_on(date)
	if not on.is_empty():
		parts.append("The %s are on now: watch for shooting stars tonight!" % on.name)
	else:
		var next: Dictionary = NightSky.coming_showers(date)[0]
		parts.append("Next meteor shower: the %s, in %d days" % [next.shower.name, next.days])
	var full := NightSky.days_to_full(NightSky.unix_now())
	parts.append("full moon tonight" if full == 0 else "next full moon in %d %s" % [full, "day" if full == 1 else "days"])
	return "  ·  ".join(parts)
