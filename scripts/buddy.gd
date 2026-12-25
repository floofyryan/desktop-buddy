class_name Buddy
extends Node2D
## A tiny desktop pet that rides around your screen.
##
## The whole OS window *is* the buddy: the window is small, borderless and
## transparent, and we move the window itself around the screen. A mouse
## passthrough polygon makes clicks on the empty parts fall through to
## whatever is underneath. How it moves and looks is up to the equipped
## vehicle (scripts/vehicles/).
##
## Controls:
##   Left-drag      pick up and throw
##   Double-click   vehicle trick (jump, honk, loop, warp, fire...)
##   Right-click    menu (also on the tray icon)

enum State { ACTIVE, DRAG, ASLEEP }
enum MenuItem { GARAGE, PAUSE, MUTE, ENGINE, AUTOSTART, QUIT, PHOTO, PRACTICE, FISH, BINGO, FOCUS, STREAM, HIDE, NEXT_SCREEN }

## 1 art pixel = SCALE screen pixels. The window is ART_SIZE art pixels.
## Vehicles are laid out on a 48x48 grid; DESIGN_OFFSET centres that grid in
## the wider window, leaving room for things like the dragon's fire breath.
## SCALE is the buddy size setting (GameState.settings.buddy_scale, one of
## GameState.BUDDY_SCALES), with its own width and height when they're set
## (buddy_width and buddy_height): x across, y up and down.
static var SCALE := Vector2(4.0, 4.0)
const DEFAULT_SCALE := 4.0
## The size photos are taken at (the window at DEFAULT_SCALE), whatever the
## buddy's size, so every photo in the album is the same size.
const PHOTO_SIZE := Vector2i(448, 192)
## A companion runs in this many frames (art/pets/<kind>_run0.png on), this fast.
const PET_RUN_FRAMES := 4
const PET_RUN_FPS := 11.0
const ART_SIZE := Vector2(112, 48)
## Images in art/ have ART_RES pixels per art pixel (see tools/make_sprites.py).
const ART_RES := 2.0
const DESIGN_OFFSET := Vector2((ART_SIZE.x - 48.0) / 2.0, 0)
## How far in from each side (screen pixels, at DEFAULT_SCALE) the scenery fades in.
const EDGE_FADE := 72.0
const EDGE_FADE_SHADER := """
shader_type canvas_item;
uniform float width = 448.0;
uniform float fade = 72.0;
void fragment() {
	float x = FRAGCOORD.x;
	COLOR.a *= smoothstep(0.0, fade, x) * smoothstep(0.0, fade, width - x);
}
"""

const MAX_THROW_SPEED := 2500.0
const THROW_SAMPLE_WINDOW := 0.1  # seconds of drag history used to compute throw velocity
const SLEEP_AFTER := 300.0  # seconds without typing or clicks
const ACTIVE_FPS := 60
const ASLEEP_FPS := 10
## Awake but with nothing quick going on (no typing for a few seconds, the
## ride stopped, nothing flying about), half the frames do: the buddy's
## mostly sitting on your screen, and the computer has other work to do.
const CALM_FPS := 30
const CALM_AFTER := 4.0

## Typing makes the buddy excited: it starts moving and goes faster.
const HEAT_PER_KEY := 0.05
const MAX_HEAT := 1.5
const HEAT_DECAY := 0.6

## Rubbing the mouse back and forth over the buddy pets it.
const PET_DISTANCE := 500.0  # screen px of rubbing needed
const PET_DECAY := 250.0  # px per second the rub meter drains
const PET_COOLDOWN := 2.0
const HEART := Color("f2557a")

## The odometer shows how far you've walked while you type, then fades.
const ODOMETER_SHOW := 4.0
## A green town sign for a town along the road: how long it shows, and how
## long after one before the next (on a fast stretch they come thick).
const TOWN_SIGN_SHOW := 5.0
const TOWN_SIGN_GAP := 90.0
const TOWN_SIGN_GREEN := Color("1f6b45")
const CHATTER_INTERVAL := Vector2(240.0, 540.0)

const OUTLINE := Color("2a1d36")
const BUBBLE := Color("fff8ec")
const SHADOW := Color(0.12, 0.06, 0.2, 0.3)
## Squash and stretch: a spring that pulls the squash amount back to 0.
const SQUASH_STIFFNESS := 260.0
const SQUASH_DAMPING := 14.0
## Breathing: the pilot's upper body dips by one pixel, this often (seconds).
const BREATH_TIME := 2.6
const HEART_SHAPE := [".X.X.", "XXXXX", "XXXXX", ".XXX.", "..X.."]
const ODOMETER_TEXT := Color("fff3e0")
const ODOMETER_ICON := Color("f7cf4a")
## Two little footprints, one character per screen pixel pair.
const FOOTPRINTS := [".XX....", "XXX....", "XXX.XX.", ".X.XXX.", "...XXX.", "....X.."]
const CONFETTI := [Color("d8343b"), Color("f5c542"), Color("5cc45a"), Color("3b6fd8"), Color("f27ab8"), Color("ffffff")]
const FIREWORKS := 7  ## bursts at the end of a trip
const TRIP_END_HOLD_MS := 10000
const FIREWORK_COLORS := [Color("ff5a5f"), Color("ffd23f"), Color("6ee06a"), Color("5ab0ff"), Color("ff8ad8"), Color("b48cff")]
const FLAME := [Color("fff3a0"), Color("f5c542"), Color("f08a24")]

const PILOT_IDLE := preload("res://art/pilot_idle.png")
const PILOT_BREATHE := preload("res://art/pilot_breathe.png")

const PAINT_SHADER := preload("res://scripts/paint.gdshader")
## The Garage is loaded the first time it opens, not at start-up: it brings
## the whole map (scripts/map_shapes.gd) with it.
const GARAGE_PATH := "res://scripts/garage.gd"
const GARAGE_PRELOAD_AFTER := 3.0  # seconds after start-up
const FONT := UiTheme.FONT_BOLD

const CHATTER := ["Nice typing!", "Keep it up!", "What are we working on?", "*hums*", "Get your kicks on Route 66!",
		"Got any snacks?", "Are we there yet?", "Road trip!"]
## Says so once when the next stop is this close.
const ALMOST_THERE_MILES := 5

var state := State.ACTIVE
var pos := Vector2.ZERO  ## sub-pixel window position; the real window position is integer
var velocity := Vector2.ZERO
var facing := 1.0
var heat := 0.0
var anim_time := 0.0
var paint := Color.WHITE
var vehicle: Vehicle
## The top edge of another window the buddy's on (see Ledges): {id, left,
## right, y} in screen px, or empty on the road.
var ledge := {}
var _ledge_fall_frame := -1  ## the last frame a fall looked for a window to land on

var _vehicle_id := ""
var _outfit := {}  # see Look.outfit_of()
var _blink := 0.0
var _next_blink := 2.0
var _idle_time := 0.0
var _chatter_timer := 0.0
var _zzz_timer := 0.0
var _asleep_time := 0.0  ## seconds since it nodded off
var _was_camping := false
var _drawing_camp := false
var _spark_timer := 0.0
var _flame_timer := 0.0
var _tray_timer := 0.0
var _pet_rub := 0.0
var _pet_cooldown := 0.0
var _squash := 0.0  ## > 0 squashed flat, < 0 stretched tall
var _squash_velocity := 0.0
var _glow := GradientTexture2D.new()

var _drag_offset := Vector2.ZERO
var _drag_history: Array = []  # [time, mouse_position] samples

## {pos, vel, age, life, color, size, grow, gravity, text} in window art pixels.
var _particles: Array = []
var _trip_end_ms := 0  ## when the last trip ended (ticks)
var _odometer_time := 0.0
## The last typing combo cheered (_on_combo_changed), and when.
const COMBO_CHEER_GAP_MS := 30000
var _combo_cheered_tier := 0
var _combo_cheered_ms := 0
var _odometer_bump := 0.0
var _scenery := Scenery.new()
## The road and roadside, drawn behind the buddy without the paint shader.
var _scenery_layer := Node2D.new()
var _almost_there := ""  ## the stop we've said we're almost at
var _speech := ""
var _speech_time := 0.0
var _bubble_style := StyleBoxFlat.new()
var _odometer_style := StyleBoxFlat.new()
var _town_sign := {}  ## the town on the sign (Route.town_info), shown or waiting
var _town_sign_time := 0.0
var _town_sign_wait := 0.0  ## how long it may still wait for a speech bubble to go
var _town_sign_since := TOWN_SIGN_GAP
var _town_style := StyleBoxFlat.new()
## Your companion (Catalog.PETS): its pictures by pose, and a little hop
## when you pet your buddy.
var _companion_art := {}
var _companion_hop := 0.0
## Where the companion was last drawn, in window art px (empty: not shown).
var _companion_box := Rect2()
## What your companion's doing (Companion.shape): {move, time, length}, or empty.
var _trick := {}
var _companion_clicks: Array = []  # when it was last clicked (seconds), for a trick
## How a big stop's place makes your companion feel, to show a moment after you get there.
const COMPANION_REACTS_AFTER := 2.2
var _last_hitbox := PackedVector2Array()
## Windows draws only inside the click-through shape (see _update_passthrough).
var _clips_to_hitbox := OS.get_name() == "Windows"

var _menu := PopupMenu.new()
var _taking_photo := false
## Whether your companion's posing in the corner of the photo being taken
## (and so isn't in the shot itself).
var _photo_cameo := false
## One photo in this many has your companion posing in its corner.
const PHOTO_CAMEO_CHANCE := 2
var _flash := 0.0  ## a camera flash after a photo, 1 fading to 0
var _garage: Window
var _stop_card: StopCard
var _garage_idle := 0
const GARAGE_FREE_AFTER_MINUTES := 3
var _tray: StatusIndicator

@onready var _window := get_window()


func _ready() -> void:
	Look.load_all()
	get_viewport().transparent_bg = true
	material = ShaderMaterial.new()
	material.shader = PAINT_SHADER
	_scenery_layer.show_behind_parent = true
	# The road and scenery fade out at the window's sides instead of
	# stopping at a hard edge.
	var fade := ShaderMaterial.new()
	fade.shader = Shader.new()
	fade.shader.code = EDGE_FADE_SHADER
	_scenery_layer.material = fade
	SCALE = wanted_scale()
	_fit_window_to_scale()
	_apply_stream_mode()
	_scenery_layer.draw.connect(_draw_scenery)
	add_child(_scenery_layer)
	_glow.fill = GradientTexture2D.FILL_RADIAL
	_glow.fill_from = Vector2(0.5, 0.5)
	_glow.fill_to = Vector2(0.5, 0.0)
	_glow.gradient = Gradient.new()
	_glow.gradient.set_color(0, Color.WHITE)
	_glow.gradient.set_color(1, Color(1, 1, 1, 0))
	_glow.width = 32
	_glow.height = 32
	pos = Vector2(_window.position)
	if GameState.window_position != null and _on_any_screen(GameState.window_position):
		pos = GameState.window_position
		apply_position()
	_chatter_timer = randf_range(CHATTER_INTERVAL.x, CHATTER_INTERVAL.y)

	_town_style.set_border_width_all(2)
	_town_style.set_corner_radius_all(4)
	_bubble_style.bg_color = BUBBLE
	_bubble_style.border_color = OUTLINE
	_bubble_style.set_border_width_all(2)
	_bubble_style.set_corner_radius_all(6)
	_odometer_style.set_border_width_all(2)
	_odometer_style.set_corner_radius_all(10)

	_menu.theme = UiTheme.make()
	_build_menu()
	var clock := Timer.new()
	clock.wait_time = 1.0
	clock.timeout.connect(_check_countdown)
	clock.timeout.connect(_check_breaks)
	clock.timeout.connect(_check_hiding)
	add_child(clock)
	clock.start()
	var garage_timer := Timer.new()
	garage_timer.wait_time = 60.0
	garage_timer.timeout.connect(_check_garage_idle)
	add_child(garage_timer)
	garage_timer.start()
	# The Garage's code takes a moment to read: read it on another thread
	# once the buddy is up, so the Garage opens sooner the first time.
	get_tree().create_timer(GARAGE_PRELOAD_AFTER).timeout.connect(func():
		if _garage == null and ResourceLoader.load_threaded_get_status(GARAGE_PATH) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			ResourceLoader.load_threaded_request(GARAGE_PATH))
	if DisplayServer.has_feature(DisplayServer.FEATURE_STATUS_INDICATOR):
		_tray = StatusIndicator.new()
		_update_tray_icon()
		_tray.tooltip = "Desktop Buddy"
		_tray.pressed.connect(_on_tray_pressed)
		add_child(_tray)

	GameState.loadout_changed.connect(_apply_loadout)
	GameState.loadout_changed.connect(_update_tray_icon)
	GameState.look_changed.connect(_update_tray_icon)
	GameState.settings_changed.connect(_refresh_menu)
	GameState.settings_changed.connect(_check_scale)
	GameState.settings_changed.connect(_apply_stream_mode)
	GameState.settings_changed.connect(_update_out_of_the_way)
	KeyCounter.fullscreen_changed.connect(func(_on): _update_out_of_the_way())
	KeyCounter.hide_shortcut_pressed.connect(_on_hide_shortcut)
	KeyCounter.listen_for_hide_shortcut(GameState.settings.hide_shortcut)
	GameState.settings_changed.connect(func(): KeyCounter.listen_for_hide_shortcut(GameState.settings.hide_shortcut))
	GameState.settings_changed.connect(_update_window_watch)
	_update_window_watch()
	GameState.keys_counted.connect(_on_keys_counted)
	GameState.feet_changed.connect(_on_feet_changed)
	GameState.stop_reached.connect(_on_stop_reached)
	GameState.combo_changed.connect(_on_combo_changed)
	GameState.item_unlocked.connect(func(item): _celebrate("New: %s!" % item.name, "unlock"))
	GameState.achievement_unlocked.connect(func(ach): _celebrate("Achievement: %s!" % ach.name, "achievement"))
	GameState.postcard_collected.connect(func(stop):
		get_tree().create_timer(4.5).timeout.connect(func(): _celebrate("New postcard from %s!" % stop.name, "postcard")))
	GameState.roadside_event.connect(func(event, feet):
		var text: String = event.text + (" Double distance for %d keys!" % event.keys if event.kind == "boost"
				else " +%s ft" % Fmt.with_commas(feet))
		say(text, 4.0)
		Sfx.play("coin" if event.kind == "feet" else "whee"))
	GameState.road_opened.connect(_on_road_opened)
	GameState.typing_record.connect(func(wpm): _celebrate("New record: %d words a minute!" % wpm, "achievement"))
	GameState.goal_halfway.connect(func(): say("Halfway to today's goal!", 3.0))
	GameState.town_reached.connect(_on_town_reached)
	GameState.challenge_started.connect(func(_id): Sfx.play("horn"))
	GameState.challenge_ended.connect(_on_challenge_ended)
	GameState.road_works_changed.connect(func(on: bool):
		if on:
			say("Road works ahead! Slow going for a bit.", 4.0)
			Sfx.play("horn")
		elif GameState.settings.chatty:
			say("Past the road works. Open road again!", 3.0))
	GameState.name_changed.connect(_on_name_changed)
	GameState.mishap_started.connect(_on_mishap_started)
	GameState.letter_arrived.connect(func(_letter):
		get_tree().create_timer(2.5).timeout.connect(func():
			say("You've got mail! I wrote you a letter while you were away. It's in the mailbox in the garage.", 5.0)
			Sfx.play("postcard")))
	var birthday_check := Timer.new()
	birthday_check.wait_time = 20.0
	birthday_check.autostart = true
	birthday_check.timeout.connect(_check_birthday)
	add_child(birthday_check)
	GameState.mishap_fixed.connect(_on_mishap_fixed)
	GameState.bingo_marked.connect(_on_bingo_marked)
	GameState.rider_picked.connect(_on_rider_picked)
	GameState.stop_reached.connect(_on_stop_for_quiz)
	_quiz_place = GameState.current_stop().get("state", "")
	GameState.rider_dropped.connect(_on_rider_dropped)
	GameState.bingo_won.connect(_on_bingo_won)
	GameState.dish_eaten.connect(func(dish: Dictionary, first: bool):
		get_tree().create_timer(DINER_AFTER).timeout.connect(_on_dish_eaten.bind(dish, first)))
	# At the turn of the year, once: your year in review is ready.
	get_tree().create_timer(REVIEW_TOLD_AFTER).timeout.connect(_tell_review)
	GameState.companion_befriended.connect(func(pet: Dictionary, level: int):
		get_tree().create_timer(3.0).timeout.connect(_on_companion_befriended.bind(pet, level)))
	GameState.souvenir_found.connect(func(souvenir):
		get_tree().create_timer(1.5).timeout.connect(_on_souvenir_found.bind(souvenir)))
	GameState.daily_goal_reached.connect(func(bonus, days):
		var text := "Daily goal done! +%s ft" % Fmt.with_commas(bonus)
		if days > 1:
			text += " (%d days in a row!)" % days
		_celebrate(text, "achievement"))
	GameState.weekly_done.connect(func(bonus, _weeks):
		get_tree().create_timer(2.0).timeout.connect(
				_celebrate.bind("%s done! +%s ft" % [GameState.weekly().get("name", "Weekly challenge"), Fmt.with_commas(bonus)], "achievement")))
	GameState.decor_earned.connect(func(keys: Array):
		var names := keys.map(func(key): return Decor.by_key(key).name)
		var text := "New for the garage: %s!" % (names[0] if names.size() == 1 else "%s and %d more" % [names[0], names.size() - 1])
		get_tree().create_timer(6.0).timeout.connect(_celebrate.bind(text, "unlock")))
	GameState.daily_bonus_awarded.connect(func(amount): _celebrate("Daily bonus: +%s ft!" % Fmt.with_commas(amount), "coin"))
	_apply_loadout()
	var bounds := bounds()
	pos = pos.clamp(bounds.position, bounds.end)
	apply_position()
	say(GameState.to_you(_greeting()))
	Updates.found.connect(func(version, _page):
		if GameState.update_told != version:
			GameState.update_told = version
			get_tree().create_timer(2.0).timeout.connect(say.bind(
					"Desktop Buddy %s is out! The Garage's Settings has the link." % version, 6.0)))
	# Run from the Godot editor, 4.4 and later show the game inside the
	# editor's Game tab, where a desktop buddy can't get out onto the desktop
	# (and its windows don't take clicks properly). Say how to run it properly.
	if running_in_editor_tab():
		get_tree().create_timer(0.5).timeout.connect(func(): OS.alert(EMBEDDED_HELP, "Desktop Buddy"))
	# The Garage opens with the game, so there's always a window to find
	# (the buddy itself is small, down by the taskbar).
	if GameState.settings.garage_at_start and DisplayServer.get_name() != "headless":
		# Its code is read on another thread straight away, and the Garage
		# opens once that's done, so the buddy isn't held up meanwhile.
		ResourceLoader.load_threaded_request(GARAGE_PATH)
		_open_garage_when_loaded()
	if GameState.recovered_from_backup:
		get_tree().create_timer(3.0).timeout.connect(say.bind("Our save got damaged, but I had a backup. Phew!", 5.0))


## The screen the buddy was last on, for _process to notice a new one.
var _screen_seen := -1


func _process(delta: float) -> void:
	# Taken to another screen (dragged or thrown there): with "Match the
	# screen" its size and text follow that screen's scale.
	if _window.current_screen != _screen_seen and not is_dragged():
		_screen_seen = _window.current_screen
		_check_scale()
	anim_time += delta
	if _flash > 0.0:
		_flash = maxf(_flash - delta * 2.5, 0.0)
		queue_redraw()
	heat = maxf(heat - HEAT_DECAY * delta, 0.0)
	paint = GameState.paint_color(anim_time)
	_update_blink(delta)
	_update_squash(delta)
	# The engine hums while you type and the buddy is on the move.
	var engine_on := state == State.ACTIVE and vehicle.is_moving() and heat > 0.05
	Sfx.set_engine(vehicle.info.id, clampf(heat * 2.0, 0.0, 1.0) if engine_on else 0.0,
			1.0 + 0.12 * GameState.combo_tier)

	match state:
		State.ACTIVE:
			_idle_time += delta
			Engine.max_fps = CALM_FPS if _calm() else ACTIVE_FPS
			if _idle_time > SLEEP_AFTER:
				vehicle.rest()
				if vehicle.is_resting():
					_fall_asleep()
			if _monitor_part.travelling():
				_monitor_part.drive(delta)  # off to the next screen
			else:
				vehicle.process(delta)
			_update_ledge()
			_chatter_timer -= delta
			if _chatter_timer <= 0.0:
				_chatter_timer = randf_range(CHATTER_INTERVAL.x, CHATTER_INTERVAL.y)
				remark((CHATTER + vehicle.chatter() + _trip_chatter() + _holiday_chatter() + _name_chatter()).pick_random(),
						3.5)
		State.DRAG:
			_process_drag()
		State.ASLEEP:
			_asleep_time += delta
			_update_ledge()
			var camping := is_camping()
			if camping and not _was_camping:
				say(Camp.SETTLE.pick_random())
			_was_camping = camping
			_zzz_timer -= delta
			if _zzz_timer <= 0.0 and _roast.is_empty() and _smore_time <= 0.0:
				_zzz_timer = 1.2
				var zzz_at := _head_position() + Vector2(4, -2)
				if camping:
					var camp := _camp_layout()
					zzz_at = (camp.tent.get_center() + Vector2(2, -6)) if in_tent() \
							else camp.pilot.position + Vector2(10, 2)
				spawn_text("z", zzz_at, Vector2(4, -6), 2.0)
			if camping:
				_update_campfire(delta)
			_update_roast(delta)

	_pet_rub = maxf(_pet_rub - PET_DECAY * delta, 0.0)
	_companion_hop = maxf(_companion_hop - delta * 2.5, 0.0)
	_update_trick(delta)
	_dish_time = maxf(_dish_time - delta, 0.0)
	_caught_time = maxf(_caught_time - delta, 0.0)
	if not _out_of_the_way:  # what waits for a click waits while you can't see it
		_update_fishing(delta)
	_update_sky(delta)
	for part in _parts:
		part.update(delta)
	_since_remark += delta
	_update_plates()
	_update_critters()
	_update_bingo(delta)
	_update_rider(delta)
	if not _out_of_the_way:
		_update_planes(delta)
		_update_ispy(delta)
		_update_quiz(delta)
	_update_wash(delta)
	_update_movie(delta)
	_pet_cooldown -= delta
	GameState.window_position = pos

	vehicle.animate(delta)
	_scenery.update(delta)
	_update_effects(delta)
	_update_passthrough()
	_update_tray(delta)
	if _out_of_the_way:
		Engine.max_fps = ASLEEP_FPS  # nothing to draw, and the computer's busy
		return
	queue_redraw()
	_scenery_layer.queue_redraw()


