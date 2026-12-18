extends "res://tests/a9_harness.gd"
## A10 Run 5: the frame-data overlay (F3) is read-only and reports A7's measured
## phase lengths (CHANGE-BRIEF.md §4, §8 failure 6). Written by Claude.
##   ./scripts/run-test.sh test_frame_overlay.gd 60
## O1 the same fight (real brain, same Bolt keys) with the overlay OFF and ON (F3, a
##    real key) is identical tick for tick: positions, states, wind, hp.
## O2 through the overlay, Bolt's jab reads startup 5 / active 6 / recovery 10 ticks
##    and his cutlass 9 / 7 / 18 (A7, evidence/a7/probes/probe_phase_ticks_60fps.txt).
## Exit code = number of failed checks.

const N := 360

## Records what the overlay says about Bolt each tick, after main.
class Reader extends Node:
	var game
	var phases: Array = []    # [state name, phase, n, len] per physics frame in FIGHT
	func _ready() -> void:
		process_physics_priority = 999
	func _physics_process(_dt: float) -> void:
		if game.round_state == game.R.FIGHT:
			var p: Array = game.frame_overlay.phase(game.bolt)
			phases.append([Fighter.POSE[game.bolt.state], p[0], p[1], p[2], game.frame_overlay.line(game.bolt, "BOLT")])

func _initialize() -> void:
	print("test_frame_overlay: F3 frame data, read-only")
	await process_frame
	var off = await fight(false)
	var on = await fight(true)
	ok(not off.visible and on.visible, "O1 SETUP the overlay is hidden by default and F3 shows it", "O1")
	ok(off.rows.size() == N and on.rows.size() == N, "O1 SETUP both fights logged %d ticks (%d, %d)" % [N, off.rows.size(), on.rows.size()], "O1")
	var diff := -1
	for i in mini(off.rows.size(), on.rows.size()):
		if off.rows[i] != on.rows[i]:
			diff = i
			break
	ok(diff == -1, "O1 overlay ON plays out exactly as OFF over %d ticks%s" % [N, "" if diff == -1 else " (first difference at tick %d)" % diff], "O1")
	ok(on.hits > 0 and on.rivet_moved, "O1 the fight was not idle: %d hits, Rivet moved" % on.hits, "O1")
	var whiff = await whiffs()
	for atk in [["jab", [5, 6, 10]], ["cutlass", [9, 7, 18]]]:
		var lens := measured(whiff, atk[0])
		ok(lens == atk[1], "O2 %s through the overlay: startup/active/recovery %s ticks (expected %s)" % [atk[0], lens, atk[1]], "O2")
	var sample := ""
	for p in on.phases:
		if p[1] == "active":
			sample = p[4]
			break
	print("      sample line: '%s'" % sample)
	summary()
	quit(failures)

func fight(show: bool) -> Dictionary:
	var r = await fresh(230, 330)
	var main = r[0]; var lg = r[1]
	var rd := Reader.new()
	rd.game = main
	main.add_child(rd)
	if show:
		TickLog.press(KEY_F3, true)      # during INTRO, through main's real input path
		await physics_frame
		TickLog.press(KEY_F3, false)
	hold_key(lg, 2, KEY_D, 20)
	tap(lg, 40, KEY_J)
	tap(lg, 120, KEY_K)
	hold_key(lg, 200, KEY_A, 30)
	tap(lg, 260, KEY_J)
	await run_ticks(lg, N)
	var x0: float = lg.rows[0].rx if lg.rows.size() > 0 else 0.0
	var moved := false
	for row in lg.rows:
		if absf(row.rx - x0) > 5.0:
			moved = true
	var out := {"rows": lg.rows.slice(0, N), "visible": main.frame_overlay.visible, "phases": rd.phases,
		"hits": lg.hits.size(), "rivet_moved": moved}
	await done(main)
	return out

class Still:
	var me
	var pop_cd := 0.0
	func think(_dt): me.intent = {"move": 0, "jab": false, "cutlass": false, "pop": false, "block": false, "rewind": false}

## O2 on whiffs, as A7 measured them: Rivet out of reach and standing still (a
## stand-in brain), so no hit, hitstop or block cuts a phase short. (v1 read O2 off
## the mixed fight: its jab never started and its cutlass landed, so 5 hitstop ticks
## counted as active and the hit cut recovery short.)
func whiffs() -> Array:
	var r = await fresh(150, 480)
	var main = r[0]; var lg = r[1]; var spy = r[3]
	spy.inner = Still.new()
	spy.inner.me = main.rivet
	var rd := Reader.new()
	rd.game = main
	main.add_child(rd)
	tap(lg, 5, KEY_J)
	tap(lg, 60, KEY_K)
	await run_ticks(lg, 120)
	var out: Array = rd.phases
	await done(main)
	return out

## The length in ticks of each phase of the first `atk` Bolt performed, counted from
## what the overlay reported tick by tick.
func measured(phases: Array, atk: String) -> Array:
	var counts := {"startup": 0, "active": 0, "recovery": 0}
	var started := false
	for p in phases:
		if p[0] == atk:
			started = true
			counts[p[1]] += 1
		elif started:
			break
	return [counts.startup, counts.active, counts.recovery]
