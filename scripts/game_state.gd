extends Node
## Autoload: the road trip, unlocks, loadout, typing stats and achievements.
## Every key typed moves you along the trip (scripts/route.gd) by your stride:
## the feet per key of the best vehicle you've unlocked.
## Everything is saved to user://save.json. Each save is written to a
## temporary file first and the last good save is kept as save.json.bak, so a
## crash mid-save or a damaged file doesn't lose the trip: loading falls back
## to the backup, and a damaged file is kept aside rather than saved over.

signal feet_changed
signal loadout_changed
## The character's skin, hair or face changed (see scripts/look.gd).
signal look_changed
## The garage was done up differently (see Decor).
signal decor_changed
## New garage looks earned by a trip or a weekly challenge ("kind:id" keys).
signal decor_earned(keys: Array)
signal settings_changed
## After each batch of keystrokes.
signal keys_counted(keys: int)
signal combo_changed(tier: int)
## An item unlocked by an achievement (trip rewards come with stop_reached).
signal item_unlocked(item: Dictionary)
## Arrived at a stop on the trip; `rewards` are the items it just unlocked.
## `drive` counts the times you've driven this trip, 1 the first time.
signal stop_reached(stop: Dictionary, drive: int, rewards: Array)
## Finished one trip and set off on the next (see Route.TRIPS).
signal trip_started(trip: Dictionary)
signal achievement_unlocked(achievement: Dictionary)
signal daily_bonus_awarded(amount: int)
## Typed half of today's goal (settings.daily_goal keys).
signal goal_halfway
## Typed today's goal: `bonus` feet, and `streak` days in a row now.
signal daily_goal_reached(bonus: int, streak: int)
## Did this week's challenge (see Weekly): `bonus` feet, `weeks` done in all.
signal weekly_done(bonus: int, weeks: int)
## Got the postcard of one of the trip's big (major) stops.
signal postcard_collected(stop: Dictionary)
## Something happened by the road (see scripts/roadside.gd); `feet` is its bonus.
signal roadside_event(event: Dictionary, feet: int)
## Something new has come along on the road for the first time (an
## Unfolding.STEPS entry).
signal road_opened(step: Dictionary)
## A town along the road just passed: {name, state, population} (Route.town_info).
signal town_reached(town: Dictionary)
## A souvenir picked up from a place the road went past (Souvenirs.LIST).
signal souvenir_found(souvenir: Dictionary)
## A minute of typing faster than ever before (in the days kept).
signal typing_record(wpm: int)
## A photo was taken and saved: {file, day, time, trip, place}.
signal photo_taken(photo: Dictionary)
## You and your companion reached a new friendship level (Companion.LEVELS).
signal companion_befriended(pet: Dictionary, level: int)
## Your buddy stopped for a bite at a diner (Diners); `first` the first time.
signal dish_eaten(dish: Dictionary, first: bool)
## A fish caught (Fishing): `first` the first of its kind, `record` the
## biggest of its kind yet.
signal fish_landed(fish: Dictionary, inches: int, first: bool, record: bool)
## A name changed: "buddy", "you" or a companion's id.
signal name_changed(who: String)
## A wish on a shooting star (NightSky).
signal wish_made(text: String)
## Something new in the night sky log (NightSky.sky_entries()).
signal sky_seen(entry: String)
## Something was bought from a trip's gift shop (GiftShop.items() entry).
signal gift_bought(item: Dictionary)
## A licence plate was spotted (Plates.find() entry); `first` if it's new to the board.
signal plate_spotted(plate: Dictionary, first: bool)
## An animal by the road logged in the field guide (Wildlife).
signal critter_seen(kind: Dictionary)
## A hitchhiker picked up (Hitchhikers), and dropped off at `stop` with
## thanks of `feet`.
signal rider_picked(person: Dictionary)
## A knick-knack bought at a yard sale (YardSale).
signal trinket_bought(trinket: Dictionary)
## A film watched to the end at a drive-in (DriveIn).
signal film_seen(film: Dictionary)
## A shape spotted in the clouds (Clouds).
signal cloud_spotted(id: String)
## A kite caught blowing loose (Kites), new or not.
signal kite_caught(id: String, new: bool)
## The kite to fly picked (Kites).
## A shell picked up on the beach (Seashells), new or not.
signal shell_found(id: String, new: bool)
signal kite_chosen(id: String)
signal rider_dropped(person: Dictionary, stop: Dictionary, feet: int)
## A square marked on today's road bingo card (Bingo).
signal bingo_marked(id: String)
## New lines on the bingo card (`lines` of them, or the whole card: `blackout`),
## worth `feet`.
signal bingo_won(lines: int, feet: int, blackout: bool)
## Something went wrong on the road (Mishaps.KINDS entry), or got fixed
## (`feet` given back with the bonus).
signal mishap_started(kind: Dictionary)
## A letter from your buddy came (see Letters): {day, place, text, read}.
signal letter_arrived(letter: Dictionary)
## Letters were read (the mailbox flag goes down).
signal letters_read
signal mishap_fixed(kind: Dictionary, feet: int)
## A typing challenge (Challenges) started, and how it ended (see
## last_practice for whether it was a practice run).
signal challenge_started(id: String)
signal challenge_ended(id: String, won: bool)
## Road works began (true) or the road's clear again (false).
signal road_works_changed(on: bool)
## Your friends list changed (Friends): one added, updated or taken off.
signal friends_changed
## A friend's buddy is coming to see you (one of `friends`).
signal friend_visiting(friend: Dictionary)

const SAVE_PATH := "user://save.json"
## Where things go in an exported .zip.
const SAVE_IN_ZIP := "save.json"
const PHOTOS_IN_ZIP := "photos/"
const AUTOSAVE_INTERVAL := 10.0
const HISTORY_DAYS := 60
const MONTHS_KEPT := 24

const DAILY_BONUS_KEYS := 1000
const DAILY_BONUS_FEET := 1000
const STREAK_MIN_KEYS := 500
## The daily goals you can pick in the Stats tab, in keys.
## Typing speed: a word is 5 keys; a pause longer than this many seconds
## doesn't count as time spent typing.
const KEYS_PER_WORD := 5.0
const TYPING_PAUSE := 2.0
## A day's average needs this much typing time to count.
const WPM_MIN_SECONDS := 30.0
## A record is only cheered from this speed up.
const WPM_RECORD_MIN := 20

const DAILY_GOALS := [1000, 2500, 5000, 10000, 20000]
## Reaching the goal is worth this share of its keys in feet, plus 10% more
## for each day in a row (up to double).
const GOAL_BONUS_SHARE := 0.1

## Typing combos: keep up COMBO_KPS keys/second for COMBO_WARMUP seconds to
## start cruising (tier 1), and COMBO_KPS_2 for full throttle (tier 2).
## They don't add distance; they make the buddy go faster and shoot flames.
const COMBO_WINDOW := 3.0
const COMBO_WARMUP := 4.0
const COMBO_KPS := 3.0
const COMBO_KPS_2 := 6.0
## Once reached, a tier holds until typing stays COMBO_SLACK keys/second below
## it for COMBO_DROP_HOLD seconds, so typing right at a threshold doesn't flick
## it on and off (each change cheered with a sound).
const COMBO_SLACK := 1.0
const COMBO_DROP_HOLD := 2.5
const COMBO_NAMES := ["", "Cruising", "Full throttle"]

## Feet travelled on all the trips: your stride per key typed, plus bonuses.
var feet := 0
## The trip you're on (an id in Route.TRIPS) and how far into it, in feet.
var trip_id: String = Route.TRIPS[0].id
var trip_at := 0
## The trip to take after this one ("" for the next in the usual order).
var next_trip_id := ""
## A trip of your own: the stops the drive you're on starts and ends at
## ("" for the trip's own start and end), and those for the next drive.
## Starting part-way along, you set off from that stop; ending early, the
## drive is over there. Only the whole trip counts in `trips_done`.
var drive_from := ""
var drive_to := ""
var next_from := ""
var next_to := ""
## Driving the trip backwards, from its end to its start (`trip_at` is
## still the mile marker along the trip, going down), now and next.
var drive_back := false
var next_back := false
## The stop the drive just finished at, while its stop is told of.
var drive_ended_at := ""
## The day the trip you're on began ("" if not known, in saves from before).
var trip_began := ""
const CHANGE_TRIP_MILES := 25
## How many times each trip has been driven to the end: trip id -> count.
var trips_done := {}
## Feet travelled today, for the Garage.
var feet_today := 0
var feet_today_day := ""
var total_keys := 0
var owned := {}  # item id -> true (only items that aren't free)
var loadout := Catalog.DEFAULT_LOADOUT.duplicate()
var look := Look.DEFAULT.duplicate()
## How the garage is done up: Decor.DEFAULT's walls, floor, lamps, curtains,
## framed picture and souvenir spots.
var decor := Decor.DEFAULT.duplicate(true)
var engine_level := 0
var history := {}  # "YYYY-MM-DD" -> keys typed that day
## Keys by the time of day they were typed, for the ghost race (GhostRace):
## "YYYY-MM-DD" -> GhostRace.SLOTS counts (today, yesterday and the best day).
var ghost_days := {}
var achievements := {}  # achievement id -> true
var stats := {throws = 0, max_combo = 0, pets = 0, roadside = 0, challenges = 0, wishes = 0, bingos = 0, blackouts = 0, packages = 0, ispy = 0, quiz_right = 0, quiz_streak = 0, quiz_best = 0, washes = 0, filthy = 0, rainbows = 0, doubles = 0, moonbows = 0, marshmallows = 0, smores = 0, burnt = 0, roast_streak = 0, roast_best = 0, fireflies = 0, jars = 0, strays = 0, kite_tricks = 0, shells = 0, focus_sessions = 0}
## ui_scale 0 means "match the screen" (see UiTheme.ui_scale). buddy_scale is
## how big the buddy is: screen pixels per art pixel (Buddy.SCALE), one of
## BUDDY_SCALES, or 0 to match the screen (see Buddy.wanted_scale). The art
## has two pixels per art pixel, so only even sizes keep every pixel the same
## size on screen. buddy_width and buddy_height give the buddy a width or a
## height of its own, from the same list (0 there is "same as the size"),
## to make it wider, narrower, taller or shorter.
const BUDDY_SCALES := [0.0, 2.0, 4.0, 6.0, 8.0]
var settings := _DEFAULT_SETTINGS.duplicate()
const _DEFAULT_SETTINGS := {muted = false, paused = false, autostart = false, daily_goal = 2500, engine_sounds = true,
		chatty = true, roadside = true, challenges = true, traffic = true, weather = true, stop_card = true, town_signs = true, terrain_map = false,
		ui_scale = 0.0, volume = 1.0, check_updates = true, high_contrast = false, colour_blind = false, tour_done = false,
		radio = "", garage_at_start = true, mishaps = true, buddy_scale = 0.0, buddy_width = 0.0, buddy_height = 0.0, fullscreen_hide = true, window_ledges = true, screen_trips = true,
		sky_show = true, kites = true, beachcombing = true, fireflies = true, stands = true, road_games = true,
		pointer_play = true, break_every = 60, focus_minutes = 25, friend_visits = true, ghost = "best", mouse_counts = true, hide_shortcut = true,
		language = "", weather_town = "", weather_lat = 0.0, weather_lon = 0.0, stream_mode = false, stream_colour = "green"}
var last_bonus_day := ""
## Postcards from the big stops: stop id -> the day it was collected ("" if unknown).
var postcards := {}
## The trip day by day: "YYYY-MM-DD" -> {start, end (feet), stops (ids passed)}.
var trip_log := {}
## Each finished drive of a trip, oldest first, for the trip log:
## {trip, drive, began, ended, days, best_day, best_miles, ride, postcards,
## souvenirs, unlocked} (the postcards, souvenirs and rewards first got on it).
var trip_runs := []
## The drive you're on, for its trip_runs entry when it's done: {days (day ->
## feet), rides (vehicle -> feet), postcards, souvenirs, unlocked}.
var trip_run := _new_run()
## Photos taken on the road, oldest first: {file, day, time, trip, place}.
var photos := []
const CAPTION_LENGTH := 60  ## the longest caption a photo can have
## How far each companion has come with you: pet id -> feet.
var companion_feet := {}
## The odometer (feet) when the garage's food bowl was last filled: it's
## empty after a day's goal of driving (-1: full, from now).
var bowl_feet := -1
## The last year whose year in review your buddy told you about.
var review_told := 0
## The last New Year your buddy cheered you typing into (see Scenery.new_year_hour()).
var new_year_cheered := 0
## The diner dishes you've had (Diners): dish id -> {day, times}.
var dishes := {}
## Names: your buddy's, what your buddy calls you, and your companions'
## (pet id -> name). Empty: not named, so "your buddy", "you" and the
## companion's kind are used.
var buddy_name := ""
var your_name := ""
var pet_names := {}
const NAME_LENGTH := 20
## Friend visits (Friends): this save's own friend id, made the first time
## it's needed, and the friends whose visit codes you've added, oldest
## first: {code (their visit code, read again on loading), card (what it
## says, from Friends.read), added (day), visits, last (unix time of their
## last visit, 0 for never)}.
var friend_id := ""
var friends := []
## The fish you've caught (Fishing): fish id -> {day, times, best (inches)}.
var fish_caught := {}
## The night sky log (NightSky.sky_entries()): entry -> the day first seen.
var sky_log := {}
## Road Cash, for the gift shops: $1 for every mile driven. cash_feet is the
## part of a mile not yet paid.
var road_cash := 0
## How dirty your ride is (CarWash), 0 clean to 1 filthy.
var dirt := 0.0
## The licence plates spotted (Plates): code -> {day, times}.
var plates := {}
## The animals in the field guide (Wildlife.KINDS): id -> the day first seen.
var critters := {}
## The hitchhiker riding with you ({} for none): {id, from (the stop's name), day}.
var rider := {}
## The Guestbook: everyone you've given a ride, id -> {day (first), times,
## from, to (the last ride's)}.
var guests := {}
## The knick-knacks from yard sales (YardSale): id -> {day, place, price}.
var trinkets := {}
## The films seen at drive-ins (DriveIn): id -> {day, place, times}.
var stubs := {}
## The shapes spotted in the clouds (Clouds): id -> {day, place, times}.
var cloud_shapes := {}
## The kites you have (Kites): id -> {day, place} (the first kite has no day).
## (Spelled out, not Kites.FIRST: a script used up here would be compiled
## before this one, and Kites uses Scenery, which uses this.)
var kites := {"diamond": {day = "", place = ""}}
## The kite your buddy flies on breezy days.
var kite := "diamond"
## The kinds of shell found beachcombing (Seashells): id -> {day, place, times}.
var shell_box := {}
## The last rainbow whose pot of gold you found (Rainbows.key), so each
## rainbow's pot can only be found once.
var rainbow_key := ""
## Today's road bingo card (Bingo): {day, card (25 square ids), marked (bools)}.
var bingo := {}
var cash_feet := 0
## What you've bought from the gift shops: GiftShop item id -> the day.
var gifts := {}
## Road Cash to start an old save with, from the miles it had already driven.
const WELCOME_CASH := 150
## The typing challenge on now (Challenges): {id, ends, done, last_key}, or empty.
var challenge := {}
## Whether the buddy's out of the way of a full-screen program (see
## Buddy.set_out_of_the_way): keys still count, but no typing challenge
## starts, and one that's on waits (its clock stops) until the buddy's back.
var out_of_the_way := false


## Whether no sound should play: muted, or out of the way of a full-screen program.
func quiet() -> bool:
	return settings.muted or out_of_the_way


