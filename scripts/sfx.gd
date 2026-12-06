extends Node
## Процедурные звуки без внешних файлов.

var streams := {}
var players: Array = []
var next_player := 0
var rng := RandomNumberGenerator.new()
var music_player: AudioStreamPlayer
var street_player: AudioStreamPlayer


func _ready() -> void:
	rng.seed = 11
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	streams["click"] = _make(_tone([[880.0, 0.05]], 0.35))
	streams["pickup"] = _make(_tone([[520.0, 0.05], [760.0, 0.07]], 0.4))
	streams["cash"] = _make(_tone([[660.0, 0.08], [990.0, 0.16]], 0.4))
	streams["done"] = _make(_tone([[523.0, 0.1], [659.0, 0.1], [784.0, 0.1], [1046.0, 0.25]], 0.4))
	streams["error"] = _make(_tone([[180.0, 0.16]], 0.35))
	streams["hit"] = _make(_noise(0.16, 0.7, 6.0))
	streams["scrub"] = _make(_noise(0.09, 0.25, 3.0))
	streams["paint"] = _make(_noise(0.12, 0.18, 2.0))
	streams["place"] = _make(_tone([[240.0, 0.06], [180.0, 0.09]], 0.45))
	streams["step_wood"] = _make(_noise(0.09, 0.45, 5.0, 0.2))
	streams["step_tile"] = _make(_noise(0.07, 0.4, 7.0, 0.9))
	streams["step_stone"] = _make(_noise(0.08, 0.4, 6.0, 0.5))
	streams["step_grass"] = _make(_noise(0.12, 0.3, 3.0, 0.12))
	# готові звуки Kenney (CC0) замінюють синтезовані, якщо файли є
	_load("click", ["click_003.wav"], -6.0)
	_load("pickup", ["pluck_001.wav"], -5.0)
	_load("cash", ["confirmation_001.wav"], -5.0)
	_load("done", ["confirmation_004.wav"], -6.0)
	_load("error", ["error_004.wav"], -6.0)
	_load("place", ["drop_002.wav"], -4.0)
	_load("scrub", ["scratch_003.wav"], -10.0)
	_load("paint", ["impact_soft_medium_001.ogg"], -8.0)
	_load("hit", ["impact_punch_medium_002.ogg"], -4.0)
	_load("step_wood", ["footstep_wood_000.ogg", "footstep_wood_001.ogg", "footstep_wood_002.ogg"], -14.0)
	_load("step_tile", ["footstep_concrete_000.ogg", "footstep_concrete_001.ogg"], -14.0)
	_load("step_stone", ["footstep_concrete_000.ogg", "footstep_concrete_001.ogg"], -13.0)
	_load("step_grass", ["footstep_grass_000.ogg", "footstep_grass_001.ogg"], -13.0)


var variants := {}
var vols := {}


func _load(n: String, files: Array, db: float) -> void:
	var list: Array = []
	for f in files:
		var path := "res://assets/audio/%s" % str(f)
		if ResourceLoader.exists(path):
			var st: Variant = load(path)
			if st != null:
				list.append(st)
	if not list.is_empty():
		variants[n] = list
		vols[n] = db


func play(n: String, pitch := 1.0) -> void:
	var p: AudioStreamPlayer = players[next_player]
	if variants.has(n):
		var list: Array = variants[n]
		next_player = (next_player + 1) % players.size()
		p.stream = list[randi() % list.size()]
		p.volume_db = float(vols[n])
		p.pitch_scale = pitch * (randf_range(0.94, 1.06) if n.begins_with("step") else 1.0)
		p.play()
		return
	if not streams.has(n):
		return
	next_player = (next_player + 1) % players.size()
	p.stream = streams[n]
	p.volume_db = 0.0
	p.pitch_scale = pitch
	p.play()


func _tone(parts: Array, vol: float) -> PackedFloat32Array:
	var rate := 22050.0
	var out := PackedFloat32Array()
	for part in parts:
		var f: float = part[0]
		var dur: float = part[1]
		var n := int(dur * rate)
		for i in n:
			var t := float(i) / rate
			var env := 1.0 - float(i) / float(n)
			out.append(sin(TAU * f * t) * env * vol)
	return out


func _noise(dur: float, vol: float, decay: float, smooth := 0.5) -> PackedFloat32Array:
	var rate := 22050.0
	var out := PackedFloat32Array()
	var n := int(dur * rate)
	var prev := 0.0
	for i in n:
		var env := pow(1.0 - float(i) / float(n), decay * 0.5)
		prev = lerpf(prev, rng.randf_range(-1.0, 1.0), smooth)
		out.append(prev * env * vol)
	return out


func _make(samples: PackedFloat32Array) -> AudioStreamWAV:
	return _make_rate(samples, 22050, false)


func _make_rate(samples: PackedFloat32Array, rate: int, loop: bool) -> AudioStreamWAV:
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = rate
	if loop:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = samples.size()
	s.stereo = false
	var b := PackedByteArray()
	b.resize(samples.size() * 2)
	for i in samples.size():
		b.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	s.data = b
	return s



func start_music() -> void:
	if music_player != null:
		return
	music_player = AudioStreamPlayer.new()
	music_player.stream = _music_stream()
	music_player.volume_db = -15.0
	add_child(music_player)
	music_player.play()


func start_street() -> void:
	if street_player == null:
		street_player = AudioStreamPlayer.new()
		street_player.stream = _street_stream()
		street_player.volume_db = -30.0
		add_child(street_player)
	if not street_player.playing:
		street_player.play()


func stop_street() -> void:
	if street_player != null:
		street_player.stop()


func set_street(outdoor: float, dt: float) -> void:
	if street_player == null:
		return
	var target := lerpf(-30.0, -14.0, outdoor)
	street_player.volume_db = lerpf(street_player.volume_db, target, clampf(dt * 2.0, 0.0, 1.0))


func _music_stream() -> AudioStreamWAV:
	var rate := 8000
	var chords := [[220.0, 261.63, 329.63], [174.61, 220.0, 261.63], [261.63, 329.63, 392.0], [196.0, 246.94, 293.66]]
	var out := PackedFloat32Array()
	for ch in chords:
		var n := int(3.0 * float(rate))
		for i in n:
			var t := float(i) / float(rate)
			var env := minf(1.0, minf(t / 0.6, (3.0 - t) / 0.6))
			var v := 0.0
			for f in ch:
				var ff: float = f
				v += sin(TAU * ff * t) * 0.5
			var k := int(t / 0.5) % 3
			var fk: float = ch[k]
			v += sin(TAU * fk * 2.0 * t) * exp(-fmod(t, 0.5) * 6.0) * 0.5
			out.append(v * env * 0.12)
	return _make_rate(out, rate, true)


func _street_stream() -> AudioStreamWAV:
	var rate := 8000
	var n := 4 * rate
	var out := PackedFloat32Array()
	var prev := 0.0
	for i in n:
		prev = lerpf(prev, rng.randf_range(-1.0, 1.0), 0.05)
		var v := prev * 0.9
		var m := i % rate
		if m < 1200:
			var e := sin(PI * float(m) / 1200.0)
			v += sin(TAU * (2600.0 + 500.0 * sin(float(i) * 0.01)) * float(i) / float(rate)) * 0.05 * e
		out.append(v)
	return _make_rate(out, rate, true)
