extends Node
## Autoload "TownWeather": the real weather in a town of your choice, for the
## Garage windows. Off until you type a town in Settings: before that nothing
## is sent anywhere. Once there's a town, the town's name (when you look it
## up) and then its position (for the weather) go to Open-Meteo, a free
## weather service that needs no account, and only while the Garage is open,
## at most every half hour.

## When the town or its weather changes (or a look-up fails).
signal changed

const GEOCODE_API := "https://geocoding-api.open-meteo.com/v1/search"
const FORECAST_API := "https://api.open-meteo.com/v1/forecast"
## How often to ask for the weather again while the Garage is open (seconds).
const REFRESH := 30 * 60
## Weather older than this (offline for a while) isn't shown: the windows go
## back to the weather on the road.
const STALE := 3 * 3600
## Hotter than this (°C) on a dry day counts as a heat wave.
const HOT_C := 32.0

var _find: HTTPRequest
var _fetch: HTTPRequest
var finding := false
var fetching := false
## What went wrong with the last look-up or weather, or "".
var problem := ""
## The last weather: {kind, code, temp (°C), at (unix time)}, or {}.
var now := {}
var _asked_at := -REFRESH * 2.0
var _for := ""  # the town `now` is for
var _wanted := ""  # what was typed, for picking among the towns found


func _ready() -> void:
	if get_tree().get_script() != null:
		return  # started by a script such as the tests
	_find = HTTPRequest.new()
	_find.timeout = 15.0
	_find.request_completed.connect(_on_found)
	add_child(_find)
	_fetch = HTTPRequest.new()
	_fetch.timeout = 15.0
	_fetch.request_completed.connect(_on_fetched)
	add_child(_fetch)


## The town shown, as it was found ("Springfield, Illinois, US"), or "" if
## the feature is off.
static func town() -> String:
	return str(GameState.settings.get("weather_town", ""))


## The weather kind to show in the Garage windows for the town ("clear",
## "cloudy", "fog", "rain", "storm", "snow" or "heat"), or "" to use the
## weather on the road (no town, or no recent weather). Asks for fresh
## weather when it's due, so call it while the Garage is showing.
func kind() -> String:
	if town() == "":
		return ""
	var unix := Time.get_unix_time_from_system()
	if not fetching and _fetch and (_for != town() or unix - _asked_at > REFRESH):
		refresh()
	if now.is_empty() or _for != town() or unix - float(now.at) > STALE:
		return ""
	return now.kind


## The weather in a few words for the Garage ("Springfield: rain, 54°F"), or "".
func summary() -> String:
	if town() == "" or now.is_empty() or _for != town():
		return ""
	return "%s: %s, %s" % [short_name(town()), tr(describe(now.kind)), temperature_text(now.temp, fahrenheit())]


## Looks up `text` ("Springfield", or "Springfield, Illinois" to pick one) and
## shows its weather. An empty `text` turns the feature off.
func find(text: String) -> void:
	text = text.strip_edges()
	if text == "":
		forget()
		return
	if _find == null:
		return
	_find.cancel_request()
	finding = true
	problem = ""
	_wanted = text
	var parts := text.split(",", false)
	var url := "%s?name=%s&count=10&format=json&language=%s" % [GEOCODE_API, parts[0].strip_edges().uri_encode(),
			_language()]
	var error := _find.request(url, ["User-Agent: DesktopBuddy"])
	if error != OK:
		finding = false
		problem = "Couldn't look the town up (%s)." % error_string(error)
	changed.emit()


## Turns the feature off: no town, nothing sent.
func forget() -> void:
	if _find:
		_find.cancel_request()
	if _fetch:
		_fetch.cancel_request()
	finding = false
	fetching = false
	problem = ""
	now = {}
	_for = ""
	for key in ["weather_town", "weather_lat", "weather_lon"]:
		GameState.set_setting(key, GameState.default_settings([key])[key])
	changed.emit()


## Asks for the town's weather now.
func refresh() -> void:
	if town() == "" or _fetch == null:
		return
	_fetch.cancel_request()
	fetching = true
	_asked_at = Time.get_unix_time_from_system()
	var url := "%s?latitude=%.4f&longitude=%.4f&current=temperature_2m,weather_code&timezone=auto" % [FORECAST_API,
			GameState.settings.weather_lat, GameState.settings.weather_lon]
	_fetch.set_meta("town", town())
	var error := _fetch.request(url, ["User-Agent: DesktopBuddy"])
	if error != OK:
		fetching = false
		problem = "Couldn't ask for the weather (%s)." % error_string(error)
		changed.emit()


