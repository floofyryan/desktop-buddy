class_name ShopSwatch
extends Control
## A gift shop item's picture on the Gift shop page: a trip's felt pennant, or
## a paint chip with its finish moving (see Catalog.paint_now).

var item := {}
var dim := false

const SIZE := Vector2(96, 48)


func _init() -> void:
	custom_minimum_size = SIZE
	mouse_filter = Control.MOUSE_FILTER_PASS


func _process(_delta: float) -> void:
	if item.get("kind", "") == "paint" and is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	var fade := 0.35 if dim else 1.0
	modulate.a = fade
	if item.get("kind", "") == "pennant":
		GiftShop.draw_pennant(self, item.trip, Vector2(6, 8), SIZE.x - 14, SIZE.y - 16)
		return
	if item.get("kind", "") != "paint":
		return
	var paint := Catalog.find("paint", item.id)
	var time := Time.get_ticks_msec() / 1000.0
	# The glow paints show off by "night" half the time, so you can see them glow.
	var dark := 0.5 + 0.5 * sin(time * 0.5) if str(paint.get("color", "")).begins_with("glow:") else 0.0
	var chip := Rect2(Vector2(10, 6), Vector2(SIZE.x - 20, SIZE.y - 12))
	draw_rect(chip.grow(3), Color(0.08, 0.08, 0.1, 0.6))
	draw_rect(chip, Catalog.paint_now(paint.get("color", "ffffff"), time, dark))
	# A sheen across the chip, as on a car door.
	draw_colored_polygon(PackedVector2Array([chip.position + Vector2(chip.size.x * 0.15, 0),
			chip.position + Vector2(chip.size.x * 0.35, 0), chip.position + Vector2(chip.size.x * 0.2, chip.size.y),
			chip.position + Vector2(0, chip.size.y)]), Color(1, 1, 1, 0.16))
