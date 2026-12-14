class_name Scenery
extends RefCounted
## The road trip's roadside: a strip of road along the taskbar and props
## (trees, barns, cacti, palms...) that fit the part of the trip you're on.
##
## The road is fixed to the screen, so it stays put as the buddy drives
## along it, and it also drifts past a little with every key typed. Only the
## part behind the buddy's window is visible, fading out at the sides.
##
## It follows your clock: pink at dawn, golden in the evening and blue at
## night, when barn lofts light up, lighthouses sweep their beams and
## fireflies come out. Mornings in the redwoods and on the coast are foggy.
## Set DESKTOP_BUDDY_HOUR (e.g. 21.5) to see another time of day.

const PROPS := {
	"barn": preload("res://art/scenery/barn.png"),
	"barrel_cactus": preload("res://art/scenery/barrel_cactus.png"),
	"birch": preload("res://art/scenery/birch.png"),
	"church": preload("res://art/scenery/church.png"),
	"bush": preload("res://art/scenery/bush.png"),
	"corn": preload("res://art/scenery/corn.png"),
	"cotton": preload("res://art/scenery/cotton.png"),
	"cypress": preload("res://art/scenery/cypress.png"),
	"fence": preload("res://art/scenery/fence.png"),
	"fern": preload("res://art/scenery/fern.png"),
	"fir": preload("res://art/scenery/fir.png"),
	"grass": preload("res://art/scenery/grass.png"),
	"hay": preload("res://art/scenery/hay.png"),
	"lighthouse": preload("res://art/scenery/lighthouse.png"),
	"maple": preload("res://art/scenery/maple.png"),
	"mesa": preload("res://art/scenery/mesa.png"),
	"palm": preload("res://art/scenery/palm.png"),
	"pole": preload("res://art/scenery/pole.png"),
	"pumpjack": preload("res://art/scenery/pumpjack.png"),
	"rock": preload("res://art/scenery/rock.png"),
	"saguaro": preload("res://art/scenery/saguaro.png"),
	"sign66": preload("res://art/scenery/sign66.png"),
	"sign101": preload("res://art/scenery/sign101.png"),
	"sign_grr": preload("res://art/scenery/sign_grr.png"),
	"sign90": preload("res://art/scenery/sign90.png"),
	"stonewall": preload("res://art/scenery/stonewall.png"),
	"silo": preload("res://art/scenery/silo.png"),
	"tree": preload("res://art/scenery/tree.png"),
	"tumbleweed": preload("res://art/scenery/tumbleweed.png"),
	"windmill": preload("res://art/scenery/windmill.png"),
}

## Which props grow where, with how often each turns up. "sign" is the road
## sign of the trip you're on (`sign` in Route.TRIPS).
const REGIONS := {
	"plains": {tree = 4, fence = 3, corn = 3, hay = 2, barn = 1, silo = 1, pole = 2, sign = 1},
	"prairie": {windmill = 2, grass = 4, pumpjack = 1, fence = 2, hay = 1, pole = 2, sign = 1},
	"desert": {saguaro = 3, barrel_cactus = 3, rock = 3, mesa = 1, tumbleweed = 2, pole = 1, sign = 1},
	"coast": {palm = 4, bush = 3, pole = 1, sign = 1},
	# The Pacific Coast Highway: palms and lighthouses, then fir forest up north.
	"pacific": {palm = 3, bush = 3, rock = 2, lighthouse = 1, pole = 1, sign = 1},
	"forest": {fir = 6, fern = 3, rock = 1, lighthouse = 1, pole = 1, sign = 1},
	# The Great River Road: pines and birches up north, cypress and cotton in the delta.
	"northwoods": {fir = 4, birch = 4, fern = 2, rock = 1, pole = 1, sign = 1},
	"delta": {cypress = 4, cotton = 3, bush = 2, tree = 1, pole = 1, sign = 1},
	# I-90: maples and white churches in New England, the Badlands, the Rockies.
	"newengland": {maple = 5, tree = 2, stonewall = 3, church = 1, barn = 1, pole = 1, sign = 1},
	"badlands": {rock = 3, mesa = 3, grass = 4, fence = 1, pole = 1, sign = 1},
	"rockies": {fir = 6, rock = 3, grass = 2, birch = 1, pole = 1, sign = 1},
}

