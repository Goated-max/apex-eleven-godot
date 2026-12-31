extends "res://src/core/rules.gd"

func _keeper(i: int, dt: float) -> void:
	var s := _side(i)
	var p := players[i].position
	var b := ball.position
	if holder == i:
		_pass(i, Vector3(s, 0, 0))
		return
	var t := (-HL * s - b.x) / ball.vel.x if absf(ball.vel.x) > 8.0 else -1.0
	var z := b.z + ball.vel.z * t
	if t > 0.0 and t < 0.45 and absf(z) < 4.0 and act[i] <= 0.0:
		vel[i] = Vector3(0, 0, clampf((z - p.z) / maxf(t, 0.15), -9.0, 9.0))
		pose[i] = 3
		act[i] = 0.6
		return
	var out := 2.5 if absf(b.x + HL * s) < 30.0 else 5.0
	_to(i, Vector3((-HL + out) * s, 0, clampf(b.z * 0.2, -3.2, 3.2)), 6.5, dt)
