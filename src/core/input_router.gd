extends "res://src/entities/ai.gd"

func _on_release(id: int, held: float, drag: Vector2 = Vector2.ZERO) -> void:
	if get_tree().paused:
		return
	if clock >= LENGTH:
		restart()
		return
	if party > 0.0:
		return
	var aim := Vector3(pad.joy.x, 0, pad.joy.y)
	if taker >= 0:
		if taker < 11 and dead <= 0.0:
			_take(1 if id == 3 else id, aim)
		return
	if aim == Vector3.ZERO:
		aim = players[me].basis.z
	var mine := holder == me
	var height := ball.position.y
	var flat := Vector2(ball.position.x - players[me].position.x, ball.position.z - players[me].position.z).length()
	if id == 2 and not mine and flat < 2.2 and height > 0.6 and height < 2.6:
		strike(me, 3, aim.z, 0.6)
		say("HEADER" if height > 1.4 else "VOLLEY")
	elif mine:
		if id == 0 or id == 1:
			var j := _mate(me, aim)
			_offside(me, j)
			var at := players[j].position
			if id == 0:
				_send(me, at, 1.35 if held > 0.25 else 1.0)
			else:
				at.x += 7.0 * _side(me)
				if drag.y < -40.0:
					_lob(me, at)
				else:
					_send(me, at, 1.0)
		elif id == 2:
			var kind := shot_kind(drag)
			strike(me, kind, aim.z, clampf(held / 0.8, 0.15, 1.0))
			say(Hud.KINDS[kind])
		elif id == 3:
			cross(me, aim, drag.y > 40.0)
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
		pose[me] = 5
		act[me] = 0.35
	elif id == 3 and act[me] <= 0.0:
		_slide(me, aim)