const SLOT := 11.0  ## art px between possible props
const EMPTY_CHANCE := 0.2
const STEP_DISTANCE := 0.35  ## art px the scenery drifts per key typed
const FADE := 12.0  ## art px over which things fade out at the window's sides

const ROAD_EDGE := Color("9a8fae")
const ASPHALT := Color("4a4458")
const ASPHALT_DARK := Color("2e2a40")
const LINE := Color("f7cf4a")
const ASPHALT_LIGHT := Color("5d5670")
const GRAVEL := Color("b3a7bf")

const NIGHT := Color(0.42, 0.46, 0.72)
## How the scenery is tinted through the day: [hour, tint].
const DAYLIGHT := [
	[0.0, NIGHT], [5.0, NIGHT], [6.5, Color(1.0, 0.8, 0.82)], [8.0, Color.WHITE],
	[17.5, Color.WHITE], [19.0, Color(1.0, 0.8, 0.6)], [20.5, Color(0.6, 0.56, 0.8)], [22.0, NIGHT], [24.0, NIGHT],
]
const LAMP := Color(1.0, 0.86, 0.45)
const FIREFLY := Color(0.85, 1.0, 0.45)
const FOG := Color(0.9, 0.93, 0.97)
## Where props light up at night, in their art pixels.
const WINDOWS := {barn = Rect2(8.75, 5.25, 2.5, 2.25), church = Rect2(3.0, 17.0, 1.5, 3.0)}
const LAMPS := {lighthouse = Vector2(4.0, 4.5)}
## How foggy each region gets, by hour.
const FOGGY := {delta = [[0.0, 0.0], [4.0, 0.0], [6.5, 0.8], [9.0, 0.3], [10.5, 0.0], [24.0, 0.0]],
		northwoods = [[0.0, 0.0], [5.0, 0.0], [7.0, 0.5], [9.0, 0.0], [24.0, 0.0]],
		forest = [[0.0, 0.5], [5.0, 0.6], [7.0, 1.0], [10.0, 0.6], [12.0, 0.0], [19.0, 0.0], [22.0, 0.5], [24.0, 0.5]],
		pacific = [[0.0, 0.0], [5.0, 0.0], [7.0, 0.8], [10.0, 0.4], [11.5, 0.0], [24.0, 0.0]]}

var _drift := 0.0
var _shown_drift := 0.0
var _tint := Color.WHITE
var _dark := 0.0  ## 0 in the day, 1 at night
var _canvas: CanvasItem
var _sign := "sign66"
var _time := 0.0


## The local time in hours (14.5 is half past two in the afternoon).
static func hour() -> float:
	var forced := OS.get_environment("DESKTOP_BUDDY_HOUR")
	if forced:
		return fposmod(forced.to_float(), 24.0)
	var now := Time.get_time_dict_from_system()
	return now.hour + now.minute / 60.0


## The tint for an hour of the day.
static func daylight(at_hour: float) -> Color:
	return _along(DAYLIGHT, at_hour)


## How dark it is, 0 (day) to 1 (night).
static func darkness(at_hour: float) -> float:
	return clampf((1.0 - daylight(at_hour).g) / (1.0 - NIGHT.g), 0.0, 1.0)


## Looks up a value in a list of [hour, value] pairs, blending between them.
static func _along(table: Array, at_hour: float):
	for i in range(1, table.size()):
		if at_hour <= table[i][0]:
			var a: Array = table[i - 1]
			var b: Array = table[i]
			return lerp(a[1], b[1], (at_hour - a[0]) / (b[0] - a[0]))
	return table[-1][1]