func _input(event: InputEvent) -> void:
	# The key counter hears the shortcut everywhere; without it, only here.
	if event is InputEventKey and not KeyCounter.connected and Hiding.is_shortcut(event):
		_on_hide_shortcut()
		return
	if OS.is_debug_build() and event is InputEventMouseButton and event.pressed:
		print("[click] buddy's window at %s (screen %s)%s" % [event.position, DisplayServer.mouse_get_position(),
				"" if not _clips_to_hitbox or _mouse_on_body() else ", not on the buddy: ignored"])
	# On Windows the whole window takes the mouse (see _update_passthrough):
	# only what's on the buddy counts.
	if _clips_to_hitbox and event is InputEventMouse and state != State.DRAG and not _mouse_on_body() \
			and _sky_box_under_mouse().size == Vector2.ZERO:
		return
	var motion := event as InputEventMouseMotion
	if motion and state != State.DRAG and not _mouse_on_body():
		return
	if motion and state != State.DRAG:
		_pet_rub += motion.relative.length()
		if _pet_rub > PET_DISTANCE and _pet_cooldown <= 0.0:
			_on_petted()
		return

	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed and mb.button_index != MOUSE_BUTTON_LEFT:
		return
	_idle_time = 0.0

	if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed and state != State.DRAG and _click_sky():
		return
	if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed and not mb.double_click and state != State.DRAG \
			and not GameState.mishap.is_empty() and _mouse_on_body():
		_fixing(Mishaps.CLICK_KEYS)
		GameState.work_on_mishap(Mishaps.CLICK_KEYS)
	if mb.button_index == MOUSE_BUTTON_LEFT:
		if mb.pressed and state != State.DRAG and _mouse_on_companion() and not _mouse_on_vehicle():
			_on_companion_clicked()
		elif mb.pressed and state == State.ASLEEP:
			_wake_up()
		elif mb.pressed and mb.double_click:
			vehicle.on_double_click()
		elif mb.pressed:
			_drag_offset = Vector2(DisplayServer.mouse_get_position()) - pos
			_drag_history.clear()
			state = State.DRAG
			ledge = {}
			_monitor_part.stop()
			if _line:
				_stop_fishing("Hey, I was fishing!")
		elif state == State.DRAG:
			_release()
	elif mb.button_index == MOUSE_BUTTON_RIGHT:
		_popup_menu(DisplayServer.mouse_get_position())


func is_dragged() -> bool:
	return state == State.DRAG


func is_asleep() -> bool:
	return state == State.ASLEEP


# --- Loadout ----------------------------------------------------------------

func _apply_loadout() -> void:
	_outfit = Look.outfit_of([GameState.equipped("hat"), GameState.equipped("suit"), GameState.equipped("extra")])

	var vehicle_id: String = GameState.loadout.vehicle
	var info := GameState.equipped("vehicle")
	if vehicle_id == _vehicle_id:
		vehicle.refresh()
		return
	# Swap vehicles, keeping the bottom centre of what's on screen in place.
	var old_body := vehicle.body if vehicle else Rect2(ART_SIZE / 2.0, Vector2.ZERO)
	var anchor := pos + Vector2(old_body.get_center().x, old_body.end.y) * SCALE
	var new_vehicle: Vehicle = load(info.script).new()
	new_vehicle.buddy = self
	new_vehicle.info = info
	new_vehicle.setup()
	vehicle = new_vehicle
	_vehicle_id = vehicle_id
	if old_body.size != Vector2.ZERO:
		pos = anchor - Vector2(vehicle.body.get_center().x, vehicle.body.end.y) * SCALE
		var bounds := bounds()
		pos = pos.clamp(bounds.position, bounds.end)
		apply_position()
	vehicle.start()


## The tray icon is your buddy's head, with your look and outfit.
func _update_tray_icon() -> void:
	if _tray:
		_tray.icon = ImageTexture.create_from_image(Look.icon_image(GameState.look, _outfit_now()))


func _outfit_now() -> Dictionary:
	return Look.outfit_of([GameState.equipped("hat"), GameState.equipped("suit"), GameState.equipped("extra")])


## The buddy size setting changed: grow or shrink, keeping the bottom
## centre of what's on screen in place (so a buddy on the road stays on it).
func _check_scale() -> void:
	var wanted := wanted_scale()
	if wanted == SCALE:
		queue_redraw()  # the text size may have changed
		return
	var body := vehicle.body
	body.position += DESIGN_OFFSET
	var anchor := pos + Vector2(body.get_center().x, body.end.y) * SCALE
	var was_on_floor := on_floor()
	SCALE = wanted
	_fit_window_to_scale()
	pos = anchor - Vector2(body.get_center().x, body.end.y) * SCALE
	var bounds := bounds()
	# Mid-drive to the next screen (maybe off the edge of both), it carries on from there.
	if not _monitor_part.travelling():
		pos = pos.clamp(bounds.position, bounds.end)
		if was_on_floor:
			pos.y = bounds.end.y
	apply_position()
	_update_passthrough()
	queue_redraw()
	_scenery_layer.queue_redraw()


## Sizes the window and the scenery's edge fade for SCALE.
func _fit_window_to_scale() -> void:
	_window.size = Vector2i(ART_SIZE * SCALE)
	_fit_edge_fade()


## The scenery fades out at the window's sides, except in stream mode: there
## the fade would mix the road with the plain background, and leave a tinted
## edge after OBS keys the colour out, so the road stops at a clean edge.
func _fit_edge_fade() -> void:
	var fade := _scenery_layer.material as ShaderMaterial
	fade.set_shader_parameter("width", ART_SIZE.x * SCALE.x)
	fade.set_shader_parameter("fade", 0.01 if _streaming else EDGE_FADE * SCALE.x / DEFAULT_SCALE)


## Stream mode (the stream_mode setting, see scripts/stream_mode.gd): the
## window has a plain background of the stream_colour instead of being see-
## through, for OBS to capture and key out. Photos are still taken without it.
var _streaming := false


func _apply_stream_mode() -> void:
	var on: bool = GameState.settings.stream_mode and not _taking_photo
	if on:
		RenderingServer.set_default_clear_color(StreamMode.colour(GameState.settings.stream_colour))
	KeyCounter.set_in_taskbar(GameState.settings.stream_mode)
	if on == _streaming:
		return
	_streaming = on
	get_viewport().transparent_bg = not on
	_fit_edge_fade()
	queue_redraw()
	_scenery_layer.queue_redraw()


## The size the buddy should be (Buddy.SCALE): the buddy size setting, or
## with "Match the screen" (0) the usual size times the screen's scale (the
## Garage's Text size), in even steps so the art's pixels stay square: 4 at
## 100%, 6 at 150%, 8 (the biggest, Huge) from 200%.
## A width or height of its own (buddy_width, buddy_height: 0 is "same as
## the size") stretches or squashes the buddy that way.
func wanted_scale() -> Vector2:
	var size: float = GameState.settings.buddy_scale
	if size <= 0.0:
		var ui := UiTheme.ui_scale(_window.current_screen if _window else 0)
		size = clampf(roundf(DEFAULT_SCALE * ui / 2.0) * 2.0, DEFAULT_SCALE, GameState.BUDDY_SCALES.max())
	var width: float = GameState.settings.buddy_width
	var height: float = GameState.settings.buddy_height
	return Vector2(width if width > 0.0 else size, height if height > 0.0 else size)


## How much bigger than at 100% the text by the buddy (speech bubbles, the
## odometer, signs, the quiz) is drawn: the screen's scale (the Garage's Text
## size), but never more than the buddy has grown, so it still fits the
## window. Text functions lay out in text units: the window is view_size().
func text_scale() -> float:
	var ratio := size_ratio()
	return clampf(UiTheme.ui_scale(_window.current_screen), 1.0, maxf(minf(ratio.x, ratio.y), 1.0))


## The window's size in text units (see text_scale).
func view_size() -> Vector2:
	return ART_SIZE * SCALE / text_scale()


## Where the buddy's head is, in text units.
func _head_in_view() -> Vector2:
	return _head_position() * SCALE / text_scale()


## A rect in text units as art pixels, for hit tests.
func _view_to_art(rect: Rect2) -> Rect2:
	var k := Vector2.ONE * text_scale() / SCALE
	return Rect2(rect.position * k, rect.size * k)


## Opens the right-click menu at `at` (screen px), sized for the screen.
func _popup_menu(at: Vector2i) -> void:
	var scale := UiTheme.ui_scale(DisplayServer.get_screen_from_rect(Rect2(at, Vector2.ONE)))
	_menu.popup(Rect2i(at, Vector2i.ZERO))
	# Set after popup(), which gives a popup its parent window's scale (1).
	_menu.content_scale_factor = scale
	_menu.reset_size()
	# It grew, so keep it on the screen (opening up or left of the pointer).
	var usable := DisplayServer.screen_get_usable_rect(DisplayServer.get_screen_from_rect(Rect2(at, Vector2.ONE)))
	var place := Vector2i(at)
	if place.x + _menu.size.x > usable.end.x:
		place.x -= _menu.size.x
	if place.y + _menu.size.y > usable.end.y:
		place.y -= _menu.size.y
	_menu.position = place.clamp(usable.position, (usable.end - _menu.size).max(usable.position))


## How big the buddy is next to the usual size (1.0), across (x) and up and
## down (y), for things measured in screen pixels that should grow and shrink
## with it, like a jump's height.
static func size_ratio() -> Vector2:
	return SCALE / DEFAULT_SCALE


# --- Movement helpers (used by vehicles) --------------------------------------

## The range the window's top-left corner may occupy so the vehicle's visible
## body stays on the current screen, above the taskbar, or above the edge of
## the window it's on (see Ledges): the bottom of the range is the ground.
func bounds() -> Rect2:
	var road := road_bounds()
	if ledge.is_empty():
		return road
	var bottom: float = ledge.y - (vehicle.body.end.y + DESIGN_OFFSET.y) * SCALE.y
	road.size.y = clampf(bottom - road.position.y, 0.0, road.size.y)
	return road


## bounds() down on the road, above the taskbar, wherever the buddy is: on
## the screen it's on, and across into a screen beside it (see Monitors).
func road_bounds() -> Rect2:
	var screens := screens()
	var on := road_screen()
	var usable: Rect2 = screens[on].usable
	var across := Monitors.reach(screens, on)
	if _monitor_part.travelling():
		across = Vector2(usable.position.x, usable.end.x)
	var body := vehicle.body
	body.position += DESIGN_OFFSET
	if facing < 0.0:
		body.position.x = ART_SIZE.x - body.end.x
	var lo := Vector2(across.x, usable.position.y) - body.position * SCALE
	var hi := Vector2(across.y, usable.end.y) - body.end * SCALE
	return Rect2(lo, (hi - lo).max(Vector2.ZERO))


## The screens (see Monitors), looked up again every second or so: asking
## the system is slow, and they hardly ever change.
func screens() -> Array:
	var now := Time.get_ticks_msec()
	if _screens.is_empty() or now - _screens_at > SCREENS_FOR:
		_screens = Monitors.from_display()
		_screens_at = now
		if _screens.is_empty():  # no screen at all (headless): the window's own
			_screens = [{rect = Rect2(Vector2.ZERO, Vector2(_window.size)), usable = Rect2(Vector2.ZERO, Vector2(_window.size))}]
	return _screens

var _screens := []
var _screens_at := 0
const SCREENS_FOR := 1000


## The screen whose road the buddy's on: the one under its middle (or
## nearest it), or while driving between screens, the one it's driving on.
func road_screen() -> int:
	var screens := screens()
	var on := _monitor_part.screen() if _monitor_part.travelling() else -1
	if on < 0 or on >= screens.size():
		var body := vehicle.body
		body.position += DESIGN_OFFSET
		if facing < 0.0:
			body.position.x = ART_SIZE.x - body.end.x
		on = Monitors.under(screens, pos + body.get_center() * SCALE)
	return clampi(on, 0, screens.size() - 1)


func on_floor() -> bool:
	return absf(pos.y - bounds().end.y) < 1.0


# --- Other windows (see Ledges) -------------------------------------------------

## Landing on other windows: on in the settings (and on Windows, the one
## place the key counter can see them).
func _update_window_watch() -> void:
	var on: bool = GameState.settings.window_ledges and OS.get_name() == "Windows"
	KeyCounter.watch_windows(on)
	if not on and not ledge.is_empty():
		ledge = {}


## Where the middle of the buddy's feet is, across the screen (px).
func feet_x() -> float:
	var body := vehicle.body
	body.position += DESIGN_OFFSET
	if facing < 0.0:
		body.position.x = ART_SIZE.x - body.end.x
	return pos.x + body.get_center().x * SCALE.x


## The lowest point of the buddy (its feet or wheels) on screen, at `at`.
func _feet_y(at: Vector2) -> float:
	return at.y + (vehicle.body.end.y + DESIGN_OFFSET.y) * SCALE.y


## Whether the buddy's on (or hopping about on) another window.
func on_window() -> bool:
	return not ledge.is_empty()


## Falling from `from` to where the buddy is now: lands on the top edge of a
## window it passes, if there is one (called by Vehicle.fall()).
func catch_ledge(from: Vector2) -> void:
	_ledge_fall_frame = Engine.get_process_frames()
	if not ledge.is_empty():
		if Ledges.find(KeyCounter.ledges, ledge.id, feet_x()).is_empty():
			ledge = {}  # off the end of it
		return
	if velocity.y <= 0.0 or KeyCounter.ledges.is_empty():
		return
	var road := road_bounds()
	var body_height := (vehicle.body.end.y - vehicle.body.position.y) * SCALE.y
	var found := Ledges.caught(KeyCounter.ledges, feet_x(), _feet_y(from), _feet_y(pos),
			road.position.y + vehicle.body.position.y * SCALE.y + body_height, _feet_y(road.end) - 1.0)
	if not found.is_empty():
		ledge = found
		if randi() % 3 == 0:
			remark(GameState.to_you(Ledges.CHATTER.pick_random()), 2.5)


## Keeps up with the window the buddy's on: rides along when it moves, and
## drops off when it goes (closed, minimised, covered up), or when the buddy
## leaves it some other way than a hop (a flying ride taking off).
func _update_ledge() -> void:
	if ledge.is_empty():
		return
	var standing := on_floor()
	if not standing and Engine.get_process_frames() - _ledge_fall_frame > 1:
		ledge = {}
		return
	var now := Ledges.find(KeyCounter.ledges, ledge.id, feet_x())
	var road := road_bounds()
	if now.is_empty() or now.y - (vehicle.body.end.y - vehicle.body.position.y) * SCALE.y \
			< road.position.y + vehicle.body.position.y * SCALE.y or now.y >= _feet_y(road.end) - 1.0:
		ledge = {}
		if state == State.ASLEEP:
			_wake_up()
		return
	var moved := Ledges.shift(ledge, now)
	ledge = now
	if standing and moved != Vector2.ZERO:
		pos += moved
		apply_position()


func apply_position() -> void:
	_window.position = Vector2i(pos.round())


func _process_drag() -> void:
	var mouse := Vector2(DisplayServer.mouse_get_position())
	pos = mouse - _drag_offset
	apply_position()
	_drag_history.append([anim_time, mouse])
	while _drag_history.size() > 2 and anim_time - _drag_history[0][0] > THROW_SAMPLE_WINDOW:
		_drag_history.pop_front()


func _release() -> void:
	var throw := Vector2.ZERO
	if _drag_history.size() >= 2:
		var first: Array = _drag_history.front()
		var last: Array = _drag_history.back()
		var dt: float = last[0] - first[0]
		if dt > 0.0:
			throw = ((last[1] - first[1]) / dt).limit_length(MAX_THROW_SPEED)
	state = State.ACTIVE
	if throw.length() > 600.0:
		GameState.record_throw()
		if throw.length() > 1200.0:
			say("Wheee!", 1.5)
			Sfx.play("whee")
	vehicle.on_release(throw)


## Whether nothing's going on that needs every frame: see CALM_FPS.
func _calm() -> bool:
	return _idle_time > CALM_AFTER and heat <= 0.05 and not vehicle.is_moving() and _particles.is_empty() \
			and _flash <= 0.0 and _roast.is_empty() and _parts.all(func(part): return part.calm())


# --- Sleep ------------------------------------------------------------------

func _fall_asleep() -> void:
	state = State.ASLEEP
	_asleep_time = 0.0
	_was_camping = false
	Engine.max_fps = ASLEEP_FPS
	Sfx.play("yawn")
	_speech_time = 0.0


func _wake_up() -> void:
	var camped := is_camping()
	state = State.ACTIVE
	Engine.max_fps = ACTIVE_FPS
	_idle_time = 0.0
	_was_camping = false
	_roast = {}
	_smore_time = 0.0
	say(Camp.PACK_UP.pick_random() if camped
			else GameState.to_you(["I'm awake!", "Huh? What did I miss?", "Five more minutes..."].pick_random()))


# --- Camping ------------------------------------------------------------------

## Asleep after dark on the ground: camped by the road for the night.
func is_camping() -> bool:
	if state != State.ASLEEP or vehicle == null:
		return false
	var ground := floor_y()
	return Camp.wanted(true, Scenery.darkness(Scenery.hour()), vehicle.afloat, ground <= ART_SIZE.y + 0.5 and ground >= 24.0)


## Turned in for the night: in the tent with the door zipped.
func in_tent() -> bool:
	return is_camping() and _asleep_time > Camp.TURN_IN_AFTER


func _camp_layout() -> Dictionary:
	var t := art_transform(0.0, Vector2.ZERO, false)
	var side := 1.0 if facing >= 0.0 else -1.0
	var back: Vector2 = t * Vector2(vehicle.body.position.x, vehicle.body.end.y)
	var front: Vector2 = t * Vector2(vehicle.body.end.x, vehicle.body.end.y)
	var companion := _companion_box.size.x if _companion_box.size != Vector2.ZERO else 0.0
	return Camp.layout(back.x, front.x, floor_y(), side, companion, ART_SIZE.x)


## Sparks drifting up off the fire.
func _update_campfire(delta: float) -> void:
	_spark_timer -= delta
	if _spark_timer > 0.0:
		return
	_spark_timer = randf_range(0.15, 0.5)
	var fire: Vector2 = _camp_layout().fire
	_particles.append({pos = fire + Vector2(randf_range(-1.5, 1.5), -5.0), vel = Vector2(randf_range(-2, 2), randf_range(-9, -5)),
			age = 0.0, life = randf_range(0.8, 1.4), color = Camp.FLAME[randi_range(0, 2)], size = 0.5, grow = -0.2,
			gravity = 0.0, front = false, glow = true})


## The tent, the fire's glow, the fire and the buddy sitting up by it (until
## it turns in), in window art px.
func _draw_camp() -> void:
	var camp := _camp_layout()
	var side := 1.0 if facing >= 0.0 else -1.0
	var fire: Vector2 = camp.fire
	var flicker := 0.85 + 0.15 * sin(anim_time * 9.0) * sin(anim_time * 4.3)
	for i in 3:
		_draw_blob(fire + Vector2(0, -0.5), Vector2(14.0 - i * 4.0, 2.4 - i * 0.6), Color(Camp.GLOW, (0.12 + i * 0.08) * flicker))
	draw_set_transform_matrix(Transform2D(0.0, SCALE, 0.0, Vector2.ZERO))
	var tent: Rect2 = camp.tent
	var shut := in_tent()
	draw_texture_rect(Camp.TENT_SHUT if shut else Camp.TENT_OPEN, tent, false)
	if not shut:
		# The firelight on the tent's near side.
		draw_texture_rect(Camp.TENT_OPEN, tent, false, Color(1.0, 0.7, 0.4, 0.18 * flicker))
	var logs := Camp.LOGS.get_size() / ART_RES
	draw_texture_rect(Camp.LOGS, Rect2(fire - Vector2(logs.x / 2.0, logs.y), logs), false)
	for flame in Camp.flames(fire, anim_time):
		draw_colored_polygon(flame[0], flame[1])
	if shut:
		return
	var pilot: Rect2 = camp.pilot
	if side > 0.0:
		draw_set_transform_matrix(Transform2D(0.0, SCALE, 0.0, Vector2.ZERO))
	else:
		draw_set_transform_matrix(Transform2D(Vector2(-SCALE.x, 0), Vector2(0, SCALE.y),
				Vector2((2.0 * pilot.position.x + pilot.size.x) * SCALE.x, 0)))
	_drawing_camp = true
	draw_pilot(pilot.position)
	_drawing_camp = false
	draw_set_transform_matrix(Transform2D(0.0, SCALE, 0.0, Vector2.ZERO))
	_draw_roast(camp, side)


# --- Parts --------------------------------------------------------------------

## The little things the buddy does on the road that live in files of their
## own (scripts/parts): each updates, has things to click and draws itself.
var _rainbow_part := RainbowPart.new(self)
var _clouds_part := CloudsPart.new(self)
var _kite_part := KitePart.new(self)
var _shells_part := ShellsPart.new(self)
var _firefly_part := FireflyPart.new(self)
var _pointer_part := PointerPart.new(self)
var _visitor_part := VisitorPart.new(self)
var _ghost_part := GhostPart.new(self)
var _monitor_part := MonitorPart.new(self)
## In the order they're drawn, back to front; a click goes to the front-most
## thing under the pointer, so they're asked the other way round.
@onready var _parts: Array[BuddyPart] = [_visitor_part, _ghost_part, _rainbow_part, _clouds_part, _kite_part,
		_firefly_part, _shells_part, _pointer_part, _monitor_part]


# --- Roasting marshmallows ----------------------------------------------------

## The marshmallow on the stick (Marshmallows), {} for none: {toasted, rate}.
var _roast := {}
## Seconds left showing off the s'more just made.
var _smore_time := 0.0


## Sitting up by the campfire, so a marshmallow can go on.
func _can_roast() -> bool:
	return is_camping() and not in_tent() and GameState.road_has("marshmallows")


## Click the fire: a marshmallow on, or (with one on) off and eaten.
func _roast_click() -> void:
	if _roast.is_empty():
		_roast = {toasted = 0.0, rate = randf_range(Marshmallows.RATE.x, Marshmallows.RATE.y)}
		_smore_time = 0.0
		Engine.max_fps = ACTIVE_FPS  # smooth toasting, though it's bedtime
		say(["Marshmallow time!", "Ooh, one marshmallow, coming up.", "Golden. I want golden."].pick_random(), 1.8)
		Sfx.play("click")
	else:
		_finish_roast()


