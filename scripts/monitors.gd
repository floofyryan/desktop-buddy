class_name Monitors
## More than one screen: where they are next to each other, so the buddy can
## be thrown (or fly) across from one to the next, and now and then drives off
## one screen and on to the next by itself (scripts/parts/monitor_part.gd).
##
## A screen here is {rect, usable} (Rect2s in screen px, as DisplayServer
## gives them: usable leaves out the taskbar). Screens are numbered as
## DisplayServer numbers them.

## How far apart (px) two screens' edges may be and still count as touching.
const SEAM := 8.0


## The screens, from DisplayServer.
static func from_display() -> Array:
	var screens := []
	for n in DisplayServer.get_screen_count():
		screens.append({rect = Rect2(DisplayServer.screen_get_position(n), DisplayServer.screen_get_size(n)),
				usable = Rect2(DisplayServer.screen_get_usable_rect(n))})
	return screens


## The screen that `point` is on, or the nearest one if it's on none (in a
## gap between screens, or off the edge of them all); -1 if there are none.
static func under(screens: Array, point: Vector2) -> int:
	var best := -1
	var best_distance := INF
	for n in screens.size():
		var rect: Rect2 = screens[n].rect
		if rect.has_point(point):
			return n
		var distance := point.distance_to(point.clamp(rect.position, rect.end))
		if distance < best_distance:
			best = n
			best_distance = distance
	return best


## Whether screen `b` sits just right of screen `a`, edge to edge and
## overlapping up and down, so something can go straight across.
static func touching(a: Dictionary, b: Dictionary) -> bool:
	var ar: Rect2 = a.rect
	var br: Rect2 = b.rect
	return absf(br.position.x - ar.end.x) <= SEAM \
			and minf(ar.end.y, br.end.y) - maxf(ar.position.y, br.position.y) > 0.0


## The screen touching screen `at` on its right (side 1) or left (-1), or -1.
static func beside(screens: Array, at: int, side: int) -> int:
	if at < 0 or at >= screens.size():
		return -1
	for n in screens.size():
		if n != at and (touching(screens[at], screens[n]) if side > 0 else touching(screens[n], screens[at])):
			return n
	return -1


## How far across (x from, x to: Vector2(lo, hi), screen px) the buddy may
## go from screen `at`: its usable width, and on across into a screen that
## touches it on either side.
static func reach(screens: Array, at: int) -> Vector2:
	var usable: Rect2 = screens[at].usable
	var span := Vector2(usable.position.x, usable.end.x)
	var left := beside(screens, at, -1)
	if left >= 0:
		span.x = minf(span.x, screens[left].usable.position.x)
	var right := beside(screens, at, 1)
	if right >= 0:
		span.y = maxf(span.y, screens[right].usable.end.x)
	return span


## The screen to drive to from screen `from`: the next one to the right, or
## round again to the left-most from the right-most, because the road only
## goes forward. -1 with only one screen.
static func next(screens: Array, from: int) -> int:
	if screens.size() < 2 or from < 0 or from >= screens.size():
		return -1
	var order := range(screens.size())
	order.sort_custom(func(a, b):
		var ra: Rect2 = screens[a].rect
		var rb: Rect2 = screens[b].rect
		return ra.position.x < rb.position.x or ra.position.x == rb.position.x and ra.position.y < rb.position.y)
	return order[(order.find(from) + 1) % order.size()]


## Whether driving from `from` to `to` goes straight across the edge between
## them, or (false) drives off one screen and comes on at the left of the other.
static func straight_across(screens: Array, from: int, to: int) -> bool:
	return touching(screens[from], screens[to])


## Where (the window's left, screen px) the buddy stops on screen `to`,
## `width` px wide, having left screen `from` from `x`: as far across the
## new screen as it was across the old one, but never right at either edge.
static func stop_x(from: Rect2, to: Rect2, x: float, width: float) -> float:
	var room_from := maxf(from.size.x - width, 1.0)
	var room_to := maxf(to.size.x - width, 0.0)
	var across := clampf((x - from.position.x) / room_from, 0.15, 0.85)
	return to.position.x + room_to * across
