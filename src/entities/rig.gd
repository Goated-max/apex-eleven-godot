extends RefCounted

const CODE := """
shader_type spatial;
uniform vec3 shirt : source_color;
uniform float phase;
uniform float amp;
uniform float kick;
void vertex() {
	if (UV.x != 0.0) {
		float a = sin(phase) * UV.x * amp - (UV.x > 0.9 ? kick * 1.5 : 0.0);
		float y = VERTEX.y - UV.y;
		float z = VERTEX.z;
		VERTEX.y = UV.y + y * cos(a) - z * sin(a);
		VERTEX.z = y * sin(a) + z * cos(a);
	}
}
void fragment() {
	ALBEDO = COLOR.a < 0.5 ? shirt : COLOR.rgb;
	ROUGHNESS = 0.9;
}
"""

static var mesh: ArrayMesh
static var shader: Shader

static func _part(st: SurfaceTool, size: Vector3, pos: Vector3, col: Color, swing: float, pivot: float) -> void:
	var box := BoxMesh.new()
	box.size = size
	var a := box.get_mesh_arrays()
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for i in idx:
		st.set_color(col)
		st.set_uv(Vector2(swing, pivot))
		st.set_normal(n[i])
		st.add_vertex(v[i] + pos)

static func make(kit: Color) -> MeshInstance3D:
	if mesh == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var skin := Color(0.72, 0.52, 0.38)
		var dark := Color(0.08, 0.08, 0.1)
		var shirt := Color(0, 0, 0, 0)
		_part(st, Vector3(0.52, 0.62, 0.28), Vector3(0, 1.22, 0), shirt, 0.0, 0.0)
		_part(st, Vector3(0.5, 0.22, 0.3), Vector3(0, 0.82, 0), dark, 0.0, 0.0)
		_part(st, Vector3(0.28, 0.3, 0.28), Vector3(0, 1.71, 0), skin, 0.0, 0.0)
		_part(st, Vector3(0.3, 0.1, 0.3), Vector3(0, 1.9, -0.02), dark, 0.0, 0.0)
		for s in [-1.0, 1.0]:
			_part(st, Vector3(0.18, 0.72, 0.2), Vector3(s * 0.14, 0.4, 0), skin, s, 0.82)
			_part(st, Vector3(0.2, 0.12, 0.32), Vector3(s * 0.14, 0.06, 0.05), dark, s, 0.82)
			_part(st, Vector3(0.13, 0.6, 0.15), Vector3(s * 0.34, 1.18, 0), shirt, -s * 0.7, 1.46)
		mesh = st.commit()
		shader = Shader.new()
		shader.code = CODE
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("shirt", kit)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = m
	return node
