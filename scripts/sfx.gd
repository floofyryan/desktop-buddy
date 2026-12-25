extends Node
## Autoload: tiny retro sound effects, synthesized at startup (no audio files).
## Sfx.play("honk"). Respects the Mute setting.
##
## Vehicles also hum while you type: Sfx.set_engine() plays a quiet loop for
## the vehicle (ENGINES), fading in and out, a little higher at full throttle.

const RATE := 22050
const VOICES := 4
## The same sound isn't started again within this many ms, and never on more
## than two voices at once, so a burst of events can't pile up into a din.
const REPEAT_GAP_MS := 150
const MAX_SAME := 2

## How each vehicle sounds while it's going: a 1-second loop.
const ENGINES := {
	car = {wave = "saw", hz = 55, chug = 8, volume = 0.35},
	boat = {wave = "square", hz = 70, chug = 5, volume = 0.22},
	plane = {wave = "saw", hz = 110, chug = 30, volume = 0.28},
	spaceship = {wave = "sine", hz = 240, wobble = 3, volume = 0.3},
	carpet = {wave = "sine", hz = 880, wobble = 6, volume = 0.12},
	skateboard = {wave = "noise", rumble = true, volume = 0.3},
	bike = {wave = "tick", hz = 9, volume = 0.35},
	surfboard = {wave = "noise", rumble = true, volume = 0.18},
	steamer = {wave = "noise", rumble = true, chug = 3, volume = 0.32},
	snowmobile = {wave = "saw", hz = 85, chug = 22, volume = 0.26},
	balloon = {wave = "noise", rumble = true, chug = 1, volume = 0.12},
	airboat = {wave = "saw", hz = 95, chug = 40, volume = 0.24},
	offroad = {wave = "saw", hz = 60, chug = 14, volume = 0.26},
	lobsterboat = {wave = "saw", hz = 50, chug = 9, volume = 0.24},
	train = {wave = "noise", rumble = true, chug = 5, volume = 0.3},
	ferry = {wave = "saw", hz = 45, chug = 6, volume = 0.22},
	tube = {wave = "noise", rumble = true, volume = 0.1},
	freighter = {wave = "saw", hz = 38, chug = 4, volume = 0.24},
	wagon = {wave = "noise", rumble = true, chug = 3, volume = 0.12},
	horse = {wave = "tick", hz = 5, volume = 0.3},
	glider = {wave = "noise", rumble = true, volume = 0.08},
	touring = {wave = "square", hz = 42, chug = 6, volume = 0.22},
	dogsled = {wave = "noise", rumble = true, volume = 0.09},
	outrigger = {wave = "noise", rumble = true, volume = 0.06},
	snowcoach = {wave = "saw", hz = 40, chug = 8, volume = 0.22},
	buggy = {wave = "square", hz = 70, chug = 18, volume = 0.2},
}
const ENGINE_DB := -22.0

var _sounds := {}
var _engine_player: AudioStreamPlayer
var _engines := {}
var _engine_id := ""
var _engine_target := 0.0
var _engine_level := 0.0
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _last_played := {}  # sound -> Time.get_ticks_msec() it last started


## The volume set on the master bus (Settings: Volume, 0 to 1).
var _volume := -1.0


