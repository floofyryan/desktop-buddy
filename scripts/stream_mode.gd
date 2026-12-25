class_name StreamMode
## Stream mode: the buddy's window gets a plain background instead of being
## see-through, so it can be put in a stream or recording as an overlay.
##
## Desktop capture in OBS (and most streaming programs) can't see a window's
## transparency, so a see-through buddy comes out on black or not at all.
## With a plain colour behind it, add a Window Capture of Desktop Buddy and a
## Chroma Key (or Color Key) filter for that colour, and only the buddy and
## the road are left. On Windows the window also goes into the taskbar while
## it's on, since OBS's Window Capture leaves tool windows off its list, and a
## full-screen game sends it behind instead of hiding it (a hidden window
## can't be captured). See Buddy._apply_stream_mode and Buddy._set_behind.

## The backgrounds to pick from: [setting value, name, colour]. Pure green
## and blue are what OBS's Chroma Key looks for by default; magenta suits a
## buddy in green; black is for a Color Key or a Luma Key.
const COLOURS := [
	["green", "Green screen", Color(0, 1, 0)],
	["blue", "Blue screen", Color(0, 0, 1)],
	["magenta", "Magenta", Color(1, 0, 1)],
	["black", "Black", Color(0, 0, 0)],
]


## Where `key` is in COLOURS (green if it isn't there).
static func index_of(key: String) -> int:
	for i in COLOURS.size():
		if COLOURS[i][0] == key:
			return i
	return 0


static func colour(key: String) -> Color:
	return COLOURS[index_of(key)][2]


## How to key `key` out in OBS, for the Garage.
static func obs_filter(key: String) -> String:
	match COLOURS[index_of(key)][0]:
		"green":
			return "a Chroma Key filter (Green)"
		"blue":
			return "a Chroma Key filter (Blue)"
		"magenta":
			return "a Chroma Key filter (Magenta)"
	return "a Color Key filter set to black"


## Whether a full-screen program hides the buddy: only with the
## fullscreen_hide setting on, and never in stream mode.
static func hides_for_fullscreen(fullscreen: bool, fullscreen_hide: bool, streaming: bool) -> bool:
	return fullscreen and fullscreen_hide and not streaming


## Whether the buddy's window steps behind the other windows: in stream mode,
## while a full-screen program is in front.
static func goes_behind(fullscreen: bool, streaming: bool) -> bool:
	return fullscreen and streaming
