extends RefCounted

const CROWD := """
shader_type spatial;
render_mode unshaded, cull_disabled;
void vertex() {
	VERTEX.y += max(0.0, sin(TIME * 3.0 + float(INSTANCE_ID))) * 0.15;
}
void fragment() {
	ALBEDO = COLOR.rgb;
}
"""

static func _slab(root: Node3D, size: Vector3, pos: Vector3, rot: Vector3, col: Color) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	if col.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var box := BoxMesh.new()
	box.size = size
	var n := MeshInstance3D.new()
	n.mesh = box
	n.material_override = m
	n.position = pos
	n.rotation = rot
	root.add_child(n)

static func build(root: Node3D) -> void:
	var seats: Array[Transform3D] = []
	for s in [-1.0, 1.0]:
		for row in 5:
			for k in 95:
				seats.append(Transform3D(Basis(), Vector3(-52.0 + k * 1.1, 0.8 + row * 0.8, s * (39.0 + row * 1.2))))
		for row in 8:
			for k in 62:
				seats.append(Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(s * (58.0 + row * 1.2), 0.8 + row * 0.8, -34.0 + k * 1.1)))
		var grey := Color(0.2, 0.22, 0.27)
		_slab(root, Vector3(108, 0.2, 7.2), Vector3(0, 1.7, s * 41.4), Vector3(-s * 0.59, 0, 0), grey)
		_slab(root, Vector3(11.5, 0.2, 70), Vector3(s * 62.2, 2.9, 0), Vector3(0, 0, s * 0.59), grey)
		_slab(root, Vector3(100, 0.8, 0.2), Vector3(0, 0.4, s * 37.0), Vector3.ZERO, Color(0.9, 0.45, 0.05))
		_slab(root, Vector3(2.0, 2.44, 7.32), Vector3(s * 53.55, 1.22, 0), Vector3.ZERO, Color(1, 1, 1, 0.18))
	var quad := QuadMesh.new()
	quad.size = Vector2(0.65, 0.85)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = quad
	mm.instance_count = seats.size()
	for i in seats.size():
		mm.set_instance_transform(i, seats[i])
		mm.set_instance_color(i, Color.from_hsv(randf(), 0.6, randf_range(0.35, 0.95)))
	var shader := Shader.new()
	shader.code = CROWD
	var mat := ShaderMaterial.new()
	mat.shader = shader
	var crowd := MultiMeshInstance3D.new()
	crowd.multimesh = mm
	crowd.material_override = mat
	root.add_child(crowd)
