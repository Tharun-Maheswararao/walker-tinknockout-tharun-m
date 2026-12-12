extends RefCounted
## Exercise 1: turn raw fight numbers into considerations in [0, 1], then combine
## them into one utility score per action.
##
## The agent calls considerations() and action_scores() once per physics tick
## (agent.gd). You write the five score_* methods. Each one takes an ArenaSnapshot
## (arena_snapshot.gd) and returns a float that must stay inside [0.0, 1.0] for ANY
## input, even silly ones (wind 150, gap 999).

const STRIKE_GAP := 64.0   # close enough to hit
const SAFE_GAP := 170.0    # far enough to rewind safely
const WALL_MARGIN := 12.0  # this close to the wall behind: nowhere left to back off

# ---- Exercise 1: the five considerations --------------------------------------

## How badly the agent needs to back off and rewind: high when its wind is low.
func score_retreat_need(s) -> float:
	return inverse(s.wind, 0.0, 50.0)

## How good a finishing jab is: high when the foe is nearly out (one jab does 7)
## AND close enough to hit, and only if there is wind left to swing.
func score_finisher_value(s) -> float:
	if s.wind <= 0.0:
		return 0.0
	return inverse(s.foe_hp, 7.0, 30.0) * inverse(s.gap, STRIKE_GAP, 120.0)

## How urgent a block is: high when the foe has just started an attack nearby.
func score_block_threat(s) -> float:
	if not s.foe_attacking_soon:
		return 0.0
	return inverse(s.gap, 60.0, 120.0)

## How good a long-range pop-gun shot is: far away and well wound.
func score_pop_value(s) -> float:
	return linear(s.gap, 200.0, 300.0) * linear(s.wind, 50.0, 100.0)

## How much walking in is worth: more the further away the foe is.
func score_advance_value(s) -> float:
	return linear(s.gap, STRIKE_GAP, 200.0)

## Response curves. linear: 0 at lo, 1 at hi, clamped. inverse: 1 at lo, 0 at hi.
static func linear(x: float, lo: float, hi: float) -> float:
	return clampf((x - lo) / (hi - lo), 0.0, 1.0)

static func inverse(x: float, lo: float, hi: float) -> float:
	return 1.0 - linear(x, lo, hi)

# ---- provided: the agent uses these; you do not need to change them ----------

## The five considerations for one snapshot, by name.
func considerations(s) -> Dictionary:
	return {
		"retreat_need": score_retreat_need(s),
		"finisher_value": score_finisher_value(s),
		"block_threat": score_block_threat(s),
		"pop_value": score_pop_value(s),
		"advance_value": score_advance_value(s),
	}

## Combines the considerations into one utility per action. Multiplying means
## "all of these must be true"; (1 - x) means "unless x".
func action_scores(c: Dictionary, s) -> Dictionary:
	var close := 1.0 if s.gap <= STRIKE_GAP else 0.0
	var room_to_back_off := 0.0 if (s.gap >= SAFE_GAP or s.wall_margin <= WALL_MARGIN) else 1.0
	var low: float = c.retreat_need * (1.0 - c.finisher_value)   # a finisher outweighs backing off
	return {
		"retreat": low * room_to_back_off,
		"rewind": low * (1.0 - room_to_back_off),
		"block": 0.9 * c.block_threat,
		"pop": c.pop_value,
		"advance": 0.5 * c.advance_value * (1.0 - c.retreat_need),
		"jab": maxf(c.finisher_value, 0.6 * close * (1.0 - c.retreat_need)),
		"cutlass": 0.4 * close * (1.0 - c.retreat_need),
	}