## Typing moves the scenery past, the opposite way to where the buddy faces.
## `steps` is how far to drift, in walking steps (faster vehicles count for more).
func advance(steps: float, facing: float) -> void:
	_drift += steps * STEP_DISTANCE * facing


func update(delta: float) -> void:
	_shown_drift = lerpf(_shown_drift, _drift, minf(1.0, delta * 4.0))


## Draws in window art pixels on `canvas`, a layer behind the buddy without
## its paint shader, so the light can tint everything. floor_y is where the
## taskbar is.
func draw(canvas: CanvasItem, buddy: Buddy, region: String, floor_y: float, sign := "sign66") -> void:
	if floor_y - 3.0 >= Buddy.ART_SIZE.y:
		return  # The road is below the window.
	var width := Buddy.ART_SIZE.x
	_canvas = canvas
	_sign = sign
	_time = buddy.anim_time
	var left := buddy.pos.x / Buddy.SCALE + _shown_drift  # world x of the window's left edge
	var now := hour()
	_tint = daylight(now)
	_dark = darkness(now)
	_draw_props(buddy, region, floor_y, left, width)
	_draw_road(buddy, floor_y, left, width)
	if _dark > 0.5 and region in ["plains", "prairie", "forest", "northwoods", "delta", "newengland"]:
		_draw_fireflies(buddy, floor_y, left, width)
	if FOGGY.has(region):
		var fog: float = _along(FOGGY[region], now)
		if fog > 0.0:
			_draw_fog(buddy, floor_y, left, width, fog)


## The prop colour `color` in the current light.
func _lit(color: Color, alpha: float) -> Color:
	return Color(color.r * _tint.r, color.g * _tint.g, color.b * _tint.b, alpha)


func _draw_props(buddy: Buddy, region: String, floor_y: float, left: float, width: float) -> void:
	var weights: Dictionary = REGIONS.get(region, REGIONS.plains)
	var total := 0
	for name in weights:
		total += weights[name]
	for slot in range(floori((left - 30.0) / SLOT), floori((left + width) / SLOT) + 1):
		var roll := _hash(slot, region)
		if roll % 1000 < EMPTY_CHANCE * 1000:
			continue
		var pick := (roll / 1000) % total
		var texture: Texture2D
		for name in weights:
			pick -= weights[name]
			if pick < 0:
				texture = PROPS[_sign if name == "sign" else name]
				break
		var size := texture.get_size() / Buddy.ART_RES
		var x := slot * SLOT + float((roll / 7) % 6) - left
		var alpha := _fade(x + size.x / 2.0, width)
		if alpha <= 0.0:
			continue
		var at := Vector2(snappedf(x, 0.5), floor_y - 2.5 - size.y)
		_canvas.draw_texture_rect(texture, Rect2(at, size), false, _lit(Color.WHITE, alpha))
		if _dark > 0.3:
			var prop: String = PROPS.find_key(texture)
			if WINDOWS.has(prop):
				var window: Rect2 = WINDOWS[prop]
				_canvas.draw_rect(Rect2(at + window.position, window.size), Color(LAMP, alpha * _dark))
			if LAMPS.has(prop):
				_draw_beam(buddy, at + LAMPS[prop], alpha * _dark, slot)


## A lighthouse's lamp and its beam sweeping round: long when it points
## along the road, short when it points at you or away.
func _draw_beam(buddy: Buddy, lamp: Vector2, alpha: float, slot: int) -> void:
	var angle := _time * 1.3 + slot
	var reach := cos(angle) * 36.0
	var spread := 2.0 + absf(sin(angle)) * 2.0
	if absf(reach) > 3.0:
		_canvas.draw_colored_polygon(PackedVector2Array([lamp + Vector2(0, -0.8), lamp + Vector2(reach, -spread),
				lamp + Vector2(reach, spread), lamp + Vector2(0, 0.8)]), Color(LAMP, 0.28 * alpha))
	_canvas.draw_circle(lamp, 2.2, Color(LAMP, 0.35 * alpha))
	_canvas.draw_rect(Rect2(lamp - Vector2(1.5, 1.0), Vector2(3.0, 2.0)), Color(LAMP, alpha))


