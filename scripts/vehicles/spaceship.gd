extends Vehicle
## Hovers anywhere on screen, drifting between spots and sometimes coming to
## visit your mouse cursor. Double-click to warp somewhere else.

enum Phase { HOVER, VISIT, LANDING, LANDED }

const ACCELERATION := 300.0
## How far above the cursor it hovers when visiting, in screen pixels (at the usual size).
const VISIT_HEIGHT := 90.0
const SPARKLE := Color("7fe0ff")

var phase := Phase.HOVER
var _target := Vector2.ZERO
var _retarget := 0.0
var _sparkle_timer := 0.0


func setup() -> void:
	front = load_frames("spaceship", "front")
	origin = Vector2(8, 14)  # the saucer is 8 image px down its taller image
	pilot_at = Vector2(16, 13)
	hold_up = Vector2(1, -5)  # the front hand, over the side
	body = Rect2(8, 14, 32, 21)
	pivot = Vector2(24, 26)
	exhaust = Vector2(24, 34)
	speed = 120.0
	lamps = [
			[Vector2(11.25, 30.0), Color(1.0, 0.85, 0.4), 1.4, 0],
			[Vector2(15.25, 30.0), Color(1.0, 0.85, 0.4), 1.4, 1],
			[Vector2(19.25, 30.0), Color(1.0, 0.85, 0.4), 1.4, 2],
			[Vector2(23.25, 30.0), Color(1.0, 0.85, 0.4), 1.4, 3],
			[Vector2(27.25, 30.0), Color(1.0, 0.85, 0.4), 1.4, 4],
			[Vector2(31.25, 30.0), Color(1.0, 0.85, 0.4), 1.4, 5],
			[Vector2(35.25, 30.0), Color(1.0, 0.85, 0.4), 1.4, 6],
			[Vector2(24.0, 33.75), Color(0.5, 0.9, 1.0), 3.0, STEADY]]


func start() -> void:
	_target = buddy.pos
	_set_phase(Phase.HOVER)


func chatter() -> Array:
	return ["Beep boop.", "Take me to your leader.", "To infinity!", "I come in peace."]


func is_moving() -> bool:
	return phase in [Phase.HOVER, Phase.VISIT]


func is_resting() -> bool:
	return phase == Phase.LANDED


func rest() -> void:
	if phase in [Phase.HOVER, Phase.VISIT]:
		_set_phase(Phase.LANDING)


func on_release(velocity: Vector2) -> void:
	buddy.velocity = velocity * 0.5
	_set_phase(Phase.HOVER)
	_retarget = 1.5
	_target = buddy.pos


func on_double_click() -> void:
	Sfx.play("zap")
	_burst()
	var bounds := buddy.bounds()
	buddy.pos = Vector2(randf_range(bounds.position.x, bounds.end.x), randf_range(bounds.position.y, bounds.end.y - 100.0))
	buddy.velocity = Vector2.ZERO
	_target = buddy.pos
	buddy.apply_position()
	_burst()


func process(delta: float) -> void:
	motion_time += delta
	var bounds := buddy.bounds()
	match phase:
		Phase.HOVER, Phase.VISIT:
			_retarget -= delta
			if _retarget <= 0.0:
				_pick_target(bounds)
			if phase == Phase.VISIT:
				var mouse := Vector2(DisplayServer.mouse_get_position())
				_target = mouse - (pivot + Buddy.DESIGN_OFFSET) * Buddy.SCALE - Vector2(0, VISIT_HEIGHT * Buddy.size_ratio().y)
			_target = _target.clamp(bounds.position, bounds.end)
			var desired := (_target - buddy.pos).limit_length(current_speed())
			if buddy.pos.distance_to(_target) < 8.0:
				desired = Vector2.ZERO
			buddy.velocity = buddy.velocity.move_toward(desired, ACCELERATION * delta)
			buddy.pos += buddy.velocity * delta
			if absf(buddy.velocity.x) > 15.0:
				buddy.facing = signf(buddy.velocity.x)

		Phase.LANDING:
			buddy.velocity = Vector2.ZERO
			buddy.pos.y = move_toward(buddy.pos.y, bounds.end.y, 90.0 * delta)
			if buddy.pos.y >= bounds.end.y:
				landed(200.0)
				_set_phase(Phase.LANDED)

		Phase.LANDED:
			if motion_time > 3.0 or buddy.heat > 0.3:
				_set_phase(Phase.HOVER)

	buddy.pos = buddy.pos.clamp(bounds.position, bounds.end)
	buddy.apply_position()


func animate(delta: float) -> void:
	frame = int(buddy.anim_time * 3.0) % 2
	var flying := phase != Phase.LANDED
	offset.y = roundf(sin(buddy.anim_time * 3.0)) if flying else 0.0
	if flying:
		_sparkle_timer -= delta
		if _sparkle_timer <= 0.0:
			_sparkle_timer = 0.1
			buddy.spawn(Vector2(randf_range(19, 29), 33), Vector2(0, 18), SPARKLE, 0.5, 1.0, -1.0, 0.0, true)


func _set_phase(new_phase: Phase) -> void:
	phase = new_phase
	motion_time = 0.0
	_retarget = randf_range(3.0, 7.0)


func _pick_target(bounds: Rect2) -> void:
	_retarget = randf_range(4.0, 9.0)
	if randf() < 0.3 + buddy.heat * 0.3:
		phase = Phase.VISIT
	else:
		phase = Phase.HOVER
		_target = Vector2(randf_range(bounds.position.x, bounds.end.x),
				randf_range(bounds.position.y, lerpf(bounds.position.y, bounds.end.y, 0.85)))


func _burst() -> void:
	for i in 12:
		var dir := Vector2.from_angle(TAU * i / 12.0)
		buddy.spawn(pivot + dir * 6.0, dir * 40.0, SPARKLE if i % 2 else Color.WHITE, 0.5, 1.5, 0.0, 0.0, true)
