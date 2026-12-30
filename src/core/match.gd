extends Node3D

const Ball := preload("res://src/physics/ball.gd")
const Touch := preload("res://src/ui/touch_controls.gd")
const HL := 52.5
const HW := 34.0
const LENGTH := 240.0
const SHAPE: Array[Vector2] = [Vector2(-50, 0), Vector2(-35, -22), Vector2(-38, -8), Vector2(-38, 8), Vector2(-35, 22), Vector2(-22, -13), Vector2(-25, 0), Vector2(-22, 13), Vector2(-7, -21), Vector2(-4, 0), Vector2(-7, 21)]

var ball: Ball
var pad: Touch
var cam: Camera3D
var hud: Label
var ring: MeshInstance3D
var players: Array[Node3D] = []
var vel := PackedVector3Array()
var cool := PackedFloat32Array()
var score := [0, 0]
var holder := -1
var last := 0
var me := 9
var clock := 0.0
var stamina := 1.0
var slow := 0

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
	cam = Camera3D.new()
	cam.position = Vector3(0, 20, 34)
	cam.rotation_degrees.x = -32
	cam.fov = 40
	add_child(cam)

func _ready() -> void:
	_world()
	var body := CapsuleMesh.new()
	body.radius = 0.35
	body.height = 1.5
	body.radial_segments = 8
	body.rings = 3
	var head := SphereMesh.new()
	head.radius = 0.23
	head.height = 0.46
	head.radial_segments = 8
	head.rings = 4
	var kits := [_mat(Color("d93636")), _mat(Color("2b62e3"))]
	var keepers := [_mat(Color("e8c51c")), _mat(Color("8b3fd1"))]
	var skin := _mat(Color("c68e6a"))
	var shade := _mat(Color(0, 0, 0, 0.35))
	for i in 22:
		var p := Node3D.new()
		add_child(p)
		players.append(p)
		var team := 0 if i < 11 else 1
		_add(p, body, keepers[team] if i % 11 == 0 else kits[team], Vector3(0, 0.75, 0))
		_add(p, head, skin, Vector3(0, 1.7, 0))
		_add(p, _disc(0.5), shade, Vector3(0, 0.02, 0))
	vel.resize(22)
	cool.resize(22)
	ring = _add(self, _disc(0.8), _mat(Color(1, 0.9, 0.1, 0.5)), Vector3.ZERO)
	ball = Ball.new()
	ball.material_override = _mat(Color.WHITE)
	add_child(ball)
	var ui := CanvasLayer.new()
	add_child(ui)
	pad = Touch.new()
	pad.released.connect(_on_release)
	ui.add_child(pad)
	hud = Label.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	hud.offset_top = 16
	hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_theme_font_size_override("font_size", 30)
	ui.add_child(hud)
	_kickoff(0)

func _home(i: int) -> Vector3:
	var v: Vector2 = SHAPE[i % 11]
	return Vector3(v.x if i < 11 else -v.x, 0, v.y)

func _kickoff(team: int) -> void:
	for i in 22:
		players[i].position = _home(i)
		vel[i] = Vector3.ZERO
		cool[i] = 0.0 if (i < 11) == (team == 0) else 1.5
	players[team * 11 + 9].position = Vector3(-0.8 if team == 0 else 0.8, 0, 0)
	for p in players:
		p.reset_physics_interpolation()
	ball.position = Vector3(0, 0.2, 0)
	ball.vel = Vector3.ZERO
	ball.reset_physics_interpolation()
	holder = -1

func _nearest(team: int, at: Vector3) -> int:
	var best := team * 11 + 1
	var d := INF
	for i in range(team * 11 + 1, team * 11 + 11):
		var e := players[i].position.distance_squared_to(at)
		if e < d:
			d = e
			best = i
	return best

func _steer(i: int, want: Vector3, dt: float) -> void:
	want.y = 0.0
	vel[i] = vel[i].move_toward(want, 22.0 * dt)
	players[i].position += vel[i] * dt
	if vel[i].length_squared() > 0.5:
		players[i].rotation.y = atan2(vel[i].x, vel[i].z)

func _to(i: int, target: Vector3, speed: float, dt: float) -> void:
	var d := target - players[i].position
	d.y = 0.0
	_steer(i, d.limit_length(1.0) * speed, dt)

func _kick(i: int, v: Vector3, spin: float) -> void:
	ball.vel = v
	ball.spin = spin
	cool[i] = 0.5
	holder = -1

func _pass(i: int, aim: Vector3) -> void:
	var best := Vector3.ZERO
	var top := -INF
	var first := 0 if i < 11 else 11
	for j in range(first, first + 11):
		var d := players[j].position - players[i].position
		var s := d.normalized().dot(aim.normalized()) * 2.0 - d.length() * 0.04
		if j != i and s > top:
			top = s
			best = d
	_kick(i, best.normalized() * clampf(best.length() * 0.8 + 7.0, 9.0, 26.0), 0.0)

func _shoot(i: int, aim: float, power: float) -> void:
	var side := 1.0 if i < 11 else -1.0
	var d := Vector3(HL * side, 0, aim * 4.3) - players[i].position
	d.y = 0.0
	var v := d.normalized() * lerpf(17.0, 32.0, power)
	v.y = 1.5 + power * 4.0
	_kick(i, v, -aim * side * 0.15)

