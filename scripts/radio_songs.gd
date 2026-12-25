class_name RadioSongs
extends RefCounted
## The garage radio's stations and the songs they play (see Radio): little
## tunes made up on the spot from a seed, never the same twice. Nothing here
## touches the game, so a song can be written on a worker thread.

const RATE := 22050

## Chords are [semitones above the key, "maj" / "min" / "7"].
const STATIONS := [
	{id = "waltz", name = "Big Sky Waltz", dial = "88.5", tempo = 104, meter = 3, swing = 0.0,
		scale = [0, 2, 4, 5, 7, 9, 11], lead = "triangle", vibrato = 0.25, bass = "waltz", drums = "brush",
		a = [[0, "maj"], [5, "maj"], [7, "maj"], [0, "maj"]], b = [[9, "min"], [5, "maj"], [2, "min"], [7, "maj"]],
		regions = ["plains", "prairie", "bigsky", "meadows", "trail", "frontrange", "snakeriver", "peace"]},
	{id = "desert", name = "Desert Twang", dial = "92.1", tempo = 92, meter = 4, swing = 0.0,
		scale = [0, 2, 3, 5, 7, 8, 10], lead = "saw", vibrato = 0.35, echo = true, bass = "boom", drums = "train",
		a = [[0, "min"], [10, "maj"], [8, "maj"], [7, "maj"]], b = [[5, "min"], [0, "min"], [5, "min"], [7, "maj"]],
		regions = ["desert", "redrock", "transpecos", "chihuahuan", "highdesert", "sagebrush", "canyon", "badlands", "sanddunes",
			"deathvalley", "eastsierra"]},
	{id = "bayou", name = "Bayou Shuffle", dial = "95.7", tempo = 118, meter = 4, swing = 0.3,
		scale = [0, 2, 3, 4, 7, 9], lead = "square", vibrato = 0.0, bass = "walk", drums = "shuffle",
		a = [[0, "7"], [5, "7"], [0, "7"], [0, "7"]], b = [[5, "7"], [5, "7"], [0, "7"], [7, "7"]],
		regions = ["gulf", "delta", "lowcountry", "everglades", "trace", "hillcountry"]},
	{id = "holler", name = "Holler Breakdown", dial = "99.3", tempo = 150, meter = 4, swing = 0.0,
		scale = [0, 2, 4, 7, 9], lead = "pluck", vibrato = 0.0, roll = true, bass = "boom", drums = "train",
		a = [[0, "maj"], [0, "maj"], [5, "maj"], [0, "maj"]], b = [[7, "maj"], [7, "maj"], [0, "maj"], [0, "maj"]],
		regions = ["blueridge", "forest", "newengland", "northwoods", "keystone", "boreal", "yukon", "interior"]},
	{id = "surf", name = "Shoreline Surf", dial = "101.9", tempo = 138, meter = 4, swing = 0.0,
		scale = [0, 2, 4, 5, 7, 9, 11], lead = "square", vibrato = 0.15, echo = true, bass = "pulse", drums = "rock",
		a = [[0, "maj"], [9, "min"], [5, "maj"], [7, "maj"]], b = [[5, "maj"], [7, "maj"], [4, "min"], [9, "min"]],
		regions = ["seacoast", "pacific", "coast", "keys", "outerbanks", "lakeshore", "northshore", "rainforest", "hanacoast"]},
	{id = "mountain", name = "Mountain Air", dial = "105.5", tempo = 84, meter = 4, swing = 0.0,
		scale = [0, 2, 3, 5, 7, 9, 10], lead = "triangle", vibrato = 0.2, echo = true, arp = true, bass = "long", drums = "soft",
		a = [[0, "min"], [5, "maj"], [0, "min"], [10, "maj"]], b = [[3, "maj"], [10, "maj"], [5, "maj"], [7, "min"]],
		regions = ["rockies", "alpine", "aspens", "glacier", "tetons", "cascades", "geysers", "gorge", "superior", "northrockies", "kluane",
			"bowvalley", "icefields", "athabasca", "highsierra"]},
	{id = "polka", name = "Oompah Polka", dial = "107.3", tempo = 132, meter = 4, swing = 0.0,
		scale = [0, 2, 4, 5, 7, 9, 11], lead = "square", vibrato = 0.1, bass = "boom", drums = "train",
		a = [[0, "maj"], [7, "7"], [7, "7"], [0, "maj"]], b = [[5, "maj"], [0, "maj"], [7, "7"], [0, "maj"]],
		regions = ["taubertal", "franconia", "ries", "lechfeld", "pfaffenwinkel", "allgau"]},
]


