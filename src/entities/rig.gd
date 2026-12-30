extends Skeleton3D

# parent bone, rest position (model space, facing +z)
const BONES := [[-1, Vector3(0, 0.95, 0)], [0, Vector3(0, 1.08, 0)], [1, Vector3(0, 1.3, 0)], [2, Vector3(0, 1.52, 0)], [3, Vector3(0, 1.6, 0)],
	[2, Vector3(0.24, 1.45, 0)], [5, Vector3(0.265, 1.17, 0)], [6, Vector3(0.28, 0.93, 0)],
	[2, Vector3(-0.24, 1.45, 0)], [8, Vector3(-0.265, 1.17, 0)], [9, Vector3(-0.28, 0.93, 0)],
	[0, Vector3(0.11, 0.93, 0)], [11, Vector3(0.11, 0.52, 0)], [12, Vector3(0.11, 0.1, 0)],
	[0, Vector3(-0.11, 0.93, 0)], [14, Vector3(-0.11, 0.52, 0)], [15, Vector3(-0.11, 0.1, 0)]]
const SIDES: Array[int] = [12, 7, 4]
const CODE := """
shader_type spatial;
uniform vec3 shirt : source_color;
uniform vec3 shorts : source_color;
uniform int number = 9;
const int SEG[10] = int[](63, 6, 91, 79, 102, 109, 125, 7, 127, 111);
float digit(vec2 p, int d) {
	if (p.x < 0.0 || p.x > 1.0 || p.y < 0.0 || p.y > 1.0) return 0.0;
	int m = SEG[d];
	bool on = ((m & 1) != 0 && p.y > 0.84) || ((m & 2) != 0 && p.x > 0.7 && p.y > 0.46) || ((m & 4) != 0 && p.x > 0.7 && p.y < 0.54) || ((m & 8) != 0 && p.y < 0.16) || ((m & 16) != 0 && p.x < 0.3 && p.y < 0.54) || ((m & 32) != 0 && p.x < 0.3 && p.y > 0.46) || ((m & 64) != 0 && abs(p.y - 0.5) < 0.08);
	return on ? 1.0 : 0.0;
}
void fragment() {
	vec3 c = COLOR.rgb;
	if (COLOR.a < 0.2) {
		c = shirt;
		if (UV2.x < -0.5) {
			float u = -UV.x;
			float y = (UV.y - 1.2) / 0.24;
			float n = number < 10 ? digit(vec2((u + 0.05) / 0.1, y), number) : digit(vec2((u + 0.11) / 0.09, y), number / 10) + digit(vec2((u - 0.02) / 0.09, y), number % 10);
			c = mix(c, shorts, min(n, 1.0));
		}
	} else if (COLOR.a < 0.5) {
		c = shorts;
	}
	ALBEDO = c;
	ROUGHNESS = 0.85;
}
"""

static var meshes: Array[ArrayMesh] = []
static var shader: Shader

var mi := MeshInstance3D.new()
var cur := PackedFloat32Array()
var tgt := PackedFloat32Array()
var arm := Vector2(0.12, -0.12)
var stride := 0.0

func setup(kit: Color, trim: Color, number: int) -> void:
	for i in BONES.size():
		add_bone("b%d" % i)
		var parent: int = BONES[i][0]
		var at: Vector3 = BONES[i][1]
		if parent >= 0:
			set_bone_parent(i, parent)
			at -= BONES[parent][1]
		set_bone_rest(i, Transform3D(Basis(), at))
	reset_bone_poses()
	cur.resize(BONES.size())
	tgt.resize(BONES.size())
	if meshes.is_empty():
		for sides in SIDES:
			meshes.append(_build(sides))
		shader = Shader.new()
		shader.code = CODE
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("shirt", kit)
	m.set_shader_parameter("shorts", trim)
	m.set_shader_parameter("number", number)
	mi.mesh = meshes[1]
	mi.material_override = m
	add_child(mi)
	mi.skin = create_skin_from_rest_transforms()

func set_lod(level: int) -> void:
	mi.mesh = meshes[level]

