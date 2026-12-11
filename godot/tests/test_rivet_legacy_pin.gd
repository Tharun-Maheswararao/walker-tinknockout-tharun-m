extends SceneTree
## A9 Step 2.1: legacy pin. Records what Rivet's brain decides BEFORE the
## utility-AI swap (CHANGE-BRIEF.md §4, "Pin first"). Written by Claude for
## Tharun's review; the scenarios and the "changes after swap?" marks come from
## the Step 2 plan Tharun approved on 2026-12-10 (evidence/a9/step2-plan.md).
##   ./scripts/run-test.sh test_rivet_legacy_pin.gd 60
##
## How it drives the game:
##   - the real main.tscn, real round flow (INTRO -> FIGHT), real physics loop;
##   - Rivet keeps the brain main.gd creates (main.gd:82-83). The test wraps it in
##     a Spy that main calls exactly as before (main.gd:155); the Spy only counts
##     ticks and forwards think(dt). The test never calls think itself;
##   - Bolt's input is real key events through Input.parse_input_event (physical
##     keycodes, as godot/game/controls.gd binds them). At --fixed-fps 60 an event
##     parsed during tick T-1 reaches the game on tick T (test_a7_pins.gd:9-16);
##   - SETUP lines place fighters and set wind/hp during INTRO, when no brain runs
##     (main.gd:146-148). P3 also HOLDS Rivet's position and wind every tick, so
##     only the pop cooldown decides when he fires; that is labelled where it happens.
## Tick t = Rivet's (t+1)-th think in FIGHT. A row is logged after both fighters
## step (logger priority 1000), so row[t] holds what think chose on tick t and the
## state the step produced. What think saw on tick t is row[t-1].
## Each pin says whether CHANGE-BRIEF.md expects the swap to change it:
##   P1 retreat & rewind (open floor)      no
##   P1w retreat stops at the wall         yes: wall margin 4 px -> 12 px
##   P2 block flickers during a startup    yes: steady block when facing (see P2 note)
##   P3 pop: 1.5 s first, 2.8 s apart      no
##   P4 walk in to 64 px, jab jab cutlass  no (D5: 0.75 s, same combo)
##   P5 low wind + foe at 5 hp: retreats   yes: jabs to finish
##   P6 facing away: no block              no (the old brain already needs facing, rivet_brain.gd:40)
## Exit code = number of failed checks.

var checks := 0
var failures := 0

func ok(cond: bool, msg: String) -> void:
	checks += 1
	if cond:
		print("  PASS  " + msg)
	else:
		failures += 1
		print("  FAIL  " + msg)

const NEUTRAL := {"move": 0, "jab": false, "cutlass": false, "pop": false, "block": false, "rewind": false}

## Main calls this exactly where it called the brain (main.gd:155).
class Spy:
	var inner
	var t := -1
	var thought := false
	func think(dt: float) -> void:
		t += 1
		thought = true
		inner.think(dt)

## Runs after main each physics tick: logs the tick, then parses Bolt's keys for the next tick.
class TickLog extends Node:
	var game
	var spy
	var rows: Array = []
	var schedule := {}          # tick -> [[keycode, pressed]], parsed during tick-1
	var bolt_entries: Array = []  # [tick, new_state]
	var rivet_entries: Array = []
	var hits: Array = []        # [tick, attacker skin, attack, blocked]
	func _ready() -> void:
		process_physics_priority = 1000
	func _physics_process(_dt: float) -> void:
		if spy.thought:
			spy.thought = false
			var r = game.rivet
			var b = game.bolt
			rows.append({"t": spy.t, "intent": r.intent.duplicate(), "rstate": r.state, "rx": r.position.x,
				"bx": b.position.x, "gap": absf(r.position.x - b.position.x), "rwind": r.wind,
				"rfacing": r.facing, "bstate": b.state, "bhp": b.hp})
		for ev in schedule.get(spy.t + 1, []):
			var k := InputEventKey.new()
			k.physical_keycode = ev[0]
			k.pressed = ev[1]
			Input.parse_input_event(k)

## Runs before main each physics tick: P3's per-tick SETUP hold.
class Holder extends Node:
	var hold: Callable
	func _ready() -> void:
		process_physics_priority = -1000
	func _physics_process(_dt: float) -> void:
		if hold.is_valid():
			hold.call()

