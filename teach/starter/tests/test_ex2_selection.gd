extends "res://tests/check.gd"
## Exercise 2 (LO2): pick the action, count the cooldown with dt, break ties with
## the seeded rng. The scenes use fixed ScoreProvider tables, so this check does
## not depend on Exercise 1. It reads the action YOUR UtilitySelector picked on
## every tick (agent.history) and what happened in the arena.

func _initialize() -> void:
	call_deferred("run")

func actions(scene: String, n: int, seed_value := 4242) -> Dictionary:
	var a = open("res://scenes/%s.tscn" % scene, func(arena): arena.rng_seed = seed_value)
	await run_ticks(a, n)
	var out := {"acts": a.agent.history.map(func(h): return h.action), "foe_hp": a.foe.hp}
	await close(a)
	return out

func run() -> void:
	print("Exercise 2: select actions with trade-offs, cooldowns and a seeded tie-break (utility_selector.gd)\n")

	var f := await actions("ex2_finisher_table", 30)
	var first: String = f.acts[0]
	ok(first == "jab" and f.foe_hp < 100.0,
		"EX2: with jab 0.85 and retreat 0.40 the agent chose 'jab' and the jab landed (foe hp %.0f)" % f.foe_hp,
		"EX2: expected 'jab' finisher when jab score is 0.85 and retreat score is 0.40, got '%s' — implement highest-score selection in UtilitySelector.choose_action() (Exercise 2)." % first)

	var p := await actions("ex2_pop_cooldown", 400)
	var pops: Array = []
	for t in p.acts.size():
		if p.acts[t] == "pop":
			pops.append(t)
	ok(pops.size() >= 1 and pops[0] == 0,
		"EX2: the first pop came on tick 0, with pop_cd at 0.0",
		"EX2: expected a pop on tick 0 (pop 0.90 beats advance 0.30, pop_cd starts at 0.0), got pops on ticks %s — pop is a candidate whenever pop_cd is 0.0" % [pops])
	ok(pops.size() >= 2 and abs(pops[1] - pops[0] - 168) <= 1,
		"EX2: the second pop came %d ticks after the first (2.8 s at 60 ticks per second = 168 +/- 1)" % (pops[1] - pops[0] if pops.size() >= 2 else -1),
		"EX2: expected the second pop 168 +/- 1 ticks (2.8 s) after the first, got pops on ticks %s — subtract dt from pop_cd on every call (never below 0.0) and skip 'pop' while pop_cd > 0.0" % [str(pops.slice(0, 6)) + ("..." if pops.size() > 6 else "")])

	var r1 := await actions("ex2_tie", 300, 4242)
	var r2 := await actions("ex2_tie", 300, 4242)
	var r3 := await actions("ex2_tie", 300, 7)
	var both: bool = r1.acts.has("jab") and r1.acts.has("cutlass")
	ok(both,
		"EX2: with jab 0.60 and cutlass 0.61 (within 0.02) the agent picked both over 300 ticks (jab %d, cutlass %d)" % [r1.acts.count("jab"), r1.acts.count("cutlass")],
		"EX2: expected both 'jab' and 'cutlass' when they score 0.60 and 0.61 (a tie: within 0.02), got jab %d, cutlass %d, idle %d — treat every candidate within TIE of the best as tied and let rng.randf() pick" % [r1.acts.count("jab"), r1.acts.count("cutlass"), r1.acts.count("idle")])
	ok(r1.acts == r2.acts and r1.acts.size() > 0,
		"EX2: the same seed (4242) gave the same %d choices twice" % r1.acts.size(),
		"EX2: expected the same choices from the same seed (4242) on two runs, but they differed — use the rng you are given (rng.randf()), never the global randf()")
	ok(both and r1.acts != r3.acts,
		"EX2: a different seed (7) gave different tie choices, so the rng decides",
		("EX2: expected a different seed (7) to change the tie choices, but they were identical — the tied pick must come from rng.randf()") if both
			else "EX2: cannot tell yet whether the rng decides: no tie was ever broken — fix the tie-break first (see above)")

	var e := await actions("ex2_empty", 30)
	var not_idle: Array = e.acts.filter(func(x): return x != "idle")
	ok(e.acts.size() > 0 and not_idle.is_empty(),
		"EX2: an empty score table gave 'idle' on all %d ticks" % e.acts.size(),
		"EX2: expected 'idle' from an empty score table, got %s — with no candidates, return \"idle\"" % [not_idle.slice(0, 3)])
	finish("test_ex2_selection")