## A focus session is on (see Breaks): no typing challenges start meanwhile.
var focusing := false
## Whether the challenge that ended last was a practice run (start_practice).
var last_practice := false
var _challenges_on := {}  # day -> how many have started
var _keys_to_challenge := randi_range(Challenges.GAP.x, Challenges.GAP.y)
## Now and then the road's dug up: for WORKS_KEYS keys you go at WORKS_PACE.
const WORKS_GAP := Vector2i(10000, 20000)
const WORKS_KEYS := 240
const WORKS_PACE := 0.6
## Keys left through the road works on now (0 when the road's clear).
var road_works := 0
var _keys_to_works := randi_range(WORKS_GAP.x, WORKS_GAP.y)
## The mishap being fixed (Mishaps): {id, left (keys to go), held (feet the
## keys typed while fixing it would have gone), day}, or empty.
var mishap := {}
## The first day you typed: your buddy's birthday (see Scenery.birthday).
var first_day := ""
## Letters from your buddy, oldest first: {day, place, text, read}.
var letters := []
## When you last typed (Unix seconds), to tell how long you've been away.
var last_active := 0.0
## The last year your buddy had their birthday present.
var birthday_year := 0
const BIRTHDAY_FEET := 2000
## Mishaps fixed: kind id -> how many times.
var fixes := {}
var _keys_to_mishap := randi_range(Mishaps.GAP.x, Mishaps.GAP.y)
var _mishap_rng := RandomNumberGenerator.new()
const RUNS_KEPT := 300
## How close a town has to be for a photo to be taken "near" it.
const PLACE_NEAR_MILES := 15
## Souvenirs the drive just finished already counted, so the next doesn't.
var _run_claimed := {}
## Typing time each day, for words per minute: "YYYY-MM-DD" -> {keys, secs
## (seconds spent typing), best (the fastest minute's words per minute)}.
var typing := {}
## Days the daily goal was met: "YYYY-MM-DD" -> true.
var goal_days := {}
## Weeks the weekly challenge was done: the Monday "YYYY-MM-DD" -> true.
var weeks_done := {}
## Totals for each month, for the year in review: "YYYY-MM" -> {keys, feet,
## stops, trips, best_day, best_keys}. Kept for MONTHS_KEPT months.
var months := {}
## Keys left that go twice as far, from a roadside boost.
var boost_keys := 0
## Mouse use counts a little too (the "mouse_counts" setting), for days of
## drawing or gaming: a step for every MOUSE_SECONDS_PER_STEP seconds the
## mouse is used in and every MOUSE_CLICKS_PER_STEP clicks, up to
## MOUSE_DAY_CAP steps a day, so typing stays the main way to travel (the cap
## is under the starting daily goal). The steps count like keys.
const MOUSE_SECONDS_PER_STEP := 4
const MOUSE_CLICKS_PER_STEP := 4
const MOUSE_DAY_CAP := 2000
## The day mouse_steps_today is for, and the steps the mouse has added that day.
var mouse_day := ""
var mouse_steps_today := 0
var _mouse_seconds_left := 0
var _mouse_clicks_left := 0
## The update check (see Updates): the day it last asked GitHub, the newest
## version it heard of, and the one the buddy last mentioned.
var update_checked := ""
var update_latest := ""
var update_told := ""
## Where the buddy window was, so it comes back to the same spot. null = never saved.
var window_position = null
var combo_tier := 0
## Where the game is saved (tests use another file).
var save_path := SAVE_PATH
## Loaded from the backup because the save was damaged.
var recovered_from_backup := false
## Set once another save has been put in place (import_save): nothing is saved
## over it before the restart that loads it.
var _save_locked := false

var _combo_samples: Array = []  # [seconds, count]
var _combo_time := 0.0
var _combo_drop := 0.0  # seconds typing has been below what holds combo_tier
var _dirty := false
var _autosave_timer := 0.0
## The part of a foot left over when the stride isn't a whole number.
var _feet_fraction := 0.0
## While typing is counted, add_feet leaves the achievements to add_keys.
var _checks_held := false
var _keys_to_event := Roadside.next_gap()
## For typing speed: when keys last came in, when the current spell of typing
## began, the last minute's [seconds, keys], and the record when it began.
var _last_key_time := -100.0
var _spell_began := 0.0
var _minute: Array = []
var _record_to_beat := 0


func _init() -> void:
	# Things to do on the bingo card.
	stop_reached.connect(func(_stop, _drive, _rewards): mark_bingo("do:stop"))
	town_reached.connect(func(_town): mark_bingo("do:town"))
	daily_goal_reached.connect(func(_bonus, _streak): mark_bingo("do:goal"))
	fish_landed.connect(func(_fish, _inches, _first, _record): mark_bingo("do:fish"))
	roadside_event.connect(func(_event, _feet): mark_bingo("do:roadside"))
	photo_taken.connect(func(_photo): mark_bingo("do:photo"))
	mishap_fixed.connect(func(_kind, _feet): mark_bingo("do:fix"))
	stop_reached.connect(func(stop, _drive, _rewards): drop_rider(stop))


func _ready() -> void:
	if get_tree().get_script() != null:
		# Started by a script such as tests/run_tests.gd, not as the game:
		# keep away from the real save.
		save_path = "user://script_run_save.json"
	load_game()
	UiTheme.apply_palette(settings.high_contrast, settings.colour_blind)
	Lang.apply(settings.language)
	# The first postcard comes with the start of the trip.
	var start: Dictionary = Route.TRIPS[0].stops[0]
	if not postcards.has(start.id):
		postcards[start.id] = today()
	KeyCounter.keys_typed.connect(add_keys)
	KeyCounter.mouse_used.connect(add_mouse)
	_check_achievements()


func _process(delta: float) -> void:
	_update_combo(delta)
	KeyCounter.watch_mouse(settings.mouse_counts)  # also after a save is imported
	if (settings.paused or out_of_the_way) and not challenge.is_empty():
		# The clock stops with the trip: paused (or with the buddy out of
		# the way of a full-screen program), a challenge just waits.
		challenge.ends += delta
		challenge.last_key += delta
	else:
		update_challenge()
	_autosave_timer += delta
	if _dirty and _autosave_timer >= AUTOSAVE_INTERVAL:
		save_game()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_EXIT_TREE:
		if _dirty:
			save_game()
	if what == NOTIFICATION_EXIT_TREE:
		Lang.remove()  # before the scripts its patterns need are gone


# --- Typing -----------------------------------------------------------------

## The mouse was used in `seconds` seconds, with `clicks` clicks: turns that
## into steps (see MOUSE_DAY_CAP) and takes them like keys.
func add_mouse(seconds: int, clicks: int) -> void:
	if not settings.mouse_counts or settings.paused:
		return
	var day := today()
	if mouse_day != day:
		mouse_day = day
		mouse_steps_today = 0
	_mouse_seconds_left += maxi(seconds, 0)
	_mouse_clicks_left += maxi(clicks, 0)
	var steps := _mouse_seconds_left / MOUSE_SECONDS_PER_STEP + _mouse_clicks_left / MOUSE_CLICKS_PER_STEP
	_mouse_seconds_left %= MOUSE_SECONDS_PER_STEP
	_mouse_clicks_left %= MOUSE_CLICKS_PER_STEP
	steps = mini(steps, MOUSE_DAY_CAP - mouse_steps_today)
	if steps <= 0:
		return
	mouse_steps_today += steps
	add_keys(steps)


## Steps the mouse has added today.
func mouse_steps() -> int:
	return mouse_steps_today if mouse_day == today() else 0


func add_keys(count: int) -> void:
	if settings.paused or count <= 0:
		return
	_check_away(Time.get_unix_time_from_system())
	# Achievements are checked once, at the end, rather than after each step.
	_checks_held = true
	total_keys += count
	for step in Unfolding.opened_between(total_keys - count, total_keys):
		if not _kept_on_road(step.id):
			road_opened.emit(step)
	var day := today()
	if first_day == "":
		first_day = day
		Scenery.birthday = day
	history[day] = history.get(day, 0) + count
	for goal in [1000, 5000]:
		if history[day] >= goal and history[day] - count < goal:
			mark_bingo("do:keys%d" % goal)
	var month := _month(day)
	month.keys += count
	if history[day] > month.best_keys:
		month.best_keys = history[day]
		month.best_day = day
	if history[day] >= STREAK_MIN_KEYS and history[day] - count < STREAK_MIN_KEYS:
		month.streak = maxi(month.streak, streak())
	_combo_samples.append([_now(), count])
	_time_typing(day, count, _now())
	_ghost_keys(day, GhostRace.seconds_of_day(Time.get_time_dict_from_system()), count)
	_dirty = true
	keys_counted.emit(count)
	var boosted := mini(count, boost_keys)
	boost_keys -= boosted
	_feet_fraction += (count + boosted) * stride() * (WORKS_PACE if road_works > 0 else 1.0)
	_works_keys(count)
	var gained := int(_feet_fraction)
	_feet_fraction -= gained
	if mishap.is_empty():
		add_feet(gained)
		_mishap_keys(count)
	else:
		mishap.held += gained
		work_on_mishap(count)

	_challenge_keys(count, _now())

	_keys_to_event -= count
	if _keys_to_event <= 0:
		_keys_to_event = Roadside.next_gap()
		if settings.roadside and road_has("roadside"):
			_roadside_event()

	_check_goal(day, history[day] - count, history[day])
	_check_weekly(day)

	if last_bonus_day != day and history[day] >= DAILY_BONUS_KEYS:
		last_bonus_day = day
		daily_bonus_awarded.emit(DAILY_BONUS_FEET)
		add_feet(DAILY_BONUS_FEET)
	_checks_held = false
	_check_achievements()


## Counts the time spent typing and the fastest minute of it. `now` is in
## seconds (the tests pass their own).
func _time_typing(day: String, count: int, now: float) -> void:
	if not typing.has(day):
		typing[day] = {keys = 0, secs = 0.0, best = 0}
	var entry: Dictionary = typing[day]
	var gap := now - _last_key_time
	if gap > TYPING_PAUSE:
		_spell_began = now
		_minute.clear()
		_record_to_beat = best_wpm_ever()
	else:
		entry.secs += gap
	entry.keys += count
	_last_key_time = now
	_minute.append([now, count])
	while _minute[0][0] <= now - 60.0:
		_minute.pop_front()
	if now - _spell_began < 60.0:
		return  # not a whole minute yet
	var keys := 0
	for sample in _minute:
		keys += sample[1]
	var wpm := int(keys / KEYS_PER_WORD)
	if wpm > entry.best:
		entry.best = wpm
	if wpm > _record_to_beat and wpm >= WPM_RECORD_MIN and _record_to_beat > 0:
		_record_to_beat = 9999  # once a spell
		typing_record.emit(wpm)


## Average words per minute on `day`, over the time spent typing; 0 if there
## wasn't enough of it.
func wpm_on(day: String) -> int:
	var entry: Dictionary = typing.get(day, {})
	if entry.get("secs", 0.0) < WPM_MIN_SECONDS:
		return 0
	return int(round(entry.keys / KEYS_PER_WORD / (entry.secs / 60.0)))


## Average words per minute over the last `days` days (today included).
func wpm_over(days: int) -> int:
	var keys := 0
	var secs := 0.0
	for i in days:
		var entry: Dictionary = typing.get(shift_day(today(), -i), {})
		keys += entry.get("keys", 0)
		secs += entry.get("secs", 0.0)
	return int(round(keys / KEYS_PER_WORD / (secs / 60.0))) if secs >= WPM_MIN_SECONDS else 0


## The fastest minute in the days kept.
func best_wpm_ever() -> int:
	var best := 0
	for day in typing:
		best = maxi(best, typing[day].best)
	return best


func _update_combo(delta: float, now := _now()) -> void:
	while not _combo_samples.is_empty() and now - _combo_samples[0][0] > COMBO_WINDOW:
		_combo_samples.pop_front()
	var keys := 0
	for sample in _combo_samples:
		keys += sample[1]
	var kps := keys / COMBO_WINDOW

	_combo_time = _combo_time + delta if kps >= COMBO_KPS else 0.0
	var reached := 0
	if _combo_time >= COMBO_WARMUP:
		reached = 2 if kps >= COMBO_KPS_2 else 1
	var tier := combo_tier
	if reached > combo_tier:
		tier = reached
		_combo_drop = 0.0
	elif kps < [0.0, COMBO_KPS, COMBO_KPS_2][combo_tier] - COMBO_SLACK:
		_combo_drop += delta
		if _combo_drop >= COMBO_DROP_HOLD:
			tier = reached
			_combo_drop = 0.0
	else:
		_combo_drop = 0.0
	if tier != combo_tier:
		combo_tier = tier
		combo_changed.emit(tier)
		if tier > stats.max_combo:
			stats.max_combo = tier
			_dirty = true
			_check_achievements()


func _check_goal(day: String, before: int, now: int) -> void:
	var goal: int = settings.daily_goal
	if before < goal / 2 and now >= goal / 2 and now < goal:
		goal_halfway.emit()
	if now >= goal and not goal_days.has(day):
		goal_days[day] = true
		var days := goal_streak()
		var bonus := int(goal * GOAL_BONUS_SHARE * stride() * minf(1.0 + 0.1 * (days - 1), 2.0))
		daily_goal_reached.emit(bonus, days)
		add_feet(bonus)


## This week's challenge: Weekly.pick's {kind, target, text}, plus week,
## progress (in the target's units), done and bonus (feet it's worth).
func weekly() -> Dictionary:
	var week := Weekly.week_of(today())
	var challenge := Weekly.pick(week, settings.daily_goal)
	challenge.week = week
	challenge.progress = Weekly.progress(challenge, week, history, goal_days)
	challenge.done = weeks_done.has(week)
	challenge.bonus = int(settings.daily_goal * GOAL_BONUS_SHARE * Weekly.BONUS_DAYS * stride())
	return challenge


func _check_weekly(day: String) -> void:
	# The week and its challenge are worked out once a day (and when the
	# daily goal changes), so each batch of keys only adds up seven days.
	if _week_cache.get("day") != day or _week_cache.get("goal") != settings.daily_goal:
		var this_week := Weekly.week_of(day)
		_week_cache = {day = day, goal = settings.daily_goal, week = this_week, days = Weekly.days_of(this_week),
				challenge = Weekly.pick(this_week, settings.daily_goal)}
	var week: String = _week_cache.week
	if weeks_done.has(week):
		return
	if Weekly.progress(_week_cache.challenge, week, history, goal_days, _week_cache.days) < _week_cache.challenge.target:
		return
	var challenge := weekly()
	var had := Decor.earned(trips_completed(), weeks_done.size())
	weeks_done[week] = true
	_dirty = true
	weekly_done.emit(challenge.bonus, weeks_done.size())
	_tell_new_decor(had)
	add_feet(challenge.bonus)


var _week_cache := {}


## Notes keys for the ghost race, `seconds` into `day`.
func _ghost_keys(day: String, seconds: float, count: int) -> void:
	if not ghost_days.has(day):
		ghost_days = GhostRace.keep(ghost_days, day)
		ghost_days[day] = GhostRace.empty_day()
	GhostRace.record(ghost_days[day], seconds, count)


## The race with the ghost now, `seconds` into today: {choice, day (the
## ghost's), ghost_keys (its keys by now), ghost_total (its whole day), mine
## (today's keys), lead (the ghost's lead in keys; below 0 it's behind)}.
## Empty when the ghost is off or has no day worth racing.
func ghost_race(seconds: float, day := today()) -> Dictionary:
	var choice: String = settings.get("ghost", "best")
	var rival := GhostRace.rival_day(ghost_days, day, choice)
	if rival == "":
		return {}
	var ghost: float = GhostRace.keys_by(ghost_days[rival], seconds)
	var mine: int = GhostRace.total(ghost_days[day]) if ghost_days.has(day) else 0
	return {choice = choice, day = rival, ghost_keys = ghost, ghost_total = GhostRace.total(ghost_days[rival]),
			mine = mine, lead = ghost - mine}


## Days in a row the daily goal was met, counting today once it's met.
func goal_streak() -> int:
	var day := today()
	if not goal_days.has(day):
		day = shift_day(day, -1)
	var n := 0
	while goal_days.has(day):
		n += 1
		day = shift_day(day, -1)
	return n


