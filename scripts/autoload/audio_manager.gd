extends Node
## 程序化 16-bit PCM 音效合成器：无需外部音频素材即可驱动枪声、爆炸、引擎轰鸣、漂移胎噪、警笛与任务结算音

const MIX_RATE: int = 22050

var _sfx_bank: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _pool_idx: int = 0
var _engine_player: AudioStreamPlayer = null
var _heli_player: AudioStreamPlayer = null
var _police_heli_player: AudioStreamPlayer = null
var _siren_player: AudioStreamPlayer = null
var _rain_player: AudioStreamPlayer = null
var _radio_player: AudioStreamPlayer = null
var _thunder_player: AudioStreamPlayer = null
var _radio_streams: Dictionary = {}
var _active_radio_id: String = ""
var _radio_tune_duck: float = 0.0
var _screech_cooldown: float = 0.0
var _rim_grind_cooldown: float = 0.0
var _splash_cooldown: float = 0.0
var thunder_play_count: int = 0
var last_thunder_type: String = ""
var muted: bool = false


func _ready() -> void:
	# 无头验证或无声卡环境下安全运行
	if DisplayServer.get_name() == "headless":
		muted = true
	_build_sfx_bank()
	for i: int in range(12):
		var p := AudioStreamPlayer.new()
		p.volume_db = -6.0
		add_child(p)
		_pool.append(p)

	_engine_player = AudioStreamPlayer.new()
	_engine_player.stream = _generate_engine_loop()
	_engine_player.volume_db = -15.0
	add_child(_engine_player)

	_heli_player = AudioStreamPlayer.new()
	_heli_player.stream = _generate_heli_rotor_loop()
	_heli_player.volume_db = -14.0
	add_child(_heli_player)

	_police_heli_player = AudioStreamPlayer.new()
	_police_heli_player.stream = _generate_heli_rotor_loop()
	_police_heli_player.volume_db = -22.0
	_police_heli_player.pitch_scale = 0.92
	add_child(_police_heli_player)

	_siren_player = AudioStreamPlayer.new()
	_siren_player.stream = _generate_siren_loop()
	_siren_player.volume_db = -14.0
	add_child(_siren_player)

	_rain_player = AudioStreamPlayer.new()
	_rain_player.stream = _generate_rain_loop()
	_rain_player.volume_db = -28.0
	add_child(_rain_player)

	_build_radio_streams()
	_radio_player = AudioStreamPlayer.new()
	_radio_player.volume_db = -10.0
	add_child(_radio_player)

	_thunder_player = AudioStreamPlayer.new()
	_thunder_player.volume_db = -3.0
	add_child(_thunder_player)


func _process(delta: float) -> void:
	if _screech_cooldown > 0.0:
		_screech_cooldown -= delta
	if _rim_grind_cooldown > 0.0:
		_rim_grind_cooldown -= delta
	if _splash_cooldown > 0.0:
		_splash_cooldown -= delta
	if _radio_tune_duck > 0.0:
		_radio_tune_duck = maxf(0.0, _radio_tune_duck - delta * 5.2)


func play_sfx(key: String, volume_db: float = -6.0, pitch: float = 1.0) -> void:
	if muted or not _sfx_bank.has(key):
		return
	var p: AudioStreamPlayer = _pool[_pool_idx]
	_pool_idx = (_pool_idx + 1) % _pool.size()
	p.stream = _sfx_bank[key]
	p.volume_db = volume_db
	p.pitch_scale = maxf(0.25, pitch)
	p.play()


func play_tire_screech() -> void:
	if _screech_cooldown > 0.0:
		return
	_screech_cooldown = 0.24
	play_sfx("screech", -11.0, randf_range(0.92, 1.1))


func play_water_splash(vol_db: float = -10.5) -> void:
	if _splash_cooldown > 0.0:
		return
	_splash_cooldown = 0.22
	play_sfx("water_splash", vol_db, randf_range(0.88, 1.15))


func update_rain_ambience(intensity: float) -> void:
	if muted or _rain_player == null:
		return
	if intensity > 0.03:
		if not _rain_player.playing:
			_rain_player.play()
		_rain_player.volume_db = lerpf(-28.0, -13.5, clampf(intensity, 0.0, 1.0))
	elif _rain_player.playing:
		_rain_player.stop()


func trigger_radio_tune_sfx(turning_off: bool = false) -> void:
	_radio_tune_duck = 0.85
	play_sfx("radio_tune", -9.0, 0.82 if turning_off else randf_range(0.96, 1.08))


