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
	# TODO (Exercise 2): count pop_cd down by dt, collect the candidates, take the
	# best, and let rng.randf() pick among those within TIE of it.
	# Until you use them, Godot's Debugger warns that scores, dt and rng are never
	# used. A warning about dt left when you are done means the cooldown never
	# counts down.
	return "idle"
