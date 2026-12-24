extends Vehicle
## Glides across the screen on a gentle wave with the odd swoop, trailing
## magic sparkles, and settles on the taskbar to rest. Double-click to whoosh up.

enum Phase { RESTING, GLIDING, LANDING }

const SPARKLES := [Color("fff3a0"), Color("f27ab8"), Color("7fe0ff"), Color.WHITE]
const SWOOP_TIME := 1.5

var phase := Phase.RESTING
var _ripple := 0.0
var _sparkle_timer := 0.0
var _flight_time := 0.0
var _flight_duration := 0.0
var _target_y := 0.0
var _swoop := 0.0  # counts down during a swoop
var _last_y := 0.0


func setup() -> void:
	front = load_frames("carpet", "front")
	origin = Vector2(6, 30)
	pilot_at = Vector2(14, 12)
	body = Rect2(6, 14, 36, 24)
	pivot = Vector2(24, 32)
	exhaust = Vector2(7, 33)
	speed = 95.0


func start() -> void:
	_set_phase(Phase.RESTING if buddy.on_floor() else Phase.GLIDING)


func chatter() -> Array:
	return ["A whole new world!", "No seatbelts needed.", "Magic!", "Mind the gap!"]


func is_moving() -> bool:
	return phase != Phase.RESTING


func is_resting() -> bool:
	return phase == Phase.RESTING


func rest() -> void:
	if phase == Phase.GLIDING:
		_set_phase(Phase.LANDING)


func on_release(_velocity: Vector2) -> void:
	_set_phase(Phase.RESTING if buddy.on_floor() else Phase.GLIDING)
	_target_y = buddy.pos.y


func on_double_click() -> void:
	Sfx.play("whee")
	if phase != Phase.GLIDING:
		_set_phase(Phase.GLIDING)
	_target_y = buddy.bounds().position.y + 60.0
	for i in 16:
		buddy.spawn(Vector2(randf_range(8, 40), 34), Vector2(randf_range(-10, 10), randf_range(10, 30)),
				SPARKLES.pick_random(), 0.8, 1.0, 0.0, 0.0, true)


func process(delta: float) -> void:
	motion_time += delta
	var bounds := buddy.bounds()
	_last_y = buddy.pos.y
	match phase:
		Phase.RESTING:
			rotation = 0.0
			if not buddy.on_floor():
				_set_phase(Phase.GLIDING)
			elif buddy.heat > 0.4:  # only takes off when typed at
				buddy.facing = [-1.0, 1.0].pick_random()
				_set_phase(Phase.GLIDING)
				_target_y = bounds.end.y - 120.0

		Phase.GLIDING:
			_flight_time += delta
			_fly_forward(delta, bounds)
			var want_y := _target_y + sin(_flight_time * 0.9) * 25.0 * Buddy.size_ratio().y
			if _swoop > 0.0:
				_swoop -= delta
				want_y += sin((1.0 - _swoop / SWOOP_TIME) * PI) * 140.0 * Buddy.size_ratio().y  # dip down and back up
			buddy.pos.y += clampf((want_y - buddy.pos.y) * 2.5, -180.0, 180.0) * delta
			if randf() < delta / 6.0:
				_target_y = randf_range(bounds.position.y + 40.0, maxf(bounds.position.y + 41.0, bounds.end.y - 160.0))
			if _swoop <= 0.0 and randf() < delta / 10.0:
				_swoop = SWOOP_TIME
			if _flight_time > _flight_duration and buddy.heat < 0.2:
				_set_phase(Phase.LANDING)

		Phase.LANDING:
			_fly_forward(delta * 0.5, bounds)
			buddy.pos.y += 70.0 * delta
			if buddy.pos.y >= bounds.end.y:
				landed(200.0)
				_set_phase(Phase.RESTING)

	buddy.pos = buddy.pos.clamp(bounds.position, bounds.end)
	# Lean into climbs and dives a little.
	var climb := (buddy.pos.y - _last_y) / maxf(delta, 0.001)
	rotation = lerp_angle(rotation, clampf(climb / 600.0, -0.2, 0.2) if phase != Phase.RESTING else 0.0, 6.0 * delta)
	buddy.apply_position()


func animate(delta: float) -> void:
	var flying := phase != Phase.RESTING or buddy.is_dragged()
	_ripple += delta * (8.0 if flying else 2.0) * (1.0 + buddy.heat)
	frame = int(_ripple) % front.size()
	offset.y = roundf(sin(buddy.anim_time * 2.0)) if flying else 0.0
	if flying:
		_sparkle_timer -= delta
		if _sparkle_timer <= 0.0:
			_sparkle_timer = 0.08
			buddy.spawn(Vector2(randf_range(6, 12), randf_range(31, 36)), Vector2(-15, randf_range(-5, 5)),
					SPARKLES.pick_random(), 0.7, 1.0, -0.5, 0.0, true)


func _set_phase(new_phase: Phase) -> void:
	phase = new_phase
	motion_time = 0.0
	match new_phase:
		Phase.RESTING:
			motion_duration = randf_range(5.0, 12.0)
		Phase.GLIDING:
			_flight_time = 0.0
			_flight_duration = randf_range(25.0, 60.0)
			_swoop = 0.0


func _fly_forward(delta: float, bounds: Rect2) -> void:
	buddy.pos.x += buddy.facing * current_speed() * delta
	if buddy.pos.x <= bounds.position.x or buddy.pos.x >= bounds.end.x:
		buddy.pos.x = clampf(buddy.pos.x, bounds.position.x, bounds.end.x)
		buddy.facing = -buddy.facing
