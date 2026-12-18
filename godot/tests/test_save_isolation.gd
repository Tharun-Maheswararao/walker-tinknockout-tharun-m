extends SceneTree
## A10 Run 2: tests never touch the player's real save (CHANGE-BRIEF.md §3, test
## isolation). Written by Claude. macOS only, as verified for this project.
##   ./scripts/run-test.sh test_save_isolation.gd 60                        (real HOME)
##   HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_save_isolation.gd 60
## The REAL folder is computed from the macOS user name, not from HOME or user://,
## so a HOME override cannot hide a write to it:
##   /Users/<USER>/Library/Application Support/Godot/app_userdata/walker-tinknockout
## Checks:
##   I1 a session started with --script has saving off (main.save.path == "");
##   I2 a real Bolt win through main.tscn (real loop and key; stand-in Rivet) runs the save code
##      (last_win_s set) and leaves the real save file exactly as it was
##      (exists, size, MD5, modified time), and writes no save file to user://;
##   I3 with HOME overridden, user:// is NOT the real folder (the backstop works).
## Exit code = number of failed checks.

const SAVE_NAME := "tin_knockout_save.json"
var checks := 0
var failures := 0

func ok(cond: bool, msg: String) -> void:
	checks += 1
	print(("  PASS  " if cond else "  FAIL  ") + msg)
	if not cond:
		failures += 1

class Still:
	var me
	var pop_cd := 0.0
	func think(_dt): me.intent = {"move": 0, "jab": false, "cutlass": false, "pop": false, "block": false, "rewind": false}

func real_dir() -> String:
	return "/Users/%s/Library/Application Support/Godot/app_userdata/walker-tinknockout" % OS.get_environment("USER")

func fingerprint(path: String) -> String:
	if not FileAccess.file_exists(path):
		return "absent"
	return "size %d md5 %s mtime %d" % [FileAccess.get_file_as_bytes(path).size(), FileAccess.get_md5(path), FileAccess.get_modified_time(path)]

func _initialize() -> void:
	print("test_save_isolation: no test writes the player's real save (%s)" % OS.get_name())
	if OS.get_name() != "macOS":
		print("  SKIP: the real-folder path is verified on macOS only")
		print("\n0 checks, 0 failed")
		quit(0)
		return
	var real_save := real_dir().path_join(SAVE_NAME)
	var user_save := OS.get_user_data_dir().path_join(SAVE_NAME)
	var before := fingerprint(real_save)
	var user_before := fingerprint(user_save)
	print("  real save:  %s (%s)" % [real_save, before])
	print("  user:// is: %s" % OS.get_user_data_dir())
	await process_frame

	var main = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	ok(main.save.path == "", "I1 under --script main's save path is empty: '%s'" % main.save.path)

	# I2: a real win through the real loop and the real key. Rivet gets the usual
	# stand-in brain (the real one blocks this jab by rule R2; this test is about the
	# save, not the AI). SETUP: Rivet at 5 hp next to Bolt.
	main.brain = Still.new()
	main.brain.me = main.rivet
	main._set_round(main.R.INTRO)
	main.bolt.position.x = 280.0      # SETUP
	main.rivet.position.x = 324.0     # SETUP
	main.rivet.hp = 5.0               # SETUP
	var f := 0
	while main.round_state != main.R.FIGHT and f < 300:
		await physics_frame
		f += 1
	var k := InputEventKey.new()
	k.physical_keycode = KEY_J
	k.pressed = true
	Input.parse_input_event(k)
	await physics_frame
	k = k.duplicate()
	k.pressed = false
	Input.parse_input_event(k)
	while main.round_state != main.R.KO and f < 900:
		await physics_frame
		f += 1
	ok(main.winner == main.bolt and main.last_win_s != null and main.last_win_new_best,
		"I2 Bolt won and the save code ran: last_win_s %s, new best %s, status '%s'" % [str(main.last_win_s), main.last_win_new_best, main.save.status])
	var after := fingerprint(real_save)
	ok(after == before, "I2 the real save file is unchanged: %s" % after)
	ok(fingerprint(user_save) == user_before, "I2 no save file was written to user:// (%s)" % fingerprint(user_save))
	main.queue_free()
	await process_frame

	var overridden := OS.get_environment("HOME") != "/Users/" + OS.get_environment("USER")
	if overridden:
		ok(OS.get_user_data_dir() != real_dir(), "I3 HOME is overridden, and user:// is not the real folder")
	else:
		print("  (I3 not run: HOME is the real home; run again with HOME=../scratch-home)")
	print("\n%d checks, %d failed" % [checks, failures])
	quit(failures)
