extends SceneTree
## Film tool (not part of the game), written by Claude for the A9 film: a SCRIPTED-INPUT
## Movie Maker capture of Rivet's brain in the running game. Run WINDOWED on an
## isolated copy (git archive of the revision, window override 3840x2160 only):
##   godot --path <copy>/godot --resolution 3840x2160 --disable-vsync --always-on-top \
##         --write-movie <dir>/frame.png --fixed-fps 60 --script res://film_a9_play.gd \
##         -- --scenario=<name> --film_case=<name> --film_ticks=<n> [--film_j=2,32] [--film_f2]
##            [--film_hold=D:0:80,J:120:121]   (Bolt key KEY held from FIGHT tick a to b)
## The same command with --headless (and no --write-movie) is the trial run.
##
## What it does:
##   - instantiates the unchanged game/main.tscn; main keeps its own brain (never
##     replaced, never called by this script);
##   - the named scenario is applied by main itself (main.gd reads --scenario=, A9);
##     for a revision without that flag (ce488bd, the old brain), --film_setup=
##     bx,rx,rwind,rfacing,bhp sets those five values once during INTRO, printed as
##     SETUP (the same values and moment as the A9 tests' fresh(), a9_harness.gd);
##   - presses Enter (confirm) through the title, and F2 (debug_ai) during INTRO when
##     --film_f2 is given, both as key events through Input.parse_input_event;
##   - drives Bolt only with key events (J taps at the FIGHT ticks in --film_j; key holds
##     in --film_hold, each KEY:a:b pressed so it reaches the game on tick a and
##     released so the game no longer sees it on tick b; KEY is one of Bolt's keys);
##   - logs one line per FIGHT tick after both fighters stepped, plus every hit;
##   - checks the case's expected result and quits 1 if it is not there.
## FIGHT tick f = the (f+1)-th physics tick that began in FIGHT (unpaused), so it is
## the tick on which main called the brain for the (f+1)-th time. A key parsed at the
## end of tick f-1 reaches the game on tick f (a9_harness.gd TickLog, same rule).

var args := {}
var main
var pre: Pre
var post: Post
var hits: Array = []        # [f, attacker skin, attack, blocked]
var bolt_hp_end := -1.0

class Pre extends Node:
	var game
	var began_in_fight := false
	func _ready() -> void:
		process_physics_priority = -1000
	func _physics_process(_dt: float) -> void:
		began_in_fight = game.round_state == game.R.FIGHT and not game.paused

class Post extends Node:
	var game
	var pre
	var f := -1
	var rows: Array = []
	var schedule := {}       # fight tick -> [[keycode, pressed]], parsed at the end of tick-1
	func _ready() -> void:
		process_physics_priority = 1000
	func _physics_process(_dt: float) -> void:
		if not pre.began_in_fight:
			return
		f += 1
		var r = game.rivet
		var b = game.bolt
		var br = game.brain
		var sc = br.get("scores")
		var ch = br.get("choice")
		var it: Dictionary = r.intent
		var s := ""
		if sc is Dictionary and not sc.is_empty():
			for a in sc:
				s += "%s=%.2f " % [a, sc[a]]
		var ov = game.get("ai_overlay")
		var row := {"f": f, "rstate": r.state, "rwind": r.wind, "bhp": b.hp, "gap": absf(r.position.x - b.position.x),
			"intent": it.duplicate(), "choice": ch, "round": game.round_state, "ties": int(br.get("ties_broken")) if br.get("ties_broken") != null else 0}
		rows.append(row)
		print("F %d frame %d round %d rivet %s t %.3f x %.1f wind %.1f hp %.0f facing %d | bolt %s t %.3f x %.1f hp %.1f | gap %.1f | intent move %d jab %s cut %s pop %s block %s rewind %s | choice %s | pop_cd %s retreating %s ties %s | overlay %s | %s" % [
			f, Engine.get_process_frames(), game.round_state, Fighter.S.keys()[r.state], r.state_t, r.position.x, r.wind, r.hp, r.facing,
			Fighter.S.keys()[b.state], b.state_t, b.position.x, b.hp, absf(r.position.x - b.position.x),
			it.move, it.jab, it.cutlass, it.pop, it.block, it.rewind,
			ch if ch != null else "-", ("%.3f" % br.pop_cd) if br.get("pop_cd") != null else "-",
			br.get("retreating") if br.get("retreating") != null else "-", br.get("ties_broken") if br.get("ties_broken") != null else "-",
			(ov.visible if ov != null else "none"), s])
		for ev in schedule.get(f + 1, []):
			press(ev[0], ev[1])
	static func press(code: int, down: bool) -> void:
		var k := InputEventKey.new()
		k.physical_keycode = code as Key
		k.pressed = down
		Input.parse_input_event(k)

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"):
			var kv := a.substr(2).split("=", true, 1)
			args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	call_deferred("run")

func key_tap(code: int) -> void:
	for down in [true, false]:
		Post.press(code, down)
		await physics_frame

