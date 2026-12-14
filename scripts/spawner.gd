extends Node

const COUNT := 12
const MIN_RADIUS := 10.0
const MAX_RADIUS := 90.0
const SAFE_GAP := 150.0

@export var npc_scene: PackedScene
@export var player: Node2D

func _process(_delta: float) -> void:
	if player.radius > MAX_RADIUS and not player.is_dead:
		$"../GameOver".show_result("You win!", player.radius)
		return
	while get_child_count() < COUNT:
		_spawn()

func _spawn() -> void:
	var player_radius: float = player.radius
	var npc = npc_scene.instantiate()
	var size := randf_range(player_radius * 0.4, minf(player_radius * 1.4, MAX_RADIUS))
	npc.radius = maxf(size, MIN_RADIUS)
	npc.color = Color.from_hsv(randf(), 0.6, 1.0)
	npc.speed = randf_range(60.0, 110.0)
	npc.position = _safe_position(npc.radius)
	add_child(npc)

func _safe_position(radius: float) -> Vector2:
	var arena := get_viewport().get_visible_rect().size
	var pos := player.position
	while pos.distance_to(player.position) < player.radius + radius + SAFE_GAP:
		pos = Vector2(randf_range(radius, arena.x - radius), randf_range(radius, arena.y - radius))
	return pos