func keys_today() -> int:
	return history.get(today(), 0)


func best_day() -> int:
	var best := 0
	for day in history:
		best = maxi(best, history[day])
	return best


## Consecutive days with at least STREAK_MIN_KEYS keys. Today only counts once
## it qualifies, so the streak isn't broken first thing in the morning.
func streak() -> int:
	var day := today()
	if history.get(day, 0) < STREAK_MIN_KEYS:
		day = shift_day(day, -1)
	var n := 0
	while history.get(day, 0) >= STREAK_MIN_KEYS:
		n += 1
		day = shift_day(day, -1)
	return n


static func today() -> String:
	return Time.get_date_string_from_system()


static func shift_day(day: String, days: int) -> String:
	# Noon avoids daylight-saving edge cases.
	var t := Time.get_unix_time_from_datetime_string(day + "T12:00:00")
	return Time.get_date_string_from_unix_time(t + days * 86400)


static func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


# --- The trip -----------------------------------------------------------------

## Feet per key: the stride of the best vehicle you've unlocked, times the
## engine upgrade.
func stride() -> float:
	return best_vehicle().feet * speed_multiplier()


## Whether `id` (an Unfolding step) has come along on the road yet: by the
## keys typed, or because there's already something from it in the save.
## The settings that turn each one off are checked where it's used.
func road_has(id: String) -> bool:
	return total_keys >= Unfolding.keys_for(id) or _kept_on_road(id)


## Whether the save already has something from road thing `id`, which keeps
## it on the road (nothing that's turned up goes away again).
func _kept_on_road(id: String) -> bool:
	match id:
		"challenges": return stats.challenges > 0
		"clouds": return not cloud_shapes.is_empty()
		"wildlife": return not critters.is_empty()
		"roadside": return stats.roadside > 0
		"plates": return not plates.is_empty()
		"kites": return kites.size() > 1 or stats.strays > 0 or stats.kite_tricks > 0
		"i_spy": return stats.ispy > 0
		"night_sky": return not sky_log.is_empty() or stats.wishes > 0
		"hitchhikers": return not guests.is_empty() or not rider.is_empty()
		"banner_planes": return stats.packages > 0
		"yard_sales": return not trinkets.is_empty()
		"rainbows": return stats.rainbows > 0 or stats.moonbows > 0
		"bingo": return stats.bingos > 0
		"seashells": return not shell_box.is_empty()
		"drive_ins": return not stubs.is_empty()
		"car_washes": return stats.washes > 0 or stats.filthy > 0
		"state_quiz": return stats.quiz_right > 0
		"fireflies": return stats.fireflies > 0
		"marshmallows": return stats.marshmallows > 0
	return false


func best_vehicle() -> Dictionary:
	var best: Dictionary = Catalog.VEHICLES[0]
	for vehicle in Catalog.VEHICLES:
		if owns(vehicle.id) and vehicle.feet > best.feet:
			best = vehicle
	return best


## The trip you're on.
func trip() -> Dictionary:
	return Route.find_trip(trip_id)


## The trip you'll take after this one.
func upcoming_trip() -> Dictionary:
	if next_trip_id != "" and Route.find_trip(next_trip_id).id == next_trip_id:
		return Route.find_trip(next_trip_id)
	return Route.after(trip_id)


func choose_next_trip(id: String) -> void:
	if id != upcoming_trip().id:
		next_from = ""
		next_to = ""
		next_back = false
	next_trip_id = "" if id == Route.after(trip_id).id else id
	_dirty = true
	feet_changed.emit()


## Where the drive you're on starts and ends, in feet into its trip.
func drive_start_feet() -> int:
	return Route.feet_at(drive_start_stop())


func drive_end_feet() -> int:
	return Route.feet_at(drive_end_stop())


## The lowest and highest mile markers (in feet) of the road this drive covers.
func drive_span() -> Array:
	return [mini(drive_start_feet(), drive_end_feet()), maxi(drive_start_feet(), drive_end_feet())]


## Whether the drive you're on is only part of its trip.
func is_part_trip() -> bool:
	var span := drive_span()
	return span[0] > 0 or span[1] < Route.trip_feet(trip())


## The stops the drive you're on starts and ends at.
func drive_start_stop() -> Dictionary:
	var stop := _stop_on(trip(), drive_from)
	return stop if not stop.is_empty() else (trip().stops[-1] if drive_back else trip().stops[0])


func drive_end_stop() -> Dictionary:
	var stop := _stop_on(trip(), drive_to)
	return stop if not stop.is_empty() else (trip().stops[0] if drive_back else trip().stops[-1])


## The drive's name: the trip's, or "Great Lakes, Marquette to Duluth", or
## "Great Lakes backwards, Duluth to Sleeping Bear Dunes".
func drive_name() -> String:
	if drive_back:
		return "%s backwards, %s to %s" % [trip().name, drive_start_stop().name, drive_end_stop().name]
	if not is_part_trip():
		return trip().name
	return "%s, %s to %s" % [trip().name, drive_start_stop().name, drive_end_stop().name]


## The next drive, e.g. "Great Lakes, from Marquette to Duluth".
func next_drive_text() -> String:
	var trip := upcoming_trip()
	var a := _stop_on(trip, next_from)
	var b := _stop_on(trip, next_to)
	if a.is_empty():
		a = trip.stops[-1] if next_back else trip.stops[0]
	if b.is_empty():
		b = trip.stops[0] if next_back else trip.stops[-1]
	return "%s%s, from %s to %s" % [trip.name, " backwards" if next_back else "", a.name, b.name]


## Whether reaching `stop` just finished a drive (the end of a trip, or of a
## trip of your own), for the welcome and the card at the stop.
func ends_drive(stop: Dictionary) -> bool:
	return stop.get("id", "") == drive_ended_at


## A stop on `trip` by id, or {}.
static func _stop_on(trip: Dictionary, id: String) -> Dictionary:
	if id == "":
		return {}
	for stop in trip.stops:
		if stop.id == id:
			return stop
	return {}


## Plans the next drive: `id`'s trip from stop `from` to stop `to` ("" for
## its start or end, the way you're going), forwards or `back`wards. A start
## not before the end (going that way) is put right: the whole trip.
## Just after setting off, it changes the drive you've begun instead.
func plan_trip(id: String, from: String, to: String, back := false) -> void:
	var trip := Route.find_trip(id)
	if trip.id != id:
		return
	var first: Dictionary = trip.stops[-1] if back else trip.stops[0]
	var last: Dictionary = trip.stops[0] if back else trip.stops[-1]
	var a := _stop_on(trip, from)
	var b := _stop_on(trip, to)
	if a.is_empty() or a == first:
		from = ""
		a = first
	if b.is_empty() or b == last:
		to = ""
		b = last
	if (Route.feet_at(a) >= Route.feet_at(b)) != back or a == b:
		from = ""
		to = ""
	if can_change_trip():
		_set_off(trip, from, to, back)
		return
	next_trip_id = "" if id == Route.after(trip_id).id else id
	next_from = from
	next_to = to
	next_back = back
	_dirty = true
	feet_changed.emit()


## Whether the place `at` feet into the trip you're on has been driven past
## on this drive (between where it set off and where you are).
func driven_over(at: int) -> bool:
	var start := drive_start_feet()
	return at >= mini(start, trip_at) and at <= maxi(start, trip_at)


## The stop at the start of the stretch of road you're on (going forwards),
## whose region the roadside comes from, whichever way you're driving.
func current_stop() -> Dictionary:
	return Route.current_stop(trip(), trip_at)


## The last stop reached, the way you're driving.
func last_stop() -> Dictionary:
	if not drive_back:
		return current_stop()
	for stop in trip().stops:
		if Route.feet_at(stop) >= trip_at:
			return stop
	return trip().stops[-1]


## The next stop ahead, the way you're driving (the end once you're there).
func next_stop() -> Dictionary:
	if not drive_back:
		return Route.next_stop(trip(), trip_at)
	var stops: Array = trip().stops
	for i in range(stops.size() - 1, -1, -1):
		if Route.feet_at(stops[i]) < trip_at:
			return stops[i]
	return stops[0]


## How far you are from `stop`, along the road.
func feet_to(stop: Dictionary) -> int:
	return absi(Route.feet_at(stop) - trip_at)


## Feet driven since setting off on this drive.
func drive_feet() -> int:
	return absi(trip_at - drive_start_feet())


## Moves along the trip, stopping off at every stop passed on the way, and
## on to the next trip at the end of one.
func add_feet(amount: int) -> void:
	if amount <= 0:
		return
	feet += amount
	var day := today()
	if feet_today_day != day:
		feet_today_day = day
		feet_today = 0
	feet_today += amount
	cash_feet += amount
	_get_dirty(amount)
	if cash_feet >= Route.FEET_PER_MILE:
		road_cash += cash_feet / Route.FEET_PER_MILE
		cash_feet %= Route.FEET_PER_MILE
	_dirty = true
	var entry := _log_day(day, feet - amount)
	_with_companion(amount)
	entry.vehicles[loadout.vehicle] = entry.vehicles.get(loadout.vehicle, 0) + amount
	var month := _month(day)
	month.feet += amount
	month.vehicles[loadout.vehicle] = month.vehicles.get(loadout.vehicle, 0) + amount
	var left := amount
	var passed_town := -1
	var had_souvenirs := souvenirs_found()
	drive_ended_at = ""
	while left > 0:
		var length := drive_end_feet()
		var step := mini(left, absi(length - trip_at))
		var from := trip_at
		trip_at += -step if drive_back else step
		left -= step
		trip_run.days[day] = trip_run.days.get(day, 0) + step
		trip_run.rides[loadout.vehicle] = trip_run.rides.get(loadout.vehicle, 0) + step
		var town := _last_town_between(from, trip_at)
		if town >= 0:
			passed_town = town
		var passed := Route.stops_between_back(trip(), from, trip_at) if drive_back \
				else Route.stops_between(trip(), from, trip_at)
		for stop in passed:
			trip_log[day].stops.append(stop.id)
			_month(day).stops += 1
			if Route.feet_at(stop) == length:
				drive_ended_at = stop.id
			var rewards := []
			for id in stop.rewards:
				if not owns(id):
					_unlock(id, false)
					rewards.append(Catalog.find_any(id))
					trip_run.unlocked.append(id)
			# Collected first, so the stop's card counts its own postcard.
			_collect_postcard(stop)
			_eat_at(stop, day)
			stop_reached.emit(stop, trips_done.get(trip_id, 0) + 1, rewards)
		if trip_at == length:
			_finish_run(had_souvenirs)
			_start_next_trip()
	trip_log[day].end = feet
	trip_log[day].to_stop = last_stop().id
	trip_log[day].to_at = trip_at
	trip_log[day].to_trip = trip_id
	feet_changed.emit()
	if passed_town >= 0:
		town_reached.emit(Route.town_info(passed_town))
	var souvenirs := souvenirs_found()
	if souvenirs.size() > had_souvenirs.size():
		for id in souvenirs:
			if not had_souvenirs.has(id):
				_log_day(day).get_or_add("souvenirs", []).append(id)
				if not _run_claimed.has(id):
					trip_run.souvenirs.append(id)
				_month(day).souvenirs += 1
				souvenir_found.emit(Souvenirs.find(id))
	_run_claimed.clear()
	if not _checks_held:
		_check_achievements()


func _with_companion(amount: int) -> void:
	var id: String = loadout.get("pet", "pet_none")
	if Catalog.find("pet", id).get("kind", "") == "":
		return
	var before: int = companion_feet.get(id, 0)
	companion_feet[id] = before + amount
	var level := Companion.level_for(before + amount)
	if level > Companion.level_for(before):
		companion_befriended.emit(Catalog.find("pet", id), level)


## How far a companion has come with you, in feet.
func feet_with(pet_id: String) -> int:
	return companion_feet.get(pet_id, 0)


## How full the garage's food bowl is, 0 to 1: it empties over a day's
## goal of driving.
func bowl_level() -> float:
	if bowl_feet < 0:
		bowl_feet = feet
	var day_of_driving := maxf(settings.daily_goal * stride(), 1.0)
	return clampf(1.0 - (feet - bowl_feet) / day_of_driving, 0.0, 1.0)


func fill_bowl() -> void:
	bowl_feet = feet
	_dirty = true


## The last town along the road (its index in MapShapes.route_towns()) that's
## after `from` and up to `to` on this trip, or -1. Towns that share a name
## with one of the trip's stops are left to the stop.
func _last_town_between(from: int, to: int) -> int:
	var marks: Array = Route.town_marks().get(trip_id, [])
	var back := to < from
	# The towns in (from, to] going forwards, or [to, from) going backwards.
	var first := marks.bsearch_custom([mini(from, to), null], func(x, y): return x[0] <= y[0] if not back else x[0] < y[0])
	var last := marks.bsearch_custom([maxi(from, to), null], func(x, y): return x[0] <= y[0] if not back else x[0] < y[0])
	if first >= last:
		return -1
	var stops := {}
	for stop in trip().stops:
		stops[stop.name] = true
	var order := range(last - 1, first - 1, -1) if not back else range(first, last)
	for i in order:
		if not stops.has(MapShapes.route_towns()[marks[i][1]][0]):
			return marks[i][1]
	return -1


# --- Typing challenges ----------------------------------------------------------

## Starts typing challenge `id`, its keys set for your typing speed this
## past week (see Challenges.keys_for). A `practice` run is one you asked
## for: it doesn't count towards the day's challenges, and winning it is
## just for fun (no double keys, and it doesn't count for awards).
func start_challenge(id: String, now := _now(), practice := false) -> void:
	var it: Dictionary = Challenges.ALL[id]
	challenge = {id = id, ends = now + it.seconds, done = 0, last_key = now,
			keys = Challenges.keys_for(id, wpm_over(7)), practice = practice}
	if not practice:
		var day := today()
		_challenges_on[day] = _challenges_on.get(day, 0) + 1
	challenge_started.emit(id)


## A practice challenge, now, when you ask for one (not while one's on).
func start_practice(now := _now()) -> bool:
	if not challenge.is_empty():
		return false
	start_challenge(Challenges.pick(true), now, true)
	return true


## Counts keys towards the challenge on now, or towards starting the next.
func _challenge_keys(count: int, now: float) -> void:
	if challenge.is_empty():
		_keys_to_challenge -= count
		if _keys_to_challenge <= 0:
			_keys_to_challenge = randi_range(Challenges.GAP.x, Challenges.GAP.y)
			if settings.challenges and road_has("challenges") and not focusing and not out_of_the_way and _challenges_on.get(today(), 0) < Challenges.PER_DAY:
				start_challenge(Challenges.pick(), now)
		return
	if out_of_the_way:
		return  # it waits for you to come back to it
	update_challenge(now)
	if challenge.is_empty():
		return
	challenge.done += count
	challenge.last_key = now
	if challenge.keys > 0 and challenge.done >= challenge.keys:
		_end_challenge(true)


## Ends the challenge on now when its time is up (or you stopped typing in
## a keep-going one).
func update_challenge(now := _now()) -> void:
	if challenge.is_empty():
		return
	var it: Dictionary = Challenges.ALL[challenge.id]
	if it.keys == 0 and now - challenge.last_key > it.gap:
		_end_challenge(false)
	elif now >= challenge.ends:
		_end_challenge(it.keys == 0)


## How far through the challenge on now is, 0 to 1: the keys typed, or the time kept going.
func challenge_progress(now := _now()) -> float:
	if challenge.is_empty():
		return 0.0
	var it: Dictionary = Challenges.ALL[challenge.id]
	if challenge.keys > 0:
		return clampf(float(challenge.done) / challenge.keys, 0.0, 1.0)
	return clampf(1.0 - (challenge.ends - now) / it.seconds, 0.0, 1.0)


