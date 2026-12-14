class_name Scenery
extends RefCounted
## The road trip's roadside: a strip of road along the taskbar and props
## (trees, barns, cacti, palms...) that fit the part of the trip you're on.
##
## The road is fixed to the screen, so it stays put as the buddy drives
## along it, and it also drifts past a little with every key typed. Only the
## part behind the buddy's window is visible, fading out at the sides.

const PROPS := {
	"barn": preload("res://art/scenery/barn.png"),
	"barrel_cactus": preload("res://art/scenery/barrel_cactus.png"),
	"bush": preload("res://art/scenery/bush.png"),
	"corn": preload("res://art/scenery/corn.png"),
	"fence": preload("res://art/scenery/fence.png"),
	"fern": preload("res://art/scenery/fern.png"),
	"fir": preload("res://art/scenery/fir.png"),
	"grass": preload("res://art/scenery/grass.png"),
	"hay": preload("res://art/scenery/hay.png"),
	"lighthouse": preload("res://art/scenery/lighthouse.png"),
	"mesa": preload("res://art/scenery/mesa.png"),
	"palm": preload("res://art/scenery/palm.png"),
	"pole": preload("res://art/scenery/pole.png"),
	"pumpjack": preload("res://art/scenery/pumpjack.png"),
	"rock": preload("res://art/scenery/rock.png"),
	"saguaro": preload("res://art/scenery/saguaro.png"),
	"sign66": preload("res://art/scenery/sign66.png"),
	"sign101": preload("res://art/scenery/sign101.png"),
	"silo": preload("res://art/scenery/silo.png"),
	"tree": preload("res://art/scenery/tree.png"),
	"tumbleweed": preload("res://art/scenery/tumbleweed.png"),
	"windmill": preload("res://art/scenery/windmill.png"),
}

## Which props grow where, with how often each turns up.
const REGIONS := {
	"plains": {tree = 4, fence = 3, corn = 3, hay = 2, barn = 1, silo = 1, pole = 2, sign66 = 1},
	"prairie": {windmill = 2, grass = 4, pumpjack = 1, fence = 2, hay = 1, pole = 2, sign66 = 1},
	"desert": {saguaro = 3, barrel_cactus = 3, rock = 3, mesa = 1, tumbleweed = 2, pole = 1, sign66 = 1},
	"coast": {palm = 4, bush = 3, pole = 1, sign66 = 1},
	# The Pacific Coast Highway: palms and lighthouses, then fir forest up north.
	"pacific": {palm = 3, bush = 3, rock = 2, lighthouse = 1, pole = 1, sign101 = 1},
	"forest": {fir = 6, fern = 3, rock = 1, lighthouse = 1, pole = 1, sign101 = 1},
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

var _drift := 0.0
var _shown_drift := 0.0


## Typing moves the scenery past, the opposite way to where the buddy faces.
## `steps` is how far to drift, in walking steps (faster vehicles count for more).
func advance(steps: float, facing: float) -> void:
	_drift += steps * STEP_DISTANCE * facing


func update(delta: float) -> void:
	_shown_drift = lerpf(_shown_drift, _drift, minf(1.0, delta * 4.0))


## Draws in window art pixels. floor_y is where the taskbar is.
func draw(buddy: Buddy, region: String, floor_y: float) -> void:
	if floor_y - 3.0 >= Buddy.ART_SIZE.y:
		return  # The road is below the window.
	var width := Buddy.ART_SIZE.x
	var left := buddy.pos.x / Buddy.SCALE + _shown_drift  # world x of the window's left edge
	_draw_props(buddy, region, floor_y, left, width)
	_draw_road(buddy, floor_y, left, width)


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
				texture = PROPS[name]
				break
		var size := texture.get_size() / Buddy.ART_RES
		var x := slot * SLOT + float((roll / 7) % 6) - left
		var alpha := _fade(x + size.x / 2.0, width)
		if alpha <= 0.0:
			continue
		var at := Vector2(snappedf(x, 0.5), floor_y - 2.5 - size.y)
		buddy.draw_art(texture, at, Color(1, 1, 1, alpha))


func _draw_road(buddy: Buddy, floor_y: float, left: float, width: float) -> void:
	var px := 1.0 / Buddy.ART_RES
	var top := floor_y - 3.0
	var phase := fposmod(left, 6.0)
	for i in int(width * Buddy.ART_RES):
		var x := i * px
		var alpha := _fade(x, width)
		if alpha <= 0.0:
			continue
		buddy.draw_rect(Rect2(x, top, px, px), Color(ROAD_EDGE, alpha))
		buddy.draw_rect(Rect2(x, top + px, px, px * 4), Color(ASPHALT, alpha))
		if fposmod(x + phase, 6.0) < 3.0:
			buddy.draw_rect(Rect2(x, top + px * 2.0, px, px), Color(LINE, alpha))
		buddy.draw_rect(Rect2(x, top + px * 5, px, px), Color(ASPHALT_DARK, alpha))
		# Grit in the asphalt and gravel on the shoulder, fixed to the road.
		var grit := _hash(floori((left + x) * Buddy.ART_RES), "grit")
		if grit % 5 == 0:
			buddy.draw_rect(Rect2(x, top + px * (3 + grit / 5 % 2), px, px), Color(ASPHALT_LIGHT, alpha))
		if grit % 3 == 0:
			buddy.draw_rect(Rect2(x, top - px, px, px), Color(GRAVEL, alpha * 0.8))


static func _fade(x: float, width: float) -> float:
	return clampf(minf(x, width - x) / FADE, 0.0, 1.0)


## A stable pseudo-random number for a slot of road.
static func _hash(slot: int, region: String) -> int:
	return absi(hash(str(slot) + region))
