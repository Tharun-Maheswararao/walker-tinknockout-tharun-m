extends SceneTree
## A10 Run 2: the save rules of CHANGE-BRIEF.md §3, through SaveStore's public API
## and through the real game. Written by Claude.
##   HOME="$PWD/../scratch-home" ./scripts/run-test.sh test_save_store.gd 60
## Reads only (test contract, brief §2): the bytes on disk at an INJECTED path, the
## store's public fields (best_win_s, read_only, status, last_warning), and what
## main shows (best_text, last_win_s). It never calls a _private helper.
## Files live in a fresh folder under OS.get_temp_dir(), never in user://.
## Groups: RT round trip, MI missing, CO corrupt, NV newer version (read first),
## UW unwritable, GM the game (timer, who counts, test mode).
## Exit code = number of failed checks.

var checks := 0
var failures := 0
var groups := {}
var dir := ""

func ok(cond: bool, msg: String, group: String) -> void:
	checks += 1
	if not groups.has(group):
		groups[group] = [0, 0]
	groups[group][0 if cond else 1] += 1
	print(("  PASS  " if cond else "  FAIL  ") + msg)
	if not cond:
		failures += 1

func _initialize() -> void:
	print("test_save_store: save rules (CHANGE-BRIEF.md §3)")
	dir = OS.get_temp_dir().path_join("tinknockout-save-tests-%d" % OS.get_process_id())
	DirAccess.make_dir_recursive_absolute(dir)
	print("  scratch folder: " + dir)
	await process_frame
	round_trip()
	missing()
	corrupt()
	newer()
	unwritable()
	await game()
	for g in groups:
		print("  group %-3s %d passed, %d failed" % [g, groups[g][0], groups[g][1]])
	print("\n%d checks, %d failed" % [checks, failures])
	quit(failures)

func p(name: String) -> String:
	return dir.path_join(name)

