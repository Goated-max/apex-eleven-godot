extends "res://src/core/game_state.gd"

func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func _add(parent: Node, mesh: Mesh, mat: Material, pos: Vector3) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = mat
	n.position = pos
	parent.add_child(n)
	return n

func _box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b

func _disc(r: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = 0.01
	c.radial_segments = 12
	c.rings = 1
	return c

func _outline(img: Image, r: Rect2i) -> void:
	img.fill_rect(Rect2i(r.position, Vector2i(r.size.x, 2)), Color.WHITE)
	img.fill_rect(Rect2i(r.position.x, r.end.y - 2, r.size.x, 2), Color.WHITE)
	img.fill_rect(Rect2i(r.position, Vector2i(2, r.size.y)), Color.WHITE)
	img.fill_rect(Rect2i(r.end.x - 2, r.position.y, 2, r.size.y), Color.WHITE)

func _world() -> void:
	var img := Image.create(1050, 680, false, Image.FORMAT_RGB8)
	for s in 14:
		img.fill_rect(Rect2i(s * 75, 0, 75, 680), Color(0.16, 0.44, 0.14) if s % 2 == 0 else Color(0.2, 0.52, 0.17))
	for r in [Rect2i(0, 0, 1050, 680), Rect2i(0, 0, 525, 680), Rect2i(0, 138, 165, 404), Rect2i(885, 138, 165, 404), Rect2i(0, 248, 55, 184), Rect2i(995, 248, 55, 184)]:
		_outline(img, r)
	for a in 720:
		var p := Vector2(525, 340) + Vector2.from_angle(a * TAU / 720.0) * 91.5
		img.fill_rect(Rect2i(int(p.x), int(p.y), 2, 2), Color.WHITE)
	img.generate_mipmaps()
	var turf := _mat(Color.WHITE)
	turf.albedo_texture = ImageTexture.create_from_image(img)
	var plane := PlaneMesh.new()
	plane.size = Vector2(105, 68)
	_add(self, plane, turf, Vector3.ZERO)
	_add(self, _box(Vector3(130, 0.1, 90)), _mat(Color(0.1, 0.25, 0.1)), Vector3(0, -0.1, 0))
	var white := _mat(Color.WHITE)
	for x in [-HL, HL]:
		for z in [-3.66, 3.66]:
			_add(self, _box(Vector3(0.14, 2.44, 0.14)), white, Vector3(x, 1.22, z))
		_add(self, _box(Vector3(0.14, 0.14, 7.46)), white, Vector3(x, 2.44, 0))
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, 25, 0)
	add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.08, 0.1, 0.16)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.6, 0.65, 0.75)
	add_child(env)
	cam = Cam.new()
	cam.position = Vector3(0, 20, 34)
	cam.rotation_degrees.x = -32
	cam.fov = 40
	add_child(cam)
