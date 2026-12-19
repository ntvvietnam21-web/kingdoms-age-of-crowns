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
var _sfx_war_horn: AudioStreamWAV
var _sfx_siege_drum: AudioStreamWAV
var _sfx_coin: AudioStreamWAV
var _sfx_parchment: AudioStreamWAV
var _sfx_sword: AudioStreamWAV

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.volume_db = -8.0
	add_child(_player)
	_sfx_click = _gen_tone(520.0, 340.0, 0.055, 0.25)
	_sfx_build = _gen_chord(330.0, 495.0, 0.14, 0.30)
	_sfx_march = _gen_chord(220.0, 330.0, 0.22, 0.32)
	_sfx_event = _gen_tone(145.0, 82.0, 0.35, 0.40)
	_sfx_war_horn = _gen_war_horn()
	_sfx_siege_drum = _gen_siege_drum()
	_sfx_coin = _gen_coin_clink()
	_sfx_parchment = _gen_parchment()
	_sfx_sword = _gen_sword_clash()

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
func play_war_horn() -> void: _play(_sfx_war_horn)
func play_siege_drum() -> void: _play(_sfx_siege_drum)
func play_coin_clink() -> void: _play(_sfx_coin)
func play_parchment() -> void: _play(_sfx_parchment)
func play_sword_clash() -> void: _play(_sfx_sword)

func _gen_war_horn() -> AudioStreamWAV:
	var sr := 22050
	var dur := 0.72
	var n := int(float(sr) * dur)
	var data := PackedByteArray(); data.resize(n * 2)
	for i in range(n):
		var t := float(i) / float(sr)
		var nt := t / dur
		var env := minf(1.0, nt * 6.0) * pow(1.0 - nt, 1.3)
		var f := lerpf(110.0, 146.83, minf(1.0, nt * 2.5))
		var v := (sin(TAU * f * t) + 0.55 * sin(TAU * f * 2.0 * t) + 0.28 * sin(TAU * f * 3.0 * t)) * 0.22 * env
		var s := int(clampf(v * 32767.0, -32767.0, 32767.0))
		data[i * 2] = s & 0xFF; data[i * 2 + 1] = (s >> 8) & 0xFF
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = sr; w.data = data
	return w

func _gen_siege_drum() -> AudioStreamWAV:
	var sr := 22050
	var dur := 0.48
	var n := int(float(sr) * dur)
	var data := PackedByteArray(); data.resize(n * 2)
	for i in range(n):
		var t := float(i) / float(sr)
		var nt := t / dur
		var drum := sin(TAU * lerpf(120.0, 52.0, minf(1.0, nt * 3.0)) * t) * exp(-nt * 6.5) * 0.42
		var fanfare := (sin(TAU * 293.66 * t) + 0.65 * sin(TAU * 440.0 * t)) * minf(1.0, nt * 12.0) * (1.0 - nt) * 0.20
		var s := int(clampf((drum + fanfare) * 32767.0, -32767.0, 32767.0))
		data[i * 2] = s & 0xFF; data[i * 2 + 1] = (s >> 8) & 0xFF
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = sr; w.data = data
	return w

func _gen_coin_clink() -> AudioStreamWAV:
	var sr := 22050
	var dur := 0.22
	var n := int(float(sr) * dur)
	var data := PackedByteArray(); data.resize(n * 2)
	for i in range(n):
		var t := float(i) / float(sr)
		var c1 := sin(TAU * 2180.0 * t) * exp(-t * 28.0) * 0.25
		var t2 := maxf(0.0, t - 0.055)
		var c2 := (sin(TAU * 2640.0 * t2) * exp(-t2 * 24.0) * 0.24) if t >= 0.055 else 0.0
		var s := int(clampf((c1 + c2) * 32767.0, -32767.0, 32767.0))
		data[i * 2] = s & 0xFF; data[i * 2 + 1] = (s >> 8) & 0xFF
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = sr; w.data = data
	return w

func _gen_parchment() -> AudioStreamWAV:
	var sr := 22050
	var dur := 0.16
	var n := int(float(sr) * dur)
	var data := PackedByteArray(); data.resize(n * 2)
	var seed_v := 1337
	var prev := 0.0
	for i in range(n):
		var nt := float(i) / float(n)
		seed_v = int((seed_v * 1103515245 + 12345) & 0x7FFFFFFF)
		var rnd := (float(seed_v % 2000) / 1000.0) - 1.0
		prev = lerpf(prev, rnd, 0.25)
		var env := sin(nt * PI) * 0.22
		var s := int(clampf(prev * env * 32767.0, -32767.0, 32767.0))
		data[i * 2] = s & 0xFF; data[i * 2 + 1] = (s >> 8) & 0xFF
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = sr; w.data = data
	return w

func _gen_sword_clash() -> AudioStreamWAV:
	var sr := 22050
	var dur := 0.26
	var n := int(float(sr) * dur)
	var data := PackedByteArray(); data.resize(n * 2)
	var seed_v := 4242
	for i in range(n):
		var t := float(i) / float(sr)
		seed_v = int((seed_v * 1103515245 + 12345) & 0x7FFFFFFF)
		var rnd := ((float(seed_v % 2000) / 1000.0) - 1.0) * exp(-t * 36.0) * 0.22
		var ring := (sin(TAU * 1480.0 * t) + 0.6 * sin(TAU * 2310.0 * t)) * exp(-t * 16.0) * 0.20
		var s := int(clampf((rnd + ring) * 32767.0, -32767.0, 32767.0))
		data[i * 2] = s & 0xFF; data[i * 2 + 1] = (s >> 8) & 0xFF
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = sr; w.data = data
	return w
