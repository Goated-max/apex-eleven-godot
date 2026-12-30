extends MeshInstance3D

const R := 0.2
var vel := Vector3.ZERO
var spin := 0.0
var wood := false

func _init() -> void:
	var s := SphereMesh.new()
	s.radius = R
	s.height = R * 2.0
	s.radial_segments = 10
	s.rings = 6
	mesh = s

# returns 0 in play, 1 goal at +x, -1 goal at -x, 2 out
func step(dt: float) -> int:
	var old := position
	var p := position
	vel.y -= 9.81 * dt
	vel -= vel * (vel.length() * 0.012 * dt)
	vel += Vector3(-vel.z, 0, vel.x) * (spin * dt)
	spin *= 1.0 - 0.5 * dt
	p += vel * dt
	if p.y <= R:
		p.y = R
		if vel.y < -1.5:
			var keep := 0.9 if vel.y > -8.0 else 0.8
			vel = Vector3(vel.x * keep, -vel.y * 0.6, vel.z * keep)
		else:
			vel.y = 0.0
			var roll := maxf(0.0, 1.0 - 0.7 * dt)
			vel.x *= roll
			vel.z *= roll
	position = p
	if absf(old.x) <= 52.5 and absf(p.x) > 52.5:
		var post := absf(absf(p.z) - 3.66) < 0.26 and p.y < 2.7
		var bar := absf(p.y - 2.44) < 0.26 and absf(p.z) < 3.66
		if post or bar:
			position = old
			vel.x *= -0.65
			wood = true
			return 0
		if absf(p.z) < 3.66 and p.y < 2.44:
			return 1 if p.x > 0.0 else -1
		return 2
	return 2 if absf(p.z) > 34.0 else 0
