@tool
extends Area2D

enum State { WAITING, EMERGING, WANDER, LEAVING, GONE }

@export var radius := 20.0:
	set(value):
		radius = value
		_update_blob()

@export var color := Color.SKY_BLUE:
	set(value):
		color = value
		queue_redraw()

@export var speed := 80.0
var direction := Vector2.from_angle(randf() * TAU)
var turn_timer := 0.0

var t := randf() * 10.0
var pop := 0.0
var smooth_vel := Vector2.ZERO
var move_speed := 0.0
var body: BlobBody
var size := 1.0
var spiky := false

var state := State.WANDER
var wait := 0.0
var emerge_t := 0.0
var target := Vector2.ZERO
var leave_target := Vector2.ZERO
var age := 0.0
var lifetime := randf_range(30.0, 50.0)

func _ready() -> void:
	body = BlobBody.new()
	add_child(body)
	body.spiky = spiky
	_update_blob()
	if Engine.is_editor_hint():
		return
	if state == State.WAITING:
		visible = false
	else:
		_pop_in()

func _update_blob() -> void:
	if not is_node_ready():
		return
	var circle := CircleShape2D.new()
	circle.radius = radius
	$CollisionShape2D.shape = circle
	queue_redraw()

func _pop_in() -> void:
	scale = Vector2(0.05, 0.05)
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# --- state API used by the spawner ---

func enter_via_portal(portal: Vector2, aim: Vector2, delay: float) -> void:
	var n := Arena.inward(portal)
	var dir := (aim - portal).normalized()
	if dir.dot(n) < 0.5:
		dir = (n + dir * 0.5).normalized()
	position = portal
	target = aim
	direction = dir
	wait = delay
	state = State.WAITING

func leave(portal: Vector2) -> void:
	leave_target = portal
	state = State.LEAVING

func is_wandering() -> bool:
	return state == State.WANDER

func is_leaving() -> bool:
	return state == State.LEAVING or state == State.GONE

# Where this blob counts for density: its destination while still entering.
func grid_position() -> Vector2:
	if state == State.WAITING or state == State.EMERGING:
		return target
	return position

# --- visuals ---

func _process(delta: float) -> void:
	if body == null or state == State.WAITING:
		return
	t += delta
	var vel := direction * move_speed
	smooth_vel = smooth_vel.lerp(vel, 8.0 * delta)
	body.update_body(radius, color, smooth_vel, t, pop)
	queue_redraw()

func _draw() -> void:
	var mood: int = BlobArt.SCARED
	var vel := Vector2.ZERO
	if not Engine.is_editor_hint():
		vel = smooth_vel
		var p = get_parent().get("player")
		if spiky or (p and radius > p.radius):
			mood = BlobArt.ANGRY
	BlobArt.draw_face(self, radius, vel, mood, fmod(t, 3.5) < 0.12)
	if not spiky:
		BlobArt.draw_value(self, radius, "%d" % roundi(size), Color(1.0, 0.45, 0.45) if spiky else Color.WHITE)

# squash-and-stretch pop when hitting a wall (unchanged from your original)
func _bounce() -> void:
	if absf(pop) > 0.02:
		return
	pop = -0.12
	create_tween().tween_property(self, "pop", 0.0, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

# --- behaviour ---

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	match state:
		State.WAITING:
			wait -= delta
			if wait <= 0.0:
				_begin_emerge()
		State.EMERGING:
			_emerge(delta)
		State.WANDER:
			age += delta
			_wander(delta)
			_check_contacts()
		State.LEAVING:
			_leave(delta)
			_check_contacts()
		State.GONE:
			move_speed = 0.0

func _check_contacts() -> void:
	for other in get_overlapping_bodies():
		if other.has_method("meet"):
			other.meet(self)

func _begin_emerge() -> void:
	state = State.EMERGING
	visible = true
	modulate.a = 0.6
	emerge_t = 0.0
	_pop_in()

func _emerge(delta: float) -> void:
	emerge_t += delta
	move_speed = maxf(speed, 90.0)
	position += direction * move_speed * delta
	var lo := Vector2.ONE * radius
	var hi := Arena.SIZE - lo
	var inside := position.x >= lo.x and position.x <= hi.x and position.y >= lo.y and position.y <= hi.y
	if (inside and emerge_t > 0.7) or emerge_t > 4.0:
		position = position.clamp(lo, hi)
		modulate.a = 1.0
		turn_timer = randf_range(1.0, 3.0)
		state = State.WANDER

func _wander(delta: float) -> void:
	move_speed = speed
	turn_timer -= delta
	if turn_timer <= 0.0:
		direction = direction.rotated(randf_range(-PI / 2, PI / 2))
		turn_timer = randf_range(1.0, 3.0)

	position += direction * speed * delta

	var arena := Arena.SIZE
	if position.x < radius or position.x > arena.x - radius:
		_bounce()
		direction.x = absf(direction.x) if position.x < radius else -absf(direction.x)
	if position.y < radius or position.y > arena.y - radius:
		_bounce()
		direction.y = absf(direction.y) if position.y < radius else -absf(direction.y)
	position = position.clamp(Vector2.ONE * radius, arena - Vector2.ONE * radius)

func _leave(delta: float) -> void:
	var to := leave_target - position
	if to.length() < 12.0:
		_vanish()
		return
	direction = to.normalized()
	move_speed = maxf(speed, 90.0)
	position += direction * move_speed * delta

func _vanish() -> void:
	state = State.GONE
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "scale", Vector2.ONE * 0.05, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_property(self, "modulate:a", 0.0, 0.35)
	tw.chain().tween_callback(queue_free)
