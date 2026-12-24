class_name FitBox
extends Container
## Holds one picture drawn at a fixed size (the passport, the shell box, the
## plate board...) and shrinks it to the width it's given, down to SMALLEST,
## so the Garage stays the same width on every page. Up to full size it
## follows the window, so a wider Garage shows it bigger again. The picture
## is scaled, not redrawn, so hovering and clicking on it still work.

## Never smaller than this, so the writing on the picture stays readable;
## below it, the page is as wide as the picture at this size.
const SMALLEST := 0.8


## Puts `child` in a FitBox, centred, and returns the box.
static func wrap(child: Control) -> FitBox:
	var box := FitBox.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(child)
	return box


func _child() -> Control:
	for child in get_children():
		if child is Control and child.visible:
			return child
	return null


## How much the picture is shrunk at the current width.
func fit() -> float:
	var child := _child()
	if child == null:
		return 1.0
	var full := child.get_combined_minimum_size().x
	if full <= 0.0 or size.x >= full:
		return 1.0
	return maxf(SMALLEST, size.x / full)


func _get_minimum_size() -> Vector2:
	var child := _child()
	if child == null:
		return Vector2.ZERO
	var full := child.get_combined_minimum_size()
	return Vector2(ceilf(full.x * SMALLEST), ceilf(full.y * fit()))


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_RESIZED:
			# Its height follows its width.
			update_minimum_size()
		NOTIFICATION_SORT_CHILDREN:
			var child := _child()
			if child == null:
				return
			var scale := fit()
			var full := child.get_combined_minimum_size()
			# Not fit_child_in_rect: that puts the scale back to 1.
			child.size = full
			child.scale = Vector2(scale, scale)
			child.position = Vector2(floorf((size.x - full.x * scale) / 2.0), 0)
