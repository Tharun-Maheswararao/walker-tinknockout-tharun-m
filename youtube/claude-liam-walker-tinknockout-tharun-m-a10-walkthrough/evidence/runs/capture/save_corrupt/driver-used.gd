extends Node
## Film tool (NOT part of the game), written by Claude for the A10 walkthrough film.
## A SCRIPTED-INPUT driver for Movie Maker captures of the unchanged game at 2c48f55.
##
## How it is loaded: as an AUTOLOAD, added to the project.godot of an isolated
## `git archive 2c48f55 godot` copy (with the 3840x2160 window override). It is NOT
## run with --script, because main.gd:save_path() turns saving off for every --script
## session; as an autoload the engine launches the game's own main scene
## (run/main_scene = res://game/main.tscn) exactly as a player's launch does, and the
## save is the game's real user:// file (moved to the scratch HOME by HOME=...).
## Without --film_case=<name> on the command line the node does nothing.
##
##   HOME=<scratch> godot --path <copy>/godot --resolution 3840x2160 --disable-vsync \
##        --always-on-top --write-movie <dir>/frame.png --fixed-fps 60 \
##        -- --film_case=<main|relaunch|restart> --film_log=<dir>
##   The same command with --headless (and no --write-movie) is the trial run.
##
## What it does:
##   - presses keys ONLY as InputEventKey events through Input.parse_input_event
##     (keycode and physical_keycode both set, so the GUI's ui_* actions and the
##     game's own actions, game/controls.gd, both see them);
##   - in a fight it plays Bolt with a fixed, deterministic policy that OBSERVES
##     positions, states, wind and hp to choose keys (a scripted player). It never
##     sets a position, state, hp, wind, velocity, save field or brain field, never
##     calls a game method, and never replaces Rivet's brain;
##   - logs every key edge (inputs.jsonl) and one row per FIGHT tick (ticks.txt);
##   - checks the case's expected result. On success it ends the take the way a
##     player does (the menu's Quit button); on failure it quits with exit code 1.
## A key parsed during tick t reaches the game on tick t+1 (buffered input is
## flushed at the start of the next frame).

var args := {}
var main
var t := 0                    # physics ticks since the driver started
var fight_f := -1             # FIGHT ticks (unpaused) in the current round
var round_no := 0
var held := {}                # keycode -> true while held
var inputs: Array = []        # jsonl lines
var rows: Array = []          # tick log lines
var events: Array = []        # notable events, printed and logged
var hits: Array = []
var mode := "fight"
var failed := ""
var r6_seen := -1
var empty_seen := -1
var paused_once := false
var pending := {}             # key name -> tick to release it (non-blocking taps)
var last_hp := {}
var throttle_ms := 0
## Foreign-input guard (added 2026-12-18 after the first `restart` take was resumed by an input the driver never
## sent): every key event the driver sends is queued here and ticked off when _input sees it. Any other key,
## mouse button, joypad or touch event fails the take at once; mouse motion is counted and reported.
var own_keys: Array = []
var foreign_motion := 0
var foreign_modifiers := 0   # CapsLock / Shift / Ctrl / Alt / Meta alone: bound to nothing in controls.gd; logged, not fatal
const MODIFIER_KEYS := [KEY_CAPSLOCK, KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META]
var finished := false
signal post_tick

const K := {"A": KEY_A, "D": KEY_D, "I": KEY_I, "S": KEY_S, "J": KEY_J, "K": KEY_K, "L": KEY_L,
	"ESC": KEY_ESCAPE, "ENTER": KEY_ENTER, "SPACE": KEY_SPACE, "UP": KEY_UP, "DOWN": KEY_DOWN,
	"F1": KEY_F1, "F2": KEY_F2, "F3": KEY_F3, "M": KEY_M, "N": KEY_N, "R": KEY_R}

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"):
			var kv := a.substr(2).split("=", true, 1)
			args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	if not args.has("film_case"):
		set_physics_process(false)
		return
	throttle_ms = int(args.get("film_throttle_ms", "0"))
	get_window().focus_exited.connect(func(): ev("WINDOW focus out (OS window focus left the game)"))
	get_window().focus_entered.connect(func(): ev("WINDOW focus in"))
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_physics_priority = 1000          # after main's _physics_process (priority 0)
	call_deferred("run")

