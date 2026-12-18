extends Node
class_name SoundFxSys
## Hệ thống Âm thanh Tương tác Trung cổ (100% Procedural AudioStreamWAV — 0 KB tài nguyên nặng, tương thích PC / Web / iPhone Safari!)

var muted := false
var _player: AudioStreamPlayer
var _bgm_player: AudioStreamPlayer
var _sfx_click: AudioStreamWAV
var _sfx_build: AudioStreamWAV
var _sfx_march: AudioStreamWAV
var _sfx_event: AudioStreamWAV

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.volume_db = -8.0
	add_child(_player)
	_sfx_click = _gen_tone(520.0, 340.0, 0.055, 0.25)
	_sfx_build = _gen_chord(330.0, 495.0, 0.14, 0.30)
	_sfx_march = _gen_chord(220.0, 330.0, 0.22, 0.32)
	_sfx_event = _gen_tone(145.0, 82.0, 0.35, 0.40)

	# v3.0 Nhạc nền Đàn Hạc Trung Cổ D-Dorian siêu nhẹ (tắt/bật chung với nút 🔊!)
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.volume_db = -18.0
	_bgm_player.stream = _gen_medieval_harp_loop()
	add_child(_bgm_player)
	if not DisplayServer.get_name().to_lower().contains("headless"):
		_bgm_player.play()

func set_muted(val: bool) -> void:
	muted = val
	if _bgm_player:
		if muted:
			_bgm_player.stop()
		elif not _bgm_player.playing:
			_bgm_player.play()

func _gen_medieval_harp_loop() -> AudioStreamWAV:
	var sr := 22050
	var dur := 6.4
	var n := int(float(sr) * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	# D-Dorian medieval harp notes: D3, A3, D4, F4, E4, C4, A3, G3
	var notes := [146.83, 220.0, 293.66, 349.23, 329.63, 261.63, 220.0, 196.0]
	var step_len := dur / float(notes.size())
	for i in range(n):
		var t := float(i) / float(sr)
		var v := 0.0
		# Soft drone D2
		v += sin(TAU * 73.42 * t) * 0.09
		for ni in range(notes.size()):
			var nt := t - float(ni) * step_len
			if nt < 0.0:
				nt += dur
			if nt < 1.8:
				var env := exp(-nt * 2.8) * minf(1.0, nt * 45.0)
				var f: float = notes[ni]
				v += (sin(TAU * f * nt) + 0.35 * sin(TAU * f * 2.0 * nt)) * env * 0.16
		var s := int(clampf(v * 32767.0, -32767.0, 32767.0))
		data[i * 2] = s & 0xFF
		data[i * 2 + 1] = (s >> 8) & 0xFF
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = sr
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = n
	w.data = data
	return w

func _gen_tone(f0: float, f1: float, dur: float, amp: float) -> AudioStreamWAV:
	var sr := 22050
	var n := int(float(sr) * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / float(n)
		var freq := lerpf(f0, f1, t)
		phase += TAU * freq / float(sr)
		var env := (1.0 - t) * (1.0 - t)
		var s := int(clampf(sin(phase) * env * amp * 32767.0, -32767.0, 32767.0))
		data[i * 2] = s & 0xFF
		data[i * 2 + 1] = (s >> 8) & 0xFF
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = sr
	w.data = data
	return w

func _gen_chord(f1: float, f2: float, dur: float, amp: float) -> AudioStreamWAV:
	var sr := 22050
	var n := int(float(sr) * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in range(n):
		var t := float(i) / float(n)
		var env := sin(minf(1.0, t * 8.0) * PI * 0.5) * (1.0 - t)
		var v := (sin(TAU * f1 * t * dur) + 0.7 * sin(TAU * f2 * t * dur)) * 0.5
		var s := int(clampf(v * env * amp * 32767.0, -32767.0, 32767.0))
		data[i * 2] = s & 0xFF
		data[i * 2 + 1] = (s >> 8) & 0xFF
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = sr
	w.data = data
	return w

func _play(stream: AudioStreamWAV) -> void:
	if muted or not _player or not stream:
		return
	_player.stream = stream
	_player.play()

func play_click() -> void: _play(_sfx_click)
func play_build() -> void: _play(_sfx_build)
func play_march() -> void: _play(_sfx_march)
func play_event() -> void: _play(_sfx_event)
