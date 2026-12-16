extends Camera2D

var strength := 0.0

func _ready() -> void:
	position = Arena.SIZE * 0.5
	zoom = Vector2.ONE

func shake(amount: float) -> void:
	strength = maxf(strength, amount)

func _process(delta: float) -> void:
	strength = move_toward(strength, 0.0, 40.0 * delta)
	offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength
