extends "res://src/core/match.gd"

const Rig := preload("res://src/entities/rig.gd")
const Stadium := preload("res://src/world/stadium.gd")
const Sfx := preload("res://src/core/audio.gd")

var sfx: Sfx
var rigs: Array[MeshInstance3D] = []
var phase := PackedFloat32Array()
var act := PackedFloat32Array()
var pose := PackedInt32Array() # 1 kick, 2 slide, 3 dive, 4 slide done
var taker := -1
var set_kind := ""
var dead := 0.0
var pick := -1
var flag := -1
var party := 0.0
var next_kick := 0

func _ready() -> void:
	super()
	Stadium.build(self)
	sfx = Sfx.new()
	add_child(sfx)
	phase.resize(22)
	act.resize(22)
	pose.resize(22)
	pad.dots.resize(23)
	var colors := [Color("d93636"), Color("2b62e3"), Color("e8c51c"), Color("8b3fd1")]
	for i in 22:
		players[i].get_child(0).free()
		players[i].get_child(0).free()
		var r := Rig.make(colors[(0 if i < 11 else 1) + (2 if i % 11 == 0 else 0)])
		players[i].add_child(r)
		rigs.append(r)

func _kickoff(team: int) -> void:
	super(team)
	taker = -1
	flag = -1
	pick = -1
	if sfx:
		sfx.hit("whistle")

func _place(i: int, at: Vector3) -> void:
	players[i].position = at
	players[i].reset_physics_interpolation()

func _kick(i: int, v: Vector3, spin: float) -> void:
	super(i, v, spin)
	pose[i] = 1
	act[i] = 0.3
	sfx.hit("kick")

func _mate(i: int, aim: Vector3) -> int:
	var first := 0 if i < 11 else 11
	var best := first + 9
	var top := -INF
	for j in range(first, first + 11):
		var d := players[j].position - players[i].position
		var s := d.normalized().dot(aim.normalized()) * 2.0 - d.length() * 0.04
		if j != i and s > top:
			top = s
			best = j
	return best

func _offside(i: int, j: int) -> void:
	var s := 1.0 if i < 11 else -1.0
	var a := -INF
	var b := -INF
	var first := 11 if i < 11 else 0
	for k in range(first, first + 11):
		var x := players[k].position.x * s
		if x > a:
			b = a
			a = x
		elif x > b:
			b = x
	flag = j if players[j].position.x * s > maxf(maxf(b, ball.position.x * s), 0.0) + 0.3 else -1

func _send(i: int, at: Vector3, boost: float) -> void:
	var d := at - players[i].position
	d.y = 0.0
	_kick(i, d.normalized() * clampf((d.length() * 0.8 + 7.0) * boost, 9.0, 28.0), 0.0)

func _pass(i: int, aim: Vector3) -> void:
	var j := _mate(i, aim)
	if set_kind != "THROW-IN" and set_kind != "CORNER":
		_offside(i, j)
	_send(i, players[j].position, 1.0)

func _lob(i: int, at: Vector3) -> void:
	var d := at - ball.position
	d.y = 0.0
	var t := clampf(d.length() / 18.0, 0.7, 1.8)
	var v := d / t * 1.15
	v.y = 4.9 * t
	_kick(i, v, 0.0)

func _set_piece(team: int, spot: Vector3, kind: String) -> void:
	ball.position = spot
	ball.vel = Vector3.ZERO
	ball.reset_physics_interpolation()
	taker = team * 11 if kind == "GOAL KICK" else _nearest(team, spot)
	_place(taker, Vector3(spot.x, 0, spot.z))
	for i in 22:
		vel[i] = Vector3.ZERO
		act[i] = 0.0
		var d := players[i].position - players[taker].position
		if i != taker and d.length() < 8.0:
			_place(i, players[taker].position + d.normalized() * 9.0)
	if kind == "CORNER":
		for k in [6, 8, 9, 10]:
			if team * 11 + k != taker:
				_place(team * 11 + k, Vector3(signf(spot.x) * randf_range(41.0, 48.0), 0, randf_range(-9.0, 9.0)))
	if kind == "PENALTY":
		_place((1 - team) * 11, Vector3(signf(spot.x) * HL, 0, 0))
	set_kind = kind
	holder = taker
	flag = -1
	dead = 1.5
	sfx.hit("whistle")

func _out() -> void:
	var b := ball.position
	if absf(b.x) > HL:
		var defender := 0 if b.x < 0.0 else 1
		if last == defender:
			_set_piece(1 - defender, Vector3(signf(b.x) * (HL - 0.5), 0.2, signf(b.z) * (HW - 0.5)), "CORNER")
		else:
			_set_piece(defender, Vector3(signf(b.x) * (HL - 5.5), 0.2, 0), "GOAL KICK")
	else:
		_set_piece(1 - last, Vector3(b.x, 0.2, signf(b.z) * (HW - 0.2)), "THROW-IN")