func write(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()

func read(path: String) -> String:
	return FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else "<none>"

func parsed(path: String):
	return JSON.parse_string(read(path))

# ---------------------------------------------------------------- RT
func round_trip() -> void:
	print("\nRT round trip")
	var path := p("rt/save.json")
	var s := SaveStore.new(path)
	ok(s.load_save() == "missing" and s.best_win_s == null, "RT a new path loads as missing with no best", "RT")
	ok(s.record_win(42.5), "RT the first win is a new best", "RT")
	var d = parsed(path)
	ok(d is Dictionary and d.get("version") == 1.0 and d.get("best_win_s") == 42.5, "RT the file holds version 1 and best 42.5: %s" % read(path).strip_edges().replace("\n", ""), "RT")
	ok(not FileAccess.file_exists(path + ".tmp"), "RT no .tmp file is left after the rename", "RT")
	var s2 := SaveStore.new(path)
	ok(s2.load_save() == "ok" and s2.best_win_s == 42.5, "RT a second store (a relaunch) reads best 42.5", "RT")
	var before := read(path)
	ok(not s2.record_win(50.0) and read(path) == before, "RT a slower win is not a best and the file is unchanged", "RT")
	ok(s2.record_win(30.25) and parsed(path).best_win_s == 30.25, "RT a faster win replaces the best: 30.25", "RT")
	write(path, '{"version": 1, "best_win_s": 20.0, "note": "kept"}')
	var s3 := SaveStore.new(path)
	s3.load_save()
	s3.record_win(10.0)
	ok(parsed(path).get("note") == "kept", "RT an unknown key in a valid file is kept on the next write", "RT")

# ---------------------------------------------------------------- MI
func missing() -> void:
	print("\nMI missing file")
	var path := p("mi/deeper/save.json")
	var s := SaveStore.new(path)
	ok(s.load_save() == "missing" and s.last_warning == "" and not s.read_only, "MI missing: no warning, not read-only", "MI")
	ok(s.record_win(12.0) and FileAccess.file_exists(path), "MI the first best creates the folder and the file", "MI")
	var off := SaveStore.new("")
	ok(off.load_save() == "off" and off.record_win(5.0) and off.status == "off", "MI an empty path is saving OFF: a best is kept in memory, nothing written", "MI")

# ---------------------------------------------------------------- CO
func corrupt() -> void:
	print("\nCO corrupt files: warn, keep live state, play on; replaced only by a new best")
	var cases := {
		"garbage": "this is not json {",
		"array": "[1, 2, 3]",
		"no_version": '{"best_win_s": 10.0}',
		"version_string": '{"version": "1", "best_win_s": 10.0}',
		"version_fraction": '{"version": 1.5, "best_win_s": 10.0}',
		"version_zero": '{"version": 0, "best_win_s": 10.0}',
		"best_string": '{"version": 1, "best_win_s": "fast"}',
		"best_negative": '{"version": 1, "best_win_s": -3}',
		"best_too_big": '{"version": 1, "best_win_s": 99999}',
		"best_missing": '{"version": 1}',
		"empty_file": "",
	}
	for name in cases:
		var path := p("co/%s.json" % name)
		write(path, cases[name])
		var s := SaveStore.new(path)
		var st := s.load_save()
		ok(st == "corrupt" and s.last_warning != "" and s.best_win_s == null and read(path) == cases[name],
			"CO %s: status %s, warned, no best, file untouched by the load" % [name, st], "CO")
	# live state is not changed by a file that fails validation
	var path := p("co/live.json")
	write(path, '{"version": 1, "best_win_s": 20.0}')
	var s := SaveStore.new(path)
	s.load_save()
	write(path, '{"version": 1, "best_win_s": "bad"}')
	ok(s.load_save() == "corrupt" and s.best_win_s == 20.0, "CO a corrupt reload leaves the live best (20.0) as it was", "CO")
	# the corrupt file is kept aside when the first new best replaces it
	var path2 := p("co/replace.json")
	write(path2, "junk")
	var s2 := SaveStore.new(path2)
	s2.load_save()
	ok(s2.record_win(33.0) and parsed(path2).best_win_s == 33.0 and read(path2 + ".corrupt") == "junk",
		"CO a new best replaces the corrupt file and keeps its bytes in .corrupt", "CO")

# ---------------------------------------------------------------- NV
func newer() -> void:
	print("\nNV newer version: read first, never overwritten")
	var path := p("nv/save.json")
	var text := '{"version": 2, "best_win_s": 1.0, "levels": [1, 2]}'
	write(path, text)
	var s := SaveStore.new(path)
	ok(s.load_save() == "newer" and s.read_only and s.best_win_s == null and s.last_warning != "",
		"NV version 2: status newer, read-only, warned, live best not taken from it", "NV")
	ok(s.record_win(10.0) and s.best_win_s == 10.0, "NV a win is still a best for the session", "NV")
	ok(read(path) == text and not FileAccess.file_exists(path + ".tmp"), "NV the version-2 file is byte-for-byte unchanged after the best", "NV")
	# version is read before any other field: a v2 file whose v1 fields are invalid is NEWER, not corrupt
	var path2 := p("nv/order.json")
	var text2 := '{"best_win_s": "not a number", "version": 3}'
	write(path2, text2)
	var s2 := SaveStore.new(path2)
	ok(s2.load_save() == "newer", "NV version is read first: invalid v1 fields in a v3 file give newer, not corrupt", "NV")
	s2.record_win(9.0)
	ok(read(path2) == text2, "NV ... and that file is not overwritten either", "NV")

# ---------------------------------------------------------------- UW
func unwritable() -> void:
	print("\nUW unwritable: warn, keep the best in memory, play on")
	write(p("uw_file"), "a regular file")
	var s := SaveStore.new(p("uw_file/save.json"))    # its folder is a file: cannot be created
	s.load_save()
	ok(s.record_win(15.0) and s.best_win_s == 15.0 and s.status == "unwritable" and s.last_warning != "",
		"UW folder cannot be created: best 15.0 kept, status %s, warned" % s.status, "UW")
	DirAccess.make_dir_recursive_absolute(p("uw_dir/save.json"))  # the save path is a folder: rename fails
	var s2 := SaveStore.new(p("uw_dir/save.json"))
	s2.load_save()
	ok(s2.record_win(16.0) and s2.status == "unwritable" and s2.last_warning != "",
		"UW rename over a folder fails: status %s, warned" % s2.status, "UW")
	ok(not FileAccess.file_exists(p("uw_dir/save.json.tmp")), "UW the .tmp file is removed after the failed rename", "UW")

# ---------------------------------------------------------------- GM
class Still:      # stand-in brain: Rivet does nothing (the usual test seam)
	var me
	var pop_cd := 0.0
	func think(_dt): me.intent = {"move": 0, "jab": false, "cutlass": false, "pop": false, "block": false, "rewind": false}

class Jabber:     # stand-in brain: Rivet jabs on his first think
	var me
	var pop_cd := 0.0
	var n := 0
	func think(_dt):
		me.intent = {"move": 0, "jab": n == 0, "cutlass": false, "pop": false, "block": false, "rewind": false}
		n += 1

func key(code: int, down: bool) -> void:
	var k := InputEventKey.new()
	k.physical_keycode = code as Key
	k.pressed = down
	Input.parse_input_event(k)

## Loads main, injects `path`, sets up a one-hit round. Returns main in INTRO.
func setup(path: String, brain, bolt_hp := 100.0, rivet_hp := 5.0) -> Node:
	var main = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.save = SaveStore.new(path)
	main.save.load_save()
	main.brain = brain
	brain.me = main.rivet
	main._set_round(main.R.INTRO)
	main.bolt.position.x = 280.0      # SETUP
	main.rivet.position.x = 324.0     # SETUP
	main.bolt.hp = bolt_hp            # SETUP
	main.rivet.hp = rivet_hp          # SETUP
	return main

func until(main, state: int, limit := 600) -> int:
	var f := 0
	while main.round_state != state and f < limit:
		await physics_frame
		f += 1
	return f

func bolt_jab(main) -> void:
	key(KEY_J, true)
	await physics_frame
	key(KEY_J, false)

func game() -> void:
	print("\nGM the game: the timer, who counts, test mode")
	# test mode: a --script session has saving off
	var m0 = load("res://game/main.tscn").instantiate()
	root.add_child(m0)
	await process_frame
	ok(m0.save.path == "" and m0.save.status == "off", "GM under --script main's save path is empty (saving off)", "GM")
	ok(m0.best_text() == "No best yet", "GM HUD text with no best: '%s'" % m0.best_text(), "GM")
	m0.queue_free()
	await process_frame

	# a Bolt win is timed in FIGHT ticks and saved
	var path := p("gm/save.json")
	var main = await setup(path, Still.new())
	await until(main, main.R.FIGHT)
	await bolt_jab(main)
	await until(main, main.R.KO)
	var expect: float = main.fight_ticks / 60.0
	ok(main.winner == main.bolt and main.last_win_s == expect, "GM Bolt wins in %d FIGHT ticks: last_win_s %s = ticks/60" % [main.fight_ticks, str(main.last_win_s)], "GM")
	ok(main.last_win_new_best and parsed(path) is Dictionary and absf(parsed(path).best_win_s - expect) < 1e-9, "GM the win is written as the best: %s" % read(path).strip_edges().replace("\n", ""), "GM")
	ok(main.best_text() == "Fastest win: %.2f s" % expect, "GM HUD text: '%s'" % main.best_text(), "GM")
	var relaunch := SaveStore.new(path)
	relaunch.load_save()
	ok(absf(relaunch.best_win_s - expect) < 1e-9 and not relaunch.record_win(expect), "GM after a relaunch the stored best reads back within 1e-9 s, and equalling it is not a new best", "GM")
	ok(relaunch.record_win(expect - 1.0 / 60.0), "GM ... while one tick faster is a new best", "GM")
	main.queue_free()
	await process_frame

	# pause does not count
	var path2 := p("gm/pause.json")
	var m2 = await setup(path2, Still.new())
	await until(m2, m2.R.FIGHT)
	key(KEY_P, true); await physics_frame; key(KEY_P, false)
	for i in 90:
		await physics_frame
	var paused_seen: bool = m2.paused
	key(KEY_P, true); await physics_frame; key(KEY_P, false)
	await physics_frame
	await bolt_jab(m2)
	await until(m2, m2.R.KO)
	ok(paused_seen and m2.fight_ticks < 60 and m2.last_win_s == m2.fight_ticks / 60.0,
		"GM 90 frames of pause add nothing: %d FIGHT ticks, %.3f s" % [m2.fight_ticks, m2.last_win_s if m2.last_win_s != null else -1.0], "GM")
	m2.queue_free()
	await process_frame

	# a Rivet win saves nothing
	var path3 := p("gm/rivet.json")
	var m3 = await setup(path3, Jabber.new(), 5.0, 100.0)
	m3.rivet.facing = -1
	await until(m3, m3.R.KO)
	ok(m3.winner == m3.rivet and m3.last_win_s == null and not FileAccess.file_exists(path3), "GM a Rivet win writes no file", "GM")
	m3.queue_free()
	await process_frame

	# a --scenario round saves nothing
	var path4 := p("gm/scenario.json")
	var m4 = await setup(path4, Still.new())
	m4.scenario = "close_startup_threat"   # as -- --scenario=... would set it
	await until(m4, m4.R.FIGHT)
	await bolt_jab(m4)
	await until(m4, m4.R.KO)
	ok(m4.winner == m4.bolt and m4.last_win_s == null and not FileAccess.file_exists(path4), "GM a Bolt win in a --scenario round writes no file", "GM")
	m4.queue_free()
	await process_frame
