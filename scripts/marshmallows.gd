class_name Marshmallows
## Roasting marshmallows at camp. While your buddy's sitting up by the
## campfire, click the fire: they hold a marshmallow over it on a stick, and
## it toasts, white to golden to brown, and then it catches fire. Click
## again to pull it out. Golden makes a s'more (and a bonus); too soon is
## still cold in the middle; too late is a charcoal lump.

## How toasted it is goes from 0 up; these are where each stage starts.
const WARM := 0.25
const GOLDEN := 0.5
const TOASTY := 0.72
const BURNT := 0.88
## It catches fire here, and your buddy gives up on it here.
const ALIGHT := 1.0
const GONE := 1.5
## How fast it toasts, a second (each one a little different, so you have
## to watch it).
const RATE := Vector2(0.075, 0.11)
## Keys' worth of feet for a s'more.
const SMORE_KEYS := 120
## Toasting keeps your buddy up by the fire this many more seconds.
const STAY_UP := 40.0

## Its colour as it toasts: [toasted, colour].
const COLOURS := [[0.0, Color("fbf8f0")], [WARM, Color("f4e6c4")], [GOLDEN, Color("e8b860")],
		[TOASTY, Color("b87838")], [BURNT, Color("6a3a1e")], [ALIGHT, Color("2a1a14")]]

const SAY := {
	raw = ["Still cold in the middle. I'll eat it anyway!", "Hmm, a bit gooey... raw, really.",
		"Too impatient! It's barely warm."],
	golden = ["Perfectly golden! S'more time!", "Look at that! Golden all the way round. S'more!",
		"That's the one! Into a s'more it goes."],
	toasty = ["A little toasty. Still tasty!", "Crispy outside, gooey inside. Not bad!",
		"Just past golden. I'll take it."],
	burnt = ["It caught fire! ...Crunchy.", "Oops. Marshmallow charcoal.", "Well, that's a torch now.",
		"Blackened Cajun-style. On purpose. Totally."],
}


## The stage a marshmallow's at: "raw", "golden", "toasty" or "burnt" (warm
## counts as raw: it's not done).
static func stage(toasted: float) -> String:
	if toasted < GOLDEN:
		return "raw"
	if toasted < TOASTY:
		return "golden"
	if toasted < BURNT:
		return "toasty"
	return "burnt"


static func colour(toasted: float) -> Color:
	for i in range(1, COLOURS.size()):
		if toasted <= COLOURS[i][0]:
			var a: Array = COLOURS[i - 1]
			var b: Array = COLOURS[i]
			return (a[1] as Color).lerp(b[1], (toasted - a[0]) / (b[0] - a[0]))
	return COLOURS[-1][1]


## Where the fire's clickable, in window art px (`fire` is the middle of
## its base).
static func fire_box(fire: Vector2) -> Rect2:
	return Rect2(fire + Vector2(-6.0, -13.0), Vector2(12.0, 13.5))


## Where the marshmallow is, over the flames: a little to the buddy's side.
static func held_at(fire: Vector2, side: float, time: float) -> Vector2:
	return fire + Vector2(-0.75 * side + sin(time * 1.7) * 0.3, -8.5 + sin(time * 2.3) * 0.2)


## The marshmallow on its stick, from the buddy's hand.
static func draw(canvas: CanvasItem, hand: Vector2, at: Vector2, toasted: float) -> void:
	canvas.draw_line(hand, at, Color("7a4a26"), 0.5)
	var body := colour(toasted)
	canvas.draw_rect(Rect2(at + Vector2(-1.0, -1.25), Vector2(2.0, 2.5)), body)
	# Browner underneath, where the fire gets it first.
	canvas.draw_rect(Rect2(at + Vector2(-1.0, 0.75), Vector2(2.0, 0.5)), colour(toasted + 0.12))
	canvas.draw_rect(Rect2(at + Vector2(-1.0, -1.25), Vector2(0.5, 0.5)), Color(1, 1, 1, 0.35 * (1.0 - minf(toasted, 1.0))))


## A s'more: graham crackers, chocolate, and the marshmallow squishing out.
## `at` is its middle, in art px.
static func draw_smore(canvas: CanvasItem, at: Vector2) -> void:
	canvas.draw_rect(Rect2(at + Vector2(-2.5, -2.0), Vector2(5.0, 1.0)), Color("c8945a"))
	canvas.draw_rect(Rect2(at + Vector2(-2.5, -2.0), Vector2(5.0, 0.25)), Color("e0b07a"))
	canvas.draw_rect(Rect2(at + Vector2(-3.0, -1.0), Vector2(6.0, 1.0)), Color("f4e0b0"))
	canvas.draw_rect(Rect2(at + Vector2(-2.25, 0.0), Vector2(4.5, 0.5)), Color("5a2e18"))
	canvas.draw_rect(Rect2(at + Vector2(-2.5, 0.5), Vector2(5.0, 1.0)), Color("b8844a"))
	for x in [-1.75, -0.25, 1.25]:
		canvas.draw_rect(Rect2(at + Vector2(x, -1.75), Vector2(0.25, 0.25)), Color("8a5a30"))
