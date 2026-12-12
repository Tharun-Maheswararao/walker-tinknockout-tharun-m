extends "res://tests/a9_harness.gd"
## A9 Step 2.2: one real-loop test per observable rule of CHANGE-BRIEF.md v1.3 §4
## (R1-R5), plus the score telemetry (plan D1), the boundary spy (brief predicted
## failure 2) and the debug-toggle checks (predicted failure 4). Written by Claude
## BEFORE the utility-AI swap and first run against the OLD brain, so its failures
## show what the swap has to change (evidence/a9/step2-plan.md, 2.2).
##   ./scripts/run-test.sh test_a9_utility_rules.gd 60
## How it drives the game: see a9_harness.gd. It never calls think: main does.
## Groups: R1 R2 R3 R4 R5 (rules), D1 (scores the overlay will draw), B1 (the brain
## writes only intent), B2 (debug_ai on F2, read-only overlay; built in Step 2.5),
## S1 (the named scenarios of godot/ai/scenarios.gd each show their rule; Step 2.5).
## Exit code = number of failed checks.

const ACTIONS := ["retreat", "rewind", "block", "pop", "advance", "jab", "cutlass"]

func _initialize() -> void:
	print("test_a9_utility_rules: Rivet's rules R1-R5 through the real loop")
	await process_frame
	await r1_retreat_then_rewind()
	await r1_wall_margin()
	await r1_finisher()
	await r2_block_jab_every_time()
	await r2_cutlass_and_facing()
	await r3_pop_cadence_across_pause()
	await r4_advance_and_strike()
	await r5_d1_b1_b2_mixed_fight()
	await r5_tie_break()
	await s1_scenarios()
	summary()
	quit(failures)

## R1: jab at 26 wind takes Rivet below 25 -> on the first tick that SEES wind < 25,
## move away; rewind once the gap is >= 170 or he is within 12 px of the wall behind
## him; no attack or advance while he sees wind < 90 (plan D6).
func r1_retreat_then_rewind() -> void:
	print("\nR1 retreat, then rewind (bolt 260, rivet 320, rivet wind 26, Bolt 100 hp)")
	var r = await fresh(260, 320, 26.0)
	var lg = r[1]
	var spy = r[3]
	await run_ticks(lg, 320)
	var s: Array = spy.seen
	var w := first_where(s, 0, func(e): return e.saw.rwind < 25.0)
	if w < 0:
		ok(false, "R1 SETUP: Rivet's wind never fell below 25 in %d ticks" % s.size(), "R1")
		await done(r[0])
		return
	print("      first tick that sees wind < 25: %d (wind %.1f, gap %.1f)" % [w, s[w].saw.rwind, gap(s[w].saw)])
	var away := -toward(s[w].saw)
	ok(s[w].intent.move == away and not attacked(s[w].intent),
		"R1 tick %d: intent.move = %d (away from Bolt), no attack; got move %d -- the tick after wind falls below 25 must choose Retreat" % [w, away, s[w].intent.move], "R1")
	var t_rw := first_where(s, w, func(e): return e.intent.rewind)
	if t_rw < 0:
		ok(false, "R1 Rivet never chose Rewind after retreating (%d ticks)" % s.size(), "R1")
		await done(r[0])
		return
	var wall := 500.0 if s[t_rw].saw.rx > s[t_rw].saw.bx else 132.0
	var why := func(e): return gap(e.saw) >= 170.0 or absf(e.saw.rx - wall) <= 12.0
	print("      first Rewind on tick %d: gap seen %.1f, x seen %.1f (retreat wall %.0f)" % [t_rw, gap(s[t_rw].saw), s[t_rw].saw.rx, wall])
	ok(why.call(s[t_rw]) and not why.call(s[t_rw - 1]),
		"R1 Rewind starts on the first tick that sees gap >= 170 or the wall within 12 px (tick %d)" % t_rw, "R1")
	var bad := -1
	for i in range(w, s.size()):
		var e = s[i]
		if e.saw.rwind >= 90.0:
			break
		var walking_in: bool = e.intent.move == toward(e.saw)
		if attacked(e.intent) or walking_in or (i >= t_rw and not e.intent.rewind):
			bad = i
			break
	ok(bad == -1, "R1 from tick %d until it sees wind >= 90: no attack, no advance, and Rewind every tick once started (first break: tick %d)" % [w, bad], "R1")
	await done(r[0])

