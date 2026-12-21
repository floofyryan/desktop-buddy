class_name Radio
extends Node
## The garage radio: little tunes made up on the spot, never the same twice.
## There's a station for each part of the country, and the radio tunes itself
## to the one for wherever you are (or click it round the dial).
##
## Each song is written and played into a sound on a worker thread, so the
## game (and your typing) never waits on it. It plays only while the Garage is
## open, and stays quiet when the sound is muted.

const VOLUME_DB := -13.0
const GAP := 1.5  ## seconds of quiet between songs

## What the radio's on: "" off, "local" (the station for where you are), or a
## station id. Saved as the "radio" setting.
var station := ""
var _player: AudioStreamPlayer
var _task := -1
var _rendering := {}  # {station, seed} of the song being written
var _result := PackedByteArray()
var _next: AudioStreamWAV  # the song after this one, ready to go
var _next_for := ""
var _listening := false
var _wait := 0.0  # counting down the gap between songs
var _songs := 0


func _init() -> void:
	_player = AudioStreamPlayer.new()
	_player.volume_db = VOLUME_DB
	_player.finished.connect(func(): _wait = GAP)
	add_child(_player)


func _ready() -> void:
	set_process(_task != -1 or (_listening and station != ""))


func _exit_tree() -> void:
	if _task != -1:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	_player.stop()
	_player.stream = null
	_next = null


## Whether a song's being written on a worker thread right now (freeing the
## radio then would have to wait for it, holding everything up).
func busy() -> bool:
	return _task != -1


## The station playing now ({} when off).
func playing() -> Dictionary:
	if station == "":
		return {}
	if station == "local":
		return RadioSongs.for_region(str(GameState.last_stop().get("region", "")))
	return RadioSongs.find(station)


## Whether a song's being written and none is ready yet ("tuning in").
func tuning() -> bool:
	return station != "" and not _player.playing and _next == null


## Plays while `on` (the Garage open) and the radio's switched on.
func listen(on: bool) -> void:
	_listening = on
	_update()


func set_station(id: String) -> void:
	if id == station:
		return
	station = id
	_player.stop()
	_next = null
	_wait = 0.0
	_update()


func _update() -> void:
	var on := _listening and station != ""
	if not on:
		_player.stop()
		_wait = 0.0
	if not is_inside_tree():
		return
	set_process(on or _task != -1)
	if on and not _player.playing and _next == null:
		_write_next()


func _process(delta: float) -> void:
	if _task != -1 and WorkerThreadPool.is_task_completed(_task):
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		var stream := AudioStreamWAV.new()
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate = RadioSongs.RATE
		stream.data = _result
		_result = PackedByteArray()
		if _rendering.station == playing().get("id", ""):
			_next = stream
	if not (_listening and station != ""):
		if _task == -1:
			set_process(false)
		return
	var muted: bool = GameState.settings.muted
	_player.stream_paused = muted
	if muted or _player.playing:
		return
	if _wait > 0.0:
		_wait -= delta
		return
	if _next and _next_for == playing().get("id", ""):
		_player.stream = _next
		_player.play()
		_next = null
		_songs += 1
		_write_next()  # write the one after while this plays
	elif _task == -1:
		_write_next()


## Starts writing a song for the station on a worker thread.
func _write_next() -> void:
	if _task != -1 or playing().is_empty():
		return
	var spec := playing()
	_rendering = {station = spec.id, seed = int(Time.get_ticks_usec()) + _songs * 7919}
	_next_for = spec.id
	var job := _rendering.duplicate()
	_task = WorkerThreadPool.add_task(func(): _result = RadioSongs.song(RadioSongs.find(job.station), job.seed), false, "Radio song")
	set_process(true)