func _take(id: int, aim: Vector3) -> void:
	var i := taker
	var s := 1.0 if i < 11 else -1.0
	cool[i] = 0.0
	if set_kind == "PENALTY" or id == 2:
		_shoot(i, aim.z if i < 11 else randf_range(-1.0, 1.0), 0.6)
	elif set_kind == "CORNER" or id == 1:
		_lob(i, Vector3(s * 43.0, 0, randf_range(-6.0, 6.0)))
	else:
		_pass(i, aim if aim != Vector3.ZERO else Vector3(s, 0, 0))
	taker = -1
	set_kind = ""

func _slide(i: int, dir: Vector3) -> void:
	dir.y = 0.0
	vel[i] = dir.normalized() * 11.0
	pose[i] = 2
	act[i] = 0.7
	cool[i] = 0.9

func _contest(i: int) -> void:
	var p := players[i].position
	if p.distance_to(Vector3(ball.position.x, 0, ball.position.z)) < 1.2 and ball.position.y < 0.8:
		ball.vel = vel[i] * 1.2
		last = 0 if i < 11 else 1
		if holder >= 0:
			cool[holder] = 0.8
		holder = -1
		pose[i] = 4
	elif holder >= 0 and (holder < 11) != (i < 11) and p.distance_to(players[holder].position) < 0.9:
		var team := 0 if holder < 11 else 1
		var spot := players[holder].position
		var gx := HL if team == 0 else -HL
		if absf(spot.x - gx) < 16.5 and absf(spot.z) < 20.16:
			_set_piece(team, Vector3(gx - signf(gx) * 11.0, 0.2, 0), "PENALTY")
		else:
			_set_piece(team, Vector3(spot.x, 0.2, spot.z), "FREE KICK")

func _ai(i: int, chaser: int, dt: float) -> void:
	var p := players[i].position
	if i % 11 == 0 and absf(ball.vel.x) > 8.0:
		var t := ((-HL if i == 0 else HL) - ball.position.x) / ball.vel.x
		var z := ball.position.z + ball.vel.z * t
		if t > 0.0 and t < 0.45 and absf(z) < 4.0 and act[i] <= 0.0:
			vel[i] = Vector3(0, 0, clampf((z - p.z) / maxf(t, 0.15), -9.0, 9.0))
			pose[i] = 3
			act[i] = 0.6
			return
	if i == chaser and taker < 0 and holder >= 0 and (holder < 11) != (i < 11) and cool[i] <= 0.0 and randf() < dt * 0.3 and p.distance_to(ball.position) < 2.5:
		_slide(i, ball.position - p)
		return
	super(i, chaser, dt)

func _on_release(id: int, held: float, drag: Vector2 = Vector2.ZERO) -> void:
	if clock >= LENGTH:
		super(id, held)
		return
	if party > 0.0:
		return
	var flip := -1.0 if clock >= LENGTH * 0.5 else 1.0
	var aim := Vector3(pad.joy.x, 0, pad.joy.y) * flip
	if taker >= 0:
		if taker < 11 and dead <= 0.0:
			_take(id, aim)
		return
	if aim == Vector3.ZERO:
		aim = players[me].basis.z
	if holder == me:
		if id == 0:
			var j := _mate(me, aim)
			_offside(me, j)
			_send(me, players[j].position, 1.35 if held > 0.25 else 1.0)
		elif id == 1:
			var j := _mate(me, aim)
			_offside(me, j)
			var at := players[j].position + Vector3(7, 0, 0)
			if drag.y < -40.0:
				_lob(me, at)
			else:
				_send(me, at, 1.0)
		elif id == 2:
			_shoot(me, aim.z, clampf(held / 0.9, 0.0, 1.0))
			ball.spin += drag.x * flip * 0.002
		elif held < 0.2:
			vel[me] = Vector3(-aim.z, 0, aim.x).normalized() * 9.0
	elif id == 0:
		var old := me
		var best := INF
		for i in range(1, 11):
			var e := players[i].position.distance_to(ball.position)
			if i != old and e < best:
				best = e
				pick = i
	elif id == 2:
		vel[me] = (ball.position - players[me].position).normalized() * 11.0
	elif id == 3 and act[me] <= 0.0:
		_slide(me, aim)