func _update_roast(delta: float) -> void:
	_smore_time = maxf(_smore_time - delta, 0.0)
	if _roast.is_empty():
		return
	if not _can_roast():
		_roast = {}
		if state == State.ASLEEP:
			Engine.max_fps = ASLEEP_FPS
		return
	_roast.toasted += _roast.rate * delta
	# Roasting keeps your buddy up.
	_asleep_time = minf(_asleep_time, Camp.TURN_IN_AFTER - 5.0)
	var at := Marshmallows.held_at(_camp_layout().fire, 1.0 if facing >= 0.0 else -1.0, anim_time)
	if _roast.toasted >= Marshmallows.ALIGHT and randf() < delta * 14.0:
		_particles.append({pos = at + Vector2(randf_range(-1, 1), -1.0), vel = Vector2(randf_range(-2, 2), randf_range(-8, -4)),
				age = 0.0, life = 0.5, color = Camp.FLAME[randi_range(0, 2)], size = 0.6, grow = -0.4, gravity = 0.0,
				front = true, glow = true})
	if _roast.toasted >= Marshmallows.GONE:
		_finish_roast()


func _finish_roast() -> void:
	var stage := Marshmallows.stage(_roast.toasted)
	_roast = {}
	if state == State.ASLEEP:
		Engine.max_fps = ASLEEP_FPS
	var feet := GameState.roast_marshmallow(stage)
	var text: String = Marshmallows.SAY[stage].pick_random()
	if stage == "golden" and GameState.stats.roast_streak > 1:
		text += " That's %d in a row!" % GameState.stats.roast_streak
	if feet > 0:
		_smore_time = 4.0
	say(text, 3.5)
	Sfx.play("coin" if stage == "golden" else "munch")
	_asleep_time = minf(_asleep_time, Camp.TURN_IN_AFTER - Marshmallows.STAY_UP)


## The stick and marshmallow from the buddy's hand over the fire, or the
## s'more just made, held up.
func _draw_roast(camp: Dictionary, side: float) -> void:
	var pilot: Rect2 = camp.pilot
	var hand := pilot.position + Vector2(11.5 if side > 0.0 else pilot.size.x - 11.5, 14.5)
	if not _roast.is_empty():
		Marshmallows.draw(self, hand, Marshmallows.held_at(camp.fire, side, anim_time), _roast.toasted)
	elif _smore_time > 0.0:
		# Held out towards the fire, to admire.
		Marshmallows.draw_smore(self, hand + Vector2(3.0 * side, -1.5 - minf(1.0, 4.0 - _smore_time)))


# --- Fishing --------------------------------------------------------------------

## The line in the water (Fishing.Line), or null when not fishing.
var _line: Fishing.Line
## Keys typed since the line went in: after FISHING_KEYS, you're back at
## work, so your buddy reels in.
var _line_keys := 0
const FISHING_KEYS := 30
## The fish just caught, shown by your buddy's head for a few seconds.
var _caught := {}
var _caught_time := 0.0
const CAUGHT_SHOWN := 6.0
const FISH_PX := 0.5  ## art px for each of a fish's pixels


## Casts a line into the water by the road here, if there is any.
func go_fishing() -> void:
	if state == State.ASLEEP:
		_wake_up()
	if not GameState.mishap.is_empty():
		say("Let's fix this %s first!" % Mishaps.find(GameState.mishap.id).name.to_lower(), 3.0)
		Sfx.play("nope")
		return
	var region: String = GameState.current_stop().region
	var water := Fishing.water(region)
	if water == "":
		say(Fishing.DRY_LINES.pick_random(), 3.0)
		Sfx.play("nope")
		return
	if on_window():
		say("Let me get down to the road first!", 2.5)
		return
	if not on_floor() or state == State.DRAG:
		say("Let me get down on the ground first!", 2.5)
		return
	_line = Fishing.Line.new(region)
	_line_keys = 0
	_idle_time = 0.0
	say("%s Into %s it goes." % [Fishing.CAST_LINES.pick_random(), water], 3.0)
	Sfx.play("cast")


func _stop_fishing(text := "") -> void:
	_line = null
	if text:
		say(text, 2.5)


func is_fishing() -> bool:
	return _line != null


func _update_fishing(delta: float) -> void:
	if _line == null:
		return
	_idle_time = 0.0  # no dozing off with a line in the water
	match _line.update(delta):
		"landed":
			Sfx.play("plop")
			_splash(_bobber_at(), 6)
		"bite":
			Sfx.play("bite")
			spawn_text("!", _head_position() + Vector2(0, -6), Vector2(0, -6), 0.9)
		"missed":
			say(Fishing.MISS_LINES.pick_random(), 2.5)
		"gone":
			_stop_fishing(Fishing.GONE_LINES.pick_random())
		"caught":
			_land(_line.catch)
			_line = null


## A fish on the bank: into the Fish log, and shown off by your buddy's head.
func _land(catch: Dictionary) -> void:
	if catch.is_empty():
		return
	var fish: Dictionary = catch.fish
	var inches: int = catch.inches
	var how := GameState.land_fish(fish.id, inches)
	_caught = fish
	_caught_time = CAUGHT_SHOWN
	var rare := "Wow, a rare one! " if fish.rarity == 3 else ""
	if how.first:
		say("%sA %s, %d inches! New in the Fish log. +%s ft" % [rare, fish.name, inches,
				Fmt.with_commas(Fishing.FIRST_CATCH_FEET)], CAUGHT_SHOWN)
		Sfx.play("coin")
	elif how.record:
		say("%sA %d-inch %s: the biggest yet!" % [rare, inches, fish.name], CAUGHT_SHOWN)
		Sfx.play("coin")
	else:
		say("%sA %s, %d inches. Back you go, little one!" % [rare, fish.name, inches], CAUGHT_SHOWN - 1.0)
		Sfx.play("splash")
	for i in 8:
		_particles.append({pos = _head_position() + Vector2(randf_range(-6, 6), -8), vel = Vector2(randf_range(-10, 10),
				randf_range(-18, -6)), age = 0.0, life = 0.9, color = Color("bfe6ff"), size = 0.75, grow = -0.5,
				gravity = 30.0, front = true})


## A click while fishing: hooks a biting fish. True if the click was for that.
func _hook() -> bool:
	if _line == null:
		return false
	match _line.hook():
		"hooked":
			Sfx.play("reel")
			say("Got one! Reeling it in...", 1.5)
			_splash(_bobber_at(), 8)
			return true
		"early":
			if not _line.warned:
				_line.warned = true
				say(Fishing.EARLY_LINE, 3.0)
			return true
	return false


## The tip of the rod, held out in front of your buddy.
func _rod_tip() -> Vector2:
	return _head_position() + Vector2(facing * 9.0, -6.0)


## Where the bobber floats: a little way out in front.
func _bobber_at() -> Vector2:
	var t := art_transform(vehicle.rotation, vehicle.offset, false)
	var front := t * Vector2(vehicle.body.end.x, vehicle.body.end.y)
	var x := clampf(front.x + facing * 16.0, 6.0, ART_SIZE.x - 6.0)
	return Vector2(x, floor_y() - 1.5)


func _splash(at: Vector2, count: int) -> void:
	for i in count:
		_particles.append({pos = at, vel = Vector2(randf_range(-12, 12), randf_range(-16, -6)), age = 0.0,
				life = 0.5, color = Color("cfeaff"), size = 0.5, grow = 0.0, gravity = 60.0, front = true})


## The rod, the line and the bobber, in window art px.
func _draw_fishing() -> void:
	if _line == null:
		return
	var tip := _rod_tip()
	var hand := _head_position() + Vector2(facing * 2.0, 3.0)
	draw_line(hand, tip, Color("6a4428"), 0.75)
	draw_rect(Rect2(hand - Vector2(0.75, 0.75), Vector2(1.5, 1.5)), Color("3a3a44"))  # the reel
	var target := _bobber_at()
	var bob := target
	if _line.phase == "cast":
		var t := clampf(_line.time / Fishing.CAST_TIME, 0.0, 1.0)
		bob = tip.lerp(target, t) + Vector2(0, -10.0 * sin(t * PI))
	elif _line.phase == "reel":
		var t := clampf(_line.time / Fishing.REEL_TIME, 0.0, 1.0)
		bob = target.lerp(tip, t) + Vector2(sin(t * 30.0) * 1.5, -4.0 * sin(t * PI))
	else:
		bob.y += sin(anim_time * 2.5) * 0.25 + _line.dip() * 2.0
	# The line, sagging a little between the rod and the water.
	var points := PackedVector2Array()
	for i in 9:
		var t := i / 8.0
		points.append(tip.lerp(bob, t) + Vector2(0, sin(t * PI) * (3.0 if _line.phase == "wait" else 1.0)))
	draw_polyline(points, Color(0.95, 0.95, 0.95, 0.7), 0.25)
	if _line.phase == "reel" and not _line.catch.is_empty():
		var fish: Dictionary = _line.catch.fish
		var size := Fishing.art_size(fish) * FISH_PX
		Fishing.draw_fish(self, fish, bob - Vector2(size.x / 2.0, 0), FISH_PX, -facing)
		return
	# The bobber: red on top, white below, half under as it dips.
	var dip := _line.dip() if _line.phase != "cast" else 0.0
	draw_rect(Rect2(bob + Vector2(-1.0, -2.0), Vector2(2.0, 1.0)), Color("e0402e"))
	if dip < 0.6:
		draw_rect(Rect2(bob + Vector2(-1.0, -1.0), Vector2(2.0, 1.0)), Color("f4f2ea"))
	if _line.phase == "bite":
		var ring := fmod(_line.time * 1.6, 1.0)
		draw_arc(target, 2.0 + ring * 5.0, PI * 1.05, PI * 1.95, 10, Color(0.8, 0.92, 1.0, 0.7 * (1.0 - ring)), 0.35)


## A pool of water by the road for the line to go in (on a boat, the
## water's already there).
func _draw_fishing_hole() -> void:
	if _line == null or vehicle.afloat:
		return
	var at := _bobber_at()
	var dark := Scenery.darkness(Scenery.hour())
	var water := Color("3d7fae").lerp(Color("1c2c48"), dark)
	_scenery_layer.draw_set_transform_matrix(Transform2D(0.0, SCALE, 0.0, Vector2.ZERO))
	for i in 4:
		var half := 10.0 - i * 2.0
		_scenery_layer.draw_rect(Rect2(at.x - half, at.y - 1.0 + i * 0.5, half * 2.0, 2.0 - i * 0.5),
				water.lightened(i * 0.05))
	var glint := fmod(anim_time * 0.5, 1.0)
	_scenery_layer.draw_rect(Rect2(at.x - 6.0 + glint * 12.0, at.y - 0.5, 1.5, 0.5), Color(1, 1, 1, 0.5))


## The fish just caught, held up by your buddy's head.
func _draw_caught() -> void:
	if _caught.is_empty() or _caught_time <= 0.0:
		return
	var px := FISH_PX * minf(SCALE.x, SCALE.y)  # held up square, whatever the buddy's shape
	var size := Fishing.art_size(_caught) * px
	var head := _head_position() * SCALE
	var at := Vector2(head.x + (6.0 * SCALE.x if facing >= 0.0 else -6.0 * SCALE.x - size.x),
			head.y - size.y - 2.0 * SCALE.y + sin(anim_time * 6.0) * 2.0)
	at.x = clampf(at.x, 0.0, ART_SIZE.x * SCALE.x - size.x)
	at.y = maxf(at.y, 0.0)
	Fishing.draw_fish(self, _caught, at, px, 1.0 if fmod(anim_time, 1.2) < 0.6 else -1.0)


# --- The night sky -----------------------------------------------------------------

## Shooting stars crossing the sky now (NightSky.new_star).
var _stars: Array = []
var _sky_rng := RandomNumberGenerator.new()
var _sky_check := 0.0
## The day your buddy last told of a meteor shower.
var _shower_told := ""
const SKY_CHECK_EVERY := 10.0


func _update_sky(delta: float) -> void:
	for star in _stars:
		star.age += delta
	_stars = _stars.filter(func(star): return star.age < NightSky.STAR_LIFE + NightSky.STAR_LINGER)
	var dark := Scenery.darkness(Scenery.hour())
	var starry := NightSky.starry(dark, _scenery.weather_now()) and road_y() < ART_SIZE.y + 4.0
	if starry and _stars.is_empty() and state != State.DRAG and GameState.road_has("night_sky"):
		var shower := not NightSky.shower_on(Scenery.date_now()).is_empty()
		if _sky_rng.randf() < NightSky.star_chance(delta, shower, is_camping()):
			_stars.append(NightSky.new_star(ART_SIZE.x, road_y(), _sky_rng))
			Sfx.play("shoot")
			if GameState.stats.wishes == 0 and state == State.ACTIVE:
				say("A shooting star! Quick, click it and make a wish!", 3.0)
	_sky_check -= delta
	if _sky_check > 0.0:
		return
	_sky_check = SKY_CHECK_EVERY
	if not starry:
		return
	var date := Scenery.date_now()
	var region: String = GameState.current_stop().region
	if _scenery.aurora_now(region) and GameState.see_sky("aurora"):
		say("Look up! The northern lights!", 5.0)
	if NightSky.is_full(NightSky.moon_phase(NightSky.unix_now())) \
			and GameState.see_sky("moon:%d" % date.month):
		say("Full moon tonight: the %s!" % NightSky.MOON_NAMES[date.month], 4.0)
	var shower := NightSky.shower_on(date)
	if not shower.is_empty() and _shower_told != GameState.today() and state == State.ACTIVE:
		_shower_told = GameState.today()
		say("It's the %s tonight! Watch for shooting stars." % shower.name, 4.5)


## The boxes (art px) besides the buddy that take a click: shooting stars,
## cars with a new licence plate, and the bobber while fishing.
func _sky_boxes() -> Array:
	var out := []
	for star in _stars:
		out.append(NightSky.star_box(star))
	if _can_roast():
		out.append(Marshmallows.fire_box(_camp_layout().fire))
	for part in _parts:
		for target in part.targets():
			out.append(target.box)
	for car in _plate_cars():
		out.append(Traffic.car_box(car))
	for critter in _new_critters():
		out.append(Wildlife.box(critter))
	for hitcher in _hitchers():
		out.append(Hitchhikers.box(hitcher))
	for sale in _sales():
		out.append(YardSale.box(sale))
	for wash in _washes():
		out.append(CarWash.box(wash))
	for drive_in in _drive_ins():
		out.append(DriveIn.box(drive_in))
	if not _package.is_empty():
		out.append(BannerPlanes.package_box(_package.pos, _package_sway()))
	if not _ispy.is_empty():
		for thing in _spy_things():
			out.append(thing.box)
	if not _quiz.is_empty():
		for chip in _quiz_layout().chips:
			out.append(_view_to_art(chip.rect))
	if _line:
		out.append(Rect2(_bobber_at() - Vector2(4, 5), Vector2(8, 7)))
	return out


func _sky_box_under_mouse() -> Rect2:
	var mouse := Vector2(DisplayServer.mouse_get_position() - _window.position) / SCALE
	for box in _sky_boxes():
		if box.has_point(mouse):
			return box
	return Rect2()


## A left click on a shooting star (a wish) or, while fishing, on the buddy
## or the bobber (to hook a fish). True if the click went to one of those.
func _click_sky() -> bool:
	var mouse := Vector2(DisplayServer.mouse_get_position() - _window.position) / SCALE
	for n in range(_parts.size() - 1, -1, -1):
		for target in _parts[n].targets():
			if target.box.has_point(mouse):
				target.click.call()
				return true
	if _can_roast() and Marshmallows.fire_box(_camp_layout().fire).has_point(mouse):
		_roast_click()
		return true
	for star in _stars:
		if NightSky.star_box(star).has_point(mouse):
			_wish_on(star)
			return true
	for car in _plate_cars():
		if Traffic.car_box(car).has_point(mouse):
			_spot_plate(car)
			return true
	for critter in _new_critters():
		if Wildlife.box(critter).has_point(mouse):
			_spot_critter(critter)
			return true
	for hitcher in _hitchers():
		if Hitchhikers.box(hitcher).has_point(mouse):
			GameState.pick_up(hitcher.person.id)
			return true
	for sale in _sales():
		if YardSale.box(sale).has_point(mouse):
			_browse_sale(sale)
			return true
	for wash in _washes():
		if CarWash.box(wash).has_point(mouse):
			_go_wash()
			return true
	for drive_in in _drive_ins():
		if DriveIn.box(drive_in).has_point(mouse):
			_go_to_movies(drive_in)
			return true
	if not _package.is_empty() and BannerPlanes.package_box(_package.pos, _package_sway()).has_point(mouse):
		_catch_package()
		return true
	if not _quiz.is_empty():
		var chips: Array = _quiz_layout().chips
		for i in chips.size():
			if _view_to_art(chips[i].rect).has_point(mouse):
				_answer_quiz(i)
				return true
	if not _ispy.is_empty():
		# The smallest thing under the pointer: a fence in front of a mesa.
		var picked := {}
		for thing in _spy_things():
			if thing.box.has_point(mouse) and (picked.is_empty() or thing.box.get_area() < picked.box.get_area()):
				picked = thing
		if not picked.is_empty():
			_guess(picked)
			return true
	if _line and (_mouse_on_vehicle() or Rect2(_bobber_at() - Vector2(4, 5), Vector2(8, 7)).has_point(mouse)):
		return _hook()
	return false


## The cars going by with a plate you haven't got yet (Traffic.cars_now),
## in view on the road.
func _plate_cars() -> Array:
	if not GameState.settings.get("traffic", true) or vehicle.afloat or vehicle.on_rails \
			or road_y() - 3.0 >= ART_SIZE.y or state == State.DRAG:
		return []
	var cars := Traffic.cars_now(anim_time, GameState.current_stop().region, road_y() - 3.0, ART_SIZE.x,
			Scenery.darkness(Scenery.hour()))
	return cars.filter(_new_plate_in_view)


func _new_plate_in_view(car: Dictionary) -> bool:
	return car.plate != "" and not GameState.plates.has(car.plate) and not _scenery.spotted.has(car.n) \
			and car.at.x < ART_SIZE.x - 2.0 and car.at.x + car.length > 2.0


var _plate_hinted := false


## The animals by the road that aren't in the field guide yet, in view
## (Scenery.critters, from the last draw).
func _new_critters() -> Array:
	if state == State.DRAG:
		return []
	return _scenery.critters.filter(_new_critter_in_view)


func _new_critter_in_view(critter: Dictionary) -> bool:
	return not GameState.critters.has(critter.kind.id) and critter.alpha > 0.3


var _critter_hinted := false
var _bingo_check := 0.0


# --- State line quiz -------------------------------------------------------------

## The question card up at the top ({} for none), with answers to click:
## {kind ("quiz", or "sale" for a yard sale), text, answers, left and time
## (seconds), and the kind's own: q (StateQuiz.question) or trinket}. And
## the state you were last in, to see a line crossed.
var _quiz := {}
var _quiz_place := ""
const QUIZ_FONT := 12
const CHIP_FONT := 11


func _on_stop_for_quiz(stop: Dictionary, _drive: int, _rewards: Array) -> void:
	var code: String = stop.get("state", "")
	if code == "" or code == _quiz_place:
		return
	var from := _quiz_place
	_quiz_place = code
	if from == "":
		return
	# After the stop's own news has been said.
	get_tree().create_timer(6.0).timeout.connect(_ask_quiz.bind(code))


func _ask_quiz(code: String) -> void:
	if not GameState.settings.road_games or not GameState.road_has("state_quiz") or not _quiz.is_empty() or not _ispy.is_empty() \
			or state in [State.DRAG, State.ASLEEP] \
			or _taking_photo or _out_of_the_way:
		return
	var q := StateQuiz.question(code, _sky_rng, GameState.current_stop().get("name", ""))
	if q.is_empty():
		return
	_quiz = {kind = "quiz", q = q, text = "Welcome to %s! %s" % [Plates.find(code).name, q.text], answers = q.answers,
			left = StateQuiz.TIME, time = StateQuiz.TIME}
	Sfx.play("pick")


func _update_quiz(delta: float) -> void:
	if _quiz.is_empty():
		return
	_quiz.left -= delta
	if _quiz.left <= 0.0:
		var card := _quiz
		_quiz = {}
		if card.kind == "sale":
			say("Maybe next time.", 2.0)
		else:
			say("Time's up! It's %s." % card.q.answer, 3.0)


func _answer_quiz(index: int) -> void:
	if _quiz.kind == "sale":
		_answer_sale(index)
		return
	var q: Dictionary = _quiz.q
	_quiz = {}
	if index == q.right:
		var feet := GameState.answer_quiz(true)
		var streak: int = GameState.stats.quiz_streak
		_celebrate("Right! %s.%s +%s ft" % [q.answer, " (%d in a row!)" % streak if streak > 1 else "",
				Fmt.with_commas(feet)], "coin")
	else:
		GameState.answer_quiz(false)
		say("Not quite: it's %s." % q.answer, 3.5)
		Sfx.play("nope")


## Where the quiz card and its answers go (text units, see text_scale): {panel, lines, chips:
## [{text, rect}]}. The answers flow in rows under the question.
func _quiz_layout() -> Dictionary:
	var font: Font = FONT
	var width := view_size().x - 16.0
	var lines := _wrap(_quiz.text, font, QUIZ_FONT, width - 14.0)
	var top := 8.0 + 4.0 + lines.size() * 14.0 + 6.0
	var chips := []
	var x := 15.0
	var y := top
	for text in _quiz.answers:
		var chip_w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, CHIP_FONT).x + 16.0
		if x + chip_w > width + 2.0 and x > 15.0:
			x = 15.0
			y += 24.0
		chips.append({text = text, rect = Rect2(x, y, chip_w, 19.0)})
		x += chip_w + 6.0
	return {panel = Rect2(8, 8, width, y + 19.0 + 8.0 - 8.0), lines = lines, chips = chips}


func _draw_quiz() -> void:
	if _quiz.is_empty() or _taking_photo:
		return
	var font: Font = FONT
	var layout := _quiz_layout()
	var panel: Rect2 = layout.panel
	_bubble_style.bg_color.a = 1.0
	_bubble_style.border_color.a = 1.0
	draw_style_box(_bubble_style, panel)
	for i in layout.lines.size():
		draw_string(font, panel.position + Vector2(7.0, 4.0 + QUIZ_FONT + i * 14.0), layout.lines[i],
				HORIZONTAL_ALIGNMENT_LEFT, -1, QUIZ_FONT, OUTLINE)
	var mouse := Vector2(DisplayServer.mouse_get_position() - _window.position) / text_scale()
	for chip in layout.chips:
		var rect: Rect2 = chip.rect
		var hover := rect.has_point(mouse)
		draw_rect(rect, Color("2e6fb0") if hover else Color("4f8fd0"))
		draw_rect(Rect2(rect.position, Vector2(rect.size.x, 2)), Color(1, 1, 1, 0.3))
		draw_string(font, rect.position + Vector2(8, 14), chip.text, HORIZONTAL_ALIGNMENT_LEFT, -1, CHIP_FONT, Color.WHITE)
	var share: float = clampf(_quiz.left / _quiz.time, 0.0, 1.0)
	draw_rect(Rect2(panel.position + Vector2(4, panel.size.y - 4.0), Vector2((panel.size.x - 8.0) * share, 2.0)),
			Color("e8763a"))