func update_radio_playback(in_vehicle: bool, station_id: String) -> void:
	if not in_vehicle or station_id == "" or station_id == "off" or not _radio_streams.has(station_id):
		_active_radio_id = ""
		if _radio_player != null and _radio_player.playing:
			_radio_player.stop()
		return

	if _active_radio_id != station_id:
		_active_radio_id = station_id
		if _radio_player != null:
			_radio_player.stream = _radio_streams[station_id]
			if not muted:
				_radio_player.play(fmod(float(Time.get_ticks_msec()) * 0.001, 3.8))
	elif _radio_player != null and not muted and not _radio_player.playing:
		_radio_player.play()

	if _radio_player != null and not muted:
		var duck_db: float = -12.0 * _radio_tune_duck
		_radio_player.volume_db = -9.5 + duck_db
		_radio_player.pitch_scale = lerpf(0.74, 1.0, clampf(Engine.time_scale, 0.25, 1.0))


func is_radio_playing() -> bool:
	return _active_radio_id != "" and _active_radio_id != "off"


func get_active_radio_id() -> String:
	return _active_radio_id


func play_thunder(close_strike: bool = true, pitch: float = 1.0) -> void:
	thunder_play_count += 1
	last_thunder_type = "thunder_crack" if close_strike else "thunder_roll"
	if muted or _thunder_player == null:
		return
	var key: String = last_thunder_type
	if not _sfx_bank.has(key):
		return
	_thunder_player.stream = _sfx_bank[key]
	_thunder_player.volume_db = -2.2 if close_strike else -5.8
	_thunder_player.pitch_scale = clampf(pitch, 0.78, 1.18)
	_thunder_player.play()


func update_vehicle_engine(active: bool, rpm_norm: float, throttle_load: float = 0.0, speed_ratio: float = 0.0, domain: String = "land") -> void:
	if muted or _engine_player == null or _heli_player == null:
		return
	if not active:
		if _engine_player.playing:
			_engine_player.stop()
		if _heli_player.playing:
			_heli_player.stop()
		return
	if domain == "air":
		if _engine_player.playing:
			_engine_player.stop()
		if not _heli_player.playing:
			_heli_player.play()
		var rotor_r: float = clampf(rpm_norm, 0.2, 1.1)
		_heli_player.pitch_scale = lerpf(_heli_player.pitch_scale, 0.72 + rotor_r * 0.42 + speed_ratio * 0.14, 0.20)
		_heli_player.volume_db = lerpf(_heli_player.volume_db, -14.0 + rotor_r * 4.2 + clampf(throttle_load, 0.0, 1.0) * 1.8, 0.18)
		return

	if _heli_player.playing:
		_heli_player.stop()
	if not _engine_player.playing:
		_engine_player.play()
	var clamped_rpm: float = clampf(rpm_norm, 0.18, 1.08)
	var load_boost: float = clampf(throttle_load, 0.0, 1.0) * 0.14
	var base_pitch: float = 0.48 if domain == "water" else 0.58
	var slowmo_mul: float = lerpf(0.68, 1.0, clampf(Engine.time_scale, 0.25, 1.0))
	var target_pitch: float = (base_pitch + clamped_rpm * (1.05 if domain == "water" else 1.42) + speed_ratio * 0.22 + load_boost) * slowmo_mul
	_engine_player.pitch_scale = lerpf(_engine_player.pitch_scale, target_pitch, 0.28)
	var target_vol: float = -14.5 + clamped_rpm * 4.5 + clampf(throttle_load, 0.0, 1.0) * 2.5
	_engine_player.volume_db = lerpf(_engine_player.volume_db, target_vol, 0.20)


func update_police_siren(active: bool) -> void:
	if muted or _siren_player == null:
		return
	if active and not _siren_player.playing:
		_siren_player.play()
	elif not active and _siren_player.playing:
		_siren_player.stop()


func update_police_chopper_overhead(active: bool, nearest_dist_m: float = 999.0) -> void:
	if muted or _police_heli_player == null:
		return
	if active and nearest_dist_m < 155.0:
		if not _police_heli_player.playing:
			_police_heli_player.play()
		var prox: float = 1.0 - clampf((nearest_dist_m - 20.0) / 130.0, 0.0, 1.0)
		_police_heli_player.volume_db = lerpf(-26.0, -9.5, prox)
		_police_heli_player.pitch_scale = lerpf(0.84, 1.04, prox)
	elif _police_heli_player.playing:
		_police_heli_player.stop()


