extends CharacterBody2D

const COLOR := Color.DEEP_PINK
const START_SIZE := 2.0
const GROWTH_SHARE := 0.5
const SPEED := 320.0

var size := START_SIZE
var radius: float:
	get:
		return Arena.radius_for(size)
var shown_radius := Arena.radius_for(START_SIZE)
var is_dead := false
var t := 0.0
var pop := 0.0
var smooth_vel := Vector2.ZERO
var body: BlobBody
var trail: Line2D
var knockback := Vector2.ZERO
var invulnerable := 0.0

func _ready() -> void:
	position = Arena.SIZE * 0.5
	_make_trail()
	body = BlobBody.new()
	add_child(body)
	_update_shape()

func _make_trail() -> void:
	trail = Line2D.new()
	trail.top_level = true
	trail.show_behind_parent = true
	trail.end_cap_mode = Line2D.LINE_CAP_ROUND
	var g := Gradient.new()
	g.set_color(0, Color(COLOR, 0.0))
	g.set_color(1, Color(COLOR, 0.35))
	trail.gradient = g
	var c := Curve.new()
	c.add_point(Vector2(0, 0))
	c.add_point(Vector2(1, 1))
	trail.width_curve = c
	add_child(trail)

func _update_shape() -> void:
	var circle := CircleShape2D.new()
	circle.radius = radius
	$CollisionShape2D.shape = circle

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * SPEED + knockback
	knockback = knockback.lerp(Vector2.ZERO, 6.0 * delta)
	move_and_slide()
	position = position.clamp(Vector2.ONE * radius, Arena.SIZE - Vector2.ONE * radius)
	if velocity.length() > 1.0:
		trail.add_point(global_position)
		if trail.get_point_count() > 18:
			trail.remove_point(0)
	elif trail.get_point_count() > 0:
		trail.remove_point(0)

func _process(delta: float) -> void:
	t += delta
	shown_radius = lerpf(shown_radius, radius, 10.0 * delta)
	smooth_vel = smooth_vel.lerp(velocity, 10.0 * delta)
	trail.width = shown_radius * 1.4
	body.update_body(shown_radius, COLOR, smooth_vel, t, pop)
	queue_redraw()
	invulnerable = maxf(invulnerable - delta, 0.0)
	modulate.a = 0.4 if invulnerable > 0.0 and fmod(t, 0.2) < 0.1 else 1.0

func _draw() -> void:
	BlobArt.draw_face(self, shown_radius, smooth_vel, BlobArt.HAPPY, fmod(t, 3.0) < 0.12)
	BlobArt.draw_value(self, shown_radius, "%.1f" % size)	

func meet(blob) -> void:
	if is_dead or blob.is_queued_for_deletion():
		return
	if blob.spiky:
		_hurt(blob)
		return
	if size > blob.size:
		var gain: float = blob.size * GROWTH_SHARE * sqrt(START_SIZE / size)
		_burst(blob.position, blob.color)
		_float_text(blob.position, "+%.1f" % gain)
		_shake(3.0)
		Sfx.eat()
		pop = 0.3
		create_tween().tween_property(self, "pop", 0.0, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		size += gain
		Save.note_size(size)
		blob.queue_free()
		_update_shape()
	elif blob.size > size:
		_die()

func _die() -> void:
	is_dead = true
	Save.submit(size, false)
	Sfx.play("die")
	_burst(position, COLOR)
	_shake(18.0)
	visible = false
	Engine.time_scale = 0.3
	await get_tree().create_timer(0.6, true, false, true).timeout
	Engine.time_scale = 1.0
	$"../GameOver".show_result(Save.title_for("Game over"), size)

func _shake(amount: float) -> void:
	var cam = get_node_or_null("../Camera")
	if cam:
		cam.shake(amount)

func _float_text(pos: Vector2, text: String) -> void:
	var l := Label.new()
	l.text = text
	l.position = pos - Vector2(20, 20)
	l.add_theme_font_size_override("font_size", 28)
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color(0.15, 0.05, 0.2))
	l.add_theme_constant_override("outline_size", 8)
	get_parent().add_child(l)
	var tw := l.create_tween().set_parallel()
	tw.tween_property(l, "position:y", l.position.y - 60.0, 0.7)
	tw.tween_property(l, "modulate:a", 0.0, 0.7)
	tw.chain().tween_callback(l.queue_free)

func _burst(pos: Vector2, col: Color) -> void:
	var p := CPUParticles2D.new()
	var g := Gradient.new()
	g.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	g.offsets = PackedFloat32Array([0.6, 1.0])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 32
	tex.height = 32
	p.texture = tex
	p.position = pos
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 14
	p.lifetime = 0.5
	p.spread = 180.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 80.0
	p.initial_velocity_max = 200.0
	p.scale_amount_min = 0.2
	p.scale_amount_max = 0.5
	p.color = col
	get_parent().add_child(p)
	p.emitting = true
	get_tree().create_timer(1.0).timeout.connect(p.queue_free)

func _hurt(blob) -> void:
	if invulnerable > 0.0:
		return
	var new_size := size * 0.8
	if new_size < 1.5:
		_die()
		return
	_float_text(position, "-%.1f" % (size - new_size))
	_burst(position, COLOR)
	_shake(8.0)
	Sfx.play("hurt")
	size = new_size
	_update_shape()
	invulnerable = 1.2
	knockback = (position - blob.position).normalized() * SPEED * 2.5
