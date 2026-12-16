class_name BlobArt
extends RefCounted

enum { HAPPY, ANGRY, SCARED }

static func draw_face(c: CanvasItem, r: float, vel: Vector2, mood: int, blink: bool) -> void:
	c.draw_set_transform(vel.limit_length(300.0) / 300.0 * r * 0.15, 0.0, Vector2.ONE)
	var look := vel.normalized() if vel.length() > 1.0 else Vector2.ZERO
	var dark := Color(0.15, 0.05, 0.2)
	var ex := r * 0.3
	var ey := -r * 0.05
	var er := r * 0.2
	var lw := maxf(2.0, r * 0.05)
	for s: float in [-1.0, 1.0]:
		var ec := Vector2(ex * s, ey)
		if blink:
			c.draw_line(ec + Vector2(-er, 0), ec + Vector2(er, 0), dark, lw)
		else:
			c.draw_circle(ec, er, Color.WHITE)
			c.draw_arc(ec, er, 0.0, TAU, 20, dark, 1.5)
			var pc := ec + look * er * 0.4
			c.draw_circle(pc, er * 0.6, dark)
			c.draw_circle(pc + Vector2(-er * 0.2, -er * 0.2), er * 0.2, Color.WHITE)
		if mood == ANGRY:
			c.draw_line(ec + Vector2(s * er * 1.2, -er * 1.7), ec + Vector2(-s * er * 1.0, -er * 0.6), dark, lw)
	match mood:
		HAPPY:
			c.draw_arc(Vector2(0, r * 0.2), r * 0.25, 0.25, PI - 0.25, 14, dark, lw)
		ANGRY:
			c.draw_arc(Vector2(0, r * 0.5), r * 0.22, PI + 0.35, TAU - 0.35, 14, dark, lw)
		SCARED:
			c.draw_circle(Vector2(0, r * 0.35), r * 0.1, dark)
	if mood != ANGRY:
		c.draw_circle(Vector2(-r * 0.58, r * 0.2), r * 0.1, Color(1, 0.4, 0.5, 0.45))
		c.draw_circle(Vector2(r * 0.58, r * 0.2), r * 0.1, Color(1, 0.4, 0.5, 0.45))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func draw_value(c: CanvasItem, r: float, text: String, col := Color.WHITE) -> void:
	var cam := c.get_viewport().get_camera_2d()
	var zoom := cam.zoom.x if cam else 1.0
	var font := ThemeDB.fallback_font
	c.draw_set_transform(Vector2(0, -r - 8.0 / zoom), 0.0, Vector2.ONE / zoom)
	c.draw_string_outline(font, Vector2(-100, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 200, 18, 6, Color(0.15, 0.05, 0.2))
	c.draw_string(font, Vector2(-100, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 200, 18, col)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
