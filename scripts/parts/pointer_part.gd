class_name PointerPart
extends BuddyPart
## Playing with the mouse pointer (PointerPlay): the eyes follow it, a boop
## when it rests by the head, your companion pounces on it, and a duck when
## it whizzes past.

const BOOP_LINES := ["Boop!", "Got your nose!", "Hehe, gotcha!", "Boop! You're it!", "*boop*"]
## One boop in this many gets something said too (the rest, just a "boop!").
const BOOP_SAY_EVERY := 3
const WHOA_LINES := ["Whoa!", "Eep!", "Zoom!", "Watch it!"]

var play := PointerPlay.new()
var _last_mouse := Vector2.INF
var _boops := 0


func update(delta: float) -> void:
	if not _playing():
		play.reset()
		_last_mouse = Vector2.INF
		return
	var screen := Vector2(DisplayServer.mouse_get_position())
	var moved := Vector2.ZERO if _last_mouse == Vector2.INF else (screen - _last_mouse) / Buddy.SCALE
	_last_mouse = screen
	var mouse := (screen - Vector2(buddy._window.position)) / Buddy.SCALE
	var head := buddy._head_position()
	var companion: Rect2 = buddy._companion_box if buddy._trick.is_empty() else Rect2()
	match play.update(delta, mouse, moved, head, buddy.facing, companion, buddy._mouse_on_vehicle()):
		"boop":
			_boop(mouse)
		"pounce":
			_pounce()
		"whoa":
			_whoa(head)


## Where the pilot's eyes look (see PointerPlay.glance).
func glance() -> Vector2:
	return play.glance if _playing() else Vector2.ZERO


func _playing() -> bool:
	return GameState.settings.get("pointer_play", true) and buddy.state == Buddy.State.ACTIVE \
			and not buddy._taking_photo and not buddy.is_out_of_the_way() and DisplayServer.get_name() != "headless" \
			and not buddy._mouse_over_other_window()


func _boop(at: Vector2) -> void:
	_boops += 1
	buddy._idle_time = 0.0
	buddy.squash(-0.2)
	buddy.spawn_text("boop!", at + Vector2(0, -3), Vector2(0, -8), 1.0)
	buddy._particles.append({pos = at, vel = Vector2(0, -12), age = 0.0, life = 1.2, color = Buddy.HEART, heart = true,
			front = true})
	Sfx.play("plop")
	if _boops % BOOP_SAY_EVERY == 1:
		buddy.say(GameState.to_you(BOOP_LINES.pick_random()), 1.8)


func _pounce() -> void:
	var kind: String = GameState.equipped("pet").get("kind", "")
	var voice: Array = Companion.VOICES.get(kind, ["!", "pick"])
	# Forward is the way the ride faces; behind it, it turns round first.
	var move := "pounce" if play.pounce_side * buddy.facing >= 0.0 else "pounce_back"
	buddy.companion_does(move, voice[0])
	Sfx.play(voice[1])


func _whoa(head: Vector2) -> void:
	buddy.squash(0.25)
	buddy.spawn_text(WHOA_LINES.pick_random(), head + Vector2(0, -8), Vector2(0, -6), 1.0)
