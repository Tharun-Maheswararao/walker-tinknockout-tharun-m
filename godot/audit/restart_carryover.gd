extends "res://tests/a9_harness.gd"
## A10 audit 1 (CHANGE-BRIEF.md §7, first prediction). Written by Claude, Run 1.
##
## Question: is a round that starts after a restart the same, for Rivet's brain,
## as the first round after launch? A9's tests always build a fresh main.tscn, so
## they cannot see what the brain carries from one round into the next. The brain
## is created once (main.gd:82) and _reset_fighters() resets only pop_cd and the
## RNG (main.gd:116-119). Its other fields, `retreating`, `cooldown` and `combo`,
## are never reset.
##
## Three runs. Each new round gets the SAME Bolt fixture: hold D for 30 ticks, then
## stand still, never attack. Each records Rivet's intent and choice for 240 ticks
## of the new round's FIGHT:
##   FRESH      a fresh main.tscn, round 1.
##   REMATCH    round 1 = scenario low_hp_finisher (Rivet KOs a 5 hp Bolt with a
##              jab), then the REAL R key -> INTRO -> FIGHT (main.gd:139-141).
##   RESTART    round 1 = R1's setup (Rivet at 26 wind jabs and starts retreating),
##              then, mid-fight at think 60, the reset the pause menu's "Restart
##              round" calls (_reset_fighters() + INTRO), called directly.
##   MENU       (added in Run 3) the same, through the real pause menu by keys:
##              Esc, Down, Enter.
## A control run, FRESH2, must equal FRESH tick for tick, or the audit is broken.
##
## Output: the brain's carried fields at the new round's first think, the first
## tick where the intent differs from FRESH, and each run's first attack tick.
## This is a measurement, not a test: exit code = setup problems only.
##   timeout 120 godot --headless --fixed-fps 60 --path godot --script res://audit/restart_carryover.gd

const N := 240
var problems := 0

## The A9 Spy hides pop_cd and reseed() from main, so _reset_fighters() would
## silently skip both (main.gd:116-119 test `brain.get("pop_cd")` and
## `has_method("reseed")`). v1 of this audit used the plain Spy and read pop_cd 0.50
## right after a reset (evidence/a10/audit/restart_carryover_v1.log). This Spy
## forwards both, so main resets the real brain exactly as it would unwrapped.
class FwdSpy extends Spy:
	var pop_cd:
		get: return inner.pop_cd
		set(v): inner.pop_cd = v
	func reseed() -> void:
		inner.reseed()
	func new_round() -> void:          # A10 Run 7: forward the new reset too (v5 lacked it)
		if inner.has_method("new_round"):
			inner.new_round()

func _initialize() -> void:
	print("audit restart_carryover: does a new round start like round 1, for the brain?")
	await process_frame
	var fresh_a = await run_fresh()
	var fresh_b = await run_fresh()
	if fresh_a.trace != fresh_b.trace:
		problems += 1
		print("SETUP PROBLEM: two fresh runs differ; the audit cannot compare anything")
	var rem = await run_rematch()
	var res = await run_restart()
	var menu = await run_restart(true)
	print("\n%-8s | carried at first think of the new round              | first diff vs FRESH | first attack" % "run")
	for row in [["FRESH", fresh_a], ["FRESH2", fresh_b], ["REMATCH", rem], ["RESTART", res], ["MENU", menu]]:
		var r: Dictionary = row[1]
		var d := first_diff(fresh_a.trace, r.trace)
		var dtxt := "none in %d ticks" % N if d < 0 else "tick %d: %s vs %s" % [d, r.trace[d], fresh_a.trace[d]]
		print("%-8s | retreating=%s cooldown=%.3f combo=%d pop_cd=%.2f | %s | tick %d" % [row[0],
			r.carried.retreating, r.carried.cooldown, r.carried.combo, r.carried.pop_cd, dtxt, first_attack(r.trace)])
	print("\nfirst 8 choices of each new round:")
	for row in [["FRESH", fresh_a], ["REMATCH", rem], ["RESTART", res]]:
		print("  %-8s %s" % [row[0], row[1].trace.slice(0, 8)])
	print("attack order (first 3 attacks):")
	for row in [["FRESH", fresh_a], ["REMATCH", rem], ["RESTART", res]]:
		print("  %-8s %s" % [row[0], attacks(row[1].trace).slice(0, 3)])
	print("\naudit restart_carryover done, %d setup problems" % problems)
	quit(problems)

## Loads main with the real brain behind the A9 Spy (it records; it never calls think).
func boot() -> Array:
	var main = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var spy := FwdSpy.new()
	spy.inner = main.brain
	spy.main = main
	main.brain = spy
	var lg := TickLog.new()
	lg.game = main
	lg.spy = spy
	main.add_child(lg)
	return [main, lg, spy]

