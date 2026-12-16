extends Node2D

var opening := {}
var t := 0.0

func open(i: int) -> void:
	opening[i] = Arena.PORTAL_OPEN_TIME

func _process(delta: float) -> void:
	t += delta
	for i in opening.keys():
		opening[i] -= delta
		if opening[i] <= 0.0:
			opening.erase(i)
	queue_redraw()

func _draw() -> void:
	var pts := Arena.portals()
	for i in pts.size():
		var p := pts[i]
		var k := 0.0
		if opening.has(i):
			k = 1.0 - opening[i] / Arena.PORTAL_OPEN_TIME
		var r := Arena.PORTAL_RADIUS * (1.0 + 0.12 * k * sin(t * 18.0))
		draw_circle(p, r * (1.0 + 0.5 * k), Color(0.7, 0.5, 1.0, 0.10 + 0.25 * k))
		draw_circle(p, r, Color(0.18, 0.08, 0.35, 0.7))
		var spin := t * (1.5 + 3.0 * k) * (1.0 if i % 2 == 0 else -1.0)
		for j in 3:
			var rr := r * (0.35 + 0.25 * j)
			var a := spin * (1.0 + 0.4 * j) + j * 2.1
			draw_arc(p, rr, a, a + TAU * 0.6, 24, Color(0.85, 0.75, 1.0, 0.5 + 0.5 * k), 3.0, true)
		draw_arc(p, r, 0.0, TAU, 40, Color(0.85, 0.75, 1.0, 0.6 + 0.4 * k), 3.0, true)