static func find(id: String) -> Dictionary:
	for item in STATIONS:
		if item.id == id:
			return item
	return {}


## The station for a scenery region (the waltz station if none is).
static func for_region(region: String) -> Dictionary:
	for item in STATIONS:
		if region in item.regions:
			return item
	return STATIONS[0]


## The station after `current` round the dial: off, local, then each station.
static func next_setting(current: String) -> String:
	var order := ["", "local"] + STATIONS.map(func(item): return item.id)
	return order[(order.find(current) + 1) % order.size()]


# --- Writing a song -----------------------------------------------------------

## A whole song for `spec` (a STATIONS entry), as 16-bit samples at RATE.
## The same seed always gives the same song.
static func song(spec: Dictionary, seed: int) -> PackedByteArray:
	var dice := RandomNumberGenerator.new()
	dice.seed = seed
	var key := 50 + dice.randi_range(-4, 4)
	var meter: int = spec.meter
	var steps := meter * 2  # eighth notes in a bar
	var step: float = 60.0 / spec.tempo / 2.0
	var bar: float = step * steps
	var chords: Array = spec.a + spec.a + spec.b + spec.a
	var length := int((bar * (chords.size() + 1) + 1.5) * RATE)
	var lead := PackedFloat32Array()
	lead.resize(length)
	var mix := PackedFloat32Array()
	mix.resize(length)

	# The tune: a four-bar phrase for A (its second time ending a little
	# differently) and another for B.
	var phrase_a := _phrase(spec, spec.a, key, dice)
	var phrase_a2 := _phrase(spec, spec.a, key, dice, phrase_a, 2)
	var phrase_b := _phrase(spec, spec.b, key, dice)
	var tune := []
	for part in [[phrase_a, 0], [phrase_a2, 4], [phrase_b, 8], [phrase_a, 12]]:
		for note in part[0]:
			tune.append([note[0] + part[1] * steps, note[1], note[2]])
	var lead_level := 0.22 if spec.lead in ["saw", "square"] else 0.32
	for note in tune:
		var at := _when(note[0], step, spec.swing)
		_note(lead, spec.lead, _hz(note[2]), at, step * note[1] * 0.95, lead_level, spec.vibrato)
	if spec.get("echo", false):
		_echo(lead, int(step * 3 * RATE), 0.35)
	for i in length:
		mix[i] = lead[i]

	# The band: bass, a roll or arpeggio, and drums, bar by bar.
	var drums := _drum_kit(dice)
	for b in chords.size():
		var chord: Array = chords[b]
		var root: int = key - 12 + chord[0]
		var tones := _chord_tones(chord)
		var start := b * steps
		match spec.bass:
			"waltz":
				_note(mix, "triangle", _hz(root), _when(start, step, 0), step * 1.8, 0.5)
				for beat in [1, 2]:
					for tone in tones:
						_note(mix, "pulse", _hz(root + 12 + tone), _when(start + beat * 2, step, 0), step * 0.8, 0.06)
			"boom":
				for beat in meter:
					var tone := 0 if beat % 2 == 0 else 7
					if beat == 2 and dice.randf() < 0.5:
						tone = -5
					_note(mix, "triangle", _hz(root + tone), _when(start + beat * 2, step, spec.swing), step * 1.4, 0.5)
			"walk":
				var walk := [0, tones[1], 7, tones[2] if tones.size() > 3 else 9]
				for beat in meter:
					_note(mix, "triangle", _hz(root + walk[beat % walk.size()]), _when(start + beat * 2, step, spec.swing), step * 1.7, 0.5)
			"pulse":
				for s in steps:
					var tone := 0 if s < steps - 2 else (7 if s == steps - 2 else 12)
					_note(mix, "triangle", _hz(root + tone), _when(start + s, step, 0), step * 0.8, 0.45)
			"long":
				_note(mix, "triangle", _hz(root), _when(start, step, 0), bar * 0.98, 0.45)
		if spec.get("roll", false):
			var pattern := [0, 1, 2, 1]
			for s in steps * 2:
				var tone: int = tones[pattern[s % pattern.size()] % tones.size()]
				_note(mix, "pluck", _hz(root + 24 + tone), _when(start, step, 0) + s * step / 2.0, step * 0.45, 0.07)
		if spec.get("arp", false):
			for s in steps:
				var tone: int = tones[s % tones.size()]
				_note(mix, "pulse", _hz(root + 24 + tone), _when(start + s, step, 0), step * 0.9, 0.05)
		_drum_bar(mix, drums, spec, start, step, b == chords.size() - 1)

	# The last chord, held.
	var last_at: float = chords.size() * bar
	var end_root: int = key + chords[0][0]
	for tone in _chord_tones(chords[0]).slice(0, 3):
		_note(mix, "triangle", _hz(end_root + tone), last_at, bar, 0.18)
	_note(mix, "triangle", _hz(end_root - 12), last_at, bar, 0.45)
	_hit(mix, drums.kick, last_at, 0.8)
	_hit(mix, drums.hat, last_at, 0.3)

	# Every song as loud as the others, and never clipped.
	var peak := 0.01
	for value in mix:
		peak = maxf(peak, absf(value))
	var gain := 0.85 / peak * 32767.0
	var data := PackedByteArray()
	data.resize(length * 2)
	for i in length:
		data.encode_s16(i * 2, int(mix[i] * gain))
	return data


