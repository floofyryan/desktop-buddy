class_name Hiding
extends RefCounted
## Hide for a while: the buddy gets out of the way for a meeting or a screen
## share, from the right-click menu or the shortcut (SHORTCUT), and comes
## back when the time's up, when you press the shortcut again, or when you
## click its tray icon. While it's hidden it's out of the way just as it is
## for a full-screen program (see Buddy.set_out_of_the_way): keys still
## count, nothing pops up, and it's quiet.
##
## Times are seconds on any steady clock, passed in, so it can be tested.

## The menu's choices, in minutes: 0 is "until I bring it back".
const CHOICES := [15, 30, 60, 0]
## How long the shortcut hides it for, in minutes (0: till you bring it back).
const SHORTCUT_MINUTES := 0
## The keys, as the helper (tools/key_counter.py) and Godot know them.
const SHORTCUT_KEY := KEY_B

## When it comes back on its own: INF for "until I bring it back", -1.0
## while it isn't hidden.
var until := -1.0


## The shortcut as it's written on this computer.
static func shortcut_text() -> String:
	return "Control+Option+B" if OS.get_name() == "macOS" else "Ctrl+Alt+B"


## A menu choice's text.
static func choice_text(minutes: int) -> String:
	match minutes:
		0:
			return "Until I bring it back"
		60:
			return "For an hour"
		_:
			return "For %d minutes" % minutes


func hide_for(minutes: int, now: float) -> void:
	until = INF if minutes <= 0 else now + minutes * 60.0


func come_back() -> void:
	until = -1.0


func hidden() -> bool:
	return until >= 0.0


## Hides it (till you bring it back) or brings it back. True if now hidden.
func toggle(now: float) -> bool:
	if hidden():
		come_back()
	else:
		hide_for(SHORTCUT_MINUTES, now)
	return hidden()


## True once, when the time's up (and it's no longer hidden).
func tick(now: float) -> bool:
	if hidden() and now >= until:
		come_back()
		return true
	return false


## Whole minutes left (rounded up), or -1 if it's hidden till you bring it
## back or isn't hidden.
func minutes_left(now: float) -> int:
	if not hidden() or until == INF:
		return -1
	return maxi(ceili((until - now) / 60.0), 1)


## Whether a key event is the shortcut (for when the buddy's own window has
## the keyboard and there's no helper to hear it system-wide).
static func is_shortcut(event: InputEventKey) -> bool:
	return event.pressed and not event.echo and event.keycode == SHORTCUT_KEY and event.ctrl_pressed \
			and event.alt_pressed and not event.shift_pressed
