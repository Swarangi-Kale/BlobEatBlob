class_name Arena
extends RefCounted

const SIZE := Vector2(1280.0, 720.0)
const K := 11.0          # was 15.0, about 0.73x
const P := 0.45

static func radius_for(size: float) -> float:
	return K * pow(size, P)
	
const PORTAL_RADIUS := 33.0   # was 44.0
const PORTAL_OPEN_TIME := 0.9

static func portals() -> PackedVector2Array:
	var w := SIZE.x
	var h := SIZE.y
	return PackedVector2Array([
		Vector2(w * 0.3, 0.0), Vector2(w * 0.5, 0.0), Vector2(w * 0.7, 0.0),
		Vector2(w * 0.3, h), Vector2(w * 0.5, h), Vector2(w * 0.7, h),
		Vector2(0.0, h * 0.3), Vector2(0.0, h * 0.7),
		Vector2(w, h * 0.3), Vector2(w, h * 0.7),
	])

static func inward(p: Vector2) -> Vector2:
	if p.x <= 0.0:
		return Vector2.RIGHT
	if p.x >= SIZE.x:
		return Vector2.LEFT
	if p.y <= 0.0:
		return Vector2.DOWN
	return Vector2.UP

# Temporary stub so files I haven't seen keep compiling. Delete once nothing uses it.
static func zoom_for(_size: float) -> float:
	return 1.0
