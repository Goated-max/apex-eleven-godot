extends "res://src/world/pitch.gd"

func _home(i: int) -> Vector3:
	var v: Vector2 = SHAPE[i % 11]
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
	vel[i] = vel[i].move_toward(want, 22.0 * dt)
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
