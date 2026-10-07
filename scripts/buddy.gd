extends Node2D
## A tiny desktop pet that drives around your taskbar.
##
## The whole OS window *is* the buddy: the window is small, borderless and
## transparent, and we move the window itself around the screen. A mouse
## passthrough polygon makes clicks on the empty parts fall through to
## whatever is underneath.
##
## Controls:
##   Left-drag      pick up and throw
##   Double-click   jump
##   Right-click    menu (Garage, Quit)

enum State { IDLE, WALK, FALL, DRAG }

const GRAVITY := 2000.0
const WALK_SPEED := 45.0
const JUMP_VELOCITY := Vector2(200.0, -900.0)
const MAX_THROW_SPEED := 2500.0
const BOUNCE := 0.35
const MIN_BOUNCE_SPEED := 600.0
const THROW_SAMPLE_WINDOW := 0.1  # seconds of drag history used to compute throw velocity

## Art is drawn at 1 art pixel = SCALE screen pixels. The window is 40x32 art pixels.
const SCALE := 4.0
const FOOT_ORIGIN := Vector2(12, 10)  # top-left of the 16x22 pilot canvas when on foot
const CAR_ORIGIN := Vector2(4, 12)  # top-left of the 32x20 car canvas
const PILOT_IN_CAR := Vector2(7, 8)
## Clickable areas in art pixels (left, top, right, bottom); symmetric so flipping doesn't matter.
const FOOT_HITBOX := Rect2(13, 14, 14, 18)
const CAR_HITBOX := Rect2(4, 13, 32, 19)
const SKIN := Color("f2c9a0")
const OUTLINE := Color("1b1b2f")

## Typing makes the buddy excited: it starts moving and goes faster.
const HEAT_PER_KEY := 0.05
const MAX_HEAT := 1.5
const HEAT_DECAY := 0.6
const POPUP_INTERVAL := 0.4
const POPUP_LIFETIME := 1.0

const PILOT_IDLE := preload("res://art/pilot_idle.png")
const PILOT_WALK := preload("res://art/pilot_walk.png")
const CAR_PAINT := preload("res://art/car_paint.png")
const CAR_DETAILS := [preload("res://art/car_details_0.png"), preload("res://art/car_details_1.png")]
const Garage := preload("res://scripts/garage.gd")

enum MenuItem { GARAGE, QUIT }

var state := State.FALL
var state_time := 0.0
var state_duration := 0.0
var velocity := Vector2.ZERO
var facing := 1.0
var anim_time := 0.0
var wheel_phase := 0.0
var blink := 0.0
var next_blink := 2.0
var heat := 0.0

var _pos := Vector2.ZERO  # sub-pixel window position; the real window position is integer
var _drag_offset := Vector2.ZERO
var _drag_history: Array = []  # [time, mouse_position] samples

var _in_car := false
var _hat: Texture2D
var _suit: Texture2D
var _paint := Color.WHITE

var _puffs: Array = []  # {pos: Vector2 (art px), vel: Vector2, age: float}
var _puff_timer := 0.0
var _popups: Array = []  # {text: String, age: float}
var _pending_coins := 0
var _popup_timer := 0.0

var _menu := PopupMenu.new()
var _garage := Garage.new()

@onready var _window := get_window()


func _ready() -> void:
	get_viewport().transparent_bg = true
	_pos = Vector2(_window.position)

	_menu.add_item("Garage…", MenuItem.GARAGE)
	_menu.add_separator()
	_menu.add_item("Quit", MenuItem.QUIT)
	_menu.id_pressed.connect(_on_menu_item)
	add_child(_menu)
	add_child(_garage)

	GameState.loadout_changed.connect(_apply_loadout)
	KeyCounter.keys_typed.connect(_on_keys_typed)
	_apply_loadout()
	_set_state(State.FALL)


func _process(delta: float) -> void:
	anim_time += delta
	state_time += delta
	heat = maxf(heat - HEAT_DECAY * delta, 0.0)
	_update_blink(delta)

	match state:
		State.IDLE:
			_process_idle()
		State.WALK:
			_process_walk(delta)
		State.FALL:
			_process_fall(delta)
		State.DRAG:
			_process_drag()

	_update_effects(delta)
	queue_redraw()


func _input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb == null:
		return

	if mb.button_index == MOUSE_BUTTON_LEFT:
		if mb.pressed and mb.double_click:
			_jump()
		elif mb.pressed:
			_drag_offset = Vector2(DisplayServer.mouse_get_position()) - _pos
			_drag_history.clear()
			_set_state(State.DRAG)
		elif state == State.DRAG:
			_release()
	elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
		_menu.popup(Rect2i(DisplayServer.mouse_get_position(), Vector2i.ZERO))


