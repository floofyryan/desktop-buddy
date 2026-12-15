class_name Journal
## The road-trip journal: a few lines for each day of the trip log
## (GameState.trip_log), written as a diary of the drive: how far, on what,
## from where to where, the towns stopped in and what was there, what was
## unlocked, the weather and what happened by the road.

const MONTHS := ["January", "February", "March", "April", "May", "June", "July", "August", "September",
		"October", "November", "December"]
const WEEKDAYS := ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
## Most stops written up one by one in a day; the rest are just counted.
const STOPS_WRITTEN := 4
const WEATHER_LINES := {
	rain = "Rain on the windscreen for a while.",
	storm = "A thunderstorm rolled over, lightning and all.",
	snow = "Snow on the road.",
	heat = "Hot enough for the road to shimmer.",
}


## The day as a heading: "Monday, December 14, 2026".
static func title(day: String) -> String:
	var parts := day.split("-")
	if parts.size() != 3:
		return day
	var date := Time.get_datetime_dict_from_unix_time(Time.get_unix_time_from_datetime_string(day + "T12:00:00"))
	return "%s, %s %d, %s" % [WEEKDAYS[date.weekday], MONTHS[clampi(int(parts[1]) - 1, 0, 11)], int(parts[2]), parts[0]]


## The journal's entry for one day of the trip log; `keys` is how many keys
## were typed that day.
static func day_text(entry: Dictionary, keys := 0) -> String:
	var lines: Array[String] = []
	var miles: int = maxi(0, entry.get("end", 0) - entry.get("start", 0)) / Route.FEET_PER_MILE
	var from := Route.find(entry.get("from_stop", ""))
	var to := Route.find(entry.get("to_stop", ""))
	var stops: Array = entry.get("stops", [])
	var ride := _favourite_ride(entry.get("vehicles", {}))
	var by := "" if ride == "" else (" on foot" if ride == "foot" else " by " + ride)
	if miles == 0 and stops.is_empty():
		lines.append("A quiet day, parked%s." % (" in %s" % Route.label(from) if not from.is_empty() else ""))
	elif from.is_empty() or to.is_empty():
		lines.append("%s miles%s." % [Fmt.with_commas(miles), by])
	elif from.id == to.id and stops.is_empty():
		lines.append("%s miles%s around %s." % [Fmt.with_commas(miles), by, Route.label(from)])
	else:
		lines.append("%s miles%s, from %s to %s." % [Fmt.with_commas(miles), by, Route.label(from), Route.label(to)])

	var written := 0
	for id in stops:
		var stop := Route.find(id)
		if stop.is_empty():
			continue
		if written == STOPS_WRITTEN:
			var more := stops.size() - written
			lines.append("And %d more %s after that." % [more, "stop" if more == 1 else "stops"])
			break
		if Route.is_trip_end(stop):
			lines.append("Made it to %s, the end of %s! %s" % [Route.label(stop), Route.trip_of(stop).name, _sentence(stop.sight)])
		else:
			lines.append("Stopped in %s. %s" % [Route.label(stop), _sentence(stop.sight)])
		written += 1

	var unlocked: Array = []
	for id in entry.get("unlocked", []):
		var item := Catalog.find_any(id)
		if not item.is_empty():
			unlocked.append(_item_name(item))
	if not unlocked.is_empty():
		lines.append("Unlocked %s." % _and_list(unlocked))
	var souvenirs: Array = []
	for id in entry.get("souvenirs", []):
		var souvenir := Souvenirs.find(id)
		if not souvenir.is_empty():
			souvenirs.append("a %s from %s" % [souvenir.name.to_lower(), souvenir.place])
	if not souvenirs.is_empty():
		lines.append("Picked up %s." % _and_list(souvenirs))
	for kind in entry.get("weather", []):
		if WEATHER_LINES.has(kind):
			lines.append(WEATHER_LINES[kind])
	for id in entry.get("events", []):
		for event in Roadside.EVENTS:
			if event.id == id:
				lines.append(event.text)
	if keys > 0:
		lines.append("%s keys typed." % Fmt.with_commas(keys))
	return " ".join(lines)


## The whole journal as plain text, oldest day first.
static func as_text(log: Dictionary, history: Dictionary) -> String:
	var days := log.keys()
	days.sort()
	var out: Array[String] = ["My road-trip journal", "Desktop Buddy", ""]
	for day in days:
		out.append(title(day))
		out.append(day_text(log[day], history.get(day, 0)))
		out.append("")
	return "\n".join(out)


## The vehicle ridden farthest in a day, as "the Off-Roader".
static func _favourite_ride(rides: Dictionary) -> String:
	var best := ""
	for id in rides:
		if best == "" or rides[id] > rides[best]:
			best = id
	var vehicle := Catalog.find_any(best) if best != "" else {}
	if vehicle.is_empty():
		return ""
	return "foot" if best == "feet" else "the " + vehicle.name


## How an unlocked thing reads in a sentence: "the Turquoise paint".
static func _item_name(item: Dictionary) -> String:
	if item.has("color"):
		return "the %s paint" % item.name
	if str(item.get("id", "")).begins_with("decal_"):
		return "the %s decal" % item.name
	return "the " + item.name


## Text ending in a full stop, unless it already ends a sentence.
static func _sentence(text: String) -> String:
	return text if text.right(1) in [".", "!", "?"] else text + "."


## "a", "a and b", "a, b and c".
static func _and_list(items: Array) -> String:
	if items.size() <= 1:
		return "".join(items)
	return ", ".join(items.slice(0, -1)) + " and " + str(items[-1])