func _end_challenge(won: bool) -> void:
	var id: String = challenge.id
	var practice: bool = challenge.get("practice", false)
	last_practice = practice
	challenge = {}
	if practice:
		challenge_ended.emit(id, won)
		return
	if won:
		boost_keys += Challenges.REWARD_KEYS
		stats.challenges += 1
		_dirty = true
	challenge_ended.emit(id, won)
	if won:
		_check_achievements()


## Counts keys through the road works on now, or towards the next.
func _works_keys(count: int) -> void:
	if road_works > 0:
		road_works = maxi(0, road_works - count)
		if road_works == 0:
			road_works_changed.emit(false)
		return
	_keys_to_works -= count
	if _keys_to_works <= 0:
		_keys_to_works = randi_range(WORKS_GAP.x, WORKS_GAP.y)
		if settings.roadside and road_has("road_works") and challenge.is_empty():
			road_works = WORKS_KEYS
			road_works_changed.emit(true)


func _roadside_event() -> void:
	var event := Roadside.pick(current_stop().region)
	stats.roadside += 1
	_log_day(today()).events.append(event.id)
	var bonus := 0
	if event.kind == "boost":
		boost_keys += event.keys
	else:
		bonus = int(event.keys * stride())
	roadside_event.emit(event, bonus)
	add_feet(bonus)


static func _strings(from: Dictionary, key: String) -> Array:
	var list = from.get(key, [])
	return Array(list).map(func(item): return str(item)) if list is Array else []


## A trip log entry as saved, with JSON's floats made whole again.
static func _load_run(run: Dictionary) -> Dictionary:
	return {trip = str(run.trip), drive = int(run.get("drive", 1)), began = str(run.get("began", "")),
			ended = str(run.get("ended", "")), days = int(run.get("days", 0)), best_day = str(run.get("best_day", "")),
			best_miles = int(run.get("best_miles", 0)), ride = str(run.get("ride", "")),
			postcards = _strings(run, "postcards"), souvenirs = _strings(run, "souvenirs"), unlocked = _strings(run, "unlocked"),
			part = _strings(run, "part"), dishes = _strings(run, "dishes")}


static func _new_run() -> Dictionary:
	return {days = {}, rides = {}, postcards = [], souvenirs = [], unlocked = [], dishes = []}


## Puts the drive just finished in the trip log: when, how long, its best
## day and favourite ride, and what you first got on it (`had_souvenirs`:
## those you had before the keys that finished it).
func _finish_run(had_souvenirs: Dictionary) -> void:
	for id in souvenirs_found():
		if not had_souvenirs.has(id) and not id in trip_run.souvenirs:
			trip_run.souvenirs.append(id)
	for id in trip_run.souvenirs:
		_run_claimed[id] = true
	var best_day := ""
	for each in trip_run.days:
		if best_day == "" or trip_run.days[each] > trip_run.days[best_day]:
			best_day = each
	var ride := ""
	for each in trip_run.rides:
		if ride == "" or trip_run.rides[each] > trip_run.rides[ride]:
			ride = each
	trip_runs.append({trip = trip_id, drive = trips_done.get(trip_id, 0) + 1, began = trip_began, ended = today(),
			part = [drive_start_stop().id, drive_end_stop().id] if is_part_trip() or drive_back else [],
			days = trip_recap(trip()).days, best_day = best_day,
			best_miles = int(trip_run.days.get(best_day, 0) / Route.FEET_PER_MILE), ride = ride,
			postcards = trip_run.postcards.duplicate(), souvenirs = trip_run.souvenirs.duplicate(),
			unlocked = trip_run.unlocked.duplicate(), dishes = trip_run.get("dishes", []).duplicate()})
	if trip_runs.size() > RUNS_KEPT:
		trip_runs = trip_runs.slice(trip_runs.size() - RUNS_KEPT)
	trip_run = _new_run()


## What a finished drive's page in the trip journal shows (see
## Garage.TripPage): {miles, keys (typed on its days), wpm (the best typing
## speed on them), photos (taken on it, oldest first), pets (companions met
## on it), dishes}.
func run_page(run: Dictionary) -> Dictionary:
	var trip := Route.find_trip(run.trip)
	var miles: int = trip.stops[-1].miles if not trip.is_empty() else 0
	var part: Array = run.get("part", [])
	if part.size() == 2:
		miles = absi(int(Route.find(part[1]).get("miles", 0)) - int(Route.find(part[0]).get("miles", 0)))
	var keys := 0
	var wpm := 0
	var began: String = run.began if run.began != "" else run.ended
	var day := began
	for i in 400:
		if day > run.ended or day == "":
			break
		keys += int(history.get(day, 0))
		wpm = maxi(wpm, int(typing.get(day, {}).get("best", 0)))
		day = shift_day(day, 1)
	var name: String = trip.get("name", "")
	var shots := photos.filter(func(photo): return photo.trip == name and photo.day >= began and photo.day <= run.ended)
	var pets: Array = run.unlocked.filter(func(id): return Catalog.slot_of(id) == "pet")
	var eaten: Array = run.get("dishes", [])
	if eaten.is_empty() and part.is_empty() and not trip.is_empty():
		# A drive from before dishes were kept: the whole trip's diners.
		for stop in trip.stops:
			var dish := Diners.at_stop(stop.id)
			if not dish.is_empty() and dishes.has(dish.id) and dishes[dish.id].day <= run.ended:
				eaten.append(dish.id)
	return {miles = miles, keys = keys, wpm = wpm, photos = shots, pets = pets, dishes = eaten}


## The trip log's drives of one trip, oldest first.
func runs_of(id: String) -> Array:
	return trip_runs.filter(func(run): return run.trip == id)


func _start_next_trip() -> void:
	var had := Decor.earned(trips_completed(), weeks_done.size())
	if not is_part_trip():
		trips_done[trip_id] = trips_done.get(trip_id, 0) + 1
	_tell_new_decor(had)
	_month().trips += 1
	trip_id = upcoming_trip().id
	next_trip_id = ""
	drive_from = next_from
	drive_to = next_to
	drive_back = next_back
	next_from = ""
	next_to = ""
	next_back = false
	trip_at = drive_start_feet()
	trip_began = today()
	_collect_postcard(drive_start_stop())
	trip_started.emit(trip())


## Whether you can still swap the trip you're on for another: just after
## finishing one, in the first few miles of the next (the award for the
## finished trip can carry you a little way along).
func can_change_trip() -> bool:
	var finished := 0
	for id in trips_done:
		finished += trips_done[id]
	return finished > 0 and drive_feet() < CHANGE_TRIP_MILES * Route.FEET_PER_MILE


## Sets off on another trip instead of the one just begun.
func change_trip(id: String) -> void:
	var trip := Route.find_trip(id)
	if trip.id != id or id == trip_id or not can_change_trip():
		return
	_set_off(trip, "", "", false)


## Sets off on `trip`, from stop `from` to stop `to` (`back`wards or not),
## instead of the drive just begun.
func _set_off(trip: Dictionary, from: String, to: String, back: bool) -> void:
	# The postcard from the start of the drive you didn't take, if it was
	# only just given for setting off.
	var start: String = drive_start_stop().id
	if trips_done.get(trip_id, 0) == 0 and postcards.get(start, "") == trip_began:
		postcards.erase(start)
	trip_id = trip.id
	next_trip_id = ""
	drive_from = from
	drive_to = to
	drive_back = back
	next_from = ""
	next_to = ""
	next_back = false
	trip_at = drive_start_feet()
	trip_run = _new_run()
	_collect_postcard(drive_start_stop())
	_dirty = true
	trip_started.emit(trip)
	feet_changed.emit()


## How a trip went, for the card at its end: its miles, the days it took
## (0 if not known), and the postcards and souvenirs you have from it.
func trip_recap(trip: Dictionary) -> Dictionary:
	var days := 0
	if trip_began != "":
		days = int((Time.get_unix_time_from_datetime_string(today()) - Time.get_unix_time_from_datetime_string(trip_began)) / 86400) + 1
	# A trip of your own counts only its own part of the road.
	var from := 0
	var to := Route.trip_feet(trip)
	if trip.id == trip_id:
		from = drive_span()[0]
		to = drive_span()[1]
	var majors: Array = trip.stops.filter(func(stop): return stop.get("major", false) \
			and Route.feet_at(stop) >= from and Route.feet_at(stop) <= to)
	var ids := {}
	for mark in Souvenirs.marks(trip):
		if mark[0] >= from and mark[0] <= to:
			ids[mark[1]] = true
	var found := souvenirs_found()
	return {miles = (to - from) / Route.FEET_PER_MILE, days = days, postcards = [majors.filter(func(stop): return postcards.has(stop.id)).size(), majors.size()],
			souvenirs = [ids.keys().filter(func(id): return found.has(id)).size(), ids.size()]}


## The trip log's entry for `day` (see trip_log), started if it's new:
## where the day's drive began, what was ridden, unlocked, met by the road
## and what the weather did, for the day's line in the road-trip journal.
func _log_day(day: String, start := feet) -> Dictionary:
	if not trip_log.has(day):
		trip_log[day] = {start = start, end = start, stops = [], from_stop = last_stop().id, from_at = trip_at,
				to_stop = last_stop().id, to_at = trip_at, to_trip = trip_id, vehicles = {}, unlocked = [],
				events = [], weather = [], souvenirs = []}
	return trip_log[day]


## Where the buddy is now, for a photo: "Near <town>, <ST>" for the closest
## town or stop on the road, or the trip's name if there's none close.
func place_now() -> String:
	var best := ""
	var best_gap := int(PLACE_NEAR_MILES * Route.FEET_PER_MILE)
	for stop in trip().stops:
		var gap := absi(Route.feet_at(stop) - trip_at)
		if gap <= best_gap:
			best_gap = gap
			best = Route.label(stop)
	var marks: Array = Route.town_marks().get(trip_id, [])
	if not marks.is_empty():
		var i := marks.bsearch_custom([trip_at, null], func(x, y): return x[0] < y[0])
		for j in [i - 1, i]:
			if j >= 0 and j < marks.size() and absi(marks[j][0] - trip_at) < best_gap:
				best_gap = absi(marks[j][0] - trip_at)
				var town := Route.town_info(marks[j][1])
				best = "%s, %s" % [town.name, town.state] if town.state else town.name
	if best == "":
		return "On the road, %s" % trip().name
	return ("At %s" if best_gap < Route.FEET_PER_MILE else "Near %s") % best


## Writes a caption under a photo in the scrapbook ("" to take it off).
func set_photo_caption(file: String, caption: String) -> void:
	for photo in photos:
		if photo.file == file:
			photo.caption = caption.strip_edges().left(CAPTION_LENGTH)
			_dirty = true
			return


## Remembers a photo just saved (the newest KEPT are kept in the save).
func add_photo(photo: Dictionary) -> void:
	if not photo.has("caption"):
		photo.caption = ""
	photos.append(photo)
	if photos.size() > Photo.KEPT:
		photos = photos.slice(photos.size() - Photo.KEPT)
	_dirty = true
	photo_taken.emit(photo)


## The day you picked up a souvenir ("" if the log doesn't say).
func souvenir_day(id: String) -> String:
	var days := trip_log.keys()
	days.sort()
	for day in days:
		if id in trip_log[day].get("souvenirs", []):
			return day
	return ""


## Notes the weather on the road today (once each kind), for the journal.
func note_weather(kind: String) -> void:
	if kind == "clear" or not trip_log.has(today()):
		return
	var seen: Array = trip_log[today()].weather
	if kind not in seen:
		seen.append(kind)
		_dirty = true


## This month's totals (or `day`'s month), made if it's new.
func _month(day := today()) -> Dictionary:
	var key := day.left(7)
	if not months.has(key):
		months[key] = {keys = 0, feet = 0, stops = 0, trips = 0, best_day = "", best_keys = 0, streak = 0, vehicles = {},
				souvenirs = 0}
	return months[key]


## A year's trip in numbers, for the Stats tab's year in review.
func year_review(year: int) -> Dictionary:
	var prefix := str(year)
	var review := {year = year, keys = 0, feet = 0, stops = 0, trips = 0, best_day = "", best_keys = 0,
			month_keys = [], busiest_month = 0, postcards = 0, streak = 0, vehicles = {}, favourite = "",
			favourite_feet = 0, souvenirs = 0, new_trips = [], fastest = 0, photos = 0}
	for m in 12:
		var month: Dictionary = months.get("%s-%02d" % [prefix, m + 1], {})
		var keys: int = month.get("keys", 0)
		review.month_keys.append(keys)
		review.keys += keys
		review.feet += month.get("feet", 0)
		review.stops += month.get("stops", 0)
		review.trips += month.get("trips", 0)
		review.souvenirs += month.get("souvenirs", 0)
		if month.get("best_keys", 0) > review.best_keys:
			review.best_keys = month.best_keys
			review.best_day = month.best_day
		if keys > review.month_keys[review.busiest_month]:
			review.busiest_month = m
		review.streak = maxi(review.streak, month.get("streak", 0))
		var rides: Dictionary = month.get("vehicles", {})
		for id in rides:
			review.vehicles[id] = review.vehicles.get(id, 0) + rides[id]
	for id in review.vehicles:
		if review.vehicles[id] > review.favourite_feet:
			review.favourite = id
			review.favourite_feet = review.vehicles[id]
	for id in postcards:
		if str(postcards[id]).begins_with(prefix):
			review.postcards += 1
	for day in typing:
		if str(day).begins_with(prefix):
			review.fastest = maxi(review.fastest, typing[day].best)
	for photo in photos:
		if str(photo.get("day", "")).begins_with(prefix):
			review.photos += 1
	# Trips finished for the first time this year, in the order you did them.
	for run in trip_runs:
		if run.drive == 1 and run.ended.begins_with(prefix):
			review.new_trips.append(run.trip)
	return review


## The year to look back on at the turn of the year (from Boxing Day to
## the 7th of January), if you drove in it; else 0.
func review_due(day := "") -> int:
	if day == "":
		var date := Scenery.date_now()  # (which a test can set)
		day = "%04d-%02d-%02d" % [date.year, date.month, date.day]
	var year := int(day.left(4))
	var month := int(day.substr(5, 2))
	var date := int(day.substr(8, 2))
	var due := year if month == 12 and date >= 26 else (year - 1 if month == 1 and date <= 7 else 0)
	if due == 0:
		return 0
	var review := year_review(due)
	if review.keys == 0 and review.feet == 0:
		return 0
	return due


## A bite at the stop's diner, if it has one.
func _eat_at(stop: Dictionary, day: String) -> void:
	var dish := Diners.at_stop(stop.id)
	if dish.is_empty():
		return
	var first := not dishes.has(dish.id)
	var had: Dictionary = dishes.get(dish.id, {day = day, times = 0})
	had.times += 1
	dishes[dish.id] = had
	if not dish.id in trip_run.dishes:
		trip_run.dishes.append(dish.id)
	dish_eaten.emit(dish, first)


func _collect_postcard(stop: Dictionary) -> void:
	if stop.get("major", false) and not postcards.has(stop.id):
		postcards[stop.id] = today()
		trip_run.postcards.append(stop.id)
		postcard_collected.emit(stop)


## The states you've been through: those with a stop you've passed, on a
## trip you've finished or the one you're on.
func states_seen() -> Dictionary:
	# Only changes when a stop is passed or a trip changes: worked out once
	# for each, as it's asked after every batch of keys typed.
	var key := [trip_id, last_stop().id, drive_from, drive_to, drive_back, trips_done.hash()]
	if _states_cache.size() == 2 and _states_cache[0] == key:
		return _states_cache[1]
	var states := {}
	for each in Route.TRIPS:
		var done: bool = trips_done.get(each.id, 0) > 0
		for stop in each.stops:
			if done or (each.id == trip_id and driven_over(Route.feet_at(stop))):
				states[stop.state] = true
	_states_cache = [key, states]
	return states


var _states_cache := []


