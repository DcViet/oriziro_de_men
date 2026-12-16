class_name Sfx
extends Node
## Âm thanh tổng hợp bằng code lúc khởi động (không cần tệp âm thanh): vài tiếng
## bíp, quét tần và ồn ngắn là đủ cho game chạy.

const RATE := 22050
const VOICES := 6

var enabled := true
var _streams := {}
var _players: Array[AudioStreamPlayer] = []


func _ready() -> void:
	_streams["jump"] = _sweep(380.0, 780.0, 0.13, 0.28, 0)
	_streams["djump"] = _sweep(560.0, 1050.0, 0.12, 0.26, 0)
	_streams["land"] = _sweep(150.0, 70.0, 0.08, 0.3, 2)
	_streams["dew"] = _sweep(920.0, 1560.0, 0.09, 0.22, 0)
	_streams["hit"] = _sweep(240.0, 60.0, 0.3, 0.4, 1)
	_streams["lost"] = _sweep(420.0, 80.0, 0.7, 0.36, 1)
	_streams["swing"] = _sweep(1100.0, 280.0, 0.12, 0.2, 2)
	_streams["smash"] = _sweep(320.0, 70.0, 0.2, 0.4, 2)
	_streams["click"] = _sweep(720.0, 520.0, 0.05, 0.22, 0)
	_streams["win"] = _arpeggio([523.0, 659.0, 784.0, 1046.0], 0.12, 0.28)
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.volume_db = -4.0
		add_child(p)
		_players.append(p)


func play(id: String) -> void:
	if not enabled or not _streams.has(id):
		return
	var voice: AudioStreamPlayer = _players[0]
	for p in _players:
		if not p.playing:
			voice = p
			break
	voice.stream = _streams[id]
	voice.play()


## wave: 0 sin, 1 vuông mềm, 2 ồn.
func _sweep(f0: float, f1: float, dur: float, vol: float, wave: int) -> AudioStreamWAV:
	var n := int(dur * RATE)
	var data := PackedFloat32Array()
	data.resize(n)
	var phase := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in n:
		var k := float(i) / float(n)
		phase += TAU * lerpf(f0, f1, k) / float(RATE)
		var v := sin(phase)
		if wave == 1:
			v = clampf(sin(phase) * 3.0, -1.0, 1.0) * 0.7
		elif wave == 2:
			v = rng.randf_range(-1.0, 1.0) * 0.6 + sin(phase) * 0.4
		var env := minf(k * 30.0, 1.0) * pow(1.0 - k, 1.6)
		data[i] = v * env * vol
	return _wav(data)


func _arpeggio(freqs: Array, note: float, vol: float) -> AudioStreamWAV:
	var per := int(note * RATE)
	var data := PackedFloat32Array()
	data.resize(per * freqs.size())
	for j in freqs.size():
		var f: float = freqs[j]
		for i in per:
			var k := float(i) / float(per)
			var env := minf(k * 40.0, 1.0) * pow(1.0 - k, 1.2)
			data[j * per + i] = sin(TAU * f * float(i) / float(RATE)) * env * vol
	return _wav(data)


func _wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = bytes
	return w
