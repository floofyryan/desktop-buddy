extends Node
## A check of the Garage's buttons with real mouse clicks, for a Windows CI
## runner (see .github/workflows/ui-check.yml). Added as an autoload only on
## the runner. It clicks through the tour and a few buttons with the system
## mouse (PowerShell and user32), and prints what happened as GitHub notices.

var _lines := []
var _ps := ""


func _ready() -> void:
	_ps = OS.get_user_data_dir().path_join("click.ps1")
	var file := FileAccess.open(_ps, FileAccess.WRITE)
	file.store_string("""param([int]$x, [int]$y, [string]$shot, [string]$mode)
Add-Type @'
using System; using System.Runtime.InteropServices;
public class M {
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint x, uint y, uint d, UIntPtr e);
}
'@
if ($shot) {
  Add-Type -AssemblyName System.Windows.Forms, System.Drawing
  $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
  $bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size)
  $bmp.Save($shot)
  exit
}
[M]::SetCursorPos($x, $y) | Out-Null
if ($mode -eq 'move') { exit }
[M]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero)
# Held down as long as a person does: a quick tap can be over within a
# frame and hide a click that's lost while the button is held.
Start-Sleep -Milliseconds 150
[M]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero)
""")
	file.close()
	_run.call_deferred()


func _note(text: String) -> void:
	print("UICHECK ", text)
	_lines.append(text)


func _ps_run(args: Array) -> void:
	OS.execute("powershell", ["-NoProfile", "-ExecutionPolicy", "Bypass", "-File", _ps] + args)


## Moves the mouse there, lets the game see it for a moment (as when a
## person moves to a button), then clicks.
func _move_and_click(at: Vector2) -> void:
	_ps_run(["-x", str(int(at.x)), "-y", str(int(at.y)), "-mode", "move"])
	await get_tree().create_timer(1.0).timeout
	_ps_run(["-x", str(int(at.x)), "-y", str(int(at.y)), "-mode", "click"])


## Moves the system mouse to a control in the Garage and clicks it.
func _click(garage: Window, control: Control) -> void:
	var at: Vector2 = Vector2(garage.position) + garage.get_final_transform() * control.get_global_rect().get_center()
	await _move_and_click(at)
	await get_tree().create_timer(0.6).timeout
	var hovered := garage.gui_get_hovered_control()
	_note("clicked %s at %s: hovered after = %s" % [control.get("text") if control.get("text") else str(control.name), at,
			str(hovered.get_path()) if hovered else "nothing"])
	var shown := []
	for w in get_tree().root.find_children("*", "Window", true, false):
		if w.visible and w != garage:
			shown.append("%s %s" % [w.get_class(), Rect2i(w.position, w.size)])
	if not shown.is_empty():
		_note("  other windows shown: %s" % ", ".join(shown))


func _shot(name: String) -> void:
	var path := OS.get_user_data_dir().path_join(name + ".png")
	_ps_run(["-shot", path])
	var image := Image.load_from_file(path)
	if image == null:
		_note("screenshot %s failed" % name)
		return
	DirAccess.make_dir_recursive_absolute(OS.get_environment("UICHECK_OUT"))
	image.save_png(OS.get_environment("UICHECK_OUT").path_join(name + ".png"))
	image.resize(image.get_width() / 2, image.get_height() / 2)
	var jpg := image.save_jpg_to_buffer(0.6)
	print("::notice title=shot %s::%s" % [name, Marshalls.raw_to_base64(jpg)])


func _run() -> void:
	await get_tree().create_timer(6.0).timeout
	var buddy = get_tree().root.get_node_or_null("Buddy")
	if buddy == null:
		_note("no buddy")
		_finish()
		return
	if buddy._garage == null:
		buddy.open_garage()
		await get_tree().create_timer(1.0).timeout
	var g: Window = buddy._garage
	_note("screen %s usable %s scale %s dpi %s" % [DisplayServer.screen_get_size(), DisplayServer.screen_get_usable_rect(),
			DisplayServer.screen_get_scale(), DisplayServer.screen_get_dpi()])
	_note("garage %s visible %s focused %s content scale %s; buddy window %s hitbox %s" % [Rect2i(g.position, g.size),
			g.visible, g.has_focus(), g.content_scale_factor, Rect2i(buddy._window.position, buddy._window.size),
			buddy._window.mouse_passthrough_polygon])
	_note("driver %s, %s" % [RenderingServer.get_current_rendering_driver_name(), RenderingServer.get_video_adapter_name()])
	_note("tour visible %s step %s tab %s" % [g._tour.visible if g._tour else null, g._tour_step, g._tabs.current_tab])
	_shot("1_start")
	await _click(g, g._tour_next)
	_note("after Next: step %s tab %s" % [g._tour_step, g._tabs.current_tab])
	await _click(g, g._tour_next)
	_note("after Next: step %s tab %s" % [g._tour_step, g._tabs.current_tab])
	_shot("2_after_next")
	var skip: Button = g._tour.find_children("*", "Button", true, false)[0]
	await _click(g, skip)
	_note("after Skip: tour visible %s step %s tab %s" % [g._tour.visible, g._tour_step, g._tabs.current_tab])
	# Pages open from things in the garage (there are no tabs): the calendar,
	# back, then the clipboard (the trip planner); and a button on that page.
	var room = g._room
	var at_room := func(point: Vector2) -> Vector2:
		return room.get_global_rect().position + room._offset() + point * room._zoom()
	await _click_at(g, at_room.call(room.CALENDAR.get_center()), "the calendar")
	_note("after the calendar: tab %s (Stats is 7)" % g._tabs.current_tab)
	await _click(g, g._back_button)
	_note("after Back: tab %s" % g._tabs.current_tab)
	await _click_at(g, at_room.call(room.CLIPBOARD.get_center()), "the clipboard")
	_note("after the clipboard: tab %s (Trip is 1)" % g._tabs.current_tab)
	for b in g.find_children("*", "Button", true, false):
		if b.text == "Stops" and b.is_visible_in_tree():
			await _click(g, b)
			_note("Stops page button pressed: %s" % b.button_pressed)
	_shot("3_end")
	_finish()


func _click_at(garage: Window, point: Vector2, what: String) -> void:
	var at: Vector2 = Vector2(garage.position) + garage.get_final_transform() * point
	await _move_and_click(at)
	await get_tree().create_timer(0.6).timeout
	_note("clicked %s at %s" % [what, at])


func _finish() -> void:
	print("::notice title=ui check::" + "%0A".join(_lines))
	get_tree().quit()
