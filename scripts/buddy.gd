class_name Buddy
extends Node2D
## A tiny desktop pet that rides around your screen.
##
## The whole OS window *is* the buddy: the window is small, borderless and
## transparent, and we move the window itself around the screen. A mouse
## passthrough polygon makes clicks on the empty parts fall through to
## whatever is underneath. How it moves and looks is up to the equipped
## vehicle (scripts/vehicles/).
##
## Controls:
##   Left-drag      pick up and throw
##   Double-click   vehicle trick (jump, honk, loop, warp, fire...)
##   Right-click    menu (also on the tray icon)

enum State { ACTIVE, DRAG, ASLEEP }
enum MenuItem { GARAGE, PAUSE, MUTE, AUTOSTART, QUIT }

## 1 art pixel = SCALE screen pixels. The window is ART_SIZE art pixels.
## Vehicles are laid out on a 48x48 grid; DESIGN_OFFSET centres that grid in
## the wider window, leaving room for things like the dragon's fire breath.
const SCALE := 4.0
const ART_SIZE := Vector2(64, 48)
const DESIGN_OFFSET := Vector2(8, 0)

const MAX_THROW_SPEED := 2500.0
const THROW_SAMPLE_WINDOW := 0.1  # seconds of drag history used to compute throw velocity
const SLEEP_AFTER := 300.0  # seconds without typing or clicks
const ACTIVE_FPS := 60
const ASLEEP_FPS := 10

## Typing makes the buddy excited: it starts moving and goes faster.
const HEAT_PER_KEY := 0.05
const MAX_HEAT := 1.5
const HEAT_DECAY := 0.6

## Rubbing the mouse back and forth over the buddy pets it.
const PET_DISTANCE := 500.0  # screen px of rubbing needed
const PET_DECAY := 250.0  # px per second the rub meter drains
const PET_COOLDOWN := 2.0
const HEART := Color("f2557a")

const POPUP_INTERVAL := 0.4
const POPUP_LIFETIME := 1.0
const CHATTER_INTERVAL := Vector2(240.0, 540.0)

const SKIN := Color("f2c9a0")
const OUTLINE := Color("1b1b2f")
const COIN_COLOR := Color(1.0, 0.85, 0.3)
const CONFETTI := [Color("d8343b"), Color("f5c542"), Color("5cc45a"), Color("3b6fd8"), Color("f27ab8"), Color("ffffff")]
const FLAME := [Color("fff3a0"), Color("f5c542"), Color("f08a24")]

const PILOT_IDLE := preload("res://art/pilot_idle.png")
const TRAY_ICON := preload("res://art/tray_icon.png")
const Garage := preload("res://scripts/garage.gd")

const CHATTER := ["Nice typing!", "Keep it up!", "What are we working on?", "*hums*", "Coins, coins, coins!", "Got any snacks?"]

var state := State.ACTIVE
var pos := Vector2.ZERO  ## sub-pixel window position; the real window position is integer
var velocity := Vector2.ZERO
var facing := 1.0
var heat := 0.0
var anim_time := 0.0
var paint := Color.WHITE
var vehicle: Vehicle

var _vehicle_id := ""
var _hat: Texture2D
var _suit: Texture2D
var _extra: Texture2D
var _extra_behind := false
var _blink := 0.0
var _next_blink := 2.0
var _idle_time := 0.0
var _chatter_timer := 0.0
var _zzz_timer := 0.0
var _flame_timer := 0.0
var _tray_timer := 0.0
var _pet_rub := 0.0
var _pet_cooldown := 0.0

var _drag_offset := Vector2.ZERO
var _drag_history: Array = []  # [time, mouse_position] samples

## {pos, vel, age, life, color, size, grow, gravity, text} in window art pixels.
var _particles: Array = []
var _popups: Array = []  # {text, age}
var _pending_coins := 0
var _pending_multiplier := 1.0
var _popup_timer := 0.0
var _speech := ""
var _speech_time := 0.0
var _bubble_style := StyleBoxFlat.new()
var _last_hitbox := PackedVector2Array()

var _menu := PopupMenu.new()
var _garage := Garage.new()
var _tray: StatusIndicator

@onready var _window := get_window()


