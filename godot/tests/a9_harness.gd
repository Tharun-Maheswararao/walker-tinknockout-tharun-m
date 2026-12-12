extends SceneTree
## Shared harness for the A9 game tests (not a test itself; run a test_*.gd that
## extends it). Written by Claude. It drives the REAL game:
##   - main.tscn, real round flow (INTRO -> FIGHT), real physics loop at --fixed-fps 60;
##   - Rivet keeps the brain main.gd creates (main.gd:82-83). A Spy wraps it, and main
##     calls the Spy exactly where it called the brain (main.gd:155). The Spy forwards
##     think(dt) unchanged and records, around that one call, what the brain saw and
##     chose. No test ever calls think itself;
##   - Bolt's input is real key events through Input.parse_input_event (physical
##     keycodes from godot/game/controls.gd). Parsed during tick T-1 at 60 fps, a key
##     reaches the game on tick T (test_a7_pins.gd:9-16);
##   - SETUP happens during INTRO, when no brain runs (main.gd:146-148), or through a
##     per-tick Holder that a test labels where it uses one.
## Tick t = Rivet's (t+1)-th think in FIGHT. spy.seen[t] = what think SAW (fighters
## before the call) and CHOSE (intent, plus the brain's choice/scores if it has them,
## CHANGE-BRIEF D1). lg.rows[t] = the state after both fighters stepped on tick t.

var checks := 0
var failures := 0
var groups := {}     # group -> [passed, failed]

func ok(cond: bool, msg: String, group := "") -> void:
	checks += 1
	if group != "":
		if not groups.has(group):
			groups[group] = [0, 0]
		groups[group][0 if cond else 1] += 1
	if cond:
		print("  PASS  " + msg)
	else:
		failures += 1
		print("  FAIL  " + msg)

func summary() -> void:
	for g in groups:
		print("  group %-4s %d passed, %d failed" % [g, groups[g][0], groups[g][1]])
	print("\n%d checks, %d failed" % [checks, failures])

## The seam: main calls this where it called the brain (main.gd:155).
class Spy:
	var inner
	var main
	var t := -1
	var thought := false
	var seen: Array = []
	var violations: Array = []    # [tick, before, after] when a fighter changed DURING think
	func snap() -> Dictionary:
		var r = main.rivet
		var b = main.bolt
		return {"rx": r.position.x, "bx": b.position.x, "rhp": r.hp, "bhp": b.hp, "rwind": r.wind,
			"bwind": b.wind, "rstate": r.state, "bstate": b.state, "bstate_t": b.state_t,
			"rfacing": r.facing, "bfacing": b.facing}
	func think(dt: float) -> void:
		t += 1
		thought = true
		var before := snap()
		inner.think(dt)
		var after := snap()
		if before != after:
			violations.append([t, before, after])
		var sc = inner.get("scores")
		seen.append({"t": t, "saw": before, "intent": main.rivet.intent.duplicate(),
			"choice": inner.get("choice"), "scores": sc.duplicate() if sc is Dictionary else null})

## After main each tick: logs the stepped state, then parses Bolt's keys for the next tick.
class TickLog extends Node:
	var game
	var spy
	var rows: Array = []
	var schedule := {}            # tick -> [[keycode, pressed]], parsed during tick-1
	var bolt_entries: Array = []  # [tick, new_state]
	var hits: Array = []          # [tick, attacker skin, attack, blocked]
	func _ready() -> void:
		process_physics_priority = 1000
	func _physics_process(_dt: float) -> void:
		if spy.thought:
			spy.thought = false
			var r = game.rivet
			var b = game.bolt
			rows.append({"t": spy.t, "rstate": r.state, "rx": r.position.x, "bx": b.position.x,
				"gap": absf(r.position.x - b.position.x), "rwind": r.wind, "bhp": b.hp, "bstate": b.state})
		for ev in schedule.get(spy.t + 1, []):
			press(ev[0], ev[1])
	static func press(code: int, down: bool) -> void:
		var k := InputEventKey.new()
		k.physical_keycode = code as Key
		k.pressed = down
		Input.parse_input_event(k)

## Before main each tick: a test's labelled per-tick SETUP hold.
class Holder extends Node:
	var hold: Callable
	func _ready() -> void:
		process_physics_priority = -1000
	func _physics_process(_dt: float) -> void:
		if hold.is_valid():
			hold.call()

## Loads the game, applies SETUP during INTRO, wraps the brain. Returns [main, log, holder, spy].
func fresh(bolt_x: float, rivet_x: float, rivet_wind := 100.0, rivet_facing := -1, bolt_hp := 100.0) -> Array:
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
	spy.main = main
	main.brain = spy
	var lg := TickLog.new()
	lg.game = main
	lg.spy = spy
	main.bolt.state_changed.connect(func(_f, _o, n): lg.bolt_entries.append([spy.t, n]))
	for f in [main.bolt, main.rivet]:
		f.hit_landed.connect(func(a, atk, bl): lg.hits.append([spy.t, a.skin, atk, bl]))
	main.add_child(lg)
	var hd := Holder.new()
	main.add_child(hd)
	return [main, lg, hd, spy]

## Waits until n FIGHT ticks are logged, or gives up (a KO or a pause stops the brain).
func run_ticks(lg, n: int, max_frames := -1) -> void:
	var limit := max_frames if max_frames > 0 else n * 2 + 240
	var f := 0
	while lg.rows.size() < n and f < limit:
		await physics_frame
		f += 1

func done(main) -> void:
	main.queue_free()
	await process_frame

func hold_key(lg, t: int, code: int, ticks: int) -> void:
	for pair in [[t, true], [t + ticks, false]]:
		if not lg.schedule.has(pair[0]):
			lg.schedule[pair[0]] = []
		lg.schedule[pair[0]].append([code, pair[1]])

func tap(lg, t: int, code: int) -> void:
	hold_key(lg, t, code, 1)

func first_where(arr: Array, from: int, f: Callable) -> int:
	for i in range(from, arr.size()):
		if f.call(arr[i]):
			return i
	return -1

func attacked(it: Dictionary) -> bool:
	return it.jab or it.cutlass or it.pop

func entry_tick(entries: Array, s: int, from := 0) -> int:
	for e in entries:
		if e[1] == s and e[0] >= from:
			return e[0]
	return -1

## +1 or -1: the direction from Rivet toward Bolt, in what think saw.
func toward(saw: Dictionary) -> int:
	return int(signf(saw.bx - saw.rx))

func gap(saw: Dictionary) -> float:
	return absf(saw.bx - saw.rx)