## Loads the game, applies SETUP during INTRO, wraps the brain, waits for FIGHT.
func fresh(bolt_x: float, rivet_x: float, rivet_wind: float, rivet_facing: int, bolt_hp := 100.0) -> Array:
	var main = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main._set_round(main.R.INTRO)
	main.bolt.position.x = bolt_x        # SETUP
	main.rivet.position.x = rivet_x      # SETUP
	main.rivet.wind = rivet_wind         # SETUP
	main.rivet.facing = rivet_facing     # SETUP
	main.bolt.hp = bolt_hp               # SETUP
	var spy := Spy.new()
	spy.inner = main.brain
	main.brain = spy
	var lg := TickLog.new()
	lg.game = main
	lg.spy = spy
	main.bolt.state_changed.connect(func(_f, _o, n): lg.bolt_entries.append([spy.t, n]))
	main.rivet.state_changed.connect(func(_f, _o, n): lg.rivet_entries.append([spy.t, n]))
	for f in [main.bolt, main.rivet]:
		f.hit_landed.connect(func(a, atk, bl): lg.hits.append([spy.t, a.skin, atk, bl]))
	main.add_child(lg)
	var hd := Holder.new()
	main.add_child(hd)
	return [main, lg, hd]

func run_ticks(lg, n: int) -> void:
	while lg.rows.size() < n:
		await physics_frame

func done(main) -> void:
	main.queue_free()
	await process_frame

func tap(lg, t: int, code: int) -> void:
	for pair in [[t, true], [t + 1, false]]:
		if not lg.schedule.has(pair[0]):
			lg.schedule[pair[0]] = []
		lg.schedule[pair[0]].append([code, pair[1]])

func first_where(rows: Array, from: int, f: Callable) -> int:
	for i in range(from, rows.size()):
		if f.call(rows[i]):
			return i
	return -1

func attacked(it: Dictionary) -> bool:
	return it.jab or it.cutlass or it.pop

func entry_tick(entries: Array, s: int, from := 0) -> int:
	for e in entries:
		if e[1] == s and e[0] >= from:
			return e[0]
	return -1

func _initialize() -> void:
	print("test_rivet_legacy_pin: Rivet's decisions before the utility-AI swap")
	await process_frame
	await p1_retreat_open_floor()
	await p1w_retreat_wall()
	await p2_block_every_other()
	await p3_pop_cadence()
	await p4_walk_in_and_combo()
	await p5_low_wind_low_hp_foe()
	await p6_facing_away()
	print("\n%d checks, %d failed" % [checks, failures])
	quit(failures)

## P1: wind 20 at gap 100 -> walk away until the gap reaches 170, then rewind until 90, then walk back in.
func p1_retreat_open_floor() -> void:
	print("\nP1 retreat & rewind, open floor (bolt 200, rivet 300, rivet wind 20)")
	var r = await fresh(200, 300, 20.0, -1)
	var lg = r[1]
	await run_ticks(lg, 260)
	var rows: Array = lg.rows
	ok(rows[0].intent.move == 1 and not attacked(rows[0].intent), "P1 tick 0: walks away (move +1), no attack (got move %d)" % rows[0].intent.move)
	var tr := first_where(rows, 0, func(w): return w.intent.rewind)
	print("      first rewind intent on tick %d; gap seen %.1f (tick before: %.1f)" % [tr, rows[tr - 1].gap, rows[tr - 2].gap])
	var walked := true
	for i in range(0, tr):
		if rows[i].intent.move != 1 or attacked(rows[i].intent) or rows[i].intent.block:
			walked = false
	ok(tr > 0 and walked, "P1 ticks 0..%d: walks away every tick, never attacks or blocks" % (tr - 1))
	ok(rows[tr - 1].gap >= 170.0 and rows[tr - 2].gap < 170.0, "P1 rewinds on the first tick that sees gap >= 170")
	ok(rows[tr].rstate == Fighter.S.REWIND, "P1 Rivet in REWIND on tick %d" % tr)
	var k := first_where(rows, tr, func(w): return w.rwind >= 90.0)
	var back := first_where(rows, tr, func(w): return not w.intent.rewind)
	print("      wind first >= 90 after tick %d (%.1f); first non-rewind intent on tick %d (move %d)" % [k, rows[k].rwind, back, rows[back].intent.move])
	ok(k > tr and back == k + 2, "P1 keeps rewinding through the first tick that sees wind >= 90, stops the tick after (rivet_brain.gd:33-34 clears 'retreating' after choosing rewind)")
	ok(rows[back].intent.move == -1, "P1 then walks back in (move -1)")
	await done(r[0])

