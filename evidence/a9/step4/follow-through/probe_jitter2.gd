extends "res://tests/check.gd"
## Probe (Claude): where does the solution agent flip actions tick to tick?
## Runs low_wind_retreat (agent wind 10 at gap 60, foe idle) for 900 ticks and
## prints every action change with wind and gap, then counts flips.
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var a = open("res://scenes/low_wind_retreat.tscn")
	var rows := []
	var prev := ""
	var maxw := 0.0
	var t := 0
	while t < 900 and not a.over:
		await physics_frame
		if a.agent.history.size() > t:
			var h = a.agent.history[t]
			var gap: float = absf(a.foe.position.x - a.agent_fighter.position.x)
			if h.action != prev:
				rows.append([t, h.action, snappedf(a.agent_fighter.wind, 0.01), snappedf(gap, 0.1), snappedf(h.scores.get(h.action, 0.0), 0.001)])
				prev = h.action
			maxw = maxf(maxw, a.agent_fighter.wind)
			t += 1
	for r in rows:
		print("tick %d -> %s  wind %.2f gap %.1f score %.3f" % r)
	print("action changes in %d ticks: %d" % [t, rows.size() - 1])
	print("max wind %.2f, final wind %.2f" % [maxw, a.agent_fighter.wind])
	quit(0)
