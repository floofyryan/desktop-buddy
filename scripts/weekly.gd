class_name Weekly
extends RefCounted
## The weekly challenge: one goal a week, Monday to Sunday, worked out from
## the keys typed each day (GameState.history) and the days the daily goal
## was met, so there's nothing extra to keep but the weeks it was done in.
## Which challenge comes up is picked from the week's date, so it's the same
## all week and changes each Monday.

const KINDS := ["keys", "goal_days", "busy_days", "big_day"]
## The days of the week a challenge asks for.
const GOAL_DAYS := 4
const BUSY_DAYS := 5
## A busy day has at least this many keys (the day streak's minimum).
const BUSY_KEYS := 500
## The challenge is worth this many days' worth of the daily goal's bonus.
const BONUS_DAYS := 5
## Each season names its challenges, and doing one in a season for the
## first time earns that season's paint (the "weeks_<season>" awards).
## The months are as Scenery.season has them.
const SEASONS := {
	spring = {name = "Petal Sprint", months = [4, 5], paint = "paint_petal"},
	summer = {name = "Fair Tickets", months = [6, 7, 8], paint = "paint_fairground"},
	autumn = {name = "Leaf Pile", months = [9, 10, 11], paint = "paint_leafpile"},
	winter = {name = "Snow Day", months = [12, 1, 2, 3], paint = "paint_snowday"},
}


## The season the week that starts on `week` is in.
static func season_of(week: String) -> String:
	var month := int(week.substr(5, 2))
	for season in SEASONS:
		if month in SEASONS[season].months:
			return season
	return "summer"


## How many of the weeks in `weeks_done` (week -> true) were in `season`.
static func done_in(season: String, weeks_done: Dictionary) -> int:
	return weeks_done.keys().filter(func(week): return season_of(str(week)) == season).size()


## The Monday that starts the week `day` ("YYYY-MM-DD") is in.
static func week_of(day: String) -> String:
	var t := Time.get_unix_time_from_datetime_string(day + "T12:00:00")
	var weekday: int = Time.get_datetime_dict_from_unix_time(t).weekday  # 0 is Sunday
	return Time.get_date_string_from_unix_time(t - ((weekday + 6) % 7) * 86400)


## The seven days of the week that starts on `week`, Monday first.
static func days_of(week: String) -> Array:
	var t := Time.get_unix_time_from_datetime_string(week + "T12:00:00")
	var days := []
	for i in 7:
		days.append(Time.get_date_string_from_unix_time(t + i * 86400))
	return days


## This week's challenge for a daily goal of `goal` keys: {kind, target,
## text, season, name}.
static func pick(week: String, goal: int) -> Dictionary:
	var challenge := _goal(week, goal)
	challenge.season = season_of(week)
	challenge.name = SEASONS[challenge.season].name
	return challenge


static func _goal(week: String, goal: int) -> Dictionary:
	var kind: String = KINDS[absi(hash(week)) % KINDS.size()]
	match kind:
		"keys":
			var target := goal * 5
			return {kind = kind, target = target, text = "Type %s keys this week" % Fmt.with_commas(target)}
		"goal_days":
			return {kind = kind, target = GOAL_DAYS, text = "Reach your daily goal on %d days this week" % GOAL_DAYS}
		"busy_days":
			return {kind = kind, target = BUSY_DAYS,
					text = "Type %d keys or more on %d days this week" % [BUSY_KEYS, BUSY_DAYS]}
		_:
			var target := goal * 2
			return {kind = kind, target = target,
					text = "Type %s keys in one day this week (twice your daily goal)" % Fmt.with_commas(target)}


## How far along `challenge` is in `week`, in the same units as its target.
## `days` can be given (days_of(week)) to save working them out again.
static func progress(challenge: Dictionary, week: String, history: Dictionary, goal_days: Dictionary,
		days: Array = []) -> int:
	var total := 0
	for day in (days if days else days_of(week)):
		var keys: int = history.get(day, 0)
		match challenge.kind:
			"keys":
				total += keys
			"goal_days":
				total += 1 if goal_days.has(day) else 0
			"busy_days":
				total += 1 if keys >= BUSY_KEYS else 0
			"big_day":
				total = maxi(total, keys)
	return total


## How `progress` reads: "3,200 of 12,500 keys", "2 of 4 days".
static func progress_text(challenge: Dictionary, done: int) -> String:
	var target: int = challenge.target
	if challenge.kind in ["goal_days", "busy_days"]:
		return "%d of %d days" % [mini(done, target), target]
	if challenge.kind == "big_day":
		return "best day %s of %s keys" % [Fmt.with_commas(mini(done, target)), Fmt.with_commas(target)]
	return "%s of %s keys" % [Fmt.with_commas(mini(done, target)), Fmt.with_commas(target)]


## Days left in the week after `day`, counting `day` itself.
static func days_left(day: String) -> int:
	return days_of(week_of(day)).size() - days_of(week_of(day)).find(day)