func _physics_process(_dt: float) -> void:
	t += 1
	if throttle_ms > 0:
		OS.delay_msec(throttle_ms)   # wall-clock only: lets Movie Maker's PNG writer keep up (game time is fixed by --fixed-fps)
	if int(args.get("film_selftest_foreign", "-1")) == t:   # guard self-test: an event the driver does not queue
		var q := InputEventKey.new()
		q.keycode = KEY_Q
		q.physical_keycode = KEY_Q
		q.pressed = true
		Input.parse_input_event(q)
	for n in pending.keys():
		if t >= pending[n]:
			pending.erase(n)
			key(n, false)
	if main != null:
		if main.round_state == main.R.FIGHT and not main.paused:
			fight_f += 1
			_row()
	post_tick.emit()

func wait(n: int) -> void:
	for i in n:
		await post_tick

func key(name: String, down: bool) -> void:
	if held.get(name, false) == down and name in ["A", "D", "I", "S"]:
		return
	held[name] = down
	var k := InputEventKey.new()
	k.keycode = K[name] as Key
	k.physical_keycode = K[name] as Key
	k.pressed = down
	own_keys.append([int(K[name]), down])
	Input.parse_input_event(k)
	var rec := {"tick": t, "process_frame": Engine.get_process_frames(), "fight_tick_next": fight_f + 1,
		"round": main.round_state if main else -1, "key": name, "down": down}
	inputs.append(JSON.stringify(rec))

func _input(e: InputEvent) -> void:
	if not args.has("film_case") or finished:
		return
	if e is InputEventKey and not e.echo:
		var i := own_keys.find([int(e.physical_keycode), e.pressed])
		if i >= 0:
			own_keys.remove_at(i)
			return
	if e is InputEventKey and int(e.keycode) in MODIFIER_KEYS:
		foreign_modifiers += 1
		ev("FOREIGN modifier key (bound to nothing; counted, not fatal): %s pressed %s" % [e.as_text(), e.pressed])
		return
	if e is InputEventMouseMotion:
		foreign_motion += 1
		if foreign_motion == 1:
			ev("FOREIGN mouse motion (first; counted, not fatal): %s" % e.as_text())
		return
	ev("FOREIGN INPUT, not sent by the driver: %s %s" % [e.get_class(), e.as_text()])
	if failed == "":
		failed = "foreign input: %s %s" % [e.get_class(), e.as_text()]
	_finish()

## Press now, release 2 ticks later, without waiting (the policy keeps running).
func soft_tap(name: String) -> void:
	key(name, true)
	pending[name] = t + 2

func tap(name: String, hold := 2) -> void:
	key(name, true)
	await wait(hold)
	key(name, false)

func ev(s: String) -> void:
	var line := "EVENT tick %d frame %d fight_f %d: %s" % [t, Engine.get_process_frames(), fight_f, s]
	events.append(line)
	print(line)

func _row() -> void:
	var b: Fighter = main.bolt
	var r: Fighter = main.rivet
	for f in [b, r]:
		if last_hp.has(f.skin) and not is_equal_approx(last_hp[f.skin], f.hp):
			ev("HP %s %.1f -> %.1f (state %s)" % [f.skin, last_hp[f.skin], f.hp, Fighter.S.keys()[f.state]])
		last_hp[f.skin] = f.hp
	var br = main.brain
	var sc := ""
	for a in br.ACTIONS:
		if br.scores.get(a, 0.0) > 0.0:
			sc += "%s=%.2f " % [a, br.scores[a]]
	rows.append("F %d tick %d frame %d round %d | bolt %s t%.3f x %.1f wind %.1f hp %.1f face %d | rivet %s t%.3f x %.1f wind %.1f hp %.1f face %d | gap %.1f | choice %s retreating %s atk %.2f | mode %s held %s | %s" % [
		fight_f, t, Engine.get_process_frames(), round_no,
		Fighter.S.keys()[b.state], b.state_t, b.position.x, b.wind, b.hp, b.facing,
		Fighter.S.keys()[r.state], r.state_t, r.position.x, r.wind, r.hp, r.facing,
		absf(r.position.x - b.position.x), br.choice, br.retreating, maxf(br.cooldown, 0.0), mode,
		",".join(held.keys().filter(func(k): return held[k])), sc])

