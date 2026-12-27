extends Node
## 1986 罪恶都市音频总线：载具分车型双通道怠速/轰油门声浪、分枪械开火与上膛音、拳脚钝器利刃格斗音效、汤米与全城人物语音及 9 大车载电台

const MIX_RATE: int = 22050
const VC_AUDIO_DIR: String = "res://assets/vc/audio/"

var _sfx_bank: Dictionary = {}
var _sfx_variants: Dictionary = {} # key -> Array[AudioStream]
var _engine_banks: Dictionary = {} # archetype -> {"idle": AudioStream, "rev": AudioStream, "accel": AudioStream}
var _voice_banks: Dictionary = {} # group_key -> Array[AudioStream]
var _pool: Array[AudioStreamPlayer] = []
var _pool_base_db: Array[float] = []
var _pool_is_ui: Array[bool] = []
var _pool_idx: int = 0
var _voice_pool: Array[AudioStreamPlayer] = []
var _voice_pool_base_db: Array[float] = []
var _voice_pool_idx: int = 0
var _tommy_voice_player: AudioStreamPlayer = null
var _tommy_voice_cd: float = 0.0
var _ped_voice_cd: float = 0.0
var _engine_player: AudioStreamPlayer = null
var _engine_idle_player: AudioStreamPlayer = null
var _road_noise_player: AudioStreamPlayer = null
var _active_engine_arch: String = ""
var _heli_player: AudioStreamPlayer = null
var _heli_tail_player: AudioStreamPlayer = null
var _police_heli_player: AudioStreamPlayer = null
var _siren_player: AudioStreamPlayer = null
var _rain_player: AudioStreamPlayer = null
var _radio_player: AudioStreamPlayer = null
var _menu_radio_player: AudioStreamPlayer = null
var _thunder_player: AudioStreamPlayer = null
var _thunder_echo_player: AudioStreamPlayer = null
var _thunder_echo_timer: float = -1.0
var _thunder_echo_stream: AudioStream = null
var _thunder_echo_pitch: float = 0.65
var _thunder_echo_db: float = -8.5
var _car_rain_cd: float = 0.0
var _police_scanner_player: AudioStreamPlayer = null
var _police_scanner_clips: Dictionary = {}
var _police_scanner_queue: Array[String] = []
var _police_scanner_gap_cd: float = 0.0
var _police_scanner_cd: float = 5.5
var _last_scanner_wanted: int = 0
var police_dispatch_count: int = 0
var last_police_dispatch_tokens: Array[String] = []
var _story_player: AudioStreamPlayer = null
var _ambience_player: AudioStreamPlayer = null
var _cabin_dispatch_player: AudioStreamPlayer = null
var _icecream_jingle_player: AudioStreamPlayer = null
var _busted_bark_cursor: int = 0
var _vcbank_manifest: Dictionary = {}
var _vcbank_loaded: bool = false
var _vcbank_lru_keys: Array[String] = []
var _vcbank_lru_map: Dictionary = {}

const _SCM_03CF_ALIASES: Dictionary = {
	"airhrnl": "airhornl",
	"airhrnr": "airhornr",
	"bikerev": "bikerev",
	"bloroof": "blowroof",
	"bnk_39": "bnk4_39",
	"caml": "cameral",
	"camr": "camerar",
	"carrev": "carrev",
	"inlift": "inlift",
	"liftbel": "liftbel",
	"liftcl": "liftcl",
	"liftop": "liftop",
	"liftrun": "liftrun",
	"mobring": "mobr1",
	"sniper": "snipscrl",
	"snipsh": "snipshort",
}
var _icecream_jingle_stream: AudioStream = null
var _mission_voice_queue: Array[Dictionary] = []
var _mission_voice_gap_cd: float = 0.0
var _story_streams: Dictionary = {}
var _ambience_streams: Dictionary = {}
var _active_ambience_key: String = ""
var _ambience_fade_db: float = -36.0
var _active_story_key: String = ""
var _radio_streams: Dictionary = {}
var _radio_playlists: Dictionary = {} # station_id -> Array[Dictionary] {"stream": AudioStream, "file": String, "len": float}
var _radio_manifest_cache: Dictionary = {}
var _radio_lru_keys: Array[String] = []
var _radio_lru_map: Dictionary = {}
var _active_radio_seg_idx: int = -1
var _menu_radio_seg_idx: int = -1
var _bclosed_stream: AudioStream = null
var _bclosed_aired_in_car: bool = false
var _bclosed_active_on_radio: bool = false
var _bopen_stream: AudioStream = null
var _bopen_active_on_radio: bool = false
var _ui_sfx_variants: Dictionary = {}
var _default_loops: Dictionary = {}
var _banks_ready: bool = false
var _bank_task_id: int = -1
var _active_radio_id: String = ""
var _menu_radio_id: String = ""
var _dispatch_chatter_cd: float = 4.0
var _gameplay_audio_paused: bool = false
var _radio_tune_duck: float = 0.0
var _screech_cooldown: float = 0.0
var _rim_grind_cooldown: float = 0.0
var _splash_cooldown: float = 0.0
var _footstep_cooldown: float = 0.0
var thunder_play_count: int = 0
var last_thunder_type: String = ""
var muted: bool = false
var music_volume: float = 0.85
var sfx_volume: float = 0.90
var dialogue_volume: float = 0.95


static func _vol_offset_db(vol_linear: float) -> float:
	if vol_linear <= 0.005:
		return -80.0
	return clampf(linear_to_db(clampf(vol_linear, 0.005, 1.5)), -48.0, 4.0)


static func _load_vc_ogg(rel_path: String, loop: bool = false) -> AudioStream:
	var abs_p: String = ProjectSettings.globalize_path(VC_AUDIO_DIR + rel_path)
	if not FileAccess.file_exists(abs_p):
		return null
	var st: AudioStreamOggVorbis = AudioStreamOggVorbis.load_from_file(abs_p)
	if st != null:
		st.loop = loop
	return st


func _register_variants(key: String, rel_paths: Array, fallback_stream: AudioStream = null) -> void:
	var arr: Array[AudioStream] = []
	for rp_raw: Variant in rel_paths:
		var st: AudioStream = _load_vc_ogg(String(rp_raw), false)
		if st != null:
			arr.append(st)
	if not arr.is_empty():
		_sfx_variants[key] = arr
		_sfx_bank[key] = arr[0]
	elif fallback_stream != null:
		_sfx_bank[key] = fallback_stream


func _register_voice_group(group_key: String, rel_paths: Array) -> void:
	var arr: Array[AudioStream] = []
	for rp_raw: Variant in rel_paths:
		var st: AudioStream = _load_vc_ogg(String(rp_raw), false)
		if st != null:
			arr.append(st)
	if not arr.is_empty():
		_voice_banks[group_key] = arr


func _preload_ui_sfx() -> void:
	var ui_map: Dictionary = {
		"ui_click": ["sfx/ui_select.ogg", "sfx/ui_highlight.ogg"],
		"ui_highlight": ["sfx/ui_highlight.ogg"],
		"ui_select": ["sfx/ui_select.ogg"],
		"ui_back": ["sfx/ui_back.ogg"],
		"ui_error": ["sfx/ui_error.ogg"],
		"hud_help": ["sfx/info_pickup.ogg"]
	}
	for k: String in ui_map.keys():
		var arr: Array[AudioStream] = []
		for rp_raw: Variant in (ui_map[k] as Array):
			var st: AudioStream = _load_vc_ogg(String(rp_raw), false)
			if st != null:
				arr.append(st)
		if not arr.is_empty():
			_ui_sfx_variants[k] = arr


func _build_default_loops() -> void:
	var def_rev: AudioStream = _load_vc_ogg("vehicles/comet_rev.ogg", true)
	_default_loops["engine_rev"] = def_rev if def_rev != null else _generate_engine_loop()
	var def_idle: AudioStream = _load_vc_ogg("vehicles/comet_idle.ogg", true)
	_default_loops["engine_idle"] = def_idle if def_idle != null else _generate_engine_loop()
	_default_loops["road_noise"] = _load_vc_ogg("vehicles/road_noise.ogg", true)
	var h_main: AudioStream = _load_vc_ogg("vehicles/heli_main.ogg", true)
	_default_loops["heli_main"] = h_main if h_main != null else _generate_heli_rotor_loop()
	_default_loops["heli_tail"] = _load_vc_ogg("vehicles/heli_tail.ogg", true)
	var ph_rear: AudioStream = _load_vc_ogg("vehicles/heli_rear.ogg", true)
	_default_loops["police_heli"] = ph_rear if ph_rear != null else _generate_heli_rotor_loop()
	var sr_st: AudioStream = _load_vc_ogg("vehicles/siren_slow.ogg", true)
	_default_loops["siren"] = sr_st if sr_st != null else _generate_siren_loop()
	var rain_st: AudioStream = _load_vc_ogg("sfx/rain_loop.ogg", true)
	_default_loops["rain"] = rain_st if rain_st != null else _generate_rain_loop()


func _load_all_banks_worker() -> void:
	_build_sfx_bank()
	_build_engine_banks()
	_build_voice_banks()
	_build_default_loops()
	_build_ambience_streams()
	_build_radio_streams()


func _apply_default_loop_streams() -> void:
	if _engine_player != null and _engine_player.stream == null:
		_engine_player.stream = _default_loops.get("engine_rev") as AudioStream
	if _engine_idle_player != null and _engine_idle_player.stream == null:
		_engine_idle_player.stream = _default_loops.get("engine_idle") as AudioStream
	if _road_noise_player != null and _road_noise_player.stream == null:
		_road_noise_player.stream = _default_loops.get("road_noise") as AudioStream
	if _heli_player != null and _heli_player.stream == null:
		_heli_player.stream = _default_loops.get("heli_main") as AudioStream
	if _heli_tail_player != null and _heli_tail_player.stream == null:
		_heli_tail_player.stream = _default_loops.get("heli_tail") as AudioStream
	if _police_heli_player != null and _police_heli_player.stream == null:
		_police_heli_player.stream = _default_loops.get("police_heli") as AudioStream
	if _siren_player != null and _siren_player.stream == null:
		_siren_player.stream = _default_loops.get("siren") as AudioStream
	if _rain_player != null and _rain_player.stream == null:
		_rain_player.stream = _default_loops.get("rain") as AudioStream


func poll_banks_ready() -> bool:
	if _banks_ready:
		return true
	if _bank_task_id < 0:
		_bank_task_id = WorkerThreadPool.add_task(_load_all_banks_worker)
		return false
	if not WorkerThreadPool.is_task_completed(_bank_task_id):
		return false
	WorkerThreadPool.wait_for_task_completion(_bank_task_id)
	_bank_task_id = -1
	_apply_default_loop_streams()
	_banks_ready = true
	return true


func ensure_banks_ready() -> void:
	if _banks_ready:
		return
	if _bank_task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_bank_task_id)
		_bank_task_id = -1
	else:
		_load_all_banks_worker()
	_apply_default_loop_streams()
	_banks_ready = true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if DisplayServer.get_name() == "headless":
		muted = true
	for i: int in range(20):
		var p := AudioStreamPlayer.new()
		p.volume_db = -6.0
		add_child(p)
		_pool.append(p)
		_pool_base_db.append(-6.0)
		_pool_is_ui.append(false)
	for j: int in range(8):
		var vp := AudioStreamPlayer.new()
		vp.volume_db = -4.5
		add_child(vp)
		_voice_pool.append(vp)
		_voice_pool_base_db.append(-4.5)

	_tommy_voice_player = AudioStreamPlayer.new()
	_tommy_voice_player.volume_db = -2.5
	add_child(_tommy_voice_player)

	_engine_player = AudioStreamPlayer.new()
	_engine_player.volume_db = -14.0
	add_child(_engine_player)

	_engine_idle_player = AudioStreamPlayer.new()
	_engine_idle_player.volume_db = -15.0
	add_child(_engine_idle_player)

	_road_noise_player = AudioStreamPlayer.new()
	_road_noise_player.volume_db = -26.0
	add_child(_road_noise_player)

	_heli_player = AudioStreamPlayer.new()
	_heli_player.volume_db = -11.5
	add_child(_heli_player)

	_heli_tail_player = AudioStreamPlayer.new()
	_heli_tail_player.volume_db = -16.5
	add_child(_heli_tail_player)

	_police_heli_player = AudioStreamPlayer.new()
	_police_heli_player.volume_db = -22.0
	_police_heli_player.pitch_scale = 0.94
	add_child(_police_heli_player)

	_siren_player = AudioStreamPlayer.new()
	_siren_player.volume_db = -12.5
	add_child(_siren_player)

	_rain_player = AudioStreamPlayer.new()
	_rain_player.volume_db = -28.0
	add_child(_rain_player)

	_radio_player = AudioStreamPlayer.new()
	_radio_player.volume_db = -9.5
	add_child(_radio_player)

	_story_player = AudioStreamPlayer.new()
	_story_player.volume_db = -1.6
	add_child(_story_player)

	_menu_radio_player = AudioStreamPlayer.new()
	_menu_radio_player.volume_db = -11.5
	add_child(_menu_radio_player)

	_thunder_player = AudioStreamPlayer.new()
	_thunder_player.volume_db = -3.0
	add_child(_thunder_player)

	_thunder_echo_player = AudioStreamPlayer.new()
	_thunder_echo_player.volume_db = -8.5
	add_child(_thunder_echo_player)

	_police_scanner_player = AudioStreamPlayer.new()
	_police_scanner_player.volume_db = -6.5
	add_child(_police_scanner_player)

	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.volume_db = -36.0
	add_child(_ambience_player)

	_cabin_dispatch_player = AudioStreamPlayer.new()
	_cabin_dispatch_player.volume_db = -17.5
	add_child(_cabin_dispatch_player)

	_icecream_jingle_player = AudioStreamPlayer.new()
	_icecream_jingle_player.volume_db = -7.0
	add_child(_icecream_jingle_player)

	_preload_ui_sfx()
	if GameState.is_direct_gameplay_cli():
		ensure_banks_ready()
	else:
		_bank_task_id = WorkerThreadPool.add_task(_load_all_banks_worker, false, "VCAudioBanks")


func _exit_tree() -> void:
	if _bank_task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_bank_task_id)
		_bank_task_id = -1
	_ui_sfx_variants.clear()
	_default_loops.clear()
	_sfx_bank.clear()
	_sfx_variants.clear()
	_engine_banks.clear()
	_voice_banks.clear()
	_radio_streams.clear()
	_radio_playlists.clear()
	_radio_manifest_cache.clear()
	_radio_lru_keys.clear()
	_radio_lru_map.clear()
	_police_scanner_clips.clear()
	_police_scanner_queue.clear()
	_ambience_streams.clear()
	_bclosed_stream = null
	_bopen_stream = null
	_icecream_jingle_stream = null
	_mission_voice_queue.clear()
	_story_streams.clear()
	_vcbank_lru_keys.clear()
	_vcbank_lru_map.clear()


