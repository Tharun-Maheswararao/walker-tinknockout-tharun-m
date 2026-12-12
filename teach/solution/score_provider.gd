extends RefCounted
## Exercise 2 helper: fixed score tables, so Exercise 2 can be solved and checked
## without Exercise 1's scorer. A scene picks a table by name (arena.gd: table_name).
## You do not need to change this file for the exercises.

const TABLES := {
	"finisher": {"retreat": 0.40, "jab": 0.85},     # a finishing jab outweighs retreat
	"pop_cooldown": {"pop": 0.90, "advance": 0.30}, # pop wins whenever it is allowed
	"tie": {"jab": 0.60, "cutlass": 0.61},          # within 0.02: a tie
	"empty": {},                                    # nothing to choose from
}

static func scores_for(table_name: String) -> Dictionary:
	return TABLES.get(table_name, {}).duplicate()
