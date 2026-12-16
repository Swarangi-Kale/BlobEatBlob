class_name BlobBody
extends Node2D

const N := 40
const SHADER_CODE := """
shader_type canvas_item;
varying vec2 local_pos;
varying vec3 base;
varying float edge;
void vertex() {
	local_pos = VERTEX;
	base = COLOR.rgb;
	edge = COLOR.a;
}
void fragment() {
	float e = clamp(edge, 0.0, 1.0);
	vec2 dir = local_pos / max(length(local_pos), 0.0001);
	vec3 n = normalize(vec3(dir * e, sqrt(max(1.0 - e * e, 0.0001))));
	vec3 light = normalize(vec3(-0.5, -0.6, 0.7));
	float diff = max(dot(n, light), 0.0);
	vec3 col = base * (0.6 + 0.55 * diff);
	col += vec3(1.0) * pow(1.0 - n.z, 3.0) * 0.25;
	float spec = pow(max(reflect(-light, n).z, 0.0), 30.0);
	col += vec3(spec) * 0.7;
	col = mix(col, base * 0.45, smoothstep(0.88, 0.97, e));
	COLOR = vec4(col, 1.0);
}
"""

static var shared_material: ShaderMaterial

var color := Color.WHITE
var pts := PackedVector2Array()
var spiky := false
var spin := 0.0

func _init() -> void:
	show_behind_parent = true
	if shared_material == null:
		var sh := Shader.new()
		sh.code = SHADER_CODE
		shared_material = ShaderMaterial.new()
		shared_material.shader = sh
	material = shared_material

func update_body(r: float, col: Color, vel: Vector2, t: float, pop: float) -> void:
	spin = t * 0.4
	scale = Vector2(r, r)
	color = col
	var dir := vel.normalized() if vel.length() > 1.0 else Vector2.RIGHT
	var s := clampf(vel.length() / 1200.0, 0.0, 0.15)
	pts.resize(N)
	for i in N:
		var a := TAU * i / N
		var w := 0.03 * sin(a * 3.0 + t * 2.6) + 0.02 * sin(a * 5.0 - t * 3.3)
		var p := Vector2.from_angle(a) * (1.0 + w + pop)
		var par := p.dot(dir)
		pts[i] = dir * par * (1.0 + s) + (p - dir * par) * (1.0 - s * 0.5)
	queue_redraw()

func _draw() -> void:
	if pts.size() < 3:
		return
	if spiky:
		var spike := Color(color.lightened(0.5), 1.0)
		for i in 12:
			var a := TAU * i / 12.0 + spin
			draw_colored_polygon(PackedVector2Array([Vector2.from_angle(a - 0.2) * 0.9, Vector2.from_angle(a) * 1.3, Vector2.from_angle(a + 0.2) * 0.9]), spike)
	var inner := Color(color, 0.0)
	var rim := Color(color, 1.0)
	var uv := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	for i in N:
		draw_primitive(PackedVector2Array([Vector2.ZERO, pts[i], pts[(i + 1) % N]]), PackedColorArray([inner, rim, rim]), uv)