func _process(delta: float) -> void:
	if not _banks_ready and _bank_task_id >= 0 and WorkerThreadPool.is_task_completed(_bank_task_id):
		ensure_banks_ready()
	if _screech_cooldown > 0.0:
		_screech_cooldown -= delta
	if _rim_grind_cooldown > 0.0:
		_rim_grind_cooldown -= delta
	if _splash_cooldown > 0.0:
		_splash_cooldown -= delta
	if _footstep_cooldown > 0.0:
		_footstep_cooldown -= delta
	if _tommy_voice_cd > 0.0:
		_tommy_voice_cd -= delta
	if _ped_voice_cd > 0.0:
		_ped_voice_cd -= delta
	if _radio_tune_duck > 0.0:
		_radio_tune_duck = maxf(0.0, _radio_tune_duck - delta * 5.2)
	if _car_rain_cd > 0.0:
		_car_rain_cd = maxf(0.0, _car_rain_cd - delta)
	if _thunder_echo_timer > 0.0:
		_thunder_echo_timer -= delta
		if _thunder_echo_timer <= 0.0 and _thunder_echo_player != null and _thunder_echo_stream != null and not muted and sfx_volume > 0.005:
			_thunder_echo_player.stream = _thunder_echo_stream
			_thunder_echo_player.volume_db = _thunder_echo_db + _vol_offset_db(sfx_volume)
			_thunder_echo_player.pitch_scale = _thunder_echo_pitch
			_thunder_echo_player.play()
	_update_police_scanner(delta)
	_update_spatial_ambience(delta)
	_update_mission_voice_queue(delta)
	var fade_a: float = _get_gameplay_blackout_alpha()
	var fade_db: float = -34.0 * fade_a
	var player_wasted: bool = (GameState.player != null and is_instance_valid(GameState.player) and bool(GameState.player.get("is_wasted")))
	for idx_p: int in range(_pool.size()):
		var sp: AudioStreamPlayer = _pool[idx_p]
		if sp != null and sp.playing and not _pool_is_ui[idx_p]:
			if player_wasted and fade_a >= 0.97:
				sp.stop()
			else:
				sp.volume_db = _pool_base_db[idx_p] + fade_db
	for idx_v: int in range(_voice_pool.size()):
		var vp_a: AudioStreamPlayer = _voice_pool[idx_v]
		if vp_a != null and vp_a.playing:
			if player_wasted and fade_a >= 0.97:
				vp_a.stop()
			else:
				vp_a.volume_db = _voice_pool_base_db[idx_v] + fade_db


func _is_ui_sfx_key(key: String) -> bool:
	return _ui_sfx_variants.has(key) or key in [
		"ui_click", "ui_highlight", "ui_select", "ui_back", "ui_error",
		"hud_help", "radio_tune", "mission_start", "mission_pass"
	]


func _get_gameplay_blackout_alpha() -> float:
	if GameState.player != null and is_instance_valid(GameState.player) and GameState.player.has_method("get_screen_blackout_alpha"):
		return clampf(float(GameState.player.call("get_screen_blackout_alpha")), 0.0, 1.0)
	return 0.0


func _get_listener_pos(fallback: Vector3) -> Vector3:
	if GameState.player != null and is_instance_valid(GameState.player):
		var cam: Camera3D = GameState.player.get("camera") as Camera3D
		if cam != null and is_instance_valid(cam):
			return cam.global_position
		return GameState.player.global_position
	return fallback


func play_sfx(key: String, volume_db: float = -6.0, pitch: float = 1.0) -> void:
	if muted or sfx_volume <= 0.005:
		return
	var is_ui: bool = _is_ui_sfx_key(key)
	var fade_a: float = 0.0 if is_ui else _get_gameplay_blackout_alpha()
	if not is_ui and fade_a >= 0.94:
		return
	var stream_to_play: AudioStream = null
	if not _banks_ready:
		if _ui_sfx_variants.has(key):
			var ui_arr: Array = _ui_sfx_variants[key] as Array
			if not ui_arr.is_empty():
				stream_to_play = ui_arr[randi() % ui_arr.size()] as AudioStream
		if stream_to_play == null:
			return
	elif _sfx_variants.has(key):
		var vars_arr: Array = _sfx_variants[key] as Array
		if not vars_arr.is_empty():
			stream_to_play = vars_arr[randi() % vars_arr.size()] as AudioStream
	elif _sfx_bank.has(key):
		stream_to_play = _sfx_bank[key] as AudioStream
	if stream_to_play == null:
		return
	var slot_i: int = _pool_idx
	var p: AudioStreamPlayer = _pool[slot_i]
	_pool_idx = (_pool_idx + 1) % _pool.size()
	var base_db: float = volume_db + _vol_offset_db(sfx_volume)
	_pool_base_db[slot_i] = base_db
	_pool_is_ui[slot_i] = is_ui
	p.stream = stream_to_play
	p.volume_db = base_db - 34.0 * fade_a
	p.pitch_scale = maxf(0.25, pitch)
	p.play()


func play_sfx_3d(key: String, source_pos: Vector3, base_vol_db: float = -4.5, pitch: float = 1.0, max_dist: float = 68.0, full_dist: float = 8.0) -> void:
	if muted or sfx_volume <= 0.005:
		return
	if _get_gameplay_blackout_alpha() >= 0.94:
		return
	var listener_pos: Vector3 = _get_listener_pos(source_pos)
	var d: float = listener_pos.distance_to(source_pos)
	if d > max_dist:
		return
	var inner_d: float = clampf(full_dist, 0.0, maxf(0.5, max_dist - 0.5))
	var atten_db: float = 0.0
	if d > inner_d:
		var t: float = clampf((d - inner_d) / maxf(1.0, max_dist - inner_d), 0.0, 1.0)
		atten_db = -28.0 * t
	play_sfx(key, base_vol_db + atten_db, pitch)


func has_sfx(key: String) -> bool:
	return _sfx_variants.has(key) or _sfx_bank.has(key) or _ui_sfx_variants.has(key)


func _ensure_vcbank_manifest() -> void:
	if _vcbank_loaded:
		return
	_vcbank_loaded = true
	var raw_vb: String = FileAccess.get_file_as_string("res://scripts/data/vc_voice_banks.json")
	if raw_vb != "":
		var parsed_vb: Variant = JSON.parse_string(raw_vb)
		if parsed_vb is Dictionary:
			_vcbank_manifest = parsed_vb as Dictionary


func _sample_vcbank_clip(bank_id: String, event_cats: Array[String]) -> AudioStream:
	_ensure_vcbank_manifest()
	var banks_d: Dictionary = _vcbank_manifest.get("banks", {}) as Dictionary
	if not banks_d.has(bank_id):
		return null
	var binfo: Dictionary = banks_d[bank_id] as Dictionary
	var ev_d: Dictionary = binfo.get("events", {}) as Dictionary
	var chosen_list: Array = []
	for cat_k: String in event_cats:
		if ev_d.has(cat_k):
			var cand_a: Array = ev_d[cat_k] as Array
			if not cand_a.is_empty():
				chosen_list = cand_a
				break
	if chosen_list.is_empty():
		for any_v: Variant in ev_d.values():
			var any_a: Array = any_v as Array
			if not any_a.is_empty():
				chosen_list = any_a
				break
	if chosen_list.is_empty():
		return null
	var pick_idx: int = randi() % chosen_list.size()
	var slice_pair: Array = chosen_list[pick_idx] as Array
	if slice_pair.size() < 2:
		return null
	var off: int = int(slice_pair[0])
	var slen: int = int(slice_pair[1])
	var cache_k: String = "%s:%d" % [bank_id, off]
	if _vcbank_lru_map.has(cache_k):
		return _vcbank_lru_map[cache_k] as AudioStream
	var rel_f: String = String(binfo.get("file", ""))
	var res_p: String = VC_AUDIO_DIR + rel_f
	var abs_p: String = ProjectSettings.globalize_path(res_p)
	var fa: FileAccess = FileAccess.open(abs_p if FileAccess.file_exists(abs_p) else res_p, FileAccess.READ)
	if fa == null:
		return null
	fa.seek(off)
	var buf: PackedByteArray = fa.get_buffer(slen)
	fa.close()
	if buf.size() < 64:
		return null
	var st: AudioStreamOggVorbis = AudioStreamOggVorbis.load_from_buffer(buf)
	if st == null:
		return null
	st.loop = false
	_vcbank_lru_map[cache_k] = st
	_vcbank_lru_keys.append(cache_k)
	if _vcbank_lru_keys.size() > 384:
		var old_k: String = _vcbank_lru_keys.pop_front()
		_vcbank_lru_map.erase(old_k)
	return st


func play_busted_release_bark() -> float:
	if muted or dialogue_volume <= 0.005:
		return 0.0
	_busted_bark_cursor = (_busted_bark_cursor % 28) + 1
	return play_mission_voice("bust_%02d" % _busted_bark_cursor)


func play_tommy_voice(event_key: String, force: bool = false, chance: float = 1.0) -> void:
	if muted or not _banks_ready or dialogue_volume <= 0.005 or _tommy_voice_player == null:
		return
	if not force and (_tommy_voice_cd > 0.0 or _tommy_voice_player.playing or randf() > chance):
		return
	var ev_cats: Array[String] = []
	match event_key:
		"pain", "pain_low", "cough", "drown":
			ev_cats = ["pain_low", "pain_high"]
		"pain_high":
			ev_cats = ["pain_high", "pain_low"]
		"burn":
			ev_cats = ["burn", "pain_high"]
		"death":
			ev_cats = ["death"]
		"hit_ground":
			ev_cats = ["hit_ground", "pain_low"]
		"jacking", "carjack":
			ev_cats = ["carjack", "fight"]
		"jacked":
			ev_cats = ["jacked", "crash"]
		"busted", "arrest":
			ev_cats = ["busted", "chased"]
		"chased":
			ev_cats = ["chased", "fight"]
		"crash":
			ev_cats = ["crash", "pain_low"]
		"shoot":
			ev_cats = ["shoot", "pull_gun"]
		"pull_gun", "pickup":
			ev_cats = ["pull_gun", "shoot"]
		"hooker":
			ev_cats = ["hooker", "chat"]
		"mugging", "spend":
			ev_cats = ["mugging", "fight"]
		_:
			ev_cats = [event_key, "fight", "chat"]
	var st_pick: AudioStream = _sample_vcbank_clip("player", ev_cats)
	if st_pick == null:
		var bank_key: String = "tommy_" + ("pain_low" if event_key == "pain" else event_key)
		if not _voice_banks.has(bank_key):
			return
		var clips: Array = _voice_banks[bank_key] as Array
		if clips.is_empty():
			return
		st_pick = clips[randi() % clips.size()] as AudioStream
	_tommy_voice_player.stream = st_pick
	_tommy_voice_player.pitch_scale = randf_range(0.98, 1.02)
	_tommy_voice_player.volume_db = (-1.8 if event_key in ["death", "pain_high", "pain"] else -2.8) + _vol_offset_db(dialogue_volume)
	_tommy_voice_player.play()
	_tommy_voice_cd = 0.55 if force else 2.6


func play_npc_voice(role: String, faction: String, is_female: bool, event_key: String, pos: Vector3, force: bool = false, ped_code: String = "") -> void:
	if muted or not _banks_ready:
		return
	var fade_a: float = _get_gameplay_blackout_alpha()
	if fade_a >= 0.94:
		return
	if not force and _ped_voice_cd > 0.0:
		return
	var listener_pos: Vector3 = _get_listener_pos(pos)
	var dist: float = listener_pos.distance_to(pos)
	if dist > 48.0:
		return
	_ensure_vcbank_manifest()
	var model_map: Dictionary = _vcbank_manifest.get("model_to_bank", {}) as Dictionary
	var target_bank: String = ""
	if ped_code != "":
		var p_up: String = ped_code.to_upper()
		var p_low: String = ped_code.to_lower()
		if model_map.has(p_up):
			target_bank = String(model_map[p_up])
		elif model_map.has(p_low):
			target_bank = String(model_map[p_low])
		elif (_vcbank_manifest.get("banks", {}) as Dictionary).has(p_low):
			target_bank = p_low
	if target_bank == "":
		if role == "swat":
			target_bank = "swat"
		elif role in ["fbi", "army"]:
			target_bank = "fbi"
		elif role == "vice":
			target_bank = "vice"
		elif role == "police":
			target_bank = "police" if event_key in ["boat", "heli"] else "cop"
		elif role == "medic" or faction == "medic":
			target_bank = "medic"
		elif role == "security" or faction == "security":
			target_bank = "security_gang"
		elif role == "gang" or faction in ["cubans", "haitians", "street_wannabes", "sharks", "diaz_cartel", "bikers", "vercetti_gang", "forelli"]:
			match faction:
				"cubans":
					target_bank = "cuban_gang"
				"haitians":
					target_bank = "haitian_gang"
				"diaz_cartel":
					target_bank = "diaz_gang"
				"vercetti_gang":
					target_bank = "player_gang"
				"bikers", "forelli":
					target_bank = "biker_gang"
				"security":
					target_bank = "security_gang"
				_:
					target_bank = "street_gang"
		else:
			target_bank = "generic_female" if is_female else "generic_male"
	var ev_cats: Array[String] = []
	match event_key:
		"pain", "hit", "grunt":
			ev_cats = ["pain", "burn", "bump"]
		"burn":
			ev_cats = ["burn", "pain", "death"]
		"death":
			ev_cats = ["death", "pain"]
		"arrest":
			ev_cats = ["arrest", "chase"]
		"chase":
			ev_cats = ["chase", "fight"]
		"heli":
			ev_cats = ["heli", "chase"]
		"boat":
			ev_cats = ["boat", "chase"]
		"rope":
			ev_cats = ["rope", "chase"]
		"medic":
			ev_cats = ["medic", "chat"]
		"fight", "taunt", "argue", "brawl":
			ev_cats = ["fight", "chase", "bump"]
		"jacked":
			ev_cats = ["jacked", "crash", "panic"]
		"crash":
			ev_cats = ["crash", "bump", "panic"]
		"dodge":
			ev_cats = ["dodge", "panic", "bump"]
		"bump", "horn_react":
			ev_cats = ["bump", "dodge", "chat"]
		"panic", "flee", "gun":
			ev_cats = ["panic", "dodge", "pain"]
		_:
			ev_cats = [event_key, "chat", "generic", "bump"]
	var st_npc: AudioStream = _sample_vcbank_clip(target_bank, ev_cats)
	if st_npc == null and target_bank != ("generic_female" if is_female else "generic_male"):
		st_npc = _sample_vcbank_clip("generic_female" if is_female else "generic_male", ev_cats)
	if st_npc != null:
		if dialogue_volume <= 0.005:
			return
		var v_slot_b: int = _voice_pool_idx
		var vp_b: AudioStreamPlayer = _voice_pool[v_slot_b]
		_voice_pool_idx = (_voice_pool_idx + 1) % _voice_pool.size()
		vp_b.stream = st_npc
		vp_b.pitch_scale = randf_range(0.96, 1.04)
		var v_base_db_b: float = -3.0 - 19.0 * clampf(dist / 48.0, 0.0, 1.0) + _vol_offset_db(dialogue_volume)
		_voice_pool_base_db[v_slot_b] = v_base_db_b
		vp_b.volume_db = v_base_db_b - 34.0 * fade_a
		vp_b.play()
		if not force:
			_ped_voice_cd = 0.12
		return
	var group_key: String = ""
	var ped_prefix: String = "ped_f_" if is_female else "ped_m_"
	if role in ["police", "swat"]:
		if event_key in ["chase", "arrest", "fight", "heli"]:
			group_key = "cop_" + event_key
		elif event_key in ["taunt", "argue"]:
			group_key = "cop_fight"
		else:
			group_key = "ped_m_" + event_key
	elif role == "gang" and event_key in ["fight", "chase", "taunt", "argue"]:
		if faction in ["cubans", "diaz_cartel"]:
			group_key = "gang_cuban"
		elif faction == "haitians":
			group_key = "gang_haitian"
		elif faction in ["bikers", "forelli"]:
			group_key = "gang_biker"
		else:
			group_key = "gang_shark"
	else:
		group_key = ped_prefix + event_key
	if not _voice_banks.has(group_key):
		if event_key in ["pain", "hit"]:
			group_key = ped_prefix + "grunt"
		elif event_key == "fight" and not is_female:
			group_key = "ped_m_crash" if (randi() % 2 == 0 and _voice_banks.has("ped_m_crash")) else "ped_m_bump"
		elif event_key in ["fight", "taunt", "argue", "horn_react"]:
			group_key = ped_prefix + "bump"
		else:
			group_key = ped_prefix + "panic"
	if not _voice_banks.has(group_key):
		return
	var clips: Array = _voice_banks[group_key] as Array
	if clips.is_empty():
		return
	var v_slot: int = _voice_pool_idx
	var vp: AudioStreamPlayer = _voice_pool[v_slot]
	_voice_pool_idx = (_voice_pool_idx + 1) % _voice_pool.size()
	vp.stream = clips[randi() % clips.size()] as AudioStream
	vp.pitch_scale = randf_range(0.95, 1.06)
	if dialogue_volume <= 0.005:
		return
	var v_base_db: float = -3.2 - 19.0 * clampf(dist / 48.0, 0.0, 1.0) + _vol_offset_db(dialogue_volume)
	_voice_pool_base_db[v_slot] = v_base_db
	vp.volume_db = v_base_db - 34.0 * fade_a
	vp.play()
	if not force:
		_ped_voice_cd = 0.12