# rings run top to bottom as (height, half width, half depth, weight on parent bone)
func _lathe(st: SurfaceTool, sides: int, bone: int, par: int, x: float, z: float, col: Color, rings: Array) -> void:
	for r in rings.size() - 1:
		for s in sides:
			for c in [[r, s], [r + 1, s], [r + 1, s + 1], [r, s], [r + 1, s + 1], [r, s + 1]]:
				var q: Vector4 = rings[c[0]]
				var a: float = TAU * c[1] / sides
				var v := Vector3(x + cos(a) * q.y, q.x, z + sin(a) * q.z)
				st.set_color(col)
				st.set_uv(Vector2(v.x, v.y))
				st.set_uv2(Vector2(sin(a), 0))
				st.set_bones(PackedInt32Array([bone, par, 0, 0]))
				st.set_weights(PackedFloat32Array([1.0 - q.w, q.w, 0.0, 0.0]))
				st.add_vertex(v)

func _build(n: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shirt := Color(0, 0, 0, 0)
	var trim := Color(0, 0, 0, 0.3)
	var skin := Color(0.72, 0.5, 0.36)
	var dark := Color(0.07, 0.06, 0.07)
	_lathe(st, n, 4, 3, 0, 0, skin, [Vector4(1.86, 0.001, 0.001, 0), Vector4(1.83, 0.08, 0.085, 0), Vector4(1.76, 0.115, 0.125, 0), Vector4(1.69, 0.11, 0.12, 0), Vector4(1.62, 0.085, 0.095, 0), Vector4(1.57, 0.001, 0.001, 0)])
	_lathe(st, n, 4, 3, 0, -0.01, dark, [Vector4(1.89, 0.001, 0.001, 0), Vector4(1.855, 0.095, 0.105, 0), Vector4(1.79, 0.124, 0.132, 0), Vector4(1.75, 0.12, 0.128, 0)])
	_lathe(st, n, 3, 2, 0, 0, skin, [Vector4(1.6, 0.055, 0.055, 0), Vector4(1.5, 0.065, 0.065, 0.5)])
	_lathe(st, n, 2, 1, 0, 0, shirt, [Vector4(1.53, 0.08, 0.07, 0), Vector4(1.48, 0.21, 0.11, 0), Vector4(1.38, 0.23, 0.135, 0), Vector4(1.25, 0.19, 0.12, 0.3), Vector4(1.14, 0.16, 0.105, 0.8)])
	_lathe(st, n, 1, 0, 0, 0, shirt, [Vector4(1.15, 0.16, 0.105, 0), Vector4(1.02, 0.155, 0.105, 0.6)])
	_lathe(st, n, 0, 0, 0, 0, trim, [Vector4(1.03, 0.158, 0.108, 0), Vector4(0.95, 0.185, 0.125, 0), Vector4(0.87, 0.16, 0.11, 0), Vector4(0.83, 0.001, 0.001, 0)])
	for k in 2:
		var s := 1.0 if k == 0 else -1.0
		var u := 5 + k * 3
		var t := 11 + k * 3
		_lathe(st, n, u, 2, s * 0.25, 0, shirt, [Vector4(1.52, 0.001, 0.001, 0.5), Vector4(1.47, 0.075, 0.075, 0.4), Vector4(1.36, 0.062, 0.062, 0), Vector4(1.28, 0.055, 0.055, 0)])
		_lathe(st, n, u, 2, s * 0.26, 0, skin, [Vector4(1.28, 0.05, 0.05, 0), Vector4(1.16, 0.043, 0.043, 0)])
		_lathe(st, n, u + 1, u, s * 0.272, 0, skin, [Vector4(1.18, 0.044, 0.044, 0.5), Vector4(1.08, 0.048, 0.048, 0), Vector4(0.93, 0.03, 0.03, 0)])
		_lathe(st, n, u + 2, u + 1, s * 0.282, 0, skin, [Vector4(0.94, 0.03, 0.022, 0.3), Vector4(0.88, 0.045, 0.028, 0), Vector4(0.82, 0.001, 0.001, 0)])
		_lathe(st, n, t, 0, s * 0.11, 0, trim, [Vector4(0.96, 0.1, 0.1, 0.5), Vector4(0.86, 0.098, 0.1, 0.1), Vector4(0.7, 0.082, 0.086, 0)])
		_lathe(st, n, t, 0, s * 0.11, 0, skin, [Vector4(0.71, 0.072, 0.078, 0), Vector4(0.52, 0.055, 0.06, 0)])
		_lathe(st, n, t + 1, t, s * 0.11, 0, shirt, [Vector4(0.54, 0.057, 0.06, 0.5), Vector4(0.42, 0.068, 0.075, 0), Vector4(0.22, 0.045, 0.048, 0), Vector4(0.1, 0.04, 0.042, 0)])
		_lathe(st, n, t + 2, t + 1, s * 0.11, 0.045, dark, [Vector4(0.13, 0.045, 0.06, 0.3), Vector4(0.07, 0.065, 0.12, 0), Vector4(0.01, 0.06, 0.14, 0), Vector4(0.0, 0.001, 0.001, 0)])
	st.generate_normals()
	return st.commit()

# pose: 0 run, 1 pass, 2/4 slide, 3 dive, 5 tackle, 6 shot
func animate(speed: float, pose: int, act: float, dive: float, dribble: bool, cheer: bool, dt: float) -> void:
	stride += speed * dt * 1.8
	tgt.fill(0.0)
	var run := clampf(speed / 9.0, 0.0, 1.0)
	var swing := sin(stride) * (0.25 + 0.85 * run) if speed > 0.3 else 0.0
	var bend := 0.4 + 1.4 * run if speed > 0.3 else 0.0
	var bob := absf(cos(stride)) * 0.05 * run
	var want := Vector2(0.12, -0.12)
	tgt[11] = -swing - 0.05
	tgt[14] = swing - 0.05
	tgt[12] = maxf(0.0, cos(stride)) * bend + 0.08
	tgt[15] = maxf(0.0, -cos(stride)) * bend + 0.08
	tgt[5] = swing * 0.9
	tgt[8] = -swing * 0.9
	tgt[6] = -(0.25 + 1.1 * run)
	tgt[9] = tgt[6]
	tgt[1] = run * 0.2 + (0.16 if dribble else 0.0)
	if speed <= 0.3:
		tgt[2] = sin(Time.get_ticks_msec() * 0.002) * 0.025
	if pose == 1:
		var p := 1.0 - act / 0.3
		tgt[14] = lerpf(0.6, -0.9, smoothstep(0.0, 0.6, p))
		tgt[15] = 0.9 * (1.0 - p)
		want.x = 0.7
	elif pose == 6:
		var p := 1.0 - act / 0.45
		var through := smoothstep(0.3, 0.7, p)
		tgt[14] = lerpf(1.1, -1.7, through)
		tgt[15] = lerpf(1.7, 0.1, through)
		tgt[12] = 0.3
		tgt[1] = -0.15
		want = Vector2(1.2, -0.5)
	elif pose == 5:
		tgt[14] = -1.1
		tgt[11] = 0.5
		tgt[12] = 0.7
		tgt[1] = 0.35
		bob = -0.16
	elif pose == 2 or pose == 4:
		tgt[14] = -0.5
		tgt[11] = -0.2
		tgt[12] = 1.4
		want = Vector2(1.2, -0.7)
	if pose == 3 or cheer:
		want = Vector2(2.8, -2.8)
		tgt[6] = -0.2
		tgt[9] = -0.2
	var k := 1.0 - exp(-dt * (28.0 if pose > 0 else 12.0))
	arm = arm.lerp(want, k)
	for b in cur.size():
		cur[b] = lerpf(cur[b], tgt[b], k)
		var q := Quaternion(Vector3.RIGHT, cur[b])
		if b == 5:
			q = Quaternion(Vector3.BACK, arm.x) * q
		elif b == 8:
			q = Quaternion(Vector3.BACK, arm.y) * q
		set_bone_pose_rotation(b, q)
	set_bone_pose_position(0, Vector3(0, 0.95 + bob, 0))
	var down := pose == 2 or pose == 4
	rotation.x = lerpf(rotation.x, -1.3 if down else 0.0, k)
	rotation.z = lerpf(rotation.z, -dive * 1.4 if pose == 3 else 0.0, k)
	position.y = lerpf(position.y, 0.22 if down or pose == 3 else 0.0, k)