func _ready() -> void:
	for i in VOICES:
		var player := AudioStreamPlayer.new()
		player.volume_db = -10.0
		add_child(player)
		_players.append(player)

	# Each sound is a list of [start Hz, end Hz, seconds] segments; 0 Hz is a rest.
	# They're made the first time they're played (making them all at once
	# slowed start-up down), as are the engine loops.
	_sounds = {
		jump = func(): return _synth("square", [[300, 700, 0.14]]),
		land = func(): return _synth("noise", [[0, 0, 0.06]], 0.35),
		honk = func(): return _synth("square", [[440, 430, 0.09], [0, 0, 0.05], [440, 430, 0.14]]),
		bell = func(): return _synth("sine", [[1760, 1760, 0.06], [0, 0, 0.04], [1760, 1700, 0.3]], 0.5),
		horn = func(): return _synth("saw", [[150, 145, 0.5]], 0.5),
		whistle = func(): return _synth("sine", [[740, 740, 0.15], [0, 0, 0.06], [740, 720, 0.5]], 0.4),
		engine = func(): return _synth("saw", [[70, 140, 0.35]], 0.4),
		zap = func(): return _synth("square", [[1400, 180, 0.25]], 0.5),
		roar = func(): return _synth("noise", [[0, 0, 0.5]], 0.5),
		whee = func(): return _synth("sine", [[400, 950, 0.3]]),
		coin = func(): return _synth("square", [[988, 988, 0.07], [1319, 1319, 0.18]], 0.5),
		unlock = func(): return _synth("square", [[523, 523, 0.08], [659, 659, 0.08], [784, 784, 0.08], [1047, 1047, 0.25]], 0.5),
		achievement = func(): return _synth("square", [[392, 392, 0.1], [523, 523, 0.1], [659, 659, 0.1], [784, 784, 0.1], [1047, 1047, 0.35]], 0.5),
		yawn = func(): return _synth("sine", [[500, 220, 0.6]]),
		pick = func(): return _synth("sine", [[660, 990, 0.06]], 0.35),
		nope = func(): return _synth("square", [[220, 170, 0.1]], 0.25),
		postcard = func(): return _synth("sine", [[784, 784, 0.08], [988, 988, 0.08], [1175, 1175, 0.08], [1568, 1568, 0.3]], 0.45),
		paper = func(): return _synth("noise", [[0, 0, 0.05], [0, 0, 0.12]], 0.25),
		zoom_in = func(): return _synth("sine", [[520, 780, 0.06]], 0.3),
		zoom_out = func(): return _synth("sine", [[780, 520, 0.06]], 0.3),
		burner = func(): return _synth("noise", [[0, 0, 0.7]], 0.45),
		thunder = func(): return _synth("rumble", [[0, 0, 1.6]], 0.8),
		firework = func(): return _synth("noise", [[0, 0, 0.3]], 0.35),
		# The Garage's controls: a plank pressed, a switch flicked, the odometer turning.
		thunk = func(): return _synth("sine", [[210, 80, 0.07]], 0.4),
		click = func(): return _synth("square", [[2400, 2000, 0.008], [0, 0, 0.03], [1700, 1500, 0.01]], 0.12),
		tick = func(): return _synth("noise", [[0, 0, 0.012]], 0.08),
		giggle = func(): return _synth("sine", [[800, 1000, 0.06], [0, 0, 0.03], [900, 1150, 0.06], [0, 0, 0.03], [1000, 1300, 0.08]]),
		# Your companion's tricks, and eating from its bowl in the garage.
		splash = func(): return _synth("noise", [[0, 0, 0.05], [0, 0, 0.25]], 0.3),
		munch = func(): return _synth("noise", [[0, 0, 0.03], [0, 0, 0.05], [0, 0, 0.03], [0, 0, 0.05], [0, 0, 0.03]], 0.2),
		kibble = func(): return _synth("noise", [[0, 0, 0.02], [0, 0, 0.01], [0, 0, 0.02], [0, 0, 0.01], [0, 0, 0.02],
				[0, 0, 0.01], [0, 0, 0.03]], 0.22),
		# Fishing (Fishing): the line whizzing out, the bobber landing, a
		# bite, and the reel clicking round as a fish comes in.
		cast = func(): return _synth("noise", [[0, 0, 0.18]], 0.18),
		plop = func(): return _synth("sine", [[380, 160, 0.09]], 0.4),
		bite = func(): return _synth("sine", [[1200, 900, 0.05], [0, 0, 0.04], [1250, 950, 0.06]], 0.45),
		reel = func(): return _synth("square", [[1800, 1800, 0.01], [0, 0, 0.04], [1800, 1800, 0.01], [0, 0, 0.04],
				[1800, 1800, 0.01], [0, 0, 0.04], [1800, 1800, 0.01], [0, 0, 0.04], [1800, 1800, 0.01]], 0.12),
		# The night sky (NightSky): a shooting star, and the chime of a wish.
		shoot = func(): return _synth("sine", [[2600, 1400, 0.35]], 0.12),
		wish = func(): return _synth("sine", [[1568, 1568, 0.08], [2093, 2093, 0.08], [2637, 2637, 0.08], [3136, 3136, 0.4]], 0.3),
		# The companions, when you click them (Companion.VOICES).
		bark = func(): return _synth("square", [[520, 300, 0.07], [0, 0, 0.06], [560, 320, 0.09]], 0.35),
		meow = func(): return _synth("sine", [[600, 950, 0.12], [950, 520, 0.28]], 0.45),
		chitter = func(): return _synth("square", [[1200, 1500, 0.03], [0, 0, 0.02], [1250, 1550, 0.03], [0, 0, 0.02],
				[1300, 1600, 0.03], [0, 0, 0.02], [1250, 1500, 0.04]], 0.2),
		groan = func(): return _synth("saw", [[170, 200, 0.12], [200, 150, 0.22]], 0.3),
		chirp = func(): return _synth("sine", [[1900, 1800, 0.22]], 0.4),
		thump = func(): return _synth("rumble", [[0, 0, 0.06], [0, 0, 0.08], [0, 0, 0.07]], 0.8),
		goose = func(): return _synth("saw", [[340, 300, 0.13], [0, 0, 0.05], [350, 290, 0.18]], 0.35),
		nene = func(): return _synth("sine", [[520, 470, 0.12], [0, 0, 0.06], [540, 480, 0.14]], 0.35),
		squeak = func(): return _synth("sine", [[1300, 1700, 0.07], [0, 0, 0.02], [1500, 1950, 0.08]], 0.35),
		hiss = func(): return _synth("noise", [[0, 0, 0.35]], 0.2),
		grunt = func(): return _synth("saw", [[95, 70, 0.28]], 0.5),
		clack = func(): return _synth("square", [[260, 240, 0.03], [0, 0, 0.03], [260, 240, 0.03], [0, 0, 0.03],
				[260, 230, 0.04]], 0.25),
		yip = func(): return _synth("sine", [[1500, 900, 0.07], [0, 0, 0.05], [1500, 900, 0.08]], 0.4),
		howl = func(): return _synth("sine", [[420, 620, 0.25], [620, 600, 0.5], [600, 430, 0.35]], 0.4),
		coo = func(): return _synth("sine", [[520, 470, 0.12], [0, 0, 0.06], [480, 430, 0.12], [0, 0, 0.06], [440, 380, 0.16]], 0.4),
		bleat = func(): return _synth("saw", [[480, 520, 0.06], [520, 470, 0.08], [500, 530, 0.06], [530, 460, 0.1],
				[480, 420, 0.14]], 0.3),
	}


	_engine_player = AudioStreamPlayer.new()
	_engine_player.volume_db = -80.0
	add_child(_engine_player)


