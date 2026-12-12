extends RefCounted
## Exercise 2: pick one action from a table of utility scores.
##
## The agent calls choose_action() once per physics tick (agent.gd) with the
## scores, the tick's dt and its seeded RandomNumberGenerator. Rules:
##   - pop_cd is the pop-gun's cooldown in seconds. The agent sets it to 2.8 when
##     it fires. Count it down by dt every call, never below 0.0. While it is above
##     0.0, "pop" is not a candidate.
##   - An action scoring 0.0 or less is not a candidate. No candidates: "idle".
##   - The highest score wins. Every candidate within TIE of the best counts as
##     tied, and rng picks among the tied ones with rng.randf(). Never the global
##     randf(): with the seeded rng the same fight replays the same.

const TIE := 0.02

var pop_cd := 0.0

func choose_action(scores: Dictionary, dt: float, rng: RandomNumberGenerator) -> String:
	pop_cd = maxf(0.0, pop_cd - dt)
	var best := 0.0
	for a in scores:
		if _allowed(a, scores[a]):
			best = maxf(best, scores[a])
	if best <= 0.0:
		return "idle"
	var tied: Array = []
	for a in scores:
		if _allowed(a, scores[a]) and scores[a] >= best - TIE:
			tied.append(a)
	if tied.size() == 1:
		return tied[0]
	return tied[mini(int(rng.randf() * tied.size()), tied.size() - 1)]

func _allowed(action: String, score: float) -> bool:
	return score > 0.0 and not (action == "pop" and pop_cd > 0.0)