## R1 (wall): retreating toward the right wall, Rewind starts once x is within 12 px of 500.
func r1_wall_margin() -> void:
	print("\nR1 wall margin (bolt 400, rivet 470, rivet wind 20)")
	var r = await fresh(400, 470, 20.0)
	var lg = r[1]
	var spy = r[3]
	await run_ticks(lg, 60)
	var s: Array = spy.seen
	var t_rw := first_where(s, 0, func(e): return e.intent.rewind)
	print("      first Rewind on tick %d, x seen %.2f (tick before %.2f), gap %.1f" % [t_rw, s[t_rw].saw.rx if t_rw >= 0 else -1.0, s[t_rw - 1].saw.rx if t_rw > 0 else -1.0, gap(s[t_rw].saw) if t_rw >= 0 else -1.0])
	ok(t_rw > 0 and s[t_rw].saw.rx >= 488.0 and s[t_rw - 1].saw.rx < 488.0,
		"R1 Rewind on the first tick that sees x >= 488 (12 px from the 500 wall, plan D4); the old brain waits for 496", "R1")
	await done(r[0])

## R1 (finisher): wind 20, Bolt at 5 hp within 64 px, facing him -> Jab, not Retreat.
func r1_finisher() -> void:
	print("\nR1 finisher (bolt 260 at 5 hp, rivet 320, rivet wind 20, facing Bolt)")
	var r = await fresh(260, 320, 20.0, -1, 5.0)
	var main = r[0]
	var lg = r[1]
	var spy = r[3]
	await run_ticks(lg, 60)
	var s: Array = spy.seen
	var j := first_where(s, 0, func(e): return e.intent.jab)
	var fled := first_where(s, 0, func(e): return e.intent.move == -toward(e.saw) or e.intent.rewind)
	print("      first Jab tick %d; first retreat/rewind tick %d; Bolt hp %.1f; round %s" % [j, fled, main.bolt.hp, main.R.keys()[main.round_state]])
	ok(j >= 0 and j <= 36 and (fled == -1 or fled > j),
		"R1 finisher: Jab by tick 36 (the 0.6 s start cooldown) and no Retreat/Rewind before it; got jab %d, retreat %d -- a 7-damage jab should beat Retreat when Bolt has <= 7 hp" % [j, fled], "R1")
	ok(main.bolt.hp <= 0.0 and main.round_state == main.R.KO, "R1 finisher: the jab KOs Bolt (hp %.1f)" % main.bolt.hp, "R1")
	await done(main)

## R2: Bolt jabs twice within 90 px while Rivet faces him -> intent.block on every
## tick of each visible startup (5 ticks), Rivet in BLOCK, both jabs blocked.
func r2_block_jab_every_time() -> void:
	print("\nR2 block every jab startup (bolt 260, rivet 320, facing Bolt)")
	var r = await fresh(260, 320)
	var lg = r[1]
	var spy = r[3]
	tap(lg, 2, KEY_J)
	tap(lg, 32, KEY_J)
	await run_ticks(lg, 60)
	var s: Array = spy.seen
	var rows: Array = lg.rows
	var j1 := entry_tick(lg.bolt_entries, Fighter.S.JAB)
	var j2 := entry_tick(lg.bolt_entries, Fighter.S.JAB, j1 + 1)
	ok(j1 >= 0 and j2 > j1, "R2 SETUP: Bolt jabbed twice (JAB entries on ticks %d, %d)" % [j1, j2], "R2")
	if j2 < 0:
		await done(r[0])
		return
	for j in [j1, j2]:
		var free_: bool = s[j + 1].saw.rstate in [Fighter.S.IDLE, Fighter.S.WALK, Fighter.S.BLOCK]
		ok(free_, "R2 SETUP: Rivet free to block when Bolt's jab on tick %d appears (state seen %s)" % [j, Fighter.S.keys()[s[j + 1].saw.rstate]], "R2")
		var pattern := []
		for k in range(1, 6):
			pattern.append(s[j + k].intent.block)
		ok(pattern == [true, true, true, true, true] and rows[j + 1].rstate == Fighter.S.BLOCK,
			"R2 jab on tick %d: block on ticks %d..%d and BLOCK from tick %d; got %s -- Block must win on every tick the startup is visible, not flicker" % [j, j + 1, j + 5, j + 1, pattern], "R2")
	var bolt_hits: Array = lg.hits.filter(func(h): return h[1] == "bolt")
	print("      Bolt's hits %s" % [bolt_hits])
	ok(bolt_hits.size() >= 2 and bolt_hits[0][3] and bolt_hits[1][3], "R2 both jabs blocked", "R2")
	await done(r[0])

