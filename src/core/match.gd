extends "res://src/core/input_router.gd"

func _ready() -> void:
	_world()
	Stadium.build(self)
	var shade := _mat(Color(0, 0, 0, 0.35))
	var colors := [Color("d93636"), Color("2b62e3"), Color("e8c51c"), Color("8b3fd1")]
	for i in 22:
		var p := Node3D.new()
		add_child(p)
		players.append(p)
		var sh := _add(p, _disc(0.55), shade, Vector3(0, 0.02, 0))
		sh.scale.z = 0.7
		var r := Rig.new()
		p.add_child(r)
		r.setup(colors[(0 if i < 11 else 1) + (2 if i % 11 == 0 else 0)], Color(0.95, 0.95, 0.95) if i < 11 else Color(0.06, 0.08, 0.2), i % 11 + 1)
		rigs.append(r)
	vel.resize(22)
	cool.resize(22)
	phase.resize(22)
	act.resize(22)
	pose.resize(22)
	stam.resize(22)
	stam.fill(1.0)
	for end in [-1.0, 1.0]:
		var n := Net.new()
		add_child(n)
		n.setup(end)
		nets.append(n)
	ring = _add(self, _disc(0.8), _mat(Color(1, 0.9, 0.1, 0.5)), Vector3.ZERO)
	bshadow = _add(self, _disc(0.28), shade, Vector3.ZERO)
	ball = Ball.new()
	ball.material_override = _mat(Color.WHITE)
	add_child(ball)
	sfx = Sfx.new()
	add_child(sfx)
	scaler = Scaler.new()
	add_child(scaler)
	var ui := CanvasLayer.new()
	add_child(ui)
	pad = Touch.new()
	pad.released.connect(_on_release)
	ui.add_child(pad)
	var top := CanvasLayer.new()
	top.layer = 5
	add_child(top)
	var h := Hud.new()
	h.m = self
	top.add_child(h)
	overlay = Overlay.new()
	overlay.m = self
	top.add_child(overlay)
	_kickoff(0)

func setting(i: int) -> void:
	if i == 3:
		overlay.visible = not overlay.visible
	elif i == 4:
		scaler.enabled = not scaler.enabled
	elif i == 6:
		form[0] = 1 - form[0]
	else:
		pad.modulate.a = 0.35 if pad.modulate.a > 0.9 else pad.modulate.a + 0.325

func setting_label(i: int) -> String:
	if i == 3:
		return "DEBUG OVERLAY: " + ("ON" if overlay.visible else "OFF")
	if i == 4:
		return "DYNAMIC RESOLUTION: " + ("ON" if scaler.enabled else "OFF")
	if i == 6:
		return "FORMATION: " + ("4-4-2" if form[0] == 1 else "4-3-3")
	return "CONTROL OPACITY: %d%%" % roundi(pad.modulate.a * 100.0)

func ai_state() -> String:
	if taker >= 0:
		return "set piece " + set_kind
	if holder < 0:
		return "loose ball"
	return ("HAR" if holder < 11 else "NOR") + " #%d on ball" % (holder % 11 + 1)

func _physics_process(dt: float) -> void:
	if clock >= LENGTH:
		return
	if party > 0.0:
		party -= dt
		_net_step(dt)
		for i in 22:
			var scoring := (0 if i < 11 else 1) != next_kick
			act[i] = 0.0
			if scoring and i % 11 != 0:
				_to(i, Vector3(ball.position.x * 0.8, 0, 20.0 + (i % 11) * 0.9), 5.0, dt)
			else:
				vel[i] = Vector3.ZERO
			_animate(i, dt, scoring)
		cam.follow(ball.position, true, dt)
		if party <= 0.0:
			_kickoff(next_kick)
		return
	var was := clock
	clock += dt
	banner_t = maxf(0.0, banner_t - dt)
	if was < LENGTH * 0.5 and clock >= LENGTH * 0.5:
		half = -1.0
		stamina = 1.0
		_kickoff(1)
		say("HALF TIME - ENDS CHANGED")
		return
	var aim := Vector3(pad.joy.x, 0, pad.joy.y)
	var b := ball.position
	var near0 := _nearest(0, b)
	var near1 := _nearest(1, b)
	if holder >= 0 and holder < 11:
		pick = -1
		me = holder
	else:
		me = pick if pick >= 0 else near0
	pad.attack = holder < 11 if holder >= 0 else last == 0
	var sprint := ((pad.attack and pad.is_held(4)) or pad.joy.length() > 0.97) and stamina > 0.05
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
		elif act[i] > 0.0 and pose[i] >= 2 and pose[i] <= 4:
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
				poss[0 if holder < 11 else 1] += dt
			var result := ball.step(dt)
			if ball.wood:
				ball.wood = false
				cam.shake = 0.5
			if result == 2:
				_out()
			elif result != 0:
				var scorer := 0 if result * half > 0.0 else 1
				score[scorer] += 1
				next_kick = 1 - scorer
				party = 3.0
				cam.shake = 1.0
				sfx.hit("goal")
	cam.follow(ball.position + ball.vel * 0.25, false, dt)
	ring.position = players[me].position + Vector3(0, 0.04, 0)
	bshadow.position = Vector3(ball.position.x, 0.03, ball.position.z)
	bshadow.scale = Vector3.ONE * (1.0 + ball.position.y * 0.15)

func _net_step(dt: float) -> void:
	ball.step(dt)
	bshadow.position = Vector3(ball.position.x, 0.03, ball.position.z)
	if ball.net_hit != Vector3.ZERO:
		nets[0 if ball.net_hit.x < 0.0 else 1].ripple(ball.net_hit)
		ball.net_hit = Vector3.ZERO