func _build_sfx_bank() -> void:
	_sfx_bank["melee"] = _synth_burst(0.11, 150.0, 55.0, 0.55, 0.45)
	_sfx_bank["katana"] = _synth_burst(0.16, 1680.0, 420.0, 0.72, 0.52)
	_sfx_bank["pistol"] = _synth_burst(0.16, 420.0, 95.0, 0.78, 0.65)
	_sfx_bank["python"] = _synth_burst(0.24, 310.0, 62.0, 0.84, 0.88)
	_sfx_bank["smg"] = _synth_burst(0.10, 520.0, 140.0, 0.72, 0.58)
	_sfx_bank["minigun"] = _synth_burst(0.065, 360.0, 110.0, 0.82, 0.68)
	_sfx_bank["shotgun"] = _synth_burst(0.28, 240.0, 52.0, 0.92, 0.85)
	_sfx_bank["rocket"] = _synth_burst(0.36, 190.0, 75.0, 0.85, 0.60)
	_sfx_bank["tank_cannon"] = _synth_explosion(0.95)
	_sfx_bank["explosion"] = _synth_explosion(0.75)
	_sfx_bank["pickup"] = _synth_arpeggio([659.25, 880.0, 1318.5], 0.06, 0.36)
	_sfx_bank["car_door"] = _synth_burst(0.14, 210.0, 80.0, 0.35, 0.55)
	_sfx_bank["gear_shift"] = _synth_burst(0.075, 165.0, 68.0, 0.42, 0.38)
	_sfx_bank["horn"] = _synth_chord([392.0, 493.88], 0.34, 0.5)
	_sfx_bank["screech"] = _synth_screech(0.22)
	_sfx_bank["cash"] = _synth_arpeggio([880.0, 1174.66, 1567.98], 0.075, 0.42)
	_sfx_bank["phone"] = _synth_arpeggio([740.0, 987.77], 0.08, 0.35)
	_sfx_bank["crash"] = _synth_burst(0.24, 185.0, 46.0, 0.82, 0.76)
	_sfx_bank["shout"] = _synth_chord([245.0, 315.0], 0.18, 0.40)
	_sfx_bank["dial_911"] = _synth_arpeggio([697.0, 1209.0, 941.0], 0.07, 0.38)
	_sfx_bank["water_splash"] = _synth_burst(0.26, 520.0, 165.0, 0.94, 0.52)
	_sfx_bank["spray_paint"] = _synth_burst(0.85, 1450.0, 920.0, 0.96, 0.46)
	_sfx_bank["radio_tune"] = _synth_radio_tune(0.15)
	_sfx_bank["thunder_crack"] = _synth_thunder(1.85, true)
	_sfx_bank["thunder_roll"] = _synth_thunder(2.10, false)
	_sfx_bank["stunt_slowmo"] = _synth_burst(0.58, 148.0, 42.0, 0.36, 0.72)
	_sfx_bank["stunt_land"] = _synth_burst(0.32, 195.0, 48.0, 0.74, 0.86)
	_sfx_bank["tire_pop"] = _synth_tire_blowout(0.46)
	_sfx_bank["rim_grind"] = _synth_rim_grind(0.19)
	_sfx_bank["spike_deploy"] = _synth_arpeggio([920.0, 1340.0, 1680.0], 0.045, 0.42)
	_sfx_bank["mission_pass"] = _synth_arpeggio([523.25, 659.25, 783.99, 1046.5], 0.13, 0.52)
	_sfx_bank["reload"] = _synth_arpeggio([460.0, 740.0, 620.0], 0.042, 0.34)
	_sfx_bank["ui_click"] = _synth_arpeggio([820.0, 1180.0], 0.032, 0.28)
	_sfx_bank["impact_flesh"] = _synth_burst(0.10, 260.0, 90.0, 0.68, 0.52)
	_sfx_bank["elevator_ding"] = _synth_arpeggio([1046.5, 1318.5], 0.16, 0.40)
	_sfx_bank["buzzer_deny"] = _synth_arpeggio([196.0, 155.56], 0.11, 0.44)


func _synth_burst(duration: float, f_start: float, f_end: float, noise_mix: float, amp: float) -> AudioStreamWAV:
	var count: int = maxi(1, int(duration * float(MIX_RATE)))
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var phase: float = 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = int(f_start * 100.0 + duration * 1000.0)
	for i: int in range(count):
		var t: float = float(i) / float(count)
		var env: float = pow(1.0 - t, 2.2)
		var freq: float = lerpf(f_start, f_end, pow(t, 0.55))
		phase += TAU * freq / float(MIX_RATE)
		var tone: float = sin(phase)
		var n: float = rng.randf_range(-1.0, 1.0)
		var sample: float = (tone * (1.0 - noise_mix) + n * noise_mix) * env * amp
		_write_i16(bytes, i, sample)
	return _make_wav(bytes, false)


func _synth_explosion(duration: float) -> AudioStreamWAV:
	var count: int = maxi(1, int(duration * float(MIX_RATE)))
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9001
	var low_filter: float = 0.0
	var phase: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(count)
		var env: float = pow(1.0 - t, 1.65)
		var raw_noise: float = rng.randf_range(-1.0, 1.0)
		low_filter = lerpf(low_filter, raw_noise, 0.16)
		phase += TAU * lerpf(95.0, 28.0, t) / float(MIX_RATE)
		var sub: float = sin(phase) * 0.65
		var sample: float = clampf((low_filter * 1.35 + sub) * env * 0.92, -1.0, 1.0)
		_write_i16(bytes, i, sample)
	return _make_wav(bytes, false)