# ------------------------------------------------------------------ the takes
func run() -> void:
	main = get_tree().current_scene
	if main == null or not main.has_method("start_fight"):
		print("FILM FAIL: main scene not found")
		get_tree().quit(1)
		return
	print("FILM case %s args %s" % [args.film_case, args])
	print("FILM user_data_dir %s" % OS.get_user_data_dir())
	print("FILM save path %s exists %s best %s warning '%s'" % [main.save.path, FileAccess.file_exists(main.save.path) if main.save.path != "" else false, main.save.best_win_s, main.save.last_warning])
	print("FILM title text: %s" % main.best_text())
	main.bolt.hit_landed.connect(func(a, atk, bl): _hit(a, atk, bl))
	main.rivet.hit_landed.connect(func(a, atk, bl): _hit(a, atk, bl))
	match String(args.film_case):
		"main": await case_main()
		"relaunch": await case_relaunch()
		"restart": await case_restart()
		"extras": await case_extras()
		"title_only": await case_title_only()
		_:
			failed = "unknown case"
	_finish()

func _hit(a: Fighter, atk: String, bl: bool) -> void:
	var victim: Fighter = a.opponent
	hits.append([fight_f, a.skin, atk, bl])
	ev("HIT %s %s blocked %s -> %s hp %.1f (state %s) | rivet choice %s retreating %s" % [a.skin, atk, bl, victim.skin, victim.hp, Fighter.S.keys()[victim.state], main.brain.choice, main.brain.retreating])

func focus_is(n: String) -> bool:
	var ok: bool = main.menus.focused() == n
	if not ok:
		failed = "focus expected %s, got '%s' at tick %d" % [n, main.menus.focused(), t]
	return ok

## Title -> Start fight, through the focused button.
func start_from_title() -> void:
	if not focus_is("StartButton"):
		return
	await tap("ENTER")
	await wait(2)
	if main.round_state != main.R.INTRO:
		failed = "Enter on Start fight did not start INTRO"
		return
	round_no += 1
	fight_f = -1
	ev("round %d INTRO" % round_no)

func quit_from_title() -> void:
	await tap("DOWN")
	await wait(20)
	await tap("DOWN")
	await wait(40)
	if not focus_is("QuitButton"):
		return
	ev("Quit focused; pressing Enter (a real quit)")

func case_main() -> void:
	await wait(150)                                   # the title, as launched
	if args.has("film_skip_front"):                   # search runs only, never a capture
		await start_from_title()
		if failed != "":
			return
		await wait(20)
		await tap("F2")
		await fight_round(true)
		return
	await tap("DOWN")
	await wait(40)
	if not focus_is("PropRoomButton"):
		return
	await tap("ENTER")
	await wait(2)
	if not main.in_prop_room:
		failed = "Enter on Prop room did not open it"
		return
	ev("prop room open; the key drops")
	await wait(170)
	_prop_note("after first drop")
	await tap("SPACE")
	ev("Space: drop the key again")
	await wait(170)
	_prop_note("after second drop")
	await tap("ESC")
	await wait(2)
	ev("Esc: back to the title")
	if main.in_prop_room or not focus_is("PropRoomButton"):
		failed = failed if failed != "" else "Esc did not return to the title"
		return
	await wait(60)
	await tap("UP")
	await wait(30)
	await start_from_title()
	if failed != "":
		return
	await wait(20)
	await tap("F2")
	ev("F2: Rivet AI overlay on")
	await fight_round(true)
	if failed != "":
		return
	await wait(180)                                   # K.O. screen with the time
	await tap("ESC")
	await wait(2)
	ev("Esc on K.O.: title; it reads '%s'" % main.best_text())
	await wait(200)
	await quit_from_title()
	if failed != "":
		return
	if main.save.best_win_s == null:
		failed = "no best after a Bolt win"

