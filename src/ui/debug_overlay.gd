extends Label

var m: Node3D

func _ready() -> void:
	position = Vector2(20, 90)
	add_theme_font_size_override("font_size", 18)

func _process(_dt: float) -> void:
	if not visible or Engine.get_process_frames() % 15 != 0:
		return
	var fps := maxf(1.0, Engine.get_frames_per_second())
	text = "%d FPS  %.1f ms\nprocess %.2f ms  physics %.2f ms\ndraw calls %d\nresolution %d%%\nAI: %s" % [int(fps), 1000.0 / fps, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), roundi(get_viewport().scaling_3d_scale * 100.0), m.ai_state()]
