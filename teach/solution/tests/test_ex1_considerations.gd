extends "res://tests/check.gd"
## Exercise 1 (LO1): considerations in [0, 1] that move the right way.
## Opens each scene, lets the agent think for 3 ticks, and reads the five
## considerations it computed on tick 0 (agent.history[0]) with YOUR
## UtilityScorer. Seeded, 60 ticks per second.

const NAMES := ["retreat_need", "finisher_value", "block_threat", "pop_value", "advance_value"]
const SCENES := ["low_wind_retreat", "high_wind_retreat", "close_startup_threat", "long_range_pop",
	"low_hp_finisher", "far_low_hp", "out_of_range"]

func _initialize() -> void:
	call_deferred("run")

func first_tick(scene: String) -> Dictionary:
	var a = open("res://scenes/%s.tscn" % scene)
	await run_ticks(a, 3)
	var c: Dictionary = a.agent.history[0].considerations
	await close(a)
	return c

func run() -> void:
	print("Exercise 1: normalize combat considerations (utility_scorer.gd)\n")
	var c := {}
	for s in SCENES:
		c[s] = await first_tick(s)

	var bad := []
	for s in SCENES:
		for n in NAMES:
			var v: float = c[s][n]
			if not (v >= 0.0 and v <= 1.0):
				bad.append("%s=%.2f in %s" % [n, v, s])
	ok(bad.is_empty(),
		"EX1: all five considerations stay inside [0.0, 1.0] in all %d scenes, out_of_range included (wind 150, gap 999)" % SCENES.size(),
		"EX1: considerations outside [0.0, 1.0]: %s — clamp every score (clampf(x, 0.0, 1.0)) so even silly inputs stay in range" % ", ".join(bad))

	var lo: float = c.low_wind_retreat.retreat_need
	var hi: float = c.high_wind_retreat.retreat_need
	ok(lo > hi,
		"EX1: retreat score at wind=10 (foe_hp=80) %.2f exceeds wind=90 %.2f" % [lo, hi],
		"EX1: expected retreat score at wind=10 (foe_hp=80) to exceed wind=90, got %.2f vs %.2f — clamp and normalize wind into [0.0, 1.0] in UtilityScorer.score_retreat_need()." % [lo, hi])

	var fin_low: float = c.low_hp_finisher.finisher_value
	var fin_healthy: float = c.low_wind_retreat.finisher_value
	ok(fin_low > fin_healthy,
		"EX1: finisher score with the foe at 5 hp %.2f exceeds the foe at 80 hp %.2f (both 60 px away)" % [fin_low, fin_healthy],
		"EX1: expected the finisher score to rise when foe_hp <= 7.0 at close range: foe at 5 hp %.2f vs foe at 80 hp %.2f (both 60 px away) — make score_finisher_value() high when one 7-damage jab would finish the foe" % [fin_low, fin_healthy])

	var fin_far: float = c.far_low_hp.finisher_value
	ok(fin_low > fin_far,
		"EX1: finisher score at 60 px %.2f exceeds 200 px %.2f (foe at 5 hp)" % [fin_low, fin_far],
		"EX1: expected the finisher score to fall when the foe is out of reach: 60 px %.2f vs 200 px %.2f (foe at 5 hp) — a jab only lands within about 64 px, so use the gap in score_finisher_value() too" % [fin_low, fin_far])

	var a = open("res://scenes/close_startup_threat.tscn")
	tap(a, 2, KEY_J)
	await run_ticks(a, 8)
	var before: float = a.agent.history[1].considerations.block_threat
	var during := 0.0
	for t in range(3, 6):
		during = maxf(during, a.agent.history[t].considerations.block_threat)
	await close(a)
	ok(during > before,
		"EX1: block threat after the foe's jab starts (J on tick 2) %.2f exceeds before it %.2f" % [during, before],
		"EX1: expected the block threat to rise when the foe starts a jab 60 px away: %.2f after vs %.2f before — use foe_attacking_soon and the gap in score_block_threat()" % [during, before])

	var pop_far: float = c.long_range_pop.pop_value
	var pop_near: float = c.close_startup_threat.pop_value
	ok(pop_far > pop_near,
		"EX1: pop value at 368 px %.2f exceeds 60 px %.2f (wind 100)" % [pop_far, pop_near],
		"EX1: expected the pop value to be higher far away: 368 px %.2f vs 60 px %.2f (wind 100) — the pop-gun is for range, so rise with the gap in score_pop_value()" % [pop_far, pop_near])

	var adv_far: float = c.far_low_hp.advance_value
	var adv_near: float = c.close_startup_threat.advance_value
	ok(adv_far > adv_near,
		"EX1: advance value at 200 px %.2f exceeds 60 px %.2f" % [adv_far, adv_near],
		"EX1: expected the advance value to be higher far away: 200 px %.2f vs 60 px %.2f — walking in is worth more the further the foe is, in score_advance_value()" % [adv_far, adv_near])
	finish("test_ex1_considerations")