func _ready() -> void:
	get_viewport().transparent_bg = true
	pos = Vector2(_window.position)
	if GameState.window_position != null and _on_any_screen(GameState.window_position):
		pos = GameState.window_position
		apply_position()
	_chatter_timer = randf_range(CHATTER_INTERVAL.x, CHATTER_INTERVAL.y)

	_bubble_style.bg_color = Color.WHITE
	_bubble_style.border_color = OUTLINE
	_bubble_style.set_border_width_all(2)
	_bubble_style.set_corner_radius_all(6)

	_build_menu()
	add_child(_garage)
	if DisplayServer.has_feature(DisplayServer.FEATURE_STATUS_INDICATOR):
		_tray = StatusIndicator.new()
		_tray.icon = TRAY_ICON
		_tray.tooltip = "Desktop Buddy"
		_tray.pressed.connect(_on_tray_pressed)
		add_child(_tray)

	GameState.loadout_changed.connect(_apply_loadout)
	GameState.settings_changed.connect(_refresh_menu)
	GameState.keys_counted.connect(_on_keys_counted)
	GameState.combo_changed.connect(_on_combo_changed)
	GameState.item_unlocked.connect(func(item): _celebrate("New: %s!" % item.name, "unlock"))
	GameState.achievement_unlocked.connect(func(ach): _celebrate("Achievement: %s!" % ach.name, "achievement"))
	GameState.daily_bonus_awarded.connect(func(amount): _celebrate("Daily bonus +%d!" % amount, "coin"))
	_apply_loadout()
	var bounds := bounds()
	pos = pos.clamp(bounds.position, bounds.end)
	apply_position()
	say(_greeting())


func _process(delta: float) -> void:
	anim_time += delta
	heat = maxf(heat - HEAT_DECAY * delta, 0.0)
	paint = GameState.paint_color(anim_time)
	_update_blink(delta)

	match state:
		State.ACTIVE:
			_idle_time += delta
			if _idle_time > SLEEP_AFTER:
				vehicle.rest()
				if vehicle.is_resting():
					_fall_asleep()
			vehicle.process(delta)
			_chatter_timer -= delta
			if _chatter_timer <= 0.0:
				_chatter_timer = randf_range(CHATTER_INTERVAL.x, CHATTER_INTERVAL.y)
				say((CHATTER + vehicle.chatter()).pick_random())
		State.DRAG:
			_process_drag()
		State.ASLEEP:
			_zzz_timer -= delta
			if _zzz_timer <= 0.0:
				_zzz_timer = 1.2
				spawn_text("z", _head_position() + Vector2(4, -2), Vector2(4, -6), 2.0)

	_pet_rub = maxf(_pet_rub - PET_DECAY * delta, 0.0)
	_pet_cooldown -= delta
	GameState.window_position = pos

	vehicle.animate(delta)
	_update_effects(delta)
	_update_passthrough()
	_update_tray(delta)
	queue_redraw()


func _input(event: InputEvent) -> void:
	var motion := event as InputEventMouseMotion
	if motion and state != State.DRAG:
		_pet_rub += motion.relative.length()
		if _pet_rub > PET_DISTANCE and _pet_cooldown <= 0.0:
			_on_petted()
		return

	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed and mb.button_index != MOUSE_BUTTON_LEFT:
		return
	_idle_time = 0.0

	if mb.button_index == MOUSE_BUTTON_LEFT:
		if mb.pressed and state == State.ASLEEP:
			_wake_up()
		elif mb.pressed and mb.double_click:
			vehicle.on_double_click()
		elif mb.pressed:
			_drag_offset = Vector2(DisplayServer.mouse_get_position()) - pos
			_drag_history.clear()
			state = State.DRAG
		elif state == State.DRAG:
			_release()
	elif mb.button_index == MOUSE_BUTTON_RIGHT:
		_menu.popup(Rect2i(DisplayServer.mouse_get_position(), Vector2i.ZERO))


func is_dragged() -> bool:
	return state == State.DRAG


func is_asleep() -> bool:
	return state == State.ASLEEP


# --- Loadout ----------------------------------------------------------------

