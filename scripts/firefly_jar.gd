class_name FireflyJar
## Catching fireflies in a jar. On summer nights, where fireflies blink over
## the fields (Scenery), click a lit one to catch it: it goes in a glass jar
## your buddy holds up, which glows brighter with each one. Fill it and your
## buddy lets them all go in a swirl of lights.

## Fireflies are out these months.
const MONTHS := [5, 6, 7, 8, 9]
## Where they blink.
const REGIONS := ["plains", "prairie", "forest", "northwoods", "delta", "newengland", "blueridge", "trace", "everglades"]
## A full jar.
const FULL := 10
## Keys' worth of feet for letting a full jar go.
const RELEASE_KEYS := 200
## How lit a firefly must be to see it to catch it.
const LIT := 0.3

const GLOW := Color(0.85, 1.0, 0.45)
const GLASS := Color(0.75, 0.9, 0.95, 0.35)

const SAY_CATCH := ["Got one!", "Gotcha, little light!", "Into the jar you go!", "Blink blink!", "Caught it!"]
const SAY_RELEASE := ["Fly free, little lights!", "Off you go! Thanks for glowing.", "Ten fireflies, back to the night!",
	"Look at them go!"]


## Whether fireflies are out in `region` this month.
static func out(region: String, month: int) -> bool:
	return region in REGIONS and month in MONTHS


## A firefly's clickable box (art px), round its glow.
static func box(at: Vector2) -> Rect2:
	return Rect2(at - Vector2(2.0, 2.0), Vector2(4.5, 4.5))


## The jar: glass with a lid, and a firefly for each caught, blinking. `at`
## is the middle of its base, in art px.
static func draw(canvas: CanvasItem, at: Vector2, caught: int, time: float) -> void:
	var glow := clampf(caught / float(FULL), 0.0, 1.0)
	if caught > 0:
		canvas.draw_circle(at + Vector2(0, -2.5), 2.5 + glow * 3.0, Color(GLOW, 0.08 + glow * 0.18))
	canvas.draw_rect(Rect2(at + Vector2(-1.75, -5.0), Vector2(3.5, 5.0)), GLASS)
	canvas.draw_rect(Rect2(at + Vector2(-1.75, -5.0), Vector2(0.5, 5.0)), Color(1, 1, 1, 0.4))
	canvas.draw_rect(Rect2(at + Vector2(-2.0, -6.0), Vector2(4.0, 1.0)), Color("b89a5a"))
	canvas.draw_rect(Rect2(at + Vector2(-2.0, -6.0), Vector2(4.0, 0.25)), Color("e0c88a"))
	for i in caught:
		var x := -1.0 + fmod(i * 0.77 + sin(time * 0.9 + i) * 0.4, 2.0)
		var y := -1.0 - fmod(i * 1.37, 3.5) + sin(time * 1.3 + i * 2.0) * 0.3
		var lit := clampf(sin(time * 2.6 + i * 1.9) * 2.0 + 0.4, 0.15, 1.0)
		canvas.draw_rect(Rect2(at + Vector2(x, y), Vector2(0.5, 0.5)), Color(GLOW, lit))
