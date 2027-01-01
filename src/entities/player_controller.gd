extends "res://src/world/pitch.gd"

func _home(i: int) -> Vector3:
	var v: Vector2 = (SHAPE442 if form[0 if i < 11 else 1] == 1 else SHAPE)[i % 11]
	return Vector3(v.x * _side(i), 0, v.y)

func _place(i: int, at: Vector3) -> void:
	players[i].position = at
	players[i].reset_physics_interpolation()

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
	var speed := vel[i].length()
	stam[i] = clampf(stam[i] + (-0.04 if speed > 6.8 else 0.025) * dt, 0.3, 1.0)
	want *= 0.8 + 0.2 * stam[i]
	var grip := 22.0 - speed * 1.4 if speed > 3.0 and vel[i].dot(want) < 0.7 * speed * want.length() else 22.0
	vel[i] = vel[i].move_toward(want, grip * dt)
	players[i].position += vel[i] * dt
	if vel[i].length_squared() > 0.5:
		players[i].rotation.y = atan2(vel[i].x, vel[i].z)

func _to(i: int, target: Vector3, speed: float, dt: float) -> void:
	var d := target - players[i].position
	d.y = 0.0
	_steer(i, d.limit_length(1.0) * speed, dt)

func _slide(i: int, dir: Vector3) -> void:
	dir.y = 0.0
	vel[i] = dir.normalized() * 11.0
	pose[i] = 2
	act[i] = 0.7
	cool[i] = 0.9

func _animate(i: int, dt: float, cheer: bool = false) -> void:
	var r := rigs[i]
	var p := players[i].position
	if (Engine.get_physics_frames() + i) % 12 == 0:
		var d := cam.position.distance_to(p)
		r.set_lod(0 if d < 34.0 else (1 if d < 46.0 else 2))
	if cam.is_position_in_frustum(p + Vector3.UP):
		var busy := act[i] > 0.0
		r.animate(vel[i].length(), pose[i] if busy else 0, act[i], signf(players[i].basis.x.dot(vel[i])), holder == i, cheer, dt)