func _apply_loadout() -> void:
	_hat = _texture_for("hat")
	_suit = _texture_for("suit")
	_extra = _texture_for("extra")
	_extra_behind = GameState.equipped("extra").get("behind", false)

	var vehicle_id: String = GameState.loadout.vehicle
	var info := GameState.equipped("vehicle")
	if vehicle_id == _vehicle_id:
		vehicle.refresh()
		return
	# Swap vehicles, keeping the bottom centre of what's on screen in place.
	var old_body := vehicle.body if vehicle else Rect2(ART_SIZE / 2.0, Vector2.ZERO)
	var anchor := pos + Vector2(old_body.get_center().x, old_body.end.y) * SCALE
	var new_vehicle: Vehicle = load(info.script).new()
	new_vehicle.buddy = self
	new_vehicle.info = info
	new_vehicle.setup()
	vehicle = new_vehicle
	_vehicle_id = vehicle_id
	if old_body.size != Vector2.ZERO:
		pos = anchor - Vector2(vehicle.body.get_center().x, vehicle.body.end.y) * SCALE
		var bounds := bounds()
		pos = pos.clamp(bounds.position, bounds.end)
		apply_position()
	vehicle.start()


func _texture_for(slot: String) -> Texture2D:
	var path: String = GameState.equipped(slot).texture
	return load(path) if path else null


# --- Movement helpers (used by vehicles) --------------------------------------

## The range the window's top-left corner may occupy so the vehicle's visible
## body stays on the current screen, above the taskbar.
func bounds() -> Rect2:
	var usable := Rect2(DisplayServer.screen_get_usable_rect(_window.current_screen))
	var body := vehicle.body
	body.position += DESIGN_OFFSET
	if facing < 0.0:
		body.position.x = ART_SIZE.x - body.end.x
	var lo := usable.position - body.position * SCALE
	var hi := usable.end - body.end * SCALE
	return Rect2(lo, (hi - lo).max(Vector2.ZERO))


func on_floor() -> bool:
	return absf(pos.y - bounds().end.y) < 1.0


func apply_position() -> void:
	_window.position = Vector2i(pos.round())


func _process_drag() -> void:
	var mouse := Vector2(DisplayServer.mouse_get_position())
	pos = mouse - _drag_offset
	apply_position()
	_drag_history.append([anim_time, mouse])
	while _drag_history.size() > 2 and anim_time - _drag_history[0][0] > THROW_SAMPLE_WINDOW:
		_drag_history.pop_front()


func _release() -> void:
	var throw := Vector2.ZERO
	if _drag_history.size() >= 2:
		var first: Array = _drag_history.front()
		var last: Array = _drag_history.back()
		var dt: float = last[0] - first[0]
		if dt > 0.0:
			throw = ((last[1] - first[1]) / dt).limit_length(MAX_THROW_SPEED)
	state = State.ACTIVE
	if throw.length() > 600.0:
		GameState.record_throw()
		if throw.length() > 1200.0:
			say("Wheee!", 1.5)
			Sfx.play("whee")
	vehicle.on_release(throw)


# --- Sleep ------------------------------------------------------------------

func _fall_asleep() -> void:
	state = State.ASLEEP
	Engine.max_fps = ASLEEP_FPS
	Sfx.play("yawn")
	_speech_time = 0.0


func _wake_up() -> void:
	state = State.ACTIVE
	Engine.max_fps = ACTIVE_FPS
	_idle_time = 0.0
	say(["I'm awake!", "Huh? What did I miss?", "Five more minutes..."].pick_random())


# --- Typing & celebrations -----------------------------------------------------

func _on_keys_counted(keys: int, earned: int, multiplier: float) -> void:
	_idle_time = 0.0
	if state == State.ASLEEP:
		_wake_up()
	heat = minf(heat + keys * HEAT_PER_KEY, MAX_HEAT)
	_pending_coins += earned
	_pending_multiplier = multiplier


func _on_combo_changed(tier: int) -> void:
	if tier > 0:
		say(["", "Combo x1.5!", "Combo x2! On fire!"][tier], 2.0)
		Sfx.play("coin")


func _celebrate(text: String, sound: String) -> void:
	say(text, 4.0)
	Sfx.play(sound)
	var from := _head_position()
	for i in 30:
		_particles.append({pos = from, vel = Vector2(randf_range(-35, 35), randf_range(-70, -25)), age = 0.0,
				life = randf_range(1.0, 1.8), color = CONFETTI.pick_random(), size = 1.0, grow = 0.0, gravity = 70.0, front = true})