## R2: a cutlass startup is also blocked from the tick after it appears, and the
## block is HELD until the cutlass's active window ends (Tharun, 2026-12-11: "Hold
## the block"; the brief's state_t < 0.08 covers only 5 of its 9 startup ticks), so
## the cutlass hit is blocked. Facing away: no block (fighter.gd:265).
func r2_cutlass_and_facing() -> void:
	print("\nR2 cutlass startup held to the hit, and facing away")
	var r = await fresh(260, 320)
	var lg = r[1]
	var spy = r[3]
	tap(lg, 2, KEY_K)
	await run_ticks(lg, 30)
	var c := entry_tick(lg.bolt_entries, Fighter.S.CUTLASS)
	var bolt_hits: Array = lg.hits.filter(func(h): return h[1] == "bolt")
	ok(c >= 0 and spy.seen[c + 1].intent.block, "R2 cutlass on tick %d: block on tick %d" % [c, c + 1], "R2")
	var held := []
	for k in range(1, 10):
		held.append(spy.seen[c + k].intent.block if c >= 0 else false)
	ok(c >= 0 and not held.has(false), "R2 cutlass on tick %d: block held on all 9 startup ticks %d..%d; got %s" % [c, c + 1, c + 9, held], "R2")
	print("      cutlass hits %s" % [bolt_hits])
	ok(bolt_hits.size() >= 1 and bolt_hits[0][2] == "cutlass" and bolt_hits[0][3], "R2 the cutlass hit is blocked", "R2")
	await done(r[0])
	r = await fresh(260, 320, 100.0, 1)
	lg = r[1]
	spy = r[3]
	tap(lg, 2, KEY_J)
	await run_ticks(lg, 30)
	var j := entry_tick(lg.bolt_entries, Fighter.S.JAB)
	ok(j >= 0 and spy.seen[j + 1].saw.rfacing == 1 and not spy.seen[j + 1].intent.block,
		"R2 facing away from Bolt's jab (tick %d): no block" % j, "R2")
	await done(r[0])

## R3: gap held at 330 and wind at 100 (SETUP hold every tick, so only the cooldown
## decides): first pop when pop_cd runs out (tick 89 +/- 1), the next 168 +/- 1
## UNPAUSED ticks later although the game is paused for 90 frames in between
## (brief predicted failure 3: a wall-clock cooldown would not count ticks).
func r3_pop_cadence_across_pause() -> void:
	print("\nR3 pop cadence across a pause (bolt 150, rivet HELD at 480, wind HELD at 100)")
	var r = await fresh(150, 480)
	var main = r[0]
	var lg = r[1]
	var spy = r[3]
	r[2].hold = func():
		main.rivet.position.x = 480.0    # SETUP hold
		main.rivet.wind = 100.0          # SETUP hold
	await run_ticks(lg, 150)
	TickLog.press(KEY_P, true)
	await physics_frame
	TickLog.press(KEY_P, false)
	var f := 0
	while not main.paused and f < 10:
		await physics_frame
		f += 1
	var paused_at: int = spy.t
	ok(main.paused, "R3 SETUP: P paused the game (after tick %d)" % paused_at, "R3")
	for i in 90:
		await physics_frame
	var no_think: bool = spy.t == paused_at
	TickLog.press(KEY_P, true)
	await physics_frame
	TickLog.press(KEY_P, false)
	ok(no_think, "R3 SETUP: no think during 90 paused frames", "R3")
	await run_ticks(lg, 300)
	var pops: Array = []
	for e in spy.seen:
		if e.intent.pop:
			pops.append(e.t)
	print("      pop intents on ticks %s (ticks count only unpaused thinks; paused after tick %d)" % [pops, paused_at])
	ok(pops.size() >= 2 and abs(pops[0] - 89) <= 1, "R3 first pop on tick 89 +/- 1 (1.5 s, main.gd:116-117)", "R3")
	ok(pops.size() >= 2 and abs(pops[1] - pops[0] - 168) <= 1 and pops[0] < paused_at and pops[1] > paused_at,
		"R3 second pop 168 +/- 1 unpaused ticks after the first, with the pause in between -- pop_cd must count dt, not wall time", "R3")
	await done(main)

