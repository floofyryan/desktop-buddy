extends Vehicle
## Parks on the taskbar, takes off, flies laps of the screen with the odd
## loop-the-loop, then lands. Double-click: take off, or loop while flying.

enum Phase { PARKED, TAKEOFF, CRUISE, LOOP, LANDING, ROLLOUT }

const LOOP_TIME := 1.6
const LOOP_CHANCE_PER_SECOND := 1.0 / 12.0

var phase := Phase.PARKED
var air_speed := 0.0
var _flight_time := 0.0
var _flight_duration := 0.0
var _target_y := 0.0
var _loop_angle := 0.0
var _prop := 0.0
var _trail_timer := 0.0


func setup() -> void:
	front = load_frames("plane", "front")
	origin = Vector2(6, 21)
	pilot_at = Vector2(16, 10)
	hold_up = Vector2(1, -4.5)  # the front hand, over the side
	body = Rect2(6, 14, 36, 23)
	pivot = Vector2(24, 24)
	exhaust = Vector2(7, 27)
	speed = 150.0


func start() -> void:
	if buddy.on_floor():
		_set_phase(Phase.PARKED)
	else:
		air_speed = current_speed() * 0.6
		_set_phase(Phase.CRUISE)


## Navigation lights: green on the wing tip, and a red beacon on the tail
## that blinks.
func draw_lights(strength: float) -> void:
	draw_light(Vector2(32.0, 30.75), Color(0.45, 1.0, 0.5), strength)
	if fmod(buddy.anim_time, 1.2) < 0.18:
		draw_light(Vector2(7.5, 21.5), Color(1.0, 0.3, 0.3), strength, 2.4)
	draw_light(Vector2(39.5, 28.75), Color(1.0, 0.95, 0.8), strength * 0.7, 1.2)


func chatter() -> Array:
	return ["Wheee!", "Up, up and away!", "Nice view from up here.", "Barrel roll!"]


func is_moving() -> bool:
	return phase != Phase.PARKED


func is_resting() -> bool:
	return phase == Phase.PARKED


func rest() -> void:
	if phase in [Phase.TAKEOFF, Phase.CRUISE, Phase.LOOP]:
		_set_phase(Phase.LANDING)


func on_double_click() -> void:
	match phase:
		Phase.PARKED:
			_set_phase(Phase.TAKEOFF)
		Phase.CRUISE, Phase.TAKEOFF, Phase.LANDING:
			_set_phase(Phase.LOOP)


func on_release(velocity: Vector2) -> void:
	if buddy.on_floor():
		_set_phase(Phase.PARKED)
		return
	if velocity.length() < 100.0 and phase != Phase.PARKED:
		return  # Just a click (e.g. the first half of a double-click): carry on flying.
	if absf(velocity.x) > 50.0:
		buddy.facing = signf(velocity.x)
	air_speed = clampf(absf(velocity.x), 80.0, current_speed())
	_set_phase(Phase.CRUISE)
	_target_y = buddy.pos.y


func process(delta: float) -> void:
	motion_time += delta
	var bounds := buddy.bounds()
	var cruise := current_speed()
	match phase:
		Phase.PARKED:
			rotation = 0.0
			if not buddy.on_floor():
				air_speed = cruise * 0.5
				_set_phase(Phase.CRUISE)
			elif buddy.typing_rate > GO_RATE:  # only takes off when typed at
				_set_phase(Phase.TAKEOFF)

		Phase.TAKEOFF:
			air_speed = move_toward(air_speed, cruise, cruise * 0.8 * delta)
			_fly_forward(delta, bounds)
			if air_speed > cruise * 0.6:
				buddy.pos.y -= air_speed * 0.5 * delta
				rotation = lerp_angle(rotation, -0.35, 4.0 * delta)
			if buddy.pos.y < bounds.end.y - 80.0:
				_set_phase(Phase.CRUISE)

		Phase.CRUISE:
			_flight_time += delta
			air_speed = move_toward(air_speed, cruise, 100.0 * delta)
			var want_y := _target_y + sin(_flight_time * 0.8) * 30.0
			var climb := clampf((want_y - buddy.pos.y) * 1.5, -air_speed * 0.6, air_speed * 0.6)
			buddy.pos.y += climb * delta
			rotation = lerp_angle(rotation, atan2(climb, air_speed), 5.0 * delta)
			_fly_forward(delta, bounds)
			if randf() < delta / 6.0:
				_target_y = _random_altitude(bounds)
			if randf() < delta * LOOP_CHANCE_PER_SECOND * (1.0 + buddy.heat):
				_set_phase(Phase.LOOP)
			elif _flight_time > _flight_duration and buddy.typing_rate < STOP_RATE:
				_set_phase(Phase.LANDING)

		Phase.LOOP:
			_loop_angle -= delta * TAU / LOOP_TIME
			rotation = _loop_angle
			buddy.pos += Vector2(buddy.facing * cos(_loop_angle), sin(_loop_angle)) * air_speed * delta
			buddy.pos = buddy.pos.clamp(bounds.position, bounds.end)
			if _loop_angle <= -TAU:
				rotation = 0.0
				_set_phase(Phase.CRUISE)

		Phase.LANDING:
			air_speed = move_toward(air_speed, cruise * 0.6, 60.0 * delta)
			buddy.pos.y += 70.0 * delta
			rotation = lerp_angle(rotation, atan2(70.0, air_speed) * 0.5, 3.0 * delta)
			_fly_forward(delta, bounds)
			if buddy.pos.y >= bounds.end.y:
				buddy.pos.y = bounds.end.y
				landed(200.0)
				_set_phase(Phase.ROLLOUT)

		Phase.ROLLOUT:
			rotation = lerp_angle(rotation, 0.0, 8.0 * delta)
			air_speed = move_toward(air_speed, 0.0, 90.0 * delta)
			_fly_forward(delta, bounds)
			if air_speed == 0.0:
				_set_phase(Phase.PARKED)

	buddy.apply_position()


func animate(delta: float) -> void:
	if phase != Phase.PARKED or buddy.is_dragged():
		_prop += delta * 25.0
		frame = int(_prop) % 2
		_trail_timer -= delta
		if phase != Phase.ROLLOUT and _trail_timer <= 0.0:
			_trail_timer = 0.15
			buddy.spawn(exhaust, Vector2(-15, 0), Color(1, 1, 1, 0.5), 0.6, 1.0, 1.0)


func _set_phase(new_phase: Phase) -> void:
	phase = new_phase
	motion_time = 0.0
	match new_phase:
		Phase.PARKED:
			air_speed = 0.0
			rotation = 0.0
			motion_duration = randf_range(4.0, 10.0)
		Phase.TAKEOFF:
			buddy.facing = [-1.0, 1.0].pick_random()
			Sfx.play("engine")
		Phase.CRUISE:
			_flight_time = 0.0
			_flight_duration = randf_range(20.0, 60.0)
			_target_y = _random_altitude(buddy.bounds())
		Phase.LOOP:
			_loop_angle = minf(rotation, 0.0)
			Sfx.play("whee")


func _random_altitude(bounds: Rect2) -> float:
	return randf_range(bounds.position.y + 40.0, maxf(bounds.position.y + 41.0, bounds.end.y - 160.0))


func _fly_forward(delta: float, bounds: Rect2) -> void:
	buddy.pos.x += buddy.facing * air_speed * delta
	if buddy.pos.x <= bounds.position.x or buddy.pos.x >= bounds.end.x:
		buddy.pos.x = clampf(buddy.pos.x, bounds.position.x, bounds.end.x)
		buddy.facing = -buddy.facing
