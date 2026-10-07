extends Node2D
## A tiny desktop pet.
##
## The whole OS window *is* the buddy: the window is small, borderless and
## transparent, and we move the window itself around the screen. A mouse
## passthrough polygon makes clicks on the empty corners fall through to
## whatever is underneath.
##
## Controls:
##   Left-drag      pick up and throw
##   Double-click   jump
##   Right-click    quit

enum State { IDLE, WALK, FALL, DRAG }

const GRAVITY := 2000.0
const WALK_SPEED := 70.0
const JUMP_VELOCITY := Vector2(200.0, -900.0)
const MAX_THROW_SPEED := 2500.0
const BOUNCE := 0.35
const MIN_BOUNCE_SPEED := 600.0
const THROW_SAMPLE_WINDOW := 0.1  # seconds of drag history used to compute throw velocity

const BODY_RADIUS := 40.0
const FOOT_MARGIN := 8.0
const BODY_COLOR := Color("7ec8e3")
const OUTLINE_COLOR := Color("2b4c5c")
const BLUSH_COLOR := Color(1.0, 0.5, 0.6, 0.5)

var state := State.FALL
var state_time := 0.0
var state_duration := 0.0
var velocity := Vector2.ZERO
var facing := 1.0
var squash := 0.0  # > 0 squashes flat (landing), < 0 stretches tall
var anim_time := 0.0
var blink := 0.0
var next_blink := 2.0

var _pos := Vector2.ZERO  # sub-pixel window position; the real window position is integer
var _drag_offset := Vector2.ZERO
var _drag_history: Array = []  # [time, mouse_position] samples

@onready var _window := get_window()


func _ready() -> void:
	get_viewport().transparent_bg = true
	_pos = Vector2(_window.position)
	_update_passthrough()
	_set_state(State.FALL)


func _process(delta: float) -> void:
	anim_time += delta
	state_time += delta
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

	squash = move_toward(squash, 0.0, delta * 3.0)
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
		get_tree().quit()


# --- States -----------------------------------------------------------------

func _set_state(new_state: State) -> void:
	state = new_state
	state_time = 0.0
	match new_state:
		State.IDLE:
			velocity = Vector2.ZERO
			state_duration = randf_range(1.5, 4.0)
		State.WALK:
			state_duration = randf_range(2.0, 6.0)
			facing = [-1.0, 1.0].pick_random()


func _process_idle() -> void:
	if not _on_floor():
		_set_state(State.FALL)
	elif state_time > state_duration:
		_set_state(State.WALK)


func _process_walk(delta: float) -> void:
	if not _on_floor():
		_set_state(State.FALL)
		return

	var bounds := _bounds()
	_pos.x += facing * WALK_SPEED * delta
	if _pos.x <= bounds.position.x or _pos.x >= bounds.end.x:
		_pos.x = clampf(_pos.x, bounds.position.x, bounds.end.x)
		facing = -facing
	_apply_position()

	if state_time > state_duration:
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
		squash = clampf(velocity.y / 2000.0, 0.1, 0.5)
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


## Only the buddy's body catches the mouse; the rest of the window is click-through.
func _update_passthrough() -> void:
	var center := _body_rest_center()
	var radius := BODY_RADIUS + 4.0
	var polygon := PackedVector2Array()
	for i in 24:
		polygon.append(center + Vector2.from_angle(TAU * i / 24.0) * radius)
	_window.mouse_passthrough_polygon = polygon


func _body_rest_center() -> Vector2:
	var size := Vector2(_window.size)
	return Vector2(size.x / 2.0, size.y - FOOT_MARGIN - BODY_RADIUS)


func _update_blink(delta: float) -> void:
	blink = maxf(blink - delta, 0.0)
	next_blink -= delta
	if next_blink <= 0.0:
		blink = 0.12
		next_blink = randf_range(2.0, 5.0)


# --- Drawing ----------------------------------------------------------------

func _draw() -> void:
	var size := Vector2(_window.size)
	var feet := Vector2(size.x / 2.0, size.y - FOOT_MARGIN)

	var scale_x := 1.0 + squash
	var scale_y := 1.0 - squash
	var hop := 0.0
	match state:
		State.WALK:
			hop = absf(sin(anim_time * 10.0)) * 4.0
		State.DRAG:
			# Dangle a little while held.
			scale_x = 0.9
			scale_y = 1.12 + sin(anim_time * 20.0) * 0.03
		State.FALL:
			if velocity.y < 0.0:
				scale_x = 0.92
				scale_y = 1.08

	var center := feet - Vector2(0.0, BODY_RADIUS * scale_y + hop)
	draw_set_transform(center, 0.0, Vector2(scale_x, scale_y))

	draw_circle(Vector2.ZERO, BODY_RADIUS + 3.0, OUTLINE_COLOR)
	draw_circle(Vector2.ZERO, BODY_RADIUS, BODY_COLOR)

	var look := facing * 6.0 if state == State.WALK else 0.0
	for eye_x in [-13.0, 13.0]:
		var eye := Vector2(eye_x + look, -6.0)
		if blink > 0.0 or state == State.DRAG:
			draw_line(eye - Vector2(5.0, 0.0), eye + Vector2(5.0, 0.0), OUTLINE_COLOR, 3.0)
		else:
			draw_circle(eye, 6.0, Color.WHITE)
			draw_circle(eye + Vector2(look * 0.3, 1.0), 3.5, OUTLINE_COLOR)

	draw_circle(Vector2(-24.0 + look, 8.0), 5.0, BLUSH_COLOR)
	draw_circle(Vector2(24.0 + look, 8.0), 5.0, BLUSH_COLOR)

	if state == State.DRAG or (state == State.FALL and velocity.y > 0.0):
		draw_circle(Vector2(look, 10.0), 4.0, OUTLINE_COLOR)  # surprised "o"
	else:
		draw_arc(Vector2(look, 6.0), 6.0, 0.3, PI - 0.3, 12, OUTLINE_COLOR, 2.5)

	draw_set_transform(Vector2.ZERO)