func _process(delta: float) -> void:
	var volume: float = GameState.settings.get("volume", 1.0)
	if volume != _volume:
		_volume = volume
		AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.0001)))
	var target := _engine_target if not GameState.quiet() and GameState.settings.engine_sounds else 0.0
	_engine_level = move_toward(_engine_level, target, delta * (2.0 if target > _engine_level else 0.8))
	if _engine_level <= 0.001:
		if _engine_player.playing:
			_engine_player.stop()
		return
	if not _engine_player.playing and _engines.has(_engine_id):
		_engine_player.stream = _engines[_engine_id]
		_engine_player.play()
	_engine_player.volume_db = ENGINE_DB + linear_to_db(_engine_level)


## The engine of `vehicle_id` (silent for ones without one), at `level`
## (0 off, 1 cruising) and `pitch` (1 normal).
func set_engine(vehicle_id: String, level: float, pitch := 1.0) -> void:
	if vehicle_id != _engine_id:
		_engine_id = vehicle_id
		_engine_player.stop()
		_engine_level = 0.0
	if ENGINES.has(vehicle_id) and not _engines.has(vehicle_id):
		_engines[vehicle_id] = _engine_loop(ENGINES[vehicle_id])
	_engine_target = level if _engines.has(vehicle_id) else 0.0
	_engine_player.pitch_scale = pitch