func run() -> void:
	var case_name: String = args.get("film_case", "")
	var n := int(args.get("film_ticks", "300"))
	print("FILM case %s scenario %s ticks %d args %s" % [case_name, args.get("scenario", "-"), n, args])
	main = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await physics_frame
	pre = Pre.new()
	pre.game = main
	main.add_child(pre)
	post = Post.new()
	post.game = main
	post.pre = pre
	main.add_child(post)
	for f in [main.bolt, main.rivet]:
		f.hit_landed.connect(func(a, atk, bl):
			hits.append([post.f, a.skin, atk, bl])
			print("HIT F %d %s %s blocked %s" % [post.f, a.skin, atk, bl]))
	for t in String(args.get("film_j", "")).split(",", false):
		var ft := int(t)
		for pair in [[ft, true], [ft + 1, false]]:
			if not post.schedule.has(pair[0]):
				post.schedule[pair[0]] = []
			post.schedule[pair[0]].append([KEY_J, pair[1]])
	const HOLD_KEYS := {"A": KEY_A, "D": KEY_D, "J": KEY_J, "K": KEY_K, "L": KEY_L, "I": KEY_I, "S": KEY_S}
	for spec in String(args.get("film_hold", "")).split(",", false):
		var p := spec.split(":")
		if p.size() != 3 or not HOLD_KEYS.has(p[0]) or int(p[2]) <= int(p[1]):
			print("FILM FAIL: bad --film_hold entry %s" % spec)
			quit(1)
			return
		for pair in [[int(p[1]), true], [int(p[2]), false]]:
			if not post.schedule.has(pair[0]):
				post.schedule[pair[0]] = []
			post.schedule[pair[0]].append([HOLD_KEYS[p[0]], pair[1]])
		print("INPUT hold %s on FIGHT ticks %s..%d" % [p[0], p[1], int(p[2]) - 1])
	for i in 30:                                       # hold the title on screen
		await physics_frame
	print("INPUT Enter (confirm) at frame %d" % Engine.get_process_frames())
	await key_tap(KEY_ENTER)                           # TITLE -> INTRO
	if main.round_state != main.R.INTRO:
		print("FILM FAIL: Enter did not start INTRO (round %d)" % main.round_state)
		quit(1)
		return
	if args.has("film_setup"):
		var v := String(args.film_setup).split(",")
		main.bolt.position.x = float(v[0])     # SETUP
		main.rivet.position.x = float(v[1])    # SETUP
		main.rivet.wind = float(v[2])          # SETUP
		main.rivet.facing = int(v[3])          # SETUP
		main.bolt.hp = float(v[4])             # SETUP
		print("SETUP during INTRO at frame %d: bolt x %s rivet x %s rivet wind %s rivet facing %s bolt hp %s" % [Engine.get_process_frames(), v[0], v[1], v[2], v[3], v[4]])
	for i in 20:
		await physics_frame
	if args.has("film_f2"):
		print("INPUT F2 (debug_ai) at frame %d" % Engine.get_process_frames())
		await key_tap(KEY_F2)
	var guard := 0
	var ko_frames := 0
	while post.f < n - 1 and guard < n + 600 and ko_frames < 120:   # a KO stops the brain: hold 2 s of it, then stop
		await physics_frame
		guard += 1
		if main.round_state == main.R.KO:
			ko_frames += 1
	bolt_hp_end = main.bolt.hp
	var ok := check(case_name)
	print("FILM %s: %s after %d FIGHT ticks, frame %d" % [case_name, "PASS" if ok else "FAIL", post.f + 1, Engine.get_process_frames()])
	quit(0 if ok else 1)

func first(pred: Callable) -> int:
	for r in post.rows:
		if pred.call(r):
			return r.f
	return -1

func check(c: String) -> bool:
	var rows: Array = post.rows
	if rows.is_empty():
		print("  no FIGHT ticks")
		return false
	var bolt_hits := hits.filter(func(h): return h[1] == "bolt")
	match c:
		"close_new":
			print("  Bolt hits %s" % [bolt_hits])
			return bolt_hits.size() >= 2 and bolt_hits[0][3] and bolt_hits[1][3]
		"close_old":
			print("  Bolt hits %s" % [bolt_hits])
			return bolt_hits.size() >= 2 and not bolt_hits[0][3] and bolt_hits[1][3]
		"low_wind_retreat":
			var rw := first(func(r): return r.intent.rewind)
			var full := first(func(r): return r.rwind >= 90.0)
			print("  f0 choice %s; first rewind intent F %d; wind >= 90 at F %d" % [rows[0].choice, rw, full])
			return rows[0].choice == "retreat" and rw > 0 and full > rw
		"long_range_pop":
			var p := first(func(r): return r.intent.pop)
			print("  first pop intent F %d (choice %s)" % [p, rows[0].choice])
			return p == 0
		"natural_tie":
			var t := first(func(r): return r.ties > 0)
			print("  first tie F %d" % t)
			return t >= 0
		"low_hp_finisher":
			var j := first(func(r): return r.intent.jab)
			print("  first jab intent F %d; bolt hp at end %.1f; round %d" % [j, bolt_hp_end, main.round_state])
			return j >= 0 and bolt_hp_end <= 0.0
	print("  unknown case")
	return false
