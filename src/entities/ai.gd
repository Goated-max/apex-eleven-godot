extends "res://src/entities/goalkeeper.gd"

var aim_at := PackedVector3Array()
var pace := PackedFloat32Array()

# deepest legal position for an attacker, measured along the attack direction
func _line(i: int) -> float:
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
	return maxf(maxf(b, ball.position.x * s), 0.0) - 0.8

func _plan(i: int) -> void:
	var team := 0 if i < 11 else 1
	var s := _side(i)
	var b := ball.position
	var role := i % 11
	var t := _home(i) + Vector3(b.x * 0.65, 0, b.z * 0.35)
	pace[i] = 5.5
	if last == team:
		var line := _line(i)
		if role >= 8:
			t.x += 9.0 * s
			if int(clock / 3.0 + role) % 2 == 0:
				t.x = line * s
				pace[i] = 7.5
		elif (role == 1 or role == 4) and b.z * _home(i).z > 0.0:
			t.x += 14.0 * s
			pace[i] = 6.5
		if t.x * s > line:
			t.x = line * s
		var gap := t - players[_nearest(1 - team, t)].position
		gap.y = 0.0
		if gap.length() < 5.0:
			t += gap.normalized() * 4.0
	else:
		t.z = lerpf(t.z, b.z, 0.3)
		if role <= 4:
			t.x = clampf(b.x * s - 14.0, -42.0, 2.0) * s
		elif players[i].position.distance_to(b) < 12.0:
			t = Vector3(b.x - 4.0 * s, 0, lerpf(players[i].position.z, b.z, 0.7))
			pace[i] = 6.5
	aim_at[i] = Vector3(clampf(t.x, -HL + 3.0, HL - 3.0), 0, clampf(t.z, -HW + 1.0, HW - 1.0))

func _decide(i: int) -> void:
	var s := _side(i)
	var p := players[i].position
	var goal := Vector3(HL * s, 0, 0)
	var foe := players[_nearest(1 if i < 11 else 0, p)].position
	aim_at[i] = goal
	pace[i] = 6.0
	if p.x * s > 30.0 and absf(p.z) > 16.0:
		cross(i, Vector3(s, 0, 0), false)
	elif p.distance_to(goal) < 22.0:
		_shoot(i, randf_range(-1.0, 1.0), randf_range(0.4, 0.8))
	elif foe.distance_to(p) < 3.0:
		if randf() < 0.7:
			_pass(i, goal - p)
		else:
			aim_at[i] = p + (p - foe).normalized() * 6.0 + Vector3(4.0 * s, 0, 0)

func _ai(i: int, chaser: int, dt: float) -> void:
	if i % 11 == 0:
		_keeper(i, dt)
		return
	if aim_at.size() < 22:
		aim_at.resize(22)
		pace.resize(22)
	var due := (Engine.get_physics_frames() + i) % 6 == 0
	var s := _side(i)
	var p := players[i].position
	var b := ball.position
	var live := taker < 0
	if live and holder == i:
		if due:
			_decide(i)
		if holder == i:
			_to(i, aim_at[i], pace[i], dt)
		return
	if live and cool[i] <= 0.0 and b.y > 1.0 and b.y < 2.4 and p.x * s > 36.0 and Vector2(b.x - p.x, b.z - p.z).length() < 1.4:
		strike(i, 3, randf_range(-1.0, 1.0), 0.5)
		return
	if i == chaser:
		if live and holder >= 0 and (holder < 11) != (i < 11) and cool[i] <= 0.0:
			var d := p.distance_to(players[holder].position)
			if d < 1.5 and randf() < dt * 1.5:
				_tackle(i)
				return
			if d < 3.0 and randf() < dt * 0.15:
				_slide(i, b - p)
				return
		_to(i, b + ball.vel * 0.25, 6.5, dt)
		return
	if due or aim_at[i] == Vector3.ZERO:
		_plan(i)
	_to(i, aim_at[i], pace[i], dt)