## Fireflies blinking over the fields, fixed to the scenery like the props.
func _draw_fireflies(buddy: Buddy, floor_y: float, left: float, width: float) -> void:
	var t := _time
	for slot in range(floori(left / 7.0), floori((left + width) / 7.0) + 1):
		var roll := _hash(slot, "firefly")
		if roll % 3:
			continue
		var x := slot * 7.0 + (roll / 3) % 7 - left + sin(t * 0.7 + slot) * 1.5
		var y := floor_y - 5.0 - (roll / 21) % 12 + sin(t * 1.1 + slot * 2.0) * 1.0
		var glow := clampf(sin(t * 2.0 + slot * 1.7) * 2.0 - 0.6, 0.0, 1.0) * _fade(x, width) * (_dark - 0.5) * 2.0
		if glow > 0.0:
			_canvas.draw_rect(Rect2(snappedf(x, 0.5), snappedf(y, 0.5), 0.5, 0.5), Color(FIREFLY, glow))
			_canvas.draw_circle(Vector2(x + 0.25, y + 0.25), 1.2, Color(FIREFLY, glow * 0.25))


## Banks of fog drifting slowly across the road, thicker near the ground.
func _draw_fog(buddy: Buddy, floor_y: float, left: float, width: float, amount: float) -> void:
	var t := _time
	var color := _lit(FOG, 1.0)
	for i in int(width):
		var x := float(i)
		var world := left + x + t * 1.5
		var bank := 0.5 + 0.5 * sin(world * 0.09) * sin(world * 0.031 + 1.0)
		var alpha := amount * bank * _fade(x, width) * 0.55
		if alpha < 0.03:
			continue
		var height := 6.0 + 5.0 * bank
		_canvas.draw_rect(Rect2(x, floor_y - height, 1.0, height - 1.0), Color(color, alpha * 0.6))
		_canvas.draw_rect(Rect2(x, floor_y - height * 0.5, 1.0, height * 0.5 - 1.0), Color(color, alpha * 0.5))


func _draw_road(buddy: Buddy, floor_y: float, left: float, width: float) -> void:
	var px := 1.0 / Buddy.ART_RES
	var top := floor_y - 3.0
	var phase := fposmod(left, 6.0)
	for i in int(width * Buddy.ART_RES):
		var x := i * px
		var alpha := _fade(x, width)
		if alpha <= 0.0:
			continue
		_canvas.draw_rect(Rect2(x, top, px, px), _lit(ROAD_EDGE, alpha))
		_canvas.draw_rect(Rect2(x, top + px, px, px * 4), _lit(ASPHALT, alpha))
		if fposmod(x + phase, 6.0) < 3.0:
			_canvas.draw_rect(Rect2(x, top + px * 2.0, px, px), _lit(LINE, alpha))
		_canvas.draw_rect(Rect2(x, top + px * 5, px, px), _lit(ASPHALT_DARK, alpha))
		# Grit in the asphalt and gravel on the shoulder, fixed to the road.
		var grit := _hash(floori((left + x) * Buddy.ART_RES), "grit")
		if grit % 5 == 0:
			_canvas.draw_rect(Rect2(x, top + px * (3 + grit / 5 % 2), px, px), _lit(ASPHALT_LIGHT, alpha))
		if grit % 3 == 0:
			_canvas.draw_rect(Rect2(x, top - px, px, px), _lit(GRAVEL, alpha * 0.8))


static func _fade(x: float, width: float) -> float:
	return clampf(minf(x, width - x) / FADE, 0.0, 1.0)


## A stable pseudo-random number for a slot of road.
static func _hash(slot: int, region: String) -> int:
	return absi(hash(str(slot) + region))
