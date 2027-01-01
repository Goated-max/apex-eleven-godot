extends Node3D

const Ball := preload("res://src/physics/ball.gd")
const Touch := preload("res://src/ui/touch_controls.gd")
const HL := 52.5
const HW := 34.0
var LENGTH := 240.0
const SHAPE: Array[Vector2] = [Vector2(-50, 0), Vector2(-35, -22), Vector2(-38, -8), Vector2(-38, 8), Vector2(-35, 22), Vector2(-22, -13), Vector2(-25, 0), Vector2(-22, 13), Vector2(-7, -21), Vector2(-4, 0), Vector2(-7, 21)]
var ball: Ball
var pad: Touch
var cam: Cam
var hud: Label
var ring: MeshInstance3D
var players: Array[Node3D] = []
var vel := PackedVector3Array()
var cool := PackedFloat32Array()
var score := [0, 0]
var holder := -1
var last := 0
var me := 9
var clock := 0.0
var stamina := 1.0
var slow := 0
const Rig := preload("res://src/entities/rig.gd")
const Stadium := preload("res://src/world/stadium.gd")
const Sfx := preload("res://src/core/audio.gd")
var sfx: Sfx
var rigs: Array[Rig] = []
var phase := PackedFloat32Array()
var act := PackedFloat32Array()
var pose := PackedInt32Array() # 1 kick, 2 slide, 3 dive, 4 slide done
var taker := -1
var set_kind := ""
var dead := 0.0
var pick := -1
var flag := -1
var party := 0.0
var next_kick := 0
const Hud := preload("res://src/ui/hud.gd")
var banner := ""
var banner_t := 0.0
var shots := [0, 0]
var poss := [0.0, 0.0]

const Cam := preload("res://src/camera/broadcast_camera.gd")
const Scaler := preload("res://src/core/resolution_scaler.gd")
const Overlay := preload("res://src/ui/debug_overlay.gd")
var half := 1.0
var bshadow: MeshInstance3D
var scaler: Scaler
var overlay: Overlay

func _side(i: int) -> float:
	return half if i < 11 else -half

const Net := preload("res://src/world/goal_net.gd")
const SHAPE442: Array[Vector2] = [Vector2(-50, 0), Vector2(-35, -22), Vector2(-38, -8), Vector2(-38, 8), Vector2(-35, 22), Vector2(-20, -22), Vector2(-23, -7), Vector2(-23, 7), Vector2(-20, 22), Vector2(-6, -8), Vector2(-6, 8)]
var form := [0, 1]
var stam := PackedFloat32Array()
var nets: Array[Net] = []