## A four-bar tune over `chords`: [[step, steps long, midi note], ...]. With
## `like`, it's that tune with its last `vary` bars written afresh.
static func _phrase(spec: Dictionary, chords: Array, key: int, dice: RandomNumberGenerator,
		like := [], vary := 0) -> Array:
	var steps: int = spec.meter * 2
	var notes := []
	var first_new := (chords.size() - vary) * steps
	if not like.is_empty():
		for note in like:
			if note[0] < first_new:
				notes.append(note)
	# Every note of the scale from below the key to an octave and a half up.
	var pitches := []
	for octave in [0, 1, 2]:
		for tone in spec.scale:
			var midi: int = key + 12 * octave + tone
			if midi <= key + 31:
				pitches.append(midi)
	var at := 0 if like.is_empty() else first_new
	var index := pitches.find(key + 12) if notes.is_empty() else _nearest(pitches, notes.back()[2])
	var busy := 0.75 if spec.tempo < 130 else 0.6
	var total := chords.size() * steps
	while at < total:
		var bar_start := at % steps == 0
		var last := at >= total - steps
		if last and at % steps == 0:
			# Home: the key note, held to the end.
			notes.append([at, steps, pitches[_nearest(pitches, key + 12)]])
			break
		if not bar_start and dice.randf() > busy:
			at += 1
			continue
		var chord: Array = chords[at / steps]
		if bar_start or at % steps == spec.meter:
			# On the strong beats, a note of the chord.
			var tones := _chord_tones(chord).map(func(t): return (key + chord[0] + t) % 12)
			var best := index
			for d in [0, 1, -1, 2, -2, 3, -3]:
				var i := clampi(index + d, 0, pitches.size() - 1)
				if pitches[i] % 12 in tones:
					best = i
					break
			index = best
		else:
			index = clampi(index + [-2, -1, -1, 1, 1, 2, 0][dice.randi() % 7], 0, pitches.size() - 1)
		var long := 1
		while long < 4 and at + long < total and (at + long) % steps != 0 and dice.randf() < 0.35:
			long += 1
		notes.append([at, long, pitches[index]])
		at += long
	return notes


static func _nearest(pitches: Array, midi: int) -> int:
	var best := 0
	for i in pitches.size():
		if absi(pitches[i] - midi) < absi(pitches[best] - midi):
			best = i
	return best


static func _chord_tones(chord: Array) -> Array:
	match chord[1]:
		"min":
			return [0, 3, 7]
		"7":
			return [0, 4, 7, 10]
	return [0, 4, 7]


static func _hz(midi: int) -> float:
	return 440.0 * pow(2.0, (midi - 69) / 12.0)


## The time of eighth note `at`, the offbeats a little late when it swings.
static func _when(at: int, step: float, swing: float) -> float:
	return at * step + (step * swing if at % 2 == 1 else 0.0)


