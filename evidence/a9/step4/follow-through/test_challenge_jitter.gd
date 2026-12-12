extends "res://tests/check.gd"
## Learner's own challenge test, written from the tutorial's challenge section.

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var a = open("res://scenes/low_wind_retreat.tscn")
	await run_ticks(a, 900)
	var acts: Array = a.agent.history.map(func(h): return h.action)
	var changes := 0
	for t in range(1, acts.size()):
		if acts[t] != acts[t - 1]:
			changes += 1
	ok(changes < 40,
		"CHALLENGE: %d action changes in %d ticks (under 40)" % [changes, acts.size()],
		"CHALLENGE: %d action changes in %d ticks, expected under 40 — add a persistence bonus in agent.gd" % [changes, acts.size()])
	await close(a)
	finish("test_challenge_jitter")
