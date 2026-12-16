extends Node2D

var bubbles := []

func _ready() -> void:
	for i in 160:
		bubbles.append({"p": Vector2(randf() * Arena.SIZE.x, randf() * Arena.SIZE.y), "r": randf_range(15.0, 90.0), "s": randf_range(10.0, 30.0)})

func _process(delta: float) -> void:
	for b in bubbles:
		b.p = Vector2(b.p.x, b.p.y - b.s * delta)
		if b.p.y < -b.r:
			b.p = Vector2(b.p.x, Arena.SIZE.y + b.r)
	queue_redraw()

func _draw() -> void:
	var size := Arena.SIZE
	var top := Color(0.45, 0.82, 0.9)
	var bottom := Color(0.55, 0.7, 0.95)
	draw_polygon(PackedVector2Array([Vector2(-60, -60), Vector2(size.x + 60, -60), size + Vector2(60, 60), Vector2(-60, size.y + 60)]), PackedColorArray([top, top, bottom, bottom]))
	for gx in range(0, int(size.x) + 1, 200):
		for gy in range(0, int(size.y) + 1, 200):
			draw_circle(Vector2(gx, gy), 4.0, Color(1, 1, 1, 0.18))
	for b in bubbles:
		draw_circle(b.p, b.r, Color(1, 1, 1, 0.12))
		draw_arc(b.p, b.r, 0.0, TAU, 32, Color(1, 1, 1, 0.25), 2.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.6), false, 16.0)