func _on_menu_item(id: int) -> void:
	match id:
		MenuItem.GARAGE:
			_garage.open()
		MenuItem.QUIT:
			GameState.save_game()
			get_tree().quit()


func _on_keys_typed(count: int) -> void:
	heat = minf(heat + count * HEAT_PER_KEY, MAX_HEAT)
	_pending_coins += count


func _apply_loadout() -> void:
	_in_car = GameState.loadout.vehicle == "car"
	var hat_path: String = GameState.equipped("hat").texture
	var suit_path: String = GameState.equipped("suit").texture
	_hat = load(hat_path) if hat_path else null
	_suit = load(suit_path) if suit_path else null
	_paint = Color(GameState.equipped("paint").color)
	_update_passthrough()


# --- States -----------------------------------------------------------------

func _set_state(new_state: State) -> void:
	state = new_state
	state_time = 0.0
	match new_state:
		State.IDLE:
			velocity = Vector2.ZERO
			state_duration = randf_range(1.5, 4.0)
		State.WALK:
			state_duration = randf_range(3.0, 8.0) if _in_car else randf_range(2.0, 6.0)
			facing = [-1.0, 1.0].pick_random()


func _process_idle() -> void:
	if not _on_floor():
		_set_state(State.FALL)
	elif state_time > state_duration or heat > 0.4:
		_set_state(State.WALK)


func _process_walk(delta: float) -> void:
	if not _on_floor():
		_set_state(State.FALL)
		return

	var bounds := _bounds()
	_pos.x += facing * _move_speed() * delta
	if _pos.x <= bounds.position.x or _pos.x >= bounds.end.x:
		_pos.x = clampf(_pos.x, bounds.position.x, bounds.end.x)
		facing = -facing
	_apply_position()

	# Keep going while being typed at.
	if state_time > state_duration and heat < 0.2:
		_set_state(State.IDLE)


func _process_fall(delta: float) -> void:
	var bounds := _bounds()
	velocity.y += GRAVITY * delta
	_pos += velocity * delta

	# Bounce off the screen edges and ceiling.
	if _pos.x < bounds.position.x:
		_pos.x = bounds.position.x
		velocity.x = absf(velocity.x) * BOUNCE
	elif _pos.x > bounds.end.x:
		_pos.x = bounds.end.x
		velocity.x = -absf(velocity.x) * BOUNCE
	if _pos.y < bounds.position.y:
		_pos.y = bounds.position.y
		velocity.y = absf(velocity.y) * BOUNCE

	if _pos.y >= bounds.end.y:
		_pos.y = bounds.end.y
		_spawn_dust()
		if velocity.y > MIN_BOUNCE_SPEED:
			velocity.y = -velocity.y * BOUNCE
			velocity.x *= 0.7
		else:
			_set_state(State.IDLE)

	if velocity.x != 0.0:
		facing = signf(velocity.x)
	_apply_position()


func _process_drag() -> void:
	var mouse := Vector2(DisplayServer.mouse_get_position())
	_pos = mouse - _drag_offset
	_apply_position()

	_drag_history.append([anim_time, mouse])
	while _drag_history.size() > 2 and anim_time - _drag_history[0][0] > THROW_SAMPLE_WINDOW:
		_drag_history.pop_front()


func _release() -> void:
	velocity = Vector2.ZERO
	if _drag_history.size() >= 2:
		var first: Array = _drag_history.front()
		var last: Array = _drag_history.back()
		var dt: float = last[0] - first[0]
		if dt > 0.0:
			velocity = ((last[1] - first[1]) / dt).limit_length(MAX_THROW_SPEED)
	_set_state(State.FALL)


func _jump() -> void:
	velocity = Vector2(JUMP_VELOCITY.x * facing, JUMP_VELOCITY.y)
	_set_state(State.FALL)


func _move_speed() -> float:
	var base := GameState.car_speed() if _in_car else WALK_SPEED
	return base * (1.0 + heat * 0.6)


# --- Window helpers ---------------------------------------------------------

## The range the window's top-left corner may occupy on the current screen,
## excluding the taskbar / dock.
func _bounds() -> Rect2:
	var usable := Rect2(DisplayServer.screen_get_usable_rect(_window.current_screen))
	return Rect2(usable.position, usable.size - Vector2(_window.size))


func _on_floor() -> bool:
	return absf(_pos.y - _bounds().end.y) < 1.0


func _apply_position() -> void:
	_window.position = Vector2i(_pos.round())


## Only the buddy catches the mouse; the rest of the window is click-through.
func _update_passthrough() -> void:
	var box := CAR_HITBOX if _in_car else FOOT_HITBOX
	_window.mouse_passthrough_polygon = PackedVector2Array([
		box.position * SCALE,
		Vector2(box.end.x, box.position.y) * SCALE,
		box.end * SCALE,
		Vector2(box.position.x, box.end.y) * SCALE,
	])


