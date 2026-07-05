# Arena bounds — single source of truth for both player and enemy
extends Node
class_name ArenaBounds

const LEFT: float = 60.0
const RIGHT: float = 1100.0
const TOP: float = 130.0
const BOTTOM: float = 640.0

static func clamp_point(pos: Vector2) -> Vector2:
	return Vector2(
		clampf(pos.x, LEFT, RIGHT),
		clampf(pos.y, TOP, BOTTOM)
	)