# --- Yard sales -----------------------------------------------------------------

const SALE_TIME := 20.0


## The yard sales in view (Scenery.sales), when there's no card up already.
func _sales() -> Array:
	if state == State.DRAG or not _quiz.is_empty():
		return []
	return _scenery.sales.filter(func(sale): return sale.alpha > 0.3)


# --- Drive-in movies -------------------------------------------------------------

## The film on (DriveIn), {} for none: {film, time (seconds since it started)}.
var _movie := {}
var _popcorn := 0.0


## The drive-ins in view (Scenery.drive_ins), when there's nothing on already.
func _drive_ins() -> Array:
	if state == State.DRAG or not _movie.is_empty() or not _quiz.is_empty():
		return []
	return _scenery.drive_ins.filter(func(drive_in): return drive_in.alpha > 0.3)


func _go_to_movies(drive_in: Dictionary) -> void:
	var film := DriveIn.showing(drive_in.n, GameState.current_stop().region, GameState.stubs)
	var cash := GameState.road_cash
	if not GameState.buy_ticket():
		say("A ticket's %d Road Cash, and we've only got %d. Next time!" % [DriveIn.TICKET_CASH, cash], 3.0)
		Sfx.play("nope")
		return
	_movie = {film = film, time = 0.0}
	_popcorn = 1.0
	_speech_time = 0.0
	Sfx.play("click")


func _update_movie(delta: float) -> void:
	if _movie.is_empty():
		return
	_movie.time += delta
	# Popcorn, a handful at a time.
	_popcorn -= delta
	if _popcorn <= 0.0 and DriveIn.part(_movie.time) == "scene":
		_popcorn = randf_range(1.2, 2.6)
		var from := _head_position() + Vector2(2.0 * facing, 1.0)
		for i in randi_range(1, 3):
			_particles.append({pos = from, vel = Vector2(randf_range(-5, 5), randf_range(-14, -8)), age = 0.0,
					life = 0.7, color = Color("fff6d8") if i % 2 == 0 else Color("f8e08a"), size = 0.75, grow = 0.0,
					gravity = 40.0, front = true})
		if randf() < 0.3:
			Sfx.play("munch")
	if _movie.time < DriveIn.RUN:
		return
	var film: Dictionary = _movie.film
	_movie = {}
	var feet := GameState.see_film(film.id)
	var text := "%s %s" % [DriveIn.stars_text(film), film.review]
	if feet > 0:
		text += " (New ticket stub!)"
	say(text, 5.0)
	Sfx.play("coin" if feet > 0 else "click")


## The screen in the sky: fades in, plays, fades out.
func _draw_movie_screen() -> void:
	if _movie.is_empty() or _taking_photo:
		return
	var fade := clampf(minf(_movie.time / 0.6, (DriveIn.RUN - _movie.time) / 0.6), 0.0, 1.0)
	DriveIn.draw_screen(self, _movie.film, _movie.time, fade)


## The title card and THE END, in words on the screen.
func _draw_movie_words() -> void:
	if _movie.is_empty() or _taking_photo:
		return
	var screen := Rect2(DriveIn.SCREEN.position * DEFAULT_SCALE, DriveIn.SCREEN.size * DEFAULT_SCALE)
	var font: Font = FONT
	var time: float = _movie.time
	match DriveIn.part(time):
		"title":
			var a := clampf(minf((time - 0.4) / 0.5, (DriveIn.TITLE_TIME - time) / 0.4), 0.0, 1.0)
			draw_string(font, Vector2(screen.position.x, screen.position.y + 20), "NOW SHOWING", HORIZONTAL_ALIGNMENT_CENTER,
					screen.size.x, 9, Color(0.9, 0.85, 0.7, a * 0.7))
			var lines := _movie_title_lines(_movie.film.title, font, screen.size.x - 12.0)
			for i in lines.size():
				draw_string(font, Vector2(screen.position.x, screen.position.y + 44 + i * 17 - (lines.size() - 1) * 6),
						lines[i], HORIZONTAL_ALIGNMENT_CENTER, screen.size.x, 14, Color(1.0, 0.95, 0.8, a))
		"end":
			var a := clampf(minf((time - DriveIn.TITLE_TIME - DriveIn.SCENE_TIME) / 0.4, (DriveIn.RUN - time) / 0.6),
					0.0, 1.0)
			draw_string(font, Vector2(screen.position.x, screen.get_center().y + 6), "THE END", HORIZONTAL_ALIGNMENT_CENTER,
					screen.size.x, 18, Color(1.0, 0.95, 0.8, a))


## A film's title in one line, or two if it won't fit.
func _movie_title_lines(title: String, font: Font, width: float) -> Array:
	if font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x <= width:
		return [title]
	var words := title.split(" ")
	var half := ceili(words.size() / 2.0)
	return [" ".join(words.slice(0, half)), " ".join(words.slice(half))]


# --- Road dirt and car washes ----------------------------------------------------

## Seconds left going through the car wash, and how dirty you went in.
var _washing := 0.0
var _wash_from := 0.0
var _wash_keys := 0
## Seconds left of the shine after a wash.
var _shine := 0.0
## How far the dirt remarks have got: 0 none, 1 dusty, 2 WASH ME.
var _dirt_said := 0


## The car washes in view (Scenery.washes), when you're not in one.
func _washes() -> Array:
	if state == State.DRAG or _washing > 0.0:
		return []
	return _scenery.washes.filter(func(wash): return wash.alpha > 0.3)


## How dirty your ride looks: through the wash, it comes off bit by bit.
func shown_dirt() -> float:
	if _washing > 0.0:
		return _wash_from * clampf((_washing - CarWash.WASH_TIME * 0.3) / (CarWash.WASH_TIME * 0.7), 0.0, 1.0)
	return GameState.dirt


func _go_wash() -> void:
	if GameState.dirt < 0.1:
		say("We're already sparkling! Maybe after a few more dusty miles.", 3.0)
		return
	var cash := GameState.road_cash
	var dirt := GameState.dirt
	var keys := GameState.wash()
	if keys < 0:
		say("A wash is %d Road Cash, and we've only got %d." % [CarWash.WASH_CASH, cash], 3.0)
		Sfx.play("nope")
		return
	_wash_from = dirt
	_wash_keys = keys
	_washing = CarWash.WASH_TIME
	_dirt_said = 0
	say("Into the car wash! Scrub-a-dub-dub.", 2.5)
	Sfx.play("splash")


func _update_wash(delta: float) -> void:
	if vehicle.afloat:
		GameState.rinse(CarWash.WATER_RATE * delta)
	elif vehicle.is_moving() and _scenery.weather_now() in ["rain", "storm"]:
		GameState.rinse(CarWash.RAIN_RATE * delta, CarWash.RAIN_FLOOR)
	var t := art_transform(vehicle.rotation, vehicle.offset, false)
	var body := vehicle.body
	if _washing > 0.0:
		_washing -= delta
		# Suds all over, and water spraying down from above.
		if randf() < delta * 30.0:
			var at: Vector2 = t * (body.position + Vector2(randf() * body.size.x, randf_range(0.3, 1.0) * body.size.y))
			_particles.append({pos = at, vel = Vector2(randf_range(-3, 3), randf_range(-6, -2)), age = 0.0,
					life = randf_range(0.6, 1.2), color = Color(1, 1, 1, 0.9), size = randf_range(0.6, 1.2), grow = 0.4,
					gravity = 0.0, front = true})
		if randf() < delta * 40.0:
			var at: Vector2 = t * Vector2(body.position.x + randf() * body.size.x, body.position.y - 4.0)
			_particles.append({pos = at, vel = Vector2(randf_range(-2, 2), randf_range(20, 30)), age = 0.0, life = 0.5,
					color = Color("8ac8f0"), size = 0.5, grow = 0.0, gravity = 40.0, front = true})
		if _washing <= 0.0:
			_washing = 0.0
			_shine = 20.0
			_celebrate("Squeaky clean! Double distance for %d keys." % _wash_keys if _wash_keys > 0
					else "Squeaky clean!", "coin")
		return
	if _shine > 0.0:
		_shine -= delta
		# A glint now and then on the fresh paint.
		if randf() < delta * 1.5:
			var at: Vector2 = t * (body.position + Vector2(randf() * body.size.x, randf_range(0.2, 0.7) * body.size.y))
			for i in 4:
				_particles.append({pos = at, vel = Vector2.from_angle(TAU * i / 4.0 + PI / 4.0) * 6.0, age = 0.0,
						life = 0.35, color = Color("ffffff"), size = 0.5, grow = -0.5, gravity = 0.0, front = true,
						glow = true})
	# A word when it gets dusty, and when someone writes in it.
	var dirt := GameState.dirt
	if dirt < 0.3:
		_dirt_said = 0
	if state != State.ACTIVE or _speech_time > 0.0 or vehicle.afloat:
		return
	if dirt >= CarWash.WASH_ME and _dirt_said < 2:
		_dirt_said = 2
		say("Hey! Someone wrote WASH in the dust on our ride. Rude. (But fair.)", 4.0)
	elif dirt >= 0.5 and _dirt_said < 1:
		_dirt_said = 1
		say("We're getting pretty dusty. Keep an eye out for a car wash!", 3.5)


## The dust on one paint layer of your ride (from Vehicle.draw_layer), and
## WASH ME written in it when it's filthy.
func draw_dirt(layer: Texture2D, at: Vector2) -> void:
	var dirt := shown_dirt()
	if dirt < 0.02:
		return
	for level in range(1, CarWash.LEVELS + 1):
		var amount := clampf(dirt * CarWash.LEVELS - (level - 1), 0.0, 1.0)
		if amount <= 0.0:
			break
		var specks := CarWash.specks(layer, level)
		if specks:
			draw_art(specks, at, Color(1, 1, 1, amount))
	if dirt >= CarWash.WASH_ME and _washing <= 0.0:
		var ink: Color = paint_colour_for_writing()
		ink.a = clampf((dirt - CarWash.WASH_ME) / 0.05, 0.0, 1.0)
		CarWash.write_wash_me(self, layer, at, 1.0 / ART_RES, ink)


## Clean paint, where a finger wiped the dust off.
func paint_colour_for_writing() -> Color:
	return paint.lightened(0.15) if paint != Color.WHITE else Color("e8e4dc")


## A rummage at a yard sale: one knick-knack you haven't got, to buy or not.
func _browse_sale(sale: Dictionary) -> void:
	var trinket := YardSale.offer(sale.n, GameState.current_stop().region, GameState.trinkets)
	if trinket.is_empty():
		say("Just old magazines and a lamp with no shade. You've got all the good stuff already!", 3.5)
		return
	var text := "Yard sale! %s %s, for %d Road Cash. (You've got %d.)" % ["An" if trinket.name[0] in "AEIOU" else "A",
			trinket.name.to_lower() if trinket.name != "Jackalope mount" else "jackalope mount", trinket.price,
			GameState.road_cash]
	_quiz = {kind = "sale", trinket = trinket, text = text, answers = ["Buy it", "No thanks"], left = SALE_TIME,
			time = SALE_TIME}
	Sfx.play("pick")


func _answer_sale(index: int) -> void:
	var trinket: Dictionary = _quiz.trinket
	_quiz = {}
	if index != 0:
		say("Not today, thanks!", 2.0)
		return
	if GameState.road_cash < trinket.price:
		say("We're %d Road Cash short. Next time!" % (trinket.price - GameState.road_cash), 3.0)
		Sfx.play("nope")
		return
	if GameState.buy_trinket(trinket.id):
		say("Sold! %s It's going in the Knick-knacks cabinet." % trinket.about, 4.5)
		Sfx.play("coin")


# --- I Spy ----------------------------------------------------------------------

## The game on ({} for none): {clue, target (the name of what your buddy
## spied), left (seconds), tries}.
var _ispy := {}
var _ispy_gap := ISpy.FIRST_GAP


## Everything in view to spy (ISpy): the props, the animals and the cars.
func _spy_things() -> Array:
	var out := []
	for prop in _scenery.prop_boxes:
		out.append(ISpy.prop_thing(prop.prop, prop.box))
	for critter in _scenery.critters:
		if critter.alpha > 0.5:
			out.append(ISpy.critter_thing(critter.kind, Wildlife.box(critter)))
	if GameState.settings.get("traffic", true) and not vehicle.afloat and not vehicle.on_rails \
			and road_y() - 3.0 < ART_SIZE.y:
		for car in Traffic.cars_now(anim_time, GameState.current_stop().region, road_y() - 3.0, ART_SIZE.x,
				Scenery.darkness(Scenery.hour())):
			if car.at.x > 0.0 and car.at.x + car.length < ART_SIZE.x:
				out.append(ISpy.car_thing(car.kind, Traffic.body_index(car.roll), Traffic.car_box(car)))
	return out


func _update_ispy(delta: float) -> void:
	if _ispy.is_empty():
		if state != State.ACTIVE or not GameState.settings.road_games or not GameState.road_has("i_spy"):
			return
		_ispy_gap -= delta
		if _ispy_gap > 0.0 or _speech_time > 0.0:
			return
		_ispy_gap = _sky_rng.randf_range(ISpy.GAP.x, ISpy.GAP.y)
		_start_ispy()
		return
	_ispy.left -= delta
	if _ispy.left <= 0.0:
		_end_ispy(false)


## Picks something ahead (a prop or an animal still well in view, so it
## won't go by at once) and gives the clue.
func _start_ispy() -> void:
	if road_y() - 3.0 >= ART_SIZE.y or _taking_photo or not _quiz.is_empty():
		return
	var things := _spy_things()
	var ahead := []
	for prop in _scenery.prop_boxes:
		var middle: float = prop.box.get_center().x
		if middle > ART_SIZE.x * (0.35 if facing > 0.0 else 0.1) and middle < ART_SIZE.x * (0.9 if facing > 0.0 else 0.65):
			ahead.append(ISpy.prop_thing(prop.prop, prop.box))
	if things.size() < ISpy.ENOUGH or ahead.is_empty():
		_ispy_gap = 30.0  # try again soon
		return
	var target: Dictionary = ahead[_sky_rng.randi() % ahead.size()]
	var clue := ISpy.clue_for(target, _sky_rng)
	_ispy = {clue = clue, target = target.name, left = ISpy.TIME, tries = 0}
	var line := "I spy with my little eye... %s!" % ISpy.clue_text(clue)
	if GameState.stats.ispy == 0:
		line += " Click it, by the road."
	say(line, 5.0)
	Sfx.play("pick")


func _guess(thing: Dictionary) -> void:
	if ISpy.fits(_ispy.clue, thing):
		_end_ispy(true, thing.name)
		return
	_ispy.tries += 1
	var nope: String = ["Nope", "Not that", "Close, but no", "Uh-uh"][_ispy.tries % 4]
	say("%s, that's %s! Still %s." % [nope, ISpy.a(thing.name), ISpy.clue_text(_ispy.clue)], 3.0)
	Sfx.play("nope")


func _end_ispy(won: bool, found := "") -> void:
	var target: String = _ispy.target
	_ispy = {}
	if won:
		var feet := GameState.win_ispy()
		var also := "" if found == target else " (I was thinking of %s, but that counts!)" % ISpy.a(target)
		var named := ISpy.a(found)
		_celebrate("Yes! %s!%s +%s ft" % [named[0].to_upper() + named.substr(1), also, Fmt.with_commas(feet)], "coin")
		return
	var still := _spy_things().any(func(thing): return thing.name == target)
	if still:
		say("Time's up! I spied %s, right there." % ISpy.a(target), 3.5)
	else:
		say("Aw, it went by! It was %s." % ISpy.a(target), 3.5)


## While a game's on: a little tag in the corner with the clue, and a bar
## for the time left.
func _draw_ispy_tag() -> void:
	if _ispy.is_empty() or _taking_photo:
		return
	var font: Font = FONT
	var text := tr(ISpy.tag_text(_ispy.clue))
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	var box := Rect2(Vector2(6, 6), Vector2(width + 14.0, 22.0))
	draw_rect(box.grow(1.0), Color(0.15, 0.1, 0.2, 0.85))
	draw_rect(box, Color("fff3d0"))
	draw_string(font, box.position + Vector2(7, 15), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("3a2030"))
	var share: float = clampf(_ispy.left / ISpy.TIME, 0.0, 1.0)
	draw_rect(Rect2(box.position + Vector2(0, box.size.y - 3.0), Vector2(box.size.x * share, 3.0)), Color("e8763a"))


# --- Breaks and focus sessions ---------------------------------------------------

## Break reminders and focus sessions (see Breaks).
var _breaks := Breaks.new()
var _focus_style := StyleBoxFlat.new()


## A steady clock for Breaks, in seconds.
static func _seconds() -> float:
	return Time.get_ticks_msec() / 1000.0


## Every second: a reminder to take a break, or the end of a focus session
## or of its break.
func _check_breaks() -> void:
	var every: int = GameState.settings.break_every
	match _breaks.tick(_seconds(), every):
		"remind":
			if state != State.ASLEEP and _quiz.is_empty():
				say(GameState.to_you(_breaks.reminder_text(every)), 7.0)
				squash(-0.35)  # a stretch
				Sfx.play("yawn")
		"focus_done":
			GameState.focus_session_done()
			_celebrate(Breaks.FOCUS_DONE.pick_random() % Breaks.minutes_text(
					int(Breaks.break_length(_breaks.focus_length) / 60.0)), "achievement")
			_speech_time = 7.0
			_refresh_menu()
		"break_over":
			say(Breaks.BREAK_OVER.pick_random(), 6.0)
			Sfx.play("horn")
			_refresh_menu()
	if _breaks.focusing() or _breaks.on_break():
		queue_redraw()


## Starts a focus session from the menu, or stops the one on (or its break).
func _toggle_focus() -> void:
	if _breaks.focusing() or _breaks.on_break():
		var was_focusing := _breaks.focusing()
		_breaks.stop_focus()
		GameState.focusing = false
		say("Focus session stopped." if was_focusing else "Break skipped. Back on the road!", 3.0)
	else:
		var minutes: int = GameState.settings.focus_minutes
		_breaks.start_focus(_seconds(), minutes)
		GameState.focusing = true
		say(Breaks.FOCUS_START.pick_random() % Breaks.minutes_text(minutes), 3.5)
		Sfx.play("coin")
	_refresh_menu()


## The countdown of a focus session or its break, top right.
func _draw_focus_tag() -> void:
	if _taking_photo or not (_breaks.focusing() or _breaks.on_break()):
		return
	var now := _seconds()
	var font: Font = FONT
	var text := ("FOCUS " if _breaks.focusing() else "BREAK ") + Breaks.clock(_breaks.left(now))
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	var box := Rect2(Vector2(view_size().x - width - 20.0, 6), Vector2(width + 14.0, 22.0))
	_focus_style.bg_color = Color(OUTLINE, 0.9)
	_focus_style.border_color = UiTheme.GOLD if _breaks.focusing() else UiTheme.GREEN
	_focus_style.set_border_width_all(2)
	_focus_style.set_corner_radius_all(6)
	draw_style_box(_focus_style, box)
	draw_string(font, box.position + Vector2(7, 15), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, ODOMETER_TEXT)
	var bar := Rect2(box.position + Vector2(3, box.size.y - 4.0), Vector2((box.size.x - 6.0) * _breaks.progress(now), 2.0))
	draw_rect(bar, _focus_style.border_color)


# --- Banner planes ---------------------------------------------------------------

## The banner plane in the sky ({} for none): {x, y (art px, its top-left),
## dir, text, banner (its width, art px), drop (if it'll drop a package),
## drop_at, dropped}. And the package falling (or landed): {pos (its bottom
## centre), kind, age, landed}.
var _plane := {}
var _package := {}
var _plane_gap := BannerPlanes.FIRST_GAP


func _update_planes(delta: float) -> void:
	if not _plane.is_empty():
		_plane.x += _plane.dir * BannerPlanes.SPEED * delta
		var wide := BannerPlanes.plane_size().x
		if _plane.drop and not _plane.dropped and (_plane.x - _plane.drop_at) * _plane.dir >= 0.0:
			_plane.dropped = true
			_package = {pos = Vector2(_plane.x + wide / 2.0, _plane.y + 11.0), kind = BannerPlanes.package_kind(_sky_rng),
					age = 0.0, landed = 0.0}
			if GameState.stats.packages == 0 and state == State.ACTIVE:
				say("The plane dropped something! Click the parachute before it lands!", 3.5)
		var gone: bool = _plane.x - _plane.banner - 8.0 > ART_SIZE.x if _plane.dir > 0.0 \
				else _plane.x + wide + _plane.banner + 8.0 < 0.0
		if gone:
			_plane = {}
	if not _package.is_empty():
		_package.age += delta
		var ground := road_y() - 2.0
		if _package.pos.y < ground:
			_package.pos.y = minf(_package.pos.y + BannerPlanes.FALL * delta, ground)
		else:
			_package.landed += delta
			if _package.landed > BannerPlanes.LANDED_FOR:
				_package = {}
	if _plane.is_empty() and state == State.ACTIVE and GameState.settings.sky_show and GameState.road_has("banner_planes"):
		_plane_gap -= delta
		if _plane_gap <= 0.0:
			_plane_gap = _sky_rng.randf_range(BannerPlanes.GAP.x, BannerPlanes.GAP.y)
			_launch_plane()


func _package_sway() -> float:
	return sin(_package.age * 1.6) * 1.2 if _package.landed <= 0.0 else 0.0


## Sends a plane over, by day, unless there's a storm or the sky's out of view.
func _launch_plane() -> void:
	if Scenery.darkness(Scenery.hour()) > 0.5 or _scenery.weather_now() == "storm" or road_y() > ART_SIZE.y + 4.0 \
			or not _package.is_empty():
		return
	var text := BannerPlanes.pick(_banner_context(), _sky_rng)
	var width := UiTheme.FONT_BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, BannerPlanes.FONT_SIZE).x
	var dir := 1.0 if _sky_rng.randf() < 0.5 else -1.0
	var wide := BannerPlanes.plane_size().x
	_plane = {x = -wide if dir > 0.0 else ART_SIZE.x, y = _sky_rng.randf_range(0.0, 1.0), dir = dir, text = text,
			banner = ceilf(width / SCALE.x) + 4.0, drop = _sky_rng.randf() < BannerPlanes.DROP_CHANCE,
			drop_at = _sky_rng.randf_range(24.0, ART_SIZE.x - 30.0), dropped = false}
	Sfx.play("zoom_out")


