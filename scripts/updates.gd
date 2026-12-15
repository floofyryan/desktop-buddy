extends Node
## Autoload "Updates": looks on GitHub, at most once a day, for a newer release of Desktop Buddy,
## so the buddy can say when there's one to download. It only asks GitHub for
## the latest release's version number: nothing about you is sent. Turned off
## with the "check_updates" setting.

## When a newer version is found (or found again): its version ("1.2") and
## the page to download it from.
signal found(version: String, page: String)
## When a check finishes, found or not.
signal checked

const LATEST_API := "https://api.github.com/repos/floofyryan/desktop-buddy/releases/latest"
const RELEASES_PAGE := "https://github.com/floofyryan/desktop-buddy/releases/latest"

var _request: HTTPRequest
var checking := false
## What the last check said went wrong, or "".
var problem := ""


## This copy's version, from the project settings ("1.1").
static func current() -> String:
	return str(ProjectSettings.get_setting("application/config/version", "0"))


## True if version `a` is newer than `b`: "v1.10" > "1.9", "1.2" > "1.1.9".
static func is_newer(a: String, b: String) -> bool:
	var x := a.trim_prefix("v").split(".")
	var y := b.trim_prefix("v").split(".")
	for i in maxi(x.size(), y.size()):
		var p := x[i].to_int() if i < x.size() else 0
		var q := y[i].to_int() if i < y.size() else 0
		if p != q:
			return p > q
	return false


## The newer version known about, or "" if this one is the latest.
static func newer_version() -> String:
	var latest: String = GameState.update_latest
	return latest if latest and is_newer(latest, current()) else ""


func _ready() -> void:
	if get_tree().get_script() != null:
		return  # started by a script such as the tests
	_request = HTTPRequest.new()
	_request.timeout = 15.0
	_request.request_completed.connect(_on_completed)
	add_child(_request)
	# A few seconds in, so starting up isn't slowed down.
	get_tree().create_timer(8.0).timeout.connect(check)
	var daily := Timer.new()
	daily.wait_time = 3 * 3600.0
	daily.timeout.connect(check)
	add_child(daily)
	daily.start()


## Asks GitHub once a day (or now, with `force`), if the setting allows it.
func check(force := false) -> void:
	if checking or _request == null or not GameState.settings.check_updates or OS.get_environment("DESKTOP_BUDDY_NO_UPDATES") != "":
		return
	if not force and GameState.update_checked == GameState.today():
		return
	checking = true
	problem = ""
	var error := _request.request(LATEST_API, ["Accept: application/vnd.github+json", "User-Agent: DesktopBuddy"])
	if error != OK:
		checking = false
		problem = "Couldn't ask GitHub (%s)." % error_string(error)
		checked.emit()


func _on_completed(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	checking = false
	var data = JSON.parse_string(body.get_string_from_utf8()) if result == HTTPRequest.RESULT_SUCCESS else null
	if result != HTTPRequest.RESULT_SUCCESS:
		problem = "Couldn't reach GitHub. Are you online?"
	elif code != 200 or not data is Dictionary or not data.has("tag_name"):
		problem = "GitHub didn't say (error %d)." % code
	else:
		GameState.note_update(str(data.tag_name).trim_prefix("v"))
		var newer := newer_version()
		if newer:
			found.emit(newer, str(data.get("html_url", RELEASES_PAGE)))
	checked.emit()
