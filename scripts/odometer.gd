class_name Odometer
extends HBoxContainer
## The feet you've travelled as a car's odometer: a row of number wheels
## in a dark bezel, the last one red. When the number goes up the wheels
## roll to it like the real thing (a wheel turns over as the one to its
## right goes from 9 to 0), rather than the digits just changing.

const DIGITS := 9  ## wheels shown; more appear if the number gets longer
const WHEEL := Vector2(19, 30)
const SPEED := 6.0  ## how quickly the shown number catches up

var value := 0.0:
	set(v):
		value = maxf(v, 0.0)
		if _shown < 0.0 or absf(value - _shown) > 2_000_000.0:
			_shown = value  # the first time, or a huge jump: no long blur of wheels
		set_process(true)
		_build()

var _shown := -1.0
var _since_tick := 0.0
var _wheels: Array[Control] = []


func _init() -> void:
	add_theme_constant_override("separation", 0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	var before := _shown
	_shown = lerpf(_shown, value, minf(1.0, delta * SPEED))
	# A soft tick as the hundreds wheel turns, now and then, while it's on screen.
	_since_tick += delta
	if is_visible_in_tree() and floor(_shown / 100.0) != floor(before / 100.0) and _since_tick > 0.09:
		_since_tick = 0.0
		Sfx.play("tick")
	if absf(value - _shown) < 0.02:
		_shown = value
		set_process(false)
	for wheel in _wheels:
		wheel.queue_redraw()


## Makes the wheels (more if the number has outgrown them).
func _build() -> void:
	var count := maxi(DIGITS, str(int(value)).length())
	if _wheels.size() == count:
		for wheel in _wheels:
			wheel.queue_redraw()
		return
	for child in get_children():
		child.queue_free()
	_wheels.clear()
	for i in count:
		var place := count - 1 - i  # 0 is the ones
		if i > 0 and place % 3 == 2:
			var gap := Control.new()
			gap.custom_minimum_size = Vector2(4, 0)
			gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(gap)
		var wheel := Control.new()
		wheel.custom_minimum_size = WHEEL
		wheel.clip_contents = true
		wheel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wheel.draw.connect(_draw_wheel.bind(wheel, place))
		add_child(wheel)
		_wheels.append(wheel)


## Which digit a wheel shows and how far it has rolled on towards the next (0..1).
static func reading(shown: float, place: int) -> Array:
	var step := pow(10.0, place)
	var digit := int(floor(shown / step)) % 10
	var below := fmod(shown, step)  # what the wheels to the right show
	var roll := 0.0
	if place == 0:
		roll = shown - floor(shown)
	elif below > step - 1.0:
		roll = below - (step - 1.0)  # turning over with the wheel to its right
	return [digit, clampf(roll, 0.0, 1.0)]


func _draw_wheel(wheel: Control, place: int) -> void:
	var size := wheel.size
	var last := place == 0
	var face := Color("8f1f1a") if last else Color("15100e")
	var ink := Color("fff3e0")
	wheel.draw_rect(Rect2(Vector2.ZERO, size), face)
	var read := reading(_shown, place)
	var digit: int = read[0]
	var roll: float = read[1]
	var font := UiTheme.FONT_BOLD
	var font_size := 22
	var digit_height := size.y
	for k in 2:
		var number := (digit + k) % 10
		var y := (k - roll) * digit_height
		var text := str(number)
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var base := y + size.y / 2.0 + font.get_ascent(font_size) / 2.0 - 3.0
		wheel.draw_string(font, Vector2((size.x - width) / 2.0, base), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ink)
	# The wheel's curve: darker towards its top and bottom, a glint across the middle.
	for band in 4:
		var shade := Color(0, 0, 0, 0.32 - band * 0.08)
		wheel.draw_rect(Rect2(0, band * 2, size.x, 2), shade)
		wheel.draw_rect(Rect2(0, size.y - band * 2 - 2, size.x, 2), shade)
	wheel.draw_rect(Rect2(0, size.y * 0.42, size.x, 1), Color(1, 1, 1, 0.06))
	# Dividers between the wheels.
	wheel.draw_rect(Rect2(0, 0, 1, size.y), Color(0, 0, 0, 0.6))
	wheel.draw_rect(Rect2(size.x - 1, 0, 1, size.y), Color(1, 1, 1, 0.05))
