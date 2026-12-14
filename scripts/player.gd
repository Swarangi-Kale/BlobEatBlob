extends CharacterBody2D

const SPEED := 300.0
const RADIUS := 30.0

func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS, Color.DEEP_PINK)

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * SPEED
	move_and_slide()
