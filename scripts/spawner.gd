extends Node

const COUNT := 32
const SPIKY_SIZE := 5
const SPIKY_COUNT := 3
const AREA_BUDGET := 0.16   # max fraction of the arena covered by NPCs
const WIN_SIZE := 60.0
const MIN_SIZE := 1.0
const COLS := 8
const ROWS := 4
const SAFE_DIST := 165.0
const SPIKY_SAFE_DIST := 260.0
const SPAWN_GAP := 0.5
const OBSOLETE := 0.15

@export var npc_scene: PackedScene
@export var player: Node2D

var filled := false
var spawn_cd := 0.0
var ended := false

func _process(delta: float) -> void:
	if player.is_dead:
		return
	if player.size >= WIN_SIZE:
		if not ended:
			ended = true
			Sfx.play("win")
			Save.submit(player.size, true)
		$"../GameOver".show_result(Save.title_for("You win!"), player.size)
		return
	if not filled:
		filled = true
		for i in SPIKY_COUNT:
			_spawn(true, true)
		for i in COUNT:
			_spawn(false, true)
		return

	spawn_cd -= delta
	var spiky := 0
	var regular := 0
	for npc in get_children():
		if npc.is_queued_for_deletion() or npc.is_leaving():
			continue
		if npc.spiky:
			spiky += 1
		else:
			regular += 1
			if npc.is_wandering() and (npc.age > npc.lifetime or npc.size < player.size * OBSOLETE):
				npc.leave(_nearest_portal(npc.position))
	for i in maxi(SPIKY_COUNT - spiky, 0):
		_spawn(true, false)
	if regular < COUNT and spawn_cd <= 0.0:
		_spawn(false, false)
		spawn_cd = SPAWN_GAP

func _spawn(spiky: bool, initial: bool) -> void:
	var size := SPIKY_SIZE
	if not spiky:
		var progress := clampf(player.size / WIN_SIZE, 0.0, 1.0)
		var base := maxf(player.size, 3.0)
		var big_chance := lerpf(0.15, 0.06, progress)
		var roll := randf()
		var f := randf_range(0.05, 0.3)
		if roll < big_chance:
			f = randf_range(1.1, 1.4)
		elif roll < big_chance + 0.25:
			f = randf_range(0.4, 0.9)
		var room := Arena.SIZE.x * Arena.SIZE.y * AREA_BUDGET - _used_area()
		var max_size := pow(sqrt(maxf(room, 0.0) / PI) / Arena.K, 1.0 / Arena.P)
		if max_size < MIN_SIZE:
			return
		size = roundi(clampf(base * f, MIN_SIZE, minf(WIN_SIZE * 0.95, max_size)))

	var npc = npc_scene.instantiate()
	npc.spiky = spiky
	npc.size = size
	npc.radius = Arena.radius_for(size)
	if spiky:
		npc.color = Color(0.6, 0.1, 0.4)
		npc.speed = randf_range(30.0, 55.0)
	else:
		npc.color = Color.from_hsv(randf(), 0.6, 1.0)
		npc.speed = 320.0 * randf_range(0.2, 0.45)
		if size > player.size:
			npc.lifetime = randf_range(15.0, 25.0)

	var safe := SPIKY_SAFE_DIST if spiky else SAFE_DIST
	var aim := _find_position(npc.radius, safe)
	if aim.x < 0.0:
		npc.free()
		return
	if initial:
		npc.position = aim
		npc.age = randf() * npc.lifetime
	else:
		var i := _pick_portal(aim, safe)
		if i < 0:
			npc.free()
			return
		npc.enter_via_portal(Arena.portals()[i], aim, Arena.PORTAL_OPEN_TIME)
		var glow := get_node_or_null("../Portals")
		if glow:
			glow.open(i)
			#Sfx.play("portal")
	add_child(npc)

func _find_position(npc_radius: float, min_dist: float) -> Vector2:
	var cell_size := Arena.SIZE / Vector2(COLS, ROWS)
	var counts := PackedInt32Array()
	counts.resize(COLS * ROWS)
	for npc in get_children():
		if npc.is_queued_for_deletion() or npc.is_leaving():
			continue
		var gp: Vector2 = npc.grid_position()
		var cx := clampi(int(gp.x / cell_size.x), 0, COLS - 1)
		var cy := clampi(int(gp.y / cell_size.y), 0, ROWS - 1)
		counts[cy * COLS + cx] += 1

	var best := 1000000
	var candidates: Array[Vector2i] = []
	for cy in ROWS:
		for cx in COLS:
			var center := (Vector2(cx, cy) + Vector2(0.5, 0.5)) * cell_size
			if center.distance_to(player.position) < min_dist + player.radius:
				continue
			var n := counts[cy * COLS + cx]
			if n < best:
				best = n
				candidates.clear()
			if n == best:
				candidates.append(Vector2i(cx, cy))
	if candidates.is_empty():
		return Vector2(-1.0, -1.0)

	var cell: Vector2i = candidates.pick_random()
	var pos := (Vector2(cell) + Vector2(randf(), randf())) * cell_size
	pos = pos.clamp(Vector2.ONE * npc_radius, Arena.SIZE - Vector2.ONE * npc_radius)
	if pos.distance_to(player.position) < player.radius + npc_radius + 45.0:
		return Vector2(-1.0, -1.0)
	return pos

func _pick_portal(aim: Vector2, min_dist: float) -> int:
	var pts := Arena.portals()
	var best := -1
	var best_d := INF
	for i in pts.size():
		if pts[i].distance_to(player.position) < min_dist + player.radius:
			continue
		var d := pts[i].distance_to(aim)
		if d < best_d:
			best_d = d
			best = i
	return best

func _nearest_portal(pos: Vector2) -> Vector2:
	var best := Vector2.ZERO
	var best_d := INF
	for p in Arena.portals():
		var d := p.distance_to(pos)
		if d < best_d:
			best_d = d
			best = p
	return best
	
func _used_area() -> float:
	var a := 0.0
	for npc in get_children():
		if npc.is_queued_for_deletion() or npc.is_leaving():
			continue
		a += PI * npc.radius * npc.radius
	return a
	
func _ready() -> void:
	Save.begin_run()
