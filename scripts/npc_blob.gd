@tool
extends Area2D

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

func _ready() -> void:
	_update_blob()

func _update_blob() -> void:
	if not is_node_ready():
		return
	var circle := CircleShape2D.new()
	circle.radius = radius
	$CollisionShape2D.shape = circle
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)
	
func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_wander(delta)
	for body in get_overlapping_bodies():
		if body.has_method("meet"):
			body.meet(self)

func _wander(delta: float) -> void:
	turn_timer -= delta
	if turn_timer <= 0.0:
		direction = direction.rotated(randf_range(-PI / 2, PI / 2))
		turn_timer = randf_range(1.0, 3.0)

	position += direction * speed * delta

	var arena := get_viewport_rect().size
	if position.x < radius or position.x > arena.x - radius:
		direction.x = absf(direction.x) if position.x < radius else -absf(direction.x)
	if position.y < radius or position.y > arena.y - radius:
		direction.y = absf(direction.y) if position.y < radius else -absf(direction.y)
	position = position.clamp(Vector2.ONE * radius, arena - Vector2.ONE * radius)