func case_relaunch() -> void:
	await wait(240)
	ev("title after relaunch reads '%s'" % main.best_text())
	if main.save.best_win_s == null:
		failed = "relaunch shows no best"
		return
	await quit_from_title()

func case_restart() -> void:
	await wait(90)
	await start_from_title()
	if failed != "":
		return
	await wait(20)
	await tap("F2")
	ev("F2: Rivet AI overlay on")
	# Round 1: Bolt only blocks Rivet's attacks, so Rivet spends wind and starts retreating.
	var limit := 1800
	while not main.brain.retreating and fight_f < limit:
		_set_hold({"I": main.rivet.state in [Fighter.S.JAB, Fighter.S.CUTLASS] or absf(main.rivet.position.x - main.bolt.position.x) < 80.0})
		await post_tick
	_set_hold({})
	if not main.brain.retreating:
		failed = "Rivet never started retreating"
		return
	ev("Rivet retreating (wind %.1f); waiting 40 ticks" % main.rivet.wind)
	await wait(40)
	ev("before restart: retreating %s wind %.1f choice %s" % [main.brain.retreating, main.rivet.wind, main.brain.choice])
	await tap("ESC")
	await wait(2)
	if not main.paused or not focus_is("ResumeButton"):
		failed = failed if failed != "" else "Esc did not pause"
		return
	ev("paused: pause menu, Resume focused")
	await wait(90)
	await tap("DOWN")
	await wait(40)
	if not focus_is("RestartButton"):
		return
	await tap("ENTER")
	await wait(2)
	round_no += 1
	fight_f = -1
	ev("Restart round: round_state %d retreating %s cooldown %.2f rivet wind %.1f" % [main.round_state, main.brain.retreating, main.brain.cooldown, main.rivet.wind])
	if main.brain.retreating or main.round_state != main.R.INTRO:
		failed = "restart did not reset the round"
		return
	while fight_f < 150:
		await post_tick
	ev("restarted round, FIGHT tick 150: choice %s retreating %s" % [main.brain.choice, main.brain.retreating])
	await tap("ESC")
	await wait(80)
	await tap("DOWN")
	await wait(25)
	await tap("DOWN")
	await wait(50)
	if not focus_is("TitleButton"):
		return
	await tap("ENTER")
	await wait(2)
	if main.round_state != main.R.TITLE:
		failed = "Quit to title did not reach the title"
		return
	ev("Quit to title: title, focus %s" % main.menus.focused())
	await wait(120)
	await quit_from_title()

## A launch that only shows the title (save-rule takes: corrupt / newer file), then quits.
func case_title_only() -> void:
	await wait(240)
	ev("title reads '%s'; save warning '%s'; read_only %s" % [main.best_text(), main.save.last_warning, main.save.read_only])
	await quit_from_title()