func play_footstep(surface: String = "concrete", is_sprinting: bool = false) -> void:
	if muted or not _banks_ready or _footstep_cooldown > 0.0:
		return
	_footstep_cooldown = 0.26 if is_sprinting else 0.38
	var key: String = "step_" + surface
	if not _sfx_variants.has(key):
		key = "step_concrete"
	play_sfx(key, -13.5 if is_sprinting else -16.5, randf_range(0.94, 1.08))


static func _resolve_horn_sfx_key(vehicle_type: String) -> String:
	var arch: String = _resolve_engine_archetype(vehicle_type, "land")
	if arch in ["comet", "spider", "cobra"]:
		return "horn_sport"
	if arch == "truck":
		return "horn_truck"
	if arch == "pathfinder":
		return "horn_pickup"
	if arch in ["cadillac", "hotrod"]:
		return "horn_classic"
	return "horn_sedan"


static func _resolve_door_sfx_key(vehicle_type: String, is_open: bool) -> String:
	var arch: String = _resolve_engine_archetype(vehicle_type, "land")
	if arch == "truck":
		return "car_door_truck_open" if is_open else "car_door_truck_close"
	if arch in ["cadillac", "hotrod", "pontiac"]:
		return "car_door_old_open" if is_open else "car_door_old_close"
	return "car_door_open" if is_open else "car_door_close"


func play_vehicle_horn(vehicle_type: String, vol_db: float = -5.0) -> void:
	play_sfx(_resolve_horn_sfx_key(vehicle_type), vol_db, randf_range(0.96, 1.05))


func play_vehicle_horn_3d(vehicle_type: String, source_pos: Vector3, vol_db: float = -5.0, max_dist: float = 50.0) -> void:
	play_sfx_3d(_resolve_horn_sfx_key(vehicle_type), source_pos, vol_db, randf_range(0.96, 1.05), max_dist, 12.5)


func play_vehicle_door(vehicle_type: String, is_open: bool = true) -> void:
	var arch: String = _resolve_engine_archetype(vehicle_type, "land")
	play_sfx(_resolve_door_sfx_key(vehicle_type, is_open), -4.0 if arch == "truck" else -4.2, randf_range(0.96, 1.04))


func play_vehicle_door_3d(vehicle_type: String, source_pos: Vector3, is_open: bool = true, max_dist: float = 28.0) -> void:
	var arch: String = _resolve_engine_archetype(vehicle_type, "land")
	play_sfx_3d(_resolve_door_sfx_key(vehicle_type, is_open), source_pos, -4.0 if arch == "truck" else -4.2, randf_range(0.96, 1.04), max_dist, 6.5)


func play_tire_screech() -> void:
	if _screech_cooldown > 0.0:
		return
	_screech_cooldown = 0.24
	play_sfx("screech", -11.0, randf_range(0.92, 1.1))


func play_tire_screech_3d(source_pos: Vector3, max_dist: float = 44.0) -> void:
	if _screech_cooldown > 0.0 or _get_listener_pos(source_pos).distance_to(source_pos) > max_dist:
		return
	_screech_cooldown = 0.24
	play_sfx_3d("screech", source_pos, -11.0, randf_range(0.92, 1.1), max_dist, 9.0)


func play_water_splash(vol_db: float = -10.5) -> void:
	if _splash_cooldown > 0.0:
		return
	_splash_cooldown = 0.22
	play_sfx("water_splash", vol_db, randf_range(0.88, 1.15))


func play_water_splash_3d(source_pos: Vector3, vol_db: float = -10.5, max_dist: float = 44.0) -> void:
	if _splash_cooldown > 0.0 or _get_listener_pos(source_pos).distance_to(source_pos) > max_dist:
		return
	_splash_cooldown = 0.22
	play_sfx_3d("water_splash", source_pos, vol_db, randf_range(0.88, 1.15), max_dist, 8.0)


func update_rain_ambience(intensity: float) -> void:
	if muted or not _banks_ready or _rain_player == null:
		return
	if intensity > 0.03:
		if not _rain_player.playing:
			_rain_player.play()
		_rain_player.volume_db = lerpf(-28.0, -13.5, clampf(intensity, 0.0, 1.0)) + _vol_offset_db(sfx_volume)
		if intensity > 0.14 and _car_rain_cd <= 0.0 and _sfx_variants.has("car_rain"):
			var pl_n: Node = GameState.player
			if pl_n != null and is_instance_valid(pl_n):
				var cv: Node = pl_n.get("current_vehicle") as Node
				if cv != null and is_instance_valid(cv):
					var dom: String = String(cv.get("domain"))
					var is_b: bool = bool(cv.call("is_motorcycle")) if cv.has_method("is_motorcycle") else false
					var vtype_cr: String = String(cv.get("vehicle_type"))
					var open_t: bool = VehicleCatalog.is_open_top(vtype_cr) or vtype_cr in ["rc_bandit", "rc_baron", "rc_raider", "rc_goblin"]
					if dom == "land" and not is_b and not open_t:
						_car_rain_cd = randf_range(0.38, 0.72)
						play_sfx("car_rain", lerpf(-22.5, -14.5, clampf(intensity, 0.0, 1.0)), randf_range(0.94, 1.06))
	elif _rain_player.playing:
		_rain_player.stop()


func trigger_radio_tune_sfx(turning_off: bool = false) -> void:
	_radio_tune_duck = 0.85
	play_sfx("radio_tune", -9.0, 0.82 if turning_off else randf_range(0.96, 1.08))


func _get_station_clock_offset(station_id: String, st: AudioStream) -> float:
	if st == null:
		return 0.0
	var dur: float = st.get_length()
	if dur <= 1.0:
		return 0.0
	var phase_seed: float = float(absi(station_id.hash()) % 997) * 1.37
	return fmod(float(Time.get_ticks_msec()) * 0.001 + phase_seed, dur)


func _resolve_station_clock_entry(station_id: String) -> Dictionary:
	if _radio_playlists.has(station_id):
		var raw_plist: Array = _radio_playlists[station_id] as Array
		var bridges_open: bool = GameState.are_bridges_open()
		var plist: Array = []
		for seg_v: Variant in raw_plist:
			var sd: Dictionary = seg_v as Dictionary
			var sf: String = String(sd.get("file", "")).to_lower()
			if (not bridges_open) and (sf.contains("_updated") or sf.contains("bopen")):
				continue
			plist.append(sd)
		if plist.is_empty():
			plist = raw_plist
		var total_dur: float = 0.0
		for seg_v: Variant in plist:
			total_dur += float((seg_v as Dictionary)["len"])
		if total_dur > 1.0 and not plist.is_empty():
			var phase_seed: float = float(absi(station_id.hash()) % 997) * 1.37
			var cur_t: float = fposmod(float(Time.get_ticks_msec()) * 0.001 + phase_seed, total_dur)
			var acc: float = 0.0
			for i: int in range(plist.size()):
				var d_seg: Dictionary = plist[i] as Dictionary
				var seg_len: float = float(d_seg["len"])
				if cur_t < acc + seg_len or i == plist.size() - 1:
					var st_seg: AudioStream = _get_or_load_radio_segment_stream(d_seg)
					if st_seg == null and _radio_streams.has(station_id):
						st_seg = _radio_streams[station_id] as AudioStream
					return {
						"stream": st_seg,
						"offset": clampf(cur_t - acc, 0.0, maxf(0.0, seg_len - 0.08)),
						"seg_idx": i,
					}
				acc += seg_len
	if _radio_streams.has(station_id):
		var st_fb: AudioStream = _radio_streams[station_id] as AudioStream
		return {"stream": st_fb, "offset": _get_station_clock_offset(station_id, st_fb), "seg_idx": 0}
	return {}


func has_user_mp3_tracks() -> bool:
	return _radio_playlists.has("mp3_player") and not (_radio_playlists["mp3_player"] as Array).is_empty()


func play_bridge_storm_warning() -> void:
	if not _banks_ready:
		ensure_banks_ready()
	if _bclosed_stream == null or muted or dialogue_volume <= 0.005:
		return
	if _radio_player != null and _active_radio_id != "" and _active_radio_id != "off":
		_bclosed_active_on_radio = true
		_bclosed_aired_in_car = true
		_radio_player.stream = _bclosed_stream
		_radio_player.volume_db = -6.5 + _vol_offset_db(maxf(music_volume, dialogue_volume))
		_radio_player.pitch_scale = 1.0
		_radio_player.play(0.0)
	elif _story_player != null and not _story_player.playing:
		_story_player.stream = _bclosed_stream
		_story_player.volume_db = -4.0 + _vol_offset_db(dialogue_volume)
		_story_player.pitch_scale = 1.0
		_story_player.play(0.0)


func _build_ambience_streams() -> void:
	_bclosed_stream = _load_vc_ogg("ambience/bclosed.ogg", false)
	_bopen_stream = _load_vc_ogg("ambience/bopen.ogg", false)
	for amb_k: String in ["malibu", "strip", "mallamb", "hotel", "beachamb", "water", "city", "dirtring", "hbeach", "hcity", "hwater", "taxi", "police"]:
		var st_a: AudioStream = _load_vc_ogg("ambience/" + amb_k + ".ogg", true)
		if st_a != null:
			_ambience_streams[amb_k] = st_a


func _update_spatial_ambience(delta: float) -> void:
	if _ambience_player == null or not _banks_ready:
		return
	if muted or _gameplay_audio_paused or GameState.frontend_active or GameState.pause_menu_open or GameState.cutscene_active or sfx_volume <= 0.005:
		if _ambience_player.playing:
			_ambience_player.stop()
		_active_ambience_key = ""
		return
	var desired_key: String = "city"
	var base_db: float = -21.5
	var int_id: String = GameState.active_interior_id
	var pl_p: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else Vector3.ZERO
	if int_id == "int_club":
		desired_key = "malibu"
		base_db = -10.5
	elif int_id == "int_stripclb":
		desired_key = "strip"
		base_db = -11.0
	elif int_id == "int_mall":
		desired_key = "mallamb"
		base_db = -14.0
	elif int_id == "int_hotel":
		desired_key = "hotel"
		base_db = -15.0
	elif int_id == "int_stadint":
		desired_key = "dirtring" if _ambience_streams.has("dirtring") else "city"
		base_db = -13.0
	elif int_id != "":
		desired_key = ""
	else:
		var is_hurr: bool = (GameState.weather_mode == "HURRICANE") or (GameState.new_weather_mode == "HURRICANE" and GameState.weather_interp >= 0.45)
		if pl_p.distance_squared_to(Vector3(96.5, 3.8, 1466.5)) < 196.0 and not is_hurr:
			desired_key = "strip"
			base_db = -13.0
		elif GameState.is_water_xz(pl_p.x, pl_p.z) or GameState.is_water_xz(pl_p.x + 18.0, pl_p.z) or GameState.is_water_xz(pl_p.x - 18.0, pl_p.z):
			desired_key = "hwater" if (is_hurr and _ambience_streams.has("hwater")) else "water"
			base_db = -13.5 if is_hurr else -17.5
		elif pl_p.x > 165.0 and pl_p.z > -1450.0 and pl_p.z < 1850.0:
			desired_key = "hbeach" if (is_hurr and _ambience_streams.has("hbeach")) else "beachamb"
			base_db = -13.0 if is_hurr else -16.5
		else:
			desired_key = "hcity" if (is_hurr and _ambience_streams.has("hcity")) else "city"
			base_db = -14.5 if is_hurr else -22.0
	if _radio_player != null and _radio_player.playing and int_id == "":
		base_db -= 7.5
	if _story_player != null and _story_player.playing:
		base_db -= 10.0
	if desired_key == "" or not _ambience_streams.has(desired_key):
		_ambience_fade_db = move_toward(_ambience_fade_db, -42.0, delta * 24.0)
		_ambience_player.volume_db = _ambience_fade_db
		if _ambience_fade_db <= -41.5 and _ambience_player.playing:
			_ambience_player.stop()
			_active_ambience_key = ""
		return
	var target_db: float = base_db + _vol_offset_db(music_volume if desired_key in ["malibu", "strip"] else sfx_volume)
	if _active_ambience_key != desired_key:
		_active_ambience_key = desired_key
		var st_amb: AudioStream = _ambience_streams[desired_key] as AudioStream
		_ambience_player.stream = st_amb
		_ambience_fade_db = target_db - 9.0
		_ambience_player.volume_db = _ambience_fade_db
		_ambience_player.play(_get_station_clock_offset("amb_" + desired_key, st_amb))
	else:
		_ambience_fade_db = move_toward(_ambience_fade_db, target_db, delta * 18.0)
		_ambience_player.volume_db = _ambience_fade_db
		if not _ambience_player.playing:
			_ambience_player.play()


