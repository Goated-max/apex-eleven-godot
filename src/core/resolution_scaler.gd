extends Node

var enabled := true
var slow := 0
var fast := 0

func _process(dt: float) -> void:
	slow = slow + 1 if dt > 0.017 else 0
	fast = fast + 1 if dt <= 0.017 else 0
	if not enabled or fast >= 300:
		get_viewport().scaling_3d_scale = 0.75
	elif slow >= 10:
		get_viewport().scaling_3d_scale = 0.6
