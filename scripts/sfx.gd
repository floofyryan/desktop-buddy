extends Node
## Autoload: tiny retro sound effects, synthesized at startup (no audio files).
## Sfx.play("honk"). Respects the Mute setting.

const RATE := 22050
const VOICES := 4

var _sounds := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0


func _ready() -> void:
	for i in VOICES:
		var player := AudioStreamPlayer.new()
		player.volume_db = -10.0
		add_child(player)
		_players.append(player)

	# Each sound is a list of [start Hz, end Hz, seconds] segments; 0 Hz is a rest.
	_sounds = {
		jump = _synth("square", [[300, 700, 0.14]]),
		land = _synth("noise", [[0, 0, 0.06]], 0.35),
		honk = _synth("square", [[440, 430, 0.09], [0, 0, 0.05], [440, 430, 0.14]]),
		bell = _synth("sine", [[1760, 1760, 0.06], [0, 0, 0.04], [1760, 1700, 0.3]], 0.5),
		horn = _synth("saw", [[150, 145, 0.5]], 0.5),
		engine = _synth("saw", [[70, 140, 0.35]], 0.4),
		zap = _synth("square", [[1400, 180, 0.25]], 0.5),
		roar = _synth("noise", [[0, 0, 0.5]], 0.5),
		whee = _synth("sine", [[400, 950, 0.3]]),
		coin = _synth("square", [[988, 988, 0.07], [1319, 1319, 0.18]], 0.5),
		unlock = _synth("square", [[523, 523, 0.08], [659, 659, 0.08], [784, 784, 0.08], [1047, 1047, 0.25]], 0.5),
		achievement = _synth("square", [[392, 392, 0.1], [523, 523, 0.1], [659, 659, 0.1], [784, 784, 0.1], [1047, 1047, 0.35]], 0.5),
		yawn = _synth("sine", [[500, 220, 0.6]]),
		pick = _synth("sine", [[660, 990, 0.06]], 0.35),
		nope = _synth("square", [[220, 170, 0.1]], 0.25),
		postcard = _synth("sine", [[784, 784, 0.08], [988, 988, 0.08], [1175, 1175, 0.08], [1568, 1568, 0.3]], 0.45),
		giggle = _synth("sine", [[800, 1000, 0.06], [0, 0, 0.03], [900, 1150, 0.06], [0, 0, 0.03], [1000, 1300, 0.08]]),
	}


func play(sound: String) -> void:
	if GameState.settings.muted or not _sounds.has(sound):
		return
	var player := _players[_next]
	_next = (_next + 1) % VOICES
	player.stream = _sounds[sound]
	player.play()


func _synth(wave: String, segments: Array, volume := 0.6) -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	var phase := 0.0
	for seg in segments:
		var count := int(seg[2] * RATE)
		for i in count:
			var t := float(i) / count
			var freq := lerpf(seg[0], seg[1], t)
			phase = fmod(phase + freq / RATE, 1.0)
			var value := 0.0
			if wave == "noise":
				value = randf_range(-1.0, 1.0)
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

	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	return stream