## How many different numbered (or named) roads you've driven on: every road
## of the trips you've finished, and the ones you've reached on this one.
func roads_driven() -> int:
	return roads_driven_set().size()


## The roads you've driven on, as road name -> true.
func roads_driven_set() -> Dictionary:
	return _passed("roads", func(trip): return Route.road_marks(trip))


## How many of the towns along the roads (data/route_town_marks.json) you've
## passed, on the trips you've finished and so far on this one.
func towns_passed() -> int:
	return _passed("towns", func(trip): return Route.town_marks().get(trip.id, [])).size()


## The souvenirs (Souvenirs.LIST) you've picked up, as id -> true: from the
## places passed on the trips you've finished and so far on this one.
func souvenirs_found() -> Dictionary:
	return _passed("souvenirs", func(trip): return Souvenirs.marks(trip))


var _passed_cache := {}


## The different things in `marks_of` (a trip -> [[feet, thing], ...] in
## order) passed so far, as thing -> true. Remembered until you pass another
## one, as it's asked after every key.
func _passed(kind: String, marks_of: Callable) -> Dictionary:
	var done := Route.TRIPS.filter(func(each): return trips_done.get(each.id, 0) > 0 and each.id != trip_id)
	var marks: Array = marks_of.call(trip())
	# This drive's stretch of road so far: marks lo to hi - 1.
	var start := drive_start_feet()
	var lo := marks.bsearch_custom([mini(start, trip_at), null], func(x, y): return x[0] < y[0])
	var hi := marks.bsearch_custom([maxi(start, trip_at), null], func(x, y): return x[0] <= y[0])
	var key := "%s|%s|%d|%d" % [",".join(done.map(func(each): return each.id)), trip_id, lo, hi]
	var cached: Array = _passed_cache.get(kind, [])
	if not cached.is_empty() and cached[0] == key:
		return cached[1]
	var seen := {}
	for each in done:
		for mark in marks_of.call(each):
			seen[mark[1]] = true
	# The trip you're on counts in full once you've finished it before.
	if trips_done.get(trip_id, 0) > 0:
		lo = 0
		hi = marks.size()
	for i in range(lo, hi):
		seen[marks[i][1]] = true
	_passed_cache[kind] = [key, seen]
	return seen


func trips_completed() -> int:
	var total := 0
	for id in trips_done:
		total += trips_done[id]
	return total


func today_feet() -> int:
	return feet_today if feet_today_day == today() else 0


func owns(id: String) -> bool:
	return owned.has(id) or Catalog.find_any(id).get("free", false)


## What it takes to unlock an item, e.g. "Reach Tulsa, OK" or "Achievement: Legend".
func unlock_hint(id: String) -> String:
	var stop := Route.stop_for(id)
	if not stop.is_empty():
		return "Unlocks in %s" % Route.label(stop)
	var ach := Catalog.achievement_for(id)
	if not ach.is_empty():
		return "Achievement: %s" % ach.name
	var shop := GiftShop.for_paint(id)
	if not shop.is_empty():
		return "From the gift shop on %s ($%d)" % [Route.find_trip(shop.trip).name, shop.price]
	return ""


func equip(slot: String, id: String) -> void:
	if not owns(id) or loadout[slot] == id:
		return
	loadout[slot] = id
	_dirty = true
	loadout_changed.emit()


## Changes one part of the character's look, e.g. set_look("hair", "afro").
func set_look(part: String, value) -> void:
	look[part] = value
	look = Look.cleaned(look)
	_dirty = true
	look_changed.emit()


## Changes one part of the garage's look (Decor.KINDS, "frame" or "spots").
## Says which garage looks have just been earned (`had` is what was earned before).
func _tell_new_decor(had: Array) -> void:
	var now := Decor.earned(trips_completed(), weeks_done.size()).filter(func(key): return not had.has(key))
	if not now.is_empty():
		decor_earned.emit(now)


## Garage looks you've earned but not yet seen in Decorate ("kind:id").
func decor_new() -> Array:
	return Decor.earned(trips_completed(), weeks_done.size()).filter(func(key): return not decor.seen.has(key))


## Marks every look you've earned as seen.
func see_decor() -> void:
	if decor_new().is_empty():
		return
	decor.seen = Decor.earned(trips_completed(), weeks_done.size())
	_dirty = true


func set_decor(part: String, value) -> void:
	decor[part] = value
	decor = Decor.cleaned(decor, Decor.MAX_SPOTS)
	_dirty = true
	decor_changed.emit()


func replace_look(new_look: Dictionary) -> void:
	look = Look.cleaned(new_look)
	_dirty = true
	look_changed.emit()


func equipped(slot: String) -> Dictionary:
	return Catalog.find(slot, loadout[slot])


func speed_multiplier() -> float:
	return Catalog.ENGINE_LEVELS[engine_level].multiplier


## The equipped paint colour; the rainbow paint shifts over time.
func paint_color(time: float) -> Color:
	return Catalog.paint_now(equipped("paint").color, time, Scenery.darkness(Scenery.hour()))


func _unlock(id: String, announce := true) -> void:
	owned[id] = true
	_dirty = true
	var unlocked: Array = _log_day(today()).unlocked
	if id not in unlocked:
		unlocked.append(id)
	# Engines install themselves.
	for level in Catalog.ENGINE_LEVELS.size():
		if Catalog.ENGINE_LEVELS[level].id == id:
			engine_level = maxi(engine_level, level)
			loadout_changed.emit()
	if announce:
		item_unlocked.emit(Catalog.find_any(id))


# --- Achievements -------------------------------------------------------------

func record_pet() -> void:
	stats.pets += 1
	mark_bingo("do:pet")
	_dirty = true
	_check_achievements()


## A name as typed, tidied: no line breaks or control characters, single
## spaces, at most NAME_LENGTH letters. Anything that isn't text is "".
static func clean_name(text) -> String:
	if not text is String:
		return ""
	var typed: String = text
	var out := ""
	for i in typed.length():
		var code := typed.unicode_at(i)
		out += " " if code < 32 or code == 127 else typed[i]
	while "  " in out:
		out = out.replace("  ", " ")
	return out.strip_edges().left(NAME_LENGTH).strip_edges()


func set_buddy_name(text: String) -> void:
	var named := clean_name(text)
	if named != buddy_name:
		buddy_name = named
		_dirty = true
		name_changed.emit("buddy")


func set_your_name(text: String) -> void:
	var named := clean_name(text)
	if named != your_name:
		your_name = named
		_dirty = true
		name_changed.emit("you")


## Names a companion (Catalog.PETS id); "" goes back to its kind's name.
func set_pet_name(pet_id: String, text: String) -> void:
	if Catalog.find("pet", pet_id).get("kind", "") == "":
		return
	var named := clean_name(text)
	if named == pet_names.get(pet_id, ""):
		return
	if named:
		pet_names[pet_id] = named
	else:
		pet_names.erase(pet_id)
	_dirty = true
	name_changed.emit(pet_id)


# --- Friend visits (Friends) ---------------------------------------------------

## This save's friend id, made the first time it's asked for.
func own_friend_id() -> String:
	if friend_id == "":
		friend_id = Friends.new_id()
		_dirty = true
	return friend_id


## Your buddy's visit code, to give to a friend.
func visit_code() -> String:
	own_friend_id()
	return Friends.code(Friends.card_of(self))


## The index in `friends` of the friend with this id, or -1.
func find_friend(id: String) -> int:
	for i in friends.size():
		if friends[i].card.id == id:
			return i
	return -1


## Adds the friend whose visit code is in `text` (or brings their card up to
## date if they're on the list already), and has them come by. Returns
## {friend} or {error}: "none" (no code in it), "damaged", "newer" (from a
## newer version of the game), "own" (your own code).
func add_friend(text) -> Dictionary:
	var card := Friends.read(text)
	if card.has("error"):
		return card
	if card.id == own_friend_id():
		return {error = "own"}
	var at := find_friend(card.id)
	var friend: Dictionary
	if at >= 0:
		friend = friends[at]
		friend.card = card
		friend.code = Friends.code(card)
	else:
		friend = {code = Friends.code(card), card = card, added = today(), visits = 0, last = 0.0}
		friends.append(friend)
		while friends.size() > Friends.MAX_FRIENDS:
			friends.pop_front()
	_dirty = true
	friends_changed.emit()
	friend_visiting.emit(friend)
	return {friend = friend, updated = at >= 0}


func remove_friend(id: String) -> void:
	var at := find_friend(id)
	if at < 0:
		return
	friends.remove_at(at)
	_dirty = true
	friends_changed.emit()


## Has a friend come by now (from the Garage).
func invite_friend(id: String) -> void:
	var at := find_friend(id)
	if at >= 0:
		friend_visiting.emit(friends[at])


## A friend's buddy came to see you.
func record_visit(id: String) -> void:
	var at := find_friend(id)
	if at < 0:
		return
	friends[at].visits += 1
	friends[at].last = Time.get_unix_time_from_system()
	_dirty = true
	friends_changed.emit()


## What to call your buddy: their name, or `unnamed` ("your buddy").
func buddy_called(unnamed := "your buddy") -> String:
	return buddy_name if buddy_name else unnamed


## What to call a companion (one of Catalog.PETS): its name, or its kind's
## ("Road Dog").
func pet_called(pet: Dictionary) -> String:
	return pet_names.get(pet.get("id", ""), pet.get("name", ""))


## A line said to you, with your name in it if your buddy knows it:
## "Good morning!" -> "Good morning, Sam!".
func to_you(line: String) -> String:
	if your_name == "" or line == "":
		return line
	var end := line.length()
	while end > 0 and line[end - 1] in "!?.":
		end -= 1
	if end == 0:
		return line
	return "%s, %s%s" % [line.left(end), your_name, line.substr(end)]


## A fish landed: logs it (the first of a kind gives bonus feet) and says
## whether it's the first of its kind and the biggest yet: {first, record}.
func land_fish(fish_id: String, inches: int) -> Dictionary:
	var fish := Fishing.find(fish_id)
	if fish.is_empty():
		return {first = false, record = false}
	var first := not fish_caught.has(fish_id)
	var had: Dictionary = fish_caught.get(fish_id, {day = today(), times = 0, best = 0})
	var record: bool = not first and inches > had.best
	had.times += 1
	had.best = maxi(had.best, inches)
	fish_caught[fish_id] = had
	_dirty = true
	if first:
		add_feet(Fishing.FIRST_CATCH_FEET)
	fish_landed.emit(fish, inches, first, record)
	_check_achievements()
	return {first = first, record = record}


## Whether a trip's gift shop is open to you: on the trip you're driving, and
## on any trip you've driven before.
func shop_open(trip: String) -> bool:
	return trip == trip_id or trips_done.get(trip, 0) > 0 or trip_runs.any(func(run): return run.trip == trip)


## Why a gift can't be bought, or "" if it can.
func cant_buy(id: String) -> String:
	var item := GiftShop.find(id)
	if item.is_empty():
		return "Not for sale"
	if gifts.has(id):
		return "Bought"
	if not shop_open(item.trip):
		return "Drive %s to visit this shop" % Route.find_trip(item.trip).name
	if road_cash < item.price:
		return "$%d more Road Cash" % (item.price - road_cash)
	return ""


## Buys something from a gift shop: pays for it, and a paint goes in the
## garage. Returns whether it was bought.
func buy_gift(id: String) -> bool:
	if cant_buy(id) != "":
		return false
	var item := GiftShop.find(id)
	road_cash -= item.price
	gifts[id] = today()
	if item.kind == "paint":
		_unlock(id)
	_dirty = true
	gift_bought.emit(item)
	if item.kind == "pennant":
		decor_changed.emit()
	_check_achievements()
	return true


## The trips whose pennants you've bought, in trip order.
func pennants_hung() -> Array:
	var out := []
	for trip in Route.TRIPS:
		if gifts.has("pennant_" + trip.id):
			out.append(trip.id)
	return out


## A wish on a shooting star: the next NightSky.WISH_KEYS keys go twice as
## far. During a meteor shower, it goes in the night sky log.
func make_wish() -> String:
	stats.wishes += 1
	boost_keys += NightSky.WISH_KEYS
	_dirty = true
	var shower := NightSky.shower_on(Scenery.date_now())
	if not shower.is_empty():
		see_sky("shower:" + shower.id)
	var text: String = NightSky.WISHES.pick_random()
	wish_made.emit(text)
	_check_achievements()
	return text


## Back after AWAY_HOURS or more: a letter from your buddy (one a day at most).
func _check_away(now: float) -> void:
	var gap := now - last_active
	var had := last_active
	last_active = now
	if had <= 0.0 or gap < Letters.AWAY_HOURS * 3600.0:
		return
	if not letters.is_empty() and letters[-1].day == today():
		return
	write_letter(gap / 3600.0)


## Writes your buddy's letter about where they are, after `hours` away.
func write_letter(hours: float) -> Dictionary:
	var stop := current_stop()
	var next := next_stop()
	var date := Scenery.date_now()
	var pet := equipped("pet")
	var context := {you = your_name if your_name else "you", buddy = buddy_called("your buddy"),
			place = stop.name, sight = stop.get("sight", ""), water = Fishing.water(stop.region),
			weather = Scenery.weather(stop.region, Scenery.hour(), date), season = Scenery.season(date.month), hours = hours,
			pet = pet_called(pet) if pet.get("kind", "") != "" else "",
			next_place = next.name if next.id != stop.id else "", next_miles = feet_to(next) / Route.FEET_PER_MILE,
			holiday = Scenery.holiday_greeting(date)}
	var letter := {day = today(), place = Route.label(stop), text = Letters.write(context, hash("%s %s %d" % [today(), stop.id, letters.size()])),
			read = false}
	letters.append(letter)
	if letters.size() > Letters.KEPT:
		letters = letters.slice(letters.size() - Letters.KEPT)
	_dirty = true
	letter_arrived.emit(letter)
	return letter


func unread_letters() -> int:
	return letters.filter(func(letter): return not letter.read).size()


func read_letters() -> void:
	if unread_letters() == 0:
		return
	for letter in letters:
		letter.read = true
	_dirty = true
	letters_read.emit()


## The days in a save's trip log and trip runs, for its first day.
static func trip_log_days(data: Dictionary) -> Array:
	var days := []
	if data.get("trip_log") is Dictionary:
		days.append_array((data.trip_log as Dictionary).keys())
	if data.get("trip_runs") is Array:
		for run in data.trip_runs:
			if run is Dictionary and str(run.get("began", "")) != "":
				days.append(str(run.began))
	return days


## Your buddy's birthday present, once a year on the day: bonus feet. Returns
## the feet given (0 if it's not the day, or they've had it).
func birthday_present() -> int:
	var date := Scenery.date_now()
	if not Scenery.is_birthday(date) or birthday_year == int(date.year):
		return 0
	birthday_year = int(date.year)
	_dirty = true
	add_feet(BIRTHDAY_FEET)
	return BIRTHDAY_FEET


## Counts keys towards the next mishap, and starts one when it's due (if
## they're on, nothing else is going on, and there haven't been too many
## today).
func _mishap_keys(count: int) -> void:
	_keys_to_mishap -= count
	if _keys_to_mishap > 0:
		return
	_keys_to_mishap = _mishap_rng.randi_range(Mishaps.GAP.x, Mishaps.GAP.y)
	if not settings.get("mishaps", true) or not road_has("mishaps") or not challenge.is_empty() or road_works > 0:
		return
	if _log_day(today()).get("mishaps", 0) >= Mishaps.MAX_PER_DAY:
		return
	start_mishap(Mishaps.pick(loadout.vehicle, _mishap_rng).get("id", ""))


## Something goes wrong with the ride (a Mishaps id). True if it did.
func start_mishap(id: String) -> bool:
	var kind := Mishaps.find(id)
	if kind.is_empty() or not mishap.is_empty():
		return false
	mishap = {id = id, left = Mishaps.FIX_KEYS, held = 0, day = today()}
	var entry := _log_day(today())
	entry.mishaps = entry.get("mishaps", 0) + 1
	_dirty = true
	mishap_started.emit(kind)
	return true