## F1 hitboxes, M / N mute, Bolt's cutlass, a Rivet win (Bolt stops defending), R rematch,
## then pause, Quit to title, Quit.
func case_extras() -> void:
	await wait(60)
	await start_from_title()
	if failed != "":
		return
	await wait(20)
	await tap("F1")
	ev("F1: hitboxes on")
	while main.round_state != main.R.FIGHT:
		await post_tick
	await wait(30)
	await tap("M")
	ev("M: music off")
	await wait(70)
	await tap("N")
	ev("N: effects off")
	await wait(70)
	await tap("M")
	await wait(2)
	await tap("N")
	ev("M, N: music and effects back on")
	# Bolt walks in and swings the cutlass once
	var swung := false
	while not swung and fight_f < 600:
		var gap := absf(main.rivet.position.x - main.bolt.position.x)
		if gap > 70.0:
			_set_hold({"D": true})
		elif main.bolt.state in [Fighter.S.IDLE, Fighter.S.WALK]:
			_set_hold({})
			key("K", true)
			await post_tick
			key("K", false)
			swung = true
			ev("Bolt swings the cutlass at gap %.1f" % gap)
		else:
			_set_hold({})
		await post_tick
	_set_hold({})
	if not swung:
		failed = "Bolt never got close enough for the cutlass"
		return
	# Bolt stops defending: Rivet's brain plays the round out
	var limit := 4800
	while main.round_state != main.R.KO and fight_f < limit:
		await post_tick
	if main.round_state != main.R.KO or main.winner != main.rivet:
		failed = "Rivet did not win the round"
		return
	ev("K.O.: winner %s; last_win_s %s; best text '%s'" % [main.winner.skin, main.last_win_s, main.best_text()])
	await wait(150)
	await tap("R")
	await wait(2)
	if main.round_state != main.R.INTRO:
		failed = "R did not start a rematch"
		return
	round_no += 1
	fight_f = -1
	ev("R: rematch, ROUND 1 again")
	while fight_f < 60:
		await post_tick
	await tap("ESC")
	await wait(60)
	await tap("DOWN")
	await wait(20)
	await tap("DOWN")
	await wait(40)
	if not focus_is("TitleButton"):
		return
	await tap("ENTER")
	await wait(2)
	ev("Quit to title; title reads '%s'" % main.best_text())
	await wait(90)
	await quit_from_title()

func _prop_note(s: String) -> void:
	var pr = main.prop_room
	if pr == null:
		return
	ev("prop room %s: key bottom %.4f, lid top %.2f, on lid %s, sleeping %s, speed %.4f" % [s, pr.key_bottom(), pr.lid_top(), pr.key_on_lid(), pr.key.sleeping, pr.key.linear_velocity.length()])

# ------------------------------------------------------------------ Bolt's policy
func _set_hold(want: Dictionary) -> void:
	for k in ["A", "D", "I", "S"]:
		var w: bool = want.get(k, false)
		if held.get(k, false) != w:
			key(k, w)

