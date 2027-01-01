extends MeshInstance3D

const CODE := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 hit;
uniform float age = 10.0;
void vertex() {
	float d = distance(VERTEX, hit);
	VERTEX += NORMAL * sin(age * 20.0 - d * 6.0) * exp(-age * 3.0) * max(0.0, 1.0 - d / 2.5) * 0.4;
}
void fragment() {
	if (min(fract(UV.x * 4.0), fract(UV.y * 4.0)) > 0.1) discard;
	ALBEDO = vec3(0.92);
}
"""

var mat := ShaderMaterial.new()
var age := 10.0

func _sheet(st: SurfaceTool, o: Vector3, u: Vector3, v: Vector3, n: Vector3) -> void:
	for i in 12:
		for j in 6:
			for c in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
				var a: float = (i + c.x) / 12.0
				var b: float = (j + c.y) / 6.0
				st.set_normal(n)
				st.set_uv(Vector2(a * u.length(), b * v.length()))
				st.add_vertex(o + u * a + v * b)

func setup(side: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gx := side * 52.5
	var deep := Vector3(side * 2.0, 0, 0)
	var wide := Vector3(0, 0, 7.32)
	var tall := Vector3(0, 2.44, 0)
	_sheet(st, Vector3(gx, 0, -3.66) + deep, wide, tall, Vector3(side, 0, 0))
	_sheet(st, Vector3(gx, 2.44, -3.66), wide, deep, Vector3.UP)
	_sheet(st, Vector3(gx, 0, -3.66), deep, tall, Vector3(0, 0, -1))
	_sheet(st, Vector3(gx, 0, 3.66), deep, tall, Vector3(0, 0, 1))
	mesh = st.commit()
	var shader := Shader.new()
	shader.code = CODE
	mat.shader = shader
	material_override = mat

func ripple(at: Vector3) -> void:
	age = 0.0
	mat.set_shader_parameter("hit", at)

func _process(dt: float) -> void:
	if age < 3.0:
		age += dt
		mat.set_shader_parameter("age", age)