## P1w: wind 20 near the right wall -> walks until x >= 496 (arena_max - 4), then rewinds although the gap is < 170.
func p1w_retreat_wall() -> void:
	print("\nP1w retreat stops at the wall (bolt 400, rivet 470, rivet wind 20)  [changes after swap: margin 4 -> 12 px]")
	var r = await fresh(400, 470, 20.0, -1)
	var lg = r[1]
	await run_ticks(lg, 60)
	var rows: Array = lg.rows
	var tr := first_where(rows, 0, func(w): return w.intent.rewind)
	print("      first rewind on tick %d; Rivet x seen %.2f (tick before %.2f); gap seen %.1f" % [tr, rows[tr - 1].rx, rows[tr - 2].rx, rows[tr - 1].gap])
	ok(tr > 0 and rows[tr - 1].rx >= 496.0 and rows[tr - 2].rx < 496.0, "P1w rewinds on the first tick that sees x >= 496 (arena_max 500 - 4, rivet_brain.gd:29)")
	ok(rows[tr - 1].gap < 170.0, "P1w the wall, not the gap, ended the retreat (gap %.1f < 170)" % rows[tr - 1].gap)
	await done(r[0])

## P2: two jab startups within 90 px while Rivet faces Bolt. What the old brain
## ACTUALLY does (pinned 2026-12-10, Tharun's choice after run 1 failed; see
## evidence/a9/step2-plan.md "Corrections"): block_toggle flips on EVERY tick the
## brain sees a startup (state_t < 0.08: 5 ticks for a jab, rivet_brain.gd:37-39),
## so the block flickers on and off. Bolt steps before Rivet (main.gd:181), so a
## hit on tick h meets Rivet's state from tick h-1. First startup T F T F T: the
## hit meets IDLE and lands. Second startup F T F T F: the hit meets BLOCK.
func p2_block_every_other() -> void:
	print("\nP2 block flicker during each startup (bolt 260, rivet 320, facing Bolt)  [changes after swap: steady block when facing]")
	var r = await fresh(260, 320, 100.0, -1)
	var lg = r[1]
	tap(lg, 2, KEY_J)
	tap(lg, 32, KEY_J)
	await run_ticks(lg, 60)
	var rows: Array = lg.rows
	var j1 := entry_tick(lg.bolt_entries, Fighter.S.JAB)
	var j2 := entry_tick(lg.bolt_entries, Fighter.S.JAB, j1 + 1)
	var bolt_hits: Array = lg.hits.filter(func(h): return h[1] == "bolt")
	print("      Bolt JAB entries on ticks %d and %d; hits %s" % [j1, j2, lg.hits])
	ok(j1 >= 0 and j2 > j1, "P2 SETUP: Bolt jabbed twice (ticks %d, %d)" % [j1, j2])
	var first := []
	var second := []
	for k in range(1, 6):
		first.append(rows[j1 + k].intent.block)
		second.append(rows[j2 + k].intent.block)
	print("      block intent on the 5 ticks after each JAB entry: %s and %s" % [first, second])
	ok(first == [true, false, true, false, true], "P2 first startup: block flickers T F T F T on ticks %d..%d" % [j1 + 1, j1 + 5])
	ok(second == [false, true, false, true, false], "P2 second startup: block flickers F T F T F on ticks %d..%d" % [j2 + 1, j2 + 5])
	ok(bolt_hits.size() >= 2 and bolt_hits[0][3] == false and rows[bolt_hits[0][0] - 1].rstate != Fighter.S.BLOCK,
		"P2 the first jab lands unblocked: on the tick before the hit Rivet was not in BLOCK")
	ok(bolt_hits.size() >= 2 and bolt_hits[1][3] == true and rows[bolt_hits[1][0] - 1].rstate == Fighter.S.BLOCK,
		"P2 the second jab is blocked: on the tick before the hit Rivet was in BLOCK")
	await done(r[0])

## P3: gap and wind held (SETUP, every tick): first pop when the 1.5 s round delay runs out, then every 2.8 s.
func p3_pop_cadence() -> void:
	print("\nP3 pop cadence (bolt 150, rivet HELD at 480 with wind HELD at 100)")
	var r = await fresh(150, 480, 100.0, -1)
	var lg = r[1]
	var main = r[0]
	r[2].hold = func():
		main.rivet.position.x = 480.0    # SETUP hold: only the cooldown decides
		main.rivet.wind = 100.0          # SETUP hold
	await run_ticks(lg, 440)
	var rows: Array = lg.rows
	var pops: Array = []
	for w in rows:
		if w.intent.pop:
			pops.append(w.t)
	print("      pop intents on ticks %s" % [pops])
	ok(pops.size() == 3, "P3 three pops in 440 ticks (got %d)" % pops.size())
	if pops.size() >= 3:
		ok(abs(pops[0] - 89) <= 1, "P3 first pop on tick 89 +/- 1 (1.5 s round delay, main.gd:116-117; got %d)" % pops[0])
		ok(abs(pops[1] - pops[0] - 168) <= 1 and abs(pops[2] - pops[1] - 168) <= 1, "P3 pops 168 +/- 1 ticks apart (2.8 s, rivet_brain.gd:45; got %d, %d)" % [pops[1] - pops[0], pops[2] - pops[1]])
		ok(rows[pops[0]].rstate == Fighter.S.POP, "P3 Rivet in POP on the first pop tick")
	await done(r[0])

