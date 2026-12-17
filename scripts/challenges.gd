class_name Challenges
## Little typing challenges that turn up on the road now and then while
## you're typing: so many keys before the clock runs out, or keep going
## without stopping. Win one and the next keys you type count double.
## GameState runs them (start_challenge, add_keys); the buddy shows them.

## Keys typed (give or take) between one challenge and the next.
const GAP := Vector2i(3500, 7000)
## No more than this many a day.
const PER_DAY := 4
## Keys that count double after a win.
const REWARD_KEYS := 300

## id -> {title, text (with the keys and seconds put in), keys (to type, or
## 0 for "keep going"), seconds, gap (for keep going: the longest pause
## allowed, in seconds), won, lost}.
const ALL := {
	storm = {title = "Storm coming!", text = "Type %d keys in %d seconds to beat the rain!", keys = 220, seconds = 60,
			won = "Beat the storm!", lost = "Caught in the rain! Next time."},
	hill = {title = "Steep hill!", text = "%d keys in %d seconds to make it over the top!", keys = 120, seconds = 30,
			won = "Over the top!", lost = "Rolled back down. Next time!"},
	exit = {title = "Sprint to the exit!", text = "%d keys in %d seconds to make the exit!", keys = 360, seconds = 90,
			won = "Made the exit!", lost = "Missed the exit. Next one!"},
	train = {title = "Race the train!", text = "%d keys in %d seconds to beat it to the crossing!", keys = 260, seconds = 60,
			won = "Beat the train!", lost = "Waited for the train. Next time!"},
	tunnel = {title = "Tunnel ahead!", text = "Keep typing for %d seconds, no stopping (%d seconds at most)!", keys = 0,
			seconds = 40, gap = 3.0, won = "Out the other side!", lost = "Stalled in the tunnel! Next time."},
	convoy = {title = "Keep up with the convoy!", text = "Keep typing for %d seconds, no stopping (%d seconds at most)!",
			keys = 0, seconds = 50, gap = 3.0, won = "Kept up with the convoy!", lost = "Lost the convoy. Next time!"},
}


## What the challenge asks, with its numbers put in.
static func text(id: String) -> String:
	var it: Dictionary = ALL[id]
	if it.keys > 0:
		return it.text % [it.keys, it.seconds]
	return it.text % [it.seconds, int(it.gap)]


## A challenge to start, picked at random.
static func pick() -> String:
	return ALL.keys().pick_random()
