extends "res://tests/a9_harness.gd"
## A10 audit 2. Written by Claude, Run 1. Module 14's guards ignored a player in
## plain sight for about 165 frames because nobody had specified what Search should
## do. The same lens on Rivet: what does he do while Bolt is EMPTY (out of wind,
## defenceless for 1.6 s, fighter.gd:34) right in front of him? No A9 rule (R1-R5)
## mentions a defenceless foe, and no A9 test puts Bolt in EMPTY.
##
## SETUP (during INTRO): Bolt at x 200 with wind 5, Rivet at x 300 (gap 100, out of
## jab reach) facing him, with Rivet's wind 100, 40 or 20. Bolt's only input: J on
## tick 2, a whiff that spends his last wind, so he goes EMPTY after the jab.
## Measured for each wind: Bolt's EMPTY window (ticks), Rivet's choices inside it,
## the gap, and whether Rivet hit Bolt inside it.
## Measurement only: exit code = setup problems.
##   timeout 120 godot --headless --fixed-fps 60 --path godot --script res://audit/helpless_in_sight.gd

var problems := 0

func _initialize() -> void:
	print("audit helpless_in_sight: Rivet's choices while Bolt is EMPTY in front of him")
	await process_frame
	for w in [100.0, 40.0, 20.0]:
		await one(w)
	# Added in Run 7: in the wind-20 case above Rivet starts retreating on tick 0, so
	# Bolt is already >= 144 px away when he goes EMPTY: out of reach. This case puts a
	# low-wind Rivet IN reach of a defenceless Bolt: cornered at the right wall.
	for w in [20.0, 10.0]:
		await one(w, 456.0, 500.0)
	print("\naudit helpless_in_sight done, %d setup problems" % problems)
	quit(problems)

func one(rivet_wind: float, bolt_x := 200.0, rivet_x := 300.0) -> void:
	var r = await fresh(bolt_x, rivet_x, rivet_wind)
	var main = r[0]; var lg = r[1]; var spy = r[3]
	main.bolt.wind = 5.0                 # SETUP: one jab empties him
	tap(lg, 2, KEY_J)                    # tick 2: a tap scheduled on tick 0 is parsed during INTRO and arrives held
	await run_ticks(lg, 240)
	var t_in := entry_tick(lg.bolt_entries, Fighter.S.EMPTY)
	if t_in < 0:
		problems += 1
		print("\nRivet wind %.0f: SETUP PROBLEM, Bolt never went EMPTY (entries %s)" % [rivet_wind, lg.bolt_entries])
		await done(main)
		return
	var t_out := -1
	for e in lg.bolt_entries:
		if e[0] > t_in and e[1] != Fighter.S.EMPTY:
			t_out = e[0]
			break
	if t_out < 0:
		t_out = spy.seen.size()
	var counts := {}
	var min_gap := 1e9
	for i in range(t_in + 1, mini(t_out + 1, spy.seen.size())):
		var e: Dictionary = spy.seen[i]
		var c: String = str(e.choice)
		counts[c] = counts.get(c, 0) + 1
		min_gap = minf(min_gap, gap(e.saw))
	var hits_in: Array = lg.hits.filter(func(h): return h[1] == "rivet" and h[0] > t_in and h[0] <= t_out)
	print("\nRivet wind %.0f, Bolt x %.0f, Rivet x %.0f: Bolt EMPTY ticks %d..%d (%d ticks)" % [rivet_wind, bolt_x, rivet_x, t_in, t_out, t_out - t_in])
	print("  Rivet's wind entering the window: %.1f; min gap seen %.1f px" % [spy.seen[mini(t_in + 1, spy.seen.size() - 1)].saw.rwind, min_gap])
	print("  Rivet's choices in the window: %s" % counts)
	print("  Rivet hits on Bolt in the window: %s" % (hits_in if hits_in.size() > 0 else "none"))
	await done(main)