## P4: wind 100 at gap 200 (inside pop range): walk in until the gap is <= 64, then jab, jab, cutlass, 45 ticks apart.
func p4_walk_in_and_combo() -> void:
	print("\nP4 walk in, then jab jab cutlass (bolt 200, rivet 400, wind 100)")
	var r = await fresh(200, 400, 100.0, -1)
	var lg = r[1]
	await run_ticks(lg, 300)
	var rows: Array = lg.rows
	var a1 := first_where(rows, 0, func(w): return attacked(w.intent))
	var walked := true
	for i in range(0, a1):
		if rows[i].intent.move != -1:
			walked = false
	print("      first attack intent on tick %d; gap seen %.1f (tick before %.1f)" % [a1, rows[a1 - 1].gap, rows[a1 - 2].gap])
	ok(a1 > 0 and walked, "P4 walks toward Bolt every tick before the first attack")
	ok(rows[a1 - 1].gap <= 64.0 and rows[a1 - 2].gap > 64.0, "P4 first attack on the first tick that sees gap <= 64")
	var seq: Array = []
	for w in rows:
		if w.intent.jab:
			seq.append(["jab", w.t])
		elif w.intent.cutlass:
			seq.append(["cutlass", w.t])
	print("      attack intents %s" % [seq])
	ok(seq.size() >= 3 and seq[0][0] == "jab" and seq[1][0] == "jab" and seq[2][0] == "cutlass", "P4 combo order jab, jab, cutlass (rivet_brain.gd:52-55)")
	if seq.size() >= 3:
		ok(seq[1][1] - seq[0][1] >= 44 and seq[2][1] - seq[1][1] >= 44, "P4 attacks at least 45 ticks apart (0.75 s cooldown, rivet_brain.gd:58; got %d, %d)" % [seq[1][1] - seq[0][1], seq[2][1] - seq[1][1]])
	await done(r[0])

## P5: wind 20, Bolt at 5 hp in jab range: the old brain retreats (the finisher it misses).
func p5_low_wind_low_hp_foe() -> void:
	print("\nP5 low wind vs a 5 hp Bolt in range (bolt 260, rivet 320, wind 20)  [changes after swap: jabs]")
	var r = await fresh(260, 320, 20.0, -1, 5.0)
	var lg = r[1]
	await run_ticks(lg, 60)
	var rows: Array = lg.rows
	ok(rows[0].intent.move == 1 and not rows[0].intent.jab, "P5 tick 0: walks away (move %d), no jab" % rows[0].intent.move)
	var any_jab := first_where(rows, 0, func(w): return w.intent.jab)
	ok(any_jab == -1 and is_equal_approx(rows[59].bhp, 5.0), "P5 no jab in 60 ticks; Bolt still at 5 hp (got %.1f)" % rows[59].bhp)
	await done(r[0])

## P6: a jab startup within 90 px while Rivet faces AWAY: no block.
func p6_facing_away() -> void:
	print("\nP6 jab startup while Rivet faces away (bolt 260, rivet 320, rivet facing +1)")
	var r = await fresh(260, 320, 100.0, 1)
	var lg = r[1]
	tap(lg, 2, KEY_J)
	await run_ticks(lg, 30)
	var rows: Array = lg.rows
	var j1 := entry_tick(lg.bolt_entries, Fighter.S.JAB)
	print("      Bolt JAB entry on tick %d; Rivet facing seen %d; hits %s" % [j1, rows[max(j1, 0)].rfacing, lg.hits])
	ok(j1 >= 0 and rows[j1].rfacing == 1, "P6 SETUP: Bolt jabbed (tick %d) while Rivet faced away" % j1)
	ok(not rows[j1 + 1].intent.block, "P6 no block when facing away (rivet_brain.gd:40)")
	var bolt_hits: Array = lg.hits.filter(func(h): return h[1] == "bolt")
	ok(bolt_hits.size() >= 1 and bolt_hits[0][3] == false, "P6 the jab lands unblocked")
	await done(r[0])
