extends RefCounted
## What the agent knows about the fight on one tick: plain numbers copied from
## the two fighters, so scoring code never touches a fighter (read-only by design).
## You do not need to change this file for the exercises.

const FIGHTER := preload("res://fighter.gd")

var wind := 0.0                  # the agent's own spring, 0..100
var hp := 0.0                    # the agent's own health, 0..100
var foe_hp := 0.0                # the opponent's health, 0..100
var gap := 0.0                   # horizontal distance between the two, px
var wall_margin := 0.0           # distance to the arena wall behind the agent, px
var foe_attacking_soon := false  # the foe has just started a jab or cutlass

static func capture(me: Node2D, foe: Node2D) -> RefCounted:
	var s = new()
	s.wind = me.wind
	s.hp = me.hp
	s.foe_hp = foe.hp
	s.gap = absf(foe.position.x - me.position.x)
	var wall: float = me.arena_min if foe.position.x > me.position.x else me.arena_max
	s.wall_margin = absf(me.position.x - wall)
	s.foe_attacking_soon = (foe.state == FIGHTER.S.JAB or foe.state == FIGHTER.S.CUTLASS) and foe.state_t < 0.08
	return s
