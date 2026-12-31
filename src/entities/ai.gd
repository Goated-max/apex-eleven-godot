extends "res://src/entities/goalkeeper.gd"

func _ai(i: int, chaser: int, dt: float) -> void:
	if i % 11 == 0:
		_keeper(i, dt)
		return
	var s := _side(i)
	var p := players[i].position
	var b := ball.position
	var live := taker < 0
	if live and holder == i:
		var goal := Vector3(HL * s, 0, 0)
		if p.x * s > 30.0 and absf(p.z) > 16.0:
			cross(i, Vector3(s, 0, 0), false)
		elif p.distance_to(goal) < 22.0:
			_shoot(i, randf_range(-1.0, 1.0), randf_range(0.4, 0.8))
		elif players[_nearest(1 if i < 11 else 0, p)].position.distance_to(p) < 2.2:
			_pass(i, goal - p)
		else:
			_to(i, goal, 6.0, dt)
		return
	if live and cool[i] <= 0.0 and b.y > 1.0 and b.y < 2.4 and p.x * s > 36.0 and Vector2(b.x - p.x, b.z - p.z).length() < 1.4:
		strike(i, 3, randf_range(-1.0, 1.0), 0.5)
		return
	if i == chaser:
		if live and holder >= 0 and (holder < 11) != (i < 11) and cool[i] <= 0.0 and randf() < dt * 0.3 and p.distance_to(b) < 2.5:
			_slide(i, b - p)
		else:
			_to(i, b + ball.vel * 0.25, 6.5, dt)
		return
	var t := _home(i) + Vector3(b.x * 0.65, 0, b.z * 0.35)
	t.x = clampf(t.x, -HL + 3.0, HL - 3.0)
	_to(i, t, 5.5, dt)