## What the banner might say about your trip (BannerPlanes.messages).
func _banner_context() -> Dictionary:
	var next := GameState.next_stop()
	var miles := absi(Route.feet_at(next) - GameState.trip_at) / Route.FEET_PER_MILE
	var greeting := Scenery.holiday_greeting(Scenery.date_now())
	var card := GameState.bingo_card()
	var rider := Hitchhikers.find(GameState.rider.get("id", ""))
	return {you = GameState.your_name, buddy = GameState.buddy_name, next = next.get("name", ""), miles = miles,
			goal_left = maxi(0, GameState.settings.daily_goal - GameState.history.get(GameState.today(), 0)),
			bingo_left = 1 if Bingo.one_away(card.marked) else 0, rider = rider.get("name", ""),
			holiday = greeting if greeting.length() <= 26 else ""}


func _catch_package() -> void:
	var kind: String = _package.kind
	var at: Vector2 = _package.pos
	_package = {}
	var amount := GameState.open_package(kind)
	match kind:
		"feet":
			say("A care package! Inside: a map with a shortcut on it. +%s ft" % Fmt.with_commas(amount), 4.0)
		"cash":
			say("A care package! Inside: %d Road Cash for the gift shops." % amount, 4.0)
		"boost":
			say("A care package! Inside: a tailwind. The next %d keys go twice as far!" % amount, 4.0)
	Sfx.play("coin")
	for i in 12:
		_particles.append({pos = at + Vector2(0, -2), vel = Vector2.from_angle(TAU * i / 12.0) * randf_range(6, 12),
				age = 0.0, life = 0.7, color = Color("fff3b0"), size = 0.6, grow = -0.5, gravity = 0.0, front = true,
				glow = true})


## The plane and its banner, and the package on its parachute.
func _draw_plane() -> void:
	var light := Scenery.daylight(Scenery.hour()).lerp(Color.WHITE, 0.3)
	if not _package.is_empty():
		var alpha := clampf((BannerPlanes.LANDED_FOR - _package.landed) / 1.5, 0.0, 1.0)
		BannerPlanes.draw_package(_scenery_layer, _package.pos, _package_sway(), alpha)
	if _plane.is_empty():
		return
	var wide := BannerPlanes.plane_size().x
	var at := Vector2(snappedf(_plane.x, 0.25), snappedf(_plane.y, 0.25))
	BannerPlanes.draw_plane(_scenery_layer, at, _plane.dir, anim_time, light)
	var banner := Rect2(at + Vector2(-3.0 - _plane.banner, 0.5), Vector2(_plane.banner, 4.5)) if _plane.dir > 0.0 \
			else Rect2(at + Vector2(wide + 3.0, 0.5), Vector2(_plane.banner, 4.5))
	var tow := at + Vector2(0.0 if _plane.dir > 0.0 else wide, 2.5)
	var end := Vector2(banner.end.x if _plane.dir > 0.0 else banner.position.x, banner.position.y + 2.25)
	_scenery_layer.draw_line(tow, end, Color(0.2, 0.2, 0.2, 0.6), 0.25)
	# The banner ripples a little in the wind.
	var cloth := Color(Color("fbf6e6") * light, 1.0)
	var edge := Color(Color("c8382a") * light, 1.0)
	var segments := int(banner.size.x / 2.0)
	for k in segments:
		var x := banner.position.x + k * banner.size.x / segments
		var dy := sin(anim_time * 6.0 + k * 0.7) * 0.35
		_scenery_layer.draw_rect(Rect2(Vector2(x, banner.position.y + dy), Vector2(banner.size.x / segments + 0.05,
				banner.size.y)), cloth)
		_scenery_layer.draw_rect(Rect2(Vector2(x, banner.position.y + dy), Vector2(banner.size.x / segments + 0.05, 0.4)),
				edge)
		_scenery_layer.draw_rect(Rect2(Vector2(x, banner.end.y + dy - 0.4), Vector2(banner.size.x / segments + 0.05, 0.4)),
				edge)
	_scenery_layer.draw_set_transform_matrix(Transform2D.IDENTITY)
	_scenery_layer.draw_string(UiTheme.FONT_BOLD, Vector2(banner.position.x * SCALE.x, (banner.position.y + 3.4) * SCALE.y),
			_plane.text, HORIZONTAL_ALIGNMENT_CENTER, banner.size.x * SCALE.x, BannerPlanes.FONT_SIZE, Color(Color("3a1a20") * light, 1.0))
	_scenery_layer.draw_set_transform_matrix(Transform2D(0.0, SCALE, 0.0, Vector2.ZERO))


# --- Hitchhikers -----------------------------------------------------------------

var _rider_chat := 40.0
var _rider_line := 0
var _hitch_hinted := false


## The hitchhikers in view who'd take a lift (Scenery.hitchers, from the
## last draw).
func _hitchers() -> Array:
	if state == State.DRAG or not GameState.rider.is_empty():
		return []
	return _scenery.hitchers.filter(func(hitcher): return hitcher.alpha > 0.3)


## Now and then your rider says something; and the first hitchhiker you
## see, your buddy points out.
func _update_rider(delta: float) -> void:
	if not _hitch_hinted and GameState.guests.is_empty() and state == State.ACTIVE and _speech_time <= 0.0:
		var hitchers := _hitchers()
		if not hitchers.is_empty():
			_hitch_hinted = true
			say("Someone's hitching a ride! Click them to give them a lift to the next stop.", 4.0)
	if GameState.rider.is_empty():
		return
	_rider_chat -= delta
	if _rider_chat > 0.0 or _speech_time > 0.0 or state != State.ACTIVE:
		return
	_rider_chat = randf_range(Hitchhikers.CHAT_GAP.x, Hitchhikers.CHAT_GAP.y)
	var person := Hitchhikers.find(GameState.rider.id)
	if person.is_empty():
		return
	say("%s: \"%s\"" % [person.name, person.chat[_rider_line % person.chat.size()]], 4.5)
	_rider_line += 1


func _on_rider_picked(person: Dictionary) -> void:
	_rider_chat = randf_range(Hitchhikers.CHAT_GAP.x, Hitchhikers.CHAT_GAP.y) * 0.5
	_rider_line = randi() % person.chat.size()
	say("%s: \"%s\"" % [person.name, person.hello % GameState.next_stop().get("name", "the next stop")], 4.5)
	Sfx.play("honk")


func _on_rider_dropped(person: Dictionary, stop: Dictionary, feet: int) -> void:
	get_tree().create_timer(5.0).timeout.connect(func():
		say("%s: \"%s\" +%s ft. (They signed your Guestbook.)" % [person.name, person.thanks, Fmt.with_commas(feet)], 5.0)
		Sfx.play("coin"))


## Your hitchhiker, sitting on the back of your ride.
func _draw_rider() -> void:
	if GameState.rider.is_empty() or state == State.DRAG or (_taking_photo and _photo_cameo):
		return
	var person := Hitchhikers.find(GameState.rider.id)
	if person.is_empty():
		return
	var size := Hitchhikers.sit_size()
	# Just behind your buddy (the pilot's 16x22 canvas), sitting at the same height.
	var seat: Vector2 = art_transform(vehicle.rotation, vehicle.offset, false) * (vehicle.pilot_at + Vector2(-3.0, 19.0))
	var bob := -absf(sin(anim_time * 6.0)) * 0.5 if vehicle.is_moving() else 0.0
	var at := Vector2(snappedf(clampf(seat.x - size.x / 2.0, 0.0, ART_SIZE.x - size.x), 0.5),
			snappedf(seat.y - size.y + bob, 0.5))
	Hitchhikers.draw(self, person, at, Hitchhikers.PX, true, facing)


## Looks at the road twice a second for anything on today's bingo card: the
## props in view, the animals, and the cars going by (their kind, colour and
## plate).
func _update_bingo(delta: float) -> void:
	_bingo_check -= delta
	if _bingo_check > 0.0 or state == State.DRAG:
		return
	_bingo_check = 0.5
	var card: Array = GameState.bingo_card().card
	var sights := []
	for prop in _scenery.seen_props:
		sights.append("prop:" + prop)
	for critter in _scenery.critters:
		if critter.alpha > 0.6:
			sights.append("critter:" + critter.kind.id)
	if GameState.settings.get("traffic", true) and not vehicle.afloat and not vehicle.on_rails \
			and road_y() - 3.0 < ART_SIZE.y:
		for car in Traffic.cars_now(anim_time, GameState.current_stop().region, road_y() - 3.0, ART_SIZE.x,
				Scenery.darkness(Scenery.hour())):
			if car.at.x < 4.0 or car.at.x + car.length > ART_SIZE.x - 4.0:
				continue
			sights.append("car:" + car.kind)
			sights.append("colour:%d" % Traffic.body_index(car.roll))
			if car.plate != "":
				sights.append("plate:" + car.plate)
	for id in sights:
		if id in card:
			GameState.mark_bingo(id)


func _on_bingo_marked(id: String) -> void:
	if _speech_time > 0.0 or id.begins_with("do:"):
		return
	var card := GameState.bingo_card()
	var left: int = card.marked.count(false)
	var line := "%s! That's on the bingo card." % Bingo.label(id)
	if left > 0 and Bingo.one_away(card.marked):
		line += " One away from a line!"
	say(line, 2.5)
	Sfx.play("click")


func _on_bingo_won(lines: int, feet: int, blackout: bool) -> void:
	var text := "BINGO! +%s ft" % Fmt.with_commas(feet)
	if lines > 1:
		text = "Double BINGO! +%s ft" % Fmt.with_commas(feet) if lines == 2 else "%d BINGOs! +%s ft" % [lines, Fmt.with_commas(feet)]
	if blackout:
		text = "BLACKOUT! The whole card! +%s ft" % Fmt.with_commas(feet)
	_celebrate(text, "achievement")


## Tells you about the field guide the first time a glinting animal turns up.
func _update_critters() -> void:
	if _critter_hinted or not GameState.critters.is_empty() or state != State.ACTIVE:
		return
	var new := _new_critters()
	if not new.is_empty():
		_critter_hinted = true
		say("Look, a %s by the road! Click it to put it in your field guide." % new[0].kind.name.to_lower(), 4.0)


func _spot_critter(critter: Dictionary) -> void:
	var kind: Dictionary = critter.kind
	if not GameState.see_critter(kind.id):
		return
	var called: String = kind.name if kind.id == "nene" else kind.name.to_lower()
	var line := "A %s! %s" % [called, kind.about]
	if kind.rarity == "rare":
		line = "A %s! That's a rare one. %s" % [called, kind.about]
	elif kind.rarity == "legendary":
		line = "Was that... %s?! %s" % ["BIGFOOT" if kind.id == "bigfoot" else "a " + called, kind.about]
	line += " (%d of %d in the field guide)" % [GameState.critters.size(), Wildlife.KINDS.size()]
	if kind.rarity == "legendary":
		_celebrate(line, "achievement")
	else:
		Sfx.play("coin")
	say(line, 5.5)
	var at: Vector2 = critter.at + Vector2(critter.size.x / 2.0, 0.0)
	for i in 10:
		_particles.append({pos = at, vel = Vector2.from_angle(TAU * i / 10.0) * randf_range(6, 12), age = 0.0,
				life = 0.7, color = Color("fff3b0"), size = 0.6, grow = -0.5, gravity = 0.0, front = true, glow = true})


## Tells you about the plate game the first time a glinting plate comes by.
func _update_plates() -> void:
	if _plate_hinted or not GameState.plates.is_empty() or state != State.ACTIVE:
		return
	if not _plate_cars().is_empty():
		_plate_hinted = true
		say("See that glint on the car? Click it to spot its licence plate!", 3.5)


func _spot_plate(car: Dictionary) -> void:
	_scenery.spotted[car.n] = true
	if _scenery.spotted.size() > 50:
		_scenery.spotted.clear()
		_scenery.spotted[car.n] = true
	GameState.spot_plate(car.plate)
	var plate := Plates.find(car.plate)
	say("%s plate! %s. (%d of %d on the board)" % [plate.name, plate.nickname, GameState.plates.size(),
			Plates.PLATES.size()], 4.0)
	Sfx.play("coin")
	var at: Vector2 = car.at + Vector2(car.length, -2.0)
	for i in 10:
		_particles.append({pos = at, vel = Vector2.from_angle(TAU * i / 10.0) * randf_range(6, 12), age = 0.0,
				life = 0.7, color = Color("fff3b0"), size = 0.6, grow = -0.5, gravity = 0.0, front = true, glow = true})


func _wish_on(star: Dictionary) -> void:
	_stars.erase(star)
	var head := NightSky.star_head(star)
	var text := GameState.make_wish()
	say("%s The next %d keys go twice as far." % [text, NightSky.WISH_KEYS], 4.5)
	Sfx.play("wish")
	for i in 14:
		_particles.append({pos = head, vel = Vector2.from_angle(TAU * i / 14.0) * randf_range(8, 16), age = 0.0,
				life = 0.9, color = Color("fff3b0"), size = 0.75, grow = -0.6, gravity = 0.0, front = true, glow = true})


# --- Birthday ------------------------------------------------------------------

## On your buddy's birthday, the first time they're awake: a present of
## bonus feet, and a party.
func _check_birthday() -> void:
	if state != State.ACTIVE or not Scenery.is_birthday(Scenery.date_now()):
		return
	var feet := GameState.birthday_present()
	if feet == 0:
		return
	_celebrate("%s Here's to the road ahead: +%s ft" % [Scenery.holiday_greeting(Scenery.date_now()),
			Fmt.with_commas(feet)], "achievement")
	_speech_time = 6.0
	for i in 3:
		get_tree().create_timer(0.4 + i * 0.5).timeout.connect(_firework)


# --- Mishaps -------------------------------------------------------------------

func _on_mishap_started(kind: Dictionary) -> void:
	heat = 0.0
	vehicle.rest()
	if _line:
		_stop_fishing("")
	say(kind.start + " Keep typing to fix it, or click me to help.", 5.0)
	Sfx.play(kind.sound)
	if kind.prop == "steam":
		_puff(16)


func _on_mishap_fixed(kind: Dictionary, feet: int) -> void:
	_celebrate("%s +%s ft" % [kind.fix, Fmt.with_commas(feet)], "unlock")
	_speech_time = 4.0
	Sfx.play("coin")


## A bit of work on the repair: a clink and a spark or two (or a puff of
## steam, a splash...).
func _fixing(keys: int) -> void:
	if GameState.mishap.is_empty():
		return
	_fix_clinks += keys
	if _fix_clinks < 6:
		return
	_fix_clinks = 0
	var kind := Mishaps.find(GameState.mishap.id)
	var at := _mishap_spot()
	match kind.prop:
		"steam":
			_puff(3)
		"weeds", "patch":
			_splash(Vector2(at.x, floor_y() - 1.0), 3)
		_:
			Sfx.play("click")
			for i in 3:
				_particles.append({pos = at + Vector2(0, -2), vel = Vector2(randf_range(-10, 10), randf_range(-14, -6)),
						age = 0.0, life = 0.35, color = Color("ffe08a"), size = 0.5, grow = -0.8, gravity = 40.0,
						front = true, glow = true})


var _fix_clinks := 0


## Steam rising from the front of the ride.
func _puff(count: int) -> void:
	var at := _mishap_spot(true) + Vector2(0, -6)
	for i in count:
		_particles.append({pos = at + Vector2(randf_range(-2, 2), 0), vel = Vector2(randf_range(-3, 3), randf_range(-12, -6)),
				age = 0.0, life = randf_range(0.8, 1.4), color = Color(0.95, 0.95, 0.97, 0.7), size = 1.2, grow = 1.6,
				gravity = -4.0, front = true, glow = false})


## Where the work is going on: by the back of the ride on the ground, or
## (`front`) by its front.
func _mishap_spot(front := false) -> Vector2:
	var t := art_transform(vehicle.rotation, vehicle.offset, false)
	var x: float = vehicle.body.end.x if front else vehicle.body.position.x
	var spot := t * Vector2(x, vehicle.body.end.y)
	return Vector2(clampf(spot.x, 4.0, ART_SIZE.x - 4.0), floor_y() - 0.5)


## The prop by the ride while a mishap's being fixed, and how far along the
## repair is: a little bar over your buddy's head.
func _draw_mishap() -> void:
	if GameState.mishap.is_empty():
		return
	var kind := Mishaps.find(GameState.mishap.id)
	var back := _mishap_spot()
	var front := _mishap_spot(true)
	var ground := floor_y()
	var away := -facing  # the back of the ride is behind the way it faces
	var ink := Color("2e2a40")
	match kind.prop:
		"jack":
			# A spare tire leaning by the back, and the jack under it.
			var tire := back + Vector2(away * 5.0, -3.0)
			draw_circle(tire, 3.0, ink)
			draw_circle(tire, 2.4, Color("26222e"))
			draw_circle(tire, 1.1, Color("8a8698"))
			draw_rect(Rect2(back + Vector2(-1.5, -2.5), Vector2(3, 2.5)), ink)
			draw_rect(Rect2(back + Vector2(-1.0, -2.0), Vector2(2, 2)), Color("c84a3a"))
		"gascan":
			var can := front + Vector2(facing * 5.0, 0)
			draw_rect(Rect2(can + Vector2(-2.5, -5.5), Vector2(5, 5.5)), ink)
			draw_rect(Rect2(can + Vector2(-2.0, -5.0), Vector2(4, 5)), Color("d8382e"))
			draw_rect(Rect2(can + Vector2(-1.0, -4.0), Vector2(2, 1)), Color("f0d040"))
			draw_line(can + Vector2(1.5, -5.5), can + Vector2(3.0, -7.0), ink, 0.75)
		"wrench", "horseshoe", "pebble":
			var on_ground := back + Vector2(away * 4.0, 0)
			if kind.prop == "horseshoe":
				draw_arc(on_ground + Vector2(0, -1.5), 1.6, PI * 0.1, PI * 1.9, 10, Color("9a9aa6"), 0.9)
			elif kind.prop == "pebble":
				draw_circle(on_ground + Vector2(0, -0.7), 0.9, Color("8a8070"))
			else:
				draw_line(on_ground + Vector2(-2.5, -0.5), on_ground + Vector2(2.0, -0.5), Color("9a9aa6"), 0.9)
				draw_circle(on_ground + Vector2(2.5, -0.6), 0.9, Color("9a9aa6"))
		"weeds":
			for k in 5:
				var x := back.x + away * (1.0 + k * 1.6)
				var sway := sin(anim_time * 2.0 + k) * 0.8
				draw_line(Vector2(x, ground), Vector2(x + sway, ground - 2.5 - (k % 3)), Color("3a7a3a"), 0.75)
		"patch":
			var patch := (back + front) / 2.0 + Vector2(0, -2.0)
			draw_rect(Rect2(patch - Vector2(1.5, 1.0), Vector2(3, 2)), Color("e8d8b0"))
			draw_line(patch - Vector2(1.5, 1.0), patch + Vector2(1.5, 1.0), ink, 0.4)
			draw_line(patch + Vector2(-1.5, 1.0), patch + Vector2(1.5, -1.0), ink, 0.4)
		"cow":
			var cow := front + Vector2(facing * 11.0, 0)
			var dir := -facing  # looking back at the train
			draw_rect(Rect2(cow + Vector2(-4.5, -6.5), Vector2(9, 4.5)), ink)
			draw_rect(Rect2(cow + Vector2(-4.0, -6.0), Vector2(8, 3.5)), Color("f4f0e8"))
			draw_rect(Rect2(cow + Vector2(-2.0, -6.0), Vector2(2.5, 2)), Color("2a2628"))
			for leg in [-3.5, -1.5, 1.5, 3.0]:
				draw_rect(Rect2(cow + Vector2(leg, -2.5), Vector2(1, 2.5)), ink)
			var head := cow + Vector2(dir * 5.0, -6.5)
			draw_rect(Rect2(head - Vector2(1.5, 1.0), Vector2(3, 3)), Color("f4f0e8"))
			draw_rect(Rect2(head + Vector2(-1.5, 1.2), Vector2(3, 1)), Color("e8a0a0"))
		"bird":
			var perch := _head_position() + Vector2(away * 6.0, -3.0 + sin(anim_time * 6.0) * 0.2)
			draw_circle(perch, 1.4, Color("6a5a4a"))
			draw_circle(perch + Vector2(facing * 1.2, -1.0), 0.9, Color("6a5a4a"))
			draw_rect(Rect2(perch + Vector2(facing * 2.0 - 0.3, -1.2), Vector2(0.8, 0.4)), Color("f0b030"))
	# How far along the fix is.
	var at := Vector2(clampf(back.x + away * 12.0, 9.0, ART_SIZE.x - 9.0), ground - 11.0)
	var bar := Rect2(at - Vector2(7, 0), Vector2(14, 2))
	draw_rect(bar.grow(0.5), ink)
	draw_rect(bar, Color("4a4658"))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * GameState.mishap_progress(), bar.size.y)), Color("f0c040"))


# --- Typing & celebrations -----------------------------------------------------

func _on_keys_counted(keys: int) -> void:
	_idle_time = 0.0
	var back := _breaks.typed(_seconds()) == "back"
	if back:
		# After the buddy's own nap, if it was asleep: welcome back, not "I'm awake!".
		get_tree().create_timer(0.1).timeout.connect(func(): say(GameState.to_you(Breaks.WELCOME_BACK.pick_random()), 4.0))
	if _line and _line.phase != "reel":
		_line_keys += keys
		if _line_keys > FISHING_KEYS:
			_stop_fishing("Reeling in. Back on the road!")
	if state == State.ASLEEP:
		_wake_up()
	if not GameState.mishap.is_empty():
		_fixing(keys)  # stopped by the road until it's fixed
		_cheer_new_year()
		return
	heat = minf(heat + keys * HEAT_PER_KEY, MAX_HEAT)
	_odometer_time = ODOMETER_SHOW
	_odometer_bump = 1.0
	_scenery.advance(keys * sqrt(GameState.stride() / 2.5), 1.0)  # the road always goes the same way
	_cheer_new_year()


## Something new has come along on the road (Unfolding): your buddy says
## so, unless its setting has it turned off.
func _on_road_opened(step: Dictionary) -> void:
	if step.setting != "" and not GameState.settings.get(step.setting, true):
		return
	get_tree().create_timer(2.0).timeout.connect(func(): say(step.say, 6.0))


func _on_combo_changed(tier: int) -> void:
	# Cheered when it goes up, but only once in a while for the same tier, so
	# typing that speeds up and slows down doesn't ring out over and over.
	var now := Time.get_ticks_msec()
	if tier > 0 and (tier > _combo_cheered_tier or now - _combo_cheered_ms > COMBO_CHEER_GAP_MS):
		_combo_cheered_tier = tier
		_combo_cheered_ms = now
		say(["", "Cruising!", "Full throttle!"][tier], 2.0)
		Sfx.play("coin")