func _on_found(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	finding = false
	var data = JSON.parse_string(body.get_string_from_utf8()) if result == HTTPRequest.RESULT_SUCCESS else null
	if result != HTTPRequest.RESULT_SUCCESS:
		problem = "Couldn't reach the weather service. Are you online?"
	elif code != 200 or not data is Dictionary:
		problem = "The weather service didn't answer (error %d)." % code
	else:
		var place := pick_place(data.get("results", []), _wanted)
		if place.is_empty():
			problem = "Couldn't find a town called %s." % _wanted
		else:
			problem = ""
			now = {}
			GameState.set_setting("weather_lat", float(place.latitude))
			GameState.set_setting("weather_lon", float(place.longitude))
			GameState.set_setting("weather_town", place_name(place))
			refresh()
	changed.emit()


func _on_fetched(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	fetching = false
	var data = JSON.parse_string(body.get_string_from_utf8()) if result == HTTPRequest.RESULT_SUCCESS else null
	var weather := read_weather(data) if result == HTTPRequest.RESULT_SUCCESS and code == 200 else {}
	if weather.is_empty():
		# Keep the last weather (it's shown for a while yet) and say why.
		problem = "Couldn't reach the weather service. Are you online?" if result != HTTPRequest.RESULT_SUCCESS \
				else "The weather service didn't answer (error %d)." % code
	elif _fetch.get_meta("town", "") == town():
		problem = ""
		weather.at = Time.get_unix_time_from_system()
		now = weather
		_for = town()
	changed.emit()


func _language() -> String:
	var code: String = GameState.settings.get("language", "")
	if code == "":
		code = OS.get_locale_language()
	return code if code in ["en", "es", "fr", "de"] else "en"


## Whether to give temperatures in °F (in the US, from the computer's region).
static func fahrenheit() -> bool:
	return OS.get_locale().get_slice("_", 1).left(2) in ["US", "LR", "MM"]


# --- The rules, without the internet (tested) -------------------------------


## The town that best fits what was typed: the first result, or with
## "Springfield, Illinois" or "Paris, FR" the first one in that state or
## country. `results` are Open-Meteo's geocoding results.
static func pick_place(results, typed: String) -> Dictionary:
	if not results is Array or results.is_empty():
		return {}
	var parts := typed.split(",", false)
	var hints := []
	for k in range(1, parts.size()):
		hints.append(parts[k].strip_edges().to_lower())
	for place in results:
		if not place is Dictionary or not place.has("latitude") or not place.has("longitude"):
			continue
		var about := [str(place.get("admin1", "")), str(place.get("admin2", "")), str(place.get("country", "")),
				str(place.get("country_code", ""))].map(func(s): return s.to_lower())
		var fits := true
		for hint in hints:
			if not about.any(func(s): return s != "" and (s == hint or (hint.length() > 2 and s.begins_with(hint)))):
				fits = false
		if fits:
			return place
	return {}


## A found town's name for showing: "Springfield, Illinois, US".
static func place_name(place: Dictionary) -> String:
	var bits := [str(place.get("name", ""))]
	for key in ["admin1", "country_code"]:
		var bit := str(place.get(key, ""))
		if bit != "" and bit not in bits:
			bits.append(bit)
	return ", ".join(bits)


## The town's own name, without its state and country.
static func short_name(full: String) -> String:
	return full.get_slice(",", 0)


## {kind, code, temp} from Open-Meteo's forecast answer, or {} if it doesn't say.
static func read_weather(data) -> Dictionary:
	if not data is Dictionary or not data.get("current") is Dictionary:
		return {}
	var current: Dictionary = data.current
	if not current.has("weather_code"):
		return {}
	var temp := float(current.get("temperature_2m", 15.0))
	var code := int(current.weather_code)
	return {kind = kind_for(code, temp), code = code, temp = temp}


## The weather kind for a WMO weather code (as Open-Meteo gives them) at
## `temp` °C.
static func kind_for(code: int, temp: float) -> String:
	var kind := "clear"
	if code in [2, 3]:
		kind = "cloudy"
	elif code in [45, 48]:
		kind = "fog"
	elif (code >= 51 and code <= 67) or (code >= 80 and code <= 82):
		kind = "rain"
	elif (code >= 71 and code <= 77) or code in [85, 86]:
		kind = "snow"
	elif code >= 95:
		kind = "storm"
	if kind in ["clear", "cloudy"] and temp >= HOT_C:
		kind = "heat"
	return kind


## The weather kind in a word or two.
static func describe(kind: String) -> String:
	return {clear = "clear", cloudy = "cloudy", fog = "foggy", rain = "rain", storm = "thunderstorms",
			snow = "snow", heat = "hot"}.get(kind, kind)


## 12.4 °C as "12°C", or as "54°F".
static func temperature_text(celsius: float, in_fahrenheit: bool) -> String:
	if in_fahrenheit:
		return "%d°F" % roundi(celsius * 9.0 / 5.0 + 32.0)
	return "%d°C" % roundi(celsius)
