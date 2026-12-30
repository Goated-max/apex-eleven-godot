extends "res://src/entities/player_controller.gd"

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