func update_radio_playback(in_vehicle: bool, station_id: String, vehicle_type: String = "") -> void:
	if _gameplay_audio_paused:
		return
	if not _banks_ready:
		ensure_banks_ready()
	var is_law_veh: bool = vehicle_type in [
		"police", "vcpd_cruiser", "enforcer", "swat_van",
		"fbi_washington", "fbi_rancher", "ambulance", "fire_truck",
		"barracks_ol", "rhino_tank", "police_maverick", "chopper",
		"hunter", "predator", "coastguard",
	]
	var is_cab_veh: bool = vehicle_type in ["taxi", "cabbie", "kaufman_cab", "zebra", "zebra_cab"]
	if is_law_veh:
		station_id = "off"
	if in_vehicle and not muted and dialogue_volume > 0.005 and (is_law_veh or is_cab_veh):
		var cab_k: String = "police" if is_law_veh else "taxi"
		var cab_st: AudioStream = _ambience_streams.get(cab_k) as AudioStream
		if _cabin_dispatch_player != null and cab_st != null:
			if _cabin_dispatch_player.stream != cab_st or not _cabin_dispatch_player.playing:
				_cabin_dispatch_player.stream = cab_st
				var dur_cd: float = cab_st.get_length()
				_cabin_dispatch_player.play(randf_range(0.0, maxf(0.0, dur_cd - 2.0)) if dur_cd > 4.0 else 0.0)
			_cabin_dispatch_player.volume_db = (-15.5 if is_law_veh else -14.5) + _vol_offset_db(dialogue_volume)
		if is_law_veh:
			_dispatch_chatter_cd -= get_process_delta_time()
			if _dispatch_chatter_cd <= 0.0:
				_dispatch_chatter_cd = randf_range(14.0, 22.5)
				trigger_police_dispatch_for_player(false)
	elif _cabin_dispatch_player != null and _cabin_dispatch_player.playing:
		_cabin_dispatch_player.stop()
	if not in_vehicle or station_id == "" or station_id == "off" or music_volume <= 0.005 or (not _radio_streams.has(station_id) and not _radio_playlists.has(station_id)):
		_active_radio_id = ""
		_active_radio_seg_idx = -1
		_bclosed_active_on_radio = false
		_bopen_active_on_radio = false
		if _radio_player != null and _radio_player.playing:
			_radio_player.stop()
		return

	if not _bclosed_aired_in_car and _bclosed_stream != null and not is_law_veh and not is_cab_veh and not GameState.are_bridges_open():
		_bclosed_aired_in_car = true
		_bclosed_active_on_radio = true
		_active_radio_id = station_id
		if _radio_player != null and not muted:
			_radio_player.stream = _bclosed_stream
			_radio_player.volume_db = -6.8 + _vol_offset_db(maxf(music_volume, dialogue_volume))
			_radio_player.pitch_scale = 1.0
			_radio_player.play(0.0)
		return

	if _bclosed_active_on_radio:
		if _radio_player != null and _radio_player.playing and _active_radio_id == station_id:
			return
		_bclosed_active_on_radio = false
		_active_radio_seg_idx = -1

	if not GameState.bridge_announcement_played and _bopen_stream != null and not is_law_veh and not is_cab_veh and GameState.are_bridges_open():
		GameState.bridge_announcement_played = true
		_bopen_active_on_radio = true
		_active_radio_id = station_id
		if _radio_player != null and not muted:
			_radio_player.stream = _bopen_stream
			_radio_player.volume_db = -6.8 + _vol_offset_db(maxf(music_volume, dialogue_volume))
			_radio_player.pitch_scale = 1.0
			_radio_player.play(0.0)
		return

	if _bopen_active_on_radio:
		if _radio_player != null and _radio_player.playing and _active_radio_id == station_id:
			return
		_bopen_active_on_radio = false
		_active_radio_seg_idx = -1

	var entry: Dictionary = _resolve_station_clock_entry(station_id)
	if entry.is_empty():
		return
	var target_stream: AudioStream = entry["stream"] as AudioStream
	var target_seg: int = int(entry["seg_idx"])
	var target_off: float = float(entry["offset"])
	if _active_radio_id != station_id or _active_radio_seg_idx != target_seg:
		_active_radio_id = station_id
		_active_radio_seg_idx = target_seg
		if _radio_player != null and target_stream != null:
			_radio_player.stream = target_stream
			if not muted:
				_radio_player.play(target_off)
	elif _radio_player != null and not muted and not _radio_player.playing and target_stream != null:
		_radio_player.stream = target_stream
		_radio_player.play(target_off)

	if _radio_player != null and not muted:
		var duck_db: float = -12.0 * _radio_tune_duck
		if _story_player != null and _story_player.playing:
			duck_db = minf(duck_db, -13.5)
		_radio_player.volume_db = -9.5 + duck_db + _vol_offset_db(music_volume)
		_radio_player.pitch_scale = lerpf(0.74, 1.0, clampf(Engine.time_scale, 0.25, 1.0))


func play_story_stream(stream_key: String, from_sec: float = 0.0) -> float:
	if stream_key == "":
		return 0.0
	var norm_key: String = stream_key.strip_edges().to_lower()
	var aliased_key: String = String(_SCM_03CF_ALIASES.get(norm_key, norm_key))
	var stream_obj: AudioStreamOggVorbis = _story_streams.get(norm_key) as AudioStreamOggVorbis
	if stream_obj == null:
		var cand_list: Array[String] = [norm_key, stream_key]
		if aliased_key != norm_key:
			cand_list.append(aliased_key)
			cand_list.append(aliased_key.to_upper())
		for sub_folder: String in ["story/", "phone/", "mission_voice/", "ambience/"]:
			for cand_name: String in cand_list:
				var res_p: String = VC_AUDIO_DIR + sub_folder + cand_name + ".ogg"
				var abs_p: String = ProjectSettings.globalize_path(res_p)
				if FileAccess.file_exists(abs_p):
					stream_obj = AudioStreamOggVorbis.load_from_file(abs_p)
				elif FileAccess.file_exists(res_p):
					stream_obj = AudioStreamOggVorbis.load_from_file(res_p)
				if stream_obj != null:
					break
			if stream_obj != null:
				break
		if stream_obj != null:
			stream_obj.loop = false
			_story_streams[norm_key] = stream_obj
	if stream_obj == null:
		return 0.0
	var dur: float = stream_obj.get_length()
	_active_story_key = norm_key
	if _story_player != null and not muted and dialogue_volume > 0.005:
		_story_player.stream_paused = false
		_story_player.stream = stream_obj
		_story_player.volume_db = -1.5 + _vol_offset_db(dialogue_volume)
		_story_player.pitch_scale = 1.0
		_story_player.play(maxf(0.0, from_sec))
	return dur


func play_mission_voice(cue_id: String, subtitle_text: String = "") -> float:
	var dur: float = play_story_stream(cue_id)
	var sub_dur: float = clampf(maxf(dur, 3.0) + 1.0, 3.6, 7.5)
	if subtitle_text != "":
		GameState.show_subtitle(subtitle_text, sub_dur)
	else:
		var sub_zh: String = MissionDialogueCatalog.get_subtitle(cue_id)
		var sub_en: String = MissionDialogueCatalog.get_subtitle_en(cue_id)
		if sub_en != "":
			GameState.show_subtitle_bilingual(sub_zh, sub_en, sub_dur)
		elif sub_zh != "":
			GameState.show_subtitle(sub_zh, sub_dur)
	return dur


func clear_mission_voice_queue() -> void:
	_mission_voice_queue.clear()
	_mission_voice_gap_cd = 0.0


func play_mission_voice_sequence(cue_ids: Array, gap_sec: float = 0.28) -> void:
	if cue_ids.is_empty():
		return
	for raw_id: Variant in cue_ids:
		var cid: String = String(raw_id).strip_edges().to_lower()
		if cid == "":
			continue
		var exists_already: bool = false
		if _active_story_key == cid:
			exists_already = true
		else:
			for q_item: Dictionary in _mission_voice_queue:
				if String(q_item.get("id", "")) == cid:
					exists_already = true
					break
		if not exists_already:
			_mission_voice_queue.append({"id": cid, "gap": maxf(0.1, gap_sec)})


func play_mission_stage_dialogue(mission_id: String, stage_key: Variant, fallback_or_gap: Variant = 0.28, gap_sec: float = 0.28) -> void:
	var sk: String = ""
	if typeof(stage_key) == TYPE_INT:
		var si: int = int(stage_key)
		sk = "start" if si <= 1 else ("stage_%d" % (si - 1))
	else:
		sk = String(stage_key)
	var fallback_sub: String = String(fallback_or_gap) if typeof(fallback_or_gap) == TYPE_STRING else ""
	var use_gap: float = float(fallback_or_gap) if (typeof(fallback_or_gap) == TYPE_FLOAT or typeof(fallback_or_gap) == TYPE_INT) else gap_sec
	var seq: Array = MissionDialogueCatalog.get_stage_sequence(mission_id, sk)
	if not seq.is_empty():
		play_mission_voice_sequence(seq, use_gap)
	elif fallback_sub != "":
		GameState.show_subtitle(fallback_sub, 5.5)


func _update_mission_voice_queue(delta: float) -> void:
	if _mission_voice_queue.is_empty():
		return
	if _gameplay_audio_paused or GameState.cutscene_active:
		return
	if _story_player != null and _story_player.playing:
		return
	if _mission_voice_gap_cd > 0.0:
		_mission_voice_gap_cd = maxf(0.0, _mission_voice_gap_cd - delta)
		return
	var next_item: Dictionary = _mission_voice_queue.pop_front() as Dictionary
	var cid: String = String(next_item.get("id", ""))
	_mission_voice_gap_cd = float(next_item.get("gap", 0.28))
	if cid != "":
		play_mission_voice(cid)


func update_icecream_jingle(active: bool) -> void:
	if _icecream_jingle_player == null:
		return
	if not active or muted or sfx_volume <= 0.005 or _gameplay_audio_paused:
		if _icecream_jingle_player.playing:
			_icecream_jingle_player.stop()
		return
	if _icecream_jingle_stream == null:
		_icecream_jingle_stream = _load_vc_ogg("vehicles/icecream_tune.ogg", true)
	if _icecream_jingle_stream == null:
		return
	_icecream_jingle_player.volume_db = -6.5 + _vol_offset_db(sfx_volume)
	if not _icecream_jingle_player.playing:
		_icecream_jingle_player.stream = _icecream_jingle_stream
		_icecream_jingle_player.pitch_scale = 1.0
		_icecream_jingle_player.play()


func stop_story_stream() -> void:
	clear_mission_voice_queue()
	_active_story_key = ""
	if _story_player != null:
		_story_player.stream_paused = false
		if _story_player.playing:
			_story_player.stop()


func is_story_stream_playing() -> bool:
	return _story_player != null and _story_player.playing


func get_story_stream_position() -> float:
	if _story_player != null and (_story_player.playing or _story_player.stream_paused):
		return _story_player.get_playback_position()
	return 0.0


func set_gameplay_audio_paused(paused: bool) -> void:
	_gameplay_audio_paused = paused
	var loops: Array[AudioStreamPlayer] = [
		_engine_player, _engine_idle_player, _road_noise_player,
		_heli_player, _heli_tail_player, _police_heli_player,
		_siren_player, _rain_player, _radio_player, _thunder_player, _thunder_echo_player,
		_police_scanner_player, _story_player, _ambience_player, _icecream_jingle_player
	]
	for pl: AudioStreamPlayer in loops:
		if pl != null:
			pl.stream_paused = paused
	if not paused:
		stop_menu_radio_preview()


func _stop_all_oneshot_and_voice_pools(include_ui: bool = false) -> void:
	for idx_p: int in range(_pool.size()):
		var sp: AudioStreamPlayer = _pool[idx_p]
		if sp != null and (include_ui or not _pool_is_ui[idx_p]):
			sp.stream_paused = false
			if sp.playing:
				sp.stop()
	for vp: AudioStreamPlayer in _voice_pool:
		if vp != null:
			vp.stream_paused = false
			if vp.playing:
				vp.stop()
	if _tommy_voice_player != null:
		_tommy_voice_player.stream_paused = false
		if _tommy_voice_player.playing:
			_tommy_voice_player.stop()
	_screech_cooldown = 0.0
	_rim_grind_cooldown = 0.0
	_splash_cooldown = 0.0
	_footstep_cooldown = 0.0
	_tommy_voice_cd = 0.0
	_ped_voice_cd = 0.0
	_radio_tune_duck = 0.0


func flush_world_audio_for_respawn() -> void:
	_active_story_key = ""
	_active_radio_id = ""
	_stop_all_vehicle_loops()
	_stop_all_oneshot_and_voice_pools(false)
	_police_scanner_queue.clear()
	_thunder_echo_timer = -1.0
	var transient_loops: Array[AudioStreamPlayer] = [
		_police_heli_player, _siren_player, _radio_player, _thunder_player, _thunder_echo_player, _police_scanner_player, _story_player
	]
	for pl: AudioStreamPlayer in transient_loops:
		if pl != null:
			pl.stream_paused = false
			if pl.playing:
				pl.stop()


