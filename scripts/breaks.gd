class_name Breaks
extends RefCounted
## Break reminders and focus sessions.
##
## Break reminders: the buddy keeps an eye on how long you've been typing
## without a rest. A stretch of typing starts with your first key and ends
## once REST_COUNTS seconds go by without one (about when the buddy nods
## off). After settings.break_every minutes of one stretch the buddy
## suggests a break, and again every SNOOZE seconds if you keep going. When
## you come back from a break it suggested, it says welcome back.
##
## Focus sessions (from the right-click menu): settings.focus_minutes of
## quiet, with a countdown by the buddy, no chatter and no typing challenges.
## Then a short break (a fifth as long, at least MIN_FOCUS_BREAK), and the
## buddy says when it's over.
##
## Times are seconds on any steady clock, passed in, so it can be tested.

## Seconds without a key that count as a break.
const REST_COUNTS := 300.0
## Keep typing after a reminder, and it reminds you again this much later.
const SNOOZE := 900.0
## The choices for settings.break_every, in minutes (0 is off).
const BREAK_CHOICES := [0, 30, 45, 60, 90, 120]
## The choices for settings.focus_minutes.
const FOCUS_CHOICES := [15, 25, 45, 50]
const MIN_FOCUS_BREAK := 180.0

const REMIND := [
	"We've been at it for %s. Time to stand up and stretch?",
	"%s without a break! Let's both rest our eyes for a minute.",
	"That's %s of typing. How about a glass of water? I'll mind the road.",
	"%s straight! Roll your shoulders, wiggle your fingers. I'll wait.",
]
const REMIND_AGAIN := [
	"Still going? A short walk would do us good.",
	"Look at something far away for twenty seconds. Doctor's orders!",
	"Psst. Break time. The road will still be here.",
	"Even I take a pit stop now and then!",
]
const WELCOME_BACK := [
	"Welcome back! Feeling fresher?",
	"There you are! Ready to roll again?",
	"Good break? Let's get back on the road!",
]
const FOCUS_START := [
	"Focus time! I'll keep quiet for %s.",
	"Heads down for %s. I won't say a word.",
]
const FOCUS_DONE := [
	"Focus session done! Take %s to stretch.",
	"Nice focus! Now a break for %s: stand up and look away from the screen.",
]
const BREAK_OVER := [
	"Break's over. Ready for another round?",
	"Back to it? Right-click me to start another focus session.",
]

## When the stretch of typing you're in began (-1 before any key).
var stretch_start := -1.0
## When the last key was typed (-1 before any).
var last_key := -1.0
## Reminders given in this stretch.
var reminded := 0
## When the focus session on now ends (0 for none).
var focus_end := 0.0
## How long the focus session on now lasts, in seconds.
var focus_length := 0.0
## When the break after a focus session ends (0 for none).
var break_end := 0.0


## Some keys were typed at `now`. Returns "back" if this is the first key
## after a break the buddy asked for, else "".
func typed(now: float) -> String:
	var event := ""
	if last_key < 0.0 or now - last_key >= REST_COUNTS:
		if reminded > 0:
			event = "back"
		stretch_start = now
		reminded = 0
	last_key = now
	return event


## Moves the clocks on to `now`, with reminders every `every_minutes` (0 for
## none). Returns what the buddy should say about it: "remind",
## "focus_done", "break_over" or "".
func tick(now: float, every_minutes: int) -> String:
	if focus_end > 0.0 and now >= focus_end:
		focus_end = 0.0
		break_end = now + break_length(focus_length)
		_rested(now)
		return "focus_done"
	if break_end > 0.0 and now >= break_end:
		break_end = 0.0
		_rested(now)
		return "break_over"
	if focus_end > 0.0 or break_end > 0.0 or every_minutes <= 0 or last_key < 0.0:
		return ""
	if now - last_key >= REST_COUNTS:
		return ""  # resting already
	if now >= stretch_start + every_minutes * 60.0 + reminded * SNOOZE:
		reminded += 1
		return "remind"
	return ""


## A break's been had (or is being had): the next stretch starts afresh.
func _rested(now: float) -> void:
	stretch_start = now
	reminded = 0


## A focus session of `minutes` from `now` (ending any break).
func start_focus(now: float, minutes: int) -> void:
	focus_length = maxf(minutes, 1) * 60.0
	focus_end = now + focus_length
	break_end = 0.0


## Stops the focus session or its break, if one's on.
func stop_focus() -> void:
	focus_end = 0.0
	break_end = 0.0


func focusing() -> bool:
	return focus_end > 0.0


func on_break() -> bool:
	return break_end > 0.0


## Seconds left of the focus session or its break (0 if neither is on).
func left(now: float) -> float:
	if focus_end > 0.0:
		return maxf(focus_end - now, 0.0)
	if break_end > 0.0:
		return maxf(break_end - now, 0.0)
	return 0.0


## How far through the focus session or its break, 0 to 1.
func progress(now: float) -> float:
	var length := focus_length if focus_end > 0.0 else break_length(focus_length)
	if length <= 0.0 or (focus_end <= 0.0 and break_end <= 0.0):
		return 0.0
	return clampf(1.0 - left(now) / length, 0.0, 1.0)


## The break after a focus session of `seconds`.
static func break_length(seconds: float) -> float:
	return maxf(roundf(seconds / 5.0 / 60.0) * 60.0, MIN_FOCUS_BREAK)


## A countdown such as "24:59".
static func clock(seconds: float) -> String:
	var whole := maxi(ceili(seconds), 0)
	return "%d:%02d" % [whole / 60, whole % 60]


## How long a stretch was, in words: "45 minutes", "an hour", "1 hour 30 minutes".
static func minutes_text(minutes: int) -> String:
	if minutes < 60:
		return "1 minute" if minutes == 1 else "%d minutes" % minutes
	var hours := minutes / 60
	var rest := minutes % 60
	if rest == 0:
		return "an hour" if hours == 1 else "%d hours" % hours
	return "1 hour %d minutes" % rest if hours == 1 else "%d hours %d minutes" % [hours, rest]


## The words for a reminder: the first of a stretch says how long it's been.
func reminder_text(every_minutes: int) -> String:
	if reminded <= 1:
		var line: String = REMIND.pick_random()
		var length := minutes_text(every_minutes)
		if line.begins_with("%"):
			length = length.left(1).to_upper() + length.substr(1)
		return line % length
	return REMIND_AGAIN.pick_random()


## How a choice of settings.break_every reads in Settings.
static func choice_text(minutes: int) -> String:
	return "Never" if minutes == 0 else "After %s of typing" % minutes_text(minutes)


## The menu item that starts a focus session or stops it.
func menu_text(minutes: int) -> String:
	if focusing():
		return "Stop the focus session"
	if on_break():
		return "Skip the break"
	return "Start a %d-minute focus session" % minutes