func _on_feet_changed() -> void:
	var next := GameState.next_stop()
	var miles_left := GameState.feet_to(next) / Route.FEET_PER_MILE
	if miles_left < ALMOST_THERE_MILES and _almost_there != next.id and _speech_time <= 0.0:
		_almost_there = next.id
		say("Almost in %s!" % next.name)


func _on_stop_reached(stop: Dictionary, drive: int, rewards: Array) -> void:
	var text := "Welcome to %s!" % Route.label(stop)
	var trip_end := GameState.ends_drive(stop)
	if trip_end:
		_trip_end_ms = Time.get_ticks_msec()
	elif Time.get_ticks_msec() - _trip_end_ms < TRIP_END_HOLD_MS and _trip_end_ms > 0:
		# Just carried past a stop on the new trip (by the award for the one
		# just finished): tell of it after the end of the trip, not over it.
		var wait := (TRIP_END_HOLD_MS - (Time.get_ticks_msec() - _trip_end_ms)) / 1000.0 + 0.1
		get_tree().create_timer(wait).timeout.connect(_on_stop_reached.bind(stop, drive, rewards))
		return
	if trip_end:
		text = "We made it to %s! End of %s!" % [stop.name, GameState.drive_name()]
	elif drive > 1 and rewards.is_empty():
		text = "Back in %s!" % Route.label(stop)
	if not rewards.is_empty():
		text += " Unlocked: %s" % ", ".join(rewards.map(func(item): return item.name))
		if rewards.any(func(item): return item.get("id") == GameState.best_vehicle().id \
				or str(item.get("id")).begins_with("engine_")):
			text += ". Now %s ft per key!" % Fmt.stride_text()
	_celebrate(text, "achievement" if trip_end else "unlock")
	_speech_time = 6.0
	if stop.get("major", false):
		get_tree().create_timer(COMPANION_REACTS_AFTER).timeout.connect(_companion_reacts.bind(stop))
	if GameState.settings.stop_card:
		_show_stop_card(stop, rewards)
	if trip_end:
		for i in FIREWORKS:
			get_tree().create_timer(0.6 + i * 0.45 + randf() * 0.2).timeout.connect(_firework)
		get_tree().create_timer(6.5).timeout.connect(func():
			var next := GameState.trip()
			var again: bool = GameState.trips_done.get(next.id, 0) > 0
			var where: String = GameState.drive_name() if GameState.is_part_trip() \
					else "%s, %s to %s" % [next.name, next.from, next.to]
			say("%s %s!" % ["Off on" if not again else "Back on", where]))


## The card by the buddy for a stop just reached (scripts/stop_card.gd).
## Passing several stops at once shows the last of them.
func _show_stop_card(stop: Dictionary, rewards: Array) -> void:
	if _garage_is_open() or _out_of_the_way or _behind:
		return  # it would sit over the Garage's buttons; the Garage shows it all
	if _stop_card and _stop_card.showing_trip_end() and not GameState.ends_drive(stop):
		return
	_make_stop_card()
	var trip_end := GameState.ends_drive(stop)
	_stop_card.fill(stop, rewards, GameState.upcoming_trip() if trip_end else {},
			GameState.trip_recap(Route.trip_of(stop)) if trip_end else {})
	_stop_card.pop_up(Rect2i(_window.position, _window.size), _window.current_screen)


func _make_stop_card() -> void:
	if _stop_card != null:
		return
	_stop_card = StopCard.new()
	_stop_card.choose_trip.connect(_choose_trip)
	add_child(_stop_card)
	_stop_card.visibility_changed.connect(func():
		if not _stop_card.visible:
			_stop_card.queue_free()
			_stop_card = null)


func _trip_chatter() -> Array:
	var next := GameState.next_stop()
	var miles_left := Fmt.miles_text(GameState.feet_to(next))
	return ["Next stop: %s!" % Route.label(next), "%s miles to %s." % [miles_left, next.name], next.sight + "!",
			"%s feet so far!" % Fmt.with_commas(GameState.feet)]


func _on_souvenir_found(souvenir: Dictionary) -> void:
	say("A souvenir from %s: %s!" % [souvenir.place, souvenir.name.to_lower()], 4.0)
	Sfx.play("coin")
	if not GameState.settings.stop_card:
		return
	if _stop_card and _stop_card.visible:
		_stop_card.add_souvenir(souvenir)  # picked up at the stop on the card
		return
	if _garage_is_open() or _out_of_the_way or _behind:
		return
	_make_stop_card()
	_stop_card.fill_souvenir(souvenir)
	_stop_card.pop_up(Rect2i(_window.position, _window.size), _window.current_screen)


## The Garage's trip cards, from the card at the end of a trip.
func _choose_trip() -> void:
	open_garage()
	_garage.open_trip_choice()


## A firework bursting over the buddy's head, at the end of a trip: a ring of
## glowing sparks that fall and fade, with a pop.
func _firework() -> void:
	var at := _head_position() + Vector2(randf_range(-30, 30), randf_range(-26, -12))
	at = at.clamp(Vector2(20, 20), Vector2(ART_SIZE) - Vector2(20, 20))
	var color: Color = FIREWORK_COLORS.pick_random()
	var sparks := 22
	for i in sparks:
		var angle := TAU * i / sparks + randf_range(-0.1, 0.1)
		var speed := randf_range(18, 24)
		_particles.append({pos = at, vel = Vector2.from_angle(angle) * speed, age = 0.0, life = randf_range(0.9, 1.3),
				color = color.lightened(randf_range(0.0, 0.3)), size = 1.8, grow = -1.0, gravity = 22.0, front = true, glow = true})
	_particles.append({pos = at, vel = Vector2.ZERO, age = 0.0, life = 0.25, color = Color(1, 1, 0.9), size = 4.0,
			grow = -12.0, gravity = 0.0, front = true, glow = true})
	Sfx.play("firework")


func _celebrate(text: String, sound: String) -> void:
	say(text, 4.0)
	Sfx.play(sound)
	var from := _head_position()
	for i in 30:
		_particles.append({pos = from, vel = Vector2(randf_range(-35, 35), randf_range(-70, -25)), age = 0.0,
				life = randf_range(1.0, 1.8), color = CONFETTI.pick_random(), size = 1.0, grow = 0.0, gravity = 70.0, front = true})


func _on_petted() -> void:
	_pet_rub = 0.0
	_pet_cooldown = PET_COOLDOWN
	_idle_time = 0.0
	GameState.record_pet()
	_companion_hop = 1.0
	Sfx.play("giggle")
	if state == State.ASLEEP:
		say("*happy snore*", 2.0)
	else:
		say(["Hehe!", "That tickles!", "Aww, thanks!", "Best friends!", "More pets please!"].pick_random(), 2.0)
	var from := _head_position()
	if _companion_box.size != Vector2.ZERO:
		# Your companion perks up too, with a heart of its own.
		_particles.append({pos = _companion_box.get_center() - Vector2(0, _companion_box.size.y / 2.0), vel = Vector2(0, -10),
				age = 0.0, life = 1.4, color = HEART, heart = true, front = true})
	for i in 5:
		_particles.append({pos = from + Vector2(randf_range(-8, 8), randf_range(-2, 2)),
				vel = Vector2(randf_range(-6, 6), randf_range(-14, -8)), age = 0.0, life = 1.4,
				color = HEART, heart = true, front = true})


func _on_any_screen(point: Vector2) -> bool:
	for screen in DisplayServer.get_screen_count():
		var rect := Rect2(DisplayServer.screen_get_position(screen), DisplayServer.screen_get_size(screen))
		if rect.grow(64).has_point(point + ART_SIZE * SCALE / 2.0):
			return true
	return false


const EMBEDDED_HELP := "Desktop Buddy is running inside Godot's Game tab, where it can't drive along your desktop " \
		+ "and some of its buttons won't respond.\n\nTo run it properly: in Godot's Game tab, click the menu " \
		+ "next to the Embed button (three dots) and untick \"Embed Game on Next Play\", then press Run again. " \
		+ "(Or Editor > Editor Settings > Run > Window Placement > Game Embed Mode: Disabled.)"


## Whether the game is shown inside the Godot editor's Game tab.
static func running_in_editor_tab() -> bool:
	return Engine.has_method("is_embedded_in_editor") and Engine.call("is_embedded_in_editor")


## Waves from the road (the Garage's "Where's my buddy?"): a flash, a honk
## and a hello, so it's easy to spot.
func wave() -> void:
	_flash = 1.0
	queue_redraw()
	say("Here I am!", 3.0)
	Sfx.play("honk")


# --- Out of the way of full-screen programs ---------------------------------------

## Whether another program's running full screen on the buddy's screen (a
## game, a film, a slideshow) and the buddy's out of its way: its window
## hidden and its sounds quiet. It keeps counting your keys (they move you
## along the road as ever), but nothing pops up, and the things that wait for
## a click (a quiz, I Spy, a care package, a bite on the line, a typing
## challenge) wait till it's back. Windows only: the key counter
## (tools/key_counter.py) says when, and hides the window, which Godot can't.
## It's out of the way in just the same way while you've hidden it for a
## while (see Hiding).
var _out_of_the_way := false
## Hide for a while (the right-click menu, the shortcut, the tray icon).
var _hiding := Hiding.new()
## Whether the window's only been made see-through and click-through, where
## the key counter couldn't hide it (not on Windows, or not running).
var _faded_out := false


func _update_out_of_the_way() -> void:
	var fullscreen := KeyCounter.other_app_fullscreen
	var streaming: bool = GameState.settings.stream_mode
	set_out_of_the_way(_hiding.hidden()
			or StreamMode.hides_for_fullscreen(fullscreen, GameState.settings.fullscreen_hide, streaming))
	_set_behind(StreamMode.goes_behind(fullscreen, streaming))


## In stream mode a full-screen game doesn't hide the buddy (OBS can't
## capture a hidden window): its window goes behind the game instead, no
## longer on top, and comes back on top when the game's gone. Cards that
## would pop up over the game wait.
var _behind := false


func _set_behind(on: bool) -> void:
	if on == _behind:
		return
	_behind = on
	_window.always_on_top = not on
	if on:
		KeyCounter.send_to_back()
		if _stop_card:
			_stop_card.hide()
		_menu.hide()


func set_out_of_the_way(on: bool) -> void:
	if on == _out_of_the_way:
		return
	_out_of_the_way = on
	GameState.out_of_the_way = on
	if not KeyCounter.show_window(not on) or _faded_out:
		_fade_out(on)
	if on:
		_monitor_part.stop()
		if _stop_card:
			_stop_card.hide()
		_menu.hide()
		_speech_time = 0.0
		if state == State.DRAG:
			_release()
	else:
		Engine.max_fps = ASLEEP_FPS if state == State.ASLEEP else ACTIVE_FPS


func is_out_of_the_way() -> bool:
	return _out_of_the_way


## Where the window can't be hidden (see _faded_out), it draws nothing and
## lets every click through instead.
func _fade_out(on: bool) -> void:
	_faded_out = on
	visible = not on
	_scenery_layer.visible = not on
	_last_hitbox = PackedVector2Array()  # set afresh by _update_passthrough


## Hides the buddy for `minutes` (0: till you bring it back).
func hide_for_a_while(minutes: int) -> void:
	_hiding.hide_for(minutes, _seconds())
	_update_out_of_the_way()


## Brings it back from hiding for a while.
func come_back() -> void:
	if not _hiding.hidden():
		return
	_hiding.come_back()
	_came_back()


func _came_back() -> void:
	_update_out_of_the_way()
	if not _out_of_the_way:  # (a full-screen program might still be up)
		say("I'm back!", 2.5)


func is_hiding() -> bool:
	return _hiding.hidden()


func _on_hide_shortcut() -> void:
	if not GameState.settings.hide_shortcut:
		return
	if _hiding.hidden():
		come_back()
	else:
		hide_for_a_while(Hiding.SHORTCUT_MINUTES)


## Every second: back from hiding when the time's up.
func _check_hiding() -> void:
	if _hiding.tick(_seconds()):
		_came_back()


func say(text: String, seconds := 3.5) -> void:
	_speech = tr(text)
	_speech_time = seconds


## Seconds since the buddy last pointed something out unprompted.
var _since_remark := REMARK_GAP
## At least this long between unprompted remarks, so the little things
## along the way don't keep popping up bubbles.
const REMARK_GAP := 45.0


## Points something out, unprompted: only if the buddy's chatty, nothing
## else is being said or asked, and it's been a while. True if it was said.
func remark(text: String, seconds := 3.0) -> bool:
	if not GameState.settings.chatty or _speech_time > 0.0 or not _quiz.is_empty() or not _movie.is_empty() \
			or _breaks.focusing() or _since_remark < REMARK_GAP or state == State.ASLEEP or _out_of_the_way:
		return false
	_since_remark = 0.0
	say(text, seconds)
	return true


func _greeting() -> String:
	var holiday := Scenery.holiday_greeting(Scenery.date_now())
	if holiday:
		return holiday
	var hour: int = Time.get_time_dict_from_system().hour
	if hour < 5:
		return "Up late, huh?"
	if hour < 12:
		return "Good morning!"
	if hour < 18:
		return "Good afternoon!"
	return "Good evening!"


## Lines with names in, once your buddy has one, knows yours, or your
## companion has one.
func _name_chatter() -> Array:
	var lines := []
	if GameState.your_name:
		lines += ["Hey %s, look at that view!" % GameState.your_name, "Thanks for the drive, %s!" % GameState.your_name,
				"%s, you're the best co-pilot." % GameState.your_name]
	if GameState.buddy_name:
		lines.append("%s's on the road again!" % GameState.buddy_name)
	var pet := GameState.equipped("pet")
	if pet.get("kind", "") != "" and GameState.pet_names.has(pet.id):
		lines.append("%s's having the best time back there." % GameState.pet_called(pet))
	return lines


## Your buddy answers to a new name, or says hello to yours.
func _on_name_changed(who: String) -> void:
	match who:
		"buddy":
			if GameState.buddy_name:
				say(["%s? I love it!", "%s it is! That's me!", "Call me %s from now on!"].pick_random() % GameState.buddy_name, 3.5)
			else:
				say("Just plain buddy again? Okay!", 3.0)
		"you":
			if GameState.your_name:
				say("Nice to meet you, %s!" % GameState.your_name, 3.5)
		_:
			var pet := Catalog.find("pet", who)
			if GameState.pet_names.has(who):
				if GameState.loadout.pet == who:
					companion_does(Companion.trick(pet.kind).move)
				say("Say hello to %s!" % GameState.pet_called(pet), 3.0)
	Sfx.play("giggle")


## A holiday's chatter, said twice as often as anything else.
func _holiday_chatter() -> Array:
	var date := Scenery.date_now()
	var lines: Array = Scenery.HOLIDAY_CHATTER.get(Scenery.holiday(date), [])
	if lines.is_empty():
		# No holiday: a line or two about the season instead, said as often
		# as anything else.
		return Scenery.SEASON_CHATTER.get(Scenery.outdoor_season(date), [])
	return lines + lines


# --- Particles ----------------------------------------------------------------

## Art transform: vehicle art (facing right) -> window. Rotates around the
## vehicle's pivot, then mirrors when facing left.
func art_transform(rotation_angle := vehicle.rotation, offset := vehicle.offset, scaled := true) -> Transform2D:
	var t := Transform2D(0.0, -vehicle.pivot)
	t = Transform2D(rotation_angle, Vector2.ZERO) * t
	t = Transform2D(0.0, vehicle.pivot + offset + DESIGN_OFFSET) * t
	if facing < 0.0:
		t = Transform2D(Vector2(-1, 0), Vector2(0, 1), Vector2(ART_SIZE.x, 0)) * t
	if scaled:
		t = Transform2D(0.0, SCALE, 0.0, Vector2.ZERO) * t
	return t


## Spawns a square particle at a point on the vehicle (art px, facing right).
## Glowing particles get a soft halo, for fire, sparkles and lights.
func spawn(at: Vector2, vel: Vector2, color: Color, life: float, size: float, grow: float, gravity := 0.0,
		glow := false) -> void:
	var t := art_transform(vehicle.rotation, vehicle.offset, false)
	_particles.append({pos = t * at, vel = t.basis_xform(vel), age = 0.0, life = life, color = color,
			size = size, grow = grow, gravity = gravity, front = false, glow = glow})


## Squashes the buddy flat (amount > 0, e.g. on landing) or stretches it tall
## (amount < 0, e.g. when jumping); it springs back by itself.
func squash(amount: float) -> void:
	_squash = clampf(amount, -0.3, 0.3)
	_squash_velocity = 0.0


func spawn_text(text: String, at: Vector2, vel: Vector2, life: float) -> void:
	_particles.append({pos = at, vel = vel, age = 0.0, life = life, color = OUTLINE, text = text, front = true})


func _head_position() -> Vector2:
	return art_transform(vehicle.rotation, vehicle.offset, false) * (vehicle.pilot_at + Vector2(8, 4))


func _update_effects(delta: float) -> void:
	# Boost flames while on a typing combo.
	if GameState.combo_tier > 0 and vehicle.is_moving() and vehicle.info.id != "dragon" and state == State.ACTIVE:
		_flame_timer -= delta
		if _flame_timer <= 0.0:
			_flame_timer = 0.05
			spawn(vehicle.exhaust, Vector2(randf_range(-40, -25), randf_range(-4, 4)), FLAME.pick_random(), 0.3, 1.5, -2.0,
					0.0, true)

	for p in _particles:
		p.age += delta
		p.vel.y += p.get("gravity", 0.0) * delta
		p.pos += p.vel * delta
	_particles = _particles.filter(func(p): return p.age < p.life)

	_odometer_time = maxf(_odometer_time - delta, 0.0)
	_odometer_bump = maxf(_odometer_bump - delta * 6.0, 0.0)

	_speech_time -= delta
	_update_town_sign(delta)


func _on_town_reached(town: Dictionary) -> void:
	if not GameState.settings.town_signs or _town_sign_since < TOWN_SIGN_GAP or _town_sign_time > 0.0:
		return
	_town_sign = town
	_town_sign_wait = 8.0
	_town_sign_since = 0.0


## A sign waits for any speech bubble to finish, as they'd cover each other.
func _update_town_sign(delta: float) -> void:
	_town_sign_since += delta
	if _town_sign_time > 0.0:
		_town_sign_time = maxf(_town_sign_time - delta, 0.0)
	elif _town_sign_wait > 0.0:
		_town_sign_wait -= delta
		if _speech_time <= 0.0 and state != State.ASLEEP:
			_town_sign_wait = 0.0
			_town_sign_time = TOWN_SIGN_SHOW


