extends Camera3D

var rest := Vector3(0, 20, 34)
var speed := Vector3.ZERO
var shake := 0.0

func follow(focus: Vector3, close: bool, dt: float) -> void:
	var want := Vector3(clampf(focus.x, -45.0, 45.0), 10.0 if close else 20.0, focus.z * 0.5 + (17.0 if close else 34.0))
	speed += ((want - rest) * 30.0 - speed * 11.0) * dt
	rest += speed * dt
	shake = maxf(0.0, shake - dt * 2.0)
	position = rest + Vector3(randf() - 0.5, randf() - 0.5, 0.0) * shake
	fov = lerpf(fov, 35.0 if absf(focus.x) > 33.0 else 40.0, 2.0 * dt)