func _on_petted() -> void:
	_pet_rub = 0.0
	_pet_cooldown = PET_COOLDOWN
	_idle_time = 0.0
	GameState.record_pet()
	Sfx.play("giggle")
	if state == State.ASLEEP:
		say("*happy snore*", 2.0)
	else:
		say(["Hehe!", "That tickles!", "Aww, thanks!", "Best friends!", "More pets please!"].pick_random(), 2.0)
	var from := _head_position()
	for i in 5:
		_particles.append({pos = from + Vector2(randf_range(-8, 8), randf_range(-2, 2)),
				vel = Vector2(randf_range(-6, 6), randf_range(-14, -8)), age = 0.0, life = 1.4,
				color = HEART, heart = true, front = true})


func _on_any_screen(point: Vector2) -> bool:
	for screen in DisplayServer.get_screen_count():
		var rect := Rect2(DisplayServer.screen_get_position(screen), DisplayServer.screen_get_size(screen))
		if rect.grow(64).has_point(point + ART_SIZE * SCALE / 2.0):
			return true
	return false


func say(text: String, seconds := 3.5) -> void:
	_speech = text
	_speech_time = seconds


func _greeting() -> String:
	var hour: int = Time.get_time_dict_from_system().hour
	if hour < 5:
		return "Up late, huh?"
	if hour < 12:
		return "Good morning!"
	if hour < 18:
		return "Good afternoon!"
	return "Good evening!"


# --- Particles ----------------------------------------------------------------

## Art transform: vehicle art (facing right) -> window. Rotates around the
## vehicle's pivot, then mirrors when facing left.
func art_transform(rotation_angle := vehicle.rotation, offset := vehicle.offset, scaled := true) -> Transform2D:
	var t := Transform2D(0.0, -vehicle.pivot)
	t = Transform2D(rotation_angle, Vector2.ZERO) * t
	t = Transform2D(0.0, vehicle.pivot + offset + DESIGN_OFFSET) * t
	if facing < 0.0:
		t = Transform2D(Vector2(-1, 0), Vector2(0, 1), Vector2(ART_SIZE.x, 0)) * t
	if scaled:
		t = Transform2D(0.0, Vector2(SCALE, SCALE), 0.0, Vector2.ZERO) * t
	return t


## Spawns a square particle at a point on the vehicle (art px, facing right).
func spawn(at: Vector2, vel: Vector2, color: Color, life: float, size: float, grow: float, gravity := 0.0) -> void:
	var t := art_transform(vehicle.rotation, vehicle.offset, false)
	_particles.append({pos = t * at, vel = t.basis_xform(vel), age = 0.0, life = life, color = color,
			size = size, grow = grow, gravity = gravity, front = false})


func spawn_text(text: String, at: Vector2, vel: Vector2, life: float) -> void:
	_particles.append({pos = at, vel = vel, age = 0.0, life = life, color = OUTLINE, text = text, front = true})


func _head_position() -> Vector2:
	return art_transform(vehicle.rotation, vehicle.offset, false) * (vehicle.pilot_at + Vector2(8, 4))


func _update_effects(delta: float) -> void:
	# Boost flames while on a typing combo.
	if GameState.combo_tier > 0 and vehicle.is_moving() and vehicle.info.id != "dragon" and state == State.ACTIVE:
		_flame_timer -= delta
		if _flame_timer <= 0.0:
			_flame_timer = 0.05
			spawn(vehicle.exhaust, Vector2(randf_range(-40, -25), randf_range(-4, 4)), FLAME.pick_random(), 0.3, 1.5, -2.0)

	for p in _particles:
		p.age += delta
		p.vel.y += p.get("gravity", 0.0) * delta
		p.pos += p.vel * delta
	_particles = _particles.filter(func(p): return p.age < p.life)

	_popup_timer -= delta
	if _pending_coins > 0 and _popup_timer <= 0.0:
		var text := "+%d" % _pending_coins
		if _pending_multiplier > 1.0:
			text += " x%s" % str(_pending_multiplier).trim_suffix(".0")
		_popups.append({text = text, age = 0.0})
		_pending_coins = 0
		_popup_timer = POPUP_INTERVAL
	for popup in _popups:
		popup.age += delta
	_popups = _popups.filter(func(p): return p.age < POPUP_LIFETIME)

	_speech_time -= delta


