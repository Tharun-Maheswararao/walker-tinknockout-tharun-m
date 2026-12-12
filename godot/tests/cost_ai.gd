extends SceneTree
## A9 Step 2.6: the headless CPU price of Rivet's utility AI (CHANGE-BRIEF.md §4,
## Budget: predicted < 0.10 ms per agent per frame, 1 agent, 60 fps). Written by Claude
## on the A6 method (godot/tests/cost_effects.gd): an empty-scene control, 60
## warm-up frames discarded, 300 timed frames, run in 3 fresh processes:
##   ./scripts/run-test.sh cost_ai.gd 60 300      (three times; one log per run)
##
## Two instruments:
##   think   microseconds around the brain's think(dt) call alone, taken by a Timed
##           wrapper that main calls where it calls the brain (main.gd:155). This is
##           the AI's own price. The same wrapper around a do-nothing brain gives
##           the instrument's own overhead (case game_frozen).
##   frame   wall time between frames, as in A6. The AI case also moves Rivet, so
##           its frame difference includes the fighter and animation work his
##           choices cause, not only thinking. (A6 also read Performance
##           TIME_PHYSICS_PROCESS; headless it reads 0.0000 in every case, in A6's
##           log and in this script's first version, evidence/a9/cost/cost_ai_v1_*,
##           so it is not used here.)
## At --fixed-fps 60 each frame runs one physics tick, so per frame = per think.
##
## Cases, each in a fresh scene:
##   empty        a bare Node2D: the control
##   game_frozen  main.tscn in FIGHT, brain = Timed(do-nothing brain)
##   game_ai      main.tscn in FIGHT, brain = Timed(the real utility brain)
## Both game cases: debug overlay OFF (checked), Bolt idle, and Bolt's hp HELD at
## 100 every tick (SETUP hold) so a KO cannot end FIGHT and stop the brain.
## Exit code: number of setup problems (a benchmark has no pass/fail).

const WARMUP := 60
const FRAMES := 300
const BUDGET_MS := 0.10            # CHANGE-BRIEF.md §4, predicted before measuring

var problems := 0

class FrozenBrain:
	func think(_dt): pass

## Main calls this where it calls the brain; it times only the inner think.
class Timed:
	var inner
	var on := false
	var us: Array = []
	var choices := {}
	func think(dt: float) -> void:
		var t0 := Time.get_ticks_usec()
		inner.think(dt)
		var t1 := Time.get_ticks_usec()
		if on:
			us.append(t1 - t0)
			var c = inner.get("choice")
			if c != null:
				choices[c] = choices.get(c, 0) + 1

## Before main each tick: the SETUP hold.
class Holder extends Node:
	var main
	func _ready() -> void:
		process_physics_priority = -1000
	func _physics_process(_dt: float) -> void:
		main.bolt.hp = 100.0      # SETUP hold: no KO, so FIGHT and the brain keep running

func _initialize() -> void:
	call_deferred("run")

func stats(xs: Array) -> Dictionary:
	var n := xs.size()
	var mean := 0.0
	for x in xs:
		mean += x
	mean /= n
	var v := 0.0
	for x in xs:
		v += (x - mean) * (x - mean)
	var sorted := xs.duplicate()
	sorted.sort()
	return {"mean": mean, "sd": sqrt(v / maxi(1, n - 1)), "median": sorted[floori(n / 2.0)], "p95": sorted[int(n * 0.95)], "max": sorted[n - 1]}

## Times FRAMES frames, after WARMUP discarded frames when warm is true.
func measure_frames(name: String, warm := true) -> Dictionary:
	if warm:
		for i in WARMUP:
			await process_frame
	var wall := []
	var t0 := Time.get_ticks_usec()
	for i in FRAMES:
		await process_frame
		var t1 := Time.get_ticks_usec()
		wall.append((t1 - t0) / 1000.0)
		t0 = t1
	var w := stats(wall)
	print("%-12s frame wall %.4f ms ± %.4f (median %.4f, p95 %.4f)" % [name, w.mean, w.sd, w.median, w.p95])
	return {"wall": w}

## main.tscn in FIGHT with main.brain = Timed(inner or the game's own brain).
func game(frozen: bool) -> Array:
	var main = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	for i in 3:
		await process_frame
	var timed := Timed.new()
	timed.inner = FrozenBrain.new() if frozen else main.brain
	main.brain = timed
	var hd := Holder.new()
	hd.main = main
	main.add_child(hd)
	main._set_round(main.R.INTRO)
	for i in int(main.INTRO_TIME * 60) + 3:
		await physics_frame
	if main.round_state != main.R.FIGHT:
		print("SETUP PROBLEM: round did not reach FIGHT")
		problems += 1
	if main.ai_overlay.visible:
		print("SETUP PROBLEM: the debug overlay is on")
		problems += 1
	return [main, timed]

## Times WARMUP + FRAMES frames; think times are kept for the FRAMES frames only.
func run_game(name: String, frozen: bool) -> Dictionary:
	var g = await game(frozen)
	var main = g[0]
	var timed = g[1]
	for i in WARMUP:
		await process_frame
	timed.on = true
	var fr := await measure_frames(name, false)   # warm-up done above, before timing think
	timed.on = false
	if timed.us.size() < FRAMES - 1:
		print("SETUP PROBLEM: %s: only %d thinks timed in %d frames" % [name, timed.us.size(), FRAMES])
		problems += 1
	var ms: Array = timed.us.map(func(u): return u / 1000.0)
	var s := stats(ms)
	print("%-12s think %.4f ms ± %.4f (median %.4f, p95 %.4f, max %.4f) over %d thinks; round %s" % [
		name, s.mean, s.sd, s.median, s.p95, s.max, ms.size(), main.R.keys()[main.round_state]])
	if not frozen:
		print("             choices while timed: %s" % [timed.choices])
	main.queue_free()
	await process_frame
	return {"frame": fr, "think": s}

func run() -> void:
	print("cost_ai: WARMUP %d, FRAMES %d, fixed rate from the wrapper; headless (dummy renderer); 1 agent" % [WARMUP, FRAMES])
	var empty := Node2D.new()
	root.add_child(empty)
	await process_frame
	var e := await measure_frames("empty")
	empty.queue_free()
	await process_frame
	var fz := await run_game("game_frozen", true)
	var ai := await run_game("game_ai", false)

	print("\n-- reading")
	var think_ai: float = ai.think.mean
	var think_0: float = fz.think.mean
	print("think timer resolution: 1 us (Time.get_ticks_usec), so each think reading is +/- 0.001 ms")
	print("think: utility AI %.4f ms, do-nothing brain %.4f ms (the instrument), AI minus instrument %.4f ms per agent per frame" % [think_ai, think_0, think_ai - think_0])
	print("budget (predicted): < %.2f ms per agent per frame -> measured %.4f ms: %s" % [BUDGET_MS, think_ai, "WITHIN the prediction" if think_ai < BUDGET_MS else "OVER the prediction"])
	var d: float = ai.frame.wall.mean - fz.frame.wall.mean
	var spread: float = maxf(ai.frame.wall.sd, fz.frame.wall.sd)
	print("frame wall: game_ai - game_frozen %+.4f ms (larger spread %.4f): %s" % [d, spread,
		"differs by more than the spread" if absf(d) > spread else "WITHIN the spread: these two cases read the same"])
	print("frame wall: game_frozen - empty %+.4f ms" % (fz.frame.wall.mean - e.wall.mean))
	print("\ncost_ai done, %d setup problems" % problems)
	quit(problems)
