class_name BuddyPart
extends RefCounted
## One of the little things the buddy does on the road (a kite, the jar of
## fireflies, the clouds...), kept out of buddy.gd in a file of its own.
## The buddy calls each part's update every frame, asks it for the things
## it has to click, and has it draw at its turn; a part reaches back to the
## buddy (`buddy`) for where things are and to speak.

var buddy: Buddy


func _init(owner: Buddy) -> void:
	buddy = owner


func update(_delta: float) -> void:
	pass


## The things to click now, in window art px: [{box: Rect2, click: Callable}].
func targets() -> Array:
	return []


## On the scenery layer, behind the road and props (art px).
func draw_sky(_layer: CanvasItem) -> void:
	pass


## On the buddy's canvas before the ride and your companion, behind them
## (window art px).
func draw_back(_canvas: CanvasItem) -> void:
	pass


## On the buddy's canvas just after the ride, under the rider (window art px).
func draw_ride(_canvas: CanvasItem) -> void:
	pass


## On the buddy's canvas in front of everything else on the road.
func draw_front(_canvas: CanvasItem) -> void:
	pass


## False while something's moving quickly enough to want every frame.
func calm() -> bool:
	return true


## A little burst of sparks at `at`.
func sparkle(at: Vector2, count: int, speed: float, life: float, color: Color, glow := true) -> void:
	for i in count:
		buddy._particles.append({pos = at, vel = Vector2.from_angle(TAU * i / count) * speed, age = 0.0, life = life,
				color = color, size = 0.5, grow = -0.4, gravity = 0.0, front = true, glow = glow})
