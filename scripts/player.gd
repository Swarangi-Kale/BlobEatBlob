extends CharacterBody2D

const SPEED := 300.0
const GROWTH := 0.5
var radius := 30.0
var is_dead := false

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color.DEEP_PINK)

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * SPEED
	move_and_slide()
	var arena := get_viewport_rect().size
	position = position.clamp(Vector2.ONE * radius, arena - Vector2.ONE * radius)

func _ready() -> void:
	_update_shape()

func _update_shape() -> void:
	var circle := CircleShape2D.new()
	circle.radius = radius
	$CollisionShape2D.shape = circle
	queue_redraw()

func meet(blob) -> void:
	if is_dead or blob.is_queued_for_deletion():
		return
	if radius > blob.radius:
		radius = sqrt(radius * radius + GROWTH * blob.radius * blob.radius)
		blob.queue_free()
		_update_shape()
	elif blob.radius > radius:
		is_dead = true
		$"../GameOver".show_result("Game over", radius)