func _update_blink(delta: float) -> void:
	_blink = maxf(_blink - delta, 0.0)
	_next_blink -= delta
	if _next_blink <= 0.0:
		_blink = 0.12
		_next_blink = randf_range(2.0, 5.0)


## Only the vehicle's body catches the mouse; the rest of the window is click-through.
## Rotation is rounded so we don't reshape the window on every frame.
func _update_passthrough() -> void:
	var t := art_transform(snappedf(vehicle.rotation, PI / 12.0), Vector2.ZERO)
	var b := vehicle.body
	var polygon := PackedVector2Array()
	for corner in [b.position, Vector2(b.end.x, b.position.y), b.end, Vector2(b.position.x, b.end.y)]:
		polygon.append((t * corner).round())
	if polygon != _last_hitbox:
		_last_hitbox = polygon
		_window.mouse_passthrough_polygon = polygon


# --- Menu & tray ----------------------------------------------------------------

func _build_menu() -> void:
	_menu.add_item("Garage…", MenuItem.GARAGE)
	_menu.add_separator()
	_menu.add_check_item("Pause typing coins", MenuItem.PAUSE)
	_menu.add_check_item("Mute sounds", MenuItem.MUTE)
	if Autostart.is_supported():
		_menu.add_check_item("Start with Windows", MenuItem.AUTOSTART)
	_menu.add_separator()
	_menu.add_item("Quit", MenuItem.QUIT)
	_menu.id_pressed.connect(_on_menu_item)
	add_child(_menu)
	_refresh_menu()


func _refresh_menu() -> void:
	_menu.set_item_checked(_menu.get_item_index(MenuItem.PAUSE), GameState.settings.paused)
	_menu.set_item_checked(_menu.get_item_index(MenuItem.MUTE), GameState.settings.muted)
	if Autostart.is_supported():
		_menu.set_item_checked(_menu.get_item_index(MenuItem.AUTOSTART), GameState.settings.autostart)


func _on_menu_item(id: int) -> void:
	match id:
		MenuItem.GARAGE:
			_garage.open()
		MenuItem.PAUSE:
			GameState.set_setting("paused", not GameState.settings.paused)
			say("Coins paused." if GameState.settings.paused else "Coins are back on!")
		MenuItem.MUTE:
			GameState.set_setting("muted", not GameState.settings.muted)
		MenuItem.AUTOSTART:
			var enable: bool = not GameState.settings.autostart
			if Autostart.set_enabled(enable):
				GameState.set_setting("autostart", enable)
			else:
				say("Couldn't change that, sorry.")
		MenuItem.QUIT:
			GameState.save_game()
			get_tree().quit()


func _on_tray_pressed(button: int, at: Vector2i) -> void:
	if button == MOUSE_BUTTON_LEFT:
		_garage.open()
	else:
		_menu.popup(Rect2i(at, Vector2i.ZERO))


func _update_tray(delta: float) -> void:
	_tray_timer -= delta
	if _tray and _tray_timer <= 0.0:
		_tray_timer = 2.0
		_tray.tooltip = "Desktop Buddy: %s coins" % Garage.with_commas(GameState.coins)


# --- Drawing ----------------------------------------------------------------

func _draw() -> void:
	var to_window := Transform2D(0.0, Vector2(SCALE, SCALE), 0.0, Vector2.ZERO)
	draw_set_transform_matrix(to_window)
	_draw_particles(false)

	draw_set_transform_matrix(art_transform())
	vehicle.draw()

	draw_set_transform_matrix(to_window)
	_draw_particles(true)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_draw_text_particles()
	_draw_popups()
	_draw_speech()


## Draws the pilot and outfit with its 16x22 canvas at `at` (art px).
func draw_pilot(at: Vector2, body: Texture2D = null) -> void:
	if _extra and _extra_behind:
		draw_texture(_extra, at)
	draw_texture(body if body else PILOT_IDLE, at)
	if _suit:
		draw_texture(_suit, at)
	if _blink > 0.0 or state != State.ACTIVE:
		draw_rect(Rect2(at + Vector2(8, 10), Vector2(1, 2)), SKIN)
		draw_rect(Rect2(at + Vector2(10, 10), Vector2(1, 2)), SKIN)
		draw_rect(Rect2(at + Vector2(8, 11), Vector2(1, 1)), OUTLINE)
		draw_rect(Rect2(at + Vector2(10, 11), Vector2(1, 1)), OUTLINE)
	if _extra and not _extra_behind:
		draw_texture(_extra, at)
	if _hat:
		draw_texture(_hat, at)


