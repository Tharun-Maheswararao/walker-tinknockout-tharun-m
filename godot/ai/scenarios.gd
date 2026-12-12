extends RefCounted
## A9 named scenario setups (CHANGE-BRIEF.md v1.3, "Agent count & scenarios"; plan
## D2). Written by Claude. Each one is a set of starting values that puts Rivet's
## utility AI in one situation of the brief's rules. They are only starting values:
## from the first FIGHT tick on, the real game and the real brain run as usual.
##
## The game: godot --path godot -- --scenario=low_hp_finisher
##   main.gd applies it after every reset, so each rematch replays it.
## Tests apply them during INTRO with apply(main, name).
##
## Positions are feet x in the arena 132..500 (main.gd:13); facing -1 = left.

const ALL := {
	# R1: Rivet below 25 wind next to a healthy Bolt: he walks away, then rewinds.
	"low_wind_retreat": {"bolt_x": 260.0, "rivet_x": 320.0, "rivet_wind": 20.0, "rivet_facing": -1, "bolt_hp": 100.0},
	# R2: Rivet faces Bolt within 90 px; press J or K and he blocks the startup.
	"close_startup_threat": {"bolt_x": 260.0, "rivet_x": 320.0, "rivet_wind": 100.0, "rivet_facing": -1, "bolt_hp": 100.0},
	# R3: wall to wall (368 px), full wind, pop ready: a pop on the first tick. He then
	# walks in; another pop 2.8 s later only if Bolt has kept the gap above 230.
	"long_range_pop": {"bolt_x": 132.0, "rivet_x": 500.0, "rivet_wind": 100.0, "rivet_facing": -1, "bolt_hp": 100.0, "pop_cd": 0.0},
	# R1: low wind, but Bolt at 5 hp within 64 px: the finishing jab beats retreat.
	"low_hp_finisher": {"bolt_x": 260.0, "rivet_x": 320.0, "rivet_wind": 20.0, "rivet_facing": -1, "bolt_hp": 5.0},
}

## Sets the starting values of scenario `name` on main's fighters, and pop_cd on
## `brain` if the scenario has one (main passes its own brain; a test that wraps
## main.brain passes the real one). Returns false, changing nothing, if there is no
## such scenario.
static func apply(main: Node, name: String, brain = null) -> bool:
	if not ALL.has(name):
		return false
	var s: Dictionary = ALL[name]
	main.bolt.position.x = s.bolt_x
	main.rivet.position.x = s.rivet_x
	main.rivet.wind = s.rivet_wind
	main.rivet.facing = s.rivet_facing
	main.bolt.hp = s.bolt_hp
	if s.has("pop_cd") and brain != null:
		brain.pop_cd = s.pop_cd
	return true
