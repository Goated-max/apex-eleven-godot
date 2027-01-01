extends "res://src/physics/possession.gd"

func _kick(i: int, v: Vector3, spin: float) -> void:
	ball.vel = v
	ball.spin = spin
	cool[i] = 0.5
	holder = -1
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
		for k in range(11 - first, 22 - first):
			var o := players[k].position - players[i].position
			var along := clampf(o.dot(d) / maxf(d.length_squared(), 0.01), 0.0, 1.0)
			if (o - d * along).length() < 2.0:
				s -= 1.2
		if j != i and s > top:
			top = s
			best = j
	return best

func _offside(i: int, j: int) -> void:
	var s := _side(i)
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
	_kick(i, d.normalized().rotated(Vector3.UP, randf_range(-0.2, 0.2) * (1.0 - stam[i])) * clampf((d.length() * 0.8 + 7.0) * boost, 9.0, 28.0), 0.0)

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

func strike(i: int, kind: int, aim: float, power: float) -> void:
	var s := _side(i)
	var p := players[i].position
	var tz := clampf(aim, -1.0, 1.0) * 3.0
	var dist := Vector2(HL * s - p.x, tz - p.z).length()
	var speed := lerpf(19.0, 34.0, power)
	var vy := 1.2 + power * 4.0
	var spin := 0.0
	if kind == 1:
		var c := signf(tz)
		if absf(tz) <= 0.5:
			c = -1.0 if p.z > 0.0 else 1.0
			tz = c * 2.8
		speed = lerpf(18.0, 26.0, power)
		vy = 2.5 + power * 2.0
		spin = -c * s * 0.35
		tz += c * minf(0.175 * dist * dist / speed, 5.0)
	elif kind == 2:
		var t := clampf(dist / 14.0, 0.8, 1.7)
		speed = dist / t * (1.0 + 0.007 * dist)
		vy = 1.3 / t + 4.9 * t
	elif kind == 3:
		speed = lerpf(22.0, 31.0, power)
		vy = 0.4
	var v := Vector3(HL * s - p.x, 0, tz - p.z).normalized() * speed
	v.y = vy
	_kick(i, v, spin)
	pose[i] = 6
	act[i] = 0.45
	shots[0 if i < 11 else 1] += 1

func _shoot(i: int, aim: float, power: float) -> void:
	strike(i, 1 if i >= 11 and randf() < 0.3 else 0, aim, power)

func cross(i: int, aim: Vector3, low: bool) -> void:
	var s := _side(i)
	var p := players[i].position
	var at: Vector3
	if p.x * s > 25.0 and absf(p.z) > 14.0:
		at = Vector3(s * 43.0, 0, -signf(p.z) * 3.0)
		say("LOW CROSS" if low else "CROSS")
	else:
		var j := _mate(i, aim)
		_offside(i, j)
		at = players[j].position + Vector3(s * 2.0, 0, 0)
		say("DRIVEN PASS" if low else "LOFTED PASS")
	if low:
		_send(i, at, 1.35)
	else:
		_lob(i, at)

func say(t: String) -> void:
	banner = t
	banner_t = 1.4

func shot_kind(drag: Vector2) -> int:
	if drag.length() < 40.0:
		return 0
	if absf(drag.x) > absf(drag.y):
		return 1
	return 2 if drag.y < 0.0 else 3