## The town's name and population on a green sign, like the ones at the
## edge of every town.
func _draw_town_sign() -> void:
	if _town_sign_time <= 0.0 or _town_sign.is_empty():
		return
	# Slides down into place, and fades at the end.
	var shown := TOWN_SIGN_SHOW - _town_sign_time
	var alpha := clampf(_town_sign_time * 2.0, 0.0, 1.0) * clampf(shown * 4.0, 0.0, 1.0)
	var font: Font = FONT
	var name := town_sign_text(_town_sign)
	var population := "POP. %s" % Fmt.with_commas(_town_sign.population) if _town_sign.population > 0 else ""
	var name_width := font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	var pop_width := font.get_string_size(population, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	var size := Vector2(maxf(name_width, pop_width) + 16.0, 34.0 if population != "" else 22.0)
	var window_width := view_size().x
	size.x = minf(size.x, window_width - 4.0)
	var head := _head_in_view()
	var box := Rect2(Vector2(clampf(head.x - size.x / 2.0, 2.0, window_width - size.x - 2.0),
			maxf(head.y - size.y - 30.0 - (1.0 - clampf(shown * 4.0, 0.0, 1.0)) * 8.0, 2.0)), size)
	_town_style.bg_color = Color(TOWN_SIGN_GREEN, 0.95 * alpha)
	_town_style.border_color = Color(1, 1, 1, alpha)
	draw_style_box(_town_style, box)
	draw_string(font, box.position + Vector2(0, 16.0), name, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 13,
			Color(1, 1, 1, alpha))
	if population != "":
		draw_string(font, box.position + Vector2(0, 29.0), population, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 10,
				Color(1, 1, 1, 0.85 * alpha))


## What a town's sign says: its name, and its state if known.
static func town_sign_text(town: Dictionary) -> String:
	var text: String = town.name.to_upper()
	if town.state != "":
		text += ", " + town.state
	return text


func _update_blink(delta: float) -> void:
	_blink = maxf(_blink - delta, 0.0)
	_next_blink -= delta
	if _next_blink <= 0.0:
		_blink = 0.12
		_next_blink = randf_range(2.0, 5.0)


## Whether the mouse is over another of the game's windows (the Garage, the
## big map...) where it overlaps the buddy's. The list of windows is looked
## up now and then, not every frame.
func _mouse_over_other_window() -> bool:
	var now := Time.get_ticks_msec()
	if now - _windows_checked_ms > 1000:
		_windows_checked_ms = now
		_other_windows = get_tree().root.find_children("*", "Window", true, false)
	var mouse := Vector2(DisplayServer.mouse_get_position())
	var mine := Rect2(Vector2(_window.position), Vector2(_window.size))
	if not mine.has_point(mouse):
		return false
	for window in _other_windows:
		if is_instance_valid(window) and window.visible and window != _window \
				and Rect2(Vector2(window.position), Vector2(window.size)).has_point(mouse):
			return true
	return false


var _other_windows: Array = []
var _windows_checked_ms := -100000


## The vehicle's body, as a shape in the window (screen pixels).
func _body_shape() -> PackedVector2Array:
	var t := art_transform(snappedf(vehicle.rotation, PI / 12.0), Vector2.ZERO)
	var b := vehicle.body
	var polygon := PackedVector2Array()
	for corner in [b.position, Vector2(b.end.x, b.position.y), b.end, Vector2(b.position.x, b.end.y)]:
		polygon.append((t * corner).round())
	return polygon


## Whether the mouse is on the buddy (its vehicle's body, and a little round
## it) or on your companion.
func _mouse_on_body() -> bool:
	return _mouse_on_vehicle() or _mouse_on_companion()


## Whether the mouse is on the vehicle's body, or a little round it.
func _mouse_on_vehicle() -> bool:
	var mouse := Vector2(DisplayServer.mouse_get_position() - _window.position)
	var shape := _body_shape()
	if Geometry2D.is_point_in_polygon(mouse, shape):
		return true
	for i in shape.size():
		var a := shape[i]
		var b := shape[(i + 1) % shape.size()]
		if mouse.distance_to(Geometry2D.get_closest_point_to_segment(mouse, a, b)) < 6.0:
			return true
	return false


## Whether the mouse is on your companion (a little round it, too).
func _mouse_on_companion() -> bool:
	if _companion_box.size == Vector2.ZERO:
		return false
	var mouse := Vector2(DisplayServer.mouse_get_position() - _window.position)
	return Rect2(_companion_box.position * SCALE, _companion_box.size * SCALE).grow(4.0).has_point(mouse)


## Your companion says hello when clicked: a hop, its own sound, and a word
## over its head.
## Clicked a few times quickly, it does its trick (Companion.TRICKS).
func _on_companion_clicked() -> void:
	var kind: String = GameState.equipped("pet").get("kind", "")
	var voice: Array = Companion.VOICES.get(kind, ["!", "pick"])
	if not _trick.is_empty():
		return  # busy
	var now := Time.get_ticks_msec() / 1000.0
	_companion_clicks = _companion_clicks.filter(func(t): return now - t < Companion.TRICK_WINDOW)
	_companion_clicks.append(now)
	Sfx.play(voice[1])
	if _companion_clicks.size() >= Companion.TRICK_CLICKS:
		_companion_clicks.clear()
		var it := Companion.trick(kind)
		companion_does(it.move, it.text)
		return
	_companion_hop = 1.0
	spawn_text(voice[0], _companion_box.position + Vector2(_companion_box.size.x / 2.0, -1.0), Vector2(0, -10), 1.2)


## Your companion does `move` (see Companion.shape), saying `text` over it.
func companion_does(move: String, text := "") -> void:
	if _companion_box.size == Vector2.ZERO:
		return
	_trick = {move = move, time = 0.0, length = Companion.MOVE_TIME.get(move, 1.0)}
	if text:
		spawn_text(text, _companion_box.position + Vector2(_companion_box.size.x / 2.0, -2.0), Vector2(0, -6), 2.0)


func _update_trick(delta: float) -> void:
	if _trick.is_empty():
		return
	var before: float = _trick.time / _trick.length
	_trick.time += delta
	var p: float = _trick.time / _trick.length
	var box := _companion_box
	var ground := box.end.y
	var crossed := func(at: float) -> bool: return before < at and p >= at
	match _trick.move:
		"wiggle":
			if crossed.call(0.05) or crossed.call(0.4):
				for i in 6:
					_spawn_here(Vector2(box.get_center().x + randf_range(-4, 4), ground - 1),
							Vector2(randf_range(-10, 10), randf_range(-8, -3)), Color("cdb680"), 0.6, 1.0, 1.5)
		"flap":
			if crossed.call(0.1) or crossed.call(0.5):
				for i in 3:
					_spawn_here(box.get_center() + Vector2(randf_range(-3, 3), -2),
							Vector2(randf_range(-8, 8), randf_range(-6, 2)), Color.WHITE, 1.0, 0.8, 0.0, 6.0)
		"hole":
			if crossed.call(0.1) or crossed.call(0.75):
				for i in 6:
					_spawn_here(Vector2(box.get_center().x + randf_range(-3, 3), ground - 0.5),
							Vector2(randf_range(-12, 12), randf_range(-14, -6)), Color("8a5a2c"), 0.6, 0.8, 0.0, 40.0)
		"dive", "float":
			if crossed.call(0.3 if _trick.move == "dive" else 0.12) or crossed.call(0.75):
				Sfx.play("splash")
				for i in 8:
					_spawn_here(Vector2(box.get_center().x + randf_range(-4, 4), ground - 0.5),
							Vector2(randf_range(-12, 12), randf_range(-18, -8)), Scenery.SEA_LIGHT, 0.7, 0.8, 0.0, 40.0)
		"bask":
			if int(before * 8.0) != int(p * 8.0):
				_spawn_here(box.position + Vector2(randf() * box.size.x, randf() * 3.0), Vector2(0, -4),
						Color("ffe680"), 0.7, 0.8, -0.5, 0.0, true)
		"graze":
			if int(before * 8.0) != int(p * 8.0):
				var mouth := Vector2(box.end.x - 2.0 if facing >= 0.0 else box.position.x + 2.0, ground - 1.0)
				_spawn_here(mouth, Vector2(randf_range(-6, 6), randf_range(-8, -4)), Color("6fae4a"), 0.5, 0.8, 0.0, 30.0)
		"scoop":
			if crossed.call(0.5):
				Sfx.play("clack")
				spawn_text("Gulp!", box.position + Vector2(box.size.x / 2.0, -2.0), Vector2(0, -8), 1.0)
	if p >= 1.0:
		_trick = {}


## A particle at a point in the window (art px), not on the ride.
func _spawn_here(at: Vector2, vel: Vector2, color: Color, life: float, size: float, grow: float,
		gravity := 0.0, glow := false) -> void:
	_particles.append({pos = at, vel = vel, age = 0.0, life = life, color = color, size = size, grow = grow,
			gravity = gravity, front = true, glow = glow})


func _on_challenge_ended(id: String, won: bool) -> void:
	var it: Dictionary = Challenges.ALL[id]
	if GameState.last_practice:
		if won:
			_celebrate("%s Good practice!" % it.won, "coin")
		else:
			say("%s Have another go any time." % it.lost.trim_suffix(" Next time!").trim_suffix(" Next time.").trim_suffix(" Next one!"))
			Sfx.play("nope")
		return
	if won:
		_celebrate("%s Your next %d keys count double!" % [it.won, Challenges.REWARD_KEYS], "achievement")
	else:
		say(it.lost)
		Sfx.play("nope")


## The typing challenge on now: what it is, a bar for how far along you
## are, and the keys and seconds left.
func _draw_challenge() -> void:
	var it: Dictionary = Challenges.ALL[GameState.challenge.id]
	var font: Font = FONT
	var now := Time.get_ticks_msec() / 1000.0
	var left := maxi(0, ceili(GameState.challenge.ends - now))
	var title: String = ((tr("Practice: ") if GameState.challenge.get("practice", false) else "") + tr(it.title)).to_upper()
	var keys: int = GameState.challenge.get("keys", it.keys)
	var detail := tr("%d of %d keys · %ds") % [GameState.challenge.done, keys, left] if keys > 0 \
			else tr("keep going! %ds · no stopping") % left
	var width := maxf(font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x,
			font.get_string_size(detail, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x) + 20.0
	var window_width := view_size().x
	var size := Vector2(minf(maxf(width, 150.0), window_width - 4.0), 40.0)
	var head := _head_in_view()
	# Up at the top of the window, clear of anything your buddy says.
	var box := Rect2(Vector2(clampf(head.x - size.x / 2.0, 2.0, window_width - size.x - 2.0), 4.0), size)
	# Hurry: it flashes in its last five seconds.
	var hurry := left <= 5 and int(now * 4.0) % 2 == 0
	_odometer_style.bg_color = Color(OUTLINE, 0.92)
	_odometer_style.border_color = Color("ff6a3a") if hurry else UiTheme.GOLD
	draw_style_box(_odometer_style, box)
	draw_string(font, box.position + Vector2(0, 14), title, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 12, UiTheme.GOLD)
	var bar := Rect2(box.position + Vector2(8, 19), Vector2(box.size.x - 16, 6))
	draw_rect(bar, Color(1, 1, 1, 0.15))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * GameState.challenge_progress(now), bar.size.y)), UiTheme.GREEN)
	draw_string(font, box.position + Vector2(0, 36), detail, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 11,
			Color(1, 1, 1, 0.85))


## How long after reaching a stop your buddy tells of its diner, and how
## long the dish shows by their head.
const DINER_AFTER := 7.0
const DISH_SHOWN := 6.0
var _dish: Texture2D
var _dish_time := 0.0


func _on_dish_eaten(dish: Dictionary, first: bool) -> void:
	var stop := Route.find(dish.stop)
	_dish = load("res://art/food/%s.png" % dish.id) if ResourceLoader.exists("res://art/food/%s.png" % dish.id) else null
	_dish_time = DISH_SHOWN
	if first:
		say("Diner stop in %s: %s! Yum. It's on the menu board in the garage now." % [stop.get("name", ""), dish.name],
				DISH_SHOWN)
		Sfx.play("coin")
	else:
		say("Back at the diner in %s: %s again!" % [stop.get("name", ""), dish.name], DISH_SHOWN)
	Sfx.play("munch")


## The dish your buddy's tucking into, by their head, after a diner stop.
func _draw_dish() -> void:
	if _dish == null or _dish_time <= 0.0:
		return
	var head := _head_position()
	var bob := sin(anim_time * 5.0) * 0.5
	var size := _dish.get_size() / ART_RES
	var at := Vector2(head.x + (6.0 if facing >= 0.0 else -6.0 - size.x), head.y - size.y - 2.0 + bob)
	at.x = clampf(at.x, 0.0, ART_SIZE.x - size.x)
	at.y = maxf(at.y, 0.0)
	var fade := clampf(_dish_time / 0.5, 0.0, 1.0)
	draw_texture_rect(_dish, Rect2(at * SCALE, size * SCALE), false, Color(1, 1, 1, fade))


## The minutes to the New Year your buddy last counted down (so each is
## said once), and the seconds they count out loud at the end.
var _countdown_said := -1
const COUNT_OUT_LOUD := 10


## On New Year's Eve, says how long's left to midnight now and then (see
## Scenery.COUNTDOWN), and counts the last ten seconds out loud. Checked
## once a second.
func _check_countdown() -> void:
	var date := Scenery.date_now()
	var minutes := Scenery.minutes_to_new_year(date, Scenery.hour())
	if minutes < 0 or state == State.ASLEEP:
		return
	if minutes == 1 and OS.get_environment("DESKTOP_BUDDY_HOUR") == "":
		var left := 60 - int(Time.get_time_dict_from_system().second)
		if left <= COUNT_OUT_LOUD:
			say("%d..." % left, 1.2)
			return
	if minutes != _countdown_said and Scenery.countdown_line(minutes) != "":
		_countdown_said = minutes
		say(Scenery.countdown_line(minutes), 5.0)
		Sfx.play("coin")


## In the first hour of New Year's Day, the first keys you type get a cheer
## and fireworks, once a year.
func _cheer_new_year() -> void:
	var date := Scenery.date_now()
	if not Scenery.new_year_hour(date, Scenery.hour()) or GameState.new_year_cheered >= date.year:
		return
	GameState.new_year_cheered = date.year
	GameState.save_game()
	_celebrate("Happy New Year! You typed your way into %d!" % date.year, "achievement")
	for i in FIREWORKS:
		get_tree().create_timer(0.4 + i * 0.45 + randf() * 0.2).timeout.connect(_firework)


## How long after starting your buddy tells you your year in review is ready.
const REVIEW_TOLD_AFTER := 30.0


func _tell_review() -> void:
	var year := GameState.review_due()
	if year == 0 or GameState.review_told >= year:
		return
	GameState.review_told = year
	GameState.save_game()
	_celebrate("Your %d in review is ready! It's pinned to the calendar in the garage." % year, "achievement")


## You and your companion are better friends: it says so, and wears what it's earned.
func _on_companion_befriended(pet: Dictionary, level: int) -> void:
	var it: Dictionary = Companion.LEVELS[level]
	var who := GameState.pet_called(pet)
	_celebrate("%s is now your %s! It earned %s." % [who if GameState.pet_names.has(pet.id) else "Your " + who,
			it.name.to_lower(), it.earned], "achievement")
	if GameState.loadout.pet == pet.id:
		companion_does(Companion.trick(pet.kind).move)


## A moment after you reach a big stop, your companion takes to the place.
func _companion_reacts(stop: Dictionary) -> void:
	var kind: String = GameState.equipped("pet").get("kind", "")
	if kind == "" or state != State.ACTIVE or not _trick.is_empty():
		return
	var it := Companion.reaction(kind, stop.get("region", ""))
	companion_does(it.move, it.text)
	if it.loves:
		Sfx.play(Companion.VOICES[kind][1])


## Only the vehicle's body (and your companion) catch the mouse; the rest of
## the window is click-through.
## Rotation is rounded so we don't reshape the window on every frame.
func _update_passthrough() -> void:
	var polygon := _body_shape()
	if _companion_box.size != Vector2.ZERO:
		var points := PackedVector2Array(polygon)
		var box := Rect2(_companion_box.position * SCALE, _companion_box.size * SCALE)
		for corner in [box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]:
			points.append(corner.round())
		polygon = Geometry2D.convex_hull(points)
	var boxes := _sky_boxes()
	if not boxes.is_empty():
		var points := PackedVector2Array(polygon)
		for each in boxes:
			var box := Rect2(each.position * SCALE, each.size * SCALE)
			for corner in [box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]:
				points.append(corner.round())
		polygon = Geometry2D.convex_hull(points)
	# On Windows the click-through shape also clips what's drawn: only the
	# body would show, without the road, the scenery or the speech bubbles.
	# So there the whole window shows and takes the clicks (those off the
	# buddy are ignored), except while the mouse is over the Garage or
	# another of the game's windows where it overlaps: then only the body
	# does, so the clicks get through to that window.
	if _clips_to_hitbox and (state == State.DRAG or not _mouse_over_other_window()):
		polygon = PackedVector2Array()
	if _faded_out:  # a speck in the corner: an empty shape would take every click
		polygon = PackedVector2Array([Vector2.ZERO, Vector2(1, 0), Vector2(0, 1)])
	if polygon != _last_hitbox:
		_last_hitbox = polygon
		_window.mouse_passthrough_polygon = polygon


# --- Menu & tray ----------------------------------------------------------------

func _build_menu() -> void:
	_hide_menu.id_pressed.connect(_on_hide_menu_item)
	_menu.add_child(_hide_menu)
	_fill_menu()
	_menu.id_pressed.connect(_on_menu_item)
	_menu.about_to_popup.connect(_refresh_menu)
	add_child(_menu)
	_refresh_menu()


## The menu's items ("Drive to the next screen" only with more than one).
func _fill_menu() -> void:
	_menu.clear()
	_menu.add_item("Garage…", MenuItem.GARAGE)
	_menu.add_item("Take a photo", MenuItem.PHOTO)
	_menu.add_item("Practice a typing challenge", MenuItem.PRACTICE)
	_menu.add_item("Go fishing", MenuItem.FISH)
	_menu.add_item("Road bingo…", MenuItem.BINGO)
	_menu.add_item(_breaks.menu_text(GameState.settings.focus_minutes), MenuItem.FOCUS)
	if screens().size() > 1:
		_menu.add_item("Drive to the next screen", MenuItem.NEXT_SCREEN)
	_menu.add_submenu_node_item("Hide for a while", _hide_menu, MenuItem.HIDE)
	_menu.add_separator()
	_menu.add_check_item("Pause the trip", MenuItem.PAUSE)
	_menu.add_check_item("Mute sounds", MenuItem.MUTE)
	_menu.add_check_item("Engine sounds", MenuItem.ENGINE)
	_menu.add_check_item("Stream mode", MenuItem.STREAM)
	if Autostart.is_supported():
		_menu.add_check_item(Autostart.label(), MenuItem.AUTOSTART)
	_menu.add_separator()
	_menu.add_item("Quit", MenuItem.QUIT)


func _refresh_menu() -> void:
	if (_menu.get_item_index(MenuItem.NEXT_SCREEN) >= 0) != (screens().size() > 1):
		_fill_menu()  # a screen's been plugged in or taken away
	_menu.set_item_disabled(_menu.get_item_index(MenuItem.PRACTICE), not GameState.challenge.is_empty())
	var water := Fishing.water(GameState.current_stop().region)
	var fish_item := _menu.get_item_index(MenuItem.FISH)
	_menu.set_item_text(fish_item, "Reel in" if _line else ("Go fishing" if water else "Go fishing (no water here)"))
	_menu.set_item_disabled(fish_item, water == "" and _line == null)
	_menu.set_item_text(_menu.get_item_index(MenuItem.FOCUS), _breaks.menu_text(GameState.settings.focus_minutes))
	_menu.set_item_checked(_menu.get_item_index(MenuItem.PAUSE), GameState.settings.paused)
	_menu.set_item_checked(_menu.get_item_index(MenuItem.MUTE), GameState.settings.muted)
	_menu.set_item_checked(_menu.get_item_index(MenuItem.ENGINE), GameState.settings.engine_sounds)
	_menu.set_item_checked(_menu.get_item_index(MenuItem.STREAM), GameState.settings.stream_mode)
	if Autostart.is_supported():
		_menu.set_item_checked(_menu.get_item_index(MenuItem.AUTOSTART), GameState.settings.autostart)
	_refresh_hide_menu()


## The "Hide for a while" menu: how long, or (while hidden) come back.
var _hide_menu := PopupMenu.new()
## _hide_menu's id for "Come back now" (the others are minutes).
const COME_BACK_ITEM := -1


func _refresh_hide_menu() -> void:
	_hide_menu.clear()
	var hide_item := _menu.get_item_index(MenuItem.HIDE)
	if _hiding.hidden():
		var left := _hiding.minutes_left(_seconds())
		_menu.set_item_text(hide_item, "Hidden till you bring me back" if left < 0
				else "Hidden: back in %s" % Fmt.count(left, "minute"))
		_hide_menu.add_item("Come back now", COME_BACK_ITEM)
	else:
		_menu.set_item_text(hide_item, "Hide for a while")
		for minutes in Hiding.CHOICES:
			_hide_menu.add_item(Hiding.choice_text(minutes), minutes)
	if GameState.settings.hide_shortcut:
		_hide_menu.add_separator()
		_hide_menu.add_item("Shortcut: %s" % Hiding.shortcut_text(), -2)
		_hide_menu.set_item_disabled(_hide_menu.item_count - 1, true)
		if KeyCounter.shortcut_taken:
			_hide_menu.add_item("(Another program has that shortcut)", -3)
			_hide_menu.set_item_disabled(_hide_menu.item_count - 1, true)


func _on_hide_menu_item(id: int) -> void:
	if id == COME_BACK_ITEM:
		come_back()
	elif id >= 0:
		hide_for_a_while(id)


## Takes a photo of the buddy on the road (without its speech bubble or
## odometer), frames it with where and when, and saves it in
## Pictures/Desktop Buddy/Photos. Returns the photo ({} if it couldn't).
func take_photo() -> Dictionary:
	if _taking_photo:
		return {}
	var pet := GameState.equipped("pet")
	_photo_cameo = pet.get("kind", "") != "" and randi() % PHOTO_CAMEO_CHANCE == 0
	_taking_photo = true
	_apply_stream_mode()
	queue_redraw()
	_scenery_layer.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var shot := get_viewport().get_texture().get_image()
	_taking_photo = false
	_apply_stream_mode()
	queue_redraw()
	shot.convert(Image.FORMAT_RGBA8)
	# Every size is drawn on a grid of half art pixels, so this keeps them
	# crisp: at 6, each 3 screen pixels become 2.
	if shot.get_size() != PHOTO_SIZE:
		shot.resize(PHOTO_SIZE.x, PHOTO_SIZE.y, Image.INTERPOLATE_NEAREST)
	var now := Time.get_datetime_dict_from_system()
	var photo := {file = "", day = GameState.today(), time = "%02d:%02d" % [now.hour, now.minute],
			trip = GameState.trip().name, place = GameState.place_now()}
	var frame := Photo.new()
	frame.shot = shot
	frame.place = photo.place
	frame.trip_name = photo.trip
	frame.day = photo.day
	frame.at_hour = Scenery.hour()
	if _photo_cameo:
		frame.cameo_kind = pet.kind
		frame.cameo_name = GameState.pet_called(pet)
		frame.cameo_level = Companion.level_for(GameState.feet_with(pet.id))
	_photo_cameo = false
	var viewport := SubViewport.new()
	viewport.size = Photo.size_for(shot.get_size())
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	viewport.add_child(frame)
	add_child(viewport)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	viewport.queue_free()
	var folder := Photo.folder()
	DirAccess.make_dir_recursive_absolute(folder)
	var path := folder.path_join(Photo.file_name(photo.place, photo.day, photo.time.replace(":", "-")))
	# Don't overwrite a photo taken at the same place in the same minute.
	var copy := 2
	while FileAccess.file_exists(path):
		path = folder.path_join(Photo.file_name(photo.place, photo.day,
				"%s (%d)" % [photo.time.replace(":", "-"), copy]))
		copy += 1
	if image == null or image.save_png(path) != OK:
		say("Couldn't save the photo, sorry.")
		return {}
	photo.file = path
	GameState.add_photo(photo)
	Sfx.play("postcard")
	_flash = 1.0
	say("Say cheese! Saved in your Pictures folder.")
	return photo


func open_garage() -> void:
	_garage_idle = 0
	if _garage == null:
		_garage = _garage_script().new()
		add_child(_garage)
		if OS.is_debug_build():
			_garage.window_input.connect(_log_click.bind(_garage))
			_log_setup.call_deferred()
	# The stop card stays on top of other windows, so it would cover the
	# Garage's buttons.
	if _stop_card and _stop_card.visible:
		_stop_card.hide()
	_garage.open()


## Whether the Garage is open on screen. The stop card isn't shown then: it
## stays on top, beside the buddy, which is where the Garage's bottom is.
func _garage_is_open() -> bool:
	return _garage != null and _garage.visible and _garage.mode != Window.MODE_MINIMIZED


## In a debug run (from the Godot editor) every click is noted in the
## Output panel: which window got it and what was under the pointer. It
## shows at once whether clicks reach the Garage, land on the buddy's
## window, or hit something unseen. Nothing is logged in exported games.
func _log_click(event: InputEvent, window: Window) -> void:
	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed:
		return
	var hovered := window.gui_get_hovered_control()
	print("[click] %s at %s (screen %s) -> %s" % [window.title if window.title != "" else str(window.name),
			mb.position, DisplayServer.mouse_get_position(),
			_describe_control(hovered)])


static func _describe_control(control: Control) -> String:
	if control == null:
		return "nothing"
	var text := str(control.get("text")) if control.get("text") else ""
	return "%s%s (%s)" % [control.get_class(), " \"%s\"" % text.left(30) if text != "" else "",
			str(control.get_path()).get_slice("/", 3) + "/.../" + control.name]


func _log_setup() -> void:
	await get_tree().create_timer(1.0).timeout
	if _garage == null:
		return
	print("[setup] Godot %s, %s on %s; embedded in editor: %s" % [Engine.get_version_info().string,
			RenderingServer.get_current_rendering_driver_name(), RenderingServer.get_video_adapter_name(),
			running_in_editor_tab()])
	print("[setup] screen %s usable %s scale %s dpi %s; text size %s" % [DisplayServer.screen_get_size(),
			DisplayServer.screen_get_usable_rect(), DisplayServer.screen_get_scale(), DisplayServer.screen_get_dpi(),
			_garage.content_scale_factor])
	print("[setup] Garage window %s, buddy window %s" % [Rect2i(_garage.position, _garage.size),
			Rect2i(_window.position, _window.size)])


