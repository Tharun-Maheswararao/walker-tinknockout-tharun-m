extends RefCounted
## Response curves for Rivet's utility AI (A9, CHANGE-BRIEF.md §1). Each one turns
## a raw game number into a consideration in [0, 1]. Pure functions: they read
## their arguments only, never the game. Written by Claude.

## 0 at lo, 1 at hi, straight line between, clamped outside.
static func linear(x: float, lo: float, hi: float) -> float:
	return clampf((x - lo) / (hi - lo), 0.0, 1.0)

## 1 at lo, 0 at hi: "the less of x, the more this matters".
static func inverse(x: float, lo: float, hi: float) -> float:
	return 1.0 - linear(x, lo, hi)

## A hard threshold: 1 when x < t, else 0.
static func below(x: float, t: float) -> float:
	return 1.0 if x < t else 0.0

## A hard threshold: 1 when x > t, else 0.
static func above(x: float, t: float) -> float:
	return 1.0 if x > t else 0.0

## Turns a yes/no fact into a consideration.
static func flag(b: bool) -> float:
	return 1.0 if b else 0.0
