extends "res://tests/a9_harness.gd"
## A10 Run 7: the two brain changes of CHANGE-BRIEF.md revision 1, decided by Tharun
## after the Run 1 audits. Written by Claude. The A9 tests are unchanged.
##   ./scripts/run-test.sh test_a10_round_rules.gd 60
## N1 (revision 1 A) every new round starts with retreating false and the 0.6 s
##    opening guard, whether reached by KO + R or by the pause menu's Restart round;
##    combo still carries over (A9).
## R6 (revision 1 B) a defenceless (EMPTY) Bolt in reach of a low-wind Rivet who
##    faces him and has >= 12 wind gets jabbed; out of reach, Rivet does not chase.
## Reads: Rivet's intent and choice (through the A9 Spy), fighter state, hits, and
## the brain's public fields that the F2 overlay also reads (retreating, cooldown,
## combo, pop_cd). Bolt only by real keys. Exit code = number of failed checks.

func _initialize() -> void:
	print("test_a10_round_rules: new rounds reset the retreat; R6 punishes a defenceless Bolt")
	await process_frame
	await n1_rematch()
	await n1_menu_restart()
	await r6_cornered(20.0)
	await r6_cornered(10.0)
	await r6_out_of_reach()
	summary()
	quit(failures)

func key(code: int, down: bool) -> void:
	var k := InputEventKey.new()
	k.keycode = code as Key
	k.physical_keycode = code as Key
	k.pressed = down
	Input.parse_input_event(k)

func press(code: int) -> void:
	key(code, true)
	await physics_frame
	key(code, false)
	await physics_frame
	await process_frame

func boot() -> Node:
	var main = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	return main

func frames_until(main, cond: Callable, limit := 900) -> void:
	var f := 0
	while not cond.call() and f < limit:
		await physics_frame
		f += 1

func check_new_round(main, how: String) -> void:
	var b = main.brain
	ok(not b.retreating and is_equal_approx(b.cooldown, 0.6) and is_equal_approx(b.pop_cd, 1.5),
		"N1 %s: new round starts with retreating %s, cooldown %.3f, pop_cd %.2f (want false, 0.600, 1.50)" % [how, b.retreating, b.cooldown, b.pop_cd], "N1")
	ok(b.combo >= 1, "N1 %s: combo carries over as A9 specified (%d)" % [how, b.combo], "N1")

func n1_rematch() -> void:
	print("\nN1 KO, then R (real key), with Rivet retreating when the round ended")
	var main = await boot()
	main._set_round(main.R.INTRO)
	preload("res://ai/scenarios.gd").apply(main, "low_hp_finisher", main.brain)   # SETUP round 1
	await frames_until(main, func(): return main.round_state == main.R.KO)
	ok(main.round_state == main.R.KO and main.brain.retreating, "N1 SETUP round 1 ended in KO with Rivet retreating", "N1")
	await press(KEY_R)
	ok(main.round_state == main.R.INTRO, "N1 R starts the rematch", "N1")
	check_new_round(main, "rematch")
	await done(main)

func n1_menu_restart() -> void:
	print("\nN1 Restart round from the pause menu (Esc, Down, Enter) while Rivet retreats")
	var main = await boot()
	main._set_round(main.R.INTRO)
	main.bolt.position.x = 260.0      # SETUP: R1's values
	main.rivet.position.x = 320.0
	main.rivet.wind = 26.0
	await frames_until(main, func(): return main.brain.retreating)
	ok(main.brain.retreating, "N1 SETUP Rivet is retreating mid-round", "N1")
	for code in [KEY_ESCAPE, KEY_DOWN, KEY_ENTER]:
		await press(code)
	ok(main.round_state == main.R.INTRO and not main.paused, "N1 the pause menu restarted the round", "N1")
	check_new_round(main, "menu restart")
	await done(main)

## Rivet cornered at the right wall with low wind, Bolt in reach whiffs his last wind.
func r6_cornered(rivet_wind: float) -> void:
	print("\nR6 cornered: Rivet x 500 wind %.0f, Bolt x 456 wind 5 whiffs a jab" % rivet_wind)
	var r = await fresh(456, 500, rivet_wind)
	var main = r[0]; var lg = r[1]; var spy = r[3]
	main.bolt.wind = 5.0              # SETUP
	tap(lg, 2, KEY_J)
	await run_ticks(lg, 200)
	var t_in := entry_tick(lg.bolt_entries, Fighter.S.EMPTY)
	ok(t_in >= 0, "R6 SETUP Bolt went EMPTY (tick %d)" % t_in, "R6")
	var t_out := t_in + 97            # EMPTY lasts at most 1.6 s = 97 ticks (fighter.gd:34)
	for en in lg.bolt_entries:
		if en[0] > t_in and en[1] != Fighter.S.EMPTY:
			t_out = en[0]
			break
	# inside Bolt's EMPTY window only (v1 had no upper bound, and the a9 brain "passed"
	# by jabbing after the window had ended: evidence/a10/run7)
	var t_jab := first_where(spy.seen, maxi(t_in, 0), func(e): return e.intent.jab)
	if t_jab > t_out:
		t_jab = -1
	var hit: Array = lg.hits.filter(func(h): return h[1] == "rivet" and h[0] >= t_in and h[0] <= t_out)
	ok(t_jab >= 0 and hit.size() > 0, "R6 Rivet jabs the defenceless Bolt inside his EMPTY window %d..%d (jab chosen on tick %d, hit %s)" % [t_in, t_out, t_jab, hit.slice(0, 1)], "R6")
	if t_jab >= 0:
		var e: Dictionary = spy.seen[t_jab]
		ok(e.saw.rwind >= 12.0 and e.saw.bstate == Fighter.S.EMPTY and gap(e.saw) <= 64.0,
			"R6 on the jab tick: Rivet wind %.1f >= 12, Bolt EMPTY, gap %.1f <= 64" % [e.saw.rwind, gap(e.saw)], "R6")
		var early: Array = spy.seen.slice(t_in, t_jab).filter(func(x): return x.intent.jab or x.intent.cutlass)
		ok(early.is_empty(), "R6 no attack before that tick inside the window", "R6")
	await done(main)

## Bolt EMPTY but beyond reach: R6 does not apply; low-wind Rivet does not chase him.
func r6_out_of_reach() -> void:
	print("\nR6 boundary: Bolt EMPTY 100 px away from a low-wind Rivet")
	var r = await fresh(200, 300, 20.0)
	var main = r[0]; var lg = r[1]; var spy = r[3]
	main.bolt.wind = 5.0              # SETUP
	tap(lg, 2, KEY_J)
	await run_ticks(lg, 160)
	var t_in := entry_tick(lg.bolt_entries, Fighter.S.EMPTY)
	var window: Array = spy.seen.slice(maxi(t_in, 0), mini(t_in + 97, spy.seen.size()))
	var chased := window.filter(func(e): return e.intent.move == toward(e.saw) and e.intent.move != 0)
	var attacked := window.filter(func(e): return attacked(e.intent))
	ok(t_in >= 0 and chased.is_empty() and attacked.is_empty(),
		"R6 out of reach (min gap %.0f px): no advance toward Bolt and no attack in %d window ticks" % [_min_gap(window), window.size()], "R6")
	await done(main)

func _min_gap(w: Array) -> float:
	var m := INF
	for e in w:
		m = minf(m, gap(e.saw))
	return m