## R4: wind 100 at gap 200 (inside 230, no pop): Advance every tick while the gap
## seen is > 64; first attack on the first tick that sees <= 64; jab, jab, cutlass,
## at least 45 ticks apart (plan D5).
func r4_advance_and_strike() -> void:
	print("\nR4 advance, then strike (bolt 200, rivet 400, wind 100)")
	var r = await fresh(200, 400)
	var lg = r[1]
	var spy = r[3]
	await run_ticks(lg, 300)
	var s: Array = spy.seen
	var a1 := first_where(s, 0, func(e): return attacked(e.intent))
	var walked := a1 > 0
	for i in range(0, max(a1, 0)):
		if s[i].intent.move != toward(s[i].saw) or gap(s[i].saw) <= 64.0:
			walked = false
	print("      first attack tick %d, gap seen %.1f (tick before %.1f)" % [a1, gap(s[a1].saw), gap(s[a1 - 1].saw)])
	ok(walked, "R4 Advance (move toward Bolt) on every tick before the first attack, all with gap > 64", "R4")
	ok(a1 > 0 and gap(s[a1].saw) <= 64.0, "R4 first attack on the first tick that sees gap <= 64", "R4")
	var seq: Array = []
	for e in s:
		if e.intent.jab:
			seq.append(["jab", e.t])
		elif e.intent.cutlass:
			seq.append(["cutlass", e.t])
	print("      attack intents %s" % [seq])
	ok(seq.size() >= 3 and seq[0][0] == "jab" and seq[1][0] == "jab" and seq[2][0] == "cutlass", "R4 combo jab, jab, cutlass", "R4")
	ok(seq.size() >= 3 and seq[1][1] - seq[0][1] >= 44 and seq[2][1] - seq[1][1] >= 44, "R4 attacks at least 45 ticks apart (0.75 s)", "R4")
	await done(r[0])

## Bolt's scripted fight for R5/D1/B1/B2 (keys as godot/game/controls.gd binds them).
func script_bolt(lg) -> void:
	hold_key(lg, 2, KEY_D, 40)
	tap(lg, 44, KEY_J)
	tap(lg, 66, KEY_J)
	tap(lg, 88, KEY_K)
	hold_key(lg, 130, KEY_A, 50)
	hold_key(lg, 182, KEY_S, 70)
	hold_key(lg, 254, KEY_D, 30)
	tap(lg, 286, KEY_J)
	tap(lg, 312, KEY_L)
	hold_key(lg, 340, KEY_I, 40)
	hold_key(lg, 400, KEY_A, 60)
	tap(lg, 470, KEY_L)

