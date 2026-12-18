extends SceneTree
## Film tool (not part of the game), written by Claude for the A10 GDD film: a
## SCRIPTED-INPUT Movie Maker capture of the unchanged game at 2c48f55. Run WINDOWED on
## an isolated copy (git archive 2c48f55 godot; window override 3840x2160 only):
##   HOME=<scratch-home-film2> godot --path <copy>/godot --resolution 3840x2160 \
##     --disable-vsync --always-on-top --write-movie <dir>/frame.png --fixed-fps 60 \
##     --script res://film_a10_play.gd -- --film_case=<name>
## The same command with --headless (and no --write-movie) is the trial run.
##
## What it does:
##   - instantiates the unchanged game/main.tscn; main keeps its own brain, menus and
##     save store (under --script main gives the store an empty path: saving off);
##   - sends KEY EVENTS ONLY, through Input.parse_input_event, on the physics frames in
##     the case's schedule below; it sets no game state and never calls the brain;
##   - logs one line per physics frame (round state, pause, prop room, focus, both
##     fighters, the overlays, the key) so every film frame can be traced;
##   - checks the case's expected states and quits 1 if one is missing.
## Movie frame n = physics frame n (fixed 60 fps, one physics tick per frame).

const CASES := {
	# frame: [[key, down], ...]
	"front_door": {
		"frames": 1560,
		"events": [[150, "ENTER"], [240, "F3"], [255, "D+"], [300, "D-"],
			[320, "J"], [380, "J"], [450, "K"], [560, "S+"], [700, "S-"],
			[780, "ESCAPE"], [960, "DOWN"], [1020, "ENTER"],
			[1230, "ESCAPE"], [1290, "DOWN"], [1320, "DOWN"], [1380, "ENTER"]],
	},
	"f2_overlay": {
		"frames": 900,
		"events": [[60, "ENTER"], [150, "F2"], [200, "D+"], [240, "D-"], [270, "J"], [330, "J"], [420, "K"]],
	},
	"prop_room": {
		"frames": 1800,
		"events": [[90, "DOWN"], [150, "ENTER"], [1000, "SPACE"]],
	},
}
const KEYS := {"ENTER": KEY_ENTER, "ESCAPE": KEY_ESCAPE, "DOWN": KEY_DOWN, "UP": KEY_UP,
	"F2": KEY_F2, "F3": KEY_F3, "J": KEY_J, "K": KEY_K, "S": KEY_S, "D": KEY_D, "A": KEY_A, "SPACE": KEY_SPACE}

var args := {}
var main
var frame := 0
var sched := {}          # frame -> [[keycode, down]]
var seen := {}           # facts for the checks
var case_name := ""
var total := 0
var sent_keys := 0       # key events this driver sent
var got_keys := 0        # key events the window received (ours plus any real ones)
var foreign := []        # [frame, event text] for any event that is not ours

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"):
			var kv := a.substr(2).split("=", true, 1)
			args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	case_name = args.get("film_case", "")
	if not CASES.has(case_name):
		print("FILM unknown case %s" % case_name)
		quit(1)
		return
	var c: Dictionary = CASES[case_name]
	total = c.frames
	for ev in c.events:
		var f: int = ev[0]
		var name: String = ev[1]
		var add := func(at: int, code: int, down: bool):
			if not sched.has(at): sched[at] = []
			sched[at].append([code, down])
		if name.ends_with("+"):
			add.call(f, KEYS[name.trim_suffix("+")], true)
		elif name.ends_with("-"):
			add.call(f, KEYS[name.trim_suffix("-")], false)
		else:                       # a tap: down on f, up on f+1
			add.call(f, KEYS[name], true)
			add.call(f + 1, KEYS[name], false)
	print("FILM case %s frames %d events %s" % [case_name, total, c.events])
	main = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	root.window_input.connect(_on_window_input)
	physics_frame.connect(_tick)