func get_active_gameplay_sfx_count() -> int:
	var cnt: int = 0
	for idx_p: int in range(_pool.size()):
		if _pool[idx_p] != null and _pool[idx_p].playing and not _pool_is_ui[idx_p]:
			cnt += 1
	for vp: AudioStreamPlayer in _voice_pool:
		if vp != null and vp.playing:
			cnt += 1
	if _tommy_voice_player != null and _tommy_voice_player.playing:
		cnt += 1
	for lp: AudioStreamPlayer in [_engine_player, _engine_idle_player, _road_noise_player, _heli_player, _heli_tail_player, _police_heli_player, _siren_player]:
		if lp != null and lp.playing:
			cnt += 1
	return cnt


func stop_all_gameplay_audio() -> void:
	_gameplay_audio_paused = false
	_active_story_key = ""
	_stop_all_vehicle_loops()
	_stop_all_oneshot_and_voice_pools(true)
	_police_scanner_queue.clear()
	_thunder_echo_timer = -1.0
	var loops: Array[AudioStreamPlayer] = [
		_police_heli_player, _siren_player, _rain_player, _radio_player, _thunder_player, _thunder_echo_player, _police_scanner_player, _story_player, _ambience_player
	]
	for pl: AudioStreamPlayer in loops:
		if pl != null:
			pl.stream_paused = false
			if pl.playing:
				pl.stop()
	_active_radio_id = ""
	_active_radio_seg_idx = -1
	_active_ambience_key = ""
	_bclosed_active_on_radio = false
	_bopen_active_on_radio = false
	stop_menu_radio_preview()


func preview_menu_radio(station_id: String) -> void:
	if _menu_radio_player == null:
		return
	if not _banks_ready:
		ensure_banks_ready()
	if muted or music_volume <= 0.005 or station_id == "" or station_id == "off" or (not _radio_streams.has(station_id) and not _radio_playlists.has(station_id)):
		stop_menu_radio_preview()
		return
	var entry_m: Dictionary = _resolve_station_clock_entry(station_id)
	if entry_m.is_empty():
		stop_menu_radio_preview()
		return
	var st_m: AudioStream = entry_m["stream"] as AudioStream
	var seg_m: int = int(entry_m["seg_idx"])
	if _menu_radio_id != station_id or _menu_radio_seg_idx != seg_m:
		_menu_radio_id = station_id
		_menu_radio_seg_idx = seg_m
		_menu_radio_player.stream = st_m
		_menu_radio_player.volume_db = -11.6 + _vol_offset_db(music_volume * 0.787)
		_menu_radio_player.play(float(entry_m["offset"]))
	else:
		_menu_radio_player.volume_db = -11.6 + _vol_offset_db(music_volume * 0.787)
		if not _menu_radio_player.playing:
			_menu_radio_player.play(float(entry_m["offset"]))


func stop_menu_radio_preview() -> void:
	_menu_radio_id = ""
	_menu_radio_seg_idx = -1
	if _menu_radio_player != null and _menu_radio_player.playing:
		_menu_radio_player.stop()


func is_radio_playing() -> bool:
	return _active_radio_id != "" and _active_radio_id != "off"


func get_active_radio_id() -> String:
	return _active_radio_id


func play_thunder(close_strike: bool = true, pitch: float = 1.0) -> void:
	thunder_play_count += 1
	last_thunder_type = "thunder_crack" if close_strike else "thunder_roll"
	if muted or not _banks_ready or _thunder_player == null or sfx_volume <= 0.005:
		return
	var key: String = last_thunder_type
	var st_main: AudioStream = null
	if _sfx_variants.has(key) and not (_sfx_variants[key] as Array).is_empty():
		var varr: Array = _sfx_variants[key] as Array
		st_main = varr[randi() % varr.size()] as AudioStream
	elif _sfx_bank.has(key):
		st_main = _sfx_bank[key] as AudioStream
	if st_main == null:
		return
	_thunder_player.stream = st_main
	_thunder_player.volume_db = (-2.0 if close_strike else -5.6) + _vol_offset_db(sfx_volume)
	_thunder_player.pitch_scale = clampf(pitch * (0.80 if close_strike else 0.58), 0.42, 1.12)
	_thunder_player.play()
	if _sfx_variants.has("thunder_roll") and not (_sfx_variants["thunder_roll"] as Array).is_empty():
		var rarr: Array = _sfx_variants["thunder_roll"] as Array
		_thunder_echo_stream = rarr[randi() % rarr.size()] as AudioStream
		_thunder_echo_pitch = clampf(pitch * (0.56 if close_strike else 0.46), 0.38, 0.86)
		_thunder_echo_db = -7.8 if close_strike else -11.2
		_thunder_echo_timer = 0.24 if close_strike else 0.42


static func _resolve_engine_archetype(vehicle_type: String, domain: String) -> String:
	if domain == "water":
		return "boat_cruiser" if vehicle_type in ["rio", "marquis", "reefer", "predator", "coastguard"] else "boat_v12"
	if domain == "air":
		return "seaplane" if vehicle_type == "skimmer" else "heli"
	match vehicle_type:
		"infernus", "vipera_gt", "cheetah", "vice_cheetah", "comet", "banshee", "deluxo", "hotring", "bloodring":
			return "comet"
		"stinger", "ocean_cabrio", "phoenix":
			return "spider"
		"sabre", "sabre_turbo", "sabre_muscle", "stallion", "Idaho", "idaho", "virgo":
			return "cobra"
		"cuban_hermes", "hermes", "voodoo", "oceanic", "glendale", "greenwood", "esperanto":
			return "cadillac"
		"hotknife", "sandking", "bf_injection":
			return "hotrod"
		"admiral", "vice_sedan", "sentinel", "sentinel_xs", "washington", "fbi_washington", "stretch", "love_fist":
			return "merc"
		"police", "vcpd_cruiser", "taxi", "vice_taxi", "cabbie", "kaufman_cab", "manana", "blista_compact", "perennial", "regina":
			return "pontiac"
		"rancher", "vice_suv", "fbi_rancher", "landstalker", "mesa_grande", "bobcat", "walton", "burrito", "gang_burrito", "pony", "rumpo", "moonbeam", "caddy", "baggage":
			return "pathfinder"
		"pcj_600":
			return "sportbike"
		"freeway", "angel", "sanchez":
			return "vtwin"
		"faggio", "pizza_boy":
			return "moped"
		"linerunner", "trashmaster", "flatbed", "barracks_ol", "rhino_tank", "fire_truck", "ambulance", "enforcer", "securicar", "bus", "coach", "Yankee", "yankee", "mule", "benson", "packer", "mr_whoopee":
			return "truck"
	return "pontiac"


func _stop_all_vehicle_loops() -> void:
	for pl: AudioStreamPlayer in [_engine_player, _engine_idle_player, _road_noise_player, _heli_player, _heli_tail_player]:
		if pl != null and pl.playing:
			pl.stop()
	_active_engine_arch = ""


func update_vehicle_engine(active: bool, rpm_norm: float, throttle_load: float = 0.0, speed_ratio: float = 0.0, domain: String = "land", vehicle_type: String = "") -> void:
	if muted or not _banks_ready or _engine_player == null or _heli_player == null:
		return
	if not active:
		_stop_all_vehicle_loops()
		return
	var slowmo_mul: float = lerpf(0.68, 1.0, clampf(Engine.time_scale, 0.25, 1.0))
	var arch: String = _resolve_engine_archetype(vehicle_type, domain)
	if domain == "air":
		if _engine_player.playing:
			_engine_player.stop()
		if _engine_idle_player != null and _engine_idle_player.playing:
			_engine_idle_player.stop()
		if _road_noise_player != null and _road_noise_player.playing:
			_road_noise_player.stop()
		if arch == "seaplane" and _engine_banks.has("seaplane"):
			var sp_st: AudioStream = (_engine_banks["seaplane"] as Dictionary).get("rev") as AudioStream
			if sp_st != null and _heli_player.stream != sp_st:
				_heli_player.stream = sp_st
		elif _engine_banks.has("heli"):
			var hm_st: AudioStream = (_engine_banks["heli"] as Dictionary).get("rev") as AudioStream
			if hm_st != null and _heli_player.stream != hm_st:
				_heli_player.stream = hm_st
		if not _heli_player.playing:
			_heli_player.play()
		if arch != "seaplane" and _heli_tail_player != null and _heli_tail_player.stream != null and not _heli_tail_player.playing:
			_heli_tail_player.play()
		elif arch == "seaplane" and _heli_tail_player != null and _heli_tail_player.playing:
			_heli_tail_player.stop()
		var rotor_r: float = clampf(rpm_norm, 0.2, 1.1)
		_heli_player.pitch_scale = lerpf(_heli_player.pitch_scale, (0.84 + rotor_r * 0.26 + speed_ratio * 0.10) * slowmo_mul, 0.20)
		_heli_player.volume_db = lerpf(_heli_player.volume_db, -11.5 + rotor_r * 3.8 + clampf(throttle_load, 0.0, 1.0) * 1.6, 0.18)
		if _heli_tail_player != null and _heli_tail_player.playing:
			_heli_tail_player.pitch_scale = lerpf(_heli_tail_player.pitch_scale, (0.90 + rotor_r * 0.22) * slowmo_mul, 0.20)
			_heli_tail_player.volume_db = _heli_player.volume_db - 5.5
		return

	if _heli_player.playing:
		_heli_player.stop()
	if _heli_tail_player != null and _heli_tail_player.playing:
		_heli_tail_player.stop()

	if arch != _active_engine_arch and _engine_banks.has(arch):
		_active_engine_arch = arch
		var b_dict: Dictionary = _engine_banks[arch] as Dictionary
		var rev_s: AudioStream = b_dict.get("rev") as AudioStream
		var idle_s: AudioStream = b_dict.get("idle") as AudioStream
		if rev_s != null:
			_engine_player.stream = rev_s
		if _engine_idle_player != null and idle_s != null:
			_engine_idle_player.stream = idle_s

	if not _engine_player.playing:
		_engine_player.play()
	if _engine_idle_player != null and _engine_idle_player.stream != null and not _engine_idle_player.playing:
		_engine_idle_player.play()

	var clamped_rpm: float = clampf(rpm_norm, 0.18, 1.08)
	var load_amt: float = clampf(throttle_load, 0.0, 1.0)
	var rev_blend: float = clampf((clamped_rpm - 0.24) * 1.35 + load_amt * 0.45, 0.0, 1.0)

	# 双通道动态混合：低转收油以厚重怠速声为主，踩下油门拉高转速平滑推起高亢引擎轰鸣
	var rev_pitch_min: float = 0.72 if domain == "water" else (0.78 if arch == "truck" else 0.74)
	var rev_pitch_span: float = 0.56 if domain == "water" else (0.64 if arch in ["comet", "spider", "sportbike"] else 0.54)
	var target_rev_pitch: float = (rev_pitch_min + clamped_rpm * rev_pitch_span + speed_ratio * 0.12 + load_amt * 0.08) * slowmo_mul
	_engine_player.pitch_scale = lerpf(_engine_player.pitch_scale, target_rev_pitch, 0.26)
	_engine_player.volume_db = lerpf(_engine_player.volume_db, lerpf(-22.0, -7.2, rev_blend) + load_amt * 1.8, 0.22)

	if _engine_idle_player != null and _engine_idle_player.playing:
		_engine_idle_player.pitch_scale = lerpf(_engine_idle_player.pitch_scale, (0.90 + clamped_rpm * 0.34) * slowmo_mul, 0.22)
		_engine_idle_player.volume_db = lerpf(_engine_idle_player.volume_db, lerpf(-9.5, -21.0, rev_blend), 0.22)

	if _road_noise_player != null and _road_noise_player.stream != null:
		if domain == "land" and speed_ratio > 0.06:
			if not _road_noise_player.playing:
				_road_noise_player.play()
			_road_noise_player.pitch_scale = lerpf(0.78, 1.28, clampf(speed_ratio, 0.0, 1.0)) * slowmo_mul
			_road_noise_player.volume_db = lerpf(-28.0, -13.5, clampf(speed_ratio, 0.0, 1.0))
		elif _road_noise_player.playing:
			_road_noise_player.stop()


func update_police_siren(active: bool, nearest_dist_m: float = 18.0) -> void:
	if muted or not _banks_ready or _siren_player == null:
		return
	var fade_a: float = _get_gameplay_blackout_alpha()
	if active and nearest_dist_m < 135.0 and fade_a < 0.96:
		var want_fast: bool = GameState.wanted_level >= 3
		var target_key: String = "siren_fast_loop" if want_fast else "siren_slow_loop"
		if _sfx_bank.has(target_key) and _siren_player.stream != _sfx_bank[target_key]:
			_siren_player.stream = _sfx_bank[target_key]
		var prox_s: float = 1.0 - clampf((nearest_dist_m - 16.0) / 119.0, 0.0, 1.0)
		_siren_player.volume_db = lerpf(-28.0, -11.5, prox_s) + _vol_offset_db(sfx_volume) - 34.0 * fade_a
		if not _siren_player.playing:
			_siren_player.play()
	elif _siren_player.playing:
		_siren_player.stop()


func update_police_chopper_overhead(active: bool, nearest_dist_m: float = 999.0) -> void:
	if muted or not _banks_ready or _police_heli_player == null:
		return
	var fade_a: float = _get_gameplay_blackout_alpha()
	if active and nearest_dist_m < 155.0 and fade_a < 0.96:
		if not _police_heli_player.playing:
			_police_heli_player.play()
		var prox: float = 1.0 - clampf((nearest_dist_m - 20.0) / 130.0, 0.0, 1.0)
		_police_heli_player.volume_db = lerpf(-26.0, -9.5, prox) + _vol_offset_db(sfx_volume) - 34.0 * fade_a
		_police_heli_player.pitch_scale = lerpf(0.88, 1.04, prox)
	elif _police_heli_player.playing:
		_police_heli_player.stop()


func _build_engine_banks() -> void:
	for arch: String in ["comet", "spider", "cobra", "hotrod", "pontiac", "cadillac", "merc", "pathfinder", "truck", "sportbike", "vtwin", "moped"]:
		var idle_st: AudioStream = _load_vc_ogg("vehicles/%s_idle.ogg" % arch, true)
		var rev_st: AudioStream = _load_vc_ogg("vehicles/%s_rev.ogg" % arch, true)
		var acc_st: AudioStream = _load_vc_ogg("vehicles/%s_accel.ogg" % arch, false)
		if idle_st != null or rev_st != null:
			_engine_banks[arch] = {"idle": idle_st, "rev": rev_st if rev_st != null else idle_st, "accel": acc_st}
	var b_v12: AudioStream = _load_vc_ogg("vehicles/boat_v12.ogg", true)
	var b_wat: AudioStream = _load_vc_ogg("vehicles/boat_water.ogg", true)
	var b_cru: AudioStream = _load_vc_ogg("vehicles/boat_cruiser.ogg", true)
	if b_v12 != null:
		_engine_banks["boat_v12"] = {"idle": b_wat if b_wat != null else b_v12, "rev": b_v12}
	if b_cru != null:
		_engine_banks["boat_cruiser"] = {"idle": b_wat if b_wat != null else b_cru, "rev": b_cru}
	var hm: AudioStream = _load_vc_ogg("vehicles/heli_main.ogg", true)
	if hm != null:
		_engine_banks["heli"] = {"idle": hm, "rev": hm}
	var sp: AudioStream = _load_vc_ogg("vehicles/seaplane_prop.ogg", true)
	if sp != null:
		_engine_banks["seaplane"] = {"idle": sp, "rev": sp}