## Work on the mishap: `keys` typed (or their worth in clicks). Fixes it
## when there's no work left.
func work_on_mishap(keys: int) -> void:
	if mishap.is_empty() or keys <= 0:
		return
	mishap.left = maxi(0, int(mishap.left) - keys)
	_dirty = true
	if mishap.left == 0:
		_fix_mishap()


## How far along the repair is, 0 to 1.
func mishap_progress() -> float:
	if mishap.is_empty():
		return 0.0
	return 1.0 - float(mishap.left) / Mishaps.FIX_KEYS


func _fix_mishap() -> void:
	var kind := Mishaps.find(mishap.id)
	var feet_back: int = int(mishap.held) + Mishaps.BONUS_FEET
	fixes[mishap.id] = fixes.get(mishap.id, 0) + 1
	mishap = {}
	_dirty = true
	add_feet(feet_back)
	mishap_fixed.emit(kind, feet_back)
	_check_achievements()


## A licence plate spotted on a passing car: the first of a place goes on the
## board, with bonus feet. Returns whether it was new.
func spot_plate(code: String) -> bool:
	var plate := Plates.find(code)
	if plate.is_empty():
		return false
	var first := not plates.has(code)
	var had: Dictionary = plates.get(code, {day = today(), times = 0})
	had.times += 1
	plates[code] = had
	_dirty = true
	if first:
		add_feet(Plates.FIRST_PLATE_FEET)
	plate_spotted.emit(plate, first)
	_check_achievements()
	return first


## An answer to the state line quiz (StateQuiz): a right one wins feet (more
## on a streak) and returns them; a wrong one ends the streak.
func answer_quiz(right: bool) -> int:
	_dirty = true
	if not right:
		stats.quiz_streak = 0
		return 0
	var amount := int(StateQuiz.reward_keys(stats.quiz_streak) * stride())
	stats.quiz_right += 1
	stats.quiz_streak += 1
	stats.quiz_best = maxi(stats.quiz_best, stats.quiz_streak)
	add_feet(amount)
	mark_bingo("do:quiz")
	_check_achievements()
	return amount


## Buys a knick-knack at a yard sale, at the stop you're near. False if you
## have it already, it's not a real one, or you're short of Road Cash.
func buy_trinket(id: String) -> bool:
	var trinket := YardSale.find(id)
	if trinket.is_empty() or trinkets.has(id) or road_cash < trinket.price:
		return false
	road_cash -= trinket.price
	var stop := current_stop()
	trinkets[id] = {day = today(), place = "%s, %s" % [stop.name, stop.state], price = trinket.price}
	_dirty = true
	trinket_bought.emit(trinket)
	mark_bingo("do:sale")
	_check_achievements()
	return true


## A game of I Spy won (ISpy): bonus feet. Returns them.
func win_ispy() -> int:
	var amount := int(ISpy.WIN_KEYS * stride())
	stats.ispy += 1
	_dirty = true
	add_feet(amount)
	mark_bingo("do:ispy")
	_check_achievements()
	return amount


## A firefly caught in the jar (FireflyJar).
func catch_firefly() -> void:
	stats.fireflies += 1
	_dirty = true
	_check_achievements()


## A stray kite caught blowing by: yours if it's new, and feet either way.
## Returns the feet.
func catch_stray(id: String) -> int:
	if Kites.find(id).is_empty():
		return 0
	var new := not kites.has(id)
	stats.strays += 1
	if new:
		var stop := current_stop()
		kites[id] = {day = today(), place = "%s, %s" % [stop.name, stop.state]}
	var amount := int((Kites.STRAY_KEYS if new else Kites.SPARE_KEYS) * stride())
	add_feet(amount)
	_dirty = true
	kite_caught.emit(id, new)
	_check_achievements()
	return amount


## A shell picked up on the beach: in the shell box, and feet (more for a
## kind you haven't found before). Returns the feet.
func pick_shell(id: String) -> int:
	if not Seashells.SHELLS.has(id):
		return 0
	var new := not shell_box.has(id)
	stats.shells += 1
	if new:
		var stop := current_stop()
		shell_box[id] = {day = today(), place = "%s, %s" % [stop.name, stop.state], times = 1}
	else:
		shell_box[id].times += 1
	var amount := int((Seashells.NEW_KEYS if new else Seashells.SPARE_KEYS) * stride())
	add_feet(amount)
	_dirty = true
	shell_found.emit(id, new)
	mark_bingo("do:shell")
	_check_achievements()
	return amount


## A loop-the-loop with the kite.
func kite_trick() -> void:
	stats.kite_tricks += 1
	_dirty = true
	mark_bingo("do:kite")
	_check_achievements()


## Picks the kite to fly. False if you don't have it.
func choose_kite(id: String) -> bool:
	if not kites.has(id):
		return false
	kite = id
	_dirty = true
	kite_chosen.emit(id)
	return true


## A full jar of fireflies let go: feet for it. Returns the feet.
func release_jar() -> int:
	stats.jars += 1
	var amount := int(FireflyJar.RELEASE_KEYS * stride())
	add_feet(amount)
	_dirty = true
	_check_achievements()
	return amount


## A marshmallow roasted at camp (Marshmallows), at `stage`: "raw",
## "golden", "toasty" or "burnt". A golden one makes a s'more and some feet,
## and keeps a streak going. Returns the feet.
func roast_marshmallow(stage: String) -> int:
	if stage not in Marshmallows.SAY:
		return 0
	stats.marshmallows += 1
	var amount := 0
	if stage == "golden":
		stats.smores += 1
		stats.roast_streak += 1
		stats.roast_best = maxi(stats.roast_best, stats.roast_streak)
		amount = int(Marshmallows.SMORE_KEYS * stride())
		add_feet(amount)
	else:
		stats.roast_streak = 0
		if stage == "burnt":
			stats.burnt += 1
	_dirty = true
	_check_achievements()
	return amount


## The pot of gold at the end of a rainbow (Rainbows): `kind` is "rainbow",
## "double" or "moonbow", `key` which rainbow it is. Returns the Road Cash,
## or 0 if this one's pot has been found already.
func find_pot(kind: String, key: String) -> int:
	if key == rainbow_key or not Rainbows.GOLD.has(kind):
		return 0
	rainbow_key = key
	var cash: int = Rainbows.GOLD[kind]
	road_cash += cash
	stats.rainbows += 1
	if kind == "double":
		stats.doubles += 1
	elif kind == "moonbow":
		stats.moonbows += 1
	_dirty = true
	_check_achievements()
	return cash


## A shape spotted in the clouds: in the log, and feet the first time.
## Returns the feet.
func spot_cloud(id: String) -> int:
	if not Clouds.SHAPES.has(id):
		return 0
	var amount := 0
	if cloud_shapes.has(id):
		cloud_shapes[id].times += 1
	else:
		var stop := current_stop()
		cloud_shapes[id] = {day = today(), place = "%s, %s" % [stop.name, stop.state], times = 1}
		amount = int(Clouds.SPOT_KEYS * stride())
		add_feet(amount)
	_dirty = true
	cloud_spotted.emit(id)
	mark_bingo("do:cloud")
	_check_achievements()
	return amount


## Pays for a drive-in ticket (DriveIn). False if you're short of Road Cash.
func buy_ticket() -> bool:
	if road_cash < DriveIn.TICKET_CASH:
		return false
	road_cash -= DriveIn.TICKET_CASH
	_dirty = true
	return true


## A film watched to the end: its ticket stub, and feet the first time.
## Returns the feet.
func see_film(id: String) -> int:
	var film := DriveIn.find(id)
	if film.is_empty():
		return 0
	var amount := 0
	if stubs.has(id):
		stubs[id].times += 1
	else:
		var stop := current_stop()
		stubs[id] = {day = today(), place = "%s, %s" % [stop.name, stop.state], times = 1}
		amount = int(DriveIn.NEW_FILM_KEYS * stride())
		add_feet(amount)
	_dirty = true
	film_seen.emit(film)
	_check_achievements()
	return amount


## Road dust from `amount` feet of driving (CarWash). Counts each time it
## gets all the way to filthy.
func _get_dirty(amount: int) -> void:
	if dirt >= 1.0 or not settings.stands or not road_has("car_washes"):  # no car washes, so no dirt
		return
	dirt = minf(1.0, dirt + CarWash.dirt_for(amount, current_stop().region))
	if dirt >= 1.0:
		stats.filthy += 1
		_check_achievements()


## Rain or water rinsing the dust off, down to `floor`.
func rinse(amount: float, floor := 0.0) -> void:
	if dirt > floor:
		dirt = maxf(floor, dirt - amount)
		_dirty = true


## A car wash (CarWash): pays WASH_CASH Road Cash and cleans you up, with
## double distance for a bit, more the dirtier you were. Returns the boost
## keys, or -1 if you're short of Road Cash.
func wash() -> int:
	if road_cash < CarWash.WASH_CASH:
		return -1
	road_cash -= CarWash.WASH_CASH
	var keys := CarWash.shine_keys(dirt)
	boost_keys += keys
	dirt = 0.0
	stats.washes += 1
	_dirty = true
	mark_bingo("do:wash")
	_check_achievements()
	return keys


## A care package from a banner plane, caught (BannerPlanes): `kind` is
## "feet", "cash" or "boost". Returns how much was in it.
func open_package(kind: String) -> int:
	var amount := 0
	match kind:
		"feet":
			amount = int(BannerPlanes.PACKAGE_KEYS * stride())
			add_feet(amount)
		"cash":
			amount = BannerPlanes.PACKAGE_CASH
			road_cash += amount
		"boost":
			amount = BannerPlanes.BOOST_KEYS
			boost_keys += amount
		_:
			return 0
	stats.packages += 1
	_dirty = true
	mark_bingo("do:package")
	_check_achievements()
	return amount


## Gives a hitchhiker a lift to the next stop. False if someone's riding
## already, or there's no such person.
func pick_up(id: String) -> bool:
	var person := Hitchhikers.find(id)
	if person.is_empty() or not rider.is_empty():
		return false
	rider = {id = id, from = current_stop().name, day = today()}
	_dirty = true
	rider_picked.emit(person)
	mark_bingo("do:rider")
	return true


## Drops the hitchhiker off at a stop reached: they sign the Guestbook and
## leave bonus feet as thanks.
func drop_rider(stop: Dictionary) -> void:
	if rider.is_empty():
		return
	var person := Hitchhikers.find(rider.id)
	var from: String = rider.from
	rider = {}
	_dirty = true
	if person.is_empty():
		return
	var had: Dictionary = guests.get(person.id, {day = today(), times = 0})
	had.times += 1
	had.from = from
	had.to = stop.get("name", "")
	guests[person.id] = had
	var feet := int(Hitchhikers.THANKS_KEYS * stride())
	add_feet(feet)
	rider_dropped.emit(person, stop, feet)
	_check_achievements()


## Today's road bingo card, made the first time it's asked for each day for
## the road ahead: the stop before this one and the next few.
func bingo_card() -> Dictionary:
	var day := today()
	if bingo.get("day", "") == day and bingo.get("card", []).size() == Bingo.SIZE * Bingo.SIZE:
		return bingo
	var stops: Array = trip().stops
	var here: String = current_stop().id
	var at := 0
	for i in stops.size():
		if stops[i].id == here:
			at = i
	var regions := []
	var states := []
	for stop in stops.slice(maxi(0, at - 1), at + 5):
		if stop.region not in regions:
			regions.append(stop.region)
		if stop.state not in states:
			states.append(stop.state)
	var card := Bingo.make_card(hash(day + " " + trip_id), regions, states, settings.get("traffic", true),
			settings.get("mishaps", true))
	bingo = {day = day, card = card, marked = card.map(func(id): return id == "free")}
	_dirty = true
	return bingo


## Marks a square on today's bingo card, if it's there and not marked yet,
## paying out any lines it finishes (and the whole card). True if marked.
func mark_bingo(id: String) -> bool:
	if not road_has("bingo"):
		return false
	var card := bingo_card()
	var i: int = card.card.find(id)
	if i < 0 or card.marked[i]:
		return false
	var before := Bingo.lines_done(card.marked).size()
	card.marked[i] = true
	_dirty = true
	bingo_marked.emit(id)
	var lines := Bingo.lines_done(card.marked).size() - before
	var blackout: bool = card.marked.all(func(m): return m)
	if lines > 0:
		var feet := lines * int(Bingo.LINE_KEYS * stride())
		if blackout:
			feet += int(Bingo.BLACKOUT_KEYS * stride())
			stats.blackouts += 1
		stats.bingos += lines
		add_feet(feet)
		bingo_won.emit(lines, feet, blackout)
		_check_achievements()
	return true


## An animal clicked by the road: logged in the field guide, with bonus
## feet by its rarity (Wildlife.FEET). True if it's new.
func see_critter(id: String) -> bool:
	var kind := Wildlife.find(id)
	if kind.is_empty() or critters.has(id):
		return false
	critters[id] = today()
	_dirty = true
	add_feet(Wildlife.FEET[kind.rarity])
	critter_seen.emit(kind)
	_check_achievements()
	return true


## Something seen in the night sky (NightSky.sky_entries()); true if it's
## new to the log.
func see_sky(entry: String) -> bool:
	if sky_log.has(entry) or entry not in NightSky.sky_entries():
		return false
	sky_log[entry] = today()
	_dirty = true
	sky_seen.emit(entry)
	_check_achievements()
	return true


func record_throw() -> void:
	stats.throws += 1
	_dirty = true
	_check_achievements()


func stat_value(stat: String) -> int:
	match stat:
		"total_keys":
			return total_keys
		"best_day":
			return best_day()
		"streak":
			return streak()
		"max_combo":
			return stats.max_combo
		"throws":
			return stats.throws
		"pets":
			return stats.pets
		"roadside":
			return stats.roadside
		"challenges":
			return stats.challenges
		"goal_streak":
			return goal_streak()
		"weeks":
			return weeks_done.size()
		var other when other.begins_with("weeks_"):
			return Weekly.done_in(other.trim_prefix("weeks_"), weeks_done)
		"items_owned":
			return owned.keys().filter(func(id): return not id.begins_with("engine_")).size()
		"trips":
			return trips_completed()
		"states":
			return states_seen().size()
		"passport_pages":
			return Route.passport_full_pages(states_seen())
		"roads":
			return roads_driven()
		"towns":
			return towns_passed()
		"souvenirs":
			return souvenirs_found().size()
		"fish":
			return fish_caught.size()
		"gifts":
			return gifts.size()
		"plates":
			return plates.size()
		"critters":
			return critters.size()
		"guests":
			return guests.size()
		"packages":
			return stats.packages
		"washes":
			return stats.washes
		"rainbows":
			return stats.rainbows
		"smores":
			return stats.smores
		"fireflies":
			return stats.fireflies
		"strays":
			return stats.strays
		"shells":
			return stats.shells
		"shell_kinds":
			return shell_box.size()
		"junonia":
			return 1 if shell_box.has("junonia") else 0
		"kite_tricks":
			return stats.kite_tricks
		"kites":
			return kites.size()
		"jars":
			return stats.jars
		"burnt":
			return stats.burnt
		"roast_best":
			return stats.roast_best
		"doubles":
			return stats.doubles
		"moonbows":
			return stats.moonbows
		"filthy":
			return stats.filthy
		"ispy":
			return stats.ispy
		"trinkets":
			return trinkets.size()
		"stubs":
			return stubs.size()
		"clouds":
			return cloud_shapes.size()
		"quiz_right":
			return stats.quiz_right
		"quiz_best":
			return stats.quiz_best
		"bingos":
			return stats.bingos
		"blackouts":
			return stats.blackouts
		"legends":
			return Wildlife.legends().filter(func(kind): return critters.has(kind.id)).size()
		"fixes":
			var total := 0
			for id in fixes:
				total += fixes[id]
			return total
		"fix_kinds":
			return fixes.size()
		"wishes":
			return stats.wishes
		"sky":
			return sky_log.size()
		"trips_seen":
			return Route.TRIPS.filter(func(t): return trips_done.get(t.id, 0) > 0).size()
		var other when other.begins_with("drove_"):
			return trips_done.get(other.trim_prefix("drove_"), 0)
		"vehicles_owned":
			if _vehicles_cache.x != owned.size():
				_vehicles_cache = Vector2i(owned.size(), Catalog.VEHICLES.filter(func(v): return owns(v.id)).size())
			return _vehicles_cache.y
	return 0