## The Garage's script: the one read ahead on another thread if it was.
## Opens the Garage (saying where your buddy is) as soon as its code has
## been read on its thread, checking every few frames until then.
func _open_garage_when_loaded() -> void:
	if ResourceLoader.load_threaded_get_status(GARAGE_PATH) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		get_tree().create_timer(0.05).timeout.connect(_open_garage_when_loaded)
		return
	if _garage == null:
		open_garage()
		_garage.say_where_buddy_is()


func _garage_script() -> GDScript:
	if ResourceLoader.load_threaded_get_status(GARAGE_PATH) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		var script := ResourceLoader.load_threaded_get(GARAGE_PATH) as GDScript
		if script:
			return script
	return load(GARAGE_PATH)


## Builds the Garage again (in new colours), in the same place, on the same
## tab and page.
func rebuild_garage() -> void:
	if _garage == null:
		return
	var old := _garage
	var place: Array = old.where()
	var rect := Rect2i(old.position, old.size)
	var was_open := old.visible
	_garage = _garage_script().new()
	add_child(_garage)
	old.queue_free()
	if was_open:
		_garage.open()
		_garage.size = rect.size
		_garage.position = rect.position
	_garage.go_to(place)


## Called every minute: once the Garage and its windows (big map, postcards)
## have been closed for a few minutes, free it, so the buddy goes back to its
## small idle footprint. It's built again the next time it opens.
func _check_garage_idle() -> void:
	if _garage == null:
		return
	var in_use := _garage.visible
	for window in _garage.find_children("*", "Window", true, false):
		in_use = in_use or window.visible
	_garage_idle = 0 if in_use else _garage_idle + 1
	if _garage_idle >= GARAGE_FREE_AFTER_MINUTES:
		_garage.queue_free()
		_garage = null


func _on_menu_item(id: int) -> void:
	match id:
		MenuItem.GARAGE:
			open_garage()
		MenuItem.PAUSE:
			GameState.set_setting("paused", not GameState.settings.paused)
			say("Taking a break." if GameState.settings.paused else "Back on the road!")
		MenuItem.MUTE:
			GameState.set_setting("muted", not GameState.settings.muted)
		MenuItem.ENGINE:
			GameState.set_setting("engine_sounds", not GameState.settings.engine_sounds)
		MenuItem.STREAM:
			GameState.set_setting("stream_mode", not GameState.settings.stream_mode)
			if GameState.settings.stream_mode:
				say("Ready for my close-up! Capture my window in OBS and key out the background.", 5.0)
		MenuItem.AUTOSTART:
			var enable: bool = not GameState.settings.autostart
			if Autostart.set_enabled(enable):
				GameState.set_setting("autostart", enable)
			else:
				say("Couldn't change that, sorry.")
		MenuItem.PHOTO:
			take_photo()
		MenuItem.BINGO:
			open_garage()
			_garage.go_to_place("bingo")
		MenuItem.PRACTICE:
			if GameState.start_practice():
				say("Practice run! Just for fun.", 2.5)
		MenuItem.FOCUS:
			_toggle_focus()
		MenuItem.NEXT_SCREEN:
			if not _monitor_part.travelling() and not _monitor_part.go(true):
				say("Not just now. I'll go once I'm settled on the road.", 3.0)
		MenuItem.FISH:
			if _line:
				_stop_fishing("Reeling in. Maybe next time!")
			else:
				go_fishing()
		MenuItem.QUIT:
			GameState.save_game()
			get_tree().quit()


func _on_tray_pressed(button: int, at: Vector2i) -> void:
	if button == MOUSE_BUTTON_LEFT and _hiding.hidden():
		come_back()
	elif button == MOUSE_BUTTON_LEFT:
		open_garage()
	else:
		_popup_menu(at)


func _update_tray(delta: float) -> void:
	_tray_timer -= delta
	if _tray and _tray_timer <= 0.0:
		_tray_timer = 2.0
		var next := GameState.next_stop()
		_tray.tooltip = tr("%s: %s ft travelled on %s. Next stop: %s" % [GameState.buddy_called("Desktop Buddy"),
				Fmt.with_commas(GameState.feet),
				GameState.trip().name, Route.label(next)])


# --- Drawing ----------------------------------------------------------------

func _draw() -> void:
	var to_window := Transform2D(0.0, SCALE, 0.0, Vector2.ZERO)
	draw_set_transform_matrix(to_window)
	_draw_movie_screen()
	_draw_shadow()
	_draw_particles(false)
	for part in _parts:
		part.draw_back(self)
	draw_set_transform_matrix(to_window)

	_draw_companion()
	if is_camping():
		draw_set_transform_matrix(to_window)
		_draw_camp()

	draw_set_transform_matrix(art_transform() * _squash_transform())
	vehicle.draw()
	var dark := Scenery.darkness(Scenery.hour())
	if dark > 0.25 and not is_camping():  # parked for the night, the lights go off
		vehicle.draw_lights((dark - 0.25) / 0.75)

	draw_set_transform_matrix(to_window)
	for part in _parts:
		part.draw_ride(self)
	if not is_camping():
		_draw_rider()  # on the back of the ride, in front of it
	if not _taking_photo:
		_draw_fishing()
		_draw_mishap()
	_draw_particles(true)
	for part in _parts:
		part.draw_front(self)
	_scenery.draw_front(self, self)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if _taking_photo:
		return  # just the buddy and the road in a photo
	if _flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, ART_SIZE * SCALE), Color(1, 1, 1, 0.55 * _flash))
	_draw_dish()
	_draw_caught()
	# Text from here on is drawn in text units (see text_scale), so it's as
	# big as the Garage's on a high-DPI screen.
	var text_size := text_scale()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(text_size, text_size))
	_draw_text_particles()
	if not GameState.challenge.is_empty():
		_draw_challenge()  # in the odometer's place
	elif _town_sign_time > 0.0:
		_draw_town_sign()  # in the odometer's place
	else:
		_draw_odometer()
	_draw_ispy_tag()
	_draw_focus_tag()
	_draw_speech()
	_draw_quiz()
	# The film's titles are on the drive-in's screen, so they grow with the buddy.
	draw_set_transform(Vector2.ZERO, 0.0, size_ratio())
	_draw_movie_words()
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_scenery() -> void:
	_scenery.set_region(GameState.current_stop().region)
	_scenery_layer.draw_set_transform_matrix(Transform2D(0.0, SCALE, 0.0, Vector2.ZERO))
	for part in _parts:
		part.draw_sky(_scenery_layer)
	_scenery.draw(_scenery_layer, self, GameState.current_stop().region, road_y(), GameState.trip().sign,
			vehicle.afloat, vehicle.on_rails)
	if not _taking_photo:
		for star in _stars:
			NightSky.draw_star(_scenery_layer, star, 1.0 / ART_RES)
		_draw_plane()
	_draw_fishing_hole()
	_draw_headlight()


## After dark, a vehicle with a headlight lights up the road ahead: a beam
## and a glow, behind the vehicle so its lamp sits at the beam's point.
func _draw_headlight() -> void:
	var dark := Scenery.darkness(Scenery.hour())
	if vehicle.headlight == Vector2.ZERO or dark < 0.25 or vehicle.motion == Vehicle.Motion.FALL or is_camping():
		return
	var strength := (dark - 0.25) / 0.75
	var lamp := vehicle.headlight
	_scenery_layer.draw_set_transform_matrix(art_transform())
	_scenery_layer.draw_colored_polygon(PackedVector2Array([lamp + Vector2(0, -1), lamp + Vector2(36, -6),
			lamp + Vector2(36, 7), lamp + Vector2(0, 1)]), Color(Scenery.LAMP, 0.28 * strength))
	_scenery_layer.draw_colored_polygon(PackedVector2Array([lamp + Vector2(0, -0.5), lamp + Vector2(22, -2.5),
			lamp + Vector2(22, 3.5), lamp + Vector2(0, 0.5)]), Color(Scenery.LAMP, 0.22 * strength))
	_scenery_layer.draw_circle(lamp, 3.0, Color(Scenery.LAMP, 0.35 * strength))


## Draws an image from art/ at `at` (art px), at the art pixel scale.
func draw_art(texture: Texture2D, at: Vector2, color := Color.WHITE) -> void:
	draw_texture_rect(texture, Rect2(at, texture.get_size() / ART_RES), false, color)


## Draws the pilot and outfit with its canvas (16x22 art px) at `at`.
## `body` replaces the standing pose (e.g. a walking frame).
func draw_pilot(at: Vector2, body: Texture2D = null) -> void:
	if not _drawing_camp and is_camping():
		return  # out by the campfire (see _draw_camp)
	# Breathe: the upper body (and everything worn on it) dips by one image pixel.
	var breath_time := BREATH_TIME * (1.6 if state == State.ASLEEP else 1.0)
	var breathe := body == null and state != State.DRAG and fmod(anim_time, breath_time) > breath_time * 0.5
	var worn := at + Vector2(0, 1.0 / ART_RES) if breathe else at
	var frame: Texture2D = body if body else (PILOT_BREATHE if breathe else PILOT_IDLE)
	Look.draw_pilot(draw_art, GameState.look, frame, at, worn, _blink > 0.0 or (state != State.ACTIVE and _roast.is_empty() and _smore_time <= 0.0),
			_outfit, vehicle.hold_up if vehicle and not _drawing_camp else Vector2.ZERO,
			_pointer_part.glance() if body == null and not _drawing_camp else Vector2.ZERO)


## Your companion, on the ground just behind your ride: sitting, trotting
## to keep up while you're moving, or curled up asleep. It waits on the
## ground while you're up in the air, and stays ashore when you're afloat.
func _draw_companion() -> void:
	_companion_box = Rect2()
	var kind: String = GameState.equipped("pet").get("kind", "")
	if kind == "" or vehicle.afloat or state == State.DRAG or (_taking_photo and _photo_cameo):
		_trick = {}
		return
	var ground := floor_y()
	if ground > ART_SIZE.y + 0.5 or ground < 12.0:
		_trick = {}
		return
	var pose := "sit"
	if state == State.ASLEEP:
		pose = "sleep"
	elif vehicle.is_moving() and _trick.is_empty():
		pose = "run%d" % (int(anim_time * PET_RUN_FPS) % PET_RUN_FRAMES)
	var move := Companion.shape(_trick.move, _trick.time / _trick.length) if not _trick.is_empty() \
			else Companion.shape("", 0.0)
	if move.pose != "":
		pose = move.pose
	var texture := companion_texture(kind, pose)
	if texture == null:
		return
	var art_size := texture.get_size() / ART_RES
	# The back of the ride, in window art px (the art faces right; mirrored when facing left).
	var t := art_transform(0.0, Vector2.ZERO, false)
	var back: Vector2 = t * Vector2(vehicle.body.position.x, vehicle.body.end.y)
	var hop := -sin(_companion_hop * PI) * 3.0
	var left := back.x - art_size.x - 1.0 if facing >= 0.0 else back.x + 1.0
	left = clampf(left, 0.0, ART_SIZE.x - art_size.x)
	var at := Vector2(snappedf(left, 0.5), snappedf(ground - art_size.y + hop, 0.5))
	_companion_box = Rect2(at, art_size)
	var side := 1.0 if facing >= 0.0 else -1.0
	# What's on the ground under it: a hole's mound of earth, or a splash of water.
	var feet := Vector2(at.x + art_size.x / 2.0, ground)
	if move.ground == "mound":
		_draw_blob(feet + Vector2(0, -0.5), Vector2(5.5, 1.6), Color("6b4a2c"))
		_draw_blob(feet + Vector2(0, -1.0), Vector2(4.0, 1.0), Color("8a5a2c"))
	elif move.ground == "water":
		_draw_blob(feet + Vector2(0, -0.5), Vector2(7.0, 1.6), Color(Scenery.SEA, 0.85))
		_draw_blob(feet + Vector2(0, -0.8), Vector2(5.0, 0.8), Color(Scenery.SEA_LIGHT, 0.9))
	# Turned, lifted, flipped or squashed round the middle of its feet,
	# and sunk partway into the ground.
	var pivot: Vector2 = Vector2(feet.x + move.nudge * side, ground - art_size.y / 2.0 + hop - move.lift)
	var scale: Vector2 = move.scale * Vector2(side, 1.0) * SCALE
	draw_set_transform_matrix(Transform2D(move.turn * side, scale, 0.0, pivot * SCALE))
	var shown: float = 1.0 - move.sink
	if shown <= 0.02:
		return
	var origin: Vector2 = -art_size / 2.0 + Vector2(0, art_size.y * move.sink)
	draw_texture_rect_region(texture, Rect2(origin, Vector2(art_size.x, art_size.y * shown)),
			Rect2(Vector2.ZERO, Vector2(texture.get_width(), texture.get_height() * shown)))
	if move.sink == 0.0:
		draw_set_transform_matrix(Transform2D(move.turn * side, scale, 0.0, pivot * SCALE) \
				* Transform2D(0.0, -art_size / 2.0))
		Companion.draw_gear(self, kind, pose, Companion.level_for(GameState.feet_with(GameState.loadout.pet)),
				1.0 / ART_RES)
	if not _trick.is_empty() and _trick.move == "scoop":
		_draw_fish(_trick.time / _trick.length, art_size)


## A fish leaping from the ground in front into your companion's bill, for
## its scoop (drawn in the companion's own space, facing right).
func _draw_fish(p: float, art_size: Vector2) -> void:
	if p > 0.5:
		return
	var head: Vector3 = CompanionAnchors.HEADS.get("pelican_sit", Vector3(16, 4, 3)) / ART_RES
	# From the ground behind it, up over its head and down into the bill.
	var from := Vector2(-3.0, art_size.y - 1.0)
	var to := Vector2(head.x + 3.0, head.y + 0.5)
	var k := p / 0.5
	var fish := from.lerp(to, k) + Vector2(0, -sin(k * PI) * 9.0)
	draw_rect(Rect2(fish - Vector2(1.5, 0.5), Vector2(2.5, 1.0)), Color("b8c4d0"))
	draw_rect(Rect2(fish + Vector2(1.0, -0.75), Vector2(1.0, 1.5)), Color("8a96a8"))


## A flat oval on the ground (window art px).
func _draw_blob(centre: Vector2, radii: Vector2, color: Color) -> void:
	draw_set_transform(centre * SCALE, 0.0, radii * SCALE)
	draw_circle(Vector2.ZERO, 1.0, color)
	draw_set_transform(Vector2.ZERO)


## A companion's picture: `kind` ("dog") in `pose` ("sit", "run0" to "run3", "sleep").
func companion_texture(kind: String, pose: String) -> Texture2D:
	var key := kind + "_" + pose
	if not _companion_art.has(key):
		var path := "res://art/pets/%s.png" % key
		_companion_art[key] = load(path) if ResourceLoader.exists(path) else null
	return _companion_art[key]


## Scales the vehicle around the bottom middle of its body.
## The squash springs back in small steps: one big step (a slow frame, like
## the one the Garage opens in) would make the spring fly apart and stretch
## the buddy right out of its window.
func _update_squash(delta: float) -> void:
	var left := minf(delta, 0.25)
	while left > 0.0:
		var step := minf(left, 1.0 / 120.0)
		_squash_velocity += (-_squash * SQUASH_STIFFNESS - _squash_velocity * SQUASH_DAMPING) * step
		_squash = clampf(_squash + _squash_velocity * step, -0.3, 0.3)
		left -= step


func _squash_transform() -> Transform2D:
	if absf(_squash) < 0.01:
		return Transform2D.IDENTITY
	var anchor := Vector2(vehicle.body.get_center().x, vehicle.body.end.y)
	var stretch := Vector2(1.0 + _squash, 1.0 - _squash)
	return Transform2D(0.0, anchor) * Transform2D(0.0, stretch, 0.0, Vector2.ZERO) * Transform2D(0.0, -anchor)


## Where the floor (the top of the taskbar) is, in window art px. It may be
## below the window when the buddy is up in the air.
func floor_y() -> float:
	var height := (bounds().end.y - pos.y) / SCALE.y
	return snappedf(vehicle.body.end.y + DESIGN_OFFSET.y + height, 1.0 / ART_RES)


## Where the road along the taskbar is, in window art px, like floor_y()
## (they're the same unless the buddy's up on another window).
func road_y() -> float:
	var height := (road_bounds().end.y - pos.y) / SCALE.y
	return snappedf(vehicle.body.end.y + DESIGN_OFFSET.y + height, 1.0 / ART_RES)


## A soft shadow on the ground, fading as the buddy gets further above it.
func _draw_shadow() -> void:
	var height := (bounds().end.y - pos.y) / SCALE.y  # art px above the floor
	if height > 40.0 or state == State.DRAG and height > 20.0:
		return
	var fade := 1.0 - clampf(height / 40.0, 0.0, 1.0)
	var t := art_transform(0.0, Vector2.ZERO, false)
	var center := t * Vector2(vehicle.body.get_center().x, vehicle.body.end.y)
	center.y = floor_y() - 1.25
	if center.y > ART_SIZE.y:
		return
	var half_width := snappedf(vehicle.body.size.x * 0.55 * (0.6 + 0.4 * fade), 0.5)
	var color := Color(SHADOW, SHADOW.a * fade)
	for row in 3:  # three rows of half-pixels, widest in the middle
		var w := half_width - (1.0 if row != 1 else 0.0)
		draw_rect(Rect2(Vector2(snappedf(center.x - w, 0.5), center.y - 0.75 + row * 0.5), Vector2(w * 2.0, 0.5)), color)


## Particles are drawn on the same half-art-pixel grid as the art.
func _draw_particles(front: bool) -> void:
	for p in _particles:
		if p.front != front or p.has("text"):
			continue
		var t: float = p.age / p.life
		var color: Color = p.color
		color.a *= 1.0 - t * t
		var at: Vector2 = (p.pos * ART_RES).round() / ART_RES
		if p.has("heart"):
			_draw_heart(at, color)
			continue
		var s: float = maxf(0.5, snappedf((p.size + p.grow * t) * 0.75, 0.5))
		if p.get("glow", false):
			var r := s * 2.5 + 1.0
			draw_texture_rect(_glow, Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(color, color.a * 0.35))
		draw_rect(Rect2(at - Vector2(s, s) / 2.0, Vector2(s, s)), color)


func _draw_heart(at: Vector2, color: Color) -> void:
	var px := 1.0 / ART_RES
	var top_left := at - Vector2(2.5, 2.5) * px
	for y in HEART_SHAPE.size():
		for x in HEART_SHAPE[y].length():
			if HEART_SHAPE[y][x] == "X":
				var c := Color(1, 0.85, 0.9, color.a) if x == 1 and y == 1 else color
				draw_rect(Rect2(top_left + Vector2(x, y) * px, Vector2(px, px)), c)


## Text is drawn at screen resolution so it stays crisp.
func _draw_text_particles() -> void:
	var font: Font = FONT
	for p in _particles:
		if p.has("text"):
			var t: float = p.age / p.life
			var at: Vector2 = p.pos * SCALE / text_scale()
			draw_string_outline(font, at, p.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 3, Color(1, 1, 1, 1.0 - t))
			draw_string(font, at, p.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(OUTLINE, 1.0 - t))


## A little badge above the buddy's head: footprints, the feet travelled so
## far and how far it is to the next stop.
func _draw_odometer() -> void:
	if _odometer_time <= 0.0:
		return
	var alpha := clampf(_odometer_time * 2.0, 0.0, 1.0)
	var font: Font = FONT
	var font_size := 13
	var text := "%s ft" % Fmt.with_commas(GameState.feet)
	var next := GameState.next_stop()
	var to_go := GameState.feet_to(next)
	if to_go > 0:
		var with_next := "%s · %s mi to %s" % [text, Fmt.miles_text(to_go), next.name]
		if font.get_string_size(with_next, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x < view_size().x - 40.0:
			text = with_next
	var text_width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var icon_width := FOOTPRINTS[0].length() * 2.0
	var size := Vector2(icon_width + text_width + 18.0, 20.0)
	var head := _head_in_view()
	var box := Rect2(Vector2(clampf(head.x - size.x / 2.0, 2.0, view_size().x - size.x - 2.0),
			maxf(head.y - 32.0 - _odometer_bump * 2.0, 2.0)), size)
	_odometer_style.bg_color = Color(OUTLINE, 0.9 * alpha)
	_odometer_style.border_color = Color(ODOMETER_ICON, alpha)
	draw_style_box(_odometer_style, box)
	var icon_at := box.position + Vector2(6.0, 4.0)
	for y in FOOTPRINTS.size():
		for x in FOOTPRINTS[y].length():
			if FOOTPRINTS[y][x] == "X":
				draw_rect(Rect2(icon_at + Vector2(x, y) * 2.0, Vector2(2, 2)), Color(ODOMETER_ICON, alpha))
	draw_string(font, box.position + Vector2(icon_width + 12.0, 15.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1,
			font_size, Color(ODOMETER_TEXT, alpha))


func _draw_speech() -> void:
	if _speech_time <= 0.0 or _speech.is_empty() or not _quiz.is_empty() or not _movie.is_empty():
		return
	var font: Font = FONT
	var font_size := 12
	var line_height := 14.0
	var lines := _wrap(_speech, font, font_size, view_size().x - 24.0)
	var text_width := 0.0
	for line in lines:
		text_width = maxf(text_width, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)

	var size := Vector2(text_width + 12.0, lines.size() * line_height + 8.0)
	var head := _head_in_view()
	var window_width := view_size().x
	var box := Rect2(Vector2(clampf(head.x - size.x / 2.0, 2.0, window_width - size.x - 2.0),
			maxf(head.y - size.y - (56.0 if _odometer_time > 0.0 else 30.0), 2.0)), size)
	var tail_x := clampf(head.x, box.position.x + 8.0, box.end.x - 8.0)
	var alpha := clampf(_speech_time * 3.0, 0.0, 1.0)

	draw_colored_polygon(PackedVector2Array([Vector2(tail_x - 5, box.end.y - 2), Vector2(tail_x + 5, box.end.y - 2),
			Vector2(tail_x, box.end.y + 7)]), Color(OUTLINE, alpha))
	_bubble_style.bg_color.a = alpha
	_bubble_style.border_color.a = alpha
	draw_style_box(_bubble_style, box)
	draw_colored_polygon(PackedVector2Array([Vector2(tail_x - 3, box.end.y - 2), Vector2(tail_x + 3, box.end.y - 2),
			Vector2(tail_x, box.end.y + 4)]), Color(1, 1, 1, alpha))
	for i in lines.size():
		draw_string(font, box.position + Vector2(6.0, 4.0 + font_size + i * line_height), lines[i],
				HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(OUTLINE, alpha))


static func _wrap(text: String, font: Font, font_size: int, max_width: float) -> PackedStringArray:
	var lines := PackedStringArray()
	var line := ""
	for word in text.split(" "):
		var candidate := word if line.is_empty() else line + " " + word
		if line.is_empty() or font.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= max_width:
			line = candidate
		else:
			lines.append(line)
			line = word
	lines.append(line)
	return lines