## Plays one round to a K.O. Bolt's policy is fixed and deterministic, and it only
## observes the game to choose keys:
##   push:    walk into Rivet (bodies push each other, main._simulate) until he is at
##            his wall; Rivet does not walk then, so he keeps facing Bolt;
##   fight:   hold block against Rivet's attack while it is live and facing him; strike
##            when Rivet is open (attack recovery, rewinding, empty, or hurt with time
##            left) and in reach: the cutlass on a rewinding/empty Rivet, else the jab;
##            pop at a rewinding Rivet far away; otherwise close in;
##   the mistake (the failure this take is meant to show): before it has happened,
##            Bolt never stops to rewind, so he keeps striking a rewinding Rivet with
##            the last of his spring; the jab that takes him to 0 leaves him EMPTY
##            (fighter.gd: _attack ends in EMPTY at 0 wind);
##   recover: after that, rewind until LOW+20 wind; from then on, below LOW wind he
##            backs off to 170 px (or the wall) and rewinds to 90 (the core loop).
func fight_round(with_pause: bool) -> void:
	var low_w := float(args.get("film_low", "25"))
	var pause_at := int(args.get("film_pause_at", "-1"))
	var f3_on := int(args.get("film_f3_on", "-1"))
	var f3_off := int(args.get("film_f3_off", "-1"))
	var f2_off := int(args.get("film_f2_off", "-1"))   # main2: F2's panel covers the centre banners (PAUSED, K.O.)
	var limit := int(args.get("film_limit", "5400"))
	var push_to := float(args.get("film_push_to", "486"))
	var reach := float(args.get("film_reach", "74"))
	var open_pops := int(args.get("film_open_pops", "0"))
	var early_k := args.has("film_early_k")
	var mistake_done := false
	mode = "push" if push_to > 0.0 else "fight"
	var tap_cool := 0
	while true:
		await post_tick
		if main.round_state == main.R.KO:
			break
		if main.round_state != main.R.FIGHT or main.paused:
			continue
		if fight_f >= limit:
			failed = "no K.O. within %d FIGHT ticks" % limit
			_set_hold({})
			return
		if fight_f == f3_on or fight_f == f3_off:
			soft_tap("F3")
			ev("F3 pressed (frame-data overlay %s)" % ("on" if fight_f == f3_on else "off"))
		if fight_f == f2_off:
			soft_tap("F2")
			ev("F2 pressed (Rivet AI overlay off)")
		if with_pause and not paused_once and pause_at >= 0 and fight_f >= pause_at:
			paused_once = true
			soft_tap("ESC")                  # held keys stay held through the pause
			await wait(2)
			if not main.paused or not focus_is("ResumeButton"):
				failed = failed if failed != "" else "Esc did not pause"
				return
			ev("paused: pause menu, Resume focused")
			await wait(110)
			await tap("ENTER")
			await wait(2)
			if main.paused:
				failed = "Resume did not resume"
				return
			ev("Resume: fight continues")
			continue
		var b: Fighter = main.bolt
		var r: Fighter = main.rivet
		var dx := r.position.x - b.position.x
		var gap := absf(dx)
		var toward := 1 if dx > 0 else -1
		var mv_key := "D" if toward > 0 else "A"
		var away_key := "A" if toward > 0 else "D"
		var r_att := r.state == Fighter.S.JAB or r.state == Fighter.S.CUTLASS
		var r_live := false
		if r_att:
			var a: Dictionary = Fighter.ATTACKS[r.state]
			r_live = r.state_t < a.startup + a.active
		var r_soft := r.state in [Fighter.S.REWIND, Fighter.S.EMPTY]
		var r_open := (r_att and not r_live) or r_soft or (r.state == Fighter.S.HURT and r.stun - r.state_t > 0.12)
		var b_neutral := b.state in [Fighter.S.IDLE, Fighter.S.WALK]
		if b.state == Fighter.S.EMPTY and empty_seen < 0:
			empty_seen = fight_f
			ev("Bolt EMPTY at gap %.1f; rivet wind %.1f retreating %s facing bolt %s" % [gap, r.wind, main.brain.retreating, r.facing == -toward])
		if b.state == Fighter.S.EMPTY and main.brain.choice == "jab" and main.brain.retreating and r6_seen < 0:
			r6_seen = fight_f
			ev("R6: Rivet (retreating, wind %.1f) jabs the EMPTY Bolt at gap %.1f, jab %.2f" % [r.wind, gap, main.brain.scores.get("jab", 0.0)])
		tap_cool -= 1
		if b.state == Fighter.S.EMPTY and not mistake_done:
			mistake_done = true
			mode = "recover"
			ev("the mistake: Bolt ran his spring out (EMPTY)")
		if mode == "push" and r.position.x >= push_to:
			mode = "fight"
			ev("push done: rivet x %.1f facing %d" % [r.position.x, r.facing])
		if mode == "recover":
			if b.state in [Fighter.S.HURT, Fighter.S.EMPTY]:
				_set_hold({})
				continue
			if b.wind < low_w + 20.0:
				_set_hold({"S": true})
				continue
			mode = "fight"
		if mode == "backoff":
			var at_wall: bool = (b.position.x <= main.ARENA.x + 6.0) or (b.position.x >= main.ARENA.y - 6.0)
			if gap >= 170.0 or at_wall or b.wind <= 3.0:
				mode = "rewind"
			elif b_neutral:
				_set_hold({away_key: true})
				continue
		if mode == "rewind":
			if b.wind >= 90.0 or (r_att and gap < 90.0) or (r.state == Fighter.S.WALK and gap < 70.0):
				_set_hold({})
				mode = "fight"
			else:
				_set_hold({"S": true})
				continue
		# opening pops at long range (spends wind early; corks are real attacks)
		if open_pops > 0 and b_neutral and b.facing == toward and gap >= 150.0 and b.wind >= 30.0:
			if tap_cool <= 0:
				open_pops -= 1
				_set_hold({})
				key("L", true)
				await post_tick
				key("L", false)
				tap_cool = 30
			else:
				_set_hold({})
			continue
		# the mistake: Rivet is retreating but close and facing Bolt; Bolt spends the
		# last of his spring on a jab anyway, which leaves him EMPTY in reach
		if not mistake_done and main.brain.retreating and gap <= 64.0 and r.facing == -toward \
				and b.wind > 0.0 and b.wind <= Fighter.ATTACKS[Fighter.S.JAB].cost and b_neutral and b.facing == toward:
			_set_hold({})
			ev("the mistake begins: Bolt jabs with his last %.1f wind" % b.wind)
			key("J", true)
			await post_tick
			key("J", false)
			tap_cool = 4
			continue
		# push / fight
		if mistake_done and b.wind < low_w and b_neutral and mode == "fight":
			mode = "backoff"
			_set_hold({away_key: true})
			continue
		if r_live and gap < 100.0 and b.facing == toward and b.state in [Fighter.S.IDLE, Fighter.S.WALK, Fighter.S.BLOCK]:
			_set_hold({"I": true})
			continue
		if not b_neutral:
			_set_hold({})
			continue
		if b.facing != toward:
			_set_hold({mv_key: true})
			continue
		if mode != "push" and r_open and gap <= reach and tap_cool <= 0 and b.wind > 0.0:
			_set_hold({})
			var big := (r_soft or early_k) and b.wind >= 22.0
			key("K" if big else "J", true)
			await post_tick
			key("K" if big else "J", false)
			tap_cool = 4
			continue
		if r.state == Fighter.S.REWIND and gap >= 150.0 and b.wind >= 30.0 and tap_cool <= 0 and mistake_done:
			_set_hold({})
			key("L", true)
			await post_tick
			key("L", false)
			tap_cool = 4
			continue
		if mode == "push" or gap > 58.0:
			_set_hold({mv_key: true})
		else:
			_set_hold({})
	_set_hold({})
	ev("K.O.: winner %s; last_win_s %s new best %s; text '%s'" % [main.winner.skin, main.last_win_s, main.last_win_new_best, main.best_text()])
	if main.winner != main.bolt:
		failed = "Rivet won"