## [owned.size(), vehicles owned then] for the Full Garage award.
var _vehicles_cache := Vector2i(-1, 0)


func _check_achievements() -> void:
	# Rewards can complete other achievements (e.g. Collector), so repeat until stable.
	var changed := true
	while changed:
		changed = false
		# Some stats are asked by several achievements: work each out once.
		var values := {}
		for ach in Catalog.ACHIEVEMENTS:
			if achievements.has(ach.id):
				continue
			if not values.has(ach.stat):
				values[ach.stat] = stat_value(ach.stat)
			if values[ach.stat] < Catalog.goal_of(ach):
				continue
			achievements[ach.id] = true
			_dirty = true
			changed = true
			if ach.has("item"):
				_unlock(ach.item)
			achievement_unlocked.emit(ach)
			if ach.has("feet"):
				add_feet(ach.feet)


# --- Settings & saving ----------------------------------------------------------

## What the update check heard: `version` is the latest release.
func note_update(version: String) -> void:
	update_checked = today()
	update_latest = version
	_dirty = true


## The settings as a new player starts with them: `keys`, or all of them.
func default_settings(keys: Array = []) -> Dictionary:
	var fresh: Dictionary = _DEFAULT_SETTINGS.duplicate()
	if keys.is_empty():
		return fresh
	var some := {}
	for key in keys:
		some[key] = fresh[key]
	return some


## A focus session (see Breaks) ran its course.
func focus_session_done() -> void:
	focusing = false
	stats.focus_sessions += 1
	_dirty = true


func set_setting(key: String, value) -> void:
	settings[key] = value
	if key == "challenges" and not value:
		challenge = {}  # the one on now is called off, neither won nor lost
	if key == "stands" and not value:
		dirt = 0.0  # no car washes to get it off
	if key in ["high_contrast", "colour_blind"]:
		UiTheme.apply_palette(settings.high_contrast, settings.colour_blind)
	if key == "language":
		Lang.apply(value)
	_dirty = true
	settings_changed.emit()


func save_game() -> void:
	if _save_locked:
		return
	var data := {
		feet = feet,
		trip_id = trip_id,
		trip_at = trip_at,
		trip_miles = trip().stops.map(func(stop): return stop.miles),
		next_trip_id = next_trip_id,
		drive_from = drive_from,
		drive_to = drive_to,
		next_from = next_from,
		next_to = next_to,
		drive_back = drive_back,
		next_back = next_back,
		trip_began = trip_began,
		trips_done = trips_done,
		feet_today = feet_today,
		feet_today_day = feet_today_day,
		total_keys = total_keys,
		owned = owned.keys(),
		loadout = loadout,
		look = look,
		decor = decor,
		engine_level = engine_level,
		history = history,
		ghost_days = ghost_days,
		achievements = achievements.keys(),
		stats = stats,
		settings = settings,
		last_bonus_day = last_bonus_day,
		boost_keys = boost_keys,
		mouse_day = mouse_day,
		mouse_steps_today = mouse_steps_today,
		goal_days = goal_days.keys(),
		weeks_done = weeks_done.keys(),
		postcards = postcards,
		trip_log = trip_log,
		trip_runs = trip_runs,
		trip_run = trip_run,
		photos = photos,
		companion_feet = companion_feet,
		bowl_feet = bowl_feet,
		review_told = review_told,
		new_year_cheered = new_year_cheered,
		dishes = dishes,
		fish_caught = fish_caught,
		road_cash = road_cash,
		dirt = dirt,
		cash_feet = cash_feet,
		gifts = gifts,
		plates = plates,
		critters = critters,
		bingo = bingo,
		rider = rider,
		guests = guests,
		trinkets = trinkets,
		stubs = stubs,
		cloud_shapes = cloud_shapes,
		kites = kites,
		shell_box = shell_box,
		kite = kite,
		rainbow_key = rainbow_key,
		mishap = mishap,
		first_day = first_day,
		letters = letters,
		last_active = last_active,
		birthday_year = birthday_year,
		fixes = fixes,
		sky_log = sky_log,
		buddy_name = buddy_name,
		your_name = your_name,
		pet_names = pet_names,
		friend_id = friend_id,
		friends = friends.map(func(friend): return {code = friend.code, added = friend.added, visits = friend.visits,
				last = friend.last}),
		months = months,
		typing = typing,
		update_checked = update_checked,
		update_latest = update_latest,
		update_told = update_told,
		window_position = _position_data(),
	}
	if _write_safely(JSON.stringify(data, "\t")):
		_dirty = false
	_autosave_timer = 0.0


## Copies the game, saved just now, to `path`: to keep or to take to another
## computer. A path ending in .zip also packs in the scrapbook's photos (as
## photos/<name>), since they live in this computer's Pictures folder; any
## other path gets the save alone. False if it couldn't be written.
func export_save(path: String) -> bool:
	save_game()
	var text := FileAccess.get_file_as_string(save_path)
	if text.is_empty():
		return false
	if path.get_extension().to_lower() == "zip":
		return _export_zip(path, text)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(text)
	file.close()
	return not _read_save(path).is_empty()


func _export_zip(path: String, text: String) -> bool:
	var zip := ZIPPacker.new()
	if zip.open(path) != OK:
		return false
	zip.start_file(SAVE_IN_ZIP)
	zip.write_file(text.to_utf8_buffer())
	zip.close_file()
	var packed := {}
	for photo in photos:
		var name := str(photo.file).get_file()
		if packed.has(name) or not FileAccess.file_exists(photo.file):
			continue
		packed[name] = true
		zip.start_file(PHOTOS_IN_ZIP + name)
		zip.write_file(FileAccess.get_file_as_bytes(photo.file))
		zip.close_file()
	zip.close()
	return not _read_save(path).is_empty()


## What the save at `path` (a .json save or an exported .zip) holds, to show
## before loading it: {trip, miles, keys, day (the last day typed), photos
## (how many come with it)}, or {} if it isn't a Desktop Buddy save.
func describe_save(path: String) -> Dictionary:
	var data := _read_save(path)
	if not data.has("total_keys"):
		return {}
	var days: Array = (data.get("history", {}) as Dictionary).keys() if data.get("history") is Dictionary else []
	days.sort()
	return {trip = Route.find_trip(str(data.get("trip_id", Route.TRIPS[0].id))).name,
			miles = int(data.get("feet", 0)) / Route.FEET_PER_MILE, keys = int(data.get("total_keys", 0)),
			day = str(days[-1]) if not days.is_empty() else "", photos = _zip_photos(path).size()}


## Puts the save at `path` in place of this one, which is kept as
## save.json.before-import. Photos packed in a .zip are unpacked into
## `photo_folder` (this computer's Pictures folder unless given), next to any
## already there, and the save is pointed at them. From then on nothing is
## saved, so the game must be restarted to load it. Returns "" if it worked,
## or why it didn't.
func import_save(path: String, photo_folder := "") -> String:
	if describe_save(path).is_empty():
		return "That file isn't a Desktop Buddy save."
	if ProjectSettings.globalize_path(path) == ProjectSettings.globalize_path(save_path):
		return "That's the save you're already using."
	var data := _read_save(path)
	var moved := _unpack_photos(path, photo_folder if photo_folder else Photo.folder())
	if not moved.is_empty() and data.get("photos") is Array:
		for photo in data.photos:
			if photo is Dictionary and moved.has(str(photo.get("file", "")).get_file()):
				photo.file = moved[str(photo.file).get_file()]
	save_game()
	if FileAccess.file_exists(save_path):
		DirAccess.open(save_path.get_base_dir()).copy(save_path, save_path + ".before-import")
	# Full precision so big counts come through exactly.
	if not _write_safely(JSON.stringify(data, "\t", true, true)):
		return "Couldn't copy the save into place."
	_save_locked = true
	_dirty = false
	return ""


## The photos packed in the .zip at `path` (their file names), or [] if it
## isn't a zip.
func _zip_photos(path: String) -> Array:
	var zip := ZIPReader.new()
	if not FileAccess.file_exists(path) or zip.open(path) != OK:
		return []
	var names := []
	for entry in zip.get_files():
		if entry.begins_with(PHOTOS_IN_ZIP) and entry.get_file().get_extension().to_lower() == "png":
			names.append(entry.get_file())
	zip.close()
	return names


## Copies the photos packed in the .zip at `path` into `folder`. A photo
## already there with the same name and the same picture is left as it is;
## one with the same name but a different picture gets a new name. Returns
## {name in the zip: where it is now}.
func _unpack_photos(path: String, folder: String) -> Dictionary:
	var names := _zip_photos(path)
	if names.is_empty():
		return {}
	var zip := ZIPReader.new()
	zip.open(path)
	DirAccess.make_dir_recursive_absolute(folder)
	var moved := {}
	for name in names:
		var bytes := zip.read_file(PHOTOS_IN_ZIP + name)
		var target := folder.path_join(name)
		var copy := 2
		while FileAccess.file_exists(target) and FileAccess.get_file_as_bytes(target) != bytes:
			target = folder.path_join("%s (%d).%s" % [name.get_basename(), copy, name.get_extension()])
			copy += 1
		if not FileAccess.file_exists(target):
			var file := FileAccess.open(target, FileAccess.WRITE)
			if file == null:
				continue
			file.store_buffer(bytes)
			file.close()
		moved[name] = target
	zip.close()
	return moved


