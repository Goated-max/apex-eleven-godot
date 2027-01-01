extends Control

const KINDS: Array[String] = ["POWER SHOT", "FINESSE SHOT", "CHIP SHOT", "LOW DRIVEN"]
const NAMES: Array[String] = ["Holt", "Okafor", "Lindqvist", "Moreau", "Tanaka", "Silveira", "Novak", "Haddad", "Brennan", "Castell", "Dunmore"]
const MENU: Array[String] = ["RESUME", "RESTART", "LENGTH", "OVERLAY", "RESOLUTION", "OPACITY", "FORMATION"]
const RED := Color("d93636")
const BLUE := Color("2b62e3")
const PANEL := Color(0.07, 0.08, 0.12, 0.9)

var m: Node3D
var font: Font = ThemeDB.fallback_font

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_dt: float) -> void:
	size = get_viewport_rect().size
	queue_redraw()

func _item(i: int) -> Rect2:
	return Rect2(size * 0.5 + Vector2(-190, -290 + i * 82), Vector2(380, 70))

func _input(e: InputEvent) -> void:
	if not (e is InputEventScreenTouch and e.pressed):
		return
	var at: Vector2 = e.position
	if not get_tree().paused:
		if at.distance_to(Vector2(size.x - 70, 56)) < 50.0:
			get_tree().paused = true
		return
	for i in MENU.size():
		if _item(i).has_point(at):
			if i > 2:
				m.setting(i)
			elif i == 2:
				m.LENGTH = 120.0 if m.LENGTH >= 360.0 else m.LENGTH + 120.0
				m.restart()
			else:
				if i == 1:
					m.restart()
				get_tree().paused = false

func _txt(at: Vector2, t: String, px: int, w: float, col: Color = Color.WHITE) -> void:
	draw_string(font, at, t, HORIZONTAL_ALIGNMENT_CENTER, w, px, col)

func _box(at: Vector2, s: Vector2, col: Color) -> void:
	draw_rect(Rect2(at, s), col)

func _draw() -> void:
	var total: float = m.clock / m.LENGTH * 5400.0
	var o := Vector2(size.x * 0.5 - 230, 14)
	_box(o, Vector2(120, 50), Color(0.08, 0.7, 0.32))
	_txt(o + Vector2(0, 35), "%02d:%02d" % [int(total) / 60, int(total) % 60], 28, 120)
	_box(o + Vector2(120, 0), Vector2(340, 50), PANEL)
	_box(o + Vector2(130, 10), Vector2(10, 30), RED)
	_box(o + Vector2(440, 10), Vector2(10, 30), BLUE)
	_txt(o + Vector2(142, 36), "HAR", 28, 82)
	_box(o + Vector2(232, 0), Vector2(116, 50), Color.WHITE)
	_txt(o + Vector2(232, 36), "%d - %d" % m.score, 30, 116, Color.BLACK)
	_txt(o + Vector2(356, 36), "NOR", 28, 82)
	var pc := Vector2(size.x - 70, 56)
	draw_circle(pc, 34, PANEL)
	_box(pc + Vector2(-11, -14), Vector2(7, 28), Color.WHITE)
	_box(pc + Vector2(4, -14), Vector2(7, 28), Color.WHITE)

	var tag: Vector2 = m.cam.unproject_position(m.players[m.me].global_position + Vector3(0, 2.5, 0))
	draw_colored_polygon(PackedVector2Array([tag + Vector2(-11, -10), tag + Vector2(11, -10), tag + Vector2(0, 6)]), Color.YELLOW)
	_txt(tag + Vector2(-100, -24), NAMES[m.me % 11], 22, 200)
	_box(tag + Vector2(-35, -18), Vector2(70, 5), Color(0, 0, 0, 0.5))
	_box(tag + Vector2(-35, -18), Vector2(70.0 * m.stamina, 5), Color.LIME_GREEN)

	var mid := Vector2(size.x * 0.5, size.y - 84)
	var flip := 1.0
	_box(mid - Vector2(108, 70), Vector2(216, 140), Color(0.05, 0.2, 0.1, 0.65))
	draw_rect(Rect2(mid - Vector2(105, 68), Vector2(210, 136)), Color(1, 1, 1, 0.5), false, 1.5)
	draw_line(mid + Vector2(0, -68), mid + Vector2(0, 68), Color(1, 1, 1, 0.5), 1.5)
	for i in 22:
		var p: Vector3 = m.players[i].position
		draw_circle(mid + Vector2(p.x, p.z) * 2.0 * flip, 6.0 if i == m.me else 4.0, Color.YELLOW if i == m.me else (RED if i < 11 else BLUE))
	var b: Vector3 = m.ball.position
	draw_circle(mid + Vector2(b.x, b.z) * 2.0 * flip, 3.0, Color.WHITE)

	if m.pad.attack and m.pad.fingers[2] >= 0:
		var kind: int = m.shot_kind(m.pad.cur[2] - m.pad.starts[2])
		var charge := minf(m.pad.times[2] / 0.8, 1.0)
		var at := Vector2(size.x * 0.5 - 180, size.y - 210)
		_box(at, Vector2(360, 18), PANEL)
		_box(at, Vector2(360.0 * charge, 18), Color.GREEN.lerp(Color.RED, charge))
		_txt(at + Vector2(0, -10), KINDS[kind], 28, 360, Color.YELLOW)
		_txt(at + Vector2(-60, 40), "Swipe UP chip   DOWN low   SIDE finesse", 18, 480)

	var msg := ""
	if m.party > 0.0:
		msg = "GOAL!"
	elif m.taker >= 0:
		msg = m.set_kind + ("  -  TAP A BUTTON" if m.taker < 11 else "")
	elif m.banner_t > 0.0:
		msg = m.banner
	if msg != "":
		_box(Vector2(size.x * 0.5 - 260, 100), Vector2(520, 60), PANEL)
		_txt(Vector2(size.x * 0.5 - 260, 142), msg, 34, 520, Color.YELLOW)

	if m.clock >= m.LENGTH:
		var c := size * 0.5
		var sum: float = maxf(1.0, m.poss[0] + m.poss[1])
		var home := int(100.0 * m.poss[0] / sum)
		_box(c - Vector2(260, 170), Vector2(520, 320), PANEL)
		_txt(c + Vector2(-260, -110), "FULL TIME", 42, 520, Color.YELLOW)
		_txt(c + Vector2(-260, -40), "HAR  %d - %d  NOR" % m.score, 36, 520)
		_txt(c + Vector2(-260, 20), "Shots   %d - %d" % m.shots, 28, 520)
		_txt(c + Vector2(-260, 65), "Possession   %d%% - %d%%" % [home, 100 - home], 28, 520)
		_txt(c + Vector2(-260, 125), "Tap a button to play again", 22, 520)

	if get_tree().paused:
		_box(Vector2.ZERO, size, Color(0, 0, 0, 0.6))
		for i in MENU.size():
			var r := _item(i)
			draw_rect(r, PANEL)
			var label := MENU[i]
			if i == 2:
				label = "LENGTH: %d MIN (restarts)" % int(m.LENGTH / 60.0)
			elif i > 2:
				label = m.setting_label(i)
			_txt(r.position + Vector2(0, 45), label, 26, r.size.x)