## Purity check (added 2026-12-18 after the first windowed front_door take started the
## fight at frame 134, before the scripted Enter at 150, likely a real click or key on the
## always-on-top window): every input event the window receives is counted. Key events
## beyond the ones this driver sent, and any mouse button or key event outside the
## schedule, are listed and fail the case.
func _on_window_input(e: InputEvent) -> void:
	if e is InputEventKey:
		got_keys += 1
		var ok := false
		# a key sent in _tick on frame f reaches the window after the counter moved on (f + 1)
		for ev in sched.get(frame - 1, []) + sched.get(frame, []):
			if ev[0] == e.physical_keycode and ev[1] == e.pressed: ok = true
		if not ok:
			foreign.append([frame, e.as_text()])
	elif e is InputEventMouseButton or e is InputEventScreenTouch:
		foreign.append([frame, e.as_text()])
	elif e is InputEventMouseMotion:
		seen["mouse_motion"] = true

func _tick() -> void:
	for ev in sched.get(frame, []):
		var k := InputEventKey.new()
		k.physical_keycode = ev[0] as Key
		k.keycode = ev[0] as Key
		k.pressed = ev[1]
		Input.parse_input_event(k)
		sent_keys += 1
		print("KEY frame %d %s %s" % [frame, OS.get_keycode_string(ev[0]), "down" if ev[1] else "up"])
	_log()
	frame += 1
	if frame >= total:
		_finish()

func _log() -> void:
	var b = main.bolt
	var r = main.rivet
	var fo := ""
	var owner = root.gui_get_focus_owner()
	if owner != null:
		fo = owner.name
	var keyy := "-"
	if main.in_prop_room and main.prop_room != null and main.prop_room.key != null:
		var k: RigidBody3D = main.prop_room.key
		keyy = "y %.4f v %.4f sleep %s" % [k.global_position.y, k.linear_velocity.length(), k.sleeping]
	var line := "F %d round %d paused %s prop %s focus %s | bolt %s x %.1f wind %.1f hp %.0f | rivet %s x %.1f wind %.1f hp %.0f | ai %s frames %s | key %s" % [
		frame, main.round_state, main.paused, main.in_prop_room, fo,
		Fighter.S.keys()[b.state], b.position.x, b.wind, b.hp,
		Fighter.S.keys()[r.state], r.position.x, r.wind, r.hp,
		main.ai_overlay.visible, main.frame_overlay.visible, keyy]
	print(line)
	seen["round_%d" % main.round_state] = true
	if main.paused: seen["paused"] = true
	if main.paused and fo != "": seen["focus_" + fo] = true
	if main.in_prop_room: seen["prop"] = true
	if main.frame_overlay.visible: seen["f3"] = true
	if main.ai_overlay.visible: seen["f2"] = true
	if main.round_state == 0 and seen.has("round_2") and not main.in_prop_room: seen["back_to_title"] = true
	if main.in_prop_room and main.prop_room != null and main.prop_room.key != null and main.prop_room.key.sleeping: seen["key_asleep"] = true

func _finish() -> void:
	var want: Array = {
		"front_door": ["round_2", "f3", "paused", "focus_ResumeButton", "focus_RestartButton", "focus_TitleButton", "back_to_title"],
		"f2_overlay": ["round_2", "f2"],
		"prop_room": ["prop", "key_asleep"],
	}[case_name]
	var missing := []
	for w in want:
		if not seen.has(w): missing.append(w)
	print("FILM input sent_keys %d got_keys %d foreign %s mouse_motion %s" % [sent_keys, got_keys, foreign, seen.has("mouse_motion")])
	if got_keys != sent_keys or not foreign.is_empty():
		missing.append("pure_input")
	print("FILM %s %s seen %s missing %s" % [case_name, "PASS" if missing.is_empty() else "FAIL", seen.keys(), missing])
	quit(0 if missing.is_empty() else 1)