func _build_voice_banks() -> void:
	_register_voice_group("tommy_fight", [
		"voice/tommy/fight_1.ogg", "voice/tommy/fight_2.ogg", "voice/tommy/fight_3.ogg",
		"voice/tommy/fight_4.ogg", "voice/tommy/fight_5.ogg", "voice/tommy/fight_6.ogg"
	])
	_register_voice_group("tommy_shoot", [
		"voice/tommy/shoot_1.ogg", "voice/tommy/shoot_2.ogg", "voice/tommy/shoot_3.ogg",
		"voice/tommy/shoot_4.ogg", "voice/tommy/shoot_5.ogg"
	])
	_register_voice_group("tommy_jacking", [
		"voice/tommy/jacking_1.ogg", "voice/tommy/jacking_2.ogg", "voice/tommy/jacking_3.ogg",
		"voice/tommy/jacking_4.ogg", "voice/tommy/jacking_5.ogg"
	])
	_register_voice_group("tommy_crash", [
		"voice/tommy/crash_1.ogg", "voice/tommy/crash_2.ogg", "voice/tommy/crash_3.ogg", "voice/tommy/crash_4.ogg"
	])
	_register_voice_group("tommy_chased", [
		"voice/tommy/chased_1.ogg", "voice/tommy/chased_2.ogg", "voice/tommy/chased_3.ogg"
	])
	_register_voice_group("tommy_pain_low", [
		"voice/tommy/pain_low_1.ogg", "voice/tommy/pain_low_2.ogg", "voice/tommy/pain_low_3.ogg"
	])
	_register_voice_group("tommy_pain_high", [
		"voice/tommy/pain_high_1.ogg", "voice/tommy/pain_high_2.ogg"
	])
	_register_voice_group("tommy_pain", [
		"voice/tommy/pain_low_1.ogg", "voice/tommy/pain_low_2.ogg", "voice/tommy/pain_low_3.ogg",
		"voice/tommy/pain_high_1.ogg", "voice/tommy/pain_high_2.ogg"
	])
	_register_voice_group("tommy_hit_ground", [
		"voice/tommy/hit_ground_1.ogg", "voice/tommy/hit_ground_2.ogg"
	])
	_register_voice_group("tommy_death", ["voice/tommy/death.ogg"])

	_register_voice_group("ped_m_grunt", [
		"voice/ped_m/grunt_1.ogg", "voice/ped_m/grunt_2.ogg", "voice/ped_m/grunt_3.ogg", "voice/ped_m/grunt_4.ogg"
	])
	_register_voice_group("ped_m_panic", [
		"voice/ped_m/panic_1.ogg", "voice/ped_m/panic_2.ogg", "voice/ped_m/panic_3.ogg"
	])
	_register_voice_group("ped_m_death", [
		"voice/ped_m/death_1.ogg", "voice/ped_m/death_2.ogg", "voice/ped_m/death_3.ogg"
	])
	_register_voice_group("ped_m_bump", [
		"voice/ped_m/bump_1.ogg", "voice/ped_m/bump_2.ogg", "voice/ped_m/bump_3.ogg"
	])
	_register_voice_group("ped_m_dodge", ["voice/ped_m/dodge_1.ogg", "voice/ped_m/dodge_2.ogg"])
	_register_voice_group("ped_m_jacked", ["voice/ped_m/jacked_1.ogg", "voice/ped_m/jacked_2.ogg"])
	_register_voice_group("ped_m_crash", ["voice/ped_m/crash_1.ogg", "voice/ped_m/crash_2.ogg"])

	_register_voice_group("ped_f_grunt", ["voice/ped_f/grunt_1.ogg", "voice/ped_f/grunt_2.ogg", "voice/ped_f/grunt_3.ogg"])
	_register_voice_group("ped_f_panic", ["voice/ped_f/panic_1.ogg", "voice/ped_f/panic_2.ogg", "voice/ped_f/panic_3.ogg"])
	_register_voice_group("ped_f_death", ["voice/ped_f/death_1.ogg", "voice/ped_f/death_2.ogg"])
	_register_voice_group("ped_f_bump", ["voice/ped_f/bump_1.ogg", "voice/ped_f/bump_2.ogg"])
	_register_voice_group("ped_f_dodge", ["voice/ped_f/dodge_1.ogg"])
	_register_voice_group("ped_f_jacked", ["voice/ped_f/jacked_1.ogg"])
	_register_voice_group("ped_f_crash", ["voice/ped_f/crash_1.ogg"])

	_register_voice_group("cop_chase", ["voice/cop/chase_1.ogg", "voice/cop/chase_2.ogg", "voice/cop/chase_3.ogg"])
	_register_voice_group("cop_arrest", ["voice/cop/arrest_1.ogg", "voice/cop/arrest_2.ogg"])
	_register_voice_group("cop_fight", ["voice/cop/fight_1.ogg", "voice/cop/fight_2.ogg"])
	_register_voice_group("cop_heli", ["voice/cop/heli_1.ogg", "voice/cop/heli_2.ogg"])

	_register_voice_group("gang_cuban", ["voice/gang/cuban_1.ogg", "voice/gang/cuban_2.ogg"])
	_register_voice_group("gang_haitian", ["voice/gang/haitian_1.ogg", "voice/gang/haitian_2.ogg"])
	_register_voice_group("gang_shark", ["voice/gang/shark_1.ogg", "voice/gang/shark_2.ogg"])
	_register_voice_group("gang_biker", ["voice/gang/biker_1.ogg", "voice/gang/biker_2.ogg"])


