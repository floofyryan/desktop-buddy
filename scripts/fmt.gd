class_name Fmt
## Number formatting shared by the buddy and the Garage. Kept apart from
## garage.gd so the buddy can start without compiling the Garage and its map.


## Your stride, e.g. "2.5" or "10".
static func stride_text() -> String:
	return number(GameState.stride())


## 2.5 -> "2.5", 10.0 -> "10".
static func number(value: float) -> String:
	return ("%.1f" % value).trim_suffix(".0")


## Feet as miles with one decimal place, e.g. "1,234.5".
static func miles_text(feet: int) -> String:
	var tenths := feet * 10 / Route.FEET_PER_MILE
	return "%s.%d" % [with_commas(tenths / 10), tenths % 10]


static func with_commas(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + out