func _synth_screech(duration: float) -> AudioStreamWAV:
	var count: int = maxi(1, int(duration * float(MIX_RATE)))
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4040
	var phase: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(count)
		var env: float = sin(t * PI)
		var f: float = 1320.0 + sin(t * 42.0) * 140.0
		phase += TAU * f / float(MIX_RATE)
		var s: float = (sin(phase) * 0.68 + rng.randf_range(-0.32, 0.32)) * env * 0.36
		_write_i16(bytes, i, s)
	return _make_wav(bytes, false)


func _synth_tire_blowout(duration: float) -> AudioStreamWAV:
	var count: int = maxi(1, int(duration * float(MIX_RATE)))
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7171
	var phase: float = 0.0
	var hiss_state: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(count)
		# 前 22% 橡胶爆裂低频重击 "BANG-POP!" + 后段高压气体急促喷射嘶鸣 "KSHHHHH!"
		var pop_env: float = pow(maxf(0.0, 1.0 - t * 4.4), 1.6)
		var hiss_env: float = pow(1.0 - t, 1.45) * clampf(t * 14.0, 0.0, 1.0)
		phase += TAU * lerpf(235.0, 58.0, clampf(t * 3.5, 0.0, 1.0)) / float(MIX_RATE)
		var raw_n: float = rng.randf_range(-1.0, 1.0)
		hiss_state = lerpf(hiss_state, raw_n, 0.72)
		var high_hiss: float = raw_n - hiss_state * 0.45
		var s: float = sin(phase) * pop_env * 0.88 + raw_n * pop_env * 0.55 + high_hiss * hiss_env * 0.58
		_write_i16(bytes, i, clampf(s, -1.0, 1.0))
	return _make_wav(bytes, false)


func _synth_rim_grind(duration: float) -> AudioStreamWAV:
	var count: int = maxi(1, int(duration * float(MIX_RATE)))
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 8282
	var p1: float = 0.0
	var p2: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(count)
		var env: float = sin(t * PI)
		p1 += TAU * (890.0 + sin(t * 95.0) * 180.0) / float(MIX_RATE)
		p2 += TAU * (2180.0 + cos(t * 130.0) * 260.0) / float(MIX_RATE)
		var grit: float = rng.randf_range(-1.0, 1.0)
		var s: float = (sin(p1) * 0.36 + sin(p2) * 0.28 + grit * 0.48) * env * 0.42
		_write_i16(bytes, i, clampf(s, -1.0, 1.0))
	return _make_wav(bytes, false)


func play_rim_grind(pitch_mod: float = 1.0) -> void:
	if _rim_grind_cooldown > 0.0:
		return
	_rim_grind_cooldown = 0.13
	play_sfx("rim_grind", -11.5, clampf(pitch_mod * randf_range(0.92, 1.12), 0.7, 1.45))


func _synth_chord(freqs: Array[float], duration: float, amp: float) -> AudioStreamWAV:
	var count: int = maxi(1, int(duration * float(MIX_RATE)))
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i: int in range(count):
		var t: float = float(i) / float(count)
		var time_sec: float = float(i) / float(MIX_RATE)
		var env: float = minf(1.0, t * 14.0) * minf(1.0, (1.0 - t) * 8.0)
		var acc: float = 0.0
		for f: float in freqs:
			acc += sin(TAU * f * time_sec) + 0.3 * sin(TAU * f * 2.0 * time_sec)
		acc = (acc / float(freqs.size())) * env * amp
		_write_i16(bytes, i, acc)
	return _make_wav(bytes, false)


func _synth_arpeggio(notes: Array[float], step_dur: float, amp: float) -> AudioStreamWAV:
	var step_samples: int = maxi(1, int(step_dur * float(MIX_RATE)))
	var total: int = step_samples * notes.size()
	var bytes := PackedByteArray()
	bytes.resize(total * 2)
	for n_idx: int in range(notes.size()):
		var freq: float = notes[n_idx]
		for j: int in range(step_samples):
			var lt: float = float(j) / float(step_samples)
			var time_sec: float = float(j) / float(MIX_RATE)
			var env: float = pow(1.0 - lt * 0.72, 1.5)
			var s: float = (sin(TAU * freq * time_sec) + 0.25 * sin(TAU * freq * 2.0 * time_sec)) * env * amp
			_write_i16(bytes, n_idx * step_samples + j, s)
	return _make_wav(bytes, false)


func _generate_engine_loop() -> AudioStreamWAV:
	# 精确整数周期循环，消除接缝爆音
	var base_freq: float = 55.0
	var count: int = int(float(MIX_RATE) / base_freq) * 8
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i: int in range(count):
		var p: float = TAU * base_freq * float(i) / float(MIX_RATE)
		var rumble: float = sin(p) * 0.55 + sin(p * 2.0) * 0.28 + sin(p * 3.0) * 0.14 + sin(p * 0.5) * 0.22
		_write_i16(bytes, i, rumble * 0.38)
	return _make_wav(bytes, true)