## The fixture for every recorded round: hold D for 30 ticks from tick `t0`.
func fixture(lg, t0: int) -> void:
	hold_key(lg, t0, KEY_D, 30)

func snapshot(brain) -> Dictionary:
	return {"retreating": brain.retreating, "cooldown": brain.cooldown, "combo": brain.combo, "pop_cd": brain.pop_cd}

## Records N thinks starting at spy think index `from`; returns choice per tick.
func record(lg, spy, from: int) -> Array:
	var f := 0
	while spy.seen.size() < from + N and f < N * 3 + 400:
		await physics_frame
		f += 1
	if spy.seen.size() < from + N:
		problems += 1
		print("SETUP PROBLEM: only %d of %d ticks recorded" % [spy.seen.size() - from, N])
	var out: Array = []
	for e in spy.seen.slice(from, from + N):
		out.append(label(e))
	return out

func label(e: Dictionary) -> String:
	var it: Dictionary = e.intent
	for k in ["jab", "cutlass", "pop", "block", "rewind"]:
		if it[k]:
			return k
	return "move%+d" % it.move if it.move != 0 else "idle"

func run_fresh() -> Dictionary:
	var b = await boot()
	var main = b[0]; var lg = b[1]; var spy = b[2]
	var carried := snapshot(spy.inner)
	main._set_round(main.R.INTRO)
	fixture(lg, 0)
	var tr = await record(lg, spy, 0)
	await done(main)
	return {"trace": tr, "carried": carried}

func run_rematch() -> Dictionary:
	var b = await boot()
	var main = b[0]; var lg = b[1]; var spy = b[2]
	main._set_round(main.R.INTRO)
	preload("res://ai/scenarios.gd").apply(main, "low_hp_finisher", spy.inner)   # SETUP, round 1 only
	var f := 0
	while main.round_state != main.R.KO and f < 600:
		await physics_frame
		f += 1
	if main.round_state != main.R.KO:
		problems += 1
		print("SETUP PROBLEM: round 1 never reached KO")
	for i in 30:
		await physics_frame
	var start: int = spy.seen.size()
	TickLog.press(KEY_R, true)      # the real rematch key (controls.gd: rematch = R)
	await physics_frame
	TickLog.press(KEY_R, false)
	if main.round_state != main.R.INTRO:
		problems += 1
		print("SETUP PROBLEM: R did not start a rematch")
	var carried := snapshot(spy.inner)    # right after the reset, before any think
	fixture(lg, start)
	var tr = await record(lg, spy, start)
	await done(main)
	return {"trace": tr, "carried": carried}

func key(code: int, down: bool) -> void:
	var k := InputEventKey.new()
	k.keycode = code as Key
	k.physical_keycode = code as Key
	k.pressed = down
	Input.parse_input_event(k)

## MENU (A10 Run 3): the same restart, through the real pause menu: Esc, Down, Enter.
func run_restart(by_menu := false) -> Dictionary:
	var b = await boot()
	var main = b[0]; var lg = b[1]; var spy = b[2]
	main._set_round(main.R.INTRO)
	main.bolt.position.x = 260.0      # SETUP: R1's round-1 values (test_a9_utility_rules.gd)
	main.rivet.position.x = 320.0
	main.rivet.wind = 26.0
	var f := 0
	while spy.seen.size() < 60 and f < 600:
		await physics_frame
		f += 1
	print("RESTART at think %d: Rivet wind %.1f, state %s" % [spy.seen.size(), main.rivet.wind, Fighter.POSE[main.rivet.state]])
	if by_menu:
		for code in [KEY_ESCAPE, KEY_DOWN, KEY_ENTER]:
			key(code, true)
			await physics_frame
			key(code, false)
			await physics_frame
			await process_frame
		if main.round_state != main.R.INTRO:
			problems += 1
			print("SETUP PROBLEM: the pause menu did not restart the round (state %d)" % main.round_state)
	else:
		main._reset_fighters()        # what "Restart round" calls (main.restart_round)
		main._set_round(main.R.INTRO)
	# the new round starts AFTER the restart: in the menu path one more round-1 tick
	# runs between Esc being parsed and the pause taking effect (v3 counted it)
	var start: int = spy.seen.size()
	var carried := snapshot(spy.inner)
	fixture(lg, start)
	var tr = await record(lg, spy, start)
	await done(main)
	return {"trace": tr, "carried": carried}

func first_diff(a: Array, b: Array) -> int:
	for i in mini(a.size(), b.size()):
		if a[i] != b[i]:
			return i
	return -1

func first_attack(tr: Array) -> int:
	for i in tr.size():
		if tr[i] in ["jab", "cutlass", "pop"]:
			return i
	return -1

func attacks(tr: Array) -> Array:
	var out: Array = []
	for i in tr.size():
		if tr[i] in ["jab", "cutlass", "pop"]:
			out.append("%s@%d" % [tr[i], i])
	return out