func _ai(i: int, chaser: int, dt: float) -> void:
	var p := players[i].position
	var b := ball.position
	var side := 1.0 if i < 11 else -1.0
	if i % 11 == 0:
		if holder == i:
			_pass(i, Vector3(side, 0, 0))
		else:
			_to(i, Vector3(-50.0 * side, 0, clampf(b.z + ball.vel.z * 0.3, -3.2, 3.2)), 6.5, dt)
	elif holder == i:
		var goal := Vector3(HL * side, 0, 0)
		var foe := _nearest(1 if i < 11 else 0, p)
		if p.distance_to(goal) < 22.0:
			_shoot(i, randf_range(-1.0, 1.0), randf_range(0.4, 0.8))
		elif players[foe].position.distance_to(p) < 2.2:
			_pass(i, goal - p)
		else:
			_to(i, goal, 6.0, dt)
	elif i == chaser:
		_to(i, b + ball.vel * 0.25, 6.5, dt)
	else:
		var t := _home(i) + Vector3(b.x * 0.65, 0, b.z * 0.35)
		t.x = clampf(t.x, -HL + 3.0, HL - 3.0)
		_to(i, t, 5.5, dt)

func _possession() -> void:
	var best := -1
	var d := 1.1
	var flat := Vector3(ball.position.x, 0, ball.position.z)
	for i in 22:
		var keeper := i % 11 == 0
		if cool[i] > 0.0 or ball.position.y > (2.4 if keeper else 1.2):
			continue
		var e := players[i].position.distance_to(flat) - (0.7 if keeper else 0.0)
		if e < d:
			d = e
			best = i
	if holder >= 0 and best >= 0 and best != holder:
		cool[holder] = 0.6
	holder = best
	if best < 0:
		return
	last = 0 if best < 11 else 1
	var push := (players[best].position + players[best].basis.z * 0.7 - ball.position) * 10.0
	ball.vel = Vector3(vel[best].x + push.x, ball.vel.y, vel[best].z + push.z)
	ball.spin = 0.0

func _restart() -> void:
	var b := ball.position
	ball.position = Vector3(clampf(b.x, -HL + 1.0, HL - 1.0), 0.2, clampf(b.z, -HW + 0.5, HW - 0.5))
	ball.vel = Vector3.ZERO
	ball.reset_physics_interpolation()
	var taker := _nearest(1 - last, ball.position)
	players[taker].position = Vector3(ball.position.x, 0, ball.position.z)
	players[taker].reset_physics_interpolation()
	cool[taker] = 0.0
	for i in range(last * 11, last * 11 + 11):
		cool[i] = 1.5

func _on_release(id: int, held: float) -> void:
	if clock >= LENGTH:
		score = [0, 0]
		clock = 0.0
		_kickoff(0)
		return
	if id == 2:
		return
	var aim := Vector3(pad.joy.x, 0, pad.joy.y)
	if aim == Vector3.ZERO:
		aim = players[me].basis.z
	if holder == me:
		if id == 0:
			_pass(me, aim)
		else:
			_shoot(me, pad.joy.y, clampf(held / 0.9, 0.0, 1.0))
	elif id == 1:
		vel[me] = (ball.position - players[me].position).normalized() * 11.0

func _physics_process(dt: float) -> void:
	if clock >= LENGTH:
		hud.text = "FULL TIME   HAR %d - %d NOR   (tap a button)" % score
		return
	clock += dt
	var b := ball.position
	var near0 := _nearest(0, b)
	var near1 := _nearest(1, b)
	me = holder if holder >= 0 and holder < 11 else near0
	var sprint := pad.is_held(2) and stamina > 0.05
	stamina = clampf(stamina + (-0.12 if sprint else 0.07) * dt, 0.0, 1.0)
	for i in 22:
		cool[i] = maxf(0.0, cool[i] - dt)
		if i != me:
			_ai(i, near0 if i < 11 else near1, dt)
		elif pad.joy == Vector2.ZERO and holder != me:
			_to(i, b, 4.0, dt)
		else:
			_steer(i, Vector3(pad.joy.x, 0, pad.joy.y) * (9.0 if sprint else 6.5), dt)
	_possession()
	var result := ball.step(dt)
	if result == 2:
		_restart()
	elif result != 0:
		var scorer := 0 if result == 1 else 1
		score[scorer] += 1
		_kickoff(1 - scorer)
	var focus := ball.position + ball.vel * 0.25
	cam.position = cam.position.lerp(Vector3(clampf(focus.x, -40.0, 40.0), 20, focus.z * 0.5 + 34.0), 4.0 * dt)
	cam.fov = lerpf(cam.fov, 35.0 if absf(focus.x) > 33.0 else 40.0, 2.0 * dt)
	ring.position = players[me].position + Vector3(0, 0.04, 0)
	if Engine.get_physics_frames() % 15 == 0:
		var mins := clock / LENGTH * 90.0
		hud.text = "HAR %d - %d NOR    %02d'    STA %d%%    %d FPS" % [score[0], score[1], int(mins), int(stamina * 100), Engine.get_frames_per_second()]

func _process(dt: float) -> void:
	slow = slow + 1 if dt > 0.017 else 0
	if slow >= 10:
		get_viewport().scaling_3d_scale = 0.6