## Adds one note to `buffer`.
static func _note(buffer: PackedFloat32Array, wave: String, hz: float, start: float, seconds: float,
		level: float, vibrato := 0.0) -> void:
	var from := int(start * RATE)
	var count := mini(int(seconds * RATE), buffer.size() - from)
	if count <= 0:
		return
	var phase := 0.0
	var step := hz / RATE
	var attack := RATE * 0.005
	var release := RATE * 0.02
	var pluck := wave == "pluck"
	var decay := 1.0 / (RATE * (0.12 if pluck else 0.9))
	for i in count:
		var shift := step
		if vibrato > 0.0 and i > RATE / 8:
			shift *= 1.0 + 0.006 * vibrato * sin(i * (TAU * 5.5 / RATE))
		phase += shift
		phase -= floorf(phase)
		var value: float
		match wave:
			"square":
				value = 1.0 if phase < 0.5 else -1.0
			"pulse", "pluck":
				value = 1.0 if phase < 0.25 else -0.6
			"saw":
				value = phase * 2.0 - 1.0
			_:  # triangle
				value = 4.0 * absf(phase - 0.5) - 1.0
		var envelope := minf(1.0, i / attack) * minf(1.0, (count - i) / release)
		envelope *= exp(-i * decay * (6.0 if pluck else 1.0)) if pluck else 1.0 - minf(0.4, i * decay)
		buffer[from + i] += value * envelope * level


## Feeds the sound back in `delay` samples later, quieter: an echo.
static func _echo(buffer: PackedFloat32Array, delay: int, amount: float) -> void:
	for i in range(delay, buffer.size()):
		buffer[i] += buffer[i - delay] * amount


## The drums, made once a song: {kick, snare, hat}, each a short sound.
static func _drum_kit(dice: RandomNumberGenerator) -> Dictionary:
	var kick := PackedFloat32Array()
	var phase := 0.0
	for i in int(RATE * 0.16):
		var t := float(i) / RATE
		phase += lerpf(130.0, 45.0, minf(1.0, t / 0.08)) / RATE
		kick.append(sin(phase * TAU) * exp(-t * 22.0) * 0.7)
	var snare := PackedFloat32Array()
	for i in int(RATE * 0.14):
		var t := float(i) / RATE
		snare.append((dice.randf_range(-1.0, 1.0) * 0.8 + sin(t * TAU * 185.0) * 0.4) * exp(-t * 28.0) * 0.32)
	var hat := PackedFloat32Array()
	var previous := 0.0
	for i in int(RATE * 0.035):
		var noise := dice.randf_range(-1.0, 1.0)
		hat.append((noise - previous) * exp(-float(i) / RATE * 90.0) * 0.12)
		previous = noise
	return {kick = kick, snare = snare, hat = hat}


static func _hit(buffer: PackedFloat32Array, sound: PackedFloat32Array, start: float, level := 1.0) -> void:
	var from := int(start * RATE)
	for i in mini(sound.size(), buffer.size() - from):
		buffer[from + i] += sound[i] * level


static func _drum_bar(buffer: PackedFloat32Array, kit: Dictionary, spec: Dictionary, start: int, step: float, fill: bool) -> void:
	var steps: int = spec.meter * 2
	for s in steps:
		var at := _when(start + s, step, spec.swing)
		var beat := s / 2
		var on_beat := s % 2 == 0
		match spec.drums:
			"brush":  # waltz: a soft kick on one, brushes after
				if s == 0:
					_hit(buffer, kit.kick, at, 0.7)
				elif on_beat:
					_hit(buffer, kit.snare, at, 0.35)
				_hit(buffer, kit.hat, at, 0.6)
			"train":  # boom-chick, with brushes on every eighth
				if on_beat:
					_hit(buffer, kit.kick if beat % 2 == 0 else kit.snare, at, 0.9 if beat % 2 == 0 else 0.6)
				_hit(buffer, kit.hat, at, 1.0 if not on_beat else 0.6)
			"shuffle":
				if on_beat and beat % 2 == 0:
					_hit(buffer, kit.kick, at)
				if on_beat and beat % 2 == 1:
					_hit(buffer, kit.snare, at, 0.8)
				_hit(buffer, kit.hat, at, 0.9)
			"rock":
				if s == 0 or s == 4 or s == 5:
					_hit(buffer, kit.kick, at)
				if s == 2 or s == 6 or (fill and s == 7):
					_hit(buffer, kit.snare, at)
				_hit(buffer, kit.hat, at, 0.8)
			"soft":
				if s == 0:
					_hit(buffer, kit.kick, at, 0.6)
				if s == 4:
					_hit(buffer, kit.snare, at, 0.25)
				if on_beat:
					_hit(buffer, kit.hat, at, 0.5)