func _build_sfx_bank() -> void:
	# 1. 拳击挥拳/命中、球杆/棍棒、铁锤、刀具/武士刀、电锯音效
	_register_variants("melee_swing", ["weapons/swing.ogg"], _synth_burst(0.11, 150.0, 55.0, 0.55, 0.45))
	_register_variants("melee", ["weapons/swing.ogg"], _synth_burst(0.11, 150.0, 55.0, 0.55, 0.45))
	_register_variants("fist_hit", ["weapons/fight_1.ogg", "weapons/fight_2.ogg", "weapons/fight_4.ogg", "weapons/fight_5.ogg"], _synth_burst(0.11, 150.0, 55.0, 0.55, 0.45))
	_register_variants("bat_swing", ["weapons/swing.ogg"], _synth_burst(0.12, 180.0, 65.0, 0.55, 0.48))
	_register_variants("bat_hit", ["weapons/bat_hit_1.ogg", "weapons/bat_hit_2.ogg"], _synth_burst(0.13, 190.0, 60.0, 0.58, 0.58))
	_register_variants("golf_club", ["weapons/golf_swing.ogg"], _synth_burst(0.12, 220.0, 75.0, 0.52, 0.48))
	_register_variants("golf_hit", ["weapons/golf_hit.ogg"], _synth_burst(0.12, 240.0, 70.0, 0.56, 0.52))
	_register_variants("hammer", ["weapons/hammer_hit_1.ogg", "weapons/swing.ogg"], _synth_burst(0.12, 170.0, 60.0, 0.55, 0.52))
	_register_variants("hammer_hit", ["weapons/hammer_hit_1.ogg", "weapons/hammer_hit_2.ogg"], _synth_burst(0.14, 175.0, 55.0, 0.62, 0.65))
	_register_variants("knife", ["weapons/knife_swing.ogg"], _synth_burst(0.14, 1680.0, 420.0, 0.72, 0.52))
	_register_variants("katana", ["weapons/knife_slash.ogg", "weapons/knife_swing.ogg"], _synth_burst(0.16, 1680.0, 420.0, 0.72, 0.52))
	_register_variants("blade_hit", ["weapons/knife_slash.ogg", "weapons/knife_stab.ogg"], _synth_burst(0.16, 1480.0, 340.0, 0.68, 0.62))
	_register_variants("chainsaw", ["weapons/chainsaw_rev.ogg"], _synth_burst(0.14, 130.0, 92.0, 0.88, 0.62))
	_register_variants("grenade_throw", ["weapons/swing.ogg", "weapons/grenade_timer.ogg"], _synth_burst(0.14, 420.0, 140.0, 0.46, 0.44))
	_register_variants("grenade_bounce", ["weapons/grenade_bounce.ogg"], _synth_burst(0.10, 520.0, 180.0, 0.44, 0.40))
	_register_variants("teargas_throw", ["weapons/swing.ogg", "weapons/grenade_timer.ogg"], _synth_burst(0.16, 520.0, 180.0, 0.44, 0.42))
	_register_variants("molotov_throw", ["weapons/swing.ogg"], _synth_burst(0.14, 340.0, 120.0, 0.46, 0.40))
	_register_variants("molotov_break", ["weapons/molotov_break.ogg"], _synth_burst(0.18, 680.0, 210.0, 0.58, 0.52))
	_register_variants("remote_grenade_throw", ["weapons/swing.ogg", "weapons/detonator_click.ogg"], _synth_burst(0.14, 460.0, 160.0, 0.48, 0.44))
	_register_variants("detonator_trigger", ["weapons/detonator_click.ogg", "weapons/detonator_trigger.ogg"], _synth_burst(0.10, 920.0, 360.0, 0.52, 0.42))

	# 2. 全系独立枪械开火音、换弹音、弹着点与爆炸音
	_register_variants("pistol", ["weapons/colt45_l.ogg", "weapons/colt45_r.ogg"], _synth_burst(0.16, 420.0, 95.0, 0.78, 0.65))
	_register_variants("python", ["weapons/python_l.ogg", "weapons/python_r.ogg"], _synth_burst(0.24, 310.0, 62.0, 0.84, 0.88))
	_register_variants("shotgun", ["weapons/shotgun_l.ogg", "weapons/shotgun_r.ogg"], _synth_burst(0.28, 240.0, 52.0, 0.92, 0.85))
	_register_variants("spas12", ["weapons/spas12_l.ogg", "weapons/spas12_r.ogg"], _synth_burst(0.26, 260.0, 58.0, 0.90, 0.86))
	_register_variants("tec9", ["weapons/tec9_l.ogg", "weapons/tec9_r.ogg"], _synth_burst(0.10, 520.0, 140.0, 0.72, 0.58))
	_register_variants("uzi", ["weapons/uzi_l.ogg", "weapons/uzi_r.ogg"], _synth_burst(0.10, 520.0, 140.0, 0.72, 0.58))
	_register_variants("smg", ["weapons/uzi_l.ogg", "weapons/uzi_r.ogg"], _synth_burst(0.10, 520.0, 140.0, 0.72, 0.58))
	_register_variants("mp5", ["weapons/mp5_l.ogg", "weapons/mp5_r.ogg"], _synth_burst(0.10, 480.0, 130.0, 0.70, 0.62))
	_register_variants("ruger", ["weapons/ruger_l.ogg", "weapons/ruger_r.ogg"], _synth_burst(0.18, 360.0, 82.0, 0.78, 0.76))
	_register_variants("m4", ["weapons/m4_l.ogg", "weapons/m4_r.ogg"], _synth_burst(0.18, 360.0, 82.0, 0.78, 0.76))
	_register_variants("rifle", ["weapons/m4_l.ogg", "weapons/m4_r.ogg"], _synth_burst(0.18, 360.0, 82.0, 0.78, 0.76))
	_register_variants("m60", ["weapons/m60_l.ogg", "weapons/m60_r.ogg"], _synth_burst(0.20, 320.0, 74.0, 0.82, 0.84))
	_register_variants("minigun", ["weapons/minigun_fire.ogg"], _synth_burst(0.065, 360.0, 110.0, 0.82, 0.68))
	_register_variants("sniper", ["weapons/sniper_l.ogg", "weapons/sniper_r.ogg"], _synth_burst(0.24, 310.0, 62.0, 0.84, 0.88))
	_register_variants("rocket", ["weapons/rocket_l.ogg", "weapons/rocket_r.ogg"], _synth_burst(0.36, 190.0, 75.0, 0.85, 0.60))
	_register_variants("flame", ["weapons/flame_start.ogg", "weapons/flame_loop.ogg"], _synth_burst(0.22, 320.0, 110.0, 0.96, 0.44))
	_register_variants("tank_cannon", ["weapons/explosion_1.ogg"], _synth_explosion(0.95))
	_register_variants("explosion", ["weapons/explosion_1.ogg", "weapons/explosion_2.ogg", "weapons/explosion_3.ogg"], _synth_explosion(0.75))
	_register_variants("reload", ["weapons/reload_pistol.ogg"], _synth_arpeggio([460.0, 740.0, 620.0], 0.042, 0.34))
	_register_variants("reload_pistol", ["weapons/reload_pistol.ogg"], _synth_arpeggio([460.0, 740.0, 620.0], 0.042, 0.34))
	_register_variants("reload_rifle", ["weapons/reload_rifle.ogg", "weapons/reload_ak.ogg"], _synth_arpeggio([460.0, 740.0, 620.0], 0.042, 0.34))
	_register_variants("reload_rocket", ["weapons/reload_rocket.ogg"], _synth_arpeggio([460.0, 740.0, 620.0], 0.042, 0.34))
	_register_variants("bullet_ped", ["weapons/bullet_ped.ogg"], _synth_burst(0.10, 260.0, 90.0, 0.68, 0.52))
	_register_variants("bullet_car", ["weapons/bullet_car_1.ogg", "weapons/bullet_car_2.ogg"])
	_register_variants("bullet_wall", ["weapons/bullet_wall_1.ogg", "weapons/bullet_wall_2.ogg"])
	_register_variants("shell_drop", ["weapons/shell_1.ogg", "weapons/shell_2.ogg"])

	# 3. 载具开关门、启动马达、倒车齿轮、多车型喇叭、漂移尖叫、爆胎、擦碰与猛烈撞击音
	_register_variants("car_door", ["vehicles/door_open_new.ogg", "vehicles/door_close_new.ogg"], _synth_burst(0.14, 210.0, 80.0, 0.35, 0.55))
	_register_variants("car_door_open", ["vehicles/door_open_new.ogg"], _synth_burst(0.14, 210.0, 80.0, 0.35, 0.55))
	_register_variants("car_door_close", ["vehicles/door_close_new.ogg"], _synth_burst(0.14, 210.0, 80.0, 0.35, 0.55))
	_register_variants("car_door_old_open", ["vehicles/door_open_old.ogg"])
	_register_variants("car_door_old_close", ["vehicles/door_close_old.ogg"])
	_register_variants("car_door_truck_open", ["vehicles/door_open_truck.ogg"])
	_register_variants("car_door_truck_close", ["vehicles/door_close_truck.ogg"])
	_register_variants("car_starter", ["vehicles/starter.ogg"])
	_register_variants("gear_shift", ["vehicles/reverse_gear.ogg"], _synth_burst(0.075, 165.0, 68.0, 0.42, 0.38))
	_register_variants("horn", ["vehicles/horn_sedan.ogg", "vehicles/horn_sport.ogg", "vehicles/horn_classic.ogg"], _synth_chord([392.0, 493.88], 0.34, 0.5))
	_register_variants("horn_sport", ["vehicles/horn_sport.ogg"])
	_register_variants("horn_sedan", ["vehicles/horn_sedan.ogg"])
	_register_variants("horn_classic", ["vehicles/horn_classic.ogg"])
	_register_variants("horn_pickup", ["vehicles/horn_pickup.ogg"])
	_register_variants("horn_truck", ["vehicles/horn_truck.ogg"])
	_register_variants("screech", ["vehicles/skid.ogg"], _synth_screech(0.22))
	_register_variants("tire_pop", ["vehicles/tyre_burst.ogg"], _synth_tire_blowout(0.46))
	_register_variants("rim_grind", ["vehicles/scrape_car.ogg"], _synth_rim_grind(0.19))
	_register_variants("crash", ["vehicles/crash_car_1.ogg", "vehicles/crash_car_2.ogg", "vehicles/crash_car_3.ogg", "vehicles/crash_car_4.ogg", "vehicles/crash_car_5.ogg"], _synth_burst(0.24, 185.0, 46.0, 0.82, 0.76))
	_register_variants("crash_light", ["vehicles/crash_panel_1.ogg", "vehicles/crash_panel_2.ogg", "vehicles/crash_panel_3.ogg"])
	_register_variants("glass_smash", ["vehicles/glass_smash.ogg", "vehicles/glass_crack.ogg"])
	_register_variants("glass_break", ["vehicles/glass_smash.ogg", "vehicles/glass_crack.ogg"])
	_register_variants("water_splash", ["vehicles/splash_1.ogg", "vehicles/boat_splash_1.ogg"], _synth_burst(0.26, 520.0, 165.0, 0.94, 0.52))
	var sr_slow: AudioStream = _load_vc_ogg("vehicles/siren_slow.ogg", true)
	var sr_fast: AudioStream = _load_vc_ogg("vehicles/siren_fast.ogg", true)
	if sr_slow != null:
		_sfx_bank["siren_slow_loop"] = sr_slow
	if sr_fast != null:
		_sfx_bank["siren_fast_loop"] = sr_fast

	# 4. 脚步、落地、拾取钞票/武器、电台旋钮调频、UI 音效与任务过关号角
	_register_variants("step_concrete", ["sfx/step_concrete_1.ogg", "sfx/step_concrete_2.ogg", "sfx/step_concrete_3.ogg", "sfx/step_concrete_4.ogg"])
	_register_variants("step_grass", ["sfx/step_grass_1.ogg", "sfx/step_grass_2.ogg"])
	_register_variants("step_sand", ["sfx/step_sand_1.ogg", "sfx/step_sand_2.ogg"])
	_register_variants("step_water", ["sfx/step_water_1.ogg", "sfx/step_water_2.ogg"])
	_register_variants("body_land", ["sfx/body_land.ogg", "sfx/body_fall.ogg"])
	_register_variants("ped_hit_car", ["sfx/ped_hit_car_1.ogg", "sfx/ped_hit_car_2.ogg", "sfx/ped_crunch_1.ogg"])
	_register_variants("impact_flesh", ["weapons/bullet_ped.ogg", "weapons/fight_1.ogg"], _synth_burst(0.10, 260.0, 90.0, 0.68, 0.52))
	_register_variants("cash", ["sfx/money_pickup.ogg"], _synth_arpeggio([880.0, 1174.66, 1567.98], 0.075, 0.42))
	_register_variants("weapon_pickup", ["sfx/weapon_pickup.ogg"], _synth_arpeggio([659.25, 880.0, 1318.5], 0.06, 0.36))
	_register_variants("pickup_armor", ["sfx/weapon_pickup.ogg", "sfx/info_pickup.ogg"], _synth_arpeggio([659.25, 987.77, 1318.5], 0.06, 0.38))
	_register_variants("pickup", ["sfx/weapon_pickup.ogg", "sfx/info_pickup.ogg"], _synth_arpeggio([659.25, 880.0, 1318.5], 0.06, 0.36))
	_register_variants("mission_start", ["sfx/part_mission_pass.ogg"], _synth_arpeggio([523.25, 659.25, 783.99], 0.11, 0.46))
	_register_variants("mission_pass", ["sfx/mission_complete_theme.ogg", "sfx/part_mission_pass.ogg"], _synth_arpeggio([523.25, 659.25, 783.99, 1046.5], 0.13, 0.52))
	_register_variants("phone", ["sfx/phone_ring.ogg", "sfx/pager.ogg"], _synth_arpeggio([740.0, 987.77], 0.08, 0.35))
	_register_variants("dial_911", ["sfx/phone_ring.ogg"], _synth_arpeggio([697.0, 1209.0, 941.0], 0.07, 0.38))
	_register_variants("radio_tune", ["sfx/radio_click.ogg", "sfx/radio_dial_1.ogg", "sfx/radio_dial_2.ogg", "sfx/radio_dial_3.ogg"], _synth_radio_tune(0.15))
	_register_variants("ui_click", ["sfx/ui_select.ogg", "sfx/ui_highlight.ogg"], _synth_arpeggio([820.0, 1180.0], 0.032, 0.28))
	_register_variants("ui_highlight", ["sfx/ui_highlight.ogg"], _synth_arpeggio([940.0], 0.024, 0.22))
	_register_variants("ui_move", ["sfx/ui_highlight.ogg"], _synth_arpeggio([940.0], 0.024, 0.22))
	_register_variants("ui_select", ["sfx/ui_select.ogg"], _synth_arpeggio([780.0, 1180.0], 0.036, 0.30))
	_register_variants("ui_back", ["sfx/ui_back.ogg"], _synth_arpeggio([980.0, 660.0], 0.036, 0.28))
	_register_variants("ui_error", ["sfx/ui_error.ogg"], _synth_arpeggio([196.0, 155.56], 0.11, 0.44))
	_register_variants("buzzer_deny", ["sfx/ui_error.ogg"], _synth_arpeggio([196.0, 155.56], 0.11, 0.44))
	_register_variants("door_open", ["mission_voice/liftop.ogg", "vehicles/door_open_new.ogg"], _synth_burst(0.16, 210.0, 82.0, 0.36, 0.52))
	_register_variants("lift_open", ["mission_voice/liftop.ogg"], _synth_burst(0.18, 220.0, 95.0, 0.35, 0.52))
	_register_variants("lift_close", ["mission_voice/liftcl.ogg"], _synth_burst(0.18, 195.0, 82.0, 0.35, 0.52))
	_register_variants("lift_run", ["mission_voice/liftrun.ogg", "mission_voice/inlift.ogg"])
	_register_variants("lift_bell", ["mission_voice/liftbel.ogg"], _synth_arpeggio([1046.5, 1318.5], 0.16, 0.42))
	_register_variants("elevator_ding", ["mission_voice/liftbel.ogg", "sfx/info_pickup.ogg"], _synth_arpeggio([1046.5, 1318.5], 0.16, 0.40))
	_register_variants("camera_shutter", ["mission_voice/cameral.ogg", "mission_voice/camerar.ogg"])
	_register_variants("sniper_zoom", ["mission_voice/snipscrl.ogg", "mission_voice/snipshort.ogg"])
	_register_variants("airhorn", ["mission_voice/airhornl.ogg", "mission_voice/airhornr.ogg"])
	_register_variants("blow_roof", ["mission_voice/blowroof.ogg"])
	_register_variants("hud_help", ["sfx/info_pickup.ogg"], _synth_arpeggio([1046.5, 1318.5], 0.12, 0.36))
	_register_variants("spray_paint", ["sfx/garage_door.ogg"], _synth_burst(0.85, 1450.0, 920.0, 0.96, 0.46))
	_register_variants("hydrant", ["sfx/hydrant_hit.ogg"], _synth_burst(0.28, 760.0, 340.0, 0.95, 0.42))
	_register_variants("stunt_land", ["vehicles/crash_panel_1.ogg"], _synth_burst(0.32, 195.0, 48.0, 0.74, 0.86))
	_register_variants("stunt_slowmo", ["sfx/ui_back.ogg"], _synth_burst(0.58, 148.0, 42.0, 0.36, 0.72))
	_register_variants("spike_deploy", ["vehicles/tyre_burst.ogg"], _synth_arpeggio([920.0, 1340.0, 1680.0], 0.045, 0.42))
	_register_variants("skate", ["sfx/skate_1.ogg", "sfx/skate_2.ogg"])
	_register_variants("car_rain", ["sfx/car_rain_1.ogg", "sfx/car_rain_2.ogg", "sfx/car_rain_3.ogg", "sfx/car_rain_4.ogg"])
	_register_variants("shout", ["voice/ped_m/panic_1.ogg", "voice/ped_f/panic_1.ogg", "voice/ped_m/bump_1.ogg"], _synth_chord([245.0, 315.0], 0.18, 0.40))
	_register_variants("thunder_crack", ["sfx/thunder_strike_1.ogg", "sfx/thunder_strike_2.ogg", "sfx/thunder_strike_3.ogg"], _synth_thunder(1.85, true))
	_register_variants("thunder_roll", ["sfx/thunder_rumble.ogg", "sfx/thunder_gust.ogg", "sfx/thunder_strike_3.ogg"], _synth_thunder(2.10, false))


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


func play_rim_grind_3d(source_pos: Vector3, pitch_mod: float = 1.0, max_dist: float = 38.0) -> void:
	if _rim_grind_cooldown > 0.0 or _get_listener_pos(source_pos).distance_to(source_pos) > max_dist:
		return
	_rim_grind_cooldown = 0.13
	play_sfx_3d("rim_grind", source_pos, -11.5, clampf(pitch_mod * randf_range(0.92, 1.12), 0.7, 1.45), max_dist, 8.0)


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


func _load_optional_radio_file(station_id: String, loop_flag: bool = true) -> AudioStream:
	var abs_ogg: String = ProjectSettings.globalize_path("res://assets/audio/radio/%s.ogg" % station_id)
	if FileAccess.file_exists(abs_ogg):
		var ogg_st: AudioStreamOggVorbis = AudioStreamOggVorbis.load_from_file(abs_ogg)
		if ogg_st != null:
			ogg_st.loop = loop_flag
			return ogg_st
	for ext: String in [".ogg", ".mp3", ".wav"]:
		var p: String = "res://assets/audio/radio/%s%s" % [station_id, ext]
		if ResourceLoader.exists(p):
			var st: AudioStream = load(p) as AudioStream
			if st != null:
				if st is AudioStreamOggVorbis:
					(st as AudioStreamOggVorbis).loop = loop_flag
				return st
	return null


func _get_radio_manifest() -> Dictionary:
	if not _radio_manifest_cache.is_empty():
		return _radio_manifest_cache
	var m_path: String = "res://scripts/data/vc_radio_manifest.json"
	var txt: String = ""
	if FileAccess.file_exists(m_path):
		txt = FileAccess.get_file_as_string(m_path)
	else:
		var abs_m: String = ProjectSettings.globalize_path(m_path)
		if FileAccess.file_exists(abs_m):
			txt = FileAccess.get_file_as_string(abs_m)
	if txt != "":
		var parsed: Variant = JSON.parse_string(txt)
		if parsed is Dictionary:
			_radio_manifest_cache = parsed as Dictionary
	return _radio_manifest_cache


func _load_radio_ogg_by_res(res_path: String, loop_flag: bool = false) -> AudioStream:
	if res_path == "":
		return null
	var abs_p: String = ProjectSettings.globalize_path(res_path)
	if FileAccess.file_exists(abs_p):
		var ogg_st: AudioStreamOggVorbis = AudioStreamOggVorbis.load_from_file(abs_p)
		if ogg_st != null:
			ogg_st.loop = loop_flag
			return ogg_st
	return null


func _get_or_load_radio_segment_stream(d_seg: Dictionary) -> AudioStream:
	var direct_st: AudioStream = d_seg.get("stream", null) as AudioStream
	if direct_st != null:
		return direct_st
	var fpath: String = String(d_seg.get("file", ""))
	if fpath == "":
		return null
	if _radio_lru_map.has(fpath):
		return _radio_lru_map[fpath] as AudioStream
	var loaded: AudioStream = _load_radio_ogg_by_res(fpath, false)
	if loaded != null:
		_radio_lru_map[fpath] = loaded
		_radio_lru_keys.append(fpath)
		while _radio_lru_keys.size() > 10:
			var old_k: String = _radio_lru_keys.pop_front()
			_radio_lru_map.erase(old_k)
	return loaded


func get_total_radio_segment_count() -> int:
	var total: int = 0
	for k: Variant in _radio_playlists.keys():
		if String(k) != "mp3_player":
			total += (_radio_playlists[k] as Array).size()
	return total