func _generate_heli_rotor_loop() -> AudioStreamWAV:
	# 14 Hz 四叶旋翼切风低频拍击音 + 涡轴高频哨音，严格整数采样循环
	var blade_freq: float = 14.0
	var count: int = int(float(MIX_RATE) / blade_freq) * 14
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7721
	var filt: float = 0.0
	for i: int in range(count):
		var t_sec: float = float(i) / float(MIX_RATE)
		var blade_env: float = pow(0.5 + 0.5 * sin(TAU * blade_freq * t_sec), 3.2)
		var thump: float = sin(TAU * 42.0 * t_sec) * blade_env * 0.72
		filt = lerpf(filt, rng.randf_range(-1.0, 1.0), 0.22)
		var swish: float = filt * (0.20 + blade_env * 0.55)
		var turbine: float = sin(TAU * 560.0 * t_sec) * 0.06
		_write_i16(bytes, i, clampf((thump + swish + turbine) * 0.52, -1.0, 1.0))
	return _make_wav(bytes, true)


func _generate_rain_loop() -> AudioStreamWAV:
	# 柔和热带暴雨白噪滤波声 + 细密雨点打在湿滑路面与车顶的沙沙质感
	var duration: float = 1.6
	var count: int = int(duration * float(MIX_RATE))
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 6208
	var lp: float = 0.0
	var hp_prev: float = 0.0
	for i: int in range(count):
		var white: float = rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, white, 0.28)
		var crisp: float = (white - hp_prev) * 0.18
		hp_prev = white
		var drop_pop: float = rng.randf_range(-0.35, 0.35) if rng.randf() < 0.015 else 0.0
		_write_i16(bytes, i, clampf((lp * 0.58 + crisp + drop_pop) * 0.42, -1.0, 1.0))
	return _make_wav(bytes, true)


func _generate_siren_loop() -> AudioStreamWAV:
	var duration: float = 1.2
	var count: int = int(duration * float(MIX_RATE))
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var phase: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(count)
		var freq: float = lerpf(640.0, 1180.0, 0.5 - 0.5 * cos(t * TAU))
		phase += TAU * freq / float(MIX_RATE)
		var s: float = (sin(phase) * 0.75 + sin(phase * 2.0) * 0.2) * 0.32
		_write_i16(bytes, i, s)
	return _make_wav(bytes, true)


func _synth_radio_tune(duration: float) -> AudioStreamWAV:
	# FM 调频旋钮沙沙静电扫频 + 电台锁定清脆滴声
	var count: int = maxi(1, int(duration * float(MIX_RATE)))
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1028
	var phase: float = 0.0
	var bp: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(count)
		var white: float = rng.randf_range(-1.0, 1.0)
		bp = lerpf(bp, white, 0.48)
		var static_his: float = (white - bp * 0.65) * (1.0 - t * 0.55) * 0.46
		var sweep_f: float = lerpf(1850.0, 680.0, t) if t < 0.68 else 1046.5
		phase += TAU * sweep_f / float(MIX_RATE)
		var chirp: float = sin(phase) * (0.18 if t < 0.68 else 0.34 * (1.0 - (t - 0.68) / 0.32))
		_write_i16(bytes, i, clampf(static_his + chirp, -1.0, 1.0))
	return _make_wav(bytes, false)


func _synth_thunder(duration: float, close_strike: bool) -> AudioStreamWAV:
	# 近处闪电霹雳炸雷（高压电弧撕裂声 + 胸腔共振轰天巨响 + 摩天楼三重回声滚雷）/ 远处云层滚雷
	var count: int = maxi(1, int(duration * float(MIX_RATE)))
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 8848 if close_strike else 5512
	var lp1: float = 0.0
	var lp2: float = 0.0
	var sub_phase: float = 0.0
	var snap_phase: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(count)
		var sec: float = float(i) / float(MIX_RATE)
		var raw: float = rng.randf_range(-1.0, 1.0)
		lp1 = lerpf(lp1, raw, 0.14 if close_strike else 0.08)
		lp2 = lerpf(lp2, lp1, 0.09 if close_strike else 0.055)

		var out: float = 0.0
		if close_strike:
			# 1) 0..0.11s 高压电弧噼啪撕裂瞬态
			if sec < 0.12:
				var crack_env: float = pow(1.0 - sec / 0.12, 1.45)
				snap_phase += TAU * lerpf(1520.0, 180.0, sec / 0.12) / float(MIX_RATE)
				var arc_tear: float = (raw * 0.78 + sin(snap_phase) * 0.55) * crack_env
				out += arc_tear * 0.92
			# 2) 0.03..0.60s 轰天主炸雷冲击波 (36Hz..88Hz 超低频轰鸣)
			var boom_env: float = smoothstep(0.01, 0.06, sec) * exp(-maxf(0.0, sec - 0.06) * 3.1)
			sub_phase += TAU * lerpf(86.0, 34.0, clampf(sec * 1.4, 0.0, 1.0)) / float(MIX_RATE)
			var sub_boom: float = (sin(sub_phase) * 0.72 + lp1 * 1.45) * boom_env
			# 3) 0.35..1.85s 城市楼宇间回荡的三波滚雷余音
			var echo_swell: float = (0.55 + 0.45 * sin(sec * 8.4) * cos(sec * 3.7)) * pow(maxf(0.0, 1.0 - t), 1.35)
			out += sub_boom * 0.95 + lp2 * echo_swell * 1.15
		else:
			var roll_swell: float = sin(minf(1.0, t * 4.2) * PI * 0.5) * pow(1.0 - t, 1.15)
			var wave_mod: float = 0.62 + 0.38 * sin(sec * 6.8) * sin(sec * 2.9 + 0.7)
			sub_phase += TAU * (44.0 + 14.0 * sin(sec * 2.2)) / float(MIX_RATE)
			out = (lp2 * 1.55 * wave_mod + sin(sub_phase) * 0.36) * roll_swell

		# 柔和软限幅饱满压缩，既有炸雷震撼感又绝不削波刺耳
		var sat: float = out / (1.0 + absf(out) * 0.42)
		_write_i16(bytes, i, clampf(sat * 0.96, -1.0, 1.0))
	return _make_wav(bytes, false)


