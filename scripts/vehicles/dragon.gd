extends Vehicle
## Flaps around the screen on a wavy path and perches on the taskbar to rest.
## Breathes fire while you're on a typing combo, or when double-clicked.

enum Phase { PERCHED, FLYING, LANDING }

const WING_UP := 0
const WING_LEVEL := 1
const MOUTH := Vector2(43, 25)
const FIRE_COLORS := [Color("fff3a0"), Color("f5c542"), Color("f08a24"), Color("d8343b")]

var phase := Phase.PERCHED
var _flap := 0.0
var _fire_time := 0.0
var _fire_timer := 0.0
var _flight_time := 0.0
var _flight_duration := 0.0
var _target_y := 0.0


func setup() -> void:
	back = load_frames("dragon", "back")
	front = load_frames("dragon", "front")
	origin = Vector2(4, 18)
	pilot_at = Vector2(12, 11)
	hold_up = Vector2(1, -5)  # the front hand, over the side
	body = Rect2(4, 13, 40, 26)
	pivot = Vector2(24, 28)
	exhaust = MOUTH
	speed = 110.0
	lamps = [[Vector2(37.75, 22.25), Color(1.0, 0.75, 0.3), 1.2, STEADY]]


func start() -> void:
	_set_phase(Phase.PERCHED if buddy.on_floor() else Phase.FLYING)


func chatter() -> Array:
	return ["Rawr!", "Who wants a barbecue?", "Dragons rule!", "*flap flap*"]


func is_moving() -> bool:
	return phase != Phase.PERCHED


func is_resting() -> bool:
	return phase == Phase.PERCHED


func rest() -> void:
	if phase == Phase.FLYING:
		_set_phase(Phase.LANDING)


func on_release(_velocity: Vector2) -> void:
	_set_phase(Phase.PERCHED if buddy.on_floor() else Phase.FLYING)
	_target_y = buddy.pos.y


func on_double_click() -> void:
	_fire_time = 1.2
	Sfx.play("roar")


func process(delta: float) -> void:
	motion_time += delta
	var bounds := buddy.bounds()
	match phase:
		Phase.PERCHED:
			if not buddy.on_floor():
				_set_phase(Phase.FLYING)
			elif buddy.typing_rate > GO_RATE:  # only takes off when typed at
				buddy.facing = [-1.0, 1.0].pick_random()
				_set_phase(Phase.FLYING)
				_target_y = bounds.end.y - 150.0

		Phase.FLYING:
			_flight_time += delta
			_fly_forward(delta, bounds)
			var want_y := _target_y + sin(_flight_time * 1.6) * 40.0
			buddy.pos.y += clampf((want_y - buddy.pos.y) * 2.0, -150.0, 150.0) * delta
			if randf() < delta / 5.0:
				_target_y = randf_range(bounds.position.y + 40.0, maxf(bounds.position.y + 41.0, bounds.end.y - 120.0))
			if _flight_time > _flight_duration and buddy.typing_rate < STOP_RATE:
				_set_phase(Phase.LANDING)

		Phase.LANDING:
			_fly_forward(delta * 0.6, bounds)
			buddy.pos.y += 90.0 * delta
			if buddy.pos.y >= bounds.end.y:
				landed(200.0)
				_set_phase(Phase.PERCHED)

	buddy.pos = buddy.pos.clamp(bounds.position, bounds.end)
	buddy.apply_position()


func animate(delta: float) -> void:
	if phase == Phase.PERCHED and not buddy.is_dragged():
		frame = WING_LEVEL
	else:
		_flap += delta * (5.0 + buddy.heat * 4.0)
		frame = int(_flap) % 2

	_fire_time = maxf(_fire_time - delta, 0.0)
	if _fire_time > 0.0 or (GameState.combo_tier > 0 and phase != Phase.PERCHED):
		_fire_timer -= delta
		if _fire_timer <= 0.0:
			_fire_timer = 0.04
			buddy.spawn(MOUTH, Vector2(randf_range(25, 40), randf_range(-6, 6)), FIRE_COLORS.pick_random(), 0.4, 1.0, 2.0, -15.0, true)


func _set_phase(new_phase: Phase) -> void:
	phase = new_phase
	motion_time = 0.0
	match new_phase:
		Phase.PERCHED:
			motion_duration = randf_range(5.0, 12.0)
		Phase.FLYING:
			_flight_time = 0.0
			_flight_duration = randf_range(20.0, 50.0)


func _fly_forward(delta: float, bounds: Rect2) -> void:
	buddy.pos.x += buddy.facing * current_speed() * delta
	if buddy.pos.x <= bounds.position.x or buddy.pos.x >= bounds.end.x:
		buddy.pos.x = clampf(buddy.pos.x, bounds.position.x, bounds.end.x)
		buddy.facing = -buddy.facing