func _draw_particles(front: bool) -> void:
	for p in _particles:
		if p.front != front or p.has("text"):
			continue
		var t: float = p.age / p.life
		var color: Color = p.color
		color.a *= 1.0 - t * t
		if p.has("heart"):
			# A 3x3 pixel heart.
			var at: Vector2 = p.pos.round()
			draw_rect(Rect2(at + Vector2(-1, -1), Vector2(1, 1)), color)
			draw_rect(Rect2(at + Vector2(1, -1), Vector2(1, 1)), color)
			draw_rect(Rect2(at + Vector2(-1, 0), Vector2(3, 1)), color)
			draw_rect(Rect2(at + Vector2(0, 1), Vector2(1, 1)), color)
			continue
		var s: float = maxf(0.5, p.size + p.grow * t)
		draw_rect(Rect2(p.pos - Vector2(s, s) / 2.0, Vector2(s, s)), color)


## Text is drawn at screen resolution so it stays crisp.
func _draw_text_particles() -> void:
	var font := ThemeDB.fallback_font
	for p in _particles:
		if p.has("text"):
			var t: float = p.age / p.life
			var at: Vector2 = p.pos * SCALE
			draw_string_outline(font, at, p.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 3, Color(1, 1, 1, 1.0 - t))
			draw_string(font, at, p.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(OUTLINE, 1.0 - t))


func _draw_popups() -> void:
	var font := ThemeDB.fallback_font
	var width := ART_SIZE.x * SCALE
	var head_y := _head_position().y * SCALE
	for popup in _popups:
		var t: float = popup.age / POPUP_LIFETIME
		var at := Vector2(0.0, head_y - 8.0 - t * 24.0)
		var alpha := 1.0 - t * t
		draw_string_outline(font, at, popup.text, HORIZONTAL_ALIGNMENT_CENTER, width, 16, 4, Color(OUTLINE, alpha))
		draw_string(font, at, popup.text, HORIZONTAL_ALIGNMENT_CENTER, width, 16, Color(COIN_COLOR, alpha))


func _draw_speech() -> void:
	if _speech_time <= 0.0 or _speech.is_empty():
		return
	var font := ThemeDB.fallback_font
	var font_size := 12
	var line_height := 14.0
	var lines := _wrap(_speech, font, font_size, ART_SIZE.x * SCALE - 24.0)
	var text_width := 0.0
	for line in lines:
		text_width = maxf(text_width, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)

	var size := Vector2(text_width + 12.0, lines.size() * line_height + 8.0)
	var head := _head_position() * SCALE
	var window_width := ART_SIZE.x * SCALE
	var box := Rect2(Vector2(clampf(head.x - size.x / 2.0, 2.0, window_width - size.x - 2.0),
			maxf(head.y - size.y - 30.0, 2.0)), size)
	var tail_x := clampf(head.x, box.position.x + 8.0, box.end.x - 8.0)
	var alpha := clampf(_speech_time * 3.0, 0.0, 1.0)

	draw_colored_polygon(PackedVector2Array([Vector2(tail_x - 5, box.end.y - 2), Vector2(tail_x + 5, box.end.y - 2),
			Vector2(tail_x, box.end.y + 7)]), Color(OUTLINE, alpha))
	_bubble_style.bg_color.a = alpha
	_bubble_style.border_color.a = alpha
	draw_style_box(_bubble_style, box)
	draw_colored_polygon(PackedVector2Array([Vector2(tail_x - 3, box.end.y - 2), Vector2(tail_x + 3, box.end.y - 2),
			Vector2(tail_x, box.end.y + 4)]), Color(1, 1, 1, alpha))
	for i in lines.size():
		draw_string(font, box.position + Vector2(6.0, 4.0 + font_size + i * line_height), lines[i],
				HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(OUTLINE, alpha))


static func _wrap(text: String, font: Font, font_size: int, max_width: float) -> PackedStringArray:
	var lines := PackedStringArray()
	var line := ""
	for word in text.split(" "):
		var candidate := word if line.is_empty() else line + " " + word
		if line.is_empty() or font.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= max_width:
			line = candidate
		else:
			lines.append(line)
			line = word
	lines.append(line)
	return lines
