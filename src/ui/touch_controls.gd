extends Control

signal released(id: int, held: float, drag: Vector2)

const OFFS: Array[Vector2] = [Vector2(-290, -120), Vector2(-310, -285), Vector2(-150, -240), Vector2(-150, -400), Vector2(-110, -90)]
const RAD: Array[float] = [72.0, 62.0, 72.0, 58.0, 66.0]
const ATT: Array[String] = ["PASS", "THROUGH", "SHOOT", "LOB", "SPRINT"]
const DEF: Array[String] = ["SWITCH", "PRESS", "TACKLE", "SLIDE", "SPRINT"]
const TINT: Array[Color] = [Color.DEEP_SKY_BLUE, Color.MEDIUM_PURPLE, Color.ORANGE_RED, Color.GOLD, Color.LIME_GREEN]

var attack := true
var dots := PackedVector2Array()
var joy := Vector2.ZERO
var fingers: Array[int] = [-1, -1, -1, -1, -1]
var times: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]
var starts: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var cur: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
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
			for i in 5:
				if fingers[i] < 0 and (size + OFFS[i]).distance_to(e.position) < RAD[i] * 1.1:
					fingers[i] = e.index
					times[i] = 0.0
					starts[i] = e.position
					cur[i] = e.position
					Input.vibrate_handheld(15)
					return
			if stick < 0 and e.position.x < size.x * 0.4 and e.position.y > 130.0:
				stick = e.index
				origin = e.position
				knob = origin
		else:
			if e.index == stick:
				stick = -1
				joy = Vector2.ZERO
			for i in 5:
				if fingers[i] == e.index:
					fingers[i] = -1
					released.emit(i, times[i], e.position - starts[i])
		queue_redraw()
	elif e is InputEventScreenDrag:
		for i in 5:
			if fingers[i] == e.index:
				cur[i] = e.position
		if e.index == stick:
			var d: Vector2 = (e.position - origin).limit_length(100.0)
			knob = origin + d
			joy = d / 100.0 if d.length() > 15.0 else Vector2.ZERO
		queue_redraw()

func _process(dt: float) -> void:
	for i in 5:
		if fingers[i] >= 0:
			times[i] += dt

func _draw() -> void:
	for i in 5:
		var c := size + OFFS[i]
		var down := fingers[i] >= 0
		draw_circle(c, RAD[i], Color(TINT[i], 0.55) if down else Color(0.05, 0.07, 0.1, 0.5))
		draw_arc(c, RAD[i] - 3.0, 0.0, TAU, 32, TINT[i], 5.0)
		draw_string(ThemeDB.fallback_font, c + Vector2(-RAD[i], 8), ATT[i] if attack else DEF[i], HORIZONTAL_ALIGNMENT_CENTER, RAD[i] * 2.0, 22)
	var at := origin if stick >= 0 else Vector2(190, size.y - 170)
	draw_circle(at, 100, Color(0, 0, 0, 0.25))
	draw_arc(at, 100, 0.0, TAU, 40, Color(1, 1, 1, 0.5), 3.0)
	draw_circle(knob if stick >= 0 else at, 45, Color(1, 1, 1, 0.45))
