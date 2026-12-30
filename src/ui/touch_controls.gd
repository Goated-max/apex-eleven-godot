extends Control

signal released(id: int, held: float, drag: Vector2)

const OFFS: Array[Vector2] = [Vector2(-310, -100), Vector2(-300, -260), Vector2(-140, -250), Vector2(-130, -90)]
const ATT: Array[String] = ["PASS", "THROUGH", "SHOOT", "SPRINT"]
const DEF: Array[String] = ["SWITCH", "PRESS", "TACKLE", "SLIDE"]
const BR := 68.0

var attack := true
var dots := PackedVector2Array()
var joy := Vector2.ZERO
var fingers: Array[int] = [-1, -1, -1, -1]
var times: Array[float] = [0.0, 0.0, 0.0, 0.0]
var starts: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var stick := -1
var origin := Vector2.ZERO
var knob := Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func is_held(id: int) -> bool:
	return fingers[id] >= 0

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			for i in 4:
				if fingers[i] < 0 and (size + OFFS[i]).distance_to(e.position) < BR * 1.15:
					fingers[i] = e.index
					times[i] = 0.0
					starts[i] = e.position
					Input.vibrate_handheld(15)
					return
			if stick < 0 and e.position.x < size.x * 0.4:
				stick = e.index
				origin = e.position
				knob = origin
		else:
			if e.index == stick:
				stick = -1
				joy = Vector2.ZERO
			for i in 4:
				if fingers[i] == e.index:
					fingers[i] = -1
					released.emit(i, times[i], e.position - starts[i])
		queue_redraw()
	elif e is InputEventScreenDrag and e.index == stick:
		var d: Vector2 = (e.position - origin).limit_length(100.0)
		knob = origin + d
		joy = d / 100.0 if d.length() > 15.0 else Vector2.ZERO
		queue_redraw()

func _process(dt: float) -> void:
	for i in 4:
		if fingers[i] >= 0:
			times[i] += dt
			queue_redraw()

func _draw() -> void:
	for i in 4:
		var c := size + OFFS[i]
		draw_circle(c, BR, Color(1, 1, 1, 0.45 if fingers[i] >= 0 else 0.2))
		draw_string(ThemeDB.fallback_font, c + Vector2(-BR, 8), ATT[i] if attack else DEF[i], HORIZONTAL_ALIGNMENT_CENTER, BR * 2, 22)
	if attack and fingers[2] >= 0:
		draw_rect(Rect2(size + OFFS[2] + Vector2(-BR, -BR - 24), Vector2(BR * 2 * minf(times[2] / 0.9, 1.0), 12)), Color.ORANGE)
	var mid := Vector2(size.x * 0.5, size.y - 84)
	draw_rect(Rect2(mid - Vector2(105, 68), Vector2(210, 136)), Color(0, 0, 0, 0.35))
	for i in dots.size():
		draw_circle(mid + dots[i] * 2.0, 3.5, Color.RED if i < 11 else (Color.DODGER_BLUE if i < 22 else Color.WHITE))
	if stick >= 0:
		draw_circle(origin, 100, Color(1, 1, 1, 0.12))
		draw_circle(knob, 45, Color(1, 1, 1, 0.4))