## One run of the scripted fight. overlay_on: press F2 on tick 1 (Step 2.5's view).
func mixed_run(overlay_on: bool) -> Dictionary:
	var r = await fresh(200, 440)
	var main = r[0]
	var lg = r[1]
	var spy = r[3]
	script_bolt(lg)
	if overlay_on:
		tap(lg, 1, KEY_F2)
	await run_ticks(lg, 600)
	var seen_now: Array = spy.seen.duplicate()   # a copy: think may run once more before the scene is freed
	var res := {"intents": seen_now.map(func(e): return e.intent), "seen": seen_now, "violations": spy.violations.duplicate(),
		"end": [snappedf(main.bolt.hp, 0.01), snappedf(main.rivet.hp, 0.01), snappedf(main.bolt.wind, 0.01),
			snappedf(main.rivet.wind, 0.01), snappedf(main.bolt.position.x, 0.01), snappedf(main.rivet.position.x, 0.01), main.round_state],
		"ties": spy.inner.get("ties_broken"), "rng": spy.inner.get("rng"),
		"has_action": InputMap.has_action("debug_ai")}
	var ov = main.find_child("AIDebugOverlay", true, false)
	res["overlay"] = ov != null     # a bool: the node itself is freed by done() below, and a freed node reads as null
	res["overlay_visible"] = ov.visible if ov != null else null
	await done(main)
	return res

## R5: the same fight twice gives identical intents on every tick, from a brain RNG
## seeded 4242 (plan D3), and the run really used the tie-break (ties_broken > 0).
## D1: every think leaves scores for the seven actions in [0, 1] and a choice that
## matches the intent. B1: no fighter field changes during think. B2: debug_ai on F2
## toggles a read-only overlay; the fight ends identically with it on.
func r5_d1_b1_b2_mixed_fight() -> void:
	print("\nR5 / D1 / B1 / B2: Bolt's scripted fight (600 ticks), three runs")
	var a := await mixed_run(false)
	var b := await mixed_run(false)
	var c := await mixed_run(true)
	print("      run A end %s, %d thinks; run C (overlay on) end %s" % [a.end, a.intents.size(), c.end])
	ok(a.intents.size() > 100 and a.intents == b.intents and a.end == b.end, "R5 same seed, same fight: identical intent on all %d ticks and the same end state" % a.intents.size(), "R5")
	ok(a.rng is RandomNumberGenerator and a.rng.seed == 4242, "R5 the brain owns a RandomNumberGenerator seeded 4242 (got %s)" % [a.rng], "R5")
	print("      ties_broken in this fight: %s (its cutlass slots come at 70 and 87 wind, far from the ~45 tie; r5_tie_break tests the tie)" % [a.ties])
	var bad_scores := 0
	var bad_choice := 0
	for e in a.seen:
		if e.scores == null or not ACTIONS.all(func(k): return e.scores.has(k) and e.scores[k] >= 0.0 and e.scores[k] <= 1.0):
			bad_scores += 1
		elif not choice_matches(e):
			bad_choice += 1
	ok(bad_scores == 0, "D1 every think leaves scores for all 7 actions, each in [0, 1] (%d ticks without)" % bad_scores, "D1")
	ok(bad_scores == 0 and bad_choice == 0, ("D1 the brain's choice matches the intent it wrote on every tick (%d mismatches)" % bad_choice) if bad_scores == 0 else "D1 choice vs intent: nothing to compare, the brain leaves no scores/choice", "D1")
	ok(a.violations.is_empty() and c.violations.is_empty(), "B1 no fighter hp/wind/position/state/facing changed during think (%d ticks did)" % (a.violations.size() + c.violations.size()), "B1")
	ok(a.has_action, "B2 the debug_ai input action exists", "B2")
	ok(a.overlay and a.overlay_visible == false and c.overlay_visible == true, "B2 an AIDebugOverlay exists, hidden by default, shown after F2 (got %s / %s)" % [a.overlay_visible, c.overlay_visible], "B2")
	ok(a.intents == c.intents and a.end == c.end, "B2 the fight ends identically with the overlay on", "B2")

func choice_matches(e: Dictionary) -> bool:
	var it: Dictionary = e.intent
	var tw := toward(e.saw)
	match e.choice:
		"retreat": return it.move == -tw
		"advance": return it.move == tw
		"rewind": return it.rewind
		"block": return it.block
		"pop": return it.pop
		"jab": return it.jab
		"cutlass": return it.cutlass
		"idle": return it.move == 0 and not (it.rewind or it.block or attacked(it))
	return false

