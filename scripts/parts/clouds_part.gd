class_name CloudsPart
extends BuddyPart
## Clouds drifting over the road by day (Clouds), some shaped like things to
## spot.

## The clouds in the sky: {x, y (art px, top-left), art, shape ("" for a
## plain puff), speed, alpha, spotted, hinted}.
var clouds: Array = []
var _gap := Clouds.FIRST_GAP
var _started := false
var _rng := RandomNumberGenerator.new()


func _fair() -> bool:
	return GameState.settings.sky_show and Scenery.darkness(Scenery.hour()) < Clouds.DARK \
			and buddy._scenery.weather_now() in Clouds.WEATHER


func update(delta: float) -> void:
	var fair := _fair()
	for cloud in clouds:
		cloud.x -= Clouds.SPEED * cloud.speed * delta
		cloud.alpha = move_toward(cloud.alpha, 1.0 if fair else 0.0, delta * 0.5)
	clouds = clouds.filter(func(cloud): return cloud.x + cloud.art[0].length() > -2.0 and cloud.alpha > 0.0)
	if not fair:
		return
	if not _started:
		# Some sky to start with: a puff or two already up there.
		_started = true
		for i in _rng.randi_range(1, 2):
			_add(_rng.randf_range(10.0, Buddy.ART_SIZE.x - 20.0), false)
	_gap -= delta
	if _gap <= 0.0:
		_gap = _rng.randf_range(Clouds.GAP.x, Clouds.GAP.y)
		if clouds.size() < Clouds.MOST:
			var shape := _rng.randf() < Clouds.SHAPE_CHANCE / Pace.factor() and buddy.road_quiet()
			if shape:
				buddy.happened()
			_add(Buddy.ART_SIZE.x + 1.0, shape)
	# A word when a shape comes over, now and then.
	for cloud in _shapes():
		var middle: float = cloud.x + cloud.art[0].length() / 2.0
		if cloud.hinted or middle > Buddy.ART_SIZE.x - 25.0:
			continue
		cloud.hinted = true
		if _rng.randf() < 0.5:
			buddy.remark(["Ooh, look at that cloud up there...", "Does that cloud look like something to you?",
					"Hmm, that cloud's a funny shape."].pick_random(), 3.0)


func _add(x: float, shaped: bool) -> void:
	var shape := Clouds.pick_shape(_rng, GameState.cloud_shapes) if shaped else ""
	var art: Array = Clouds.SHAPES[shape].art if shaped else Clouds.puff(_rng.randi())
	# A height that isn't right on top of another cloud.
	var y := 1.0
	for attempt in 6:
		y = snappedf(_rng.randf_range(0.5, 13.0 - art.size() * 0.5), 0.5)
		var clear := true
		for other in clouds:
			if absf(other.y - y) < 4.0 and absf(other.x - x) < 30.0:
				clear = false
		if clear:
			break
	clouds.append({x = x, y = y, art = art, shape = shape, speed = _rng.randf_range(0.8, 1.3), alpha = 1.0,
			spotted = false, hinted = false})


## The shaped clouds still to spot, well in view.
func _shapes() -> Array:
	if buddy.state == Buddy.State.DRAG:
		return []
	var out := []
	for cloud in clouds:
		if cloud.shape != "" and not cloud.spotted and cloud.alpha > 0.5 and cloud.x < Buddy.ART_SIZE.x - 8.0:
			out.append(cloud)
	return out


func targets() -> Array:
	var out := []
	for cloud in _shapes():
		out.append({box = Clouds.box(cloud), click = _spot.bind(cloud)})
	return out


func _spot(cloud: Dictionary) -> void:
	cloud.spotted = true
	var shape: Dictionary = Clouds.SHAPES[cloud.shape]
	var feet := GameState.spot_cloud(cloud.shape)
	var text := "That cloud looks like %s!" % shape.name
	if feet > 0:
		text += " That's a new one for the cloud log."
	buddy.say(text, 3.5)
	Sfx.play("coin" if feet > 0 else "pick")
	var size := Clouds.art_size(cloud.art)
	for i in 14:
		var at := Vector2(cloud.x, cloud.y) + Vector2(randf() * size.x, randf() * size.y)
		buddy._particles.append({pos = at, vel = Vector2(randf_range(-4, 4), randf_range(-4, 4)), age = 0.0, life = 0.8,
				color = Color("fff3b0"), size = 0.5, grow = -0.3, gravity = 0.0, front = true, glow = true})


func draw_sky(layer: CanvasItem) -> void:
	if clouds.is_empty():
		return
	var light := Scenery.daylight(Scenery.hour()).lerp(Color.WHITE, 0.45)
	for cloud in clouds:
		Clouds.draw(layer, cloud.art, Vector2(snappedf(cloud.x, 0.25), cloud.y), 1.0, cloud.alpha * 0.92, light)


## Loaded by path, not by class name, so they work even before Godot has
## noticed the new scripts (an out-of-date class list broke the game).
const Pace := preload("res://scripts/pace.gd")