func _finish() -> void:
	if finished:
		return
	finished = true
	ev("guard: foreign mouse motion events %d; foreign modifier keys %d; driver key events not seen by _input %d" % [foreign_motion, foreign_modifiers, own_keys.size()])
	var dir := String(args.get("film_log", ""))
	var ok := failed == ""
	if String(args.film_case) == "main" and ok and (r6_seen < 0 or empty_seen < 0) and not args.has("film_no_r6_check"):
		failed = "no R6 punish of an EMPTY Bolt (empty %d, r6 %d)" % [empty_seen, r6_seen]
		ok = false
	print("FILM %s: %s %s at tick %d frame %d" % [args.film_case, "PASS" if ok else "FAIL", failed, t, Engine.get_process_frames()])
	if dir != "":
		DirAccess.make_dir_recursive_absolute(dir)
		for pair in [["inputs.jsonl", inputs], ["ticks.txt", rows], ["events.txt", events]]:
			var f := FileAccess.open(dir.path_join(pair[0]), FileAccess.WRITE)
			f.store_string("\n".join(pair[1]) + "\n")
			f.close()
	if ok:
		await tap("ENTER")        # a real Quit: the focused Quit button quits the game
		await wait(30)
		print("FILM FAIL: still running after Quit")
		get_tree().quit(2)
	else:
		get_tree().quit(1)
