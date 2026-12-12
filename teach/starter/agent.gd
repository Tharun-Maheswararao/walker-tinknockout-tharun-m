extends RefCounted
## The utility-AI agent. Once per physics tick arena.gd calls think(): it copies
## the fight into an ArenaSnapshot, gets a score per action, picks one, and writes
## its fighter's intent. It writes nothing else in the world.
##
## Where the scores come from depends on the scene's brain_mode:
##   "scorer"    Exercise 1's UtilityScorer (the real thing)
##   "table"     a fixed ScoreProvider table, for Exercise 2
##   "scripted"  a ScriptedBrainSnapshot, for Exercise 3
## Everything it decides is kept (history) so a check can read it afterwards.
## You do not need to change this file for the exercises.

const SNAPSHOT := preload("res://arena_snapshot.gd")
const SCORER := preload("res://utility_scorer.gd")
const SELECTOR := preload("res://utility_selector.gd")
const PROVIDER := preload("res://score_provider.gd")
const SCRIPTED := preload("res://scripted_brain_snapshot.gd")
const POP_COOLDOWN := 2.8

var me: Node2D
var foe: Node2D
var mode := "scorer"
var table_name := ""
var rng := RandomNumberGenerator.new()
var scorer = SCORER.new()
var selector = SELECTOR.new()
var scripted = SCRIPTED.new()

var considerations := {}   # this tick's five considerations (scorer mode)
var scores := {}           # this tick's score per action
var last_action := "idle"  # this tick's choice
var history: Array = []    # one entry per tick: {tick, considerations, scores, action}
var pop_cd: float:
	get:
		return selector.pop_cd

func think(tick: int, dt: float) -> void:
	var s = SNAPSHOT.capture(me, foe)
	considerations = {}
	if mode == "scripted":
		scripted.play(tick)
		scores = scripted.scores.duplicate()
		last_action = scripted.last_action
	else:
		if mode == "table":
			scores = PROVIDER.scores_for(table_name)
		else:
			considerations = scorer.considerations(s)
			scores = scorer.action_scores(considerations, s)
		last_action = selector.choose_action(scores, dt, rng)
		if last_action == "pop":
			selector.pop_cd = POP_COOLDOWN
	me.intent = _intent_for(last_action)
	history.append({"tick": tick, "considerations": considerations.duplicate(), "scores": scores.duplicate(), "action": last_action})

func _intent_for(action: String) -> Dictionary:
	var i := {"move": 0, "jab": false, "cutlass": false, "pop": false, "block": false, "rewind": false}
	match action:
		"retreat":
			i.move = -me.toward_foe()
		"advance":
			i.move = me.toward_foe()
		"rewind", "block", "pop", "jab", "cutlass":
			i[action] = true
	return i