## Writes the save to a temporary file, keeps the current save (if it's good)
## as the backup, then puts the new one in its place.
func _write_safely(text: String) -> bool:
	var temp := save_path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		push_error("Could not save game: %s" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(text)
	file.close()
	if _read_save(temp).is_empty():
		push_error("Could not save game: the new save didn't read back.")
		return false
	var dir := DirAccess.open(save_path.get_base_dir())
	if not _read_save(save_path).is_empty():
		dir.copy(save_path, save_path + ".bak")
	if FileAccess.file_exists(save_path):
		dir.remove(save_path)
	var error := dir.rename(temp, save_path)
	if error != OK:
		push_error("Could not save game: %s" % error_string(error))
		return false
	return true


## The save at `path` as a dictionary, or {} if it's missing or damaged.
func _read_save(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var text := ""
	if path.get_extension().to_lower() == "zip":
		var zip := ZIPReader.new()
		if zip.open(path) != OK:
			return {}
		if zip.file_exists(SAVE_IN_ZIP):
			text = zip.read_file(SAVE_IN_ZIP).get_string_from_utf8()
		zip.close()
	else:
		text = FileAccess.get_file_as_string(path)
	var data = JSON.parse_string(text)
	return data if data is Dictionary else {}


## Where you are on which trip. Saves from before trips were kept had only
## the total distance, over Route 66 then the Pacific Coast Highway, again
## and again: work out the same place from that.
func _load_trip(data: Dictionary) -> void:
	if data.has("trip_id"):
		trip_id = Route.find_trip(str(data.trip_id)).id
		# Put you at the same place between the same two stops if their
		# miles have changed since the save was made.
		var old_miles = data.get("trip_miles", Route.MILES_BEFORE_ROADS.get(trip_id, []))
		var current: Array = trip().stops.map(func(stop): return stop.miles)
		if old_miles is Array:
			old_miles = old_miles.map(func(miles): return int(miles))
		if old_miles is Array and not old_miles.is_empty() and old_miles != current:
			trip_at = Route.remap_feet(trip(), int(data.get("trip_at", 0)), old_miles)
		else:
			trip_at = clampi(int(data.get("trip_at", 0)), 0, Route.trip_feet(trip()) - 1)
		next_trip_id = str(data.get("next_trip_id", ""))
		drive_from = str(data.get("drive_from", ""))
		drive_to = str(data.get("drive_to", ""))
		drive_back = bool(data.get("drive_back", false))
		if _stop_on(trip(), drive_from).is_empty():
			drive_from = ""
		if _stop_on(trip(), drive_to).is_empty() or (drive_end_feet() <= drive_start_feet()) != drive_back:
			drive_to = ""
		var span := drive_span()
		trip_at = clampi(trip_at, span[0] + (1 if drive_back else 0), span[1] - (0 if drive_back else 1))
		next_from = str(data.get("next_from", ""))
		next_to = str(data.get("next_to", ""))
		next_back = bool(data.get("next_back", false))
		trip_began = str(data.get("trip_began", ""))
		var done = data.get("trips_done", {})
		if done is Dictionary:
			for id in done:
				trips_done[str(id)] = int(done[id])
		return
	var order := ["route66", "pacific"]
	var cycle := 0
	for id in order:
		cycle += Route.trip_feet(Route.find_trip(id))
	var rounds := feet / cycle
	var left := feet % cycle
	for id in order:
		trips_done[id] = rounds
	for id in order:
		var length := Route.trip_feet(Route.find_trip(id))
		if left < length:
			trip_id = id
			trip_at = left
			break
		left -= length
		trips_done[id] += 1
	for id in trips_done.keys():
		if trips_done[id] == 0:
			trips_done.erase(id)


func load_game() -> void:
	var data := _read_save(save_path)
	if data.is_empty() and FileAccess.file_exists(save_path):
		# Damaged: keep it aside so it isn't saved over, then try the backups.
		var aside := "%s.damaged-%d" % [save_path, int(Time.get_unix_time_from_system())]
		DirAccess.open(save_path.get_base_dir()).copy(save_path, aside)
		push_error("Save file is damaged (kept as %s); loading the backup." % aside)
	if data.is_empty():
		# A save that was written but not yet moved into place, then the backup.
		for spare in [save_path + ".tmp", save_path + ".bak"]:
			data = _read_save(spare)
			if not data.is_empty():
				recovered_from_backup = FileAccess.file_exists(save_path)
				break
	if data.is_empty():
		return

	total_keys = int(data.get("total_keys", 0))
	for id in data.get("owned", []):
		owned[id] = true
	feet = int(data.get("feet", 0))
	feet_today = int(data.get("feet_today", 0))
	feet_today_day = str(data.get("feet_today_day", ""))
	for id in data.get("achievements", []):
		achievements[id] = true
	engine_level = clampi(int(data.get("engine_level", 0)), 0, Catalog.ENGINE_LEVELS.size() - 1)
	last_bonus_day = str(data.get("last_bonus_day", ""))
	boost_keys = maxi(0, int(data.get("boost_keys", 0)))
	mouse_day = str(data.get("mouse_day", ""))
	mouse_steps_today = maxi(0, int(data.get("mouse_steps_today", 0)))
	update_checked = str(data.get("update_checked", ""))
	update_latest = str(data.get("update_latest", ""))
	update_told = str(data.get("update_told", ""))
	var saved_postcards = data.get("postcards", {})
	if saved_postcards is Dictionary:
		for id in saved_postcards:
			postcards[str(id)] = str(saved_postcards[id])
	var saved_position = data.get("window_position")
	if saved_position is Array and saved_position.size() == 2:
		window_position = Vector2(saved_position[0], saved_position[1])

	# JSON numbers load as floats; keep only recent days.
	var oldest := shift_day(today(), -HISTORY_DAYS)
	var saved_history: Dictionary = data.get("history", {})
	for day in saved_history:
		if day >= oldest:
			history[day] = int(saved_history[day])
	first_day = str(data.get("first_day", ""))
	if first_day.length() != 10:
		# Older saves: the earliest day there's a record of.
		first_day = ""
		for day in saved_history.keys() + trip_log_days(data):
			if str(day).length() == 10 and (first_day == "" or str(day) < first_day):
				first_day = str(day)
	Scenery.birthday = first_day
	last_active = float(data.get("last_active", 0.0))
	var saved_letters = data.get("letters", [])
	if saved_letters is Array:
		for letter in saved_letters:
			if letter is Dictionary and str(letter.get("text", "")) != "":
				letters.append({day = str(letter.get("day", "")), place = str(letter.get("place", "")),
						text = str(letter.text), read = bool(letter.get("read", true))})
	birthday_year = int(data.get("birthday_year", 0))

	var saved_typing = data.get("typing", {})
	if saved_typing is Dictionary:
		for day in saved_typing:
			var entry = saved_typing[day]
			if str(day) >= oldest and entry is Dictionary:
				typing[str(day)] = {keys = int(entry.get("keys", 0)), secs = float(entry.get("secs", 0.0)),
						best = int(entry.get("best", 0))}

	var saved_log = data.get("trip_log", {})
	if saved_log is Dictionary:
		for day in saved_log:
			var entry = saved_log[day]
			if day >= oldest and entry is Dictionary:
				var strings := func(key: String) -> Array:
					var list = entry.get(key, [])
					return Array(list).map(func(item): return str(item)) if list is Array else []
				var rides := {}
				var saved_rides = entry.get("vehicles", {})
				if saved_rides is Dictionary:
					for id in saved_rides:
						rides[str(id)] = int(saved_rides[id])
				trip_log[day] = {start = int(entry.get("start", 0)), end = int(entry.get("end", 0)),
						stops = strings.call("stops"), from_stop = str(entry.get("from_stop", "")),
						from_at = int(entry.get("from_at", 0)), to_stop = str(entry.get("to_stop", "")),
						to_at = int(entry.get("to_at", 0)), to_trip = str(entry.get("to_trip", "")), vehicles = rides,
						unlocked = strings.call("unlocked"), events = strings.call("events"), weather = strings.call("weather"),
						souvenirs = strings.call("souvenirs")}

	var saved_photos = data.get("photos", [])
	if saved_photos is Array:
		for photo in saved_photos:
			if photo is Dictionary and str(photo.get("file", "")) != "":
				photos.append({file = str(photo.file), day = str(photo.get("day", "")), time = str(photo.get("time", "")),
						trip = str(photo.get("trip", "")), place = str(photo.get("place", "")),
						caption = str(photo.get("caption", "")).left(CAPTION_LENGTH)})
	var saved_runs = data.get("trip_runs", [])
	if saved_runs is Array:
		for run in saved_runs:
			if run is Dictionary and Route.find_trip(str(run.get("trip", ""))).id == str(run.get("trip", "")):
				trip_runs.append(_load_run(run))
	var saved_run = data.get("trip_run", {})
	if saved_run is Dictionary:
		var counts := func(key: String) -> Dictionary:
			var out := {}
			var saved = saved_run.get(key, {})
			if saved is Dictionary:
				for each in saved:
					out[str(each)] = int(saved[each])
			return out
		trip_run = {days = counts.call("days"), rides = counts.call("rides"), postcards = _strings(saved_run, "postcards"),
				souvenirs = _strings(saved_run, "souvenirs"), unlocked = _strings(saved_run, "unlocked"),
				dishes = _strings(saved_run, "dishes")}

	var oldest_month := shift_day(today(), -MONTHS_KEPT * 31).left(7)
	var saved_months = data.get("months", {})
	if saved_months is Dictionary:
		for key in saved_months:
			var entry = saved_months[key]
			if str(key) >= oldest_month and entry is Dictionary:
				months[str(key)] = {keys = int(entry.get("keys", 0)), feet = int(entry.get("feet", 0)),
						stops = int(entry.get("stops", 0)), trips = int(entry.get("trips", 0)),
						best_day = str(entry.get("best_day", "")), best_keys = int(entry.get("best_keys", 0)),
						streak = int(entry.get("streak", 0)), vehicles = {}, souvenirs = int(entry.get("souvenirs", 0))}
				var rides = entry.get("vehicles", {})
				if rides is Dictionary:
					for id in rides:
						months[str(key)].vehicles[str(id)] = int(rides[id])
	if months.is_empty():
		# A save from before months were kept: start from the days it remembers.
		for day in history:
			var month := _month(day)
			month.keys += history[day]
			if history[day] > month.best_keys:
				month.best_keys = history[day]
				month.best_day = day
		for day in trip_log:
			_month(day).feet += maxi(0, trip_log[day].end - trip_log[day].start)
			_month(day).stops += trip_log[day].stops.size()

	var together = data.get("companion_feet", {})
	if together is Dictionary:
		for id in together:
			if Catalog.find("pet", str(id)).get("id", "") == str(id):
				companion_feet[str(id)] = maxi(0, int(together[id]))
	bowl_feet = int(data.get("bowl_feet", -1))
	review_told = int(data.get("review_told", 0))
	new_year_cheered = int(data.get("new_year_cheered", 0))
	var saved_dishes = data.get("dishes", {})
	if saved_dishes is Dictionary:
		for id in saved_dishes:
			var had = saved_dishes[id]
			if had is Dictionary and not Diners.find(str(id)).is_empty():
				dishes[str(id)] = {day = str(had.get("day", "")), times = maxi(1, int(had.get("times", 1)))}
	buddy_name = clean_name(data.get("buddy_name", ""))
	your_name = clean_name(data.get("your_name", ""))
	var saved_names = data.get("pet_names", {})
	if saved_names is Dictionary:
		for id in saved_names:
			var named := clean_name(saved_names[id])
			if named and Catalog.find("pet", str(id)).get("kind", "") != "":
				pet_names[str(id)] = named
	var saved_fish = data.get("fish_caught", {})
	if saved_fish is Dictionary:
		for id in saved_fish:
			var had = saved_fish[id]
			if had is Dictionary and not Fishing.find(str(id)).is_empty():
				fish_caught[str(id)] = {day = str(had.get("day", "")), times = maxi(1, int(had.get("times", 1))),
						best = maxi(1, int(had.get("best", 1)))}
	dirt = clampf(float(data.get("dirt", 0.0)), 0.0, 1.0)
	if data.has("road_cash"):
		road_cash = maxi(0, int(data.road_cash))
		cash_feet = clampi(int(data.get("cash_feet", 0)), 0, Route.FEET_PER_MILE - 1)
	else:
		road_cash = mini(feet / Route.FEET_PER_MILE, WELCOME_CASH)
	var saved_mishap = data.get("mishap", {})
	if saved_mishap is Dictionary and not Mishaps.find(str(saved_mishap.get("id", ""))).is_empty():
		mishap = {id = str(saved_mishap.id), left = clampi(int(saved_mishap.get("left", Mishaps.FIX_KEYS)), 1, Mishaps.FIX_KEYS),
				held = maxi(0, int(saved_mishap.get("held", 0))), day = str(saved_mishap.get("day", today()))}
	var saved_fixes = data.get("fixes", {})
	if saved_fixes is Dictionary:
		for id in saved_fixes:
			if not Mishaps.find(str(id)).is_empty():
				fixes[str(id)] = maxi(1, int(saved_fixes[id]))
	var saved_plates = data.get("plates", {})
	if saved_plates is Dictionary:
		for code in saved_plates:
			var had = saved_plates[code]
			if had is Dictionary and not Plates.find(str(code)).is_empty():
				plates[str(code)] = {day = str(had.get("day", "")), times = maxi(1, int(had.get("times", 1)))}
	var saved_rider = data.get("rider", {})
	if saved_rider is Dictionary and not Hitchhikers.find(str(saved_rider.get("id", ""))).is_empty():
		rider = {id = str(saved_rider.id), from = str(saved_rider.get("from", "")), day = str(saved_rider.get("day", ""))}
	friend_id = str(data.get("friend_id", ""))
	if not Friends.is_id(friend_id):
		friend_id = ""
	var saved_friends = data.get("friends", [])
	if saved_friends is Array:
		for had in saved_friends:
			if had is Dictionary:
				var card := Friends.read(had.get("code", ""))
				if not card.has("error") and card.id != friend_id and friends.size() < Friends.MAX_FRIENDS \
						and find_friend(card.id) < 0:
					friends.append({code = Friends.code(card), card = card, added = str(had.get("added", "")),
							visits = maxi(0, int(had.get("visits", 0))), last = maxf(0.0, float(had.get("last", 0)))})
	var saved_guests = data.get("guests", {})
	if saved_guests is Dictionary:
		for id in saved_guests:
			var had = saved_guests[id]
			if had is Dictionary and not Hitchhikers.find(str(id)).is_empty():
				guests[str(id)] = {day = str(had.get("day", "")), times = maxi(1, int(had.get("times", 1))),
						from = str(had.get("from", "")), to = str(had.get("to", ""))}
	rainbow_key = str(data.get("rainbow_key", ""))
	var saved_shells = data.get("shell_box", {})
	if saved_shells is Dictionary:
		for id in saved_shells:
			var had = saved_shells[id]
			if had is Dictionary and Seashells.SHELLS.has(str(id)):
				shell_box[str(id)] = {day = str(had.get("day", "")), place = str(had.get("place", "")),
						times = maxi(1, int(had.get("times", 1)))}
	var saved_kites = data.get("kites", {})
	if saved_kites is Dictionary:
		for id in saved_kites:
			var had = saved_kites[id]
			if had is Dictionary and not Kites.find(str(id)).is_empty():
				kites[str(id)] = {day = str(had.get("day", "")), place = str(had.get("place", ""))}
	kites[Kites.FIRST] = kites.get(Kites.FIRST, {day = "", place = ""})
	kite = str(data.get("kite", Kites.FIRST))
	if not kites.has(kite):
		kite = Kites.FIRST
	var saved_clouds = data.get("cloud_shapes", {})
	if saved_clouds is Dictionary:
		for id in saved_clouds:
			var had = saved_clouds[id]
			if had is Dictionary and Clouds.SHAPES.has(str(id)):
				cloud_shapes[str(id)] = {day = str(had.get("day", "")), place = str(had.get("place", "")),
						times = maxi(1, int(had.get("times", 1)))}
	var saved_stubs = data.get("stubs", {})
	if saved_stubs is Dictionary:
		for id in saved_stubs:
			var had = saved_stubs[id]
			if had is Dictionary and not DriveIn.find(str(id)).is_empty():
				stubs[str(id)] = {day = str(had.get("day", "")), place = str(had.get("place", "")),
						times = maxi(1, int(had.get("times", 1)))}
	var saved_trinkets = data.get("trinkets", {})
	if saved_trinkets is Dictionary:
		for id in saved_trinkets:
			var had = saved_trinkets[id]
			if had is Dictionary and not YardSale.find(str(id)).is_empty():
				trinkets[str(id)] = {day = str(had.get("day", "")), place = str(had.get("place", "")),
						price = int(had.get("price", 0))}
	var saved_bingo = data.get("bingo", {})
	if saved_bingo is Dictionary and saved_bingo.get("card", []) is Array and saved_bingo.get("marked", []) is Array \
			and saved_bingo.get("card", []).size() == Bingo.SIZE * Bingo.SIZE \
			and saved_bingo.get("marked", []).size() == Bingo.SIZE * Bingo.SIZE:
		bingo = {day = str(saved_bingo.get("day", "")), card = saved_bingo.card.map(func(id): return str(id)),
				marked = saved_bingo.marked.map(func(m): return bool(m))}
	var saved_critters = data.get("critters", {})
	if saved_critters is Dictionary:
		for id in saved_critters:
			if not Wildlife.find(str(id)).is_empty():
				critters[str(id)] = str(saved_critters[id])
	var saved_gifts = data.get("gifts", {})
	if saved_gifts is Dictionary:
		for id in saved_gifts:
			if not GiftShop.find(str(id)).is_empty():
				gifts[str(id)] = str(saved_gifts[id])
	var saved_sky = data.get("sky_log", {})
	if saved_sky is Dictionary:
		var entries := NightSky.sky_entries()
		for entry in saved_sky:
			if str(entry) in entries:
				sky_log[str(entry)] = str(saved_sky[entry])
	var saved_stats: Dictionary = data.get("stats", {})
	for key in stats:
		stats[key] = int(saved_stats.get(key, stats[key]))
	var saved_settings = data.get("settings", {})
	if not saved_settings is Dictionary:
		saved_settings = {}
	for key in settings:
		var value = saved_settings.get(key, settings[key])
		# A value of the wrong sort (from a hand-edited save) keeps the default.
		if not (value is bool or value is int or value is float or value is String) \
				or (value is String) != (settings[key] is String):
			continue
		if settings[key] is int:
			settings[key] = int(value)
		elif settings[key] is float:
			settings[key] = float(value)
			if key == "volume":
				settings[key] = clampf(settings[key], 0.0, 1.0)
		elif settings[key] is String:
			settings[key] = str(value)
		else:
			settings[key] = bool(value)
	if not settings.daily_goal in DAILY_GOALS:
		settings.daily_goal = 2500
	for key in ["buddy_scale", "buddy_width", "buddy_height"]:
		if not settings[key] in BUDDY_SCALES:
			settings[key] = _DEFAULT_SETTINGS[key]
	if not Lang.LANGUAGES.any(func(language): return language[0] == settings.language):
		settings.language = ""
	if settings.radio not in ["", "local"] and RadioSongs.find(settings.radio).is_empty():
		settings.radio = ""
	if settings.ghost not in GhostRace.CHOICES:
		settings.ghost = _DEFAULT_SETTINGS.ghost
	ghost_days = GhostRace.keep(GhostRace.cleaned(data.get("ghost_days")), today())
	for day in data.get("goal_days", []):
		if str(day) >= oldest:
			goal_days[str(day)] = true
	for week in data.get("weeks_done", []):
		if str(week).length() == 10:
			weeks_done[str(week)] = true

	look = Look.cleaned(data.get("look"))
	decor = Decor.cleaned(data.get("decor"), Decor.MAX_SPOTS)
	var saved_decor = data.get("decor")
	if saved_decor is Dictionary and not saved_decor.has("seen"):
		# A save from before garage looks were announced: what's already earned
		# isn't new, and the bench (new then) starts as the pine one if earned.
		decor.seen = Decor.earned(trips_completed(), weeks_done.size())
		if not saved_decor.has("bench") and Decor.unlocked(Decor.find(Decor.BENCHES, "workshop"), trips_completed(),
				weeks_done.size()):
			decor.bench = "workshop"

	# Ignore anything in the save that no longer exists in the catalog.
	var saved_loadout: Dictionary = data.get("loadout", {})
	for slot in loadout:
		var id = saved_loadout.get(slot, "")
		if id is String and not Catalog.find(slot, id).is_empty() and owns(id):
			loadout[slot] = id

	# Older saves counted steps of 2.5 ft; before the road trip they had coins
	# instead, so start those off as far along the road as they've typed.
	if not data.has("feet"):
		add_feet(int(float(data.get("steps", total_keys)) * 2.5))
		feet_today = 0
	_load_trip(data)
	# Collect rewards from stops already passed that weren't there when they
	# went by (e.g. stops added in an update).
	for each in Route.TRIPS:
		for stop in each.stops:
			var passed: bool = trips_done.get(each.id, 0) > 0 or (each.id == trip_id and driven_over(Route.feet_at(stop)))
			if not passed:
				continue
			for id in stop.rewards:
				owned[id] = true
			if stop.get("major", false) and not postcards.has(stop.id):
				postcards[stop.id] = ""
	for level in Catalog.ENGINE_LEVELS.size():
		if level <= engine_level:
			owned[Catalog.ENGINE_LEVELS[level].id] = true  # bought before the road trip
		elif owns(Catalog.ENGINE_LEVELS[level].id):
			engine_level = level


## The buddy's window position for the save: [x, y], or null if not known.
func _position_data() -> Variant:
	if window_position == null:
		return null
	return [window_position.x, window_position.y]
