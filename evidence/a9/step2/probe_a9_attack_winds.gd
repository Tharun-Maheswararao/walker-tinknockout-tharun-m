extends "res://tests/test_a9_utility_rules.gd"
## Probe (Claude, A9 Step 2.3), kept here for the record; it ran as
## godot/tests/probe_a9_attack_winds.gd and printed probe_attack_winds.txt.
## In Bolt's scripted fight: every tick on which the brain scored an attack, with
## Rivet's wind, the jab/cutlass scores and the choice. It asserts nothing.
func _initialize() -> void:
	await process_frame
	var a := await mixed_run(false)
	for e in a.seen:
		if e.scores != null and (e.scores.jab > 0.0 or e.scores.cutlass > 0.0):
			print("tick %d wind %.2f jab %.3f cutlass %.3f choice %s" % [e.t, e.saw.rwind, e.scores.jab, e.scores.cutlass, e.choice])
	var counts := {}
	for e in a.seen:
		counts[e.choice] = counts.get(e.choice, 0) + 1
	print("choices %s" % [counts])
	quit(0)