func _load_station_playlist(station_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var rman: Dictionary = _get_radio_manifest()
	if rman.has(station_id):
		var items: Array = rman[station_id] as Array
		for idx_i: int in range(items.size()):
			var it: Dictionary = items[idx_i] as Dictionary
			var f_res: String = String(it.get("file", ""))
			var seg_l: float = float(it.get("len", 0.0))
			if f_res != "" and seg_l > 1.0:
				var init_st: AudioStream = _load_radio_ogg_by_res(f_res, false) if idx_i == 0 else null
				out.append({"stream": init_st, "file": f_res, "len": seg_l})
		if not out.is_empty():
			return out
	for suffix: String in ["", "_2", "_3", "_4", "_5", "_6"]:
		var st: AudioStream = _load_optional_radio_file(station_id + suffix, false)
		if st != null and st.get_length() > 1.0:
			out.append({"stream": st, "len": st.get_length()})
	if out.size() == 1 and out[0]["stream"] is AudioStreamOggVorbis:
		(out[0]["stream"] as AudioStreamOggVorbis).loop = true
	return out


func _scan_user_mp3_playlist() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for folder: String in ["user://mp3", "res://mp3"]:
		var abs_dir: String = ProjectSettings.globalize_path(folder)
		if not DirAccess.dir_exists_absolute(abs_dir):
			if folder == "user://mp3":
				DirAccess.make_dir_recursive_absolute(abs_dir)
			continue
		var da: DirAccess = DirAccess.open(abs_dir)
		if da == null:
			continue
		var fnames: PackedStringArray = da.get_files()
		fnames.sort()
		for fn: String in fnames:
			var low: String = fn.to_lower()
			var full_p: String = abs_dir.path_join(fn)
			var st_u: AudioStream = null
			if low.ends_with(".ogg"):
				var ogg_u: AudioStreamOggVorbis = AudioStreamOggVorbis.load_from_file(full_p)
				if ogg_u != null:
					ogg_u.loop = false
					st_u = ogg_u
			elif low.ends_with(".mp3"):
				var raw_b: PackedByteArray = FileAccess.get_file_as_bytes(full_p)
				if not raw_b.is_empty():
					var mp3_u := AudioStreamMP3.new()
					mp3_u.data = raw_b
					mp3_u.loop = false
					st_u = mp3_u
			elif low.ends_with(".wav") and ResourceLoader.exists(folder + "/" + fn):
				st_u = load(folder + "/" + fn) as AudioStream
			if st_u != null and st_u.get_length() > 1.0:
				out.append({"stream": st_u, "len": st_u.get_length()})
	if out.size() == 1:
		if out[0]["stream"] is AudioStreamOggVorbis:
			(out[0]["stream"] as AudioStreamOggVorbis).loop = true
		elif out[0]["stream"] is AudioStreamMP3:
			(out[0]["stream"] as AudioStreamMP3).loop = true
	return out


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
	var custom_wildstyle: AudioStream = _load_optional_radio_file("wildstyle")
	_radio_streams["wildstyle"] = custom_wildstyle if custom_wildstyle != null else _synth_groove_station(
		106.0,
		[55.0, 55.0, 65.41, 49.0],
		[
			220.0, 0.0, 329.63, 293.66, 0.0, 261.63, 220.0, 0.0,
			440.0, 392.0, 0.0, 329.63, 293.66, 0.0, 261.63, 246.94,
			220.0, 0.0, 261.63, 329.63, 392.0, 0.0, 329.63, 293.66,
			246.94, 0.0, 293.66, 392.0, 0.0, 329.63, 293.66, 220.0,
		],
		1
	)
	var custom_kchat: AudioStream = _load_optional_radio_file("k_chat")
	_radio_streams["k_chat"] = custom_kchat if custom_kchat != null else _synth_groove_station(
		92.0,
		[65.41, 49.0, 55.0, 43.65],
		[
			261.63, 0.0, 0.0, 329.63, 0.0, 293.66, 0.0, 0.0,
			246.94, 0.0, 293.66, 0.0, 0.0, 220.0, 0.0, 0.0,
			261.63, 0.0, 0.0, 349.23, 0.0, 329.63, 0.0, 0.0,
			220.0, 0.0, 246.94, 0.0, 0.0, 196.0, 0.0, 0.0,
		],
		4
	)
	var custom_vcpr: AudioStream = _load_optional_radio_file("vcpr")
	_radio_streams["vcpr"] = custom_vcpr if custom_vcpr != null else _synth_groove_station(
		88.0,
		[55.0, 65.41, 49.0, 55.0],
		[
			220.0, 0.0, 0.0, 261.63, 0.0, 0.0, 246.94, 0.0,
			196.0, 0.0, 220.0, 0.0, 0.0, 0.0, 261.63, 0.0,
			246.94, 0.0, 0.0, 220.0, 0.0, 0.0, 196.0, 0.0,
			220.0, 0.0, 246.94, 0.0, 0.0, 220.0, 0.0, 0.0,
		],
		3
	)
	for st_id: String in ["flash_fm", "fever_105", "v_rock", "wave_103", "emotion_983", "radio_espantoso", "wildstyle", "k_chat", "vcpr"]:
		var plist: Array[Dictionary] = _load_station_playlist(st_id)
		if not plist.is_empty():
			_radio_playlists[st_id] = plist
			_radio_streams[st_id] = plist[0]["stream"] as AudioStream
	var mp3_list: Array[Dictionary] = _scan_user_mp3_playlist()
	if not mp3_list.is_empty():
		_radio_playlists["mp3_player"] = mp3_list
		_radio_streams["mp3_player"] = mp3_list[0]["stream"] as AudioStream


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


func _get_police_scanner_clip(token: String) -> AudioStream:
	if token == "":
		return null
	if _police_scanner_clips.has(token):
		return _police_scanner_clips[token] as AudioStream
	var st: AudioStream = _load_vc_ogg("police_radio/" + token + ".ogg", false)
	if st != null:
		_police_scanner_clips[token] = st
	return st


func _resolve_scanner_district_token(pos: Vector3, district_name: String) -> String:
	var dn: String = district_name.to_lower()
	if "海洋海滩" in district_name or "ocean" in dn:
		return "loc_ocean_beach"
	if "华盛顿" in district_name or "washington" in dn:
		return "loc_washington_beach"
	if "罪恶角" in district_name or "vice point" in dn:
		return "loc_vice_point"
	if "海星岛" in district_name or "starfish" in dn:
		return "loc_starfish_island"
	if "明虾岛" in district_name or "prawn" in dn:
		return "loc_prawn_island"
	if "绿叶球场" in district_name or "高尔夫" in district_name or "leaf" in dn:
		return "loc_leaf_links"
	if "市中心" in district_name or "downtown" in dn:
		return "loc_downtown"
	if "小海地" in district_name or "haiti" in dn:
		return "loc_little_haiti"
	if "小哈瓦那" in district_name or "havana" in dn:
		return "loc_little_havana"
	if "机场" in district_name or "escobar" in dn:
		return "loc_escobar"
	if "海港" in district_name or "港区" in district_name or "viceport" in dn:
		return "loc_viceport"
	# XZ 几何分区：优先消费 navig.zon 真实街区包围盒
	var nz_d: Dictionary = GameState.resolve_navig_zone(pos)
	if not nz_d.is_empty():
		var rz: String = String(nz_d.get("radio", ""))
		if rz != "":
			return rz
	if pos.x > -180.0:
		if pos.z > 650.0:
			return "loc_ocean_beach"
		elif pos.z > -100.0:
			return "loc_washington_beach"
		else:
			return "loc_vice_point"
	elif pos.x > -640.0 and pos.z > -620.0 and pos.z < 520.0:
		return "loc_starfish_island" if pos.z > -120.0 else "loc_leaf_links"
	else:
		if pos.z < -420.0:
			return "loc_downtown"
		elif pos.z < 260.0:
			return "loc_little_haiti"
		elif pos.x < -1180.0:
			return "loc_escobar"
		elif pos.z > 980.0:
			return "loc_viceport"
		return "loc_little_havana"


func _resolve_scanner_color_token(col: Color) -> Array[String]:
	var v: float = maxf(col.r, maxf(col.g, col.b))
	var mn: float = minf(col.r, minf(col.g, col.b))
	var sat: float = (v - mn) / maxf(0.001, v)
	if v < 0.18:
		return ["col_black"]
	if sat < 0.16:
		if v > 0.80:
			return ["col_white"]
		elif v > 0.56:
			return ["col_silver"]
		return ["col_grey"]
	var h: float = col.h
	var prefix: String = ""
	if v > 0.88 and sat > 0.72:
		prefix = "bright"
	elif v < 0.42:
		prefix = "dark"
	var base_c: String = "col_red"
	if h < 0.055 or h >= 0.93:
		base_c = "col_red"
	elif h < 0.11:
		base_c = "col_orange"
	elif h < 0.19:
		base_c = "col_yellow"
	elif h < 0.44:
		base_c = "col_green"
	elif h < 0.71:
		base_c = "col_blue"
	else:
		base_c = "col_purple"
	if prefix != "":
		return [prefix, base_c]
	return [base_c]


func _resolve_scanner_vehicle_token(vtype: String, domain: String, is_bike: bool) -> String:
	if domain == "water":
		if vtype in ["squalo", "speeder", "jetmax", "predator", "tropic"]:
			return "veh_speedboat"
		if vtype in ["dinghy", "coastguard"]:
			return "veh_dinghy"
		return "veh_boat"
	if domain == "air":
		return "veh_plane" if vtype in ["skimmer", "rc_baron"] else "veh_heli"
	if is_bike:
		return "veh_moped" if vtype in ["faggio", "pizza_boy"] else "veh_motorbike"
	match vtype:
		"infernus", "cheetah", "vice_cheetah", "banshee", "comet", "stinger", "phoenix", "deluxo", "sabre_turbo", "hotring", "hotring_a", "hotring_b":
			return "veh_sports_car"
		"taxi", "cabbie", "kaufman_cab", "zebra":
			return "veh_taxi"
		"police", "fbi_washington":
			return "veh_police_car"
		"enforcer", "swat_van":
			return "veh_swat_van"
		"ambulance":
			return "veh_ambulance"
		"fire_truck":
			return "veh_firetruck"
		"rhino_tank":
			return "veh_tank"
		"caddy":
			return "veh_golf_cart"
		"mr_whoopee":
			return "veh_ice_cream"
		"stretch", "love_fist":
			return "veh_stretch"
		"romero":
			return "veh_hearse"
		"bus":
			return "veh_bus"
		"coach":
			return "veh_coach"
		"trashmaster":
			return "veh_garbage"
		"linerunner", "packer", "flatbed", "barracks_ol":
			return "veh_rig"
		"mule", "yankee", "benson", "boxville", "securicar":
			return "veh_truck"
		"pony", "rumpo", "burrito", "gang_burrito", "top_fun", "moonbeam", "spand_express":
			return "veh_van"
		"bobcat", "walton":
			return "veh_pickup"
		"bf_injection", "bandito":
			return "veh_buggy"
		"sandking", "rancher", "fbi_rancher", "landstalker", "mesa_grande", "patriot":
			return "veh_off_road"
		"voodoo", "cuban_hermes", "hermes":
			return "veh_lo_rider"
		"perennial", "regina":
			return "veh_station_wagon"
		"sabre", "virgo", "esperanto", "idaho", "stallion", "manana", "blista_compact", "bloodring", "bloodring_b":
			return "veh_two_door"
		_:
			return "veh_sedan"


func trigger_police_dispatch_for_player(force_now: bool = false) -> Array[String]:
	if not _banks_ready:
		ensure_banks_ready()
	if not force_now and (_police_scanner_player == null or _police_scanner_player.playing or not _police_scanner_queue.is_empty()):
		return []
	if not force_now and ((_story_player != null and _story_player.playing) or GameState.cutscene_active):
		return []
	var pl_n: Node3D = GameState.player as Node3D
	var ppos: Vector3 = pl_n.global_position if (pl_n != null and is_instance_valid(pl_n)) else Vector3.ZERO
	var openers: Array[String] = ["weve_got", "respond_to", "theres"]
	var crime_idx: int = clampi(1 + (absi(int(round(ppos.x * 3.0 + ppos.z))) + police_dispatch_count) % 12, 1, 12)
	var dist_tok: String = _resolve_scanner_district_token(ppos, String(GameState.current_district))

	var tokens: Array[String] = [
		"crackle",
		openers[police_dispatch_count % openers.size()],
		"a_10",
		"crime_" + str(crime_idx),
		"in_prep",
		dist_tok,
		"suspect",
		"last_seen",
	]
	var cv: Node = pl_n.get("current_vehicle") as Node if (pl_n != null and is_instance_valid(pl_n)) else null
	if cv != null and is_instance_valid(cv):
		tokens.append("in_a")
		var bcol_v: Variant = cv.get("paint_color")
		var bcol: Color = bcol_v as Color if bcol_v is Color else Color(0.85, 0.85, 0.88)
		for c_tok: String in _resolve_scanner_color_token(bcol):
			tokens.append(c_tok)
		tokens.append(_resolve_scanner_vehicle_token(
			String(cv.get("vehicle_type")),
			String(cv.get("domain")),
			bool(cv.call("is_motorcycle")) if cv.has_method("is_motorcycle") else false
		))
	else:
		tokens.append("on_foot")
	tokens.append("end_beep")

	var valid_tokens: Array[String] = []
	for tk: String in tokens:
		if _get_police_scanner_clip(tk) != null:
			valid_tokens.append(tk)
	if valid_tokens.size() < 4:
		return []
	police_dispatch_count += 1
	last_police_dispatch_tokens = valid_tokens.duplicate()
	_police_scanner_queue = valid_tokens
	_police_scanner_gap_cd = 0.0
	_police_scanner_cd = randf_range(12.5, 19.5)
	return last_police_dispatch_tokens


func _update_police_scanner(delta: float) -> void:
	if _police_scanner_player == null or not _banks_ready:
		return
	if _gameplay_audio_paused or GameState.frontend_active or GameState.pause_menu_open or GameState.cutscene_active:
		return
	var w_now: int = int(GameState.wanted_level)
	if w_now > _last_scanner_wanted and w_now >= 1:
		_last_scanner_wanted = w_now
		_police_scanner_cd = minf(_police_scanner_cd, 0.65)
	elif w_now < _last_scanner_wanted:
		_last_scanner_wanted = w_now
		if w_now == 0:
			_police_scanner_queue.clear()

	if not _police_scanner_queue.is_empty():
		if (_story_player != null and _story_player.playing) or muted or dialogue_volume <= 0.005:
			_police_scanner_queue.clear()
			if _police_scanner_player.playing:
				_police_scanner_player.stop()
			return
		if not _police_scanner_player.playing:
			if _police_scanner_gap_cd > 0.0:
				_police_scanner_gap_cd -= delta
				return
			var next_tk: String = _police_scanner_queue.pop_front()
			var st_c: AudioStream = _get_police_scanner_clip(next_tk)
			if st_c != null:
				_police_scanner_player.stream = st_c
				_police_scanner_player.volume_db = (-6.2 if next_tk != "crackle" else -8.5) + _vol_offset_db(dialogue_volume)
				_police_scanner_player.pitch_scale = 1.0
				_police_scanner_player.play()
				_police_scanner_gap_cd = 0.025 if next_tk != "in_prep" else 0.015
		return

	if w_now >= 1 and not muted and dialogue_volume > 0.005 and (_story_player == null or not _story_player.playing):
		_police_scanner_cd -= delta
		if _police_scanner_cd <= 0.0:
			trigger_police_dispatch_for_player(false)

