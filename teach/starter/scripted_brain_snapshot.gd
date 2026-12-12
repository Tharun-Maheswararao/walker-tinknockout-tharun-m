extends RefCounted
## Exercise 3 helper: what a brain decided, scripted so Exercise 3 does not depend
## on Exercises 1 and 2. The agent plays one entry every 20 ticks, in order, and
## keeps the current one here for the debug overlay to read.
## You do not need to change this file for the exercises.

const SCRIPT := [
	{"action": "advance", "scores": {"advance": 0.50, "jab": 0.20, "retreat": 0.05}},
	{"action": "block", "scores": {"block": 0.90, "jab": 0.60, "advance": 0.10}},
	{"action": "jab", "scores": {"jab": 0.70, "cutlass": 0.30, "block": 0.00}},
	{"action": "retreat", "scores": {"retreat": 0.80, "rewind": 0.10, "jab": 0.00}},
]

var last_action := "idle"
var scores := {}
var pop_cd := 0.0

## Moves to the script entry for this tick.
func play(tick: int) -> void:
	var e: Dictionary = SCRIPT[floori(tick / 20.0) % SCRIPT.size()]
	last_action = e.action
	scores = e.scores.duplicate()
	pop_cd = maxf(0.0, 2.8 - tick / 60.0)