func _load_optional_radio_file(station_id: String) -> AudioStream:
	for ext: String in [".ogg", ".mp3", ".wav"]:
		var p: String = "res://assets/audio/radio/%s%s" % [station_id, ext]
		if ResourceLoader.exists(p):
			var st: AudioStream = load(p) as AudioStream
			if st != null:
				return st
	return null


func _build_radio_streams() -> void:
	# 优先加载真实外部音轨（assets/audio/radio/<id>.ogg/.mp3/.wav），否则使用 1986 复古模拟多轨合成器
	var custom_flash: AudioStream = _load_optional_radio_file("flash_fm")
	_radio_streams["flash_fm"] = custom_flash if custom_flash != null else _synth_groove_station(
		120.0,
		[55.0, 43.65, 65.41, 49.0],
		[
			440.0, 523.25, 659.25, 783.99, 659.25, 523.25, 659.25, 880.0,
			349.23, 440.0, 523.25, 698.46, 659.25, 523.25, 440.0, 523.25,
			523.25, 659.25, 783.99, 1046.5, 783.99, 659.25, 587.33, 523.25,
			392.0, 493.88, 587.33, 783.99, 659.25, 587.33, 493.88, 392.0,
		],
		0
	)
	var custom_fever: AudioStream = _load_optional_radio_file("fever_105")
	_radio_streams["fever_105"] = custom_fever if custom_fever != null else _synth_groove_station(
		114.0,
		[73.42, 49.0, 65.41, 55.0],
		[
			587.33, 0.0, 698.46, 659.25, 587.33, 523.25, 0.0, 698.46,
			587.33, 659.25, 0.0, 783.99, 659.25, 587.33, 493.88, 0.0,
			523.25, 0.0, 659.25, 783.99, 0.0, 659.25, 587.33, 523.25,
			554.37, 659.25, 0.0, 739.99, 659.25, 554.37, 440.0, 0.0,
		],
		1
	)
	var custom_vrock: AudioStream = _load_optional_radio_file("v_rock")
	_radio_streams["v_rock"] = custom_vrock if custom_vrock != null else _synth_groove_station(
		136.0,
		[41.20, 36.71, 32.70, 30.87],
		[
			329.63, 329.63, 493.88, 440.0, 392.0, 329.63, 493.88, 587.33,
			293.66, 293.66, 440.0, 392.0, 369.99, 293.66, 440.0, 493.88,
			261.63, 261.63, 392.0, 329.63, 392.0, 440.0, 493.88, 392.0,
			246.94, 246.94, 369.99, 392.0, 493.88, 440.0, 369.99, 246.94,
		],
		3
	)
	var custom_wave: AudioStream = _load_optional_radio_file("wave_103")
	_radio_streams["wave_103"] = custom_wave if custom_wave != null else _synth_groove_station(
		126.0,
		[65.41, 51.91, 77.78, 58.27],
		[
			523.25, 622.25, 783.99, 622.25, 523.25, 783.99, 932.33, 783.99,
			415.30, 523.25, 622.25, 523.25, 415.30, 622.25, 783.99, 622.25,
			622.25, 783.99, 932.33, 783.99, 622.25, 523.25, 622.25, 783.99,
			466.16, 587.33, 698.46, 587.33, 466.16, 587.33, 622.25, 523.25,
		],
		4
	)
	var custom_emotion: AudioStream = _load_optional_radio_file("emotion_983")
	_radio_streams["emotion_983"] = custom_emotion if custom_emotion != null else _synth_groove_station(
		92.0,
		[43.65, 36.71, 58.27, 65.41],
		[
			349.23, 0.0, 440.0, 523.25, 0.0, 587.33, 523.25, 440.0,
			293.66, 0.0, 349.23, 440.0, 0.0, 523.25, 440.0, 349.23,
			466.16, 0.0, 587.33, 698.46, 0.0, 587.33, 523.25, 466.16,
			523.25, 0.0, 659.25, 783.99, 0.0, 659.25, 587.33, 523.25,
		],
		5
	)
	var custom_espantoso: AudioStream = _load_optional_radio_file("radio_espantoso")
	_radio_streams["radio_espantoso"] = custom_espantoso if custom_espantoso != null else _synth_groove_station(
		116.0,
		[82.41, 65.41, 49.0, 73.42],
		[
			659.25, 783.99, 0.0, 987.77, 783.99, 659.25, 783.99, 0.0,
			523.25, 659.25, 0.0, 783.99, 659.25, 523.25, 659.25, 0.0,
			587.33, 783.99, 0.0, 987.77, 880.0, 783.99, 587.33, 0.0,
			587.33, 739.99, 0.0, 880.0, 739.99, 659.25, 587.33, 0.0,
		],
		2
	)