func _animate(i: int, dt: float) -> void:
	var v := vel[i].length()
	phase[i] += v * dt * 1.7
	var m: ShaderMaterial = rigs[i].material_override
	var busy := act[i] > 0.0
	m.set_shader_parameter("phase", phase[i])
	m.set_shader_parameter("amp", minf(v / 7.0, 1.0) * 0.9)
	m.set_shader_parameter("kick", act[i] * 3.0 if busy and pose[i] == 1 else 0.0)
	rigs[i].rotation.x = -1.3 if busy and (pose[i] == 2 or pose[i] == 4) else 0.0
	rigs[i].rotation.z = -signf(players[i].basis.x.dot(vel[i])) * 1.4 if busy and pose[i] == 3 else 0.0
	rigs[i].position.y = 0.25 if busy and pose[i] >= 2 else 0.0

func _camera(dt: float) -> void:
	var f := ball.position + ball.vel * 0.25
	var flip := clock >= LENGTH * 0.5
	var back := (17.0 if party > 0.0 else 34.0) * (-1.0 if flip else 1.0)
	cam.position = cam.position.lerp(Vector3(clampf(f.x, -45.0, 45.0), 10.0 if party > 0.0 else 20.0, f.z * 0.5 + back), 4.0 * dt)
	cam.rotation_degrees = Vector3(-32, 180 if flip else 0, 0)
	cam.fov = lerpf(cam.fov, 35.0 if absf(f.x) > 33.0 else 40.0, 2.0 * dt)

func _physics_process(dt: float) -> void:
	if clock >= LENGTH:
		super(dt)
		return
	if party > 0.0:
		party -= dt
		_camera(dt)
		if party <= 0.0:
			_kickoff(next_kick)
		return
	var was := clock
	clock += dt
	if was < LENGTH * 0.5 and clock >= LENGTH * 0.5:
		_kickoff(1)
		return
	var flip := -1.0 if clock >= LENGTH * 0.5 else 1.0
	var aim := Vector3(pad.joy.x, 0, pad.joy.y) * flip
	var b := ball.position
	var near0 := _nearest(0, b)
	var near1 := _nearest(1, b)
	if holder >= 0 and holder < 11:
		pick = -1
		me = holder
	else:
		me = pick if pick >= 0 else near0
	pad.attack = holder < 11 if holder >= 0 else last == 0
	var sprint := ((pad.attack and pad.is_held(3)) or pad.joy.length() > 0.97) and stamina > 0.05
	stamina = clampf(stamina + (-0.12 if sprint else 0.07) * dt, 0.0, 1.0)
	var helper := -1
	if not pad.attack and pad.is_held(1):
		var best := INF
		for i in range(1, 11):
			var e := players[i].position.distance_to(b)
			if i != me and e < best:
				best = e
				helper = i
	for i in 22:
		cool[i] = maxf(0.0, cool[i] - dt)
		act[i] = maxf(0.0, act[i] - dt)
		if i == taker:
			vel[i] = Vector3.ZERO
		elif act[i] > 0.0 and pose[i] >= 2:
			players[i].position += vel[i] * dt
			vel[i] *= 1.0 - 2.0 * dt
			if pose[i] == 2:
				_contest(i)
		elif i == helper:
			_to(i, b, 7.0, dt)
		elif i != me:
			_ai(i, near0 if i < 11 else near1, dt)
		elif aim == Vector3.ZERO and holder != me and taker < 0:
			_to(i, b, 4.0, dt)
		else:
			_steer(i, aim * (9.0 if sprint else 6.5), dt)
		_animate(i, dt)
	if taker >= 0:
		dead -= dt
		if dead <= 0.0 and taker >= 11:
			_take(0, Vector3.ZERO)
	else:
		_possession()
		if flag >= 0 and holder == flag:
			_set_piece(0 if flag >= 11 else 1, Vector3(b.x, 0.2, b.z), "OFFSIDE")
		else:
			if holder >= 0:
				flag = -1
			var result := ball.step(dt)
			if result == 2:
				_out()
			elif result != 0:
				var scorer := 0 if result == 1 else 1
				score[scorer] += 1
				next_kick = 1 - scorer
				party = 3.0
				sfx.hit("goal")
	_camera(dt)
	ring.position = players[me].position + Vector3(0, 0.04, 0)
	if Engine.get_physics_frames() % 6 == 0:
		for i in 22:
			pad.dots[i] = Vector2(players[i].position.x, players[i].position.z) * flip
		pad.dots[22] = Vector2(b.x, b.z) * flip
		pad.queue_redraw()
		var mins := clock / LENGTH * 90.0
		hud.text = "HAR %d - %d NOR   %02d'   %s\nSTA %d%%   %d FPS   %d draws" % [score[0], score[1], int(mins), "GOAL!" if party > 0.0 else set_kind, int(stamina * 100), Engine.get_frames_per_second(), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)]
