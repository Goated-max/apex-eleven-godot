extends Node

var bank := {}
var low := 0.0

func _ready() -> void:
	bank["kick"] = _make(0.12, func(t: float) -> float: return sin(t * TAU * 110.0) * exp(-t * 35.0))
	bank["whistle"] = _make(0.45, func(t: float) -> float: return sin(t * TAU * 2300.0 + sin(t * TAU * 35.0) * 3.0) * 0.25)
	bank["goal"] = _make(2.5, func(t: float) -> float: return _noise(0.2) * minf(t * 4.0, 1.0) * (1.0 - t / 2.5) * 2.0)
	var crowd := _make(3.0, func(_t: float) -> float: return _noise(0.05) * 0.5)
	var w: AudioStreamWAV = crowd.stream
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = w.data.size() / 2
	crowd.play()

func _noise(k: float) -> float:
	low += (randf_range(-1.0, 1.0) - low) * k
	return low

func _make(secs: float, f: Callable) -> AudioStreamPlayer:
	var count := int(secs * 22050)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		data.encode_s16(i * 2, int(clampf(f.call(i / 22050.0), -1.0, 1.0) * 30000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	w.data = data
	var p := AudioStreamPlayer.new()
	p.stream = w
	add_child(p)
	return p

func hit(id: String) -> void:
	bank[id].play()