func _synth_groove_station(bpm: float, bass_roots: Array[float], lead_notes: Array[float], style: int) -> AudioStreamWAV:
	# 64 步十六分音符 (4 小节 A/B 双段编曲) 1986 复古模拟合成器：Juno 失谐铺底 + 80s 门限混响军鼓 + 分体律动
	var step_dur: float = 60.0 / bpm / 4.0
	var step_samples: int = maxi(64, int(round(step_dur * float(MIX_RATE))))
	var total_samples: int = step_samples * 64
	var bytes := PackedByteArray()
	bytes.resize(total_samples * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3100 + style * 137

	var kick_phase: float = 0.0
	var bass_phase: float = 0.0
	var lead_phase: float = 0.0
	var pad_phase: float = 0.0
	var pad_phase_b: float = 0.0
	var lp_master: float = 0.0
	var snare_tail: float = 0.0

	for step: int in range(64):
		var section_b: bool = step >= 32
		var bar_chord: int = int(step / 8) % 4
		var root_f: float = bass_roots[bar_chord]
		var lead_f: float = lead_notes[step % lead_notes.size()]
		if section_b and lead_f > 10.0 and (step % 4 == 0 or step % 4 == 3):
			lead_f *= 1.5 if style == 0 or style == 4 else 1.0

		var has_kick: bool = (step % 4 == 0)
		if style == 3:
			has_kick = (step % 8 == 0 or step % 8 == 3 or step % 8 == 6)
		elif style == 5:
			has_kick = (step % 8 == 0 or step % 8 == 5)
		var has_snare: bool = (step % 8 == 4)
		if style == 2:
			has_snare = (step % 8 == 3 or step % 8 == 6)
		var has_hat: bool = (step % 2 == 1) if style != 3 else (step % 2 == 0 or step % 4 == 3)
		var has_brass_stab: bool = (style == 1 or style == 2) and (step % 16 == 0 or step % 16 == 6 or step % 16 == 10)

		var bass_f: float = root_f * (2.0 if ((style == 0 or style == 1 or style == 4) and step % 2 == 1) else 1.0)
		if has_kick:
			kick_phase = 0.0
		if has_snare:
			snare_tail = 1.0

		for j: int in range(step_samples):
			var idx: int = step * step_samples + j
			var st: float = float(j) / float(step_samples)
			var mix_val: float = 0.0

			# 1) 80s LinnDrum 鼓组：紧实底鼓 + 门限混响军鼓 + 踩镲 / 拉丁康加鼓
			if has_kick:
				var k_env: float = pow(1.0 - st, 2.3)
				var k_freq: float = lerpf(142.0, 42.0, pow(st, 0.32))
				kick_phase += TAU * k_freq / float(MIX_RATE)
				mix_val += sin(kick_phase) * k_env * 0.44
			if snare_tail > 0.01:
				# 80s Gated Reverb Snare
				var s_env: float = snare_tail * (0.85 if st < 0.55 else pow(1.0 - st, 2.2))
				var s_body: float = sin(float(j) * 0.052) * 0.36
				var s_noise: float = rng.randf_range(-1.0, 1.0) * 0.78
				mix_val += (s_noise + s_body) * s_env * (0.28 if style != 5 else 0.22)
				snare_tail = maxf(0.0, snare_tail - 3.6 / float(MIX_RATE))
			if has_hat:
				var h_env: float = pow(1.0 - st, 5.2 if (style != 1 or step % 4 != 2) else 2.1)
				mix_val += rng.randf_range(-1.0, 1.0) * h_env * 0.11

			# 2) 贝斯线（Analog Saw-Sub 融合 + 侧链呼吸）
			var sidechain: float = lerpf(0.38, 1.0, st) if has_kick else 1.0
			var b_env: float = pow(1.0 - st * 0.58, 1.15) * sidechain
			bass_phase += TAU * bass_f / float(MIX_RATE)
			var bass_wave: float = sin(bass_phase) * 0.62 + sin(bass_phase * 2.0) * 0.34 + sin(bass_phase * 3.0) * (0.22 if style == 3 else 0.12)
			if style == 3:
				bass_wave = tanh(bass_wave * 2.4) * 0.72
			mix_val += bass_wave * b_env * (0.34 if style == 3 else 0.27)

			# 3) Juno-106 失谐合唱温暖铺底和弦 (Root + Fifth + Major/Minor Third + Octave)
			pad_phase += TAU * (root_f * 4.0) / float(MIX_RATE)
			pad_phase_b += TAU * (root_f * 4.014) / float(MIX_RATE)
			var third_ratio: float = 1.2599 if (style == 5 or bar_chord == 2) else 1.1892
			var pad_wave: float = (sin(pad_phase) + sin(pad_phase_b)) * 0.42 + sin(pad_phase * third_ratio) * 0.45 + sin(pad_phase * 1.498) * 0.52
			var pad_amp: float = 0.085 if style == 5 else (0.068 if section_b else 0.052)
			mix_val += pad_wave * pad_amp * sidechain

			# 4) 迪斯科/拉丁铜管强音 (Fever 105 & Radio Espantoso)
			if has_brass_stab:
				var br_env: float = pow(1.0 - st, 1.7)
				var br_wave: float = sin(pad_phase * 2.0) * 0.5 + sin(pad_phase * 3.0) * 0.32 + sin(pad_phase * 4.0) * 0.18
				mix_val += br_wave * br_env * 0.16

			# 5) 主奏乐器（6 种差异化 1986 音色）
			if lead_f > 10.0:
				var l_env: float = pow(1.0 - st, 1.55 if (style == 0 or style == 5) else 2.4)
				var vib: float = 1.0 + sin(float(idx) * 0.0016) * (0.006 if style == 5 else 0.002)
				lead_phase += TAU * lead_f * vib / float(MIX_RATE)
				var l_wave: float = sin(lead_phase)
				if style == 0:
					# Flash FM: 80s DX7 合成铜管 + 亮琴键
					l_wave = sin(lead_phase) * 0.55 + sin(lead_phase * 2.005) * 0.32 + sin(lead_phase * 3.0) * 0.16 * (1.0 - st)
				elif style == 1:
					# Fever 105: 放克 Wah 吉他 + 电钢
					l_wave = sin(lead_phase) * 0.65 + sin(lead_phase * 3.0) * 0.28 * pow(1.0 - st, 1.6)
				elif style == 2:
					# Radio Espantoso: 拉丁爵士小号 + Montuno 钢琴
					l_wave = sin(lead_phase) * 0.62 + sin(lead_phase * 2.0) * 0.28 + sin(lead_phase * 4.0) * 0.18 * pow(1.0 - st, 2.5)
				elif style == 3:
					# V-Rock: 80s 过载失真强力和弦电吉他
					var raw_g: float = sin(lead_phase) + 0.72 * sin(lead_phase * 1.498) + 0.52 * sin(lead_phase * 2.008)
					l_wave = tanh(raw_g * 2.8) * 0.68
				elif style == 4:
					# Wave 103: 新浪潮合成琶音 + 合唱清音吉他
					l_wave = sin(lead_phase) * 0.58 + sin(lead_phase * 1.994) * 0.34 + sin(lead_phase * 0.5) * 0.16
				else:
					# Emotion 98.3: 80s 浪漫萨克斯 + 温暖电子琴
					l_wave = sin(lead_phase) * 0.68 + sin(lead_phase * 2.0) * 0.26 + sin(lead_phase * 3.0) * 0.14
				mix_val += l_wave * l_env * (0.21 if section_b else 0.17)

			# 温暖 1986 FM 收音机模拟磁带柔化滤波 + 软限幅
			lp_master = lerpf(lp_master, mix_val, 0.58)
			var warm: float = tanh(lp_master * 1.15) * 0.86
			_write_i16(bytes, idx, clampf(warm, -1.0, 1.0))
	return _make_wav(bytes, true)


func _write_i16(buf: PackedByteArray, sample_idx: int, val: float) -> void:
	var pcm: int = clampi(int(val * 32767.0), -32768, 32767)
	var u: int = pcm & 0xFFFF
	buf[sample_idx * 2] = u & 0xFF
	buf[sample_idx * 2 + 1] = (u >> 8) & 0xFF


func _make_wav(bytes: PackedByteArray, loop: bool) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = bytes
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(bytes.size() / 2)
	return wav
