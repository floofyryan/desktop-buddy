class_name Autostart
## "Start with Windows": adds or removes the game from the current user's
## Run registry key. No admin rights needed.
##
## The value is written by importing a small .reg file, because Godot's
## OS.execute can't pass arguments that themselves contain quotes.

const RUN_KEY := "HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Run"
const VALUE_NAME := "DesktopBuddy"


static func is_supported() -> bool:
	return OS.get_name() == "Windows"


static func set_enabled(enabled: bool) -> bool:
	if not is_supported():
		return false
	if not enabled:
		return OS.execute("reg", ["delete", RUN_KEY, "/v", VALUE_NAME, "/f"]) == 0

	var reg_path := OS.get_user_data_dir().path_join("autostart.reg")
	var text := "Windows Registry Editor Version 5.00\r\n\r\n[%s]\r\n\"%s\"=\"%s\"\r\n" % [
			RUN_KEY, VALUE_NAME, _reg_escape(launch_command())]
	var file := FileAccess.open(reg_path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_buffer(PackedByteArray([0xFF, 0xFE]))  # .reg files are UTF-16 LE with a BOM
	file.store_buffer(text.to_utf16_buffer())
	file.close()
	return OS.execute("reg", ["import", reg_path.replace("/", "\\")]) == 0


## The command Windows runs at login: the exported game, or (from the editor)
## the Godot binary pointed at this project.
static func launch_command() -> String:
	var exe := OS.get_executable_path().replace("/", "\\")
	if OS.has_feature("editor"):
		var project := ProjectSettings.globalize_path("res://").trim_suffix("/").replace("/", "\\")
		return "\"%s\" --path \"%s\"" % [exe, project]
	return "\"%s\"" % exe


static func _reg_escape(value: String) -> String:
	return value.replace("\\", "\\\\").replace("\"", "\\\"")
