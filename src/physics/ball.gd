extends MeshInstance3D

const R := 0.2
const HL := 52.5
const POST := 3.66
const BAR := 2.44

var vel := Vector3.ZERO
var spin := 0.0
var wood := false
var netted := false
var net_hit := Vector3.ZERO

func _init() -> void:
	var s := SphereMesh.new()
	s.radius = R
	s.height = R * 2.0
	s.radial_segments = 10
	s.rings = 6
	mesh = s

# rebound off a rounded post or bar
func _bounce(p: Vector3, axis: Vector3) -> Vector3:
	var d := p - axis
	var dist := d.length()
	if dist >= R + 0.06 or dist < 0.001:
		return p
	var n := d / dist
	var vn := vel.dot(n)
	if vn < 0.0:
		vel -= n * vn * 1.7
		wood = wood or vn < -3.0
	return axis + n * (R + 0.06)

# returns 0 in play, 1 goal at +x, -1 goal at -x, 2 out
func step(dt: float) -> int:
	var h := dt / 3.0
	var p := position
	var code := 0
	for sub in 3:
		vel.y -= 9.81 * h
		vel -= vel * (vel.length() * 0.012 * h)
		vel += Vector3(-vel.z, 0, vel.x) * (spin * h)
		spin *= 1.0 - 0.5 * h
		p += vel * h
		if p.y <= R:
			p.y = R
			if vel.y < -1.5:
				var keep := 0.9 if vel.y > -8.0 else 0.8
				vel = Vector3(vel.x * keep, -vel.y * 0.6, vel.z * keep)
			else:
				vel.y = 0.0
				vel *= maxf(0.0, 1.0 - 0.7 * h)
		if netted:
			var back := HL + 2.0 - R
			if absf(p.x) > back:
				p.x = signf(p.x) * back
				if vel.length() > 4.0:
					net_hit = p
				vel *= 0.3
				vel.x = -vel.x * 0.5
			if absf(p.z) > POST - R:
				p.z = signf(p.z) * (POST - R)
				vel *= 0.4
				vel.z = -vel.z * 0.5
			if p.y > BAR - R:
				p.y = BAR - R
				vel.y = -absf(vel.y) * 0.2
			continue
		if absf(absf(p.x) - HL) < 0.5:
			var gx := signf(p.x) * HL
			p = _bounce(p, Vector3(gx, clampf(p.y, 0.0, BAR), POST))
			p = _bounce(p, Vector3(gx, clampf(p.y, 0.0, BAR), -POST))
			p = _bounce(p, Vector3(gx, BAR, clampf(p.z, -POST, POST)))
		if absf(p.x) > HL + R:
			if absf(p.z) < POST and p.y < BAR:
				netted = true
				code = 1 if p.x > 0.0 else -1
			else:
				code = 2
				break
		elif absf(p.z) > 34.0 + R:
			code = 2
			break
	position = p
	return code
