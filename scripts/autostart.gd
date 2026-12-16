class_name Autostart
## "Start with Windows" (or "when I log in" on a Mac or Linux): adds the
## game to what starts when you log in, for the current user. No admin
## rights needed.
##
## Windows: a value under the user's Run registry key, written by importing a
## small .reg file, because Godot's OS.execute can't pass arguments that
## themselves contain quotes. macOS: a LaunchAgent in ~/Library/LaunchAgents.
## Linux: a .desktop file in ~/.config/autostart (the XDG autostart folder).

const RUN_KEY := "HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Run"
const VALUE_NAME := "DesktopBuddy"
const MAC_LABEL := "io.github.desktopbuddy"


static func is_supported() -> bool:
	return OS.get_name() in ["Windows", "macOS", "Linux", "FreeBSD"]


## What the setting is called here.
static func label() -> String:
	return "Start with Windows" if OS.get_name() == "Windows" else "Start when I log in"


static func set_enabled(enabled: bool) -> bool:
	match OS.get_name():
		"Windows":
			return _set_windows(enabled)
		"macOS":
			return _set_file(mac_file(), mac_plist(launch_args()), enabled)
		"Linux", "FreeBSD":
			return _set_file(linux_file(), linux_entry(launch_args()), enabled)
	return false


static func _set_windows(enabled: bool) -> bool:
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


## Writes (or removes) a login file.
static func _set_file(path: String, text: String, enabled: bool) -> bool:
	if path == "":
		return false
	if not enabled:
		return not FileAccess.file_exists(path) or DirAccess.remove_absolute(path) == OK
	if DirAccess.make_dir_recursive_absolute(path.get_base_dir()) != OK:
		return false
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(text)
	file.close()
	return true


static func _home() -> String:
	return OS.get_environment("HOME")


static func mac_file() -> String:
	return _home().path_join("Library/LaunchAgents/%s.plist" % MAC_LABEL) if _home() else ""


static func linux_file() -> String:
	var config := OS.get_environment("XDG_CONFIG_HOME")
	if config == "" and _home():
		config = _home().path_join(".config")
	return config.path_join("autostart/desktop-buddy.desktop") if config else ""


## The program and its arguments: the exported game, or (from the editor)
## the Godot binary pointed at this project.
static func launch_args() -> PackedStringArray:
	var args := PackedStringArray([OS.get_executable_path()])
	if OS.has_feature("editor"):
		args.append_array(["--path", ProjectSettings.globalize_path("res://").trim_suffix("/")])
	return args


## The command Windows runs at login.
static func launch_command() -> String:
	var quoted := PackedStringArray()
	for arg in launch_args():
		quoted.append("\"%s\"" % arg.replace("/", "\\"))
	return " ".join(quoted)


static func mac_plist(args: PackedStringArray) -> String:
	var items := ""
	for arg in args:
		items += "\t\t<string>%s</string>\n" % arg.xml_escape(true)
	return ("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
			+ "<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">\n"
			+ "<plist version=\"1.0\">\n<dict>\n\t<key>Label</key>\n\t<string>%s</string>\n"
			+ "\t<key>ProgramArguments</key>\n\t<array>\n%s\t</array>\n\t<key>RunAtLoad</key>\n\t<true/>\n</dict>\n</plist>\n") % [
			MAC_LABEL, items]


static func linux_entry(args: PackedStringArray) -> String:
	var quoted := PackedStringArray()
	for arg in args:
		# Desktop Entry quoting: wrap in quotes, escape \ " ` $.
		quoted.append("\"%s\"" % arg.replace("\\", "\\\\").replace("\"", "\\\"").replace("`", "\\`").replace("$", "\\$"))
	return ("[Desktop Entry]\nType=Application\nName=Desktop Buddy\nComment=A little road-trip buddy for your desktop\n"
			+ "Exec=%s\nTerminal=false\nX-GNOME-Autostart-enabled=true\n") % " ".join(quoted)


static func _reg_escape(value: String) -> String:
	return value.replace("\\", "\\\\").replace("\"", "\\\"")