func _update_blink(delta: float) -> void:
	blink = maxf(blink - delta, 0.0)
	next_blink -= delta
	if next_blink <= 0.0:
		blink = 0.12
		next_blink = randf_range(2.0, 5.0)


# --- Effects ----------------------------------------------------------------

func _update_effects(delta: float) -> void:
	var moving := state == State.WALK or (state == State.DRAG and _in_car)
	if _in_car and moving:
		wheel_phase += delta * (_move_speed() / 20.0 if state == State.WALK else 15.0)
		_puff_timer -= delta
		if _puff_timer <= 0.0:
			_puff_timer = 0.18 / (1.0 + heat)
			_puffs.append({pos = CAR_ORIGIN + Vector2(0, 14), vel = Vector2(-10, -4), age = 0.0})

	for puff in _puffs:
		puff.age += delta
		puff.pos += puff.vel * delta
	_puffs = _puffs.filter(func(p): return p.age < 0.8)

	_popup_timer -= delta
	if _pending_coins > 0 and _popup_timer <= 0.0:
		_popups.append({text = "+%d" % _pending_coins, age = 0.0})
		_pending_coins = 0
		_popup_timer = POPUP_INTERVAL
	for popup in _popups:
		popup.age += delta
	_popups = _popups.filter(func(p): return p.age < POPUP_LIFETIME)


func _spawn_dust() -> void:
	var feet := CAR_ORIGIN + Vector2(16, 19) if _in_car else FOOT_ORIGIN + Vector2(8, 21)
	for dir in [-1.0, 1.0]:
		_puffs.append({pos = feet + Vector2(dir * 4, 0), vel = Vector2(dir * 14, -3), age = 0.2})


# --- Drawing ----------------------------------------------------------------

func _draw() -> void:
	# Draw in art pixels, mirrored when facing left.
	var mirror := facing < 0.0
	var width := float(_window.size.x)
	draw_set_transform(Vector2(width if mirror else 0.0, 0.0), 0.0, Vector2(-SCALE if mirror else SCALE, SCALE))

	for puff in _puffs:
		var t: float = puff.age / 0.8
		var s := 1.0 + t * 2.0
		draw_rect(Rect2(puff.pos - Vector2(s, s) / 2.0, Vector2(s, s)), Color(0.85, 0.85, 0.9, 0.8 * (1.0 - t)))

	if _in_car:
		var frame := int(wheel_phase) % 2
		var bob := Vector2(0, frame) if state == State.WALK else Vector2.ZERO
		_draw_pilot(PILOT_IN_CAR + bob, PILOT_IDLE)
		draw_texture(CAR_PAINT, CAR_ORIGIN, _paint)
		draw_texture(CAR_DETAILS[frame], CAR_ORIGIN)
	else:
		var legs := PILOT_IDLE
		var hop := Vector2.ZERO
		if state == State.WALK:
			var step := int(anim_time * 8.0) % 2
			legs = PILOT_WALK if step == 0 else PILOT_IDLE
			hop.y = -step
		elif state == State.DRAG:
			legs = PILOT_WALK if int(anim_time * 12.0) % 2 == 0 else PILOT_IDLE  # kicking
		_draw_pilot(FOOT_ORIGIN + hop, legs)

	draw_set_transform(Vector2.ZERO)
	_draw_popups()


func _draw_pilot(at: Vector2, body: Texture2D) -> void:
	draw_texture(body, at)
	if _suit:
		draw_texture(_suit, at)
	if blink > 0.0 or state == State.DRAG:
		draw_rect(Rect2(at + Vector2(8, 10), Vector2(1, 2)), SKIN)
		draw_rect(Rect2(at + Vector2(10, 10), Vector2(1, 2)), SKIN)
		draw_rect(Rect2(at + Vector2(8, 11), Vector2(1, 1)), OUTLINE)
		draw_rect(Rect2(at + Vector2(10, 11), Vector2(1, 1)), OUTLINE)
	if _hat:
		draw_texture(_hat, at)


func _draw_popups() -> void:
	var font := ThemeDB.fallback_font
	var width := float(_window.size.x)
	for popup in _popups:
		var t: float = popup.age / POPUP_LIFETIME
		var pos := Vector2(0.0, 40.0 - t * 24.0)
		var alpha := 1.0 - t * t
		draw_string_outline(font, pos, popup.text, HORIZONTAL_ALIGNMENT_CENTER, width, 16, 4, Color(OUTLINE, alpha))
		draw_string(font, pos, popup.text, HORIZONTAL_ALIGNMENT_CENTER, width, 16, Color(1.0, 0.85, 0.3, alpha))
