extends "res://src/entities/actions.gd"

func _kickoff(team: int) -> void:
	for i in 22:
		players[i].position = _home(i)
		vel[i] = Vector3.ZERO
		cool[i] = 0.0 if (i < 11) == (team == 0) else 1.5
	players[team * 11 + 9].position = Vector3(-0.8 * _side(team * 11), 0, 0)
	for p in players:
		p.reset_physics_interpolation()
	ball.position = Vector3(0, 0.2, 0)
	ball.vel = Vector3.ZERO
	ball.reset_physics_interpolation()
	holder = -1
	taker = -1
	flag = -1
	pick = -1
	if sfx:
		sfx.hit("whistle")

func restart() -> void:
	score = [0, 0]
	shots = [0, 0]
	poss = [0.0, 0.0]
	clock = 0.0
	party = 0.0
	half = 1.0
	_kickoff(0)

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
		var defender := 0 if b.x * half < 0.0 else 1
		if last == defender:
			_set_piece(1 - defender, Vector3(signf(b.x) * (HL - 0.5), 0.2, signf(b.z) * (HW - 0.5)), "CORNER")
		else:
			_set_piece(defender, Vector3(signf(b.x) * (HL - 5.5), 0.2, 0), "GOAL KICK")
	else:
		_set_piece(1 - last, Vector3(b.x, 0.2, signf(b.z) * (HW - 0.2)), "THROW-IN")

func _take(id: int, aim: Vector3) -> void:
	var i := taker
	var s := _side(i)
	cool[i] = 0.0
	if set_kind == "PENALTY" or id == 2:
		_shoot(i, aim.z if i < 11 else randf_range(-1.0, 1.0), 0.6)
	elif set_kind == "CORNER" or id == 1:
		_lob(i, Vector3(s * 43.0, 0, randf_range(-6.0, 6.0)))
	else:
		_pass(i, aim if aim != Vector3.ZERO else Vector3(s, 0, 0))
	taker = -1
	set_kind = ""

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
		var gx := HL * _side(team * 11)
		if absf(spot.x - gx) < 16.5 and absf(spot.z) < 20.16:
			_set_piece(team, Vector3(gx - signf(gx) * 11.0, 0.2, 0), "PENALTY")
		else:
			_set_piece(team, Vector3(spot.x, 0.2, spot.z), "FREE KICK")
