class_name GhostRace
extends RefCounted
## Racing your best day: a faded ghost of your buddy floats along the road
## where you were at this time of day on your best day (or yesterday, as
## settings.ghost says), ahead of your buddy or behind.
##
## It's only for fun: falling behind costs nothing, and the ghost never
## says a word. Passing it gets a cheer, and so does beating that day's
## whole total.
##
## Each day's keys are kept by the time of day they were typed, in
## SLOT_SECONDS slots, so the ghost can be where that day was at any time.
## Only today, yesterday and the best day before today are kept. Days from
## before this was added weren't recorded by the time of day, so the ghost
## starts with the first day it saw.
##
## Times are seconds since midnight, passed in, so it can be tested.

const SLOT_SECONDS := 600
const SLOTS := 86400 / SLOT_SECONDS
## The choices for settings.ghost ("" is off), and their names.
const CHOICES := ["best", "yesterday", ""]
const CHOICE_NAMES := ["My best day", "Yesterday", "Off"]
## A day with fewer keys than this isn't worth racing.
const MIN_RIVAL_KEYS := 200
## Today needs this many keys before passing the ghost is cheered.
const PASS_MIN_KEYS := 100
## How far from your buddy (art px) the ghost can float, and the lead (in
## keys) that puts it about three quarters of the way there. Closer races
## show closer; a big lead keeps it near the edge, never off the road.
const MAX_OFFSET := 38.0
const SPREAD_KEYS := 500.0

const PASSED := [
	"We just passed our best day's ghost!",
	"Ha! Overtook our ghost. See you, past me!",
	"Ahead of our best day now. Whoosh!",
]
const PASSED_YESTERDAY := [
	"We just passed yesterday's ghost!",
	"Overtook yesterday! Bye, yesterday-me!",
]
const NEW_BEST := [
	"A new best day! Tomorrow, the ghost is today's us.",
	"That's our best day ever! The ghost will have to chase us now.",
]


## A day with no keys yet.
static func empty_day() -> Array:
	var slots := []
	slots.resize(SLOTS)
	slots.fill(0)
	return slots


static func slot_of(seconds: float) -> int:
	return clampi(int(seconds) / SLOT_SECONDS, 0, SLOTS - 1)


## Seconds since midnight, from Time.get_time_dict_from_system().
static func seconds_of_day(time: Dictionary) -> float:
	return time.get("hour", 0) * 3600.0 + time.get("minute", 0) * 60.0 + time.get("second", 0)


static func record(slots: Array, seconds: float, count: int) -> void:
	slots[slot_of(seconds)] += count


static func total(slots: Array) -> int:
	var sum := 0
	for keys in slots:
		sum += keys
	return sum


## Keys typed by `seconds` into the day: the slots before, and the part of
## this slot gone by (spread evenly over it, so the ghost glides).
static func keys_by(slots: Array, seconds: float) -> float:
	var slot := slot_of(seconds)
	var sum := 0.0
	for i in slot:
		sum += slots[i]
	var into := clampf((seconds - slot * SLOT_SECONDS) / SLOT_SECONDS, 0.0, 1.0)
	return sum + slots[slot] * into


## The day the ghost is from, for `choice` (see CHOICES), or "" if there's
## none worth racing: the day before today with the most keys, or yesterday.
static func rival_day(days: Dictionary, today: String, choice: String) -> String:
	var rival := ""
	if choice == "yesterday":
		var yesterday := _shift_day(today, -1)
		rival = yesterday if days.has(yesterday) else ""
	elif choice == "best":
		for day in days:
			if day < today and (rival == "" or total(days[day]) > total(days[rival])):
				rival = day
	if rival == "" or total(days[rival]) < MIN_RIVAL_KEYS:
		return ""
	return rival


## Only the days still needed: today, yesterday and the best day before today.
static func keep(days: Dictionary, today: String) -> Dictionary:
	var kept := {}
	for day in [today, _shift_day(today, -1), rival_day(days, today, "best")]:
		if day != "" and days.has(day):
			kept[day] = days[day]
	return kept


## Days from a save, checked: "YYYY-MM-DD" -> SLOTS whole numbers.
static func cleaned(data: Variant) -> Dictionary:
	var days := {}
	if not data is Dictionary:
		return days
	for day in data:
		var slots = data[day]
		if str(day).length() != 10 or not slots is Array or slots.size() != SLOTS:
			continue
		days[str(day)] = slots.map(func(keys): return maxi(0, int(keys)) if keys is float or keys is int else 0)
	return days


## How far the ghost floats from your buddy (art px) with a lead of `keys`
## (more than 0: the ghost's ahead).
static func offset(keys: float) -> float:
	return MAX_OFFSET * tanh(keys / SPREAD_KEYS)


static func _shift_day(day: String, days: int) -> String:
	var t := Time.get_unix_time_from_datetime_string(day + "T12:00:00")  # noon: no daylight-saving slips
	return Time.get_date_string_from_unix_time(t + days * 86400)
