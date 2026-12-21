class_name ShellsPart
extends BuddyPart
## Picking up the shells washed up by the road (Seashells; the scenery
## draws them).


## The shells to pick up: not ones hidden behind the ride, where a click
## is for the buddy.
func targets() -> Array:
	if buddy.state == Buddy.State.DRAG:
		return []
	var body := buddy.art_transform(buddy.vehicle.rotation, buddy.vehicle.offset, false) * buddy.vehicle.body
	var out := []
	for shell in buddy._scenery.shells:
		if not body.has_point(shell.at + Vector2(0, -1.5)):
			out.append({box = Seashells.box(shell.at), click = _pick.bind(shell)})
	return out


func _pick(shell: Dictionary) -> void:
	buddy._scenery.picked_shells[shell.slot] = true
	var id: String = shell.id
	var new := not GameState.shell_box.has(id)
	var info: Dictionary = Seashells.SHELLS[id]
	GameState.pick_shell(id)
	if id == "junonia" and new:
		buddy._celebrate("A JUNONIA! On Sanibel they'd put my picture in the paper for this!", "coin")
	elif new:
		buddy.say("%s It's %s! New for the shell box." % [Seashells.SAY_FIND.pick_random(), info.name], 3.0)
		Sfx.play("coin")
	else:
		buddy.say("Another %s." % info.name.trim_prefix("a ").trim_prefix("an "), 2.0)
		Sfx.play("pick")
	sparkle(shell.at + Vector2(0, -1.5), 8, 5.0, 0.45, Color("fff3d0"))