func play(sound: String) -> void:
	if GameState.quiet() or not _sounds.has(sound):
		return
	if _sounds[sound] is Callable:
		_sounds[sound] = _sounds[sound].call()
	if not may_play(sound, Time.get_ticks_msec()):
		return
	_last_played[sound] = Time.get_ticks_msec()
	var player := _players[_next]
	_next = (_next + 1) % VOICES
	player.stream = _sounds[sound]
	player.play()


## Whether `sound` may start at `now_ms`: not straight after itself, and not
## while it already sounds on MAX_SAME voices.
func may_play(sound: String, now_ms: int) -> bool:
	if _last_played.has(sound) and now_ms - _last_played[sound] < REPEAT_GAP_MS:
		return false
	var same := 0
	for player in _players:
		if player.playing and player.stream == _sounds.get(sound):
			same += 1
	return same < MAX_SAME


## One second of an engine sound, made to loop without a click: every
## frequency is a whole number of Hz.
func _engine_loop(spec: Dictionary) -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	var smooth := 0.0
	for i in RATE:
		var t := float(i) / RATE
		var value := 0.0
		match spec.wave:
			"saw":
				value = fmod(t * spec.hz, 1.0) * 2.0 - 1.0
			"square":
				value = 1.0 if fmod(t * spec.hz, 1.0) < 0.5 else -1.0
			"sine":
				value = sin(TAU * spec.hz * t + spec.get("wobble", 0) * sin(TAU * 4.0 * t))
			"noise":
				# Low rumble: noise smoothed into a hum.
				smooth = lerpf(smooth, randf_range(-1.0, 1.0), 0.04)
				value = smooth * 4.0
			"tick":
				var phase := fmod(t * spec.hz, 1.0)
				value = randf_range(-1.0, 1.0) * maxf(0.0, 1.0 - phase * 40.0)
		if spec.has("chug"):
			value *= 0.65 + 0.35 * sin(TAU * spec.chug * t)
		samples.append(clampf(value, -1.0, 1.0) * spec.volume)
	var stream := _to_stream(samples)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = samples.size()
	return stream


func _synth(wave: String, segments: Array, volume := 0.6) -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	var phase := 0.0
	var low := 0.0  # for "rumble": noise with the hiss taken out
	for seg in segments:
		var count := int(seg[2] * RATE)
		for i in count:
			var t := float(i) / count
			var freq := lerpf(seg[0], seg[1], t)
			phase = fmod(phase + freq / RATE, 1.0)
			var value := 0.0
			if wave == "noise":
				value = randf_range(-1.0, 1.0)
			elif wave == "rumble":
				low += (randf_range(-1.0, 1.0) - low) * 0.04
				value = clampf(low * 5.0, -1.0, 1.0)
			elif seg[0] > 0:
				match wave:
					"square":
						value = 1.0 if phase < 0.5 else -1.0
					"saw":
						value = phase * 2.0 - 1.0
					_:
						value = sin(phase * TAU)
			# 5 ms attack, then fade out over the segment.
			var envelope := minf(1.0, i / (RATE * 0.005)) * (1.0 - t)
			samples.append(value * envelope * volume)

	return _to_stream(samples)


func _to_stream(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	return stream