## R5 tie: Rivet's wind HELD at 45 (SETUP hold every tick) close to Bolt, so on every
## cutlass slot (every third attack, plan D5) jab and cutlass score within 0.02 and
## the brain's RNG decides. Moved here from the mixed fight in Step 2.3 (Claude):
## that fight never reached the tie (evidence/a9/step2/probe_attack_winds.txt).
## Two runs, seed 4242: the same choices. A third run re-seeds the brain's RNG during
## INTRO (SETUP) to show the RNG is what decides; its choices are printed, not asserted.
func tie_run(seed_override: int) -> Dictionary:
	var r = await fresh(260, 320, 45.0)
	var main = r[0]
	if seed_override >= 0:
		r[3].inner.rng.seed = seed_override     # SETUP, during INTRO
	r[2].hold = func():
		main.rivet.wind = 45.0                  # SETUP hold
	await run_ticks(r[1], 600)
	var seen_now: Array = r[3].seen.duplicate()
	var ties: Array = []
	for e in seen_now:
		if e.scores != null and e.scores.cutlass > 0.5 and absf(e.scores.jab - e.scores.cutlass) <= 0.02:
			ties.append([e.t, snappedf(e.scores.jab, 0.001), snappedf(e.scores.cutlass, 0.001), e.choice])
	var res := {"ties": ties, "intents": seen_now.map(func(e): return e.intent), "count": r[3].inner.get("ties_broken")}
	await done(main)
	return res

func r5_tie_break() -> void:
	print("\nR5 tie-break (bolt 260, rivet 320, Rivet's wind HELD at 45)")
	var a := await tie_run(-1)
	var b := await tie_run(-1)
	var c := await tie_run(1)
	print("      seed 4242 ties [tick, jab, cutlass, choice]: %s" % [a.ties])
	print("      seed 4242 again: %s" % [b.ties])
	print("      seed 1 (printed, not asserted): %s" % [c.ties])
	ok(a.ties.size() >= 3 and a.count == a.ties.size(), "R5 jab and cutlass tie within 0.02 on every cutlass slot, and each tie went to the RNG (%d ties, ties_broken %s)" % [a.ties.size(), a.count], "R5")
	ok(a.ties.all(func(t): return t[3] == "jab" or t[3] == "cutlass"), "R5 each tie is settled as jab or cutlass", "R5")
	ok(a.ties == b.ties and a.intents == b.intents, "R5 same seed: the same tie choices and identical intent on all %d ticks" % a.intents.size(), "R5")

## S1 (Step 2.5): each named scenario, applied during INTRO as main.gd applies it,
## shows its rule on the real loop (plan D2). The film and the tryout load these.
func s1_scenarios() -> void:
	print("\nS1 named scenarios (godot/ai/scenarios.gd)")
	var S := preload("res://ai/scenarios.gd")
	ok(not S.apply(null, "no_such_scenario"), "S1 an unknown name is refused", "S1")
	for name in S.ALL:
		var r = await fresh(200, 440)
		var main = r[0]
		var lg = r[1]
		var spy = r[3]
		S.apply(main, name, spy.inner)     # SETUP, during INTRO
		if name == "close_startup_threat":
			tap(lg, 2, KEY_J)
		await run_ticks(lg, 60)
		var s: Array = spy.seen
		var j := entry_tick(lg.bolt_entries, Fighter.S.JAB)
		match name:
			"low_wind_retreat":
				ok(s[0].choice == "retreat", "S1 %s: Retreat on tick 0 (got %s)" % [name, s[0].choice], "S1")
			"close_startup_threat":
				ok(j >= 0 and s[j + 1].choice == "block", "S1 %s: Bolt's jab on tick %d, Block on the next tick" % [name, j], "S1")
			"long_range_pop":
				ok(s[0].choice == "pop", "S1 %s: Pop on tick 0 (got %s)" % [name, s[0].choice], "S1")
			"low_hp_finisher":
				ok(main.round_state == main.R.KO and main.bolt.hp <= 0.0, "S1 %s: the finishing jab KOs Bolt (hp %.1f)" % [name, main.bolt.hp], "S1")
			_:
				ok(false, "S1 %s has no check here" % name, "S1")
		await done(main)
