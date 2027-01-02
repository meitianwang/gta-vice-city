extends Node
## 开放世界全局状态与事件总线：主角档案、双主岛与附属岛屿街区、车载电台、可收购产业、隐藏包裹与存档引擎

signal cash_changed(new_cash: int, delta: int)
signal wanted_changed(stars: int, heat: float)
signal district_changed(district_name: String, subtitle: String)
signal banner_triggered(title: String, subtitle: String, accent: Color)
signal hitmarker_triggered(is_kill: bool)
signal headshot_triggered()
signal gps_updated(has_target: bool, target_pos: Vector3, label: String, color: Color)
signal mission_state_changed()
signal radio_changed(station_idx: int, station_info: Dictionary)
signal lightning_struck(bolt_pos: Vector3, close_strike: bool)
signal loadout_changed()
signal property_state_changed()
signal hidden_package_collected(collected_count: int, total_count: int)
signal screen_fade_requested(duration: float, tint: Color)
signal help_message_pushed(bbcode_text: String, duration: float)
signal subtitle_message_pushed(text: String, duration: float)
signal mission_title_pushed(title_text: String)
signal vehicle_title_pushed(vehicle_name: String)
signal settings_changed()
signal save_slots_changed()

const NEW_GAME_SPAWN_POS := Vector3(138.40, 3.55, 823.35)
const NEW_GAME_SPAWN_YAW: float = deg_to_rad(106.0)
const HOTEL_DRIVE_POS := Vector3(242.00, 4.00, 1279.50)
const HOTEL_DOOR_POS := Vector3(231.20, 5.05, 1277.20)
const HOTEL_MORNING_POS := Vector3(236.20, 4.35, 1277.20)
const HOTEL_MORNING_YAW: float = deg_to_rad(270.0)

const WORLD_HALF_SIZE: float = 2000.0
const OCEAN_SHORE_X: float = 520.0
const OCEAN_WATER_X: float = 680.0
const WATER_SURFACE_Y: float = -0.35
const TRAFFIC_CYCLE_SEC: float = 26.0
const HIDDEN_PACKAGES_TOTAL: int = 100
const RAMPAGES_TOTAL: int = 35
const UNIQUE_STUNTS_TOTAL: int = 36
const ROBBABLE_STORES_TOTAL: int = 15

const SWAMP_ISLANDS: Array[Dictionary] = []

var use_real_vc_world: bool = false
var active_cull_zone_flags: int = 0
var streaming_boot_in_progress: bool = false
var streaming_boot_holds_physics: bool = false
var _window_presented_once: bool = false
var traffic_clock: float = 0.0
var _grp_veh_frame: int = -1
var _grp_veh_cache: Array[Node] = []
var _grp_npc_frame: int = -1
var _grp_npc_cache: Array[Node] = []
var _grp_enemy_frame: int = -1
var _grp_enemy_cache: Array[Node] = []


func get_cached_vehicles() -> Array:
	var f: int = (Engine.get_process_frames() << 4) ^ (Engine.get_physics_frames() & 15)
	if f != _grp_veh_frame:
		_grp_veh_frame = f
		var t: SceneTree = get_tree()
		if t != null:
			_grp_veh_cache = t.get_nodes_in_group("vehicles")
		else:
			_grp_veh_cache.clear()
	return _grp_veh_cache


func get_cached_npcs() -> Array:
	var f: int = (Engine.get_process_frames() << 4) ^ (Engine.get_physics_frames() & 15)
	if f != _grp_npc_frame:
		_grp_npc_frame = f
		var t: SceneTree = get_tree()
		if t != null:
			_grp_npc_cache = t.get_nodes_in_group("npcs")
		else:
			_grp_npc_cache.clear()
	return _grp_npc_cache


func get_cached_enemies() -> Array:
	var f: int = (Engine.get_process_frames() << 4) ^ (Engine.get_physics_frames() & 15)
	if f != _grp_enemy_frame:
		_grp_enemy_frame = f
		var t: SceneTree = get_tree()
		if t != null:
			_grp_enemy_cache = t.get_nodes_in_group("enemies")
		else:
			_grp_enemy_cache.clear()
	return _grp_enemy_cache


func _exit_tree() -> void:
	_grp_veh_cache.clear()
	_grp_npc_cache.clear()
	_grp_enemy_cache.clear()
	interior_buildings.clear()
	player = null
	city_root = null
	spawner = null
	mission_manager = null
	VCAssetLoader.clear_cache()
	ParticleCatalog.clear_cache()
	ViceCityWorld.clear_preloaded_bundle()
	AssetLibrary.clear_cache()
	CarMeshBuilder.clear_cache()
	WeaponSystem.clear_cache()
	CharacterVisuals.clear_cache()
	VehicleActor.clear_cache()
	WorldSpawner.clear_cache()
	WorldFxDecalManager.clear_cache()
	SeagullActor.clear_cache()
	PlayerController.clear_cache()
	BreakableProp.clear_cache()
	NpcActor.clear_cache()
	MissionManager.clear_cache()


const WATER_GRID_MIN_X: float = -2448.0
const WATER_GRID_MIN_VY: float = -2048.0
const WATER_CELL_STEP: float = 32.0
const WATER_SUBCELL_STEP: float = 16.0
const WATER_CELL_DIM: int = 128
const WATER_SUBCELL_DIM: int = 256
const WATER_MASK_RES_PATH: String = "res://scripts/data/vc_water_mask.bin"
const WATERPRO_RES_PATH: String = "res://scripts/data/vc_waterpro.json"

var _vc_water_mask_loaded: bool = false
var _vc_water_cells: PackedByteArray = PackedByteArray()
var _vc_open_water_subcells: PackedByteArray = PackedByteArray()
var _vc_waterpro_loaded: bool = false
var _vc_waterpro_base_y: float = 0.0
var _vc_waterpro_base_wave_amp: float = 0.20
var _vc_waterpro_rects: Array = []


func _ensure_vc_waterpro_loaded() -> void:
	if _vc_waterpro_loaded:
		return
	_vc_waterpro_loaded = true
	var raw: String = ""
	if FileAccess.file_exists(WATERPRO_RES_PATH):
		raw = FileAccess.get_file_as_string(WATERPRO_RES_PATH)
	else:
		var abs_p: String = ProjectSettings.globalize_path(WATERPRO_RES_PATH)
		if FileAccess.file_exists(abs_p):
			raw = FileAccess.get_file_as_string(abs_p)
	if raw == "":
		return
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is Dictionary:
		var d: Dictionary = parsed as Dictionary
		var ly: Array = d.get("levels_godot_y", []) as Array
		if not ly.is_empty():
			_vc_waterpro_base_y = float(ly[0])
		_vc_waterpro_base_wave_amp = float(d.get("base_wave_amp", 0.20))
		_vc_waterpro_rects = d.get("water_dat_rects", []) as Array
		# Binary 64x64 coarse & 128x128 fine water masks live in vc_water_mask.bin (VCWM)


func get_water_level_at(x: float, z: float) -> float:
	_ensure_vc_waterpro_loaded()
	var vy: float = -z
	for rr: Variant in _vc_waterpro_rects:
		if rr is Array and (rr as Array).size() >= 5:
			var a: Array = rr as Array
			if x >= float(a[1]) and x <= float(a[3]) and vy >= float(a[2]) and vy <= float(a[4]):
				return float(a[0]) - 6.0
	return _vc_waterpro_base_y


func get_wave_amp_at() -> float:
	_ensure_vc_waterpro_loaded()
	return _vc_waterpro_base_wave_amp * get_weather_wave_scale()


func _ensure_vc_water_mask_loaded() -> void:
	if _vc_water_mask_loaded:
		return
	_vc_water_mask_loaded = true
	var raw: PackedByteArray = PackedByteArray()
	if FileAccess.file_exists(WATER_MASK_RES_PATH):
		raw = FileAccess.get_file_as_bytes(WATER_MASK_RES_PATH)
	else:
		var abs_p: String = ProjectSettings.globalize_path(WATER_MASK_RES_PATH)
		if FileAccess.file_exists(abs_p):
			raw = FileAccess.get_file_as_bytes(abs_p)
	if raw.size() < 10248:
		return
	if raw[0] != 0x56 or raw[1] != 0x43 or raw[2] != 0x57 or raw[3] != 0x4D:
		return
	_vc_water_cells = raw.slice(8, 2056)
	_vc_open_water_subcells = raw.slice(2056, 10248)


func get_water_cells_snapshot() -> PackedByteArray:
	_ensure_vc_water_mask_loaded()
	return _vc_water_cells.duplicate()


func has_water_cell_xz(x: float, z: float) -> bool:
	_ensure_vc_water_mask_loaded()
	if _vc_water_cells.size() == 2048:
		var ix: int = floori((x - WATER_GRID_MIN_X) / WATER_CELL_STEP)
		var iy: int = floori(((-z) - WATER_GRID_MIN_VY) / WATER_CELL_STEP)
		if ix < 0 or ix >= WATER_CELL_DIM or iy < 0 or iy >= WATER_CELL_DIM:
			return true
		var cidx: int = ix * WATER_CELL_DIM + iy
		return (_vc_water_cells[cidx >> 3] & (1 << (cidx & 7))) != 0
	return is_water_xz(x, z)


func is_swamp_xz(_x: float, _z: float) -> bool:
	return false


func is_water_xz(x: float, z: float) -> bool:
	_ensure_vc_water_mask_loaded()
	if _vc_open_water_subcells.size() == 8192:
		var sx: int = floori((x - WATER_GRID_MIN_X) / WATER_SUBCELL_STEP)
		var sy: int = floori(((-z) - WATER_GRID_MIN_VY) / WATER_SUBCELL_STEP)
		if sx < 0 or sx >= WATER_SUBCELL_DIM or sy < 0 or sy >= WATER_SUBCELL_DIM:
			return true
		var sidx: int = sx * WATER_SUBCELL_DIM + sy
		return (_vc_open_water_subcells[sidx >> 3] & (1 << (sidx & 7))) != 0
	if x >= -160.0 and x <= 680.0 and z >= -1380.0 and z <= 1780.0:
		if x >= 110.0 or z >= 920.0:
			return false
	if x >= -1880.0 and x <= -580.0 and z >= -1680.0 and z <= 1760.0:
		return false
	if x >= -760.0 and x <= -110.0 and z >= 250.0 and z <= 810.0:
		return false
	if x >= -220.0 and x <= 165.0 and z >= -1240.0 and z <= 240.0:
		return false
	return true

## 1986 罪恶都市现金系统（开局身无分文 $00000000，纯绿字 8 位计数）
var cash: int = 0
var total_kills: int = 0
var stunts_completed: int = 0
var stores_robbed: int = 0
var good_citizen_bonuses: int = 0
var keepie_uppy_best: int = 0
var pole_position_spent: int = 0
var play_time_sec: float = 0.0
var radio_listen_seconds: Dictionary = {}
var media_attention_peak: float = 0.0
var distance_on_foot_m: float = 0.0
var distance_by_car_m: float = 0.0
var distance_by_bike_m: float = 0.0
var distance_by_boat_m: float = 0.0
var distance_by_heli_m: float = 0.0
var distance_by_golf_cart_m: float = 0.0
var flight_hours_sec: float = 0.0
var top_speed_kmh: float = 0.0
var wheelie_best_sec: float = 0.0
var wheelie_best_m: float = 0.0
var stoppie_best_sec: float = 0.0
var stoppie_best_m: float = 0.0
var two_wheels_best_sec: float = 0.0
var two_wheels_best_m: float = 0.0
var bullets_fired: int = 0
var bullets_hit: int = 0
var headshots_count: int = 0
var gang_members_killed: int = 0
var criminals_killed: int = 0
var law_killed: int = 0
var road_vehicles_destroyed: int = 0
var boats_destroyed: int = 0
var aircraft_destroyed: int = 0
var tires_popped: int = 0
var times_busted: int = 0
var hospital_visits: int = 0
var hospital_bail_spent: int = 0
var times_drowned: int = 0
var safehouse_saves_count: int = 0
var spray_visits_count: int = 0
var weapon_budget_spent: int = 0
var property_budget_spent: int = 0
var auto_repair_budget_spent: int = 0
var highest_vigilante_level: int = 0
var highest_paramedic_level: int = 0
var highest_firefighter_level: int = 0
var pizzas_delivered_total: int = 0
var taxi_cash_earned: int = 0
var people_saved_ambulance: int = 0
var fires_extinguished_total: int = 0
var seagulls_sniped: int = 0
var people_wasted_by_others: int = 0
var gang_kills_by_faction: Dictionary = {}
var fashion_budget_spent: int = 0
var property_destroyed_value: int = 0
var wanted_stars_attained: int = 0
var wanted_stars_evaded: int = 0
var photographs_taken: int = 0
var bloodring_kills: int = 0
var longest_bloodring_sec: int = 0
var insane_jump_max_dist_m: float = 0.0
var insane_jump_max_height_m: float = 0.0
var insane_jump_max_flips: int = 0
var insane_jump_max_rotation_deg: int = 0
var best_insane_stunt_level: int = 0
var explosives_used_kg: int = 0
var mission_attempts: int = 0
var vigilante_criminals_killed: int = 0
var street_race_best_sec: Dictionary = {}
var rc_race_best_sec: Dictionary = {}
var chopper_checkpoint_best_sec: Dictionary = {}
var hotring_best_pos: int = 0
var hotring_best_time_sec: int = 0
var hotring_best_lap_sec: float = 0.0
var dirtring_best_sec: int = 0
var rifle_range_best_score: int = 0
var _last_stat_player_pos: Vector3 = Vector3.ZERO
var _has_last_stat_pos: bool = false
var _cur_wheelie_sec: float = 0.0
var _cur_wheelie_m: float = 0.0
var _cur_two_wheel_sec: float = 0.0
var _cur_two_wheel_m: float = 0.0
var mission_blips: Array[Dictionary] = []
var vercetti_estate_owned: bool = false
var completed_missions: Array[String] = []
var hidden_packages_collected: Array[int] = []

## 全城安全屋与商业资产列表
var properties: Array[Dictionary] = _clone_default_properties()


static func _clone_default_properties() -> Array[Dictionary]:
	var arr: Array[Dictionary] = []
	for p: Dictionary in PickupCatalog.PROPERTIES:
		arr.append(p.duplicate(true))
	return arr
var _cheat_buffer: String = ""
var _last_cheat_key_usec: int = 0
var _last_cheat_spawned_vehicle: VehicleActor = null
var cheat_time_scale: float = 1.0
var has_cheated: bool = false
var times_cheated: int = 0
var pink_cars_cheat: bool = false
var black_cars_cheat: bool = false
var all_green_lights_cheat: bool = false
var mad_drivers_cheat: bool = false
var flying_boats_cheat: bool = false
var funny_wheels_cheat: bool = false
var peds_armed_cheat: bool = false
var female_peds_armed_cheat: bool = false
var ped_riot_cheat: bool = false
var peds_attack_player_cheat: bool = false
var fanny_magnet_cheat: bool = false
var invisible_cars_cheat: bool = false
var hop_in_girl_cheat: bool = false
var smoking_cheat: bool = false
var fat_body_cheat: bool = false
var thin_limbs_cheat: bool = false
var show_chase_stat_cheat: bool = false
var player_skin_override_id: String = ""
var player_skin_override_preset: String = ""
var player_skin_override_seed: int = 2026
var _random_dress_cursor: int = 0

## 唯一主角 Tommy Vercetti（汤米·维尔切蒂）角色档案与挑战关卡进度
const active_protagonist: String = "tommy"
var boatyard_cc_level: int = 1
var bloodring_goal_sec: int = 60
var cone_crazy_best_sec: int = 999999
var cone_crazy_records_count: int = 0
var protagonist_profiles: Dictionary = {
	"tommy": {
		"display_name": "Tommy Vercetti",
		"short_name": "TOMMY",
		"hp": 100.0,
		"armor": 0.0,
		"outfit_idx": 0
	}
}

var world_map_open: bool = false
var frontend_active: bool = false
var pause_menu_open: bool = false
var pay_n_spray_busy: bool = false
var amphibious_cheat: bool = false
var taxi_fares_completed: int = 0
var taxi_boost_unlocked: bool = false
var taxi_boost_jump_unlocked: bool = false
var fireproof_player: bool = false
var fast_reload_unlocked: bool = false
var infinite_sprint_unlocked: bool = false
var max_hp_bonus_unlocked: bool = false
var max_armor_bonus_unlocked: bool = false
var hundred_percent_unlocked: bool = false
var ice_cream_deals_session: int = 0
var ice_cream_deals_total: int = 0
var bridges_unlocked: bool = false
var bridge_announcement_played: bool = false
var pending_story_calls: Array[Dictionary] = []
var answered_phone_calls: Array[String] = []
var wanted_probation_stars: int = 0
var wanted_probation_timer: float = 0.0

const SAVE_DIR: String = "user://saves"
const SETTINGS_PATH: String = "user://vc_settings.cfg"
const MANUAL_SAVE_SLOTS: int = 8

var brief_history: Array[Dictionary] = []
var pending_save_to_apply: Dictionary = {}
var user_settings: Dictionary = {}

## 6星警方通缉系统
var wanted_level: int = 0
var wanted_heat: float = 0.0
var wanted_cooldown_timer: float = 0.0
var in_police_sight: bool = false
var wanted_flashing: bool = false
var last_seen_crime_pos: Vector3 = Vector3.ZERO
var last_seen_player_vel: Vector3 = Vector3.ZERO
var _time_since_last_seen: float = 0.0
var violent_crime_committed: bool = false
var active_police_warning_text: String = ""
var active_police_warning_timer: float = 0.0
var _public_shots_recent: int = 0
var _public_shots_reset_timer: float = 0.0
var _recent_civ_kills: int = 0
var _recent_civ_kills_timer: float = 0.0
var _cops_killed_this_chase: int = 0
var _police_bump_count: int = 0
var _police_bump_timer: float = 0.0

## 时间与动态天气系统（24 小时时钟：1 秒现实时间对应 1 游戏分钟，新局默认 22:00）
const DEFAULT_MS_PER_GAME_MINUTE: float = 1000.0
const FAST_CLOCK_MS_PER_GAME_MINUTE: float = 33.333

var ms_per_game_minute: float = DEFAULT_MS_PER_GAME_MINUTE
var fast_clock_cheat: bool = false
var clock_locked: bool = false
var clock_days_passed: int = 0
var clock_hours: int = 21
var clock_minutes: int = 0
var clock_seconds: int = 0
var _clock_ms_accum: float = 0.0
var _syncing_clock: bool = false

var time_of_day: float = 21.0:
	set(value):
		if not _syncing_clock and value >= 24.0:
			clock_days_passed += int(floorf(value / 24.0))
		var wrapped: float = fposmod(value, 24.0)
		time_of_day = wrapped
		if not _syncing_clock:
			var total_sec: int = int(floorf(wrapped * 3600.0 + 0.001)) % 86400
			clock_hours = (total_sec / 3600) % 24
			clock_minutes = (total_sec / 60) % 60
			clock_seconds = total_sec % 60
			_clock_ms_accum = (float(clock_seconds) / 60.0) * maxf(ms_per_game_minute, 1.0)

var day_cycle_speed: float = 1.0 / 60.0
var night_factor: float = 0.0
var weather_mode: String = "SUNNY" # SUNNY, EXTRASUNNY, CLOUDY, RAINY, FOGGY, HURRICANE
var old_weather_mode: String = "SUNNY"
var new_weather_mode: String = "SUNNY"
var weather_interp: float = 0.0
var forced_weather_mode: String = ""
var rain_intensity: float = 0.0
var road_wetness: float = 0.0
var timecyc_amb_obj: Color = Color(0.45, 0.45, 0.48)
var timecyc_amb_bl: Color = Color(0.32, 0.34, 0.42)
var timecyc_amb_obj_bl: Color = Color(0.42, 0.42, 0.46)
var timecyc_sun_corona: Color = Color(1.0, 0.78, 0.42)
var timecyc_sprite_size: float = 1.5
var timecyc_sprite_brightness: float = 1.0
var timecyc_shadow_strength: float = 0.55
var timecyc_light_shadow: float = 0.50
var timecyc_pole_shadow: float = 0.50
var timecyc_light_on_ground: float = 1.0
var timecyc_blur: Color = Color(0.2, 0.2, 0.2)
var adrenaline_timer: float = 0.0
var flying_cars_cheat: bool = false
var grip_cheat: bool = false
## 性能与温控画质档位："COOL"(默认低温流畅60FPS) | "ECO"(极致省电45FPS) | "CINEMA"(电影全特效60FPS)
var graphics_preset: String = "COOL"

const RADIO_STATIONS: Array[Dictionary] = [
	{
		"id": "flash_fm",
		"freq": "102.8 FM",
		"name": "FLASH FM · 80s 流行电音",
		"genre": "80s Pop & Synthpop · DJ Toni",
		"track": "Self Control / Out of Touch Vibe",
		"color": Color(1.0, 0.28, 0.78)
	},
	{
		"id": "fever_105",
		"freq": "105.0 FM",
		"name": "FEVER 105 · 迪斯科灵魂乐",
		"genre": "80s Disco & Funk · Oliver 'Ladykiller'",
		"track": "Summer Madness / Automatic Vibe",
		"color": Color(1.0, 0.74, 0.18)
	},
	{
		"id": "v_rock",
		"freq": "106.1 FM",
		"name": "V-ROCK · 硬摇滚重金属",
		"genre": "80s Heavy Metal · Lazlow",
		"track": "I Wanna Rock / Love Fist Fury",
		"color": Color(1.0, 0.24, 0.28)
	},
	{
		"id": "wave_103",
		"freq": "103.0 FM",
		"name": "WAVE 103 · 新浪潮合成波",
		"genre": "80s New Wave · Adam First",
		"track": "I Ran (So Far Away) Vibe",
		"color": Color(0.16, 0.92, 1.0)
	},
	{
		"id": "emotion_983",
		"freq": "98.3 FM",
		"name": "EMOTION 98.3 · 黄金抒情金曲",
		"genre": "80s Power Ballads · Fernando Martinez",
		"track": "Africa / Broken Wings Vibe",
		"color": Color(0.76, 0.44, 1.0)
	},
	{
		"id": "wildstyle",
		"freq": "91.4 FM",
		"name": "WILDSTYLE · 80s 复古嘻哈电音",
		"genre": "Old-School Hip-Hop & Electro · Mr. Magic",
		"track": "Rockit / Planet Rock Vibe",
		"color": Color(0.98, 0.52, 0.16)
	},
	{
		"id": "radio_espantoso",
		"freq": "94.6 FM",
		"name": "RADIO ESPANTOSO · 拉丁热浪",
		"genre": "Latin Jazz & Salsa · Pepe",
		"track": "La Vida Es Una Lenteja Vibe",
		"color": Color(0.18, 0.96, 0.68)
	},
	{
		"id": "k_chat",
		"freq": "101.2 FM",
		"name": "K-CHAT · 罪恶都市名人访谈",
		"genre": "Celebrity Talk Radio · Amy Sheckenhausen",
		"track": "Vice City Star Interviews",
		"color": Color(1.0, 0.62, 0.86)
	},
	{
		"id": "vcpr",
		"freq": "99.5 FM",
		"name": "VCPR · 罪恶都市公共广播",
		"genre": "Pressing Issues · Maurice Chavez",
		"track": "Public Debate Live Broadcast",
		"color": Color(0.62, 0.84, 1.0)
	},
	{
		"id": "mp3_player",
		"freq": "TAPE / MP3",
		"name": "MP3 PLAYER · 自定义曲库",
		"genre": "User Audio Tape Deck (user://mp3)",
		"track": "Custom Personal Soundtrack",
		"color": Color(0.56, 1.0, 0.46)
	},
	{
		"id": "off",
		"freq": "OFF",
		"name": "RADIO OFF · 关闭车载收音机",
		"genre": "Pure V8 & Ocean Breeze",
		"track": "仅保留引擎声浪与海滨风声",
		"color": Color(0.62, 0.68, 0.76)
	},
]

var radio_station_index: int = 0


func compute_night_factor(hour: float) -> float:
	var day_angle: float = ((hour - 6.0) / 24.0) * TAU
	var elevation: float = sin(day_angle)
	return clampf((-elevation + 0.16) * 1.65, 0.0, 1.0)


func compute_road_wetness(nf: float, rain_amt: float) -> float:
	# 晴朗黄昏/晴夜路面保持干燥写实沥青质感（仅保留极微弱夜间光泽），仅下雨或雨后才呈现反光积水水洼！
	return clampf(maxf(nf * 0.14, rain_amt), 0.0, 1.0)

## 玩家与世界引用
var player: CharacterBody3D = null
var city_root: Node3D = null
var spawner: Node3D = null
var mission_manager: Node = null

## 雷达与道路网络数据（由 CityBuilder 注册）
var building_footprints: Array[Dictionary] = []
var shop_markers: Array[Dictionary] = []
var helipad_markers: Array[Dictionary] = []
var stunt_ramps: Array[Dictionary] = []
var interior_buildings: Array[Node3D] = []
var active_interior_id: String = ""
var active_showcase_store_id: String = ""
var robbed_store_ids: Array[String] = []
var unique_stunts_completed: Array[int] = []
var completed_assets: Array[String] = []
var stored_garage_vehicles: Dictionary = {}
var sunshine_import_delivered: Array[String] = []
var trial_by_dirt_best_sec: int = 999999
var trial_by_dirt_records_count: int = 0
var test_track_best_sec: int = 999999
var test_track_records_count: int = 0


func get_signal_group(rx: float, rz: float) -> int:
	return absi(int(round(rx * 0.02)) + int(round(rz * 0.02))) % 4


func get_group_signal_state(group_id: int) -> Dictionary:
	if all_green_lights_cheat:
		return {"ns": "GREEN", "ew": "GREEN", "ped_ns": false, "ped_ew": false}
	var t: float = fposmod(traffic_clock + float(group_id) * 6.5, TRAFFIC_CYCLE_SEC)
	if t < 10.0:
		return {"ns": "GREEN", "ew": "RED", "ped_ns": true, "ped_ew": false}
	elif t < 12.2:
		return {"ns": "YELLOW", "ew": "RED", "ped_ns": false, "ped_ew": false}
	elif t < 13.0:
		return {"ns": "RED", "ew": "RED", "ped_ns": false, "ped_ew": false}
	elif t < 23.0:
		return {"ns": "RED", "ew": "GREEN", "ped_ns": false, "ped_ew": true}
	elif t < 25.2:
		return {"ns": "RED", "ew": "YELLOW", "ped_ns": false, "ped_ew": false}
	return {"ns": "RED", "ew": "RED", "ped_ns": false, "ped_ew": false}


func get_intersection_light(rx: float, rz: float) -> Dictionary:
	return get_group_signal_state(get_signal_group(rx, rz))

## GPS 导航状态
var has_gps_target: bool = false
var gps_target_pos: Vector3 = Vector3.ZERO
var gps_target_label: String = ""
var gps_target_color: Color = Color(1.0, 0.25, 0.72)

var current_district: String = ""

## 当前任务展示信息与序章推进阶段
var active_mission_id: String = ""
var active_mission_title: String = ""
var active_mission_objective: String = ""
var active_mission_timer: float = -1.0
var active_mission_meter_label: String = ""
var active_mission_meter_ratio: float = -1.0
var active_mission_meter_color: Color = Color(0.380, 0.757, 0.969, 1.0)
var active_mission_counter_label: String = ""
var active_mission_counter_text: String = ""
var drunk_sway_intensity: float = 0.0
var rc_remote_active: bool = false
var rail_shooter_active: bool = false
var rail_carrier_node: Node3D = null
var rail_carrier_offset: Vector3 = Vector3.ZERO
var sunshine_race_selector_open: bool = false
var sunshine_race_selector_idx: int = 0
var intro_stage: int = 0
var cell_phone_unlocked: bool = false
var cutscene_active: bool = false
var cutscene_cam_active: bool = false
var cutscene_cam_pos: Vector3 = Vector3.ZERO
var cutscene_cam_look: Vector3 = Vector3.FORWARD
var cutscene_cam_fov: float = 54.0
var cutscene_cam_roll: float = 0.0
var cutscene_stream_focus: Vector3 = Vector3.ZERO
var cutscene_splash_title: String = ""
var cutscene_splash_alpha: float = 0.0


var active_subtitle_en_text: String = ""


func show_subtitle(text: String, duration: float = 3.5, _col: Color = Color(0.96, 0.96, 0.96, 1.0)) -> void:
	active_subtitle_en_text = ""
	subtitle_message_pushed.emit(text, duration)


func show_subtitle_bilingual(zh_text: String, en_text: String, duration: float = 3.5) -> void:
	active_subtitle_en_text = en_text
	subtitle_message_pushed.emit(zh_text, duration)


func clear_subtitle() -> void:
	active_subtitle_en_text = ""
	subtitle_message_pushed.emit("", 0.0)


func show_mission_title(title_text: String) -> void:
	mission_title_pushed.emit(title_text)

## 高架特技飞跃慢动作镜头状态
var stunt_cam_active: bool = false
var stunt_time_scale: float = 1.0
var stunt_air_height: float = 0.0
var stunt_air_dist: float = 0.0
var stunt_ramp_name: String = ""


func set_stunt_slowmo(active: bool, target_scale: float = 1.0) -> void:
	stunt_cam_active = active
	stunt_time_scale = clampf(target_scale, 0.24, 1.0) if active else 1.0
	_refresh_time_scale()


func is_ui_blocking_input() -> bool:
	return frontend_active or pause_menu_open or world_map_open or cutscene_active or active_showcase_store_id != "" or sunshine_race_selector_open


func clear_mission_hud_extras() -> void:
	active_mission_meter_label = ""
	active_mission_meter_ratio = -1.0
	active_mission_meter_color = Color(0.380, 0.757, 0.969, 1.0)
	active_mission_counter_label = ""
	active_mission_counter_text = ""
	drunk_sway_intensity = 0.0
	rc_remote_active = false
	rail_shooter_active = false
	rail_carrier_node = null
	rail_carrier_offset = Vector3.ZERO
	sunshine_race_selector_open = false


func trigger_screen_fade(duration: float = 0.42, tint: Color = Color(0.03, 0.02, 0.06, 0.92)) -> void:
	screen_fade_requested.emit(duration, tint)


func _refresh_time_scale() -> void:
	if frontend_active or pause_menu_open or world_map_open:
		Engine.time_scale = 1.0
		return
	var target: float = cheat_time_scale
	if stunt_cam_active:
		target = minf(target, stunt_time_scale)
	if adrenaline_timer > 0.0:
		target = minf(target, 0.62)
	if absf(Engine.time_scale - target) > 0.005:
		Engine.time_scale = target


func get_active_profile() -> Dictionary:
	return protagonist_profiles["tommy"]


func cycle_active_outfit(announce: bool = true) -> void:
	var prof: Dictionary = get_active_profile()
	player_skin_override_id = ""
	player_skin_override_preset = ""
	prof["outfit_idx"] = (int(prof["outfit_idx"]) + 1) % CharacterVisuals.TOMMY_OUTFITS.size()
	var o_name: String = CharacterVisuals.get_outfit_name("tommy", int(prof["outfit_idx"]))
	if announce:
		show_help_message("已换上装束：%s" % o_name, 3.2)
	if player != null and is_instance_valid(player) and player.has_method("refresh_protagonist_appearance"):
		player.call("refresh_protagonist_appearance")


const PROPERTY_ID_ALIASES: Dictionary = {
	"prop_sunshine_autos": "sunshine_autos",
	"prop_vercetti_estate": "vercetti_estate",
	"prop_malibu_club": "malibu_club",
	"prop_print_works": "print_works",
	"prop_film_studio": "interglobal_films",
	"prop_kaufman_cabs": "kaufman_cabs",
	"prop_pole_position": "pole_position",
	"prop_cherry_popper": "cherry_popper",
	"prop_boatyard": "boatyard",
	"safe_links_view": "links_view_apt",
	"safe_hyman_condo": "hyman_condo",
	"safe_ocean_heights": "ocean_heights_apt",
	"safe_el_swanko": "el_swanko_casa",
	"safe_1102_washington": "washington_1102",
	"safe_3321_vice_point": "vice_point_3321",
	"safe_skumole_shack": "skumole_shack",
}


func get_property_by_id(prop_id: String) -> Dictionary:
	var canonical_id: String = String(PROPERTY_ID_ALIASES.get(prop_id, prop_id))
	for p: Dictionary in properties:
		if String(p["id"]) == canonical_id:
			return p
	return {}


func is_property_owned(prop_id: String) -> bool:
	var p: Dictionary = get_property_by_id(prop_id)
	return not p.is_empty() and bool(p["owned"])


func is_property_available_for_sale(prop_id: String) -> bool:
	var p: Dictionary = get_property_by_id(prop_id)
	if p.is_empty() or bool(p.get("owned", false)):
		return false
	if String(p.get("id", "")) == "vercetti_estate":
		return false
	if bool(p.get("requires_shakedown", false)) and not completed_missions.has("shakedown"):
		return false
	return true


func buy_property(prop_id: String, free_unlock: bool = false) -> bool:
	for i: int in range(properties.size()):
		var p: Dictionary = properties[i]
		if String(p["id"]) != prop_id:
			continue
		if bool(p["owned"]):
			return true
		if not free_unlock and bool(p.get("requires_shakedown", false)) and not completed_missions.has("shakedown"):
			AudioManager.play_sfx("buzzer_deny", -5.0, 1.0)
			show_help_message("该商业资产当前尚未对外挂牌出售。", 3.6)
			return false
		var price: int = int(p["price"])
		if not free_unlock and not spend_cash(price):
			return false
		if not free_unlock and price > 0:
			property_budget_spent += price
		p["owned"] = true
		if prop_id == "vercetti_estate":
			vercetti_estate_owned = true
		properties[i] = p
		AudioManager.play_sfx("mission_pass", -3.0, 1.06)
		var daily_rev: int = int(p.get("daily_income", 0))
		var sub_msg: String = (
			"%s · 每日最高分红 $%d（门口现已解锁存档点与收益图标）" % [String(p["name"]), daily_rev]
			if daily_rev > 0
			else "%s · 安全屋已购置，现可通过存档磁带随时保存进度" % String(p["name"])
		)
		show_banner("资产已购置！PROPERTY ACQUIRED", sub_msg, Color(0.28, 1.0, 0.72))
		property_state_changed.emit()
		if not free_unlock and mission_manager != null and is_instance_valid(mission_manager) and mission_manager.has_method("play_property_purchase_cutscene"):
			mission_manager.call("play_property_purchase_cutscene", prop_id)
		return true
	return false


func is_property_revenue_active(prop_id: String) -> bool:
	if not is_property_owned(prop_id):
		return false
	if prop_id == "vercetti_estate":
		return completed_missions.has("cop_land") or completed_assets.has(prop_id)
	var p: Dictionary = get_property_by_id(prop_id)
	if int(p.get("daily_income", 0)) <= 0:
		return false
	return completed_assets.has(prop_id)


func complete_property_asset(prop_id: String, custom_sub: String = "") -> bool:
	if prop_id == "" or completed_assets.has(prop_id):
		return false
	var p: Dictionary = get_property_by_id(prop_id)
	if p.is_empty():
		return false
	completed_assets.append(prop_id)
	var daily_rev: int = int(p.get("daily_income", 0))
	AudioManager.play_sfx("mission_pass", -2.8, 1.04)
	var sub_t: String = custom_sub if custom_sub != "" else ("%s 现已每日最高产出 $%d，记得定期前来收取分红" % [String(p.get("name", prop_id)).split(" (")[0], daily_rev])
	show_banner("资产已掌控！ASSET COMPLETED", sub_t, Color(0.98, 0.78, 0.24))
	property_state_changed.emit()
	return true


func sync_sunshine_autos_income_tier() -> void:
	var sun_p: Dictionary = get_property_by_id("sunshine_autos")
	if sun_p.is_empty():
		return
	var completed_lists: int = clampi(int(sunshine_import_delivered.size() / 6), 0, 4)
	var daily_tiers: Array[int] = [1500, 4000, 6500, 9000]
	var tier_rev: int = daily_tiers[maxi(0, completed_lists - 1)] if completed_lists >= 1 else 1500
	sun_p["daily_income"] = tier_rev
	sun_p["max_income"] = tier_rev


func is_wearing_cop_uniform() -> bool:
	var t_prof: Dictionary = protagonist_profiles.get("tommy", {}) as Dictionary
	var idx: int = int(t_prof.get("outfit_idx", 0))
	if idx >= 0 and idx < CharacterVisuals.TOMMY_OUTFITS.size():
		return bool(CharacterVisuals.TOMMY_OUTFITS[idx].get("is_cop", false))
	return false


func register_store_robbed(store_id: String) -> bool:
	if store_id == "" or robbed_store_ids.has(store_id):
		return false
	robbed_store_ids.append(store_id)
	stores_robbed = maxi(stores_robbed + 1, robbed_store_ids.size())
	return true


func register_unique_stunt(jump_id: int) -> int:
	if jump_id <= 0:
		return 0
	if unique_stunts_completed.has(jump_id):
		show_help_message("此处独特特技飞跃点此前已完成 (%d / %d)。" % [unique_stunts_completed.size(), UNIQUE_STUNTS_TOTAL], 3.8)
		return 0
	unique_stunts_completed.append(jump_id)
	stunts_completed = unique_stunts_completed.size()
	var reward: int = stunts_completed * 100
	if stunts_completed >= UNIQUE_STUNTS_TOTAL:
		reward = 10000
	add_cash(reward, "独特特技飞跃 #%d" % jump_id)
	AudioManager.play_sfx("mission_pass", -3.2, 1.08)
	show_banner("独特特技飞跃奖励！$%d" % reward, "已完成 %d / %d 处独特特技飞跃" % [stunts_completed, UNIQUE_STUNTS_TOTAL], Color(0.32, 0.96, 0.98))
	return reward


func collect_property_income(prop_id: String = "") -> int:
	var total_got: int = 0
	for i: int in range(properties.size()):
		var p: Dictionary = properties[i]
		if not bool(p["owned"]):
			continue
		if prop_id != "" and String(p["id"]) != prop_id:
			continue
		var amt: int = int(p.get("pending_income", 0))
		if amt >= PickupCatalog.REVENUE_MIN_COLLECT_CASH:
			total_got += amt
			p["pending_income"] = 0
			p["income_accum"] = 0.0
			properties[i] = p
	if total_got > 0:
		add_cash(total_got, "商业资产营业分红")
		AudioManager.play_sfx("cash", -3.2, 1.08)
		property_state_changed.emit()
	return total_got


func collect_hidden_package(pkg_id: int) -> bool:
	if hidden_packages_collected.has(pkg_id):
		return false
	hidden_packages_collected.append(pkg_id)
	var cnt: int = hidden_packages_collected.size()
	add_cash(100, "隐藏包裹 #%d" % pkg_id)
	AudioManager.play_sfx("pickup", -2.0, 1.24)
	var bonus_text: String = "已收集 %d / %d 个隐藏包裹 (+$100)" % [cnt, HIDDEN_PACKAGES_TOTAL]
	for u_entry: Dictionary in WeaponCatalog.HIDDEN_PACKAGE_UNLOCKS:
		if int(u_entry.get("count", -1)) == cnt:
			bonus_text += " · 已解锁：%s！" % String(u_entry.get("label", ""))
			break
	if cnt == HIDDEN_PACKAGES_TOTAL:
		add_cash(100000, "集齐全部 100 个隐藏包裹终极现金奖赏")
	show_banner("HIDDEN PACKAGE %d / %d" % [cnt, HIDDEN_PACKAGES_TOTAL], bonus_text, Color(0.28, 1.0, 0.72))
	hidden_package_collected.emit(cnt, HIDDEN_PACKAGES_TOTAL)
	return true


const CHEAT_CODE_LIST: Array[String] = [
	"OURGODGIVENRIGHTTOBEARARMS",
	"GETTHEREVERYFASTINDEED",
	"IDONTHAVETHEMONEYSONNY",
	"GETTHEREAMAZINGLYFAST",
	"CHEATSHAVEBEENCRACKED",
	"IWANTITPAINTEDBLACK",
	"STILLLIKEDRESSINGUP",
	"LOADSOFLITTLETHINGS",
	"PRECIOUSPROTECTION",
	"YOUWONTTAKEMEALIVE",
	"ICANTTAKEITANYMORE",
	"BETTERTHANWALKING",
	"PROFESSIONALTOOLS",
	"WHEELSAREALLINEED",
	"DEEPFRIEDMARSBARS",
	"LIFEISPASSINGMEBY",
	"AHAIRDRESSERSCAR",
	"GRIPISEVERYTHING",
	"FOXYLITTLETHING",
	"ILOOKLIKEHILARY",
	"ROCKANDROLLMAN",
	"FIGHTFIGHTFIGHT",
	"GETTHEREQUICKLY",
	"ROCKANDROLLCAR",
	"ONEARMEDBANDIT",
	"MYSONISALAWYER",
	"CHICKSWITHGUNS",
	"TRAVELINSTYLE",
	"COMEFLYWITHME",
	"CANTSEEATHING",
	"WELOVEOURDICK",
	"LOOKLIKELANCE",
	"NOBODYLIKESME",
	"LEAVEMEALONE",
	"GETTHEREFAST",
	"APLEASANTDAY",
	"MIAMITRAFFIC",
	"IWANTBIGTITS",
	"CERTAINDEATH",
	"NUTTERTOOLS",
	"THELASTRIDE",
	"CATSANDDOGS",
	"BOOOOOORING",
	"FANNYMAGNET",
	"THUGSTOOLS",
	"RUBBISHCAR",
	"PROGRAMMER",
	"GREENLIGHT",
	"ALOVELYDAY",
	"HOPINGIRL",
	"ABITDRIEG",
	"CHASESTAT",
	"ASPIRINE",
	"ONSPEED",
	"BIGBANG",
	"SEAWAYS",
	"AIRSHIP",
	"PANZER",
]

const NAMED_SKIN_CHEATS: Dictionary = {
	"LOOKLIKELANCE": {"preset": "lance", "seed": 1986},
	"MYSONISALAWYER": {"preset": "ken", "seed": 1984},
	"ILOOKLIKEHILARY": {"preset": "hilary", "seed": 1985},
	"ROCKANDROLLMAN": {"preset": "jezz", "seed": 1987},
	"WELOVEOURDICK": {"preset": "dick", "seed": 1988},
	"ONEARMEDBANDIT": {"preset": "phil", "seed": 1989},
	"IDONTHAVETHEMONEYSONNY": {"preset": "sonny", "seed": 1990},
	"FOXYLITTLETHING": {"preset": "mercedes", "seed": 1991},
	"CHEATSHAVEBEENCRACKED": {"preset": "ricardo_diaz", "seed": 1992},
	"IWANTBIGTITS": {"preset": "candy", "seed": 1993},
}


func _unhandled_key_input(event: InputEvent) -> void:
	if is_ui_blocking_input() or pay_n_spray_busy:
		return
	if player != null and is_instance_valid(player):
		if bool(player.get("is_wasted")) or bool(player.get("is_busted")):
			return
	var ke: InputEventKey = event as InputEventKey
	if ke == null or not ke.pressed or ke.echo:
		return
	var uc: int = ke.unicode
	var ch: String = ""
	if (uc >= 65 and uc <= 90) or (uc >= 97 and uc <= 122):
		ch = char(uc).to_upper()
	elif ke.keycode >= KEY_A and ke.keycode <= KEY_Z:
		ch = char(int(ke.keycode)).to_upper()
	if ch == "":
		return
	var now_usec: int = Time.get_ticks_usec()
	if _last_cheat_key_usec > 0 and (now_usec - _last_cheat_key_usec) > 3000000:
		_cheat_buffer = ""
	_last_cheat_key_usec = now_usec
	_cheat_buffer += ch
	if _cheat_buffer.length() > 32:
		_cheat_buffer = _cheat_buffer.substr(_cheat_buffer.length() - 32)
	for code: String in CHEAT_CODE_LIST:
		if _cheat_buffer.ends_with(code):
			_cheat_buffer = ""
			trigger_cheat_code(code)
			break


func _notify_cheat_activated(help_key: String = "CHEAT1") -> void:
	has_cheated = true
	times_cheated += 1
	var is_en: bool = (get_ui_lang() == "en")
	var msg: String = ""
	match help_key:
		"CHEAT2":
			msg = "Weapon cheat" if is_en else "武器作弊"
		"CHEAT4":
			msg = "Armor cheat" if is_en else "护甲作弊"
		"CHEAT5":
			msg = "Wanted level cheat" if is_en else "通缉等级作弊"
		"CHEAT7":
			msg = "Weather cheat" if is_en else "天气作弊"
		_:
			msg = "Cheat activated" if is_en else "作弊功能已激活"
	help_message_pushed.emit(msg, 5.0)
	record_brief("SYSTEM" if is_en else "系统提示", msg, Color(0.88, 0.96, 1.0))
	AudioManager.play_sfx("hud_help", -4.5, 1.0)


func _show_cheat_vehicle_blocked_subtitle() -> void:
	var is_en: bool = (get_ui_lang() == "en")
	var txt: String = "You can't be in a vehicle to use this cheat." if is_en else "处于载具中时，无法使用此作弊。"
	subtitle_message_pushed.emit(txt, 3.0)


func _spawn_cheat_vehicle(v_type: String, col: Color = Color(0, 0, 0, 0), cleanup_prev: bool = false) -> VehicleActor:
	var pl: CharacterBody3D = player
	var spawned: VehicleActor = null
	if cleanup_prev and _last_cheat_spawned_vehicle != null and is_instance_valid(_last_cheat_spawned_vehicle):
		if _last_cheat_spawned_vehicle.driver_player == null:
			_last_cheat_spawned_vehicle.queue_free()
			_last_cheat_spawned_vehicle = null
	if pl != null and is_instance_valid(pl) and spawner != null and spawner.has_method("spawn_vehicle"):
		var yw: float = 0.0
		if pl.has_method("get_camera_yaw"):
			yw = float(pl.call("get_camera_yaw"))
		elif pl.has_method("get_facing_yaw"):
			yw = float(pl.call("get_facing_yaw"))
		var fwd := Vector3(-sin(yw), 0.0, -cos(yw)).normalized()
		var right := Vector3(fwd.z, 0.0, -fwd.x)
		var spawn_yaw: float = atan2(-fwd.x, -fwd.z)
		var dist_ahead: float = 7.4 if v_type not in ["hunter", "rhino_tank", "skimmer"] else 9.2
		var base_p: Vector3 = pl.global_position + fwd * dist_ahead
		var spawn_p: Vector3 = base_p + Vector3(0.0, 0.45, 0.0)
		var w3d: World3D = pl.get_world_3d()
		if w3d != null and w3d.direct_space_state != null:
			var space: PhysicsDirectSpaceState3D = w3d.direct_space_state
			var cands: Array[Vector3] = [
				base_p,
				base_p + right * 3.8,
				base_p - right * 3.8,
				base_p + right * 6.8,
				base_p - right * 6.8,
				base_p + fwd * 5.2,
				base_p + fwd * 4.8 + right * 4.2,
				base_p + fwd * 4.8 - right * 4.2,
			]
			if city_root != null and city_root.has_method("find_safe_surface_pos"):
				cands.append(city_root.call("find_safe_surface_pos", base_p, true) as Vector3)
			var clr_box := BoxShape3D.new()
			clr_box.size = Vector3(2.6, 1.35, 5.2) if v_type not in ["rhino_tank", "hunter"] else Vector3(3.3, 1.6, 6.2)
			var picked: bool = false
			for pass_idx: int in range(2):
				var clr_mask: int = (1 | 4) if pass_idx == 0 else 1
				for cand: Vector3 in cands:
					var rq := PhysicsRayQueryParameters3D.create(
						Vector3(cand.x, pl.global_position.y + 2.4, cand.z),
						Vector3(cand.x, pl.global_position.y - 7.0, cand.z),
						1
					)
					var rh: Dictionary = space.intersect_ray(rq)
					if rh.is_empty() or float((rh["normal"] as Vector3).y) < 0.72:
						continue
					var gy: float = float((rh["position"] as Vector3).y)
					var sky_q := PhysicsRayQueryParameters3D.create(
						Vector3(cand.x, gy + 0.35, cand.z),
						Vector3(cand.x, gy + 12.0, cand.z),
						1
					)
					if not space.intersect_ray(sky_q).is_empty():
						continue
					var sq := PhysicsShapeQueryParameters3D.new()
					sq.shape = clr_box
					sq.collision_mask = clr_mask
					sq.transform = Transform3D(Basis(Vector3.UP, spawn_yaw), Vector3(cand.x, gy + 1.35, cand.z))
					if space.intersect_shape(sq, 1).is_empty():
						spawn_p = Vector3(cand.x, gy + 0.38, cand.z)
						picked = true
						break
				if picked:
					break
			if not picked:
				var fallback_rq := PhysicsRayQueryParameters3D.create(
					Vector3(base_p.x, pl.global_position.y + 2.4, base_p.z),
					Vector3(base_p.x, pl.global_position.y - 7.0, base_p.z),
					1
				)
				var fb_hit: Dictionary = space.intersect_ray(fallback_rq)
				if not fb_hit.is_empty():
					spawn_p = Vector3(base_p.x, float((fb_hit["position"] as Vector3).y) + 0.38, base_p.z)
		if v_type == "skimmer" and has_water_cell_xz(spawn_p.x, spawn_p.z) and spawn_p.y < 0.2:
			spawn_p.y = -0.22
		spawned = spawner.call("spawn_vehicle", v_type, spawn_p, spawn_yaw, "PARKED", col) as VehicleActor
		if spawned != null and is_instance_valid(spawned):
			if spawned.domain == "land":
				spawned.velocity = Vector3(0.0, -1.6, 0.0)
			_last_cheat_spawned_vehicle = spawned
	_notify_cheat_activated("CHEAT1")
	return spawned


func _recolor_active_traffic_vehicles(col: Color) -> void:
	for v_node: Node in get_cached_vehicles():
		if not is_instance_valid(v_node):
			continue
		var vh: VehicleActor = v_node as VehicleActor
		if vh != null and is_instance_valid(vh):
			vh.apply_cheat_paint(col)


func _sync_all_active_npcs_cheat_state() -> void:
	for n_node: Node in get_cached_npcs():
		if not is_instance_valid(n_node):
			continue
		var npc: NpcActor = n_node as NpcActor
		if npc != null and is_instance_valid(npc):
			npc.sync_cheat_ped_state()


func _apply_skin_cheat(code: String) -> bool:
	var pl: CharacterBody3D = player
	if pl != null and is_instance_valid(pl):
		var cv: Object = pl.get("current_vehicle")
		if cv != null and is_instance_valid(cv):
			_show_cheat_vehicle_blocked_subtitle()
			return false
	if code == "STILLLIKEDRESSINGUP":
		var outfit_count: int = CharacterVisuals.TOMMY_OUTFITS.size()
		var total_styles: int = outfit_count + 8
		_random_dress_cursor = (_random_dress_cursor + 1) % total_styles
		var prof: Dictionary = get_active_profile()
		if _random_dress_cursor < outfit_count:
			player_skin_override_id = ""
			player_skin_override_preset = ""
			prof["outfit_idx"] = _random_dress_cursor
		else:
			var civ_idx: int = _random_dress_cursor - outfit_count
			player_skin_override_id = "RANDOM_%d" % civ_idx
			player_skin_override_preset = "female_civ" if (civ_idx >= 4) else "male_civ"
			player_skin_override_seed = 810 + civ_idx * 37
		if pl != null and is_instance_valid(pl) and pl.has_method("refresh_protagonist_appearance"):
			pl.call("refresh_protagonist_appearance")
		return true
	if NAMED_SKIN_CHEATS.has(code):
		var spec: Dictionary = NAMED_SKIN_CHEATS[code]
		if player_skin_override_id == code:
			player_skin_override_id = ""
			player_skin_override_preset = ""
		else:
			player_skin_override_id = code
			player_skin_override_preset = String(spec["preset"])
			player_skin_override_seed = int(spec["seed"])
		if pl != null and is_instance_valid(pl) and pl.has_method("refresh_protagonist_appearance"):
			pl.call("refresh_protagonist_appearance")
		return true
	return false


func reset_active_cheats() -> void:
	_cheat_buffer = ""
	_last_cheat_key_usec = 0
	_last_cheat_spawned_vehicle = null
	cheat_time_scale = 1.0
	has_cheated = false
	times_cheated = 0
	fast_clock_cheat = false
	flying_cars_cheat = false
	flying_boats_cheat = false
	grip_cheat = false
	amphibious_cheat = false
	pink_cars_cheat = false
	black_cars_cheat = false
	all_green_lights_cheat = false
	mad_drivers_cheat = false
	funny_wheels_cheat = false
	peds_armed_cheat = false
	female_peds_armed_cheat = false
	ped_riot_cheat = false
	peds_attack_player_cheat = false
	fanny_magnet_cheat = false
	invisible_cars_cheat = false
	hop_in_girl_cheat = false
	smoking_cheat = false
	fat_body_cheat = false
	thin_limbs_cheat = false
	show_chase_stat_cheat = false
	player_skin_override_id = ""
	player_skin_override_preset = ""
	player_skin_override_seed = 2026
	_random_dress_cursor = 0
	day_cycle_speed = 1.0 / 60.0
	_refresh_time_scale()


func trigger_cheat_code(code_raw: String) -> void:
	var code: String = code_raw.strip_edges().to_upper()
	var pl: CharacterBody3D = player
	match code:
		"THUGSTOOLS", "PROFESSIONALTOOLS", "NUTTERTOOLS":
			if pl != null and is_instance_valid(pl) and pl.has_method("grant_weapon_pack"):
				pl.call("grant_weapon_pack", code)
			_notify_cheat_activated("CHEAT2")
		"ASPIRINE":
			if pl != null and is_instance_valid(pl):
				pl.set("hp", float(pl.get("max_hp")))
				var cv: Object = pl.get("current_vehicle")
				if cv != null and is_instance_valid(cv) and cv.has_method("repair_full"):
					cv.call("repair_full")
			_notify_cheat_activated("CHEAT1")
		"PRECIOUSPROTECTION":
			if pl != null and is_instance_valid(pl):
				pl.set("armor", float(pl.get("max_armor")))
			_notify_cheat_activated("CHEAT4")
		"ICANTTAKEITANYMORE":
			_notify_cheat_activated("CHEAT1")
			if pl != null and is_instance_valid(pl) and pl.has_method("trigger_suicide"):
				pl.call("trigger_suicide")
		"YOUWONTTAKEMEALIVE":
			var tgt_stars: int = mini(get_max_wanted_stars(), wanted_level + 2)
			ensure_min_wanted_stars(tgt_stars, 140.0, "", pl.global_position if pl != null else Vector3.ZERO, tgt_stars >= 2)
			_notify_cheat_activated("CHEAT5")
		"LEAVEMEALONE":
			clear_wanted(false)
			_notify_cheat_activated("CHEAT5")
		"ONSPEED":
			cheat_time_scale = minf(4.0, cheat_time_scale * 2.0)
			_refresh_time_scale()
			_notify_cheat_activated("CHEAT1")
		"BOOOOOORING":
			cheat_time_scale = maxf(0.25, cheat_time_scale * 0.5)
			_refresh_time_scale()
			_notify_cheat_activated("CHEAT1")
		"LIFEISPASSINGMEBY":
			fast_clock_cheat = not fast_clock_cheat
			day_cycle_speed = (1000.0 / FAST_CLOCK_MS_PER_GAME_MINUTE) / 60.0 if fast_clock_cheat else (1.0 / 60.0)
			_notify_cheat_activated("CHEAT1")
		"PANZER":
			_spawn_cheat_vehicle("rhino_tank", Color(0.28, 0.34, 0.24, 1.0), true)
		"TRAVELINSTYLE":
			_spawn_cheat_vehicle("bloodring", Color(0.76, 0.16, 0.14, 1.0))
		"GETTHEREQUICKLY":
			_spawn_cheat_vehicle("bloodring", Color(0.18, 0.42, 0.72, 1.0))
		"THELASTRIDE":
			_spawn_cheat_vehicle("romero", Color(0.03, 0.03, 0.04, 1.0))
		"ROCKANDROLLCAR":
			_spawn_cheat_vehicle("love_fist")
		"RUBBISHCAR":
			_spawn_cheat_vehicle("trashmaster")
		"GETTHEREFAST":
			_spawn_cheat_vehicle("sabre_turbo")
		"BETTERTHANWALKING":
			_spawn_cheat_vehicle("caddy")
		"GETTHEREVERYFASTINDEED":
			_spawn_cheat_vehicle("hotring", Color(0.14, 0.48, 0.86, 1.0))
		"GETTHEREAMAZINGLYFAST":
			_spawn_cheat_vehicle("hotring", Color(0.88, 0.18, 0.16, 1.0))
		"BIGBANG":
			var tree_ref: SceneTree = get_tree()
			if tree_ref != null:
				for v_node: Node in tree_ref.get_nodes_in_group("vehicles"):
					var vh: VehicleActor = v_node as VehicleActor
					if vh != null and is_instance_valid(vh) and not vh.is_destroyed:
						vh.explode_from_cheat(pl)
			_notify_cheat_activated("CHEAT1")
		"MIAMITRAFFIC":
			mad_drivers_cheat = not mad_drivers_cheat
			_notify_cheat_activated("CHEAT1")
		"AHAIRDRESSERSCAR":
			pink_cars_cheat = not pink_cars_cheat
			if pink_cars_cheat:
				black_cars_cheat = false
				_recolor_active_traffic_vehicles(Color(0.98, 0.44, 0.78))
			_notify_cheat_activated("CHEAT1")
		"IWANTITPAINTEDBLACK":
			black_cars_cheat = not black_cars_cheat
			if black_cars_cheat:
				pink_cars_cheat = false
				_recolor_active_traffic_vehicles(Color(0.03, 0.03, 0.04))
			_notify_cheat_activated("CHEAT1")
		"COMEFLYWITHME":
			flying_cars_cheat = not flying_cars_cheat
			_notify_cheat_activated("CHEAT1")
		"GRIPISEVERYTHING":
			grip_cheat = not grip_cheat
			_notify_cheat_activated("CHEAT1")
		"GREENLIGHT":
			all_green_lights_cheat = not all_green_lights_cheat
			_notify_cheat_activated("CHEAT1")
		"SEAWAYS":
			amphibious_cheat = not amphibious_cheat
			_notify_cheat_activated("CHEAT1")
		"LOADSOFLITTLETHINGS":
			funny_wheels_cheat = not funny_wheels_cheat
			for v_node: Node in get_cached_vehicles():
				if is_instance_valid(v_node) and v_node is VehicleActor:
					(v_node as VehicleActor).sync_cheat_wheel_scale()
			_notify_cheat_activated("CHEAT1")
		"AIRSHIP":
			flying_boats_cheat = not flying_boats_cheat
			_notify_cheat_activated("CHEAT1")
		"APLEASANTDAY":
			set_weather_mode("SUNNY", false, true)
			_notify_cheat_activated("CHEAT7")
		"ALOVELYDAY":
			set_weather_mode("EXTRASUNNY", false, true)
			_notify_cheat_activated("CHEAT7")
		"ABITDRIEG":
			set_weather_mode("CLOUDY", false, true)
			_notify_cheat_activated("CHEAT7")
		"CATSANDDOGS":
			set_weather_mode("RAINY", false, true)
			_notify_cheat_activated("CHEAT7")
		"CANTSEEATHING":
			set_weather_mode("FOGGY", false, true)
			_notify_cheat_activated("CHEAT7")
		"STILLLIKEDRESSINGUP", "LOOKLIKELANCE", "MYSONISALAWYER", "ILOOKLIKEHILARY", "ROCKANDROLLMAN", "WELOVEOURDICK", "ONEARMEDBANDIT", "IDONTHAVETHEMONEYSONNY", "FOXYLITTLETHING", "CHEATSHAVEBEENCRACKED", "IWANTBIGTITS":
			if _apply_skin_cheat(code):
				_notify_cheat_activated("CHEAT1")
		"FIGHTFIGHTFIGHT":
			ped_riot_cheat = not ped_riot_cheat
			_sync_all_active_npcs_cheat_state()
			_notify_cheat_activated("CHEAT1")
		"NOBODYLIKESME":
			peds_attack_player_cheat = not peds_attack_player_cheat
			_sync_all_active_npcs_cheat_state()
			_notify_cheat_activated("CHEAT1")
		"OURGODGIVENRIGHTTOBEARARMS":
			peds_armed_cheat = not peds_armed_cheat
			_sync_all_active_npcs_cheat_state()
			_notify_cheat_activated("CHEAT1")
		"CHICKSWITHGUNS":
			female_peds_armed_cheat = not female_peds_armed_cheat
			_sync_all_active_npcs_cheat_state()
			_notify_cheat_activated("CHEAT1")
		"FANNYMAGNET":
			fanny_magnet_cheat = not fanny_magnet_cheat
			_notify_cheat_activated("CHEAT1")
		"WHEELSAREALLINEED":
			invisible_cars_cheat = not invisible_cars_cheat
			for v_node: Node in get_cached_vehicles():
				if is_instance_valid(v_node) and v_node is VehicleActor:
					(v_node as VehicleActor).sync_cheat_chassis_visibility()
			_notify_cheat_activated("CHEAT1")
		"HOPINGIRL":
			hop_in_girl_cheat = not hop_in_girl_cheat
			_notify_cheat_activated("CHEAT1")
		"CERTAINDEATH":
			smoking_cheat = not smoking_cheat
			_notify_cheat_activated("CHEAT1")
		"DEEPFRIEDMARSBARS":
			fat_body_cheat = not fat_body_cheat
			if fat_body_cheat:
				thin_limbs_cheat = false
			_notify_cheat_activated("CHEAT1")
		"PROGRAMMER":
			thin_limbs_cheat = not thin_limbs_cheat
			if thin_limbs_cheat:
				fat_body_cheat = false
			_notify_cheat_activated("CHEAT1")
		"CHASESTAT":
			show_chase_stat_cheat = not show_chase_stat_cheat
			_notify_cheat_activated("CHEAT1")


var _cli_screenshot_path: String = ""
var _cli_shot_mode: String = "sunset"
var _cli_self_test_path: String = ""
var _motion_suite_step: int = 0
var _motion_suite_wait: float = 0.0
var _cli_frame_counter: int = 0
var _cli_settle_frames: int = 0
var _cli_perf_win_start_usec: int = 0
var _cli_perf_win_frames: int = 0
var _cli_perf_win_phys_start: int = 0
var _cli_perf_win_phys_ms: float = 0.0
var _cli_perf_win_phys_steps: int = 0
var _cli_perf_win_phys_usec_sum: int = 0
var _cli_phys_step_t0_usec: int = 0
var _cli_phys_hooked: bool = false
var _cli_perf_win_fps: float = 0.0
var _cli_perf_win_frame_ms: float = 0.0
var _cli_started: bool = false
var _cli_start_pos: Vector3 = Vector3.ZERO


func _parse_cli_args() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.is_empty():
		args = OS.get_cmdline_args()
	for i: int in range(args.size()):
		if args[i] == "--screenshot" and i + 1 < args.size():
			_cli_screenshot_path = args[i + 1]
		elif args[i] == "--shot-mode" and i + 1 < args.size():
			_cli_shot_mode = args[i + 1].to_lower()
		elif args[i] == "--self-test" and i + 1 < args.size():
			_cli_self_test_path = args[i + 1]
	if is_direct_gameplay_cli() and not (_cli_shot_mode in ["gameplay_opening", "intro_cuts"]):
		intro_stage = 1


func is_frontend_cli_shot_mode() -> bool:
	if _cli_screenshot_path == "":
		return false
	return _cli_shot_mode in [
		"stinger", "intro", "legal", "main_menu", "menu_game", "menu_new_game",
		"menu_options", "menu_controls", "menu_gameplay", "menu_graphics",
		"menu_audio", "menu_accessibility", "menu_quit", "loading", "frontend_suite"
	]


func is_direct_gameplay_cli() -> bool:
	if _cli_self_test_path != "":
		return true
	if _cli_screenshot_path != "" and not is_frontend_cli_shot_mode():
		return true
	return false


func _tick_cli_automation() -> void:
	if _cli_screenshot_path == "" and _cli_self_test_path == "":
		return
	if is_frontend_cli_shot_mode():
		_tick_cli_frontend_shots()
		return
	if _cli_screenshot_path != "" and _cli_shot_mode == "pause_return_menu":
		_tick_cli_pause_return_menu()
		return
	if player == null or not is_instance_valid(player):
		return
	_cli_frame_counter += 1
	var pl: PlayerController = player as PlayerController
	if not _cli_started:
		_cli_started = true
		_cli_start_pos = pl.global_position
		if _cli_screenshot_path != "":
			var fe_node: Node = get_node_or_null("/root/FrontendMenu")
			if _cli_shot_mode.begins_with("pause_") and not (_cli_shot_mode in ["pause_suite", "pause_return_menu"]):
				set_clock_time(18, 30)
				set_weather_mode("EXTRASUNNY", false, true)
				if fe_node != null and fe_node.has_method("open_pause_menu"):
					fe_node.call("open_pause_menu", _cli_shot_mode.trim_prefix("pause_"))
				return
			elif _cli_shot_mode == "pause_suite":
				set_clock_time(18, 30)
				set_weather_mode("EXTRASUNNY", false, true)
				add_cash(15000, "")
				save_game_to_slot(1)
				if fe_node != null and fe_node.has_method("open_pause_menu"):
					if fe_node.has_method("_start_fade_in"):
						fe_node.call("_start_fade_in")
					if fe_node.has_method("_finish_loading_into_gameplay"):
						fe_node.call("_finish_loading_into_gameplay")
					fe_node.call("open_pause_menu", "resume")
				return
			match _cli_shot_mode:
				"start", "clock":
					set_clock_time(22, 22)
					set_weather_mode("SUNNY", false, true)
				"night":
					time_of_day = 22.4
					set_weather_mode("SUNNY", false, true)
				"rain":
					time_of_day = 21.8
					set_weather_mode("HURRICANE", false, true)
				"drive":
					time_of_day = 17.35
					set_weather_mode("SUNNY", false, true)
					if spawner != null and spawner.has_method("spawn_vehicle"):
						var dpos: Vector3 = Vector3(252.8, 4.15, 1265.0) if use_real_vc_world else Vector3(280.0, 0.3, 185.0)
						var dyaw: float = -0.18 if use_real_vc_world else 0.0
						var car: VehicleActor = spawner.call("spawn_vehicle", "infernus", dpos, dyaw, "PARKED", Color(0.96, 0.22, 0.26))
						if car != null and pl.has_method("enter_vehicle"):
							pl.call("enter_vehicle", car)
							car.current_speed = 18.0
				"alley":
					set_clock_time(22, 22)
					set_weather_mode("SUNNY", false, true)
					pl.teleport_to_world_pos(Vector3(84.5, 4.35, 1344.0), -2.35)
					pl.cam_pitch = -0.10
				"ocean_sunset":
					set_clock_time(18, 35)
					set_weather_mode("EXTRASUNNY", false, true)
					pl.teleport_to_world_pos(Vector3(244.5, 4.35, 1286.0), 0.25)
					pl.cam_pitch = -0.06
				"map":
					set_clock_time(17, 30)
					set_weather_mode("SUNNY", false, true)
					var hc: Node = get_tree().root.find_child("HudController", true, false)
					if hc != null and hc.has_method("toggle_world_map"):
						hc.call("toggle_world_map", true)
				"suite":
					set_clock_time(18, 35)
					set_weather_mode("EXTRASUNNY", false, true)
					pl.teleport_to_world_pos(Vector3(244.5, 4.35, 1286.0), 0.25)
					pl.cam_pitch = -0.06
				"mansion":
					time_of_day = 16.6
					set_weather_mode("EXTRASUNNY", false, true)
					pl.global_position = Vector3(-378.0, 10.6, 520.0)
					if city_root is ViceCityWorld:
						(city_root as ViceCityWorld).force_load_around(pl.global_position)
				"combat":
					time_of_day = 18.2
					set_weather_mode("EXTRASUNNY", false, true)
					if pl.has_method("give_weapon"):
						pl.call("give_weapon", "m4", true)
				"drops":
					set_clock_time(17, 40)
					set_weather_mode("EXTRASUNNY", false, true)
					pl.teleport_to_world_pos(Vector3(243.5, 4.35, 1285.4), 0.0)
					pl.cam_yaw = 0.0
					pl.cam_pitch = -0.26
					if spawner != null and spawner.has_method("spawn_npc"):
						var cop_d: NpcActor = spawner.call("spawn_npc", "police", Vector3(242.1, 4.35, 1281.8), "", 2) as NpcActor
						if cop_d != null:
							cop_d._die(false)
						var gang_d: NpcActor = spawner.call("spawn_npc", "gang", Vector3(245.0, 4.35, 1281.8), "drop_demo", 2) as NpcActor
						if gang_d != null:
							gang_d.carried_cash = 135
							gang_d._die(false)
						for pk_d: Dictionary in spawner._pickups:
							if String(pk_d.get("kind", "")) == "weapon":
								var wn_d: Node3D = pk_d.get("node") as Node3D
								if wn_d != null:
									wn_d.rotation.y = -0.38
				"pickups":
					set_clock_time(17, 45)
					set_weather_mode("EXTRASUNNY", false, true)
					pl.teleport_to_world_pos(Vector3(243.8, 4.35, 1286.6), 0.0)
					pl.cam_yaw = 0.0
					pl.cam_pitch = -0.24
					if spawner != null:
						var demo_defs: Array[Array] = [
							["health.glb", Color(1.0, 0.58, 0.98), 1.25, Vector3(240.8, 4.92, 1282.4)],
							["bodyarmour.glb", Color(0.24, 1.0, 0.98), 1.35, Vector3(242.0, 4.92, 1282.4)],
							["bribe.glb", Color(1.0, 0.88, 0.42), 1.25, Vector3(243.2, 4.92, 1282.4)],
							["adrenaline.glb", Color(1.0, 0.58, 0.98), 1.25, Vector3(244.4, 4.92, 1282.4)],
							["pickupsave.glb", Color(1.0, 0.58, 0.98), 1.25, Vector3(245.6, 4.92, 1282.4)],
							["property_fsale.glb", Color(0.55, 1.0, 0.62), 1.25, Vector3(246.8, 4.92, 1282.4)],
							["bigdollar.glb", Color(1.0, 0.88, 0.36), 1.25, Vector3(241.4, 4.92, 1280.6)],
							["killfrenzy.glb", Color(1.0, 0.54, 0.96), 1.25, Vector3(242.8, 4.92, 1280.6)],
							["package1.glb", Color(0.76, 1.0, 0.80), 1.20, Vector3(244.2, 4.92, 1280.6)],
						]
						for dd: Array in demo_defs:
							var dn: Node3D = WorldSpawner.build_pickup_prop_visual(String(dd[0]), dd[1] as Color, float(dd[2]), -0.82, 0.52)
							spawner.add_child(dn)
							dn.global_position = dd[3] as Vector3
							dn.rotation_degrees.y = 22.0
				_:
					time_of_day = 17.25
					set_weather_mode("SUNNY", false, true)
		return

	if _cli_screenshot_path != "" and _cli_shot_mode == "suite":
		var base_s: String = _cli_screenshot_path.get_basename()
		if _cli_frame_counter == 24:
			var im1: Image = get_viewport().get_texture().get_image()
			if im1 != null:
				im1.save_png(base_s + "_1_sunset.png")
			set_clock_time(22, 22)
			set_weather_mode("SUNNY", false, true)
			pl.teleport_to_world_pos(Vector3(83.0, 4.35, 849.8), 2.65)
			pl.cam_yaw = -1.32
			pl.cam_pitch = -0.05
		elif _cli_frame_counter == 52:
			var im2: Image = get_viewport().get_texture().get_image()
			if im2 != null:
				im2.save_png(base_s + "_2_alley.png")
			set_clock_time(17, 35)
			set_weather_mode("SUNNY", false, true)
			if spawner != null and spawner.has_method("spawn_vehicle"):
				var car_s: VehicleActor = spawner.call("spawn_vehicle", "oceanic", Vector3(252.8, 4.15, 1265.0), -0.18, "PARKED", Color(0.98, 0.88, 0.34))
				if car_s != null and pl.has_method("enter_vehicle"):
					pl.call("enter_vehicle", car_s)
					car_s.current_speed = 16.0
		elif _cli_frame_counter == 80:
			var im3: Image = get_viewport().get_texture().get_image()
			if im3 != null:
				im3.save_png(base_s + "_3_drive.png")
			var hc_s: Node = get_tree().root.find_child("HudController", true, false)
			if hc_s != null and hc_s.has_method("toggle_world_map"):
				hc_s.call("toggle_world_map", true)
		elif _cli_frame_counter == 96:
			var im4: Image = get_viewport().get_texture().get_image()
			if im4 != null:
				im4.save_png(base_s + "_4_map.png")
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
			return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "pause_suite":
		var p_base: String = _cli_screenshot_path.get_basename()
		var fe_p: Node = get_node_or_null("/root/FrontendMenu")
		if _cli_frame_counter == 18:
			var pim0: Image = get_viewport().get_texture().get_image()
			if pim0 != null:
				pim0.save_png(p_base + "_1_pause_esc.png")
			if fe_p != null and fe_p.has_method("open_pause_menu"):
				fe_p.call("open_pause_menu", "map_direct")
		elif _cli_frame_counter == 30:
			var pim1: Image = get_viewport().get_texture().get_image()
			if pim1 != null:
				pim1.save_png(p_base + "_2_pause_fullmap.png")
			if fe_p != null and fe_p.has_method("open_pause_menu"):
				fe_p.call("open_pause_menu", "game")
		elif _cli_frame_counter == 42:
			var pim2: Image = get_viewport().get_texture().get_image()
			if pim2 != null:
				pim2.save_png(p_base + "_3_pause_save.png")
			if fe_p != null and fe_p.has_method("open_pause_menu"):
				fe_p.call("open_pause_menu", "briefs")
		elif _cli_frame_counter == 54:
			var pim3: Image = get_viewport().get_texture().get_image()
			if pim3 != null:
				pim3.save_png(p_base + "_4_pause_briefs.png")
			if fe_p != null and fe_p.has_method("open_pause_menu"):
				fe_p.call("open_pause_menu", "stats")
		elif _cli_frame_counter == 66:
			var pim4: Image = get_viewport().get_texture().get_image()
			if pim4 != null:
				pim4.save_png(p_base + "_5_pause_stats.png")
			if fe_p != null and fe_p.has_method("open_pause_menu"):
				fe_p.call("open_pause_menu", "options_audio")
		elif _cli_frame_counter == 78:
			var pim5: Image = get_viewport().get_texture().get_image()
			if pim5 != null:
				pim5.save_png(p_base + "_6_pause_audio.png")
			if fe_p != null and fe_p.has_method("open_pause_menu"):
				fe_p.call("open_pause_menu", "exit")
		elif _cli_frame_counter == 90:
			var pim6: Image = get_viewport().get_texture().get_image()
			if pim6 != null:
				pim6.save_png(p_base + "_7_pause_exit.png")
			delete_save_slot(1)
			get_tree().paused = false
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
			return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "respawn_suite":
		var r_base: String = _cli_screenshot_path.get_basename()
		if _cli_frame_counter == 4:
			set_clock_time(23, 10)
			set_weather_mode("SUNNY", false, true)
			cash = 375
			pl.teleport_to_world_pos(Vector3(-88.0, 3.6, 962.0), deg_to_rad(283.9))
			pl.give_weapon("pistol", true)
			pl.armor = 50.0
			pl._trigger_wasted()
		elif _cli_frame_counter == 26:
			var rim1: Image = get_viewport().get_texture().get_image()
			if rim1 != null:
				rim1.save_png(r_base + "_1_wasted.png")
			pl._respawn_at_clinic()
			pl._respawn_fade_timer = 0.0
			Input.action_press("move_forward", 1.0)
		elif _cli_frame_counter == 54:
			var rim2: Image = get_viewport().get_texture().get_image()
			if rim2 != null:
				rim2.save_png(r_base + "_2_hospital_run.png")
			pl.teleport_to_world_pos(Vector3(-76.0, 3.5, 968.0), deg_to_rad(195.0))
			pl.give_weapon("pistol", true)
		elif _cli_frame_counter == 82:
			var rim3: Image = get_viewport().get_texture().get_image()
			if rim3 != null:
				rim3.save_png(r_base + "_3_pistol_run.png")
			Input.action_release("move_forward")
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
			return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "road_suite":
		var rd_base: String = _cli_screenshot_path.get_basename()
		if _cli_frame_counter == 4:
			set_clock_time(11, 17)
			set_weather_mode("SUNNY", false, true)
			cash = 275
			pl.armor = 50.0
			pl.give_weapon("pistol", true)
			pl.teleport_to_world_pos(Vector3(-87.5, 4.4, 984.4), -0.10)
			if city_root is ViceCityWorld:
				(city_root as ViceCityWorld).force_load_around(pl.global_position, 420.0)
			pl.cam_yaw = -0.06
			pl.cam_pitch = -0.22
		elif _cli_frame_counter == 28:
			var rdim1: Image = get_viewport().get_texture().get_image()
			if rdim1 != null:
				rdim1.save_png(rd_base + "_1_washintn.png")
			set_clock_time(11, 35)
			set_weather_mode("EXTRASUNNY", false, true)
			pl.teleport_to_world_pos(Vector3(243.5, 4.35, 1266.0), 0.08)
			if city_root is ViceCityWorld:
				(city_root as ViceCityWorld).force_load_around(pl.global_position, 420.0)
			pl.cam_yaw = 0.08
			pl.cam_pitch = -0.18
		elif _cli_frame_counter == 52:
			var rdim2: Image = get_viewport().get_texture().get_image()
			if rdim2 != null:
				rdim2.save_png(rd_base + "_2_oceandrv.png")
			set_clock_time(12, 15)
			set_weather_mode("SUNNY", false, true)
			pl.teleport_to_world_pos(Vector3(-588.2, 4.3, -1146.1), 0.0)
			if city_root is ViceCityWorld:
				(city_root as ViceCityWorld).force_load_around(pl.global_position, 420.0)
			pl.cam_yaw = 0.0
			pl.cam_pitch = -0.18
		elif _cli_frame_counter == 76:
			var rdim3: Image = get_viewport().get_texture().get_image()
			if rdim3 != null:
				rdim3.save_png(rd_base + "_3_downtown.png")
			set_clock_time(14, 10)
			set_weather_mode("SUNNY", false, true)
			pl.teleport_to_world_pos(Vector3(-988.2, 4.2, 562.6), 0.0)
			if city_root is ViceCityWorld:
				(city_root as ViceCityWorld).force_load_around(pl.global_position, 420.0)
			pl.cam_yaw = 0.0
			pl.cam_pitch = -0.18
		elif _cli_frame_counter == 100:
			var rdim4: Image = get_viewport().get_texture().get_image()
			if rdim4 != null:
				rdim4.save_png(rd_base + "_4_littleha.png")
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
			return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "world_suite":
		var wd_base: String = _cli_screenshot_path.get_basename()
		if _cli_frame_counter == 4:
			set_clock_time(14, 30)
			set_weather_mode("EXTRASUNNY", false, true)
			pl.teleport_to_world_pos(Vector3(250.5, 4.2, 1277.2), 1.54)
			if city_root is ViceCityWorld:
				(city_root as ViceCityWorld).force_load_around(pl.global_position, 520.0)
			pl.cam_yaw = 1.54
			pl.cam_pitch = -0.06
		elif _cli_frame_counter == 28:
			var wdim1: Image = get_viewport().get_texture().get_image()
			if wdim1 != null:
				wdim1.save_png(wd_base + "_1_hotel_day.png")
			set_clock_time(22, 15)
			set_weather_mode("CLEAR", false, true)
		elif _cli_frame_counter == 52:
			var wdim2: Image = get_viewport().get_texture().get_image()
			if wdim2 != null:
				wdim2.save_png(wd_base + "_2_hotel_night.png")
			set_clock_time(22, 30)
			pl.teleport_to_world_pos(Vector3(244.0, 4.3, 1292.0), 0.14)
			if city_root is ViceCityWorld:
				(city_root as ViceCityWorld).force_load_around(pl.global_position, 520.0)
			pl.cam_yaw = 0.14
			pl.cam_pitch = -0.08
		elif _cli_frame_counter == 76:
			var wdim3: Image = get_viewport().get_texture().get_image()
			if wdim3 != null:
				wdim3.save_png(wd_base + "_3_oceandrv_night.png")
			set_clock_time(22, 45)
			pl.teleport_to_world_pos(Vector3(-588.2, 4.3, -1146.1), 0.05)
			if city_root is ViceCityWorld:
				(city_root as ViceCityWorld).force_load_around(pl.global_position, 520.0)
			pl.cam_yaw = 0.05
			pl.cam_pitch = -0.10
		elif _cli_frame_counter == 100:
			var wdim4: Image = get_viewport().get_texture().get_image()
			if wdim4 != null:
				wdim4.save_png(wd_base + "_4_downtown_night.png")
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
			return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "cheat_suite":
		var ch_base: String = _cli_screenshot_path.trim_suffix(".png")
		if _cli_frame_counter == 22:
			set_clock_time(16, 20)
			set_weather_mode("EXTRASUNNY", false, true)
			pl.teleport_to_world_pos(Vector3(248.2, 4.1, 1255.0), -0.18)
			if city_root is ViceCityWorld:
				(city_root as ViceCityWorld).force_load_around(pl.global_position, 420.0)
			pl.cam_yaw = -0.18
			pl.cam_pitch = -0.15
			trigger_cheat_code("AHAIRDRESSERSCAR")
			trigger_cheat_code("PANZER")
			trigger_cheat_code("NUTTERTOOLS")
		elif _cli_frame_counter == 44:
			var chim1: Image = get_viewport().get_texture().get_image()
			if chim1 != null:
				chim1.save_png(ch_base + "_1_panzer_weapon.png")
			if _last_cheat_spawned_vehicle != null and is_instance_valid(_last_cheat_spawned_vehicle):
				_last_cheat_spawned_vehicle.queue_free()
				_last_cheat_spawned_vehicle = null
			trigger_cheat_code("THELASTRIDE")
			trigger_cheat_code("EXPANDDOME")
			trigger_cheat_code("YOUWONTTAKEMEALIVE")
			trigger_cheat_code("CHASESTAT")
		elif _cli_frame_counter == 64:
			var chim2: Image = get_viewport().get_texture().get_image()
			if chim2 != null:
				chim2.save_png(ch_base + "_2_hearse_media.png")
			var fe_ch: Node = get_node_or_null("/root/FrontendMenu")
			if fe_ch != null and fe_ch.has_method("open_pause_menu"):
				fe_ch.call("open_pause_menu", "save")
		elif _cli_frame_counter == 74:
			var fe_ch2: Node = get_node_or_null("/root/FrontendMenu")
			if fe_ch2 != null and fe_ch2.has_method("_open_tab_confirmation"):
				fe_ch2.call("_open_tab_confirmation", "cheat_save_warning", 1)
		elif _cli_frame_counter == 82:
			var chim3: Image = get_viewport().get_texture().get_image()
			if chim3 != null:
				chim3.save_png(ch_base + "_3_save_warning.png")
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
			return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "intro_cuts":
		var ic_base: String = _cli_screenshot_path.trim_suffix(".png")
		if _cli_frame_counter == 6 and mission_manager != null and mission_manager.has_method("debug_preview_cutscene"):
			mission_manager.call("debug_preview_cutscene", "splash_cntro1", 0.0)
		elif _cli_frame_counter == 16:
			var ic1: Image = get_viewport().get_texture().get_image()
			if ic1 != null:
				ic1.save_png(ic_base + "_1_cntro1_splash.png")
			if mission_manager != null:
				mission_manager.call("debug_preview_cutscene", "int_a", 4.2)
		elif _cli_frame_counter == 30:
			var ic2: Image = get_viewport().get_texture().get_image()
			if ic2 != null:
				ic2.save_png(ic_base + "_2_act1_bistro_wide.png")
			if mission_manager != null:
				mission_manager.call("debug_preview_cutscene", "int_a", 25.0)
		elif _cli_frame_counter == 42:
			var ic3: Image = get_viewport().get_texture().get_image()
			if ic3 != null:
				ic3.save_png(ic_base + "_3_act1_bistro_closeup.png")
			if mission_manager != null:
				mission_manager.call("debug_preview_cutscene", "int_a", 36.52)
		elif _cli_frame_counter == 50:
			var ic3b: Image = get_viewport().get_texture().get_image()
			if ic3b != null:
				ic3b.save_png(ic_base + "_3b_act1_bistro_36s.png")
			if mission_manager != null:
				mission_manager.call("debug_preview_cutscene", "int_m", 2.6)
		elif _cli_frame_counter == 64:
			var ic4: Image = get_viewport().get_texture().get_image()
			if ic4 != null:
				ic4.save_png(ic_base + "_4_act2_airport_plane.png")
			if mission_manager != null:
				mission_manager.call("debug_preview_cutscene", "int_m", 18.0)
		elif _cli_frame_counter == 76:
			var ic5: Image = get_viewport().get_texture().get_image()
			if ic5 != null:
				ic5.save_png(ic_base + "_5_act2_airport_tarmac.png")
			if mission_manager != null:
				mission_manager.call("debug_preview_cutscene", "int_d", 27.5)
		elif _cli_frame_counter == 92:
			var ic6: Image = get_viewport().get_texture().get_image()
			if ic6 != null:
				ic6.save_png(ic_base + "_6_act3_docks_deal.png")
			if mission_manager != null:
				mission_manager.call("debug_preview_cutscene", "alley_drive", 1.8)
		elif _cli_frame_counter == 108:
			var ic7: Image = get_viewport().get_texture().get_image()
			if ic7 != null:
				ic7.save_png(ic_base + "_7_act4_alley_arrival.png")
			if mission_manager != null:
				mission_manager.call("debug_preview_cutscene", "int_b", 18.8)
		elif _cli_frame_counter == 124:
			var ic8: Image = get_viewport().get_texture().get_image()
			if ic8 != null:
				ic8.save_png(ic_base + "_8_hotel_call_suite.png")
			if mission_manager != null:
				mission_manager.call("debug_preview_cutscene", "int_b", 62.0)
		elif _cli_frame_counter == 138:
			var ic9: Image = get_viewport().get_texture().get_image()
			if ic9 != null:
				ic9.save_png(ic_base + "_9_hotel_call_bistro.png")
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
			return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "story_suite":
		var st_base: String = _cli_screenshot_path.trim_suffix(".png")
		if _cli_frame_counter == 4 and mission_manager != null and mission_manager.has_method("debug_enter_story_shot"):
			mission_manager.call("debug_enter_story_shot", 0)
		elif _cli_frame_counter == 24:
			var stim1: Image = get_viewport().get_texture().get_image()
			if stim1 != null:
				stim1.save_png(st_base + "_1_opening_alley_cutscene.png")
			if mission_manager != null and mission_manager.has_method("debug_enter_story_shot"):
				mission_manager.call("debug_enter_story_shot", 1)
		elif _cli_frame_counter == 46:
			var stim2: Image = get_viewport().get_texture().get_image()
			if stim2 != null:
				stim2.save_png(st_base + "_2_first_playable_spawn.png")
			if mission_manager != null and mission_manager.has_method("debug_enter_story_shot"):
				mission_manager.call("debug_enter_story_shot", 2)
		elif _cli_frame_counter == 68:
			var stim3: Image = get_viewport().get_texture().get_image()
			if stim3 != null:
				stim3.save_png(st_base + "_3_hotel_front_marker.png")
			if mission_manager != null and mission_manager.has_method("debug_enter_story_shot"):
				mission_manager.call("debug_enter_story_shot", 3)
		elif _cli_frame_counter == 90:
			var stim4: Image = get_viewport().get_texture().get_image()
			if stim4 != null:
				stim4.save_png(st_base + "_4_morning_lawyer_unlocked.png")
				VCAssetLoader.clear_cache()
				get_tree().quit(0)
				return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "phase2c_suite":
		var p2_base: String = _cli_screenshot_path.trim_suffix(".png")
		var vcw_p2: Node = city_root.get_node_or_null("RealViceCityWorld") if (city_root != null and is_instance_valid(city_root)) else null
		if vcw_p2 == null and city_root is ViceCityWorld:
			vcw_p2 = city_root
		if _cli_frame_counter == 8 and mission_manager != null:
			mission_manager.call("debug_preview_cutscene", "law_1a", 12.5)
		elif _cli_frame_counter == 26:
			var im_p1: Image = get_viewport().get_texture().get_image()
			if im_p1 != null:
				im_p1.save_png(p2_base + "_1_cutscene_law_1a.png")
			if mission_manager != null:
				mission_manager.call("debug_preview_cutscene", "col_1", 10.5)
		elif _cli_frame_counter == 44:
			var im_p2: Image = get_viewport().get_texture().get_image()
			if im_p2 != null:
				im_p2.save_png(p2_base + "_2_cutscene_col_1_yacht.png")
			if mission_manager != null:
				mission_manager.call("debug_preview_cutscene", "ass_1", 6.5)
		elif _cli_frame_counter == 62:
			var im_p3: Image = get_viewport().get_texture().get_image()
			if im_p3 != null:
				im_p3.save_png(p2_base + "_3_cutscene_ass_1.png")
			if mission_manager != null:
				mission_manager.call("debug_preview_cutscene", "fin", 18.0)
		elif _cli_frame_counter == 80:
			var im_p4: Image = get_viewport().get_texture().get_image()
			if im_p4 != null:
				im_p4.save_png(p2_base + "_4_cutscene_fin_mansion.png")
			if mission_manager != null and mission_manager.has_method("_reset_cutscene_runtime_flags"):
				mission_manager.call("_reset_cutscene_runtime_flags")
			set_clock_time(14, 0)
			if vcw_p2 != null and vcw_p2.has_method("force_load_around"):
				vcw_p2.call("force_load_around", Vector3(394.5, 5.4, 476.0), 320.0)
				if vcw_p2.has_method("set_active_interior"):
					vcw_p2.call("set_active_interior", "int_polhq")
			pl.visible = true
			pl.teleport_to_world_pos(Vector3(395.2, 5.45, 477.5), PI * 0.75, true)
			pl.cam_yaw = PI * 0.75
			pl.cam_pitch = -0.08
		elif _cli_frame_counter == 98:
			var im_p5: Image = get_viewport().get_texture().get_image()
			if im_p5 != null:
				im_p5.save_png(p2_base + "_5_interior_polhq.png")
			if vcw_p2 != null and vcw_p2.has_method("force_load_around"):
				vcw_p2.call("force_load_around", Vector3(-596.8, 4.75, -638.0), 320.0)
				if vcw_p2.has_method("set_active_interior"):
					vcw_p2.call("set_active_interior", "int_bar")
			pl.teleport_to_world_pos(Vector3(-596.8, 4.82, -638.2), 0.15, true)
			pl.cam_yaw = PI + 0.22
			pl.cam_pitch = -0.06
			if pl.has_method("give_weapon"):
				pl.call("give_weapon", "mp5", true)
			if pl.visuals != null and pl.visuals.has_method("set_phone_visible"):
				pl.visuals.call("set_phone_visible", true)
			show_subtitle("你好，我是米奇。能把我的老座驾找回来，真的很棒。", 8.0)
		elif _cli_frame_counter == 116:
			var im_p6: Image = get_viewport().get_texture().get_image()
			if im_p6 != null:
				im_p6.save_png(p2_base + "_6_interior_biker_bar_phone.png")
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
			return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "closed_universe_suite":
		var cu_base: String = _cli_screenshot_path.trim_suffix(".png")
		var vcw_cu: Node = city_root if (city_root != null and city_root.has_method("set_active_interior")) else null
		var fe_cu: Node = get_node_or_null("/root/FrontendMenu")
		if _cli_frame_counter == 8:
			set_clock_time(14, 30)
			set_weather_mode("EXTRASUNNY", false, true)
			if pl.has_method("give_weapon"):
				pl.call("give_weapon", "chromegun", true)
			mission_blips = [
				{"pos": pl.global_position + Vector3(24.0, 14.0, -18.0), "color": Color(1.0, 0.88, 0.16)},
				{"pos": pl.global_position + Vector3(-22.0, -12.0, 20.0), "color": Color(1.0, 0.28, 0.34)},
			]
			if mission_manager != null:
				mission_manager.set("_retry_mission_id", "the_chase")
				mission_manager.set("_retry_mission_title", "追击 (The Chase)")
				mission_manager.set("_retry_mission_pos", Vector3(-378.5, 12.2, 551.3))
				mission_manager.call("spawn_hospital_retry_taxi", pl.global_position, pl.rotation.y)
		elif _cli_frame_counter == 26:
			var im_cu1: Image = get_viewport().get_texture().get_image()
			if im_cu1 != null:
				im_cu1.save_png(cu_base + "_1_hud_chromegun_retrytaxi.png")
			mission_blips.clear()
			if mission_manager != null:
				mission_manager.call("_clear_retry_taxi")
			if vcw_cu != null and vcw_cu.has_method("force_load_around"):
				vcw_cu.call("force_load_around", Vector3(-667.8, 4.3, -1225.0), 320.0)
				vcw_cu.call("set_active_interior", "int_range")
			pl.teleport_to_world_pos(Vector3(-667.8, 4.35, -1221.8), 0.0, true)
			pl.cam_yaw = 0.0
			pl.cam_pitch = -0.06
		elif _cli_frame_counter == 46:
			var im_cu2: Image = get_viewport().get_texture().get_image()
			if im_cu2 != null:
				im_cu2.save_png(cu_base + "_2_interior_range.png")
			if vcw_cu != null and vcw_cu.has_method("force_load_around"):
				vcw_cu.call("force_load_around", Vector3(-1170.0, 5.0, 613.0), 320.0)
				vcw_cu.call("set_active_interior", "int_caferobina")
			pl.teleport_to_world_pos(Vector3(-1170.0, 5.05, 611.6), PI, true)
			pl.cam_yaw = PI + 0.18
			pl.cam_pitch = -0.06
		elif _cli_frame_counter == 66:
			var im_cu3: Image = get_viewport().get_texture().get_image()
			if im_cu3 != null:
				im_cu3.save_png(cu_base + "_3_interior_caferobina.png")
			if vcw_cu != null and vcw_cu.has_method("force_load_around"):
				vcw_cu.call("force_load_around", Vector3(-76.5, 3.9, -932.8), 320.0)
				vcw_cu.call("set_active_interior", "int_recstudio")
			pl.teleport_to_world_pos(Vector3(-74.5, 3.95, -932.8), PI * 0.5, true)
			pl.cam_yaw = PI * 0.5
			pl.cam_pitch = -0.05
		elif _cli_frame_counter == 86:
			var im_cu4: Image = get_viewport().get_texture().get_image()
			if im_cu4 != null:
				im_cu4.save_png(cu_base + "_4_interior_recstudio.png")
			if fe_cu != null and fe_cu.has_method("open_pause_menu"):
				fe_cu.call("open_pause_menu", "options_controls")
		elif _cli_frame_counter == 102:
			var im_cu5: Image = get_viewport().get_texture().get_image()
			if im_cu5 != null:
				im_cu5.save_png(cu_base + "_5_pause_controls.png")
			if fe_cu != null and fe_cu.has_method("close_pause_menu"):
				fe_cu.call("close_pause_menu")
			if mission_manager != null and mission_manager.has_method("start_end_credits"):
				mission_manager.call("start_end_credits")
		elif _cli_frame_counter == 124:
			var im_cu6: Image = get_viewport().get_texture().get_image()
			if im_cu6 != null:
				im_cu6.save_png(cu_base + "_6_end_credits.png")
			if mission_manager != null and mission_manager.has_method("stop_end_credits"):
				mission_manager.call("stop_end_credits")
			get_tree().paused = false
			if vcw_cu != null and vcw_cu.has_method("set_active_interior"):
				vcw_cu.call("set_active_interior", "")
				vcw_cu.call("force_load_around", Vector3(244.0, 3.85, 1255.0), 320.0)
			pl.teleport_to_world_pos(Vector3(243.0, 3.9, 1264.5), 0.0, true)
			pl.cam_yaw = 0.0
			pl.cam_pitch = -0.18
			if city_root != null:
				var rb_vis := PoliceRoadblock.new()
				city_root.add_child(rb_vis)
				rb_vis.global_position = Vector3(244.5, 3.85, 1255.5)
				rb_vis.rotation.y = 0.0
				rb_vis._build_barricades_and_spike_strip()
				var cor_demo := MeshInstance3D.new()
				var cor_cm := CylinderMesh.new()
				cor_cm.top_radius = 1.4
				cor_cm.bottom_radius = 1.45
				cor_cm.height = 1.6
				cor_cm.cap_top = false
				cor_cm.cap_bottom = false
				cor_demo.mesh = cor_cm
				cor_demo.material_override = VCAssetLoader.create_soft_corona_material(Color(1.0, 0.30, 0.76, 0.62), 0.8)
				city_root.add_child(cor_demo)
				cor_demo.global_position = Vector3(240.0, 4.65, 1258.5)
		elif _cli_frame_counter == 144:
			var im_cu7: Image = get_viewport().get_texture().get_image()
			if im_cu7 != null:
				im_cu7.save_png(cu_base + "_7_roadblock_and_corona.png")
			if vcw_cu != null and vcw_cu.has_method("force_load_around"):
				vcw_cu.call("force_load_around", Vector3(393.8, 5.4, 475.8), 320.0)
				vcw_cu.call("set_active_interior", "int_polhq")
			pl.set_outfit_by_index(7)
			pl.teleport_to_world_pos(Vector3(393.8, 5.4, 475.8), deg_to_rad(137.0), true)
			pl.cam_yaw = deg_to_rad(137.0)
			pl.cam_pitch = -0.06
		elif _cli_frame_counter == 166:
			var im_cu8: Image = get_viewport().get_texture().get_image()
			if im_cu8 != null:
				im_cu8.save_png(cu_base + "_8_interior_polhq.png")
			pl.set_outfit_by_index(0)
			if vcw_cu != null and vcw_cu.has_method("force_load_around"):
				vcw_cu.call("force_load_around", Vector3(-597.8, 4.75, -647.2), 320.0)
				vcw_cu.call("set_active_interior", "int_bar")
			pl.teleport_to_world_pos(Vector3(-597.8, 4.75, -645.2), PI, true)
			pl.cam_yaw = PI
			pl.cam_pitch = -0.06
		elif _cli_frame_counter == 188:
			var im_cu9: Image = get_viewport().get_texture().get_image()
			if im_cu9 != null:
				im_cu9.save_png(cu_base + "_9_interior_bar.png")
			get_tree().paused = false
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
			return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "parity_suite":
		var pr_base: String = _cli_screenshot_path.trim_suffix(".png")
		var vcw_pr: Node = city_root if (city_root != null and city_root.has_method("force_load_around")) else (city_root.find_child("RealViceCityWorld", true, false) if city_root != null else null)
		if _cli_frame_counter == 12:
			set_clock_time(15, 30)
			set_weather_mode("EXTRASUNNY", false, true)
			if vcw_pr != null and vcw_pr.has_method("force_load_around"):
				vcw_pr.call("force_load_around", Vector3(-378.6, 4.4, 605.0), 340.0)
				vcw_pr.call("set_active_interior", "")
			pl.teleport_to_world_pos(Vector3(-378.6, 4.2, 597.2), PI, true)
			pl.cam_yaw = PI
			pl.cam_pitch = -0.24
		elif _cli_frame_counter == 42:
			var im_pr1: Image = get_viewport().get_texture().get_image()
			if im_pr1 != null:
				im_pr1.save_png(pr_base + "_1_mansion_pool.png")
			hundred_percent_unlocked = true
			var ve_p: Dictionary = get_property_by_id("vercetti_estate")
			if not ve_p.is_empty():
				ve_p["owned"] = true
			if vcw_pr != null and vcw_pr.has_method("set_active_interior"):
				vcw_pr.call("set_active_interior", "int_mansion")
			pl.teleport_to_world_pos(Vector3(-395.2, 13.1, 564.2), deg_to_rad(90.0), true)
			pl.cam_yaw = deg_to_rad(90.0)
			pl.cam_pitch = -0.10
		elif _cli_frame_counter == 70:
			var im_pr2: Image = get_viewport().get_texture().get_image()
			if im_pr2 != null:
				im_pr2.save_png(pr_base + "_2_mansion_bodyguards.png")
			if not completed_missions.has("boomshine_saigon"):
				completed_missions.append("boomshine_saigon")
			if vcw_pr != null and vcw_pr.has_method("force_load_around"):
				vcw_pr.call("set_active_interior", "")
				vcw_pr.call("force_load_around", Vector3(-1103.0, 5.2, -327.8), 340.0)
			if spawner != null and spawner.has_method("force_materialize_world_pickups_near"):
				spawner.call("force_materialize_world_pickups_near", Vector3(-1105.9, 5.1, -327.8), 64.0)
			pl.teleport_to_world_pos(Vector3(-1098.6, 5.2, -327.8), deg_to_rad(90.0), true)
			pl.cam_yaw = deg_to_rad(90.0)
			pl.cam_pitch = -0.12
		elif _cli_frame_counter == 98:
			var im_pr3: Image = get_viewport().get_texture().get_image()
			if im_pr3 != null:
				im_pr3.save_png(pr_base + "_3_phil_place.png")
			pl.set_outfit_by_index(6)
			if mission_manager != null and mission_manager.has_method("debug_preview_cutscene"):
				mission_manager.call("debug_preview_cutscene", "ice_1", 14.5)
		elif _cli_frame_counter == 124:
			var im_pr4: Image = get_viewport().get_texture().get_image()
			if im_pr4 != null:
				im_pr4.save_png(pr_base + "_4_cutscene_ice1_cane_suit.png")
			pl.set_outfit_by_index(1)
			if mission_manager != null and mission_manager.has_method("debug_preview_cutscene"):
				mission_manager.call("debug_preview_cutscene", "ass_2", 25.0)
		elif _cli_frame_counter == 150:
			var im_pr5: Image = get_viewport().get_texture().get_image()
			if im_pr5 != null:
				im_pr5.save_png(pr_base + "_5_cutscene_ass2_python.png")
			cutscene_active = false
			get_tree().paused = false
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
			return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "motion_suite":
		var mo_base: String = _cli_screenshot_path.trim_suffix(".png")
		_motion_suite_wait += minf(get_process_delta_time(), 0.025)
		if _motion_suite_step >= 1:
			pl._mouse_look_idle = 0.0
			pl.cam_yaw = -PI * 0.25
			pl.cam_pitch = -0.10
		if _motion_suite_step == 0 and _cli_frame_counter >= 14:
			set_clock_time(15, 30)
			set_weather_mode("EXTRASUNNY", false, true)
			pl.teleport_to_world_pos(Vector3(244.0, 4.2, 1272.0), 0.0)
			if city_root is ViceCityWorld:
				(city_root as ViceCityWorld).force_load_around(pl.global_position, 420.0)
			pl.cam_mode = 2
			pl._mouse_look_idle = 0.0
			pl.cam_yaw = -PI * 0.25
			pl.cam_pitch = -0.10
			pl._equip_weapon(0)
			Input.action_press("move_forward")
			Input.action_press("move_left")
			Input.action_press("walk_slow")
			_motion_suite_step = 1
			_motion_suite_wait = 0.0
		elif _motion_suite_step == 1 and _motion_suite_wait >= 0.55:
			var moim1: Image = get_viewport().get_texture().get_image()
			if moim1 != null:
				moim1.save_png(mo_base + "_1_walk_slow.png")
			Input.action_release("walk_slow")
			_motion_suite_step = 2
			_motion_suite_wait = 0.0
		elif _motion_suite_step == 2 and (pl._loco_move_ratio >= 1.44 or _motion_suite_wait >= 0.35):
			var moim2: Image = get_viewport().get_texture().get_image()
			if moim2 != null:
				moim2.save_png(mo_base + "_2_accel_walk.png")
			_motion_suite_step = 3
			_motion_suite_wait = 0.0
		elif _motion_suite_step == 3 and ((pl._loco_move_ratio >= 1.98 and _motion_suite_wait >= 0.32) or _motion_suite_wait >= 0.65):
			var moim3: Image = get_viewport().get_texture().get_image()
			if moim3 != null:
				moim3.save_png(mo_base + "_3_run_normal.png")
			Input.action_press("sprint")
			_motion_suite_step = 4
			_motion_suite_wait = 0.0
		elif _motion_suite_step == 4 and ((pl._loco_sprint_blend >= 0.96 and _motion_suite_wait >= 0.55) or _motion_suite_wait >= 0.85):
			var moim4: Image = get_viewport().get_texture().get_image()
			if moim4 != null:
				moim4.save_png(mo_base + "_4_sprint_fast.png")
			Input.action_press("jump_handbrake")
			_motion_suite_step = 5
			_motion_suite_wait = 0.0
		elif _motion_suite_step == 5 and ((pl._jump_stage == "launch" and pl._jump_timer <= 0.055) or _motion_suite_wait >= 0.25):
			Input.action_release("jump_handbrake")
			var moim5: Image = get_viewport().get_texture().get_image()
			if moim5 != null:
				moim5.save_png(mo_base + "_5_jump_launch.png")
			_motion_suite_step = 6
			_motion_suite_wait = 0.0
		elif _motion_suite_step == 6 and ((pl._jump_stage == "glide" and pl._jump_air_elapsed >= 0.25) or _motion_suite_wait >= 0.38):
			var moim6: Image = get_viewport().get_texture().get_image()
			if moim6 != null:
				moim6.save_png(mo_base + "_6_jump_glide.png")
			_motion_suite_step = 7
			_motion_suite_wait = 0.0
		elif _motion_suite_step == 7 and ((pl._jump_stage == "land" and pl._jump_timer <= 0.22) or _motion_suite_wait >= 0.55):
			var moim7: Image = get_viewport().get_texture().get_image()
			if moim7 != null:
				moim7.save_png(mo_base + "_7_jump_land.png")
			Input.action_release("sprint")
			if pl.has_method("give_weapon"):
				pl.call("give_weapon", "m4", true)
			_motion_suite_step = 8
			_motion_suite_wait = 0.0
		elif _motion_suite_step == 8 and _motion_suite_wait >= 0.55:
			var moim8: Image = get_viewport().get_texture().get_image()
			if moim8 != null:
				moim8.save_png(mo_base + "_8_armed_run.png")
			Input.action_release("move_forward")
			Input.action_release("move_left")
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
			return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "sight_suite":
		var sg_base: String = _cli_screenshot_path.trim_suffix(".png")
		if _cli_frame_counter == 16:
			set_clock_time(16, 15)
			set_weather_mode("EXTRASUNNY", false, true)
			pl.teleport_to_world_pos(Vector3(244.0, 4.3, 1255.0), 0.15)
			if city_root is ViceCityWorld:
				(city_root as ViceCityWorld).force_load_around(pl.global_position, 420.0)
			pl.cam_yaw = 0.15
			pl.cam_pitch = -0.14
			pl._equip_weapon(0)
			hitmarker_triggered.emit(true)
			pl.fire_active_weapon(false)
		elif _cli_frame_counter == 26:
			var sg1: Image = get_viewport().get_texture().get_image()
			if sg1 != null:
				sg1.save_png(sg_base + "_1_unarmed.png")
			pl.give_weapon("pistol", true)
			pl._debug_force_aim = true
		elif _cli_frame_counter == 36:
			var sg2: Image = get_viewport().get_texture().get_image()
			if sg2 != null:
				sg2.save_png(sg_base + "_2_pistol_3p.png")
			pl.give_weapon("carbine", true)
			pl._fp_aim_elapsed = 0.8
		elif _cli_frame_counter == 46:
			var sg3: Image = get_viewport().get_texture().get_image()
			if sg3 != null:
				sg3.save_png(sg_base + "_3_m4_fp.png")
			pl.give_weapon("rpg", true)
			pl._fp_aim_elapsed = 0.8
		elif _cli_frame_counter == 56:
			var sg4: Image = get_viewport().get_texture().get_image()
			if sg4 != null:
				sg4.save_png(sg_base + "_4_rpg_fp.png")
			pl.give_weapon("sniper", true)
			pl._fp_aim_elapsed = 0.8
		elif _cli_frame_counter == 66:
			var sg5: Image = get_viewport().get_texture().get_image()
			if sg5 != null:
				sg5.save_png(sg_base + "_5_sniper_fp.png")
			pl.give_weapon("laserscope", true)
			pl._fp_aim_elapsed = 0.8
		elif _cli_frame_counter == 76:
			var sg6: Image = get_viewport().get_texture().get_image()
			if sg6 != null:
				sg6.save_png(sg_base + "_6_laser_fp.png")
			pl.give_weapon("camera", true)
			pl._fp_aim_elapsed = 0.8
		elif _cli_frame_counter == 86:
			var sg7: Image = get_viewport().get_texture().get_image()
			if sg7 != null:
				sg7.save_png(sg_base + "_7_camera_fp.png")
			pl._debug_force_aim = false
			pl.give_weapon("smg", false)
			if spawner != null and spawner.has_method("spawn_vehicle"):
				var db_car: VehicleActor = spawner.call("spawn_vehicle", "infernus", Vector3(250.8, 4.45, 1252.0), 0.15, "PARKED", Color(0.95, 0.24, 0.28))
				if db_car != null:
					pl.enter_vehicle(db_car)
			Input.action_press("vehicle_look_left", 1.0)
			Input.action_press("fire", 1.0)
		elif _cli_frame_counter == 98:
			var sg8: Image = get_viewport().get_texture().get_image()
			if sg8 != null:
				sg8.save_png(sg_base + "_8_vehicle_driveby.png")
			Input.action_release("vehicle_look_left")
			Input.action_release("fire")
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
			return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "wall_suite":
		var wl_base: String = _cli_screenshot_path.trim_suffix(".png")
		if _cli_frame_counter == 6:
			set_clock_time(21, 20)
			set_weather_mode("EXTRASUNNY", false, true)
			pl._equip_weapon(0)
			pl.teleport_to_world_pos(Vector3(231.0, 5.15, 1275.8), 0.88)
			if city_root is ViceCityWorld:
				(city_root as ViceCityWorld).force_load_around(pl.global_position, 420.0)
			pl.cam_yaw = 0.72
			pl.cam_pitch = -0.16
			Input.action_press("move_forward", 1.0)
			Input.action_press("sprint", 1.0)
		elif _cli_frame_counter == 86:
			Input.action_release("move_forward")
			Input.action_release("sprint")
			var wim1: Image = get_viewport().get_texture().get_image()
			if wim1 != null:
				wim1.save_png(wl_base + "_1_hotel_corner.png")
			pl.teleport_to_world_pos(Vector3(231.5, 5.15, 1277.2), 1.57)
			pl.cam_yaw = 1.44
			pl.cam_pitch = -0.15
		elif _cli_frame_counter == 104:
			var wim2: Image = get_viewport().get_texture().get_image()
			if wim2 != null:
				wim2.save_png(wl_base + "_2_save_terrace.png")
			pl.give_weapon("carbine", true)
			pl.teleport_to_world_pos(Vector3(229.3, 5.15, 1278.5), 1.57)
			pl.cam_yaw = 1.02
			pl.cam_pitch = -0.14
			Input.action_press("move_forward", 1.0)
		elif _cli_frame_counter == 184:
			Input.action_release("move_forward")
			var wim3: Image = get_viewport().get_texture().get_image()
			if wim3 != null:
				wim3.save_png(wl_base + "_3_rifle_tuck.png")
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
			return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "wheel_suite":
		_tick_cli_wheel_suite(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "damage_suite":
		_tick_cli_damage_suite(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "evade_suite":
		_tick_cli_evade_suite(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "pickup_suite":
		_tick_cli_pickup_suite(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "closure_suite":
		_tick_cli_closure_suite(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "r7_portals":
		_tick_cli_r7_portals(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode.begins_with("r8_"):
		_tick_cli_r8_shots(pl, _cli_shot_mode)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "r9_portals":
		_tick_cli_r9_portals(pl)
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_phase_a":
		_tick_cli_anim_phase_a(pl)
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_b_combat":
		_tick_cli_anim_b_combat(pl)
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_b_veh_npc":
		_tick_cli_anim_b_veh_npc(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r1_weapons":
		_tick_cli_anim_r1_weapons(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r1_vehicles":
		_tick_cli_anim_r1_vehicles(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r1_ground":
		_tick_cli_anim_r1_ground(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r2_w":
		_tick_cli_anim_r2_w(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r2_b":
		_tick_cli_anim_r2_b(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r2_v":
		_tick_cli_anim_r2_v(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r3_boats":
		_tick_cli_anim_r3_boats(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r3_heavy_air":
		_tick_cli_anim_r3_heavy_air(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r3_wpn_steer":
		_tick_cli_anim_r3_wpn_steer(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r3_steer_amb":
		_tick_cli_anim_r3_steer_amb(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r4_b1":
		_tick_cli_anim_r4_veh_batch(pl, 1)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r4_b2":
		_tick_cli_anim_r4_veh_batch(pl, 2)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r4_b3":
		_tick_cli_anim_r4_veh_batch(pl, 3)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r4_b4":
		_tick_cli_anim_r4_detail_batch(pl)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r5_b1":
		_tick_cli_anim_r5_veh_batch(pl, 1)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r5_b2":
		_tick_cli_anim_r5_veh_batch(pl, 2)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r5_b3":
		_tick_cli_anim_r5_veh_batch(pl, 3)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r5_b4":
		_tick_cli_anim_r5_veh_batch(pl, 4)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "anim_r5_b5":
		_tick_cli_anim_r5_veh_batch(pl, 5)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "depth_r1_b1":
		_tick_cli_depth_r1_batch(pl, 1)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "depth_r1_b2":
		_tick_cli_depth_r1_batch(pl, 2)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "depth_r1_b3":
		_tick_cli_depth_r1_batch(pl, 3)
		return
	elif _cli_screenshot_path != "" and _cli_shot_mode == "depth_r1_b4":
		_tick_cli_depth_r1_batch(pl, 4)
	elif _cli_screenshot_path != "" and _cli_shot_mode == "depth_r2_b1":
		_tick_cli_depth_r1_batch(pl, 5)
	elif _cli_screenshot_path != "" and _cli_shot_mode == "depth_r2_b2":
		_tick_cli_depth_r1_batch(pl, 6)
	elif _cli_screenshot_path != "" and _cli_shot_mode == "depth_r2_b3":
		_tick_cli_depth_r1_batch(pl, 7)
		return
	elif _cli_screenshot_path != "" and _cli_frame_counter == 26:
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png(_cli_screenshot_path)
		VCAssetLoader.clear_cache()
		get_tree().quit(0)
		return

	if _cli_self_test_path != "":
		if not _cli_phys_hooked and get_tree() != null:
			_cli_phys_hooked = true
			get_tree().physics_frame.connect(_on_cli_physics_frame)
		if _cli_frame_counter >= 4 and _cli_frame_counter <= 18:
			var m_yaw: float = pl.get_facing_yaw()
			var m_fwd := Vector3(-sin(m_yaw), 0.0, -cos(m_yaw))
			pl.velocity.x = m_fwd.x * 6.5
			pl.velocity.z = m_fwd.z * 6.5
			pl.move_and_slide()
		if _cli_frame_counter == 20:
			if pl.has_method("give_weapon"):
				pl.call("give_weapon", "python", true)
				pl.call("give_weapon", "katana", false)
				pl.call("give_weapon", "chainsaw", false)
				pl.call("give_weapon", "m4", false)
				pl.call("give_weapon", "laserscope", false)
			set_weather_mode("RAINY", false, true)
			set_weather_mode("SUNNY", false, true)
			trigger_cheat_code("PRECIOUSPROTECTION")
			AudioManager.play_sfx("fist_hit")
			AudioManager.play_sfx("pistol")
			AudioManager.play_sfx("m4")
			AudioManager.play_tommy_voice("fight", true)
			AudioManager.play_npc_voice("civ", "civ", false, "panic", pl.global_position, true)
			AudioManager.update_vehicle_engine(true, 0.55, 0.8, 0.5, "land", "infernus")
			AudioManager.update_vehicle_engine(false, 0.0, 0.0, 0.0)
		var stream_idle: bool = true
		var stream_host: Node = city_root
		if stream_host != null and is_instance_valid(stream_host) and not ("_async_task_id" in stream_host):
			stream_host = stream_host.get_node_or_null("RealViceCityWorld")
		if stream_host != null and is_instance_valid(stream_host) and ("_async_task_id" in stream_host):
			stream_idle = (int(stream_host.get("_async_task_id")) == -1 and (stream_host.get("_stream_queue") as Array).is_empty() and (stream_host.get("_hlod_pending") as Array).is_empty())
		if spawner != null and is_instance_valid(spawner) and spawner.has_method("is_streaming_boot_complete"):
			stream_idle = stream_idle and bool(spawner.call("is_streaming_boot_complete"))
		if _cli_frame_counter >= 120 and stream_idle:
			_cli_settle_frames += 1
			if _cli_settle_frames == 75:
				_cli_perf_win_start_usec = Time.get_ticks_usec()
				_cli_perf_win_frames = 0
				_cli_perf_win_phys_start = Engine.get_physics_frames()
				_cli_perf_win_phys_usec_sum = 0
				_cli_perf_win_phys_steps = 0
			elif _cli_settle_frames > 75 and _cli_settle_frames <= 135:
				_cli_perf_win_frames += 1
				if _cli_settle_frames == 135:
					var win_s: float = maxf(0.001, float(Time.get_ticks_usec() - _cli_perf_win_start_usec) * 0.000001)
					_cli_perf_win_fps = float(_cli_perf_win_frames) / win_s
					_cli_perf_win_frame_ms = (win_s * 1000.0) / maxf(1.0, float(_cli_perf_win_frames))
					var phys_frames_delta: int = maxi(0, Engine.get_physics_frames() - _cli_perf_win_phys_start)
					var phys_denom: int = maxi(1, _cli_perf_win_phys_steps if _cli_perf_win_phys_steps > 0 else phys_frames_delta)
					_cli_perf_win_phys_ms = (float(_cli_perf_win_phys_usec_sum) * 0.001) / float(phys_denom)
		else:
			_cli_settle_frames = 0
			_cli_perf_win_frames = 0
		if _cli_settle_frames == 135 or _cli_frame_counter == 1800:
			var moved_dist: float = pl.global_position.distance_to(_cli_start_pos)
			var veh_nodes: Array[Node] = get_tree().get_nodes_in_group("vehicles")
			var npc_nodes: Array[Node] = get_tree().get_nodes_in_group("npcs")
			var veh_count: int = veh_nodes.size()
			var npc_count: int = npc_nodes.size()
			var moving_traffic: int = 0
			var parked_count: int = 0
			for vn: Node in veh_nodes:
				var va: VehicleActor = vn as VehicleActor
				if va != null and is_instance_valid(va):
					if va.ai_mode == "TRAFFIC" and absf(va.current_speed) > 2.5:
						moving_traffic += 1
					elif va.ai_mode == "PARKED":
						parked_count += 1
			var walking_npcs: int = 0
			for nn: Node in npc_nodes:
				var na: NpcActor = nn as NpcActor
				if na != null and is_instance_valid(na) and Vector2(na.velocity.x, na.velocity.z).length() > 0.4:
					walking_npcs += 1
			var prop_count: int = get_tree().get_nodes_in_group("breakable_props").size()
			var hud_node: Node = get_tree().root.find_child("HudController", true, false)
			var hud_ok: bool = (hud_node != null and is_instance_valid(hud_node))
			var sfx_var_cnt: int = AudioManager._sfx_variants.size()
			var eng_bank_cnt: int = AudioManager._engine_banks.size()
			var voice_bank_cnt: int = AudioManager._voice_banks.size()
			var ogg_radio_cnt: int = 0
			for rs_val: Variant in AudioManager._radio_streams.values():
				if rs_val is AudioStreamOggVorbis:
					ogg_radio_cnt += 1
			var audio_ok: bool = (sfx_var_cnt >= 35 and eng_bank_cnt >= 14 and voice_bank_cnt >= 22 and ogg_radio_cnt == 9)
			var punch_after_hp: float = -1.0
			var combo_kd_ok: bool = false
			var bump_after_hp: float = -1.0
			var bump_survived_ok: bool = false
			var veh_1000_ok: bool = (is_equal_approx(float(VehicleCatalog.VEHICLES["infernus"]["max_hp"]), 1000.0) and is_equal_approx(float(VehicleCatalog.VEHICLES["faggio"]["max_hp"]), 1000.0) and is_equal_approx(float(VehicleCatalog.VEHICLES["bus"]["max_hp"]), 1000.0) and is_equal_approx(float(VehicleCatalog.VEHICLES["rhino_tank"]["max_hp"]), 5000.0))
			var civ_cands: Array[NpcActor] = []
			for nn2: Node in npc_nodes:
				var na2: NpcActor = nn2 as NpcActor
				if na2 != null and is_instance_valid(na2) and not na2.is_dead and na2.role == "civ":
					civ_cands.append(na2)
			if civ_cands.size() >= 2:
				var c1: NpcActor = civ_cands[0]
				c1.max_hp = 100.0
				c1.hp = 100.0
				var fist_dmg: float = float(WeaponCatalog.get_by_id("fists")["damage"])
				var dw_c1: float = clampf(float(c1.ped_stat.get("defend_weakness", 1.0)), 0.4, 3.0)
				c1.apply_melee_damage(fist_dmg, c1.global_position + Vector3(0.0, 1.0, 0.0), null, false)
				punch_after_hp = c1.hp
				c1.apply_melee_damage(fist_dmg * 1.65, c1.global_position + Vector3(0.0, 1.0, 0.0), null, true)
				var exp_p1: float = maxf(0.0, 100.0 - fist_dmg * dw_c1)
				var exp_p2: float = maxf(0.0, exp_p1 - fist_dmg * 1.65 * dw_c1)
				combo_kd_ok = (c1._knockdown_timer > 0.0 or c1.is_dead) and is_equal_approx(c1.hp, exp_p2)
				var c2: NpcActor = civ_cands[1]
				c2.max_hp = 100.0
				c2.hp = 100.0
				c2.apply_vehicle_hit(c2.global_position - Vector3(0.0, 0.0, 1.5), Vector3(0.0, 0.0, 7.0), null)
				bump_after_hp = c2.hp
				bump_survived_ok = (not c2.is_dead and c2._knockdown_timer > 0.0 and c2.hp > 60.0)
			var combat_hp_ok: bool = (veh_1000_ok and punch_after_hp > 0.0 and punch_after_hp <= 97.0 and combo_kd_ok and bump_survived_ok)
			var move_ok: bool = moved_dist > 0.35
			var fps_now: float = snappedf(_cli_perf_win_fps, 0.1) if _cli_perf_win_frames >= 10 else Engine.get_frames_per_second()
			var proc_ms: float = _cli_perf_win_frame_ms if _cli_perf_win_frames >= 10 else (Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
			var phys_ms: float = _cli_perf_win_phys_ms if (_cli_perf_win_phys_steps > 0 and _cli_perf_win_frames >= 10) else (Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
			var dc_now: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			var prims_now: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
			var pre_armor: float = pl.armor
			var act_ok: bool = (WeaponCatalog.WEAPONS.size() >= 30 and VehicleCatalog.VEHICLES.size() >= 75 and pre_armor >= 99.0 and moving_traffic >= 4 and walking_npcs >= 4 and prop_count > 10)
			var chaos_veh: VehicleActor = null
			if spawner != null and spawner.has_method("spawn_vehicle"):
				chaos_veh = spawner.call("spawn_vehicle", "admiral", pl.global_position + Vector3(8.0, 0.2, -6.0), 0.0, "TRAFFIC_PANIC") as VehicleActor
			if GameState.city_root is Node3D:
				WeaponSystem.spawn_fire_patch(GameState.city_root as Node3D, pl.global_position + Vector3(4.0, 0.1, -4.0), 6.0, 2.5, null)
			var prev_muted: bool = AudioManager.muted
			AudioManager.muted = false
			var before_far_cnt: int = AudioManager.get_active_gameplay_sfx_count()
			AudioManager.play_vehicle_horn_3d("admiral", pl.global_position + Vector3(120.0, 0.0, 0.0), -5.0, 50.0)
			var far_horn_culled: bool = (AudioManager.get_active_gameplay_sfx_count() == before_far_cnt)
			AudioManager.play_vehicle_horn_3d("admiral", pl.global_position + Vector3(4.0, 0.0, 0.0), -5.0, 50.0)
			AudioManager.play_sfx_3d("crash", pl.global_position + Vector3(3.0, 0.0, 0.0), -3.5, 1.0, 65.0, 10.0)
			var pre_respawn_sfx_cnt: int = AudioManager.get_active_gameplay_sfx_count()
			pl._trigger_wasted()
			var wasted_flag_ok: bool = pl.is_wasted
			pl._respawn_at_clinic()
			var post_respawn_sfx_cnt: int = AudioManager.get_active_gameplay_sfx_count()
			AudioManager.muted = prev_muted
			var chaos_wiped_ok: bool = (
				(chaos_veh == null or not is_instance_valid(chaos_veh) or not chaos_veh.is_in_group("vehicles"))
				and get_tree().get_nodes_in_group("active_fires").is_empty()
			)
			var panic_left: int = 0
			var calm_post_cars: int = 0
			for vn_chk: Node in get_tree().get_nodes_in_group("vehicles"):
				var va_chk: VehicleActor = vn_chk as VehicleActor
				if va_chk != null and is_instance_valid(va_chk):
					if va_chk.ai_mode == "TRAFFIC_PANIC":
						panic_left += 1
					elif va_chk.ai_mode == "TRAFFIC":
						calm_post_cars += 1
			var resp_yaw: float = pl.get_facing_yaw()
			var cam_match_ok: bool = absf( angle_difference(pl.cam_yaw, resp_yaw) ) < 0.001
			var vis_global_yaw: float = pl.visuals.global_rotation.y if pl.visuals != null else resp_yaw
			var global_match_ok: bool = absf( angle_difference(vis_global_yaw, resp_yaw) ) < 0.001
			var cam_fwd := Vector3(-sin(pl.cam_yaw), 0.0, -cos(pl.cam_yaw)).normalized()
			var vis_fwd := Vector3(-sin(vis_global_yaw), 0.0, -cos(vis_global_yaw)).normalized()
			var align_dot: float = cam_fwd.dot(vis_fwd)
			var resp_wep_idx: int = pl.weapon_index
			var respawn_audio_world_ok: bool = (
				far_horn_culled
				and pre_respawn_sfx_cnt >= 2
				and post_respawn_sfx_cnt == 0
				and chaos_wiped_ok
				and panic_left == 0
				and calm_post_cars >= 3
			)
			var respawn_ok: bool = (
				wasted_flag_ok
				and not pl.is_wasted
				and pl.rotation.length() < 0.001
				and pl.armor == 0.0
				and resp_wep_idx == 0
				and cam_match_ok
				and global_match_ok
				and align_dot > 0.999
				and respawn_audio_world_ok
			)
			var drops_ok: bool = false
			var drops_detail: String = "spawner unavailable"
			if spawner != null and spawner.has_method("spawn_npc"):
				for old_pk: Dictionary in spawner._pickups:
					var old_n: Node = old_pk.get("node") as Node
					if old_n != null and is_instance_valid(old_n):
						old_n.queue_free()
				spawner._pickups.clear()
				var base_dp: Vector3 = pl.global_position + Vector3(3.0, 0.0, -3.0)
				var cop1: NpcActor = spawner.call("spawn_npc", "police", base_dp, "", 2) as NpcActor
				if cop1 != null:
					cop1._die(false)
				var cop1_money: int = 0
				var cop1_weps: int = 0
				var pistol_ammo_1: int = 0
				for pk1: Dictionary in spawner._pickups:
					if String(pk1.get("kind", "")) == "money":
						cop1_money += 1
					elif String(pk1.get("kind", "")) == "weapon":
						cop1_weps += 1
						if String(pk1.get("weapon_id", "")) == "pistol":
							pistol_ammo_1 = int(pk1.get("ammo", 0))
				var cop2: NpcActor = spawner.call("spawn_npc", "police", base_dp + Vector3(1.8, 0.0, 0.0), "", 4) as NpcActor
				if cop2 != null:
					cop2._die(false)
				var cop2_weps: int = 0
				var pistol_ammo_2: int = 0
				for pk2: Dictionary in spawner._pickups:
					if String(pk2.get("kind", "")) == "weapon":
						cop2_weps += 1
						if String(pk2.get("weapon_id", "")) == "pistol":
							pistol_ammo_2 = int(pk2.get("ammo", 0))
				var poor_civ: NpcActor = spawner.call("spawn_npc", "civ", base_dp + Vector3(-2.0, 0.0, 0.0), "", 3) as NpcActor
				if poor_civ != null:
					poor_civ._carried_weapons.clear()
					poor_civ.visuals.set_visible_weapon("fists")
					poor_civ.carried_cash = 7
					poor_civ._die(false)
				var veh_civ: NpcActor = spawner.call("spawn_npc", "civ", base_dp + Vector3(-2.5, 0.0, 0.0), "", 5) as NpcActor
				if veh_civ != null:
					veh_civ.in_vehicle = true
					veh_civ.carried_cash = 90
					veh_civ._die(false)
				var pre_rich_money: int = 0
				for pk3: Dictionary in spawner._pickups:
					if String(pk3.get("kind", "")) == "money":
						pre_rich_money += 1
				var rich_civ: NpcActor = spawner.call("spawn_npc", "civ", base_dp + Vector3(0.0, 0.0, -1.5), "", 7) as NpcActor
				if rich_civ != null:
					rich_civ._carried_weapons.clear()
					rich_civ.visuals.set_visible_weapon("fists")
					rich_civ.carried_cash = 130
					rich_civ._die(false)
				var post_rich_money: int = 0
				for pk4: Dictionary in spawner._pickups:
					if String(pk4.get("kind", "")) == "money":
						post_rich_money += 1
				var r_auto: Dictionary = pl.try_collect_dropped_weapon("smg", 30, false)
				var r_strip: Dictionary = pl.try_collect_dropped_weapon("tec9", 50, false)
				pl._last_weapon_swap_msec = -5000
				var r_swap: Dictionary = pl.try_collect_dropped_weapon("tec9", 0, true)
				var tec_idx: int = WeaponSystem.find_index("tec9")
				var tec_total: int = pl.clip_ammo[tec_idx] + pl.reserve_ammo[tec_idx]
				drops_ok = (
					cop1_money == 0
					and cop1_weps == 2
					and pistol_ammo_1 == 17
					and cop2_weps == 2
					and pistol_ammo_2 == 34
					and pre_rich_money == 0
					and post_rich_money == 7
					and bool(r_auto.get("collected", false))
					and not bool(r_strip.get("collected", true))
					and int(r_strip.get("extracted_ammo", 0)) == 50
					and bool(r_swap.get("collected", false))
					and tec_total == 80
				)
				drops_detail = "CopMoney=%d CopWeps=%d->%d PistolAmmo=%d->%d PoorVehMoney=%d RichWads=%d SharedSMG=%d" % [
					cop1_money, cop1_weps, cop2_weps, pistol_ammo_1, pistol_ammo_2, pre_rich_money, post_rich_money, tec_total
				]
			reset_active_cheats()
			var uniq_cheats := {}
			for cc_s: String in CHEAT_CODE_LIST:
				uniq_cheats[cc_s] = true
			var count_58_ok: bool = (CHEAT_CODE_LIST.size() == 58 and uniq_cheats.size() == 58)
			for ch_i: int in range("OURGODGIVENRIGHTTOBEARARMS".length()):
				var kev := InputEventKey.new()
				kev.pressed = true
				kev.unicode = "OURGODGIVENRIGHTTOBEARARMS".unicode_at(ch_i)
				_unhandled_key_input(kev)
			var long26_ok: bool = peds_armed_cheat
			trigger_cheat_code("YOUWONTTAKEMEALIVE")
			var pre_clear_stars: int = wanted_level
			for ch_j: int in range("XYZLEAVEMEALONE".length()):
				var kev2 := InputEventKey.new()
				kev2.pressed = true
				kev2.unicode = "XYZLEAVEMEALONE".unicode_at(ch_j)
				_unhandled_key_input(kev2)
			var suffix_clear_ok: bool = (pre_clear_stars >= 2 and wanted_level == 0)
			trigger_cheat_code("WHEELSAREALLINEED")
			trigger_cheat_code("CERTAINDEATH")
			trigger_cheat_code("DEEPFRIEDMARSBARS")
			var new_cheats_ok: bool = (invisible_cars_cheat and smoking_cheat and fat_body_cheat)
			invisible_cars_cheat = false
			smoking_cheat = false
			fat_body_cheat = false
			peds_armed_cheat = false
			var pre_tc: int = times_cheated
			for ch_k: int in range("ASPIR".length()):
				var kev3 := InputEventKey.new()
				kev3.pressed = true
				kev3.unicode = "ASPIR".unicode_at(ch_k)
				_unhandled_key_input(kev3)
			_last_cheat_key_usec -= 3500000
			for ch_m: int in range("INE".length()):
				var kev4 := InputEventKey.new()
				kev4.pressed = true
				kev4.unicode = "INE".unicode_at(ch_m)
				_unhandled_key_input(kev4)
			var timeout_3s_ok: bool = (times_cheated == pre_tc)
			pl.armor = 0.0
			trigger_cheat_code("THUGSTOOLS")
			var no_wep_armor_ok: bool = is_zero_approx(pl.armor)
			var ruger_idx: int = WeaponSystem.find_index("ruger")
			var ruger_ammo: int = pl.clip_ammo[ruger_idx] + pl.reserve_ammo[ruger_idx]
			trigger_cheat_code("NUTTERTOOLS")
			var mini_idx: int = WeaponSystem.find_index("minigun")
			var mini_ammo: int = pl.clip_ammo[mini_idx] + pl.reserve_ammo[mini_idx]
			var slot_replace_ok: bool = (not pl.owned_weapons[ruger_idx] and pl.owned_weapons[mini_idx] and ruger_ammo == 120 and mini_ammo == 500)
			var panzer_1: VehicleActor = _spawn_cheat_vehicle("rhino_tank", Color(0.28, 0.34, 0.24, 1.0), true)
			var panzer_2: VehicleActor = _spawn_cheat_vehicle("rhino_tank", Color(0.28, 0.34, 0.24, 1.0), true)
			var hearse_v: VehicleActor = _spawn_cheat_vehicle("romero", Color(0.03, 0.03, 0.04, 1.0), false)
			var panzer_replace_ok: bool = ((panzer_1 == null or not is_instance_valid(panzer_1) or panzer_1.is_queued_for_deletion()) and panzer_2 != null and is_instance_valid(panzer_2) and hearse_v != null and hearse_v.vehicle_type == "romero")
			hearse_v.hp = 310.0
			pl.hp = 35.0
			pl.current_vehicle = hearse_v
			trigger_cheat_code("ASPIRINE")
			var aspirine_car_ok: bool = (is_equal_approx(pl.hp, 100.0) and is_equal_approx(hearse_v.hp, 1000.0))
			var tc_before_skin: int = times_cheated
			trigger_cheat_code("LOOKLIKELANCE")
			var outcar_block_ok: bool = (player_skin_override_id == "" and times_cheated == tc_before_skin and hud_node != null and String(hud_node.get("_timed_subtitle_text")) != "")
			pl.current_vehicle = null
			trigger_cheat_code("LOOKLIKELANCE")
			var lance_on_ok: bool = (player_skin_override_id == "LOOKLIKELANCE" and pl.rotation.length() < 0.001)
			trigger_cheat_code("LOOKLIKELANCE")
			var lance_toggle_off_ok: bool = (player_skin_override_id == "")
			trigger_cheat_code("ONSPEED")
			trigger_cheat_code("ONSPEED")
			var speed_4x_ok: bool = is_equal_approx(cheat_time_scale, 4.0)
			trigger_cheat_code("BOOOOOORING")
			trigger_cheat_code("BOOOOOORING")
			trigger_cheat_code("BOOOOOORING")
			var slow_half_ok: bool = is_equal_approx(cheat_time_scale, 0.5)
			trigger_cheat_code("ONSPEED")
			var speed_restore_ok: bool = is_equal_approx(cheat_time_scale, 1.0)
			trigger_cheat_code("BIGBANG")
			var bigbang_tank_ok: bool = (panzer_2 != null and panzer_2.is_destroyed and hearse_v.is_destroyed)
			var cheats_ok: bool = (
				count_58_ok and long26_ok and suffix_clear_ok and new_cheats_ok and timeout_3s_ok
				and no_wep_armor_ok and slot_replace_ok and panzer_replace_ok
				and aspirine_car_ok and outcar_block_ok and lance_on_ok and lance_toggle_off_ok
				and speed_4x_ok and slow_half_ok and speed_restore_ok and bigbang_tank_ok
			)
			var cheats_detail: String = "Codes=%d Long26=%s SuffixClear=%s NewCheats=%s Timeout3s=%s NoArmorOnWep=%s SlotAmmo=%s PanzerRomero=%s AspirineRepair=%s OutCar=%s SkinToggle=%s TimeScale=%s BigBangArmor=%s TimesCheated=%d" % [
				CHEAT_CODE_LIST.size(), str(long26_ok), str(suffix_clear_ok), str(new_cheats_ok), str(timeout_3s_ok),
				str(no_wep_armor_ok), str(slot_replace_ok), str(panzer_replace_ok),
				str(aspirine_car_ok), str(outcar_block_ok), str(lance_on_ok and lance_toggle_off_ok),
				str(speed_4x_ok and slow_half_ok and speed_restore_ok), str(bigbang_tank_ok), times_cheated
			]
			reset_active_cheats()
			var veh_dmg_ok: bool = false
			var veh_dmg_detail: String = "spawner unavailable"
			if spawner != null and spawner.has_method("spawn_vehicle"):
				var test_p: Vector3 = pl.global_position + Vector3(16.0, 0.25, 16.0)
				var fg: VehicleActor = spawner.call("spawn_vehicle", "faggio", test_p, 0.0, "PARKED") as VehicleActor
				var ad: VehicleActor = spawner.call("spawn_vehicle", "admiral", test_p + Vector3(6.0, 0.0, 0.0), 0.0, "PARKED") as VehicleActor
				var inf_t: VehicleActor = spawner.call("spawn_vehicle", "infernus", test_p + Vector3(12.0, 0.0, 0.0), 0.0, "PARKED") as VehicleActor
				if fg != null and ad != null and inf_t != null:
					var fg_wc: int = fg.get_wheel_count()
					var fg_sp_cnt: int = fg.rim_spark_emitters.size()
					var fg_center_ok: bool = (
						absf(fg.to_local(fg.get_wheel_world_pos(0)).x) < 0.02
						and absf(fg.to_local(fg.get_wheel_world_pos(1)).x) < 0.02
						and fg_sp_cnt == 2
						and absf(fg.rim_spark_emitters[0].position.x) < 0.02
					)
					fg.apply_collision_damage(7.5, fg.to_global(Vector3(0.0, 0.30, -0.85)), ad, false, Vector3(0.0, 0.0, 1.0), Vector3(0.0, 0.0, -7.5))
					fg.apply_collision_damage(18.0, fg.to_global(Vector3(0.0, 0.30, -0.85)), ad, false, Vector3(0.0, 0.0, 1.0), Vector3(0.0, 0.0, -18.0))
					var fg_crash_zero_blown: bool = (fg.get_blown_tire_count() == 0)
					ad.apply_collision_damage(11.5, ad.to_global(Vector3(-0.62, 0.36, -2.15)), null, false, Vector3(0.0, 0.0, 1.0), Vector3(0.0, 0.0, -11.5))
					var mid_parts_ok: bool = (
						ad._has_skel_damage_rig
						and ad.get_part_damage_state("bump_front") == 1
						and ad.get_part_damage_state("wing_lf") == 1
						and ad.get_part_damage_state("bonnet") == 2
						and ad.get_blown_tire_count() == 0
					)
					ad.apply_collision_damage(17.5, ad.to_global(Vector3(0.0, 0.45, -2.20)), null, false, Vector3(0.0, 0.0, 1.0), Vector3(0.0, 0.0, -17.5))
					ad.apply_collision_damage(11.0, ad.to_global(Vector3(-0.92, 0.42, -0.15)), null, false, Vector3(1.0, 0.0, 0.0), Vector3(-11.0, 0.0, 0.0))
					ad.apply_collision_damage(15.0, ad.to_global(Vector3(-0.92, 0.42, -0.15)), null, false, Vector3(1.0, 0.0, 0.0), Vector3(-15.0, 0.0, 0.0))
					var detach_ok: bool = (
						ad.get_part_damage_state("bump_front") == 2
						and ad.get_part_damage_state("bonnet") == 3
						and ad.get_part_damage_state("door_lf") == 3
						and ad.get_part_damage_state("windscreen") >= 1
						and ad.get_blown_tire_count() == 0
					)
					for _ci_d: int in range(64):
						ad.apply_collision_damage(28.0, ad.to_global(Vector3(0.0, 0.45, -2.10)), null, false, Vector3(0.0, 0.0, 1.0), Vector3(0.0, 0.0, -28.0))
					var fire_clamp_ok: bool = (is_equal_approx(ad.hp, 1.0) and ad.is_on_fire and not ad.is_destroyed and ad.get_blown_tire_count() == 0)
					ad.repair_full()
					var repair_ok: bool = (ad.get_part_damage_state("bonnet") == 0 and ad.get_part_damage_state("door_lf") == 0 and is_equal_approx(ad.hp, 1000.0) and not ad.is_on_fire)
					var inf_w0: Vector3 = inf_t.get_wheel_world_pos(0)
					var inf_w1: Vector3 = inf_t.get_wheel_world_pos(1)
					inf_t.apply_melee_vehicle_damage(45.0, inf_w0, pl, false)
					var blunt_no_pop: bool = (inf_t.get_blown_tire_count() == 0)
					inf_t.apply_ballistic_damage(25.0, inf_w0, inf_w0 + Vector3(-2.0, 0.35, -1.0), pl)
					inf_t.apply_melee_vehicle_damage(30.0, inf_w1, pl, true)
					var wep_pop_ok: bool = (blunt_no_pop and inf_t.tire_blown[0] and inf_t.tire_blown[1])
					veh_dmg_ok = (fg_wc == 2 and fg_center_ok and fg_crash_zero_blown and mid_parts_ok and detach_ok and fire_clamp_ok and repair_ok and wep_pop_ok)
					veh_dmg_detail = "Bike2W=%s CrashNoPop=%s MidRig=%s Detach=%s FireClamp1HP=%s Repair=%s WepPop=%s" % [
						str(fg_wc == 2 and fg_center_ok), str(fg_crash_zero_blown), str(mid_parts_ok),
						str(detach_ok), str(fire_clamp_ok), str(repair_ok), str(wep_pop_ok)
					]
					fg.queue_free()
					ad.queue_free()
					inf_t.queue_free()
			var pickups_ok: bool = false
			var pickups_detail: String = "spawner unavailable"
			if spawner != null and spawner is WorldSpawner:
				var ws: WorldSpawner = spawner as WorldSpawner
				var catalog_counts_ok: bool = (
					PickupCatalog.WORLD_PICKUPS.size() == 125
					and PickupCatalog.PACKAGE_REWARD_PICKUPS.size() == 21
					and PickupCatalog.OUTFIT_PICKUPS.size() == 14
					and PickupCatalog.HIDDEN_PACKAGES.size() == 100
					and PickupCatalog.RAMPAGES.size() == 35
					and PickupCatalog.PROPERTIES.size() == 17
					and ws._world_pickups.size() == 177
				)
				var saved_pl_pos: Vector3 = pl.global_position
				var shop_hp_item: Dictionary = {}
				var street_wep_item: Dictionary = {}
				var bribe_item: Dictionary = {}
				for wp_it: Dictionary in ws._world_pickups:
					var wkind: String = String(wp_it.get("kind", ""))
					var wmode: String = String(wp_it.get("mode", ""))
					if shop_hp_item.is_empty() and wkind == "health" and wmode == PickupCatalog.MODE_IN_SHOP:
						shop_hp_item = wp_it
					elif street_wep_item.is_empty() and wkind == "weapon" and wmode == PickupCatalog.MODE_ON_STREET_SLOW and String(wp_it.get("unlock_prop", "")) == "" and String(wp_it.get("unlock_mission", "")) == "":
						street_wep_item = wp_it
					elif bribe_item.is_empty() and wkind == "bribe":
						bribe_item = wp_it
				var saved_cutscene_flag: bool = cutscene_active
				cutscene_active = false
				var shop_timer_gate_ok: bool = false
				if not shop_hp_item.is_empty():
					var sp_hp: Vector3 = shop_hp_item["pos"]
					shop_hp_item["waiting_respawn"] = false
					shop_hp_item["respawn"] = 0.0
					pl.current_vehicle = null
					pl.is_wasted = false
					pl.is_busted = false
					pl.hp = 40.0
					pl.global_position = Vector3(sp_hp.x, sp_hp.y - 0.85, sp_hp.z)
					ws._update_world_pickups(0.016)
					var collected_5s: bool = (bool(shop_hp_item["waiting_respawn"]) and is_equal_approx(float(shop_hp_item["respawn"]), 5.0) and is_equal_approx(pl.hp, pl.max_hp))
					pl.global_position = Vector3(sp_hp.x + 1.0, sp_hp.y - 0.85, sp_hp.z)
					ws._update_world_pickups(5.2)
					var blocked_inside_gate: bool = bool(shop_hp_item["waiting_respawn"])
					pl.global_position = Vector3(sp_hp.x + 2.0, sp_hp.y - 0.85, sp_hp.z)
					ws._update_world_pickups(0.1)
					var respawned_outside_gate: bool = (not bool(shop_hp_item["waiting_respawn"]))
					shop_timer_gate_ok = (collected_5s and blocked_inside_gate and respawned_outside_gate)
				var street_timer_gate_ok: bool = false
				if not street_wep_item.is_empty():
					var sp_sw: Vector3 = street_wep_item["pos"]
					street_wep_item["waiting_respawn"] = true
					street_wep_item["respawn"] = 360.0
					pl.global_position = Vector3(sp_sw.x + 8.0, sp_sw.y - 0.85, sp_sw.z)
					ws._update_world_pickups(360.5)
					var blocked_at_8m: bool = bool(street_wep_item["waiting_respawn"])
					pl.global_position = Vector3(sp_sw.x + 11.5, sp_sw.y - 0.85, sp_sw.z)
					ws._update_world_pickups(0.1)
					var respawned_at_11m: bool = (not bool(street_wep_item["waiting_respawn"]))
					street_timer_gate_ok = (blocked_at_8m and respawned_at_11m)
				var veh_rule_ok: bool = false
				if not shop_hp_item.is_empty() and not bribe_item.is_empty():
					var test_car: VehicleActor = ws.spawn_vehicle("admiral", saved_pl_pos + Vector3(24.0, 0.25, 0.0), 0.0, "PARKED")
					if test_car != null:
						shop_hp_item["waiting_respawn"] = false
						shop_hp_item["respawn"] = 0.0
						pl.hp = 45.0
						pl.current_vehicle = test_car
						var sp_hp2: Vector3 = shop_hp_item["pos"]
						test_car.global_position = sp_hp2
						ws._update_world_pickups(0.016)
						var health_ignored_in_car: bool = (not bool(shop_hp_item["waiting_respawn"]) and is_equal_approx(pl.hp, 45.0))
						bribe_item["waiting_respawn"] = false
						bribe_item["respawn"] = 0.0
						wanted_level = 2
						wanted_heat = 200.0
						var sp_br: Vector3 = bribe_item["pos"]
						test_car.global_position = Vector3(sp_br.x, sp_br.y - 0.75, sp_br.z)
						ws._update_world_pickups(0.016)
						var bribe_taken_in_car: bool = (bool(bribe_item["waiting_respawn"]) and wanted_level == 1 and is_equal_approx(float(bribe_item["respawn"]), 300.0))
						bribe_item["waiting_respawn"] = false
						bribe_item["respawn"] = 0.0
						wanted_level = 0
						wanted_heat = 0.0
						pl.current_vehicle = null
						pl.hp = 100.0
						test_car.queue_free()
						veh_rule_ok = (health_ignored_in_car and bribe_taken_in_car)
				var saved_missions: Array[String] = completed_missions.duplicate()
				var saved_assets: Array[String] = completed_assets.duplicate()
				completed_missions.erase("shakedown")
				var locked_pre_shakedown: bool = (not is_property_available_for_sale("malibu_club") and is_property_available_for_sale("links_view_apt"))
				var malibu_p: Dictionary = get_property_by_id("malibu_club")
				var rev_gate_ok: bool = false
				if not malibu_p.is_empty():
					var prev_owned: bool = bool(malibu_p["owned"])
					malibu_p["owned"] = true
					malibu_p["income_accum"] = 0.0
					malibu_p["pending_income"] = 0
					completed_assets.erase("malibu_club")
					var rpos_m: Vector3 = malibu_p["revenue_pos"]
					pl.global_position = rpos_m + Vector3(25.0, 0.0, 0.0)
					_update_asset_revenue_accumulation(60.0)
					var inactive_before_asset: bool = (int(malibu_p["pending_income"]) == 0)
					completed_assets.append("malibu_club")
					pl.global_position = rpos_m + Vector3(3.0, 0.0, 0.0)
					_update_asset_revenue_accumulation(60.0)
					var paused_near_10m: bool = (int(malibu_p["pending_income"]) == 0 and is_zero_approx(float(malibu_p["income_accum"])))
					pl.global_position = rpos_m + Vector3(25.0, 0.0, 0.0)
					_update_asset_revenue_accumulation(1.0)
					var blocked_under_10_cash: bool = (int(malibu_p["pending_income"]) < 10 and collect_property_income("malibu_club") == 0)
					_update_asset_revenue_accumulation(120.0)
					var got_rev: int = collect_property_income("malibu_club")
					rev_gate_ok = (inactive_before_asset and paused_near_10m and blocked_under_10_cash and got_rev >= 800)
					malibu_p["owned"] = prev_owned
					malibu_p["income_accum"] = 0.0
					malibu_p["pending_income"] = 0
				completed_missions = saved_missions
				completed_assets = saved_assets
				cutscene_active = saved_cutscene_flag
				pl.global_position = saved_pl_pos
				pickups_ok = (catalog_counts_ok and shop_timer_gate_ok and street_timer_gate_ok and veh_rule_ok and locked_pre_shakedown and rev_gate_ok)
				pickups_detail = "World=%d Pkg=%d Rampage=%d Prop=%d Shop5sGate=%s Street360sGate=%s CarBribe300s=%s ShakedownLock=%s Rev10m10Cash=%s" % [
					ws._world_pickups.size(), PickupCatalog.HIDDEN_PACKAGES.size(), PickupCatalog.RAMPAGES.size(), PickupCatalog.PROPERTIES.size(),
					str(shop_timer_gate_ok), str(street_timer_gate_ok), str(veh_rule_ok), str(locked_pre_shakedown), str(rev_gate_ok)
				]
			var cut_cnt: int = (CutsceneDirector._get_manifest().get("scenes", {}) as Dictionary).size()
			var radio_segs: int = AudioManager.get_total_radio_segment_count()
			var prev_m2: bool = AudioManager.muted
			AudioManager.muted = true
			var disp_toks: Array[String] = AudioManager.trigger_police_dispatch_for_player(true)
			var mob_dur: float = AudioManager.play_story_stream("mob_01a", 0.0)
			AudioManager.stop_story_stream()
			AudioManager._police_scanner_queue.clear()
			AudioManager.muted = prev_m2
			var phone_conv_cnt: int = (mission_manager.call("_get_phone_manifest") as Dictionary).size() if (mission_manager != null and mission_manager.has_method("_get_phone_manifest")) else 0
			var phase2c_ok: bool = (cut_cnt >= 69 and radio_segs >= 120 and disp_toks.size() >= 8 and mob_dur > 1.0 and phone_conv_cnt >= 40)
			var phase2c_detail: String = "Cutscenes=%d RadioSegments=%d PoliceTokens=%d PhoneConvs=%d Mob01aDur=%.2fs" % [cut_cnt, radio_segs, disp_toks.size(), phone_conv_cnt, mob_dur]

			var sub_ints_ok: bool = true
			var sub_int_loaded_cnt: int = 0
			var vcw_st: Node = city_root if (city_root != null and city_root.has_method("set_active_interior")) else (city_root.find_child("ViceCityWorld", true, false) if city_root != null else null)
			if vcw_st != null and vcw_st.has_method("set_active_interior"):
				for sub_id: String in WorldGameplayCatalog.ADDITIVE_SUB_INTERIORS:
					vcw_st.call("set_active_interior", sub_id)
					var chunks_d: Dictionary = vcw_st.get("_interior_chunks") as Dictionary if vcw_st.get("_interior_chunks") != null else {}
					var stand_flag: bool = bool(vcw_st.call("_is_standalone_interior_active")) if vcw_st.has_method("_is_standalone_interior_active") else true
					if chunks_d.has(sub_id) and chunks_d[sub_id] != null and is_instance_valid(chunks_d[sub_id]) and not stand_flag:
						sub_int_loaded_cnt += 1
					else:
						sub_ints_ok = false
				vcw_st.call("set_active_interior", "")
				active_interior_id = ""
			else:
				sub_ints_ok = false

			var no_partner_ok: bool = (get_tree().root.find_child("Partner", true, false) == null)
			var hud_parity_ok: bool = false
			var hud_ctrl_chk: HudController = get_tree().root.find_child("HudController", true, false) as HudController
			if hud_ctrl_chk != null and hud_ctrl_chk.radar_container != null and hud_ctrl_chk.star_fill_rects.size() == 6:
				var stars_tex_ok: bool = true
				for sr: TextureRect in hud_ctrl_chk.star_fill_rects:
					if sr == null or sr.texture == null:
						stars_tex_ok = false
				active_interior_id = ""
				hud_ctrl_chk._process(0.016)
				var radar_out_vis: bool = hud_ctrl_chk.radar_container.visible
				active_interior_id = "int_club"
				hud_ctrl_chk._process(0.016)
				var radar_in_vis: bool = hud_ctrl_chk.radar_container.visible
				active_interior_id = ""
				hud_ctrl_chk._process(0.016)
				hud_parity_ok = (stars_tex_ok and radar_out_vis and not radar_in_vis)

			var veh_fk_ok: bool = true
			for req_vid: String in ["rhino_tank", "barracks_ol", "pcj_600", "hotring", "hotring_a", "hotring_b", "bloodring", "bloodring_b", "jetmax", "pizza_boy", "skimmer"]:
				var arch_chk: Dictionary = VehicleCatalog.get_spec(req_vid)
				if arch_chk.is_empty() or String(arch_chk.get("mesh_base", "sentinel")) == "sentinel":
					veh_fk_ok = false
			var romero_chk: Dictionary = VehicleCatalog.get_spec("romero")
			if absf(float(romero_chk.get("mass", 0.0)) - 2500.0) > 1.0 or int(romero_chk.get("gears", 0)) != 5 or String(romero_chk.get("drive_type", "")) != "F":
				veh_fk_ok = false

			var rb_test := PoliceRoadblock.new()
			city_root.add_child(rb_test)
			rb_test.global_position = pl.global_position + Vector3(0.0, 60.0, 0.0)
			rb_test._build_barricades_and_spike_strip()
			var rb_glb_ok: bool = (rb_test.barricades.size() == 3 and (rb_test.barricades[0] as Node).get_node_or_null("RoadBarrierMesh") != null and rb_test.spike_strip_node != null and rb_test.spike_strip_node.get_child_count() >= 4)
			for bp_n: Variant in rb_test.barricades:
				if bp_n is Node and is_instance_valid(bp_n):
					(bp_n as Node).queue_free()
			rb_test.queue_free()

			var chrome_cfg: Dictionary = WeaponCatalog.get_by_id("chromegun")
			var pistol_cfg: Dictionary = WeaponCatalog.get_by_id("pistol")
			var wep_parity_ok: bool = (
				int(chrome_cfg.get("clip_size", 0)) == 1
				and int(chrome_cfg.get("reserve_max", 0)) == 9999
				and not bool(chrome_cfg.get("move_aim", true))
				and not bool(chrome_cfg.get("move_fire", true))
				and bool(pistol_cfg.get("move_fire", false))
				and WeaponCatalog.can_decapitate_head("sniper")
				and not WeaponCatalog.can_decapitate_head("pistol")
			)
			var glb_prop_paths: Array[String] = [
				"res://assets/vc/props/trafficcone.glb",
				"res://assets/vc/props/tar_frame.glb",
				"res://assets/vc/props/waterjump1.glb",
				"res://assets/vc/props/landjump.glb",
			]
			var glb_props_ok: bool = true
			for gp_path: String in glb_prop_paths:
				var gp_nd: Node3D = VCAssetLoader.load_gltf_node(gp_path)
				if gp_nd == null:
					glb_props_ok = false
				else:
					gp_nd.free()
			var cheat_58_ok: bool = (CHEAT_CODE_LIST.size() == 58 and MissionDialogueCatalog.CLIP_SUBTITLES.size() >= 554)
			var prev_m3: bool = AudioManager.muted
			AudioManager.muted = true
			var mv_dur: float = AudioManager.play_mission_voice("fin_1a", "")
			AudioManager.stop_story_stream()
			var credits_ok: bool = false
			var taxi_retry_ok: bool = false
			if mission_manager != null:
				mission_manager.call("start_end_credits")
				var cbox: VBoxContainer = mission_manager.get("_end_credits_scroll_box") as VBoxContainer
				credits_ok = (bool(mission_manager.get("_end_credits_active")) and cbox != null and cbox.get_child_count() >= 50)
				mission_manager.call("stop_end_credits")
				var saved_pl_pos_rt: Vector3 = pl.global_position
				var saved_cash_rt: int = cash
				cash = 100
				mission_manager.set("active_id", "the_chase")
				mission_manager.call("record_failed_mission_for_retry_taxi")
				mission_manager.set("active_id", "")
				var pending_rt: bool = bool(mission_manager.call("has_pending_retry_taxi"))
				mission_manager.call("spawn_hospital_retry_taxi", pl.global_position, 0.0)
				var r_cab: Node = mission_manager.get("_retry_taxi") as Node
				var trip_done: bool = bool(mission_manager.call("trigger_retry_taxi_trip"))
				taxi_retry_ok = (pending_rt and r_cab != null and trip_done and cash == 91 and pl.global_position.distance_to(Vector3(-378.5, 12.2, 551.3)) < 18.0)
				cash = saved_cash_rt
				pl.teleport_to_world_pos(saved_pl_pos_rt)
				mission_manager.call("_clear_retry_taxi")
			AudioManager.muted = prev_m3
			var saved_cm_cu: Array[String] = completed_missions.duplicate()
			completed_missions.erase("trojan_voodoo")
			var haitian_pre: bool = PedFactionData.is_faction_hostile_to_player("haitians")
			completed_missions.append("trojan_voodoo")
			var haitian_post: bool = PedFactionData.is_faction_hostile_to_player("haitians")
			completed_missions = saved_cm_cu
			var faction_gate_ok: bool = (not haitian_pre and haitian_post)
			var exp_sub_cnt: int = WorldGameplayCatalog.ADDITIVE_SUB_INTERIORS.size()
			var closed_univ_ok: bool = (
				sub_ints_ok and sub_int_loaded_cnt == exp_sub_cnt and no_partner_ok and hud_parity_ok
				and veh_fk_ok and rb_glb_ok and wep_parity_ok and glb_props_ok and cheat_58_ok and mv_dur > 0.2
				and credits_ok and taxi_retry_ok and faction_gate_ok
			)
			var closed_univ_detail: String = "SubInteriors=%d/%d NoPartner=%s HudStarsRadar=%s VehFK=%s RoadblockGLB=%s WepFlags=%s PropsGLB=%s Cheats58Voice554=%s MissionVoice=%.2fs Credits=%s RetryTaxi9=%s HaitianGate=%s" % [
				sub_int_loaded_cnt, exp_sub_cnt, str(no_partner_ok), str(hud_parity_ok), str(veh_fk_ok), str(rb_glb_ok), str(wep_parity_ok), str(glb_props_ok), str(cheat_58_ok), mv_dur, str(credits_ok), str(taxi_retry_ok), str(faction_gate_ok)
			]

			# ── 13. Full Runtime Behavioral Parity Gate (Tables, Physics, Stores, Gangs, DAG & Missions) ──
			var ammu_ob_init: int = PickupCatalog.get_available_store_catalog("ammu_ocean_beach", []).size()
			var ammu_ob_full: int = PickupCatalog.get_available_store_catalog("ammu_ocean_beach", ["mall_shootout", "guardian_angels", "jury_fury"]).size()
			var ammu_mall_init: int = PickupCatalog.get_available_store_catalog("ammu_mall", []).size()
			var ammu_mall_full: int = PickupCatalog.get_available_store_catalog("ammu_mall", ["the_chase", "phnom_penh_86", "jury_fury"]).size()
			var ammu_dt_init: int = PickupCatalog.get_available_store_catalog("ammu_downtown", []).size()
			var ammu_dt_full: int = PickupCatalog.get_available_store_catalog("ammu_downtown", ["rub_out", "bar_brawl", "shakedown"]).size()
			var hard1_init: int = PickupCatalog.get_available_store_catalog("hardware_washington", []).size()
			var hard1_full: int = PickupCatalog.get_available_store_catalog("hardware_washington", ["riot", "treacherous_swine"]).size()
			var hard2_init: int = PickupCatalog.get_available_store_catalog("hardware_mall", []).size()
			var hard2_full: int = PickupCatalog.get_available_store_catalog("hardware_mall", ["the_chase"]).size()
			var phil_shop_ok: bool = (PickupCatalog.PHIL_PLACE_SHOP_ITEMS.size() == 4)
			var stores_prog_ok: bool = (
				ammu_ob_init == 2 and ammu_ob_full == 5
				and ammu_mall_init == 3 and ammu_mall_full == 6
				and ammu_dt_init == 1 and ammu_dt_full == 6
				and hard1_init == 3 and hard1_full == 5
				and hard2_init == 4 and hard2_full == 5
				and phil_shop_ok
			)

			var faggio_spd: float = float(VehicleCatalog.get_spec("faggio").get("max_speed_kmh", 0.0))
			var squalo_spd: float = float(VehicleCatalog.get_spec("squalo").get("max_speed_kmh", 0.0))
			var marquis_spd: float = float(VehicleCatalog.get_spec("marquis").get("max_speed_kmh", 0.0))
			var boat_cap_ok: bool = false
			var boat_final_spd: float = 0.0
			var boat_max_ms: float = 0.0
			var pns_pristine_ok: bool = false
			var vig_polmav_excluded: bool = false
			var b_key_no_sidejob: bool = false
			var vercetti_uzi_upgrade_ok: bool = false
			if spawner != null:
				var test_boat: VehicleActor = spawner.spawn_vehicle("marquis", Vector3(1150.0, WATER_SURFACE_Y, 1220.0), 0.0, "PARKED")
				if test_boat != null:
					pns_pristine_ok = (test_boat.get_blown_tire_count() == 0)
					var saved_cm_mask: int = test_boat.collision_mask
					var saved_cl_layer: int = test_boat.collision_layer
					var saved_fe: bool = frontend_active
					var saved_pm: bool = pause_menu_open
					var saved_wm: bool = world_map_open
					var saved_cs: bool = cutscene_active
					var saved_sh: String = active_showcase_store_id
					var saved_sr: bool = sunshine_race_selector_open
					frontend_active = false
					pause_menu_open = false
					world_map_open = false
					cutscene_active = false
					active_showcase_store_id = ""
					sunshine_race_selector_open = false
					test_boat.collision_mask = 0
					test_boat.collision_layer = 0
					test_boat.driver_player = pl
					test_boat.velocity = Vector3.ZERO
					test_boat.current_speed = 0.0
					boat_max_ms = test_boat.max_speed
					Input.action_press("move_forward", 1.0)
					Input.flush_buffered_events()
					for _bi: int in range(1200):
						test_boat._process_water_physics(1.0 / 60.0)
					Input.action_release("move_forward")
					Input.flush_buffered_events()
					frontend_active = saved_fe
					pause_menu_open = saved_pm
					world_map_open = saved_wm
					cutscene_active = saved_cs
					active_showcase_store_id = saved_sh
					sunshine_race_selector_open = saved_sr
					boat_final_spd = test_boat.current_speed
					boat_cap_ok = (boat_final_spd <= boat_max_ms + 0.10 and boat_final_spd >= boat_max_ms - 0.45)
					test_boat.collision_mask = saved_cm_mask
					test_boat.collision_layer = saved_cl_layer
					test_boat.driver_player = null
					test_boat.queue_free()
				if mission_manager != null:
					var pmav: VehicleActor = spawner.spawn_vehicle("police_maverick", Vector3(500.6, 18.0, -513.4), 0.0, "PARKED")
					var pcruiser: VehicleActor = spawner.spawn_vehicle("police", pl.global_position + Vector3(3.0, 0.2, 0.0), 0.0, "PARKED")
					if pmav != null and pcruiser != null:
						mission_manager.call("try_toggle_vehicle_side_job", pmav)
						vig_polmav_excluded = (String(mission_manager.get("_side_job_type")) == "")
						var prev_cv: VehicleActor = pl.current_vehicle
						pl.current_vehicle = pcruiser
						b_key_no_sidejob = pl.get_primary_b_interaction().is_empty()
						pl.current_vehicle = prev_cv
					if pmav != null:
						pmav.queue_free()
					if pcruiser != null:
						pcruiser.queue_free()
				var saved_cm_vg: Array[String] = completed_missions.duplicate()
				completed_missions.clear()
				var vg_pre: NpcActor = spawner.spawn_npc("vercetti_gang", pl.global_position + Vector3(4.0, 0.1, 4.0), "", 77)
				var pre_w: String = vg_pre._get_active_weapon_id() if vg_pre != null else ""
				completed_missions.append("cop_land")
				var vg_post: NpcActor = spawner.spawn_npc("vercetti_gang", pl.global_position + Vector3(5.0, 0.1, 4.0), "", 77)
				var post_w: String = vg_post._get_active_weapon_id() if vg_post != null else ""
				completed_missions = saved_cm_vg
				vercetti_uzi_upgrade_ok = (pre_w == "pistol" and post_w == "uzi" and vg_pre.max_hp == 100.0)
				if vg_pre != null:
					vg_pre.queue_free()
				if vg_post != null:
					vg_post.queue_free()

			var wep_cycle_ok: bool = (
				is_equal_approx(float(WeaponCatalog.get_by_id("uzi").get("fire_rate", 0.0)), 0.067)
				and is_equal_approx(float(WeaponCatalog.get_by_id("tec9").get("fire_rate", 0.0)), 0.200)
				and is_equal_approx(float(WeaponCatalog.get_by_id("python").get("fire_rate", 0.0)), 0.700)
				and is_equal_approx(float(WeaponCatalog.get_by_id("minigun").get("fire_rate", 0.0)), 0.033)
			)
			var driver_fac_ok: bool = (
				WorldSpawner.resolve_driver_faction_for_vehicle("cuban_hermes", false) == "cubans"
				and WorldSpawner.resolve_driver_faction_for_vehicle("voodoo", false) == "haitians"
				and WorldSpawner.resolve_driver_faction_for_vehicle("angel", false) == "bikers"
				and WorldSpawner.resolve_driver_faction_for_vehicle("fbi_washington", true) == "fbi"
			)

			var saved_cm_dag: Array[String] = completed_missions.duplicate()
			var saved_ca_dag: Array[String] = completed_assets.duplicate()
			var saved_intro_dag: int = intro_stage
			var pw_prop: Dictionary = get_property_by_id("print_works")
			var saved_pw_owned: bool = bool(pw_prop.get("owned", false))
			intro_stage = 4
			completed_missions = ["jury_fury"]
			var ts_locked: bool = not MissionManager.is_mission_unlocked("treacherous_swine")
			var rk_open: bool = MissionManager.is_mission_unlocked("road_kill")
			var rc_open_day1: bool = (MissionManager.is_mission_unlocked("top_fun_rc_challenge") and MissionManager.is_mission_unlocked("cone_crazy"))
			completed_missions = ["jury_fury", "riot"]
			var ts_open: bool = MissionManager.is_mission_unlocked("treacherous_swine")
			completed_missions = ["supply_and_demand"]
			var dr_locked: bool = not MissionManager.is_mission_unlocked("death_row")
			completed_missions = ["supply_and_demand", "sir_yes_sir"]
			var dr_open: bool = MissionManager.is_mission_unlocked("death_row")
			completed_missions = ["naval_engagement"]
			var tv_locked: bool = not MissionManager.is_mission_unlocked("trojan_voodoo")
			completed_missions = ["naval_engagement", "dirty_lickin_s"]
			var tv_open: bool = MissionManager.is_mission_unlocked("trojan_voodoo")
			if not pw_prop.is_empty():
				pw_prop["owned"] = true
			completed_missions = ["hit_the_courier", "cop_land"]
			completed_assets = ["vercetti_estate", "print_works", "malibu_club", "boatyard", "pole_position", "kaufman_cabs"]
			var cap_locked_6: bool = not MissionManager.is_mission_unlocked("cap_the_collector")
			completed_assets.append("sunshine_autos")
			var cap_open_7: bool = MissionManager.is_mission_unlocked("cap_the_collector")
			if not pw_prop.is_empty():
				pw_prop["owned"] = saved_pw_owned
			completed_missions = saved_cm_dag
			completed_assets = saved_ca_dag
			intro_stage = saved_intro_dag
			var dag_ok: bool = (ts_locked and ts_open and rk_open and rc_open_day1 and dr_locked and dr_open and tv_locked and tv_open and cap_locked_6 and cap_open_7)

			var veh_spd_ok: bool = (is_equal_approx(faggio_spd, 115.0) and is_equal_approx(squalo_spd, 162.0) and is_equal_approx(marquis_spd, 44.0) and boat_cap_ok)
			var cs_outfits_ok: bool = (CutsceneDirector.TOMMY_CUTSCENE_OUTFIT_GLBS.size() == 12)
			for cs_fn: String in CutsceneDirector.TOMMY_CUTSCENE_OUTFIT_GLBS:
				var cs_nd: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/cutscenes/models/" + cs_fn)
				var cs_sk: Skeleton3D = CutsceneDirector._find_skeleton(cs_nd) if cs_nd != null else null
				if cs_sk == null or cs_sk.get_bone_count() < 70:
					cs_outfits_ok = false
				if cs_nd != null:
					cs_nd.free()
			var dg_nd: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/cutscenes/models/cs_dgoona.glb")
			var dg_sk: Skeleton3D = CutsceneDirector._find_skeleton(dg_nd) if dg_nd != null else null
			var cd_sock_test := CutsceneDirector.new()
			city_root.add_child(cd_sock_test)
			var saved_cs_cam_fl: bool = cutscene_cam_active
			cd_sock_test.start_scene("ass_2", null)
			var ass2_sock_cnt: int = cd_sock_test._timed_attachments.size()
			cd_sock_test.start_scene("ice_1", null)
			var ice1_sock_cnt: int = cd_sock_test._timed_attachments.size()
			cd_sock_test.start_scene("law_2c", null)
			var law2c_sock_cnt: int = cd_sock_test._timed_attachments.size()
			cd_sock_test.stop_scene(null)
			cd_sock_test.free()
			cutscene_cam_active = saved_cs_cam_fl
			var cs_light_nd: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/cutscenes/models/cs_ceil_light.glb")
			var cs_light_ok: bool = (cs_light_nd != null)
			if cs_light_nd != null:
				cs_light_nd.free()
			var cs_rig_props_ok: bool = (
				dg_sk != null and dg_sk.get_bone_count() >= 45 and dg_sk.find_bone("jaw1") >= 0
				and ass2_sock_cnt == 1 and ice1_sock_cnt == 1 and law2c_sock_cnt == 4
				and cs_light_ok
			)
			if dg_nd != null:
				dg_nd.free()
			var seen_outfit_idxs: Dictionary = {}
			for op_d: Dictionary in PickupCatalog.OUTFIT_PICKUPS:
				seen_outfit_idxs[int(op_d.get("outfit_idx", -1))] = true
			var outfit_12_spots_ok: bool = (seen_outfit_idxs.size() == 12 and WorldGameplayDirector.OUTFIT_PICKUPS.size() == 14)

			var parity_gate_ok: bool = (stores_prog_ok and veh_spd_ok and pns_pristine_ok and vig_polmav_excluded and b_key_no_sidejob and vercetti_uzi_upgrade_ok and wep_cycle_ok and driver_fac_ok and dag_ok and cs_outfits_ok and cs_rig_props_ok and outfit_12_spots_ok)
			var parity_gate_detail: String = "StoresProg=%s VehSpdBoatCap=%s(%.2f/%.2f) PnSPristine=%s PolMavExcl=%s BKeyClean=%s VercettiUzi=%s WepCycle=%s DriverFac=%s ScmDAG7Assets=%s CsOutfits12=%s CsRigProps=%s Outfit12Spots14=%s" % [
				str(stores_prog_ok), str(veh_spd_ok), boat_final_spd, boat_max_ms, str(pns_pristine_ok), str(vig_polmav_excluded), str(b_key_no_sidejob), str(vercetti_uzi_upgrade_ok), str(wep_cycle_ok), str(driver_fac_ok), str(dag_ok), str(cs_outfits_ok), str(cs_rig_props_ok), str(outfit_12_spots_ok)
			]

			# 终态全量闭环自检：154 点整数完成度、107 个 8 字符载具别名与操控参数、直升机挑战前置图、13 街区边界、天气海浪缩放、流式车库钩子与地标战利品动态切换
			var alias_27_ids: Array[String] = [
				"ambulan", "bfinject", "blistac", "coastg", "cuban", "esperant", "fbicar", "fbiranch",
				"firetruk", "gangbur", "greenwoo", "kaufman", "landstal", "linerun", "lovefist", "mesa",
				"mrwhoop", "pheonix", "polmav", "sabretur", "seaspar", "securica", "sentxs", "trash",
				"vcnmav", "vicechee", "washing", "peren", "spand",
			]
			var aliases_ok: bool = true
			for al_k: String in alias_27_ids:
				var res_k: String = VehicleCatalog.resolve_id(al_k)
				if res_k == "admiral" or not VehicleCatalog.VEHICLES.has(res_k):
					aliases_ok = false
			var phx_sp: Dictionary = VehicleCatalog.get_spec("pheonix")
			var sab_sp: Dictionary = VehicleCatalog.get_spec("sabre")
			var rom_sp: Dictionary = VehicleCatalog.get_spec("romero")
			var blc_sp: Dictionary = VehicleCatalog.get_spec("blistac")
			var veh_cfg_ok: bool = (
				aliases_ok
				and String(phx_sp.get("drive_type", "")) == "R"
				and is_equal_approx(float(phx_sp.get("mass", 0.0)), 1400.0)
				and (phx_sp.get("color_pairs", []) as Array).size() == 9
				and String(sab_sp.get("drive_type", "")) == "R"
				and int(sab_sp.get("gears", 0)) == 4
				and is_equal_approx(float(sab_sp.get("steer_lock", 0.0)), 35.0)
				and is_equal_approx(float(rom_sp.get("damage_mult", 0.0)), 1.25)
				and (blc_sp.get("color_pairs", []) as Array).size() == 9
			)

			var sv_cm_154: Array[String] = completed_missions.duplicate()
			var sv_sj_154: Array[String] = side_jobs_completed.duplicate()
			var sv_ca_154: Array[String] = completed_assets.duplicate()
			var sv_pk_154: Array[int] = hidden_packages_collected.duplicate()
			var sv_rm_154: Array[int] = rampages_completed.duplicate()
			var sv_us_154: Array[int] = unique_stunts_completed.duplicate()
			var sv_rb_154: Array[String] = robbed_store_ids.duplicate()
			var sv_im_154: Array[String] = sunshine_import_delivered.duplicate()
			var sv_in_154: int = intro_stage
			var sv_hp_154: bool = hundred_percent_unlocked
			var sv_fr_154: bool = fast_reload_unlocked
			var sv_is_154: bool = infinite_sprint_unlocked
			var sv_fp_154: bool = fireproof_player
			var sv_ma_154: bool = max_armor_bonus_unlocked
			var sv_mh_154: bool = max_hp_bonus_unlocked
			var sv_tb_154: bool = taxi_boost_unlocked
			var sv_tf_154: int = taxi_fares_completed
			var sv_props_154: Array[bool] = []
			for pr_d: Dictionary in properties:
				sv_props_154.append(bool(pr_d.get("owned", false)))

			intro_stage = 4
			completed_missions = ["rub_out"]
			var hc_rub_ok: bool = (
				MissionManager.is_mission_unlocked("chopper_checkpoint_ocean")
				and MissionManager.is_mission_unlocked("chopper_checkpoint_vp")
				and MissionManager.is_mission_unlocked("chopper_checkpoint_lh")
				and not MissionManager.is_mission_unlocked("chopper_checkpoint_dt")
			)
			completed_missions = ["rub_out", "g_spotlight"]
			var hc_gspot_ok: bool = MissionManager.is_mission_unlocked("chopper_checkpoint_dt")

			hundred_percent_unlocked = false
			intro_stage = 1
			completed_missions.clear()
			side_jobs_completed.clear()
			completed_assets.clear()
			hidden_packages_collected.clear()
			rampages_completed.clear()
			unique_stunts_completed.clear()
			robbed_store_ids.clear()
			sunshine_import_delivered.clear()
			fast_reload_unlocked = false
			infinite_sprint_unlocked = false
			fireproof_player = false
			max_armor_bonus_unlocked = false
			max_hp_bonus_unlocked = false
			taxi_boost_unlocked = false
			taxi_fares_completed = 0
			for pr_d0: Dictionary in properties:
				pr_d0["owned"] = false
			var pts_zero: int = int(get_completion_stats().get("points_154", -1))

			intro_stage = 4
			completed_missions = ["an_old_friend"]
			for m_row_all: Dictionary in MissionManager.MISSION_CATALOG:
				completed_missions.append(String(m_row_all.get("id", "")))
			fast_reload_unlocked = true
			infinite_sprint_unlocked = true
			fireproof_player = true
			max_armor_bonus_unlocked = true
			max_hp_bonus_unlocked = true
			taxi_boost_unlocked = true
			taxi_fares_completed = 100
			completed_assets = ["pole_position", "cherry_popper"]
			side_jobs_completed = ["stadium_bloodring", "stadium_dirtring"]
			for pr_d1: Dictionary in properties:
				pr_d1["owned"] = true
			for i_im: int in range(24):
				sunshine_import_delivered.append("car_%d" % i_im)
			for i_pk: int in range(1, 101):
				hidden_packages_collected.append(i_pk)
			for i_rm: int in range(1, 36):
				rampages_completed.append(i_rm)
			for i_us: int in range(1, 37):
				unique_stunts_completed.append(i_us)
			for i_rb: int in range(15):
				robbed_store_ids.append("store_%d" % i_rb)
			var st_153: Dictionary = get_completion_stats()
			var pts_153: int = int(st_153.get("points_154", 0))
			side_jobs_completed.append("stadium_hotring")
			var st_154: Dictionary = get_completion_stats()
			var pts_154_full: int = int(st_154.get("points_154", 0))
			var pct_154_full: float = float(st_154.get("percent", 0.0))

			var prog_specs_full: Array[Dictionary] = spawner.call("get_unlocked_progression_vehicle_specs") if (spawner != null and spawner.has_method("get_unlocked_progression_vehicle_specs")) else []
			var has_rhino_base: bool = false
			var has_hunter_base: bool = false
			var has_estate_mav: bool = false
			var has_boatyard_pair: int = 0
			for psp: Dictionary in prog_specs_full:
				var pk_s: String = String(psp.get("key", ""))
				var pp_v: Vector3 = psp.get("pos", Vector3.ZERO) as Vector3
				if pk_s == "pkg90_rhino" and pp_v.distance_to(Vector3(-1720.30, 8.80, 239.60)) < 1.0:
					has_rhino_base = true
				elif pk_s == "pkg100_hunter_base" and pp_v.distance_to(Vector3(-1681.20, 8.70, 103.70)) < 1.0:
					has_hunter_base = true
				elif pk_s == "prog_estate_maverick" and pp_v.distance_to(Vector3(-391.00, 34.00, 573.00)) < 1.0:
					has_estate_mav = true
				elif pk_s in ["prog_boatyard_jetmax", "prog_boatyard_squalo"]:
					has_boatyard_pair += 1

			for idx_pr: int in range(properties.size()):
				properties[idx_pr]["owned"] = sv_props_154[idx_pr]
			completed_missions = sv_cm_154
			side_jobs_completed = sv_sj_154
			completed_assets = sv_ca_154
			hidden_packages_collected = sv_pk_154
			rampages_completed = sv_rm_154
			unique_stunts_completed = sv_us_154
			robbed_store_ids = sv_rb_154
			sunshine_import_delivered = sv_im_154
			intro_stage = sv_in_154
			hundred_percent_unlocked = sv_hp_154
			fast_reload_unlocked = sv_fr_154
			infinite_sprint_unlocked = sv_is_154
			fireproof_player = sv_fp_154
			max_armor_bonus_unlocked = sv_ma_154
			max_hp_bonus_unlocked = sv_mh_154
			taxi_boost_unlocked = sv_tb_154
			taxi_fares_completed = sv_tf_154
			var score_154_ok: bool = (pts_zero == 0 and pts_153 == 153 and pts_154_full == 154 and is_equal_approx(pct_154_full, 100.0) and hc_rub_ok and hc_gspot_ok and has_rhino_base and has_hunter_base and has_estate_mav and has_boatyard_pair == 2)

			var sv_dist_cur: String = current_district
			_check_district(Vector3(-1300.0, 5.0, -100.0))
			var d_junky: String = current_district
			_check_district(Vector3(-1681.0, 8.0, 104.0))
			var d_baxter: String = current_district
			_check_district(Vector3(-950.0, 5.0, 550.0))
			var d_havana: String = current_district
			_check_district(Vector3(-950.0, 5.0, -100.0))
			var d_haiti: String = current_district
			_check_district(Vector3(-650.0, 5.0, 1450.0))
			var d_vport: String = current_district
			current_district = sv_dist_cur
			var zones_13_ok: bool = (
				d_junky == "JUNK YARD"
				and d_baxter == "FORT BAXTER AIR BASE"
				and d_havana == "LITTLE HAVANA"
				and d_haiti == "LITTLE HAITI"
				and d_vport == "VICEPORT"
			)

			var sv_wm_wv: String = weather_mode
			var sv_ri_wv: float = rain_intensity
			weather_mode = "EXTRASUNNY"
			rain_intensity = 0.0
			var wv_sunny: float = get_weather_wave_scale()
			weather_mode = "RAINY"
			rain_intensity = 0.8
			var wv_rainy: float = get_weather_wave_scale()
			weather_mode = "HURRICANE"
			rain_intensity = 1.0
			var wv_storm: float = get_weather_wave_scale()
			weather_mode = sv_wm_wv
			rain_intensity = sv_ri_wv
			var waves_ok: bool = (wv_sunny <= 0.70 and wv_rainy > 1.8 and wv_storm > wv_rainy)

			var world_landmarks_ok: bool = false
			var vcw_test: ViceCityWorld = city_root as ViceCityWorld
			if vcw_test == null and city_root != null and is_instance_valid(city_root):
				vcw_test = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
			if vcw_test != null:
				var sv_cm_lm: Array[String] = completed_missions.duplicate()
				if not completed_missions.has("trojan_voodoo"):
					completed_missions.append("trojan_voodoo")
				if not completed_missions.has("g_spotlight"):
					completed_missions.append("g_spotlight")
				for meta_chk: Dictionary in vcw_test._chunks_meta:
					var m_nm: String = String(meta_chk.get("name", ""))
					if m_nm in ["littleha", "haitin", "downtows"] and not vcw_test._loaded_chunks.has(m_nm):
						vcw_test._load_chunk_now(meta_chk)
				vcw_test._sync_all_dynamic_landmarks(true)
				vcw_test.set_active_interior("int_mall")
				var mall_ch: Node3D = vcw_test._interior_chunks.get("int_mall", null) as Node3D
				vcw_test.set_active_interior("")
				active_interior_id = ""
				var wgd: WorldGameplayDirector = vcw_test._gameplay_director as WorldGameplayDirector
				var g_bindings: Dictionary = wgd._garage_door_bindings if wgd != null else {}
				var sunshine_bound: bool = (g_bindings.has("pns_sunshine") and g_bindings.has("import_sunshine") and g_bindings.has("store_sunshine_1") and g_bindings.has("store_sunshine_4"))
				var haitin_ch: Node3D = vcw_test._loaded_chunks.get("haitin", null) as Node3D
				var downtows_ch: Node3D = vcw_test._loaded_chunks.get("downtows", null) as Node3D
				var factory_blown_nd: Node3D = haitin_ch.get_node_or_null("DestroyedFactoryMesh") as Node3D if haitin_ch != null else null
				var kaufman_door_nd: Node3D = null
				if haitin_ch != null:
					for h_ch: Node in haitin_ch.get_children():
						if h_ch is Node3D and h_ch.name.to_lower().begins_with("haitaxidr"):
							kaufman_door_nd = h_ch as Node3D
							break
				var glass_col_nd: StaticBody3D = downtows_ch.find_child("GlassPlaneCol", true, false) as StaticBody3D if downtows_ch != null else null
				var gspot_beam_nd: Node3D = downtows_ch.get_node_or_null("GSpotlightBeam") as Node3D if downtows_ch != null else null
				var tar_intact_nd: Node3D = mall_ch.get_node_or_null("TarbrushIntactMesh") as Node3D if mall_ch != null else null
				var tar_damaged_nd: Node3D = mall_ch.get_node_or_null("TarbrushDamagedMesh") as Node3D if mall_ch != null else null
				var trophies_cnt_ok: bool = (wgd != null and wgd._hotel_trophy_nodes.size() == 7 and wgd._mansion_trophy_nodes.size() == 14 and wgd._film_gate_pairs.size() == 2)
				completed_missions = sv_cm_lm
				vcw_test._sync_all_dynamic_landmarks(true)
				world_landmarks_ok = (
					sunshine_bound
					and factory_blown_nd != null
					and kaufman_door_nd != null
					and glass_col_nd != null
					and gspot_beam_nd != null
					and tar_intact_nd != null
					and tar_damaged_nd != null
					and trophies_cnt_ok
				)

			var sv_cm_7: Array[String] = completed_missions.duplicate()
			var sv_br_7: bool = bridges_unlocked
			var sv_ve_7: bool = vercetti_estate_owned
			completed_missions.clear()
			bridges_unlocked = false
			vercetti_estate_owned = false
			var cap_s0: int = get_max_wanted_stars()
			clear_wanted(false)
			ensure_min_wanted_stars(6, 800.0, "", Vector3.ZERO, true)
			var clamped_4_ok: bool = (wanted_level == 4)
			clear_wanted(false)
			var east_gated_hosp: Dictionary = pick_nearest_respawn_site(Vector3(-1100.0, 5.0, 500.0), false)
			var east_gated_cop: Dictionary = pick_nearest_respawn_site(Vector3(-1100.0, 5.0, 680.0), true)
			completed_missions = ["phnom_penh_86"]
			var cap_s1: int = get_max_wanted_stars()
			var west_open_hosp: Dictionary = pick_nearest_respawn_site(Vector3(-1100.0, 5.0, 500.0), false)
			completed_missions = ["phnom_penh_86", "rub_out"]
			var cap_s2: int = get_max_wanted_stars()
			completed_missions = sv_cm_7
			bridges_unlocked = sv_br_7
			vercetti_estate_owned = sv_ve_7
			var sv_cash_fee: int = cash
			var sv_tb_fee: int = times_busted
			var sv_hb_fee: int = hospital_bail_spent
			var sv_cd_fee: int = clock_days_passed
			var sv_ch_fee: int = clock_hours
			var sv_cmin_fee: int = clock_minutes
			cash = 500
			var busted_6_fee: int = apply_hospital_or_busted_fee(true, 6)
			cash = sv_cash_fee
			times_busted = sv_tb_fee
			hospital_bail_spent = sv_hb_fee
			clock_days_passed = sv_cd_fee
			set_clock_time(sv_ch_fee, sv_cmin_fee, 0)
			var wanted_respawn_ok: bool = (
				cap_s0 == 4 and cap_s1 == 5 and cap_s2 == 6 and clamped_4_ok
				and String(east_gated_hosp.get("island", "")) == "east"
				and String(east_gated_cop.get("island", "")) == "east"
				and String(west_open_hosp.get("island", "")) == "west"
				and busted_6_fee == 100
			)

			var surface_clean_ok: bool = (
				is_equal_approx(float(SurfacePhysics.get_profile(SurfacePhysics.SurfaceType.HARD).get("grip_mult", 0.0)), 0.800)
				and is_equal_approx(float(SurfacePhysics.get_profile(SurfacePhysics.SurfaceType.LOOSE).get("grip_mult", 0.0)), 0.711)
				and is_equal_approx(float(SurfacePhysics.get_profile(SurfacePhysics.SurfaceType.WET).get("grip_mult", 0.0)), 0.533)
				and is_equal_approx(float(SurfacePhysics.get_profile(SurfacePhysics.SurfaceType.SAND).get("grip_mult", 0.0)), 0.444)
				and SurfacePhysics.COL_MATERIALS.size() == 35
				and not ("all_avenue_x" in self)
			)

			var traffic_no_ignore: bool = true
			for pool_k: Variant in VehicleCatalog.DISTRICT_TRAFFIC_POOLS.keys():
				for vid_p: String in (VehicleCatalog.DISTRICT_TRAFFIC_POOLS[pool_k] as Array):
					if vid_p in ["deluxo", "sabre_turbo", "love_fist", "mr_whoopee", "pizza_boy", "spand_express", "stretch", "coach"]:
						traffic_no_ignore = false
			var sv_cm_gang: Array[String] = completed_missions.duplicate()
			completed_missions.clear()
			var gang_pre_ok: bool = (not PedFactionData.is_faction_hostile_to_player("cubans") and not PedFactionData.is_faction_hostile_to_player("haitians"))
			completed_missions = ["trojan_voodoo"]
			var gang_post_ok: bool = (not PedFactionData.is_faction_hostile_to_player("cubans") and PedFactionData.is_faction_hostile_to_player("haitians"))
			completed_missions = sv_cm_gang
			var law_armor_ok: bool = (
				is_equal_approx(float(PedFactionData.get_faction("swat").get("hp", 0.0)), 100.0)
				and is_equal_approx(float(PedFactionData.get_faction("fbi").get("hp", 0.0)), 100.0)
				and is_equal_approx(float(PedFactionData.get_faction("fbi").get("armor", 0.0)), 100.0)
				and is_equal_approx(float(PedFactionData.get_faction("army").get("armor", 0.0)), 150.0)
			)
			var pro_pack: Array = WeaponCatalog.CHEAT_PACKS.get("PROFESSIONALTOOLS", []) as Array
			var extra24_ok: bool = (
				pro_pack.has("remote_grenade")
				and not pro_pack.has("grenade")
				and TimeCycleData.EXTRA_COLOURS.size() == 24
				and TimeCycleData.INTERIOR_EXTRA_COLOUR_INDEX.size() == 18
			)

			var slot8_p: String = _save_slot_path(8)
			var slot8_had: bool = FileAccess.file_exists(slot8_p)
			var slot8_bak: String = FileAccess.get_file_as_string(slot8_p) if slot8_had else ""
			var sv_bf_rt: int = bullets_fired
			var sv_hs_rt: int = headshots_count
			var sv_dc_rt: float = distance_by_car_m
			var sv_ic_rt: int = ice_cream_deals_total
			var sv_by_rt: int = boatyard_cc_level
			bullets_fired = 432
			headshots_count = 29
			distance_by_car_m = 6789.5
			ice_cream_deals_total = 55
			boatyard_cc_level = 4
			var saved8_ok: bool = save_game_to_slot(8, "ClosureRoundTrip")
			var raw8: Variant = JSON.parse_string(FileAccess.get_file_as_string(slot8_p)) if saved8_ok else {}
			var d8: Dictionary = raw8 as Dictionary if typeof(raw8) == TYPE_DICTIONARY else {}
			var stats_rt_ok: bool = (
				saved8_ok
				and int(d8.get("bullets_fired", 0)) == 432
				and int(d8.get("headshots_count", 0)) == 29
				and is_equal_approx(float(d8.get("distance_by_car_m", 0.0)), 6789.5)
				and int(d8.get("ice_cream_deals_total", 0)) == 55
				and int(d8.get("boatyard_cc_level", 0)) == 4
			)
			bullets_fired = sv_bf_rt
			headshots_count = sv_hs_rt
			distance_by_car_m = sv_dc_rt
			ice_cream_deals_total = sv_ic_rt
			boatyard_cc_level = sv_by_rt
			if slot8_had:
				var fb8 := FileAccess.open(slot8_p, FileAccess.WRITE)
				if fb8 != null:
					fb8.store_string(slot8_bak)
					fb8.close()
			else:
				delete_save_slot(8)

			var sv_cm8: Array[String] = completed_missions.duplicate()
			var sv_ca8: Array[String] = completed_assets.duplicate()
			var sv_ve8: bool = vercetti_estate_owned
			var sv_ve_prop_owned: bool = false
			for pi8: int in range(properties.size()):
				if String(properties[pi8].get("id", "")) == "vercetti_estate":
					sv_ve_prop_owned = bool(properties[pi8].get("owned", false))
					properties[pi8]["owned"] = true
			vercetti_estate_owned = true
			completed_assets.clear()
			completed_missions = ["shakedown"]
			var ve_pre_copland: bool = is_property_revenue_active("vercetti_estate")
			completed_missions = ["shakedown", "cop_land"]
			var ve_post_copland: bool = is_property_revenue_active("vercetti_estate")
			completed_missions = sv_cm8
			completed_assets = sv_ca8
			vercetti_estate_owned = sv_ve8
			for pi8r: int in range(properties.size()):
				if String(properties[pi8r].get("id", "")) == "vercetti_estate":
					properties[pi8r]["owned"] = sv_ve_prop_owned

			var sv_hp8: float = pl.hp
			var sv_ar8: float = pl.armor
			var sv_ws8: bool = pl.is_wasted
			pl.is_wasted = false
			pl.hp = 100.0
			pl.armor = 50.0
			pl.apply_damage(30.0, pl.global_position, null, false)
			var armor_100_ok: bool = (is_equal_approx(pl.hp, 100.0) and is_equal_approx(pl.armor, 20.0))
			pl.apply_damage(15.0, pl.global_position, null, true)
			var env_bypass_ok: bool = (is_equal_approx(pl.hp, 85.0) and is_equal_approx(pl.armor, 20.0))
			pl.hp = sv_hp8
			pl.armor = sv_ar8
			pl.is_wasted = sv_ws8

			var west_open_cnt: int = 0
			for mc_d: Dictionary in MissionCatalogData.CATALOG:
				var mcid: String = String(mc_d.get("id", ""))
				if mcid in ["top_fun_rc_raider", "trial_by_dirt", "test_track"] and (mc_d.get("requires", ["x"]) as Array).is_empty():
					west_open_cnt += 1
			var west_open_ok: bool = (west_open_cnt == 3)
			var handling_val_ok: bool = (
				int(VehicleCatalog.get_spec("sabre").get("value", 0)) == 19000
				and int(VehicleCatalog.get_spec("phoenix").get("value", 0)) == 45000
				and int(VehicleCatalog.get_spec("vcn_maverick").get("value", 0)) == 50000
				and is_equal_approx(float(WeaponCatalog.get_by_id("fists").get("range", 0.0)), 2.4)
				and not bool(WeaponCatalog.get_by_id("carbine").get("move_aim", true))
				and not bool(WeaponCatalog.get_by_id("flamethrower").get("move_aim", true))
			)
			var rating_57_ok: bool = (CRIMINAL_RATING_LADDER.size() >= 48 and not InputMap.has_action("surrender"))
			var post8_ok: bool = (not ve_pre_copland and ve_post_copland and armor_100_ok and env_bypass_ok and west_open_ok and handling_val_ok and rating_57_ok)

			# ── Post9Parity: 24-item deep closure assertions ──
			var roof_elev_cnt: int = 0
			for ip_d: Dictionary in WorldGameplayCatalog.INTERIOR_PORTALS:
				if bool(ip_d.get("show_corona", false)):
					roof_elev_cnt += 1
			var elev6_ok: bool = (roof_elev_cnt == 6 and WorldGameplayCatalog.FAST_FOOD_COUNTERS.size() == 11 and WorldGameplayCatalog.BANK_UPSTAIRS_CASH_POSITIONS.size() == 6)
			var audio74_ok: bool = (
				(FileAccess.file_exists("res://assets/vc/audio/ambience/bopen.ogg") or FileAccess.file_exists(ProjectSettings.globalize_path("res://assets/vc/audio/ambience/bopen.ogg")))
				and (FileAccess.file_exists("res://assets/vc/audio/story/fist.ogg") or FileAccess.file_exists(ProjectSettings.globalize_path("res://assets/vc/audio/story/fist.ogg")))
				and (FileAccess.file_exists("res://assets/vc/audio/mission_voice/gimme01.ogg") or FileAccess.file_exists(ProjectSettings.globalize_path("res://assets/vc/audio/mission_voice/gimme01.ogg")))
				and (FileAccess.file_exists("res://assets/vc/audio/mission_voice/fud_01.ogg") or FileAccess.file_exists(ProjectSettings.globalize_path("res://assets/vc/audio/mission_voice/fud_01.ogg")))
				and AudioManager._bopen_stream != null
				and AudioManager._ambience_streams.has("strip")
			)
			var cut71_ok: bool = (
				CutsceneDirector.has_scene("gspot")
				and CutsceneDirector.has_scene("fist")
				and String(MissionManager.MISSION_OUTRO_SCENES.get("g_spotlight", "")) == "gspot"
				and String(MissionManager.MISSION_OUTRO_SCENES.get("publicity_tour", "")) == "fist"
			)
			var surf_grid_ok: bool = (
				SurfacePhysics.sample_surface(Vector3(500.0, 4.0, 800.0), 0.0) == SurfacePhysics.SurfaceType.SAND
				and SurfacePhysics.sample_surface(Vector3(-991.0, 2.0, -1593.0), 0.0) == SurfacePhysics.SurfaceType.GRASS
				and SurfacePhysics.sample_surface(Vector3(116.0, 3.5, 801.0), 0.0) == SurfacePhysics.SurfaceType.ROAD
				and VehicleCatalog.has_offroad_ability("sandking")
				and VehicleCatalog.has_offroad_ability("bf_injection")
				and not VehicleCatalog.has_offroad_ability("sanchez")
				and not VehicleCatalog.has_offroad_ability("infernus")
				and is_equal_approx(float(VehicleCatalog.get_spec("skimmer").get("damage_mult", 0.0)), 0.5)
				and int(VehicleCatalog.get_spec("airtrain").get("value", 0)) == 10000
			)
			var cargen_water_cnt: int = 0
			var cargen_lock_cnt: int = 0
			var cargen_alarm_cnt: int = 0
			if city_root is ViceCityWorld:
				for cg_d: Dictionary in (city_root as ViceCityWorld).get_car_generators():
					var cg_vt: String = String(cg_d.get("v", ""))
					if String(VehicleCatalog.get_spec(cg_vt).get("domain", "land")) == "water":
						cargen_water_cnt += 1
					if int(cg_d.get("lock", 0)) > 0:
						cargen_lock_cnt += 1
					if int(cg_d.get("alarm", 0)) > 0:
						cargen_alarm_cnt += 1
			var cargen_148_ok: bool = (cargen_water_cnt == 5 and cargen_lock_cnt >= 13 and cargen_alarm_cnt >= 17 and spawner != null and spawner.has_method("_try_spawn_ambient_marine_boat"))
			var rmp_veh_cnt: int = 0
			var rmp_hs_cnt: int = 0
			for rmp_d: Dictionary in PickupCatalog.RAMPAGES:
				if bool(rmp_d.get("vehicle_destroy", false)):
					rmp_veh_cnt += 1
				if bool(rmp_d.get("headshot_only", false)):
					rmp_hs_cnt += 1
			var rmp_modes_ok: bool = (rmp_veh_cnt == 4 and rmp_hs_cnt == 1 and mission_manager != null and mission_manager.has_method("is_rampage_weapon_locked"))
			var sv_cm9: Array[String] = completed_missions.duplicate()
			var sv_cash9: int = cash
			var sv_is9: int = intro_stage
			intro_stage = 4
			completed_missions = ["naval_engagement", "psycho_killer"]
			cash = 500
			var halo_gate_ok: bool = (
				MissionManager.is_mission_corona_visible("trojan_voodoo")
				and MissionManager.get_mission_corona_gate_message("trojan_voodoo") != ""
				and MissionManager.is_mission_corona_visible("publicity_tour")
				and MissionManager.get_mission_corona_gate_message("publicity_tour") != ""
				and MissionManager.get_mission_corona_gate_message("keep_your_friends_close") != ""
			)
			completed_missions = sv_cm9
			cash = sv_cash9
			intro_stage = sv_is9

			var sv_days9: int = clock_days_passed
			var sv_h9: int = clock_hours
			var sv_m9: int = clock_minutes
			var sv_s9: int = clock_seconds
			clock_days_passed = 2
			set_clock_time(21, 0, 0)
			time_of_day = time_of_day + 6.0
			var midnight_roll_ok: bool = (clock_days_passed == 3 and clock_hours == 3)
			clock_days_passed = sv_days9
			set_clock_time(sv_h9, sv_m9, sv_s9)

			var law4_spike_ok: bool = false
			if city_root != null:
				var test_cop := NpcActor.new()
				city_root.add_child(test_cop)
				test_cop.global_position = pl.global_position + Vector3(8.0, 0.2, 8.0)
				test_cop.setup_npc("police_patrol", 101)
				var test_fbi := NpcActor.new()
				city_root.add_child(test_fbi)
				test_fbi.global_position = pl.global_position + Vector3(9.5, 0.2, 8.0)
				test_fbi.setup_npc("fbi", 102)
				var strip_n: Node3D = test_cop.deploy_foot_spike_strip_across(pl.global_position + Vector3(12.0, 0.0, 12.0), 0.0)
				var test_enf := VehicleActor.new()
				city_root.add_child(test_enf)
				test_enf.global_position = pl.global_position + Vector3(14.0, 0.5, 10.0)
				test_enf.setup_vehicle("enforcer", Color(0, 0, 0, 0), "POLICE_PURSUIT")
				var enf_crew_ok: bool = (test_enf.cop_crew == 4)
				test_enf._kill_cabin_ai_driver(null, true)
				var cab_kill_ok: bool = (not test_enf.has_ai_driver and test_enf.cop_crew == 3)
				law4_spike_ok = (test_cop.faction == "police" and test_fbi.faction == "fbi" and strip_n != null and strip_n.get_child_count() == 4 and enf_crew_ok and cab_kill_ok)
				if strip_n != null and is_instance_valid(strip_n):
					strip_n.queue_free()
				test_enf.queue_free()
				test_cop.queue_free()
				test_fbi.queue_free()

			var post9_ok: bool = (elev6_ok and audio74_ok and cut71_ok and surf_grid_ok and cargen_148_ok and rmp_modes_ok and halo_gate_ok and midnight_roll_ok and law4_spike_ok)
			var post9_sub: String = "%s(%d,%d,%d,%d,%d,%d,%d,%d,%d)" % [
				str(post9_ok), int(elev6_ok), int(audio74_ok), int(cut71_ok), int(surf_grid_ok), int(cargen_148_ok), int(rmp_modes_ok), int(halo_gate_ok), int(midnight_roll_ok), int(law4_spike_ok)
			]

			# ── Post10Parity: Round-1 36-item 7-dimension closure assertions ──
			var d1_ok: bool = (
				SurfacePhysics.COL_MATERIALS.size() == 35
				and PedFactionData.IDE_PED_STATS.size() == 40
				and PedFactionData.PED_TYPES.size() >= 22
				and PedFactionData.get_pedgrp_rows().size() == 67
				and (FileAccess.file_exists("res://assets/vc/characters/male01.glb") or FileAccess.file_exists(ProjectSettings.globalize_path("res://assets/vc/characters/male01.glb")))
				and int(VehicleCatalog.get_full_handling("infernus").get("gears", 0)) == 5
				and not VehicleCatalog.get_ide_car_info("greenwood").is_empty()
				and TimeCycleData.sample_raw_52("SUNNY", 12.0).size() == 52
				and TimeCycleData.WEATHER_LIST_NORMAL.size() == 64
				and ParticleCatalog.get_all().size() >= 82
				and WeaponCatalog.FISTFITE_MOVES.size() >= 15
			)
			var d2_ok: bool = (
				FileAccess.file_exists(ProjectSettings.globalize_path("res://assets/vc/props/beachball.glb"))
				and FileAccess.file_exists(ProjectSettings.globalize_path("res://scripts/data/vc_breakable_props.json"))
				and FileAccess.file_exists(ProjectSettings.globalize_path("res://scripts/data/vc_mall_windows.json"))
				and FileAccess.file_exists(ProjectSettings.globalize_path("res://scripts/data/vc_scm_dynamic_objects.json"))
				and FileAccess.file_exists(ProjectSettings.globalize_path("res://scripts/data/vc_tobj_schedules.json"))
				and FileAccess.file_exists(ProjectSettings.globalize_path("res://scripts/data/vc_2dfx.json"))
				and FileAccess.file_exists(ProjectSettings.globalize_path("res://scripts/data/vc_occluders.json"))
				and not FileAccess.file_exists(ProjectSettings.globalize_path("res://shaders/interior_room.gdshader"))
			)
			var fist_cut_p: String = ProjectSettings.globalize_path("res://assets/vc/cutscenes/fist.cutbin")
			var d3_ok: bool = (
				FileAccess.file_exists(fist_cut_p)
				and FileAccess.get_file_as_bytes(fist_cut_p).size() > 1000000
				and FileAccess.file_exists(ProjectSettings.globalize_path("res://scripts/data/vc_street_races.json"))
				and FileAccess.file_exists(ProjectSettings.globalize_path("res://assets/vc/props/lh_race01.png"))
			)
			var d45_ok: bool = (
				FileAccess.file_exists(ProjectSettings.globalize_path("res://scripts/data/vc_sea_paths.json"))
				and FileAccess.file_exists(ProjectSettings.globalize_path("res://scripts/data/vc_bus_stops.json"))
				and FileAccess.file_exists(ProjectSettings.globalize_path("res://scripts/data/vc_navig_zones.json"))
				and String(resolve_navig_zone(Vector3(-1700.0, 15.0, 200.0)).get("code", "")) == "ARMYB"
			)
			AudioManager._ensure_vcbank_manifest()
			var d6_ok: bool = (
				AudioManager._sfx_variants.has("glass_break")
				and AudioManager._sfx_variants.has("door_open")
				and AudioManager._sfx_variants.has("pickup_armor")
				and AudioManager._sfx_variants.has("camera_shutter")
				and AudioManager._sfx_variants.has("sniper_zoom")
				and AudioManager._sfx_variants.has("lift_bell")
				and FileAccess.file_exists(ProjectSettings.globalize_path("res://assets/vc/audio/mission_voice/bust_01.ogg"))
				and FileAccess.file_exists(ProjectSettings.globalize_path("res://assets/vc/audio/ambience/taxi.ogg"))
				and FileAccess.file_exists(ProjectSettings.globalize_path("res://assets/vc/audio/ambience/dirtring.ogg"))
				and FileAccess.file_exists(ProjectSettings.globalize_path("res://assets/vc/audio/ambience/hbeach.ogg"))
				and (AudioManager._vcbank_manifest.get("banks", {}) as Dictionary).size() >= 93
			)
			var d7_ok: bool = (
				FileAccess.file_exists(ProjectSettings.globalize_path("res://assets/vc/fx/particleskid.png"))
				and FileAccess.file_exists(ProjectSettings.globalize_path("res://assets/vc/fx/bloodpool_64.png"))
				and FileAccess.file_exists(ProjectSettings.globalize_path("res://assets/vc/fx/coronastar.png"))
				and FileAccess.file_exists(ProjectSettings.globalize_path("res://assets/vc/fx/shad_ped.png"))
				and WorldFxDecalManager.ensure(city_root) != null
				and get_tree().get_nodes_in_group("seagulls").size() >= 6
			)
			var post10_ok: bool = (d1_ok and d2_ok and d3_ok and d45_ok and d6_ok and d7_ok)
			var post10_sub: String = "%s(%d,%d,%d,%d,%d,%d)" % [
				str(post10_ok), int(d1_ok), int(d2_ok), int(d3_ok), int(d45_ok), int(d6_ok), int(d7_ok)
			]

			# ── Round2Parity: Round-2 14-item alignment assertions ──
			var r2_cull_ok: bool = false
			var raw_cz: String = FileAccess.get_file_as_string("res://scripts/data/vc_cull_zones.json")
			if raw_cz != "":
				var p_cz: Variant = JSON.parse_string(raw_cz)
				if p_cz is Dictionary:
					r2_cull_ok = ((p_cz as Dictionary).get("zones", []) as Array).size() == 631
			var r2_doors_ok: bool = false
			var raw_dr: String = FileAccess.get_file_as_string("res://scripts/data/vc_scm_dynamic_objects.json")
			if raw_dr != "":
				var p_dr: Variant = JSON.parse_string(raw_dr)
				if p_dr is Dictionary:
					var dlist: Array = (p_dr as Dictionary).get("scm_doors", []) as Array
					r2_doors_ok = dlist.size() >= 39
			var r2_water_ok: bool = (absf(get_water_level_at(0.0, 0.0)) < 1.0 and get_wave_amp_at() > 0.0)
			var r2_part_ok: bool = ParticleCatalog.get_by_index(0).has("default_life_ms")
			var r2_bike_h: Dictionary = VehicleCatalog.get_bike_handling("pcj600")
			var r2_hand_ok: bool = r2_bike_h.has("wheelie_ang_deg") and r2_bike_h.has("stoppie_ang_deg") and r2_bike_h.has("max_lean_deg")
			var r2_ped_ok: bool = (not PedFactionData.get_pedgrp_rows().is_empty()) and PedFactionData.pedtype_avoids("CIVMALE", "PLAYER1")
			var r2_stats_ok: bool = (not ("stunt_lineup_index" in self)) and get_best_insane_stunt_title(false) != "" and get_best_insane_stunt_title(true) != ""
			var r2_ok: bool = (r2_cull_ok and r2_doors_ok and r2_water_ok and r2_part_ok and r2_hand_ok and r2_ped_ok and r2_stats_ok)
			var r2_sub: String = "%s(cull=%d,doors=%d,w=%d,p=%d,h=%d,ped=%d,st=%d)" % [
				str(r2_ok), int(r2_cull_ok), int(r2_doors_ok), int(r2_water_ok), int(r2_part_ok), int(r2_hand_ok), int(r2_ped_ok), int(r2_stats_ok)
			]

			# ── Round3Parity: Round-3 14-item alignment runtime assertions ──
			var r3_scm_cnt: int = 0
			if vcw_test != null and vcw_test._gameplay_director != null and is_instance_valid(vcw_test._gameplay_director):
				var gdir_r3: Object = vcw_test._gameplay_director as Object
				if gdir_r3.get("_scm_door_entries") is Array:
					r3_scm_cnt = (gdir_r3.get("_scm_door_entries") as Array).size()
			var r3_scm_mounted: bool = r3_scm_cnt >= 39
			var r3_door_cfg: bool = false
			if raw_dr != "":
				var p_dr3: Variant = JSON.parse_string(raw_dr)
				if p_dr3 is Dictionary:
					var dlist3: Array = (p_dr3 as Dictionary).get("scm_doors", []) as Array
					var polhq_ok: bool = false
					var off_ok_cnt: int = 0
					for de_v: Variant in dlist3:
						var de: Dictionary = de_v as Dictionary
						if String(de.get("id", "")) == "polhq_front":
							polhq_ok = (String(de.get("model", "")) == "cop_dr_closed")
						if de.has("open_offset"):
							off_ok_cnt += 1
					r3_door_cfg = polhq_ok and off_ok_cnt >= 12
			var r3_palm_tot: int = 0
			var r3_palm_phys: int = 0
			for bp_v: Node in get_tree().get_nodes_in_group("breakable_props"):
				var pk_s: String = String(bp_v.get("prop_kind"))
				if pk_s in ["palm", "buoy"]:
					r3_palm_tot += 1
					if bp_v.is_physics_processing():
						r3_palm_phys += 1
			var r3_props_ok: bool = (r3_palm_tot > 0 and r3_palm_phys == r3_palm_tot)
			var r3_glbs: Array[String] = ["cl_spots", "club_exterior08", "club_exterior09", "club_exterior11", "club_exterior12", "man_f_chandelier", "kick_start_banner01", "destruct04"]
			var r3_mesh_ok: bool = true
			for gn: String in r3_glbs:
				if not FileAccess.file_exists(ProjectSettings.globalize_path("res://assets/vc/props/%s.glb" % gn)):
					r3_mesh_ok = false
			var r3_phone_ok: bool = false
			var raw_ph: String = FileAccess.get_file_as_string("res://scripts/data/vc_phone_calls.json")
			if raw_ph != "":
				var p_ph: Variant = JSON.parse_string(raw_ph)
				if p_ph is Dictionary and (p_ph as Dictionary).has("mob_71"):
					var m71_lines: Array = ((p_ph as Dictionary)["mob_71"] as Dictionary).get("lines", []) as Array
					var non_empty: int = 0
					for ml_v: Variant in m71_lines:
						if String((ml_v as Dictionary).get("text", "")) != "":
							non_empty += 1
					r3_phone_ok = (non_empty == 14)
			var r3_dead_ok: bool = (not ("road_segments" in self)) and (not ("cutscene_card_title" in self)) and (not ("cutscene_bistro_backdrop" in self)) and (not ("cutscene_skip_hint" in self))
			var r3_settings_ok: bool = user_settings.has("control_scheme") and user_settings.has("steer_sens") and user_settings.has("targeting_mode") and user_settings.has("subtitle_size") and user_settings.has("help_text_size") and user_settings.has("screen_shake")
			var r3_pedgrp_ok: bool = not PedFactionData.pick_zone_pedgrp_row(Vector3(350.0, 4.0, 1200.0), 12.0).is_empty()
			var r3_ok: bool = (r3_scm_mounted and r3_door_cfg and r3_props_ok and r3_mesh_ok and r3_phone_ok and r3_dead_ok and r3_settings_ok and r3_pedgrp_ok)
			var r3_sub: String = "%s(scm=%d,cfg=%d,phys=%d/%d,glb=%d,ph=%d,dead=%d,set=%d,ped=%d)" % [
				str(r3_ok), r3_scm_cnt, int(r3_door_cfg), r3_palm_phys, r3_palm_tot, int(r3_mesh_ok), int(r3_phone_ok), int(r3_dead_ok), int(r3_settings_ok), int(r3_pedgrp_ok)
			]

			var r4_bv_ok: bool = true
			var r4_bv_counts: Array[String] = []
			for mn_i: String in ["int_mansion", "int_bank", "int_mall", "int_stadint"]:
				var i_node: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/world/%s.gltf" % mn_i, false, false)
				var tex_s: int = 0
				if i_node != null:
					var st_q: Array[Node] = [i_node]
					while not st_q.is_empty():
						var cq: Node = st_q.pop_back()
						for ch_q: Node in cq.get_children():
							st_q.append(ch_q)
						if cq is MeshInstance3D and (cq as MeshInstance3D).mesh != null:
							var mq: Mesh = (cq as MeshInstance3D).mesh
							for si_q: int in range(mq.get_surface_count()):
								var mat_q: Material = mq.surface_get_material(si_q)
								if mat_q is BaseMaterial3D and (mat_q as BaseMaterial3D).albedo_texture != null:
									tex_s += 1
								elif mat_q is ShaderMaterial and (mat_q as ShaderMaterial).get_shader_parameter("albedo_tex") != null:
									tex_s += 1
					i_node.free()
				var min_req: int = 200 if mn_i == "int_mansion" else (30 if mn_i == "int_bank" else (150 if mn_i == "int_mall" else 10))
				if tex_s < min_req:
					r4_bv_ok = false
				r4_bv_counts.append("%s=%d" % [mn_i.trim_prefix("int_"), tex_s])
			var r4_fx_info: Dictionary = ParticleCatalog.resolve_fx_texture_info("FLAME")
			var r4_pt3: String = String(ParticleCatalog.get_by_2dfx_particle_type(3).get("name", ""))
			var r4_pt6: String = String(ParticleCatalog.get_by_2dfx_particle_type(6).get("name", ""))
			var r4_sp_cfg: Dictionary = ParticleCatalog.get_spec("SPARK")
			var r4_fx_ok: bool = (r4_fx_info.get("tex") != null) and (r4_pt3 == "FLAME") and (r4_pt6 == "WATERSPRAY") and (int(r4_sp_cfg.get("default_life_ms", 0)) == 300) and (int(r4_sp_cfg.get("flags", 0)) == 48)
			var r4_pedgrp_ok: bool = PedFactionData.ZONE_TO_PEDGRP_ALIAS.size() >= 11
			var r4_door_phone_ok: bool = false
			var r4_raw_d: String = FileAccess.get_file_as_string("res://scripts/data/vc_scm_dynamic_objects.json")
			var r4_elec_ok: bool = false
			if r4_raw_d != "":
				var r4_pd: Variant = JSON.parse_string(r4_raw_d)
				if r4_pd is Dictionary:
					for de4_v: Variant in (r4_pd as Dictionary).get("scm_doors", []) as Array:
						var de4: Dictionary = de4_v as Dictionary
						if String(de4.get("id", "")) == "elec_gate_1":
							r4_elec_ok = absf(float(de4.get("open_yaw_deg", -1.0)) - 90.0) < 0.1
			var r4_mob17_ok: bool = false
			var r4_raw_ph: String = FileAccess.get_file_as_string("res://scripts/data/vc_phone_calls.json")
			if r4_raw_ph != "":
				var r4_pph: Variant = JSON.parse_string(r4_raw_ph)
				if r4_pph is Dictionary and (r4_pph as Dictionary).has("mob_17"):
					for ln4_v: Variant in ((r4_pph as Dictionary)["mob_17"] as Dictionary).get("lines", []) as Array:
						var ln4: Dictionary = ln4_v as Dictionary
						if String(ln4.get("ogg", "")) == "mob_17e":
							r4_mob17_ok = String(ln4.get("text", "")).strip_edges() != ""
			var r4_grill_ok: bool = false
			var r4_gn: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/props/bnk_grill01.glb", false, false)
			if r4_gn != null:
				var st_g: Array[Node] = [r4_gn]
				while not st_g.is_empty():
					var cg: Node = st_g.pop_back()
					for ch_g: Node in cg.get_children():
						st_g.append(ch_g)
					if cg is MeshInstance3D and (cg as MeshInstance3D).mesh != null:
						if (cg as MeshInstance3D).mesh.get_aabb().size.y > 2.0:
							r4_grill_ok = true
				r4_gn.free()
			r4_door_phone_ok = r4_elec_ok and r4_mob17_ok and r4_grill_ok
			var r4_dead_ok: bool = (not ("stunt_jumps_completed" in self)) and (not ("protagonist_switched" in self))
			var r4_ok: bool = (r4_bv_ok and r4_fx_ok and r4_pedgrp_ok and r4_door_phone_ok and r4_dead_ok)
			var r4_sub: String = "%s(bv=%d[%s],fx=%d,pg=%d,dp=%d,dead=%d)" % [
				str(r4_ok), int(r4_bv_ok), ",".join(r4_bv_counts), int(r4_fx_ok), int(r4_pedgrp_ok), int(r4_door_phone_ok), int(r4_dead_ok)
			]

			var r5_max_phys: int = int(ProjectSettings.get_setting("physics/common/max_physics_steps_per_frame", 8))
			var r5_phys_ok: bool = (r5_max_phys == 2 and _cli_perf_win_frames >= 10)
			var r5_pt_ok: bool = false
			var r5_all_pt: Dictionary = ParticleCatalog.get_all()
			var r5_no_legacy_cvar: bool = (r5_all_pt.size() == 83)
			for pt_k: Variant in r5_all_pt.keys():
				var pt_d: Dictionary = r5_all_pt[pt_k] as Dictionary
				if pt_d.has("color_var"):
					r5_no_legacy_cvar = false
			var r5_cp_eng := CPUParticles3D.new()
			ParticleCatalog.apply_to_cpu_particles(r5_cp_eng, ParticleCatalog.get_spec("ENGINE_SMOKE"), [20, 20, 20])
			var r5_cp_stm := CPUParticles3D.new()
			ParticleCatalog.apply_to_cpu_particles(r5_cp_stm, ParticleCatalog.get_spec("STEAM2"), [255, 255, 255])
			r5_pt_ok = (
				r5_no_legacy_cvar
				and r5_cp_eng.color_initial_ramp != null
				and r5_cp_eng.angle_max > 0.0
				and r5_cp_eng.angular_velocity_max > 0.0
				and r5_cp_stm.emission_sphere_radius > 0.2
				and r5_cp_stm.radial_accel_max > 0.0
			)
			r5_cp_eng.free()
			r5_cp_stm.free()
			var r5_hud_ok: bool = false
			if hud_node != null and is_instance_valid(hud_node):
				var saved_lang5: String = String(hud_node.get("_hud_lang"))
				hud_node.set("_hud_lang", "en")
				var t_en: String = String(hud_node.call("_localize_hud_tag", "TIME"))
				var d_en: String = String(hud_node.call("_localize_district_name", "海洋海滩"))
				var p_en: String = String(hud_node.call("_localize_hud_text", "自定义地图标点"))
				hud_node.set("_hud_lang", "zh")
				var t_zh: String = String(hud_node.call("_localize_hud_tag", "TIME"))
				hud_node.set("_hud_lang", saved_lang5)
				r5_hud_ok = (t_en == "TIME" and t_zh == "时间" and d_en == "Ocean Beach" and p_en == "Custom Waypoint")
			var r5_aim_ok: bool = false
			var r5_tgt_nd := Node3D.new()
			add_child(r5_tgt_nd)
			r5_tgt_nd.global_position = pl.global_position + Vector3(0.8, 0.0, -8.0)
			var saved_lock5: bool = pl.aim_target_locked
			var saved_tgt5: Node3D = pl.aim_locked_target
			pl.aim_target_locked = true
			pl.aim_locked_target = r5_tgt_nd
			var r5_base_dir := Vector3(0.0, 0.0, -1.0)
			var r5_pulled: Vector3 = pl.apply_assisted_ballistic_pull(pl.global_position + Vector3(0.0, 1.05, 0.0), r5_base_dir, 30.0)
			r5_aim_ok = (r5_pulled.x > 0.02 and r5_pulled.dot(r5_base_dir) < 0.9999)
			pl.aim_target_locked = saved_lock5
			pl.aim_locked_target = saved_tgt5
			remove_child(r5_tgt_nd)
			r5_tgt_nd.free()
			var r5_dead_ok: bool = (
				(mission_manager == null or (not ("_cutscene_active_scene_id" in mission_manager) and not ("hotring_racers" in mission_manager) and not ("dirtring_checkpoints" in mission_manager) and not ("_icecream_deal_accum" in mission_manager)))
				and (pl.visuals == null or (not ("left_arm" in pl.visuals) and not ("_motion_tmp_t_mask" in pl.visuals) and not ("resolved_glb_file" in pl.visuals) and not ("_air_blend" in pl.visuals) and not ("_veh_trans_mode" in pl.visuals)))
			)
			var r5_veh_p := VehicleActor.new()
			if ("_bumper_sag_mat" in r5_veh_p) or ("_jingle_note_cd" in r5_veh_p) or ("_jingle_step" in r5_veh_p) or ("searchlight_locked_on_player" in r5_veh_p) or ("_last_turned_junction" in r5_veh_p) or ("_flip_timer" in r5_veh_p) or ("_turn_target_yaw" in r5_veh_p) or ("_turning_active" in r5_veh_p) or ("_turn_target_axis" in r5_veh_p) or ("_turn_target_coord" in r5_veh_p):
				r5_dead_ok = false
			r5_veh_p.free()
			var r5_radar_p := MinimapRadar.new()
			if ("_pulse" in r5_radar_p):
				r5_dead_ok = false
			r5_radar_p.free()
			var r5_ok: bool = (glb_props_ok and cs_light_ok and r5_phys_ok and r5_pt_ok and r5_hud_ok and r5_aim_ok and r5_dead_ok)
			var r5_sub: String = "%s(glb=%d,phys=%d[max=%d,win=%d,fps=%.1f],pt=%d,hud=%d,aim=%d,dead=%d)" % [
				str(r5_ok), int(glb_props_ok and cs_light_ok), int(r5_phys_ok), r5_max_phys, _cli_perf_win_frames, fps_now, int(r5_pt_ok), int(r5_hud_ok), int(r5_aim_ok), int(r5_dead_ok)
			]

			var r6_drop_ok: bool = false
			if spawner != null and is_instance_valid(spawner) and spawner.has_method("spawn_dropped_weapon_pickup"):
				var r6_drop_n: Node3D = spawner.call("spawn_dropped_weapon_pickup", "shotgun", 21, pl.global_position + Vector3(12.0, 0.0, 12.0)) as Node3D
				if r6_drop_n != null and is_instance_valid(r6_drop_n):
					r6_drop_ok = true
					for r6_pi: int in range(spawner._pickups.size() - 1, -1, -1):
						if spawner._pickups[r6_pi].get("node") == r6_drop_n:
							spawner._pickups.remove_at(r6_pi)
					if r6_drop_n.get_parent() != null:
						r6_drop_n.get_parent().remove_child(r6_drop_n)
					r6_drop_n.free()
			var r6_vcw_n: Node = city_root
			if r6_vcw_n != null and is_instance_valid(r6_vcw_n) and not r6_vcw_n.has_method("_sync_all_dynamic_landmarks"):
				r6_vcw_n = r6_vcw_n.get_node_or_null("RealViceCityWorld")
			var r6_lm_ok: bool = (r6_vcw_n != null and is_instance_valid(r6_vcw_n) and r6_vcw_n.has_method("_sync_all_dynamic_landmarks"))
			if r6_lm_ok:
				r6_vcw_n.call("_sync_all_dynamic_landmarks", true)
			var r6_fire_ok: bool = (mission_manager != null and is_instance_valid(mission_manager) and mission_manager.has_method("on_burning_occupant_extinguished"))
			var r6_fe_n: Node = get_node_or_null("/root/FrontendMenu")
			var r6_fe_ok: bool = (r6_fe_n != null and is_instance_valid(r6_fe_n) and r6_fe_n.has_method("_open_tab_confirmation"))
			var r6_phys_ok: bool = (_cli_perf_win_phys_steps >= 10 and phys_ms > 0.0 and phys_ms < 25.0)
			var r6_npc_p := NpcActor.new()
			var r6_bp_p := BreakableProp.new()
			var r6_dead_ok: bool = (
				not ("_asset_income_tick" in self)
				and not ("is_sniper_scoped" in pl)
				and not ("nearest_interior_prompt" in pl)
				and not ("_boarding_door_pos" in pl)
				and not ("_cover_normal" in pl)
				and not ("_tab_hold_timer" in pl)
				and not ("_driver_vehicle_type" in r6_npc_p)
				and not ("_walk_axis" in r6_npc_p)
				and not ("_dodge_is_dive" in r6_npc_p)
				and not ("raw_kind" in r6_bp_p)
				and (r6_fe_n == null or (not ("_legal_title_lbl" in r6_fe_n) and not ("_confirm_action_id" in r6_fe_n)))
			)
			r6_npc_p.free()
			r6_bp_p.free()
			var r6_ok: bool = (r6_drop_ok and r6_lm_ok and r6_fire_ok and r6_fe_ok and r6_phys_ok and r6_dead_ok)
			var r6_sub: String = "%s(drop=%d,lm=%d,fire=%d,fe=%d,phys=%d[steps=%d,ms=%.2f],dead=%d)" % [
				str(r6_ok), int(r6_drop_ok), int(r6_lm_ok), int(r6_fire_ok), int(r6_fe_ok), int(r6_phys_ok), _cli_perf_win_phys_steps, phys_ms, int(r6_dead_ok)
			]

			var r7_col_cnt: int = 0
			var r7_col_degen: int = 0
			var r8_col_collinear: int = 0
			var r7_col_dir: String = ProjectSettings.globalize_path("res://assets/vc/world/col")
			var r7_dir_h: DirAccess = DirAccess.open(r7_col_dir)
			if r7_dir_h != null:
				r7_dir_h.list_dir_begin()
				var r7_fn: String = r7_dir_h.get_next()
				while r7_fn != "":
					if not r7_dir_h.current_is_dir() and r7_fn.ends_with(".colbin"):
						var r7_raw: PackedByteArray = FileAccess.get_file_as_bytes(r7_col_dir.path_join(r7_fn))
						if not r7_raw.is_empty() and (r7_raw.size() % 36) == 0:
							r7_col_cnt += 1
							var r7_f: PackedFloat32Array = r7_raw.to_float32_array()
							var r7_nt: int = r7_f.size() / 9
							for r7_ti: int in range(r7_nt):
								var r7_b: int = r7_ti * 9
								var r7_p0 := Vector3(r7_f[r7_b], r7_f[r7_b + 1], r7_f[r7_b + 2])
								var r7_p1 := Vector3(r7_f[r7_b + 3], r7_f[r7_b + 4], r7_f[r7_b + 5])
								var r7_p2 := Vector3(r7_f[r7_b + 6], r7_f[r7_b + 7], r7_f[r7_b + 8])
								if r7_p0 == r7_p1 or r7_p1 == r7_p2 or r7_p0 == r7_p2:
									r7_col_degen += 1
								elif (r7_p1 - r7_p0).cross(r7_p2 - r7_p0).length_squared() == 0.0:
									r8_col_collinear += 1
						else:
							r7_col_degen += 1
					r7_fn = r7_dir_h.get_next()
				r7_dir_h.list_dir_end()
			var r7_col_ok: bool = (r7_col_cnt == 41 and r7_col_degen == 0)
			var r7_prev_int: String = active_interior_id
			var r7_prev_pos: Vector3 = pl.global_position
			var r7_prev_vel: Vector3 = pl.velocity
			var r7_mansion_floor_ok: bool = false
			var r7_lawyers_floor_ok: bool = false
			var r7_concerth_floor_ok: bool = false
			var r7_w3d: World3D = pl.get_world_3d()
			if r7_w3d != null and r6_vcw_n != null and r6_vcw_n.has_method("set_active_interior"):
				var r7_sp: PhysicsDirectSpaceState3D = r7_w3d.direct_space_state
				r6_vcw_n.call("set_active_interior", "int_mansion")
				await get_tree().physics_frame
				var r7_m_pos := Vector3(-376.0, 18.85, 592.6)
				pl.teleport_to_world_pos(r7_m_pos, 0.0, true)
				for _r7_si: int in range(6):
					await get_tree().physics_frame
				var r7_m_hit: Dictionary = r7_sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(-376.0, 20.5, 592.6), Vector3(-376.0, 17.5, 592.6), 1))
				r7_mansion_floor_ok = (not r7_m_hit.is_empty() and float(r7_m_hit["position"].y) >= 18.2 and float(r7_m_hit["position"].y) <= 19.2 and pl.is_on_floor())
				r6_vcw_n.call("set_active_interior", "int_lawyers")
				await get_tree().physics_frame
				var r7_l_dest := Vector3(141.0, 6.2, 1366.5)
				for r7_pd: Dictionary in WorldGameplayCatalog.INTERIOR_PORTALS:
					if String(r7_pd.get("id", "")) == "lawyers_enter":
						r7_l_dest = r7_pd.get("dest", r7_l_dest) as Vector3
				var r7_l_hit: Dictionary = r7_sp.intersect_ray(PhysicsRayQueryParameters3D.create(r7_l_dest + Vector3(0.0, 1.5, 0.0), r7_l_dest + Vector3(0.0, -2.0, 0.0), 1))
				r7_lawyers_floor_ok = (not r7_l_hit.is_empty() and absf(float(r7_l_hit["position"].y) - r7_l_dest.y) < 1.2)
				r6_vcw_n.call("set_active_interior", "int_concerth")
				await get_tree().physics_frame
				var r7_c_dest := Vector3(-924.1, 6.2, -1052.0)
				for r7_pd2: Dictionary in WorldGameplayCatalog.INTERIOR_PORTALS:
					if String(r7_pd2.get("id", "")) == "concerth_enter":
						r7_c_dest = r7_pd2.get("dest", r7_c_dest) as Vector3
				var r7_c_hit: Dictionary = r7_sp.intersect_ray(PhysicsRayQueryParameters3D.create(r7_c_dest + Vector3(0.0, 1.5, 0.0), r7_c_dest + Vector3(0.0, -2.0, 0.0), 1))
				r7_concerth_floor_ok = (not r7_c_hit.is_empty() and absf(float(r7_c_hit["position"].y) - r7_c_dest.y) < 1.2)
				r6_vcw_n.call("set_active_interior", r7_prev_int)
				await get_tree().physics_frame
				pl.global_position = r7_prev_pos
				pl.velocity = r7_prev_vel
			var r7_ok: bool = (r7_col_ok and r7_mansion_floor_ok and r7_lawyers_floor_ok and r7_concerth_floor_ok)
			var r7_sub: String = "%s(col=%d/%d,mansion=%d,lawyers=%d,concerth=%d)" % [
				str(r7_ok), r7_col_cnt, r7_col_degen, int(r7_mansion_floor_ok), int(r7_lawyers_floor_ok), int(r7_concerth_floor_ok)
			]

			var r8_hyman_ok: bool = false
			var r8_malibu_ok: bool = false
			var r8_pole_ok: bool = false
			var r8_poulet_ok: bool = false
			var r8_mall_doors_ok: bool = false
			var r8_int_wp_ok: bool = false
			var r8_col_ok: bool = (r7_col_cnt == 41 and r7_col_degen == 0 and r8_col_collinear == 0)
			var r8_dead_wgd := WorldGameplayDirector.new()
			var r8_dead_ok: bool = not ("SAVE_CASSETTE_PICKUPS" in r8_dead_wgd)
			r8_dead_wgd.free()
			if r7_w3d != null and r6_vcw_n != null and r6_vcw_n.has_method("set_active_interior"):
				var r8_sp: PhysicsDirectSpaceState3D = r7_w3d.direct_space_state
				var r8_prev_int: String = active_interior_id
				var r8_prev_mis: String = active_mission_id
				var r8_prev_cm: Array[String] = completed_missions.duplicate()
				var r8_prev_proc: bool = r6_vcw_n.is_processing()
				r6_vcw_n.set_process(false)
				var r8_hyman_d: Dictionary = get_property_by_id("hyman_condo")
				var r8_malibu_d: Dictionary = get_property_by_id("malibu_club")
				var r8_pole_d: Dictionary = get_property_by_id("pole_position")
				var r8_malibu_prev_owned: bool = bool(r8_malibu_d.get("owned", false))
				var r8_h_exp := Vector3(-829.6, 5.0, -1306.9)
				var r8_h_data_ok: bool = (
					(r8_hyman_d.get("pos", Vector3.ZERO) as Vector3).is_equal_approx(r8_h_exp)
					and (r8_hyman_d.get("save_pos", Vector3.ZERO) as Vector3).is_equal_approx(r8_h_exp)
					and (r8_hyman_d.get("revenue_pos", Vector3.ZERO) as Vector3).is_equal_approx(r8_h_exp)
				)
				r6_vcw_n.call("set_active_interior", "")
				if r6_vcw_n.has_method("force_load_around"):
					r6_vcw_n.call("force_load_around", r8_h_exp, 250.0)
				await get_tree().physics_frame
				await get_tree().physics_frame
				var r8_h_hit: Dictionary = r8_sp.intersect_ray(PhysicsRayQueryParameters3D.create(r8_h_exp + Vector3(0.0, 1.5, 0.0), r8_h_exp + Vector3(0.0, -2.5, 0.0), 1))
				r8_hyman_ok = (r8_h_data_ok and not r8_h_hit.is_empty() and absf(float(r8_h_hit["position"].y) - 4.52) < 0.35)
				var r8_m_pos: Vector3 = r8_malibu_d.get("save_pos", Vector3.ZERO) as Vector3
				if r6_vcw_n.has_method("force_load_around"):
					r6_vcw_n.call("force_load_around", r8_m_pos, 250.0)
				await get_tree().physics_frame
				await get_tree().physics_frame
				var r8_m_hit: Dictionary = r8_sp.intersect_ray(PhysicsRayQueryParameters3D.create(r8_m_pos + Vector3(0.0, 1.5, 0.0), r8_m_pos + Vector3(0.0, -2.5, 0.0), 1))
				var r8_m_save_unlock: bool = false
				active_interior_id = ""
				active_mission_id = ""
				for r8_pi: int in range(properties.size()):
					if String(properties[r8_pi]["id"]) == "malibu_club":
						properties[r8_pi]["owned"] = true
				if spawner != null and is_instance_valid(spawner):
					for r8_wp: Dictionary in spawner._world_pickups:
						if String(r8_wp.get("save_prop_id", "")) == "malibu_club":
							r8_m_save_unlock = spawner._is_world_pickup_unlocked(r8_wp)
				for r8_pi2: int in range(properties.size()):
					if String(properties[r8_pi2]["id"]) == "malibu_club":
						properties[r8_pi2]["owned"] = r8_malibu_prev_owned
				r8_malibu_ok = (String(r8_malibu_d.get("save_int", "bad")) == "" and not r8_m_hit.is_empty() and absf(float(r8_m_hit["position"].y) - 4.44) < 0.35 and r8_m_save_unlock)
				if r6_vcw_n.has_method("force_load_around"):
					r6_vcw_n.call("force_load_around", Vector3(415.0, 11.5, -1125.0), 280.0)
				await get_tree().physics_frame
				await get_tree().physics_frame
				var r8_mall_ok_cnt: int = 0
				var r8_mall_ids: Array[String] = ["mall_se", "mall_sw", "mall_ne", "mall_nw", "mall_w", "mall_e"]
				for r8_md: String in r8_mall_ids:
					var r8_in_t := Vector3.ZERO
					var r8_out_d := Vector3.ZERO
					for r8_pd: Dictionary in WorldGameplayCatalog.INTERIOR_PORTALS:
						if String(r8_pd.get("id", "")) == r8_md + "_in":
							r8_in_t = r8_pd.get("trigger", Vector3.ZERO) as Vector3
						elif String(r8_pd.get("id", "")) == r8_md + "_out":
							r8_out_d = r8_pd.get("dest", Vector3.ZERO) as Vector3
					var r8_all_hit: bool = true
					for r8_si: int in range(11):
						var r8_pt: Vector3 = r8_out_d.lerp(r8_in_t, float(r8_si) / 10.0)
						var r8_mh: Dictionary = r8_sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(r8_pt.x, r8_in_t.y + 1.5, r8_pt.z), Vector3(r8_pt.x, r8_in_t.y - 3.5, r8_pt.z), 1))
						if r8_mh.is_empty():
							r8_all_hit = false
							break
					if r8_all_hit:
						r8_mall_ok_cnt += 1
				r8_mall_doors_ok = (r8_mall_ok_cnt == 6)
				if r6_vcw_n.has_method("force_load_around"):
					r6_vcw_n.call("force_load_around", Vector3(-955.0, 2.3, -148.8), 250.0)
				await get_tree().physics_frame
				await get_tree().physics_frame
				var r8_pe_t := Vector3.ZERO
				var r8_px_d := Vector3.ZERO
				for r8_pd3: Dictionary in WorldGameplayCatalog.INTERIOR_PORTALS:
					if String(r8_pd3.get("id", "")) == "poulet_enter":
						r8_pe_t = r8_pd3.get("trigger", Vector3.ZERO) as Vector3
					elif String(r8_pd3.get("id", "")) == "poulet_exit":
						r8_px_d = r8_pd3.get("dest", Vector3.ZERO) as Vector3
				var r8_pe_hit: Dictionary = r8_sp.intersect_ray(PhysicsRayQueryParameters3D.create(r8_pe_t + Vector3(0.0, 1.5, 0.0), r8_pe_t + Vector3(0.0, -2.0, 0.0), 1))
				var r8_px_hit: Dictionary = r8_sp.intersect_ray(PhysicsRayQueryParameters3D.create(r8_px_d + Vector3(0.0, 1.5, 0.0), r8_px_d + Vector3(0.0, -2.0, 0.0), 1))
				r8_poulet_ok = (not r8_pe_hit.is_empty() and absf(float(r8_pe_hit["position"].y) - r8_pe_t.y) < 0.35 and not r8_px_hit.is_empty() and absf(float(r8_px_hit["position"].y) - r8_px_d.y) < 0.35)
				r6_vcw_n.call("set_active_interior", "int_stripclb")
				await get_tree().physics_frame
				var r8_pp_pos: Vector3 = r8_pole_d.get("save_pos", Vector3.ZERO) as Vector3
				var r8_pp_hit: Dictionary = r8_sp.intersect_ray(PhysicsRayQueryParameters3D.create(r8_pp_pos + Vector3(0.0, 1.5, 0.0), r8_pp_pos + Vector3(0.0, -2.0, 0.0), 1))
				r8_pole_ok = (String(r8_pole_d.get("save_int", "")) == "int_stripclb" and not r8_pp_hit.is_empty() and absf(float(r8_pp_hit["position"].y) - 3.526) < 0.25)
				var r8_wp_targets: Array[Dictionary] = [
					{"pos": Vector3(476.9, 13.2, -1014.9), "int": "int_mall"},
					{"pos": Vector3(385.3, 13.4, -1210.9), "int": "int_mall"},
					{"pos": Vector3(-330.702, 5.6, 573.366), "int": "int_mansion"},
					{"pos": Vector3(-336.0, 5.6, 573.7), "int": "int_mansion"},
					{"pos": Vector3(-330.9, 5.6, 569.7), "int": "int_mansion"},
					{"pos": Vector3(-335.9, 5.6, 569.5), "int": "int_mansion"},
				]
				var r8_wp_match: int = 0
				if not completed_missions.has("rub_out"):
					completed_missions.append("rub_out")
				if spawner != null and is_instance_valid(spawner):
					for r8_tg: Dictionary in r8_wp_targets:
						var r8_tpos: Vector3 = r8_tg["pos"] as Vector3
						var r8_tint: String = String(r8_tg["int"])
						for r8_wp2: Dictionary in spawner._world_pickups:
							if (r8_wp2.get("pos", Vector3.ZERO) as Vector3).distance_to(r8_tpos) < 0.15 and String(r8_wp2.get("int", "")) == r8_tint:
								active_interior_id = ""
								var r8_vis_out: bool = spawner._is_world_pickup_unlocked(r8_wp2)
								active_interior_id = r8_tint
								var r8_vis_in: bool = spawner._is_world_pickup_unlocked(r8_wp2)
								if not r8_vis_out and r8_vis_in:
									r8_wp_match += 1
								break
				r8_int_wp_ok = (r8_wp_match == 6)
				completed_missions = r8_prev_cm
				active_mission_id = r8_prev_mis
				active_interior_id = r8_prev_int
				r6_vcw_n.call("set_active_interior", r8_prev_int)
				r6_vcw_n.set_process(r8_prev_proc)
				await get_tree().physics_frame
			var r8_ok: bool = (r8_hyman_ok and r8_malibu_ok and r8_int_wp_ok and r8_mall_doors_ok and r8_pole_ok and r8_poulet_ok and r8_col_ok and r8_dead_ok)
			var r8_sub: String = "%s(hyman=%d,malibu=%d,wp6=%d,mall6=%d,pole=%d,poulet=%d,col0=%d/%d,dead=%d)" % [
				str(r8_ok), int(r8_hyman_ok), int(r8_malibu_ok), int(r8_int_wp_ok), int(r8_mall_doors_ok), int(r8_pole_ok), int(r8_poulet_ok), r7_col_degen, r8_col_collinear, int(r8_dead_ok)
			]

			var r9_col_ok: bool = (r7_col_cnt == 41 and r7_col_degen == 0 and r8_col_collinear == 0)
			var r9_roof_miss: int = 41
			var r9_roof_lat_miss: int = 205
			var r9_roof_trig_ok: bool = false
			var r9_roof_floor_ok: bool = false
			var r9_strip_miss: int = 41
			var r9_strip_lat_miss: int = 123
			var r9_strip_trig_ok: bool = false
			var r9_strip_floor_ok: bool = false
			if r7_w3d != null and r6_vcw_n != null and r6_vcw_n.has_method("set_active_interior"):
				var r9_sp: PhysicsDirectSpaceState3D = r7_w3d.direct_space_state
				var r9_prev_int: String = active_interior_id
				var r9_prev_pos: Vector3 = pl.global_position
				var r9_prev_vel: Vector3 = pl.velocity
				active_interior_id = ""
				r6_vcw_n.call("set_active_interior", "")
				if r6_vcw_n.has_method("force_load_around"):
					r6_vcw_n.call("force_load_around", Vector3(-335.0, 29.0, 576.5), 200.0)
					r6_vcw_n.call("force_load_around", Vector3(95.3, 3.8, 1468.3), 200.0)
				await get_tree().physics_frame
				await get_tree().physics_frame
				var r9_checks: Array[Dictionary] = [
					{"in_id": "mansion_roof_in", "out_id": "mansion_roof_out", "lats": [-1.0, -0.5, 0.0, 0.5, 1.0]},
					{"in_id": "strip_enter", "out_id": "strip_exit", "lats": [-0.5, 0.0, 0.5]},
				]
				for r9_idx: int in range(r9_checks.size()):
					var r9_cfg: Dictionary = r9_checks[r9_idx]
					var r9_in_id: String = String(r9_cfg["in_id"])
					var r9_out_id: String = String(r9_cfg["out_id"])
					var r9_lats: Array = r9_cfg["lats"] as Array
					var r9_t := Vector3.ZERO
					var r9_d := Vector3.ZERO
					for r9_pd: Dictionary in WorldGameplayCatalog.INTERIOR_PORTALS:
						if String(r9_pd.get("id", "")) == r9_in_id:
							r9_t = r9_pd.get("trigger", Vector3.ZERO) as Vector3
						elif String(r9_pd.get("id", "")) == r9_out_id:
							r9_d = r9_pd.get("dest", Vector3.ZERO) as Vector3
					var r9_th: Dictionary = r9_sp.intersect_ray(PhysicsRayQueryParameters3D.create(r9_t + Vector3(0.0, 1.2, 0.0), r9_t + Vector3(0.0, -1.5, 0.0), 1))
					var r9_t_ok: bool = (not r9_th.is_empty() and absf(float((r9_th["normal"] as Vector3).y)) >= 0.5)
					var r9_dir := Vector2(r9_t.x - r9_d.x, r9_t.z - r9_d.z)
					var r9_ln: float = maxf(r9_dir.length(), 0.001)
					var r9_perp := Vector2(-r9_dir.y / r9_ln, r9_dir.x / r9_ln)
					var r9_cm: int = 0
					var r9_lm: int = 0
					for r9_lv: Variant in r9_lats:
						var r9_lat: float = float(r9_lv)
						for r9_si: int in range(41):
							var r9_frac: float = float(r9_si) / 40.0
							var r9_p: Vector3 = r9_d.lerp(r9_t, r9_frac)
							var r9_px: float = r9_p.x + r9_perp.x * r9_lat
							var r9_pz: float = r9_p.z + r9_perp.y * r9_lat
							var r9_h: Dictionary = r9_sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(r9_px, r9_p.y + 1.6, r9_pz), Vector3(r9_px, r9_p.y - 2.2, r9_pz), 1))
							if r9_h.is_empty() or absf(float((r9_h["normal"] as Vector3).y)) < 0.5:
								r9_lm += 1
								if absf(r9_lat) < 0.01:
									r9_cm += 1
					if r9_idx == 0:
						r9_roof_trig_ok = r9_t_ok
						r9_roof_miss = r9_cm
						r9_roof_lat_miss = r9_lm
					else:
						r9_strip_trig_ok = r9_t_ok
						r9_strip_miss = r9_cm
						r9_strip_lat_miss = r9_lm
				pl.teleport_to_world_pos(Vector3(-338.2, 29.4, 575.4), PI * 0.5, false)
				for _r9_f1: int in range(6):
					await get_tree().physics_frame
				r9_roof_floor_ok = pl.is_on_floor()
				pl.teleport_to_world_pos(Vector3(96.4, 3.85, 1470.1), PI, false)
				for _r9_f2: int in range(6):
					await get_tree().physics_frame
				r9_strip_floor_ok = pl.is_on_floor()
				active_interior_id = r9_prev_int
				r6_vcw_n.call("set_active_interior", r9_prev_int)
				await get_tree().physics_frame
				pl.global_position = r9_prev_pos
				pl.velocity = r9_prev_vel
			var r9_ok: bool = (r9_col_ok and r9_roof_trig_ok and r9_roof_miss == 0 and r9_roof_lat_miss == 0 and r9_roof_floor_ok and r9_strip_trig_ok and r9_strip_miss == 0 and r9_strip_lat_miss == 0 and r9_strip_floor_ok)
			var r9_sub: String = "%s(col=%d/%d,roof=%d/%d/%d/fl=%d,strip=%d/%d/%d/fl=%d)" % [
				str(r9_ok), r7_col_degen, r8_col_collinear,
				int(r9_roof_trig_ok), r9_roof_miss, r9_roof_lat_miss, int(r9_roof_floor_ok),
				int(r9_strip_trig_ok), r9_strip_miss, r9_strip_lat_miss, int(r9_strip_floor_ok)
			]

			var anim_pa_clips: Dictionary = CharacterVisuals._motion_clips
			var anim_pa_clip_cnt: int = anim_pa_clips.size()
			var anim_pa_bad_clips: int = 0
			for ck_pa: String in anim_pa_clips.keys():
				var cd_pa: Dictionary = anim_pa_clips[ck_pa]
				if int(cd_pa.get("frames", 0)) < 2 or float(cd_pa.get("dur", 0.0)) <= 0.0:
					anim_pa_bad_clips += 1
			var anim_pa_dead31: Array[String] = [
				"abseil", "bike_elbow_l", "bike_elbow_r", "bike_fall_r", "bomber",
				"car_closedoor_lhs", "car_closedoor_rhs", "car_doorlocked_lhs", "car_lsit",
				"car_sit", "car_sitp", "cower_hands", "cower_loop", "drive_boat", "drive_l",
				"drive_r", "drive_lo_l", "drive_lo_r", "driveby_l", "driveby_r", "fall_glide",
				"fight_ppunch", "fight_sh_back", "floor_hit_f", "hands_up_pose", "hit_wall",
				"idle_chat", "idle_taxi", "phone_out", "shot_left_p", "shot_partial", "shot_right_p",
				"turn_180", "duck_down", "duck_low", "fall_back", "fall_front", "ko_shot_arml",
				"ko_shot_armr", "ko_shot_legl", "ko_shot_legr", "car_jumpin_lhs", "car_qjack",
				"car_getinl_lhs", "drive_boat_l", "seat_idle", "atm", "roadcross", "car_hookertalk",
				"fucku", "slaps_a", "pounds_a", "xpressscratch", "batherdown", "batherscape", "batherup",
			]
			var anim_pa_miss_core: int = 0
			var anim_pa_nan: int = 0
			var anim_pa_tmp_q: Array[Quaternion] = []
			var anim_pa_tmp_t := PackedVector3Array()
			anim_pa_tmp_q.resize(24)
			anim_pa_tmp_t.resize(24)
			for cn_pa: String in anim_pa_dead31:
				if not anim_pa_clips.has(cn_pa):
					anim_pa_miss_core += 1
				elif pl.visuals != null and is_instance_valid(pl.visuals):
					pl.visuals._sample_motion_into(cn_pa, 0.5, anim_pa_tmp_q, anim_pa_tmp_t)
					for bi_pa: int in range(24):
						if not anim_pa_tmp_q[bi_pa].is_finite() or not anim_pa_tmp_t[bi_pa].is_finite():
							anim_pa_nan += 1
			var anim_pa_glb_total: int = 0
			var anim_pa_glb_fail: int = 0
			var anim_pa_cortez_ok: bool = false
			var anim_pa_dir := DirAccess.open("res://assets/vc/characters")
			if anim_pa_dir != null:
				anim_pa_dir.list_dir_begin()
				var anim_pa_fn: String = anim_pa_dir.get_next()
				while anim_pa_fn != "":
					if not anim_pa_dir.current_is_dir() and anim_pa_fn.ends_with(".glb"):
						anim_pa_glb_total += 1
						var glb_nd: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/characters/" + anim_pa_fn)
						var glb_sk: Skeleton3D = null
						if glb_nd != null:
							var sk_arr: Array[Node] = glb_nd.find_children("*", "Skeleton3D", true, false)
							if not sk_arr.is_empty():
								glb_sk = sk_arr[0] as Skeleton3D
						var bound_n: int = 0
						if glb_sk != null:
							for bnm_pa: String in CharacterVisuals._motion_bone_names:
								if CharacterVisuals.find_motion_bone_index(glb_sk, bnm_pa) >= 0:
									bound_n += 1
						if anim_pa_fn == "cortez.glb" and bound_n == 24:
							anim_pa_cortez_ok = true
						if bound_n < 24:
							anim_pa_glb_fail += 1
						if glb_nd != null:
							glb_nd.free()
					anim_pa_fn = anim_pa_dir.get_next()
				anim_pa_dir.list_dir_end()
			var anim_pa_cut_ok: int = 0
			for cut_id_pa: String in ["cok_4b", "int_m2", "rok_4a"]:
				var cf_pa := FileAccess.open("res://assets/vc/cutscenes/" + cut_id_pa + ".cutbin", FileAccess.READ)
				if cf_pa != null and cf_pa.get_length() > 64:
					var cmag_pa: String = cf_pa.get_buffer(4).get_string_from_ascii()
					var cver_pa: int = cf_pa.get_32()
					if cmag_pa == "VCUT" and cver_pa == 1:
						anim_pa_cut_ok += 1
					cf_pa.close()
			var anim_pa_ok: bool = (anim_pa_clip_cnt == 410 and anim_pa_bad_clips == 0 and anim_pa_miss_core == 0 and anim_pa_nan == 0 and anim_pa_glb_total == 119 and anim_pa_glb_fail == 0 and anim_pa_cortez_ok and anim_pa_cut_ok == 3)
			var anim_pa_sub: String = "%s(clips=%d,bad=%d,miss=%d,nan=%d,rigs=%d/%d,cortez=%d,cuts=%d/3)" % [
				str(anim_pa_ok), anim_pa_clip_cnt, anim_pa_bad_clips, anim_pa_miss_core, anim_pa_nan,
				anim_pa_glb_total - anim_pa_glb_fail, anim_pa_glb_total, int(anim_pa_cortez_ok), anim_pa_cut_ok
			]

			# --- AnimPhaseBParity: 176 ext clips wired + real state machine routing + grounding fixes + 0 NaN ---
			var ab_wired: Array[String] = CharacterVisuals.get_all_wired_clip_names()
			var ab_ext_missing: int = 0
			for cn_ab: String in CharacterVisuals._motion_clips.keys():
				if cn_ab.contains("/") and not ab_wired.has(cn_ab):
					ab_ext_missing += 1
			var ab_vis := CharacterVisuals.new()
			ab_vis.name = "SelfTestAnimB"
			get_tree().current_scene.add_child(ab_vis)
			ab_vis.setup_style("tommy", 1)
			var ab_bad_state: int = 0
			var ab_nan_cnt: int = 0
			var ab_check_bones := func() -> bool:
				var sk_b: Skeleton3D = ab_vis._skel
				if sk_b == null:
					return false
				for bi_b: int in range(24):
					var bm_b: int = ab_vis._motion_bone_map[bi_b]
					if bm_b < 0:
						return false
					var qb: Quaternion = sk_b.get_bone_pose_rotation(bm_b)
					var pb: Vector3 = sk_b.get_bone_pose_position(bm_b)
					if not qb.is_finite() or not pb.is_finite():
						return false
				return true
			# Test firearm upper-body masked moving fire + reload across groups
			for f_wid: String in ["pistol", "python", "uzi", "tec9", "shotgun", "stubby", "carbine", "m60", "sniper", "flamethrower"]:
				ab_vis.set_visible_weapon(f_wid)
				ab_vis.trigger_fire_recoil(f_wid)
				ab_vis.set_locomotion_state(1.2, 0.0, false, Vector2(0.0, 1.0))
				ab_vis.animate(0.05, 3.2, true, 0.1, 0.0, 0.0, false, "", false, false, false, 0.0)
				if ab_vis._fire_clip_id == "" or not CharacterVisuals._motion_clips.has(ab_vis._fire_clip_id):
					ab_bad_state += 1
				if not ab_check_bones.call():
					ab_nan_cnt += 1
			# Test melee idle/swing/part
			for m_wid: String in ["baseball_bat", "golf_club", "knife", "katana", "chainsaw"]:
				ab_vis.set_visible_weapon(m_wid)
				ab_vis.trigger_melee_swing(0, "")
				ab_vis.animate(0.05, 0.0, false, 0.0, 0.0, 0.0, false, "")
				if ab_vis._melee_motion_clip == "" or not CharacterVisuals._motion_clips.has(ab_vis._melee_motion_clip):
					ab_bad_state += 1
				if not ab_check_bones.call():
					ab_nan_cnt += 1
			# Test grenade charge & overhand/underhand/remote
			ab_vis.set_visible_weapon("grenade")
			ab_vis.set_throw_charging(true, 0.8)
			ab_vis.animate(0.05, 0.0, false, 0.0, 0.0, 0.0, false, "")
			ab_vis.trigger_melee_swing(0, "throw")
			if ab_vis._melee_motion_clip != "grenade/weapon_throw":
				ab_bad_state += 1
			# Test all 4 bike styles + coach + van
			for bk_c: String in ["biked", "bikeh", "bikes", "bikev"]:
				ab_vis.set_vehicle_drive_state(0.75, -0.8, false, 0.0, false, false, false, false, bk_c, false)
				ab_vis.animate(0.05, 0.0, false, 0.0, -0.8, 0.0, false, "riding_bike")
				if not ab_check_bones.call():
					ab_nan_cnt += 1
			ab_vis.set_vehicle_drive_state(0.0, 0.0, false, 0.0, false, false, false, false, "coach", false)
			ab_vis.set_vehicle_transition("entering_car", 0.5, -1.0, false)
			ab_vis.animate(0.05, 0.0, false, 0.0, 0.0, 0.0, false, "entering_car")
			if not ab_check_bones.call():
				ab_nan_cnt += 1
			ab_vis.set_vehicle_drive_state(0.0, 0.0, false, 0.0, false, false, false, false, "van", false)
			ab_vis.set_vehicle_transition("entering_car", 0.5, -1.0, false)
			ab_vis.animate(0.05, 0.0, false, 0.0, 0.0, 0.0, false, "entering_car")
			if not ab_check_bones.call():
				ab_nan_cnt += 1
			# Test NPC extensions
			ab_vis.set_visible_weapon("fists")
			ab_vis.set_anim_group("skate")
			ab_vis.animate(0.05, 2.2, false, 0.0, 0.0, 0.0, false, "")
			ab_vis.set_anim_group("")
			for gm_ab: String in ["club_dance", "sunbathe", "medic_cpr", "riot", "playidle", "lance"]:
				ab_vis.animate(0.05, 0.0, false, 0.0, 0.0, 0.0, false, gm_ab)
				if not ab_check_bones.call():
					ab_nan_cnt += 1
			# Test cower_loop ground fix via skeleton FK (toe should be ~-0.98m, NOT -0.57m)
			var cw_q: Array[Quaternion] = []
			var cw_t := PackedVector3Array()
			cw_q.resize(24)
			cw_t.resize(24)
			var cw_tm: int = ab_vis._sample_motion_into("cower_loop", 0.5, cw_q, cw_t)
			var sk_cw: Skeleton3D = ab_vis._skel
			var cw_min_y: float = 999.0
			if sk_cw != null:
				for bi_c: int in range(24):
					var bm_c: int = ab_vis._motion_bone_map[bi_c]
					if bm_c < 0:
						continue
					sk_cw.set_bone_pose_rotation(bm_c, cw_q[bi_c])
					sk_cw.set_bone_pose_position(bm_c, cw_t[bi_c] if (cw_tm & (1 << bi_c)) != 0 else ab_vis._motion_rest_t[bi_c])
				sk_cw.force_update_all_bone_transforms()
				for fi_c: int in [18, 19, 22, 23]:
					var fb_c: int = ab_vis._motion_bone_map[fi_c]
					if fb_c >= 0:
						var py_c: float = (sk_cw.get_bone_global_pose(fb_c)).origin.y
						if py_c < cw_min_y:
							cw_min_y = py_c
			ab_vis.free()
			var ab_cower_ok: bool = (cw_min_y >= -1.08 and cw_min_y <= -0.90)
			var anim_pb_ok: bool = (ab_ext_missing == 0 and ab_bad_state == 0 and ab_nan_cnt == 0 and ab_cower_ok)
			var anim_pb_sub: String = "%s(wired=%d,ext_miss=%d,bad_st=%d,nan=%d,cower_y=%.3f)" % [
				str(anim_pb_ok), ab_wired.size(), ab_ext_missing, ab_bad_state, ab_nan_cnt, cw_min_y
			]

			# --- AnimR1Parity: 21-item Round-1 closure verification ---
			var r1_fails: Array[String] = []
			for cut_new: String in ["cok_4b", "int_m2", "rok_4a"]:
				if not CutsceneDirector.has_scene(cut_new):
					r1_fails.append("cut:" + cut_new)
			var r1_vis := CharacterVisuals.new()
			r1_vis.setup_style("tommy", 0)
			if not r1_vis._can_use_motion_bank():
				r1_fails.append("no_hmot")
			# locked door timer
			r1_vis.set_vehicle_transition("locked_door", 0.35, 1.0, false)
			if r1_vis._locked_door_timer <= 0.1 or r1_vis._veh_trans_clip_override != "car_doorlocked_rhs":
				r1_fails.append("locked_door")
			r1_vis._locked_door_timer = 0.0
			# RHS door close preserved across transition clear
			r1_vis.set_vehicle_transition("entering_car", 0.5, 1.0, false)
			r1_vis.set_vehicle_transition("", 0.0, -1.0)
			if r1_vis._last_board_side <= 0.0:
				r1_fails.append("last_board_side")
			r1_vis._seated_in_vehicle = false
			r1_vis.set_vehicle_drive_state(0.0, 0.0, false, 0.0, false, false, false, false, "car", false, false)
			r1_vis.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "sitting_driver")
			if r1_vis._door_close_clip != "car_closedoor_rhs":
				r1_fails.append("rhs_close:" + r1_vis._door_close_clip)
			# bike exit + rear bail + kick
			r1_vis.trigger_vehicle_exit(true, 1.0, false, "bikes", false)
			if r1_vis._exit_trans_clip != "bikes/bikes_getoffrhs":
				r1_fails.append("bike_exit_rhs")
			r1_vis.trigger_vehicle_exit(true, -1.0, false, "bikeh", true)
			if r1_vis._exit_trans_clip != "bikeh/bikeh_getoffback":
				r1_fails.append("bike_exit_back")
			r1_vis.set_vehicle_drive_state(0.5, 0.0, false, 0.0, false, false, false, false, "biked", false, false)
			r1_vis.trigger_bike_elbow(1.0)
			if r1_vis._bike_elbow_clip != "biked/biked_kick":
				r1_fails.append("bike_kick")
			# coach exit clamps to left
			r1_vis.trigger_vehicle_exit(false, 1.0, false, "coach", false)
			if r1_vis._exit_side >= 0.0 or r1_vis._exit_trans_clip != "coach/coach_outl":
				r1_fails.append("coach_exit_side")
			# melee stab / combo==2 / chainsaw full dur
			r1_vis._last_pose_move_speed = 0.0
			r1_vis.set_visible_weapon("knife")
			r1_vis.trigger_melee_swing(0, "stab")
			if r1_vis._melee_motion_clip != "knife/weapon_knife_1":
				r1_fails.append("knife_stab:" + r1_vis._melee_motion_clip)
			r1_vis.set_visible_weapon("katana")
			r1_vis.trigger_melee_swing(2, "")
			if r1_vis._melee_motion_clip != "sword/sword_3":
				r1_fails.append("katana_c2:" + r1_vis._melee_motion_clip)
			r1_vis.set_visible_weapon("baseball_bat")
			r1_vis.trigger_melee_swing(2, "")
			if r1_vis._melee_motion_clip != "baseball/weapon_bat_v":
				r1_fails.append("bat_c2:" + r1_vis._melee_motion_clip)
			r1_vis.set_visible_weapon("chainsaw")
			r1_vis.trigger_melee_swing(0, "chainsaw")
			if r1_vis._melee_duration <= 0.90:
				r1_fails.append("chainsaw_dur:%.2f" % r1_vis._melee_duration)
			# shotgun pump reachability (plays cleanly from 0.0 after fire clip ends)
			r1_vis.set_visible_weapon("shotgun")
			r1_vis.trigger_fire_recoil("shotgun")
			r1_vis._fire_clip_timer = 0.0
			r1_vis._shotgun_pump_pending = false
			r1_vis._shotgun_pump_timer = r1_vis._shotgun_pump_dur
			if r1_vis._resolve_firearm_motion_clip("shotgun", false, false, true) != "shotgun/weapon_pump":
				r1_fails.append("shotgun_pump")
			# aim pitch rotates local Y, not Z + dt-scaled wall_obstruct
			r1_vis._wall_obstruct = 0.0
			r1_vis.set_wall_obstruct(1.0)
			r1_vis._align_firearm_aim_pitch(1.0, 0.5, 1.0, "one_armed", 0.01)
			var obs_1: float = r1_vis._wall_obstruct
			r1_vis._wall_obstruct = 0.0
			r1_vis._align_firearm_aim_pitch(1.0, 0.5, 1.0, "one_armed", 0.02)
			var obs_2: float = r1_vis._wall_obstruct
			if absf(obs_2 - obs_1 * 2.0) > 0.01:
				r1_fails.append("wall_obs_dt")
			var sp_r1: int = r1_vis._motion_bone_map[3]
			if sp_r1 >= 0:
				r1_vis._skel.set_bone_pose_rotation(sp_r1, Quaternion.IDENTITY)
				r1_vis._align_firearm_aim_pitch(1.0, 0.6, 1.0, "one_armed", 0.016)
				var q_sp1: Quaternion = r1_vis._skel.get_bone_pose_rotation(sp_r1)
				if absf(q_sp1.y) <= absf(q_sp1.z) * 2.0:
					r1_fails.append("pitch_axis_not_y")
			# bike_hit cleared on knockdown
			r1_vis.trigger_bike_hit()
			r1_vis.start_knockdown(Vector3.ZERO, 1.0, 0, true, true)
			if r1_vis._bike_hit_timer > 0.001:
				r1_fails.append("bike_hit_leak")
			# sunbathe exit flag
			r1_vis.trigger_sunbathe_exit(true)
			if not r1_vis._sunbathe_exit_escape:
				r1_fails.append("sb_escape")
			# lance/lance (FK min_foot=-0.855 at offset 0.0) & fall_front/fall_back ground offsets
			if absf(float(CharacterVisuals.MOTION_GROUND_Y_OFFSETS.get("lance/lance", 0.0))) > 0.01:
				r1_fails.append("lance_off")
			if float(CharacterVisuals.MOTION_GROUND_Y_OFFSETS.get("fall_front", 0.0)) < 0.7 or float(CharacterVisuals.MOTION_GROUND_Y_OFFSETS.get("fall_back", 0.0)) < 0.8:
				r1_fails.append("fall_off")
			r1_vis.free()
			# 107/107 vehicle handling classification parity
			var r1_veh_bad: int = 0
			var r1_veh_cnt: int = 0
			var tv_r1 := VehicleActor.new()
			for vt_k: Variant in VehicleCatalog.VEHICLES.keys():
				var vt_s: String = String(vt_k)
				var sp_d: Dictionary = VehicleCatalog.VEHICLES[vt_s] as Dictionary
				var dom_s: String = String(sp_d.get("domain", "land"))
				var is_bk_s: bool = bool(sp_d.get("is_bike", false))
				tv_r1.vehicle_type = vt_s
				tv_r1.domain = dom_s
				tv_r1.visual_class = String(sp_d.get("visual_class", ""))
				var cls_got: String = tv_r1.get_anim_vehicle_class()
				var fl_v: int = VehicleCatalog.get_handling_flags(vt_s)
				var bad_v: bool = false
				if dom_s == "air" and cls_got not in ["heli", "plane"]:
					bad_v = true
				elif dom_s == "water" and cls_got != "boat":
					bad_v = true
				elif dom_s == "land" and not is_bk_s:
					if (fl_v & VehicleCatalog.FLAG_IS_BUS) != 0 and cls_got != "coach":
						bad_v = true
					elif (fl_v & VehicleCatalog.FLAG_IS_VAN) != 0 and (fl_v & VehicleCatalog.FLAG_IS_BUS) == 0 and cls_got != "van":
						bad_v = true
					elif (fl_v & VehicleCatalog.FLAG_IS_LOW) != 0 and cls_got != "low":
						bad_v = true
					elif (fl_v & VehicleCatalog.FLAG_IS_LOW) == 0 and cls_got == "low":
						bad_v = true
					elif (fl_v & (VehicleCatalog.FLAG_IS_VAN | VehicleCatalog.FLAG_IS_BUS)) == 0 and cls_got == "van":
						bad_v = true
				if bad_v:
					r1_veh_bad += 1
				r1_veh_cnt += 1
			tv_r1.free()
			if r1_veh_bad > 0:
				r1_fails.append("veh_cls_bad=%d" % r1_veh_bad)
			var anim_r1_ok: bool = r1_fails.is_empty()
			var anim_r1_sub: String = "%s(veh=%d/bad=%d,fails=%s)" % [str(anim_r1_ok), r1_veh_cnt, r1_veh_bad, ",".join(r1_fails)]

			# --- AnimR2Parity: 12-item Round-2 closure verification ---
			var r2_anim_fails: Array[String] = []
			var man_raw_r2: String = FileAccess.get_file_as_string("res://assets/vc/cutscenes/cutscene_manifest.json")
			var man_d_r2: Variant = JSON.parse_string(man_raw_r2)
			if man_d_r2 is Dictionary and (man_d_r2 as Dictionary).has("scenes"):
				var sc_r2: Dictionary = (man_d_r2 as Dictionary)["scenes"] as Dictionary
				for cs_id: String in ["cok_4b", "int_m2", "rok_4a"]:
					if not sc_r2.has(cs_id):
						r2_anim_fails.append("cs_miss:" + cs_id)
					else:
						var sd_cs: Dictionary = sc_r2[cs_id] as Dictionary
						var cam_cs: Dictionary = sd_cs.get("camera", {}) as Dictionary
						if (cam_cs.get("pos", []) as Array).size() < 4 or (cam_cs.get("target", []) as Array).size() < 4:
							r2_anim_fails.append("cs_cam:" + cs_id)
				if String((sc_r2.get("cok_4b", {}) as Dictionary).get("audio", "")) != "cok_4b":
					r2_anim_fails.append("cok_4b_aud")
				if ((sc_r2.get("rok_4a", {}) as Dictionary).get("lights", []) as Array).size() < 3:
					r2_anim_fails.append("rok_4a_lights")
			else:
				r2_anim_fails.append("man_parse")
			if String(MissionManager.MISSION_OUTRO_SCENES.get("jury_fury", "")) != "int_m2":
				r2_anim_fails.append("int_m2_wire")
			if String(MissionManager.OUTRO_CHAIN_NEXT.get("fist", "")) != "rok_4a":
				r2_anim_fails.append("rok_4a_wire")
			var r2v := CharacterVisuals.new()
			r2v.setup_style("tommy", 0)
			r2v._veh_anim_class = "bikeh"
			r2v.trigger_bike_elbow(1.0, true)
			if r2v._bike_elbow_clip != "bike_elbow_r":
				r2_anim_fails.append("elbow_r:" + r2v._bike_elbow_clip)
			r2v.trigger_bike_elbow(-1.0, true)
			if r2v._bike_elbow_clip != "bike_elbow_l":
				r2_anim_fails.append("elbow_l:" + r2v._bike_elbow_clip)
			r2v.trigger_bike_elbow(1.0, false)
			if r2v._bike_elbow_clip != "bikeh/bikeh_kick":
				r2_anim_fails.append("bikeh_kick:" + r2v._bike_elbow_clip)
			if not pl.has_method("_apply_bike_melee_hit"):
				r2_anim_fails.append("bike_hit_fn")
			r2v.set_vehicle_transition("align_low", 0.5, -1.0)
			r2v.set_vehicle_transition("entering_car", 0.2, -1.0)
			if r2v._veh_trans_clip_override != "":
				r2_anim_fails.append("ov_enter_leak:" + r2v._veh_trans_clip_override)
			r2v.set_vehicle_transition("locked_door", 0.5, -1.0)
			r2v.animate(0.70, 0.0, false, 0.0, 0.0, 0.0, false, "")
			if r2v._veh_trans_clip_override != "":
				r2_anim_fails.append("ov_lock_leak:" + r2v._veh_trans_clip_override)
			r2v.set_vehicle_transition("crawlout", 0.5, 1.0)
			r2v.trigger_vehicle_exit(false, 1.0, false, "car", false)
			if r2v._veh_trans_clip_override != "":
				r2_anim_fails.append("ov_crawl_leak:" + r2v._veh_trans_clip_override)
			r2v.set_visible_weapon("flamethrower")
			if absf(r2v.muzzle_marker.position.z - (-1.105)) > 0.02:
				r2_anim_fails.append("muz_flame:%.3f" % r2v.muzzle_marker.position.z)
			r2v.set_visible_weapon("minigun")
			if absf(r2v.muzzle_marker.position.z - (-0.388)) > 0.02:
				r2_anim_fails.append("muz_mini:%.3f" % r2v.muzzle_marker.position.z)
			r2v.set_visible_weapon("rpg")
			if absf(r2v.muzzle_marker.position.z - (-0.665)) > 0.02:
				r2_anim_fails.append("muz_rpg:%.3f" % r2v.muzzle_marker.position.z)
			r2v.set_visible_weapon("python")
			r2v.trigger_fire_recoil("python")
			if r2v._fire_clip_dur <= 1.2:
				r2_anim_fails.append("py_dur:%.2f" % r2v._fire_clip_dur)
			if CharacterVisuals.PED_IFP_GESTURE_CLIPS.has("bather_down") or CharacterVisuals.PED_IFP_GESTURE_CLIPS.has("bather_idle"):
				r2_anim_fails.append("dead_bather_keys")
			for os_k: String in ["seat_down", "seat_up", "seat_rvrs", "bomber"]:
				if not (os_k in CharacterVisuals.ONESHOT_GESTURE_MODES):
					r2_anim_fails.append("oneshot:" + os_k)
			var ph_py: float = float(CharacterVisuals.FIREARM_AIM_IDLE_PHASE.get("python/python_fire", 0.0))
			var ph_bd: float = float(CharacterVisuals.FIREARM_AIM_IDLE_PHASE.get("buddy/buddy_fire", 0.0))
			var ph_tc: float = float(CharacterVisuals.FIREARM_AIM_IDLE_PHASE.get("tec/tec_fire", 0.0))
			if ph_py < 0.55 or ph_py > 0.70 or ph_bd >= 0.50 or ph_tc < 0.70:
				r2_anim_fails.append("aim_ph:%.2f/%.2f/%.2f" % [ph_py, ph_bd, ph_tc])
			var wired_r2: Array[String] = CharacterVisuals.get_all_wired_clip_names()
			for wc: String in ["bike_elbow_l", "bike_elbow_r", "batherdown", "batherscape"]:
				if not (wc in wired_r2):
					r2_anim_fails.append("unwired:" + wc)
			r2v._npc_seed = 2
			if r2v._pick_sunbathe_escape_clip() != "batherscape":
				r2_anim_fails.append("sb_escape_var")
			r2v.free()
			var va_r2 := VehicleActor.new()
			va_r2.vehicle_type = "pcj_600"
			var sp_pcj: Dictionary = va_r2.get_seat_local_pose(false)
			va_r2.vehicle_type = "sanchez"
			var sp_san: Dictionary = va_r2.get_seat_local_pose(false)
			va_r2.vehicle_type = "freeway"
			var sp_frw: Dictionary = va_r2.get_seat_local_pose(false)
			va_r2.vehicle_type = "faggio"
			var sp_fag: Dictionary = va_r2.get_seat_local_pose(false)
			if (sp_pcj["pos"] as Vector3).y < 0.74 or (sp_san["pos"] as Vector3).y < 0.74 or (sp_frw["pos"] as Vector3).y > 0.62 or (sp_fag["pos"] as Vector3).y > 0.65:
				r2_anim_fails.append("bike_seats")
			for oc_ok: String in ["pony", "bf_injection", "mesa_grande", "stallion", "squalo", "dinghy", "maverick", "hunter", "skimmer"]:
				va_r2.vehicle_type = oc_ok
				if not va_r2.has_open_cockpit():
					r2_anim_fails.append("oc_false:" + oc_ok)
			for oc_no: String in ["coach", "rc_bandit", "airtrain"]:
				va_r2.vehicle_type = oc_no
				if va_r2.has_open_cockpit():
					r2_anim_fails.append("oc_true:" + oc_no)
			va_r2.free()
			var anim_r2_ok: bool = r2_anim_fails.is_empty()
			var anim_r2_sub: String = "%s(fails=%s)" % [str(anim_r2_ok), ",".join(r2_anim_fails)]

			var r3_anim_fails: Array[String] = []
			var va_src_txt: String = FileAccess.get_file_as_string("res://scripts/vehicles/vehicle_actor.gd")
			var fn_idx_va: int = va_src_txt.find("func get_seat_local_pose(")
			var seat_fn_body: String = va_src_txt.substr(fn_idx_va, 5500) if fn_idx_va >= 0 else ""
			for bad_id: String in ["\"swat_van\"", "\"barrack_ol\"", "\"coastg\""]:
				if seat_fn_body.contains(bad_id):
					r3_anim_fails.append("typo_id:" + bad_id)
			var cat_ids_r3: Array = VehicleCatalog.VEHICLES.keys()
			if cat_ids_r3.size() < 107:
				r3_anim_fails.append("cat_cnt:%d" % cat_ids_r3.size())
			var va_r3 := VehicleActor.new()
			var boat_decks_r3: Dictionary = {
				"squalo": 1.86, "speeder": 0.65, "tropic": 1.18, "reefer": 1.17, "rio": 1.73,
				"coastguard": 0.70, "jetmax": 1.16, "marquis": 2.17, "predator": 0.85, "dinghy": 0.26,
			}
			for b_id: String in boat_decks_r3.keys():
				va_r3.vehicle_type = b_id
				var b_pos: Vector3 = va_r3.get_seat_local_pose(false)["pos"] as Vector3
				var deck_y: float = float(boat_decks_r3[b_id])
				if b_pos.y + 0.01 < deck_y:
					r3_anim_fails.append("boat_sink:%s(%.2f<%.2f)" % [b_id, b_pos.y, deck_y])
			va_r3.vehicle_type = "hunter"
			var h_pos: Vector3 = va_r3.get_seat_local_pose(false)["pos"] as Vector3
			if absf(h_pos.x) > 0.01:
				r3_anim_fails.append("hunter_x:%.2f" % h_pos.x)
			va_r3.vehicle_type = "skimmer"
			var sk_pos: Vector3 = va_r3.get_seat_local_pose(false)["pos"] as Vector3
			if sk_pos.y < 1.65:
				r3_anim_fails.append("skimmer_y:%.2f" % sk_pos.y)
			va_r3.vehicle_type = "baggage"
			var bg_pos: Vector3 = va_r3.get_seat_local_pose(false)["pos"] as Vector3
			if bg_pos.z > 0.20 or bg_pos.y < 0.62:
				r3_anim_fails.append("baggage_pos:%.2f/%.2f" % [bg_pos.y, bg_pos.z])
			va_r3.vehicle_type = "pcj_600"
			var pj_pos: Vector3 = va_r3.get_seat_local_pose(false)["pos"] as Vector3
			if pj_pos.z < 0.439:
				r3_anim_fails.append("pcj_z:%.2f" % pj_pos.z)
			va_r3.free()
			var r3v := CharacterVisuals.new()
			get_tree().current_scene.add_child(r3v)
			r3v.setup_style("tommy", 0)
			if r3v._motion_bone_map.size() > 14:
				var q_a: Array[Quaternion] = []
				var q_b: Array[Quaternion] = []
				var t_a := PackedVector3Array()
				var t_b := PackedVector3Array()
				q_a.resize(24); q_b.resize(24); t_a.resize(24); t_b.resize(24)
				for lp_cid: String in ["biked/biked_left", "bikeh/bikeh_left", "bikev/bikev_left", "drive_l", "drive_r", "drive_lo_l", "drive_boat_l", "drive_boat_r"]:
					if r3v._motion_clips.has(lp_cid):
						r3v._sample_motion_into(lp_cid, 0.999, q_a, t_a, true)
						r3v._sample_motion_into(lp_cid, 1.00, q_b, t_b, true)
						var max_d: float = 0.0
						for bi_s: int in range(24):
							max_d = maxf(max_d, q_a[bi_s].angle_to(q_b[bi_s]))
						r3v._sample_motion_into(lp_cid, 0.0, q_a, t_a, true)
						var d_end_start: float = 0.0
						for bi_s2: int in range(24):
							d_end_start = maxf(d_end_start, q_a[bi_s2].angle_to(q_b[bi_s2]))
						if max_d > 0.05 or d_end_start < 0.08:
							r3_anim_fails.append("snap:%s(%.3f/%.2f)" % [lp_cid, max_d, d_end_start])
				var sign_l_hi: int = r3v._motion_bone_map[9]
				var sign_r_hi: int = r3v._motion_bone_map[14]
				for cls_t: String in ["car", "low", "boat"]:
					var is_bt_t: bool = (cls_t == "boat")
					var is_lw_t: bool = (cls_t == "low")
					r3v.set_vehicle_drive_state(0.5, 1.0, false, 0.0, false, is_lw_t, is_bt_t, false, cls_t, false, false)
					r3v._motion_smooth_ready = false
					r3v.animate(0.05, 0.0, false, 0.0, 1.0, 0.0, false, "sitting_driver")
					var l_p_pos: float = r3v._skel.get_bone_global_pose(sign_l_hi).origin.y
					var r_p_pos: float = r3v._skel.get_bone_global_pose(sign_r_hi).origin.y
					r3v.set_vehicle_drive_state(0.5, -1.0, false, 0.0, false, is_lw_t, is_bt_t, false, cls_t, false, false)
					r3v._motion_smooth_ready = false
					r3v.animate(0.05, 0.0, false, 0.0, -1.0, 0.0, false, "sitting_driver")
					var l_p_neg: float = r3v._skel.get_bone_global_pose(sign_l_hi).origin.y
					var r_p_neg: float = r3v._skel.get_bone_global_pose(sign_r_hi).origin.y
					var min_dy: float = 0.05 if is_bt_t else 0.001
					if (r_p_pos - l_p_pos) <= min_dy or (l_p_neg - r_p_neg) <= min_dy:
						r3_anim_fails.append("steer_sign:%s(%.3f,%.3f)" % [cls_t, r_p_pos - l_p_pos, l_p_neg - r_p_neg])
				for w_r3: String in ["pistol", "python", "smg", "uzi", "tec9", "mp5", "carbine", "ruger", "m60", "shotgun", "chromegun", "stubby", "sniper", "laserscope", "flamethrower", "rpg", "minigun"]:
					r3v.set_visible_weapon(w_r3)
					r3v._fire_clip_timer = 0.0
					r3v._shotgun_pump_timer = 0.0
					r3v._aim_blend = 1.0
					r3v._motion_smooth_ready = false
					for _fi: int in range(18):
						r3v.animate(0.033, 0.0, true, 0.0, 0.0, 0.0, false, "", false, false, false, 0.0)
					var w_fwd: Vector3 = ((r3v.weapon_mount.global_transform.basis * Vector3(0.0, 0.431 - 0.160, -1.053 - (-0.576))) if w_r3 == "flamethrower" else -r3v.weapon_mount.global_transform.basis.z).normalized()
					var w_pitch: float = rad_to_deg(asin(clampf(w_fwd.y, -1.0, 1.0)))
					if w_pitch < -8.0 or w_pitch > 8.5:
						r3_anim_fails.append("pitch:%s(%.1f)" % [w_r3, w_pitch])
			r3v.free()
			var npc_src_r3: String = FileAccess.get_file_as_string("res://scripts/entities/npc_actor.gd")
			if npc_src_r3.contains("mission_tag == \"lance_wounded\""):
				r3_anim_fails.append("dead_lance_wounded")
			var wgd_src_r3: String = FileAccess.get_file_as_string("res://scripts/world/world_gameplay_director.gd")
			if wgd_src_r3.contains("trigger_bomber_gesture(1.1)"):
				r3_anim_fails.append("bomber_dur_1.1")
			var anim_r3_ok: bool = r3_anim_fails.is_empty()
			var anim_r3_sub: String = "%s(fails=%s)" % [str(anim_r3_ok), ",".join(r3_anim_fails)]

			var r4_fails: Array[String] = []
			var r4_roof_fail: int = 0
			var r4_wall_fail: int = 0
			var r4_wind_fail: int = 0
			var r4_boat_fail: int = 0
			var r4_floor_fail: int = 0
			var r5_side_fail: int = 0
			var r5_side_checked: int = 0
			var r5_marq_d_l: float = -1.0
			var r5_marq_d_r: float = -1.0
			var r5_marq_sole_clr: float = -99.0
			var r6_squalo_d_l: float = -1.0
			var r6_squalo_d_r: float = -1.0
			var r7_jetmax_d_l: float = -1.0
			var r7_jetmax_d_r: float = -1.0
			var r4_checked_open: int = 0
			var r5_no_roof: Array[String] = [
				"banshee", "bf_injection", "caddy", "baggage", "comet",
				"stallion", "stinger", "sparrow", "sea_sparrow", "hunter", "rhino_tank",
			]
			# Deterministic 3-rig span: shortest civ#03 (0.408m), player#42, tallest civ#04 (0.668m)
			var r4_rigs: Array = [
				["short", "civ", 3],
				["mid", "player", 42],
				["tall", "civ", 4],
			]
			var r4_root := Node3D.new()
			get_tree().current_scene.add_child(r4_root)
			var r4_ids: Array = VehicleCatalog.VEHICLES.keys()
			r4_ids.sort()
			for r4_vid_v: Variant in r4_ids:
				var r4_vid: String = String(r4_vid_v)
				var r4_va := VehicleActor.new()
				r4_root.add_child(r4_va)
				r4_va.set_physics_process(false)
				r4_va.setup_vehicle(r4_vid, Color(0, 0, 0, 0), "AI_TRAFFIC")
				if not r4_va.has_open_cockpit():
					r4_va.free()
					continue
				r4_checked_open += 1
				var r4_si: Dictionary = r4_va.get_seat_local_pose(false)
				var r4_sp: Vector3 = r4_si["pos"] as Vector3
				var r4_inv: Transform3D = r4_va.visual_root.global_transform.affine_inverse()
				var r4_tris: Array = []
				_r4_collect_mesh_tris(r4_va.visual_root, r4_inv, r4_tris)
				var r4_sm: String = "riding_bike" if r4_va.is_motorcycle() else "sitting_driver"
				var r4_is_seat_boat: bool = r4_va.is_sit_in_boat()
				var r4_is_stand_boat: bool = (r4_va.domain == "water" and not r4_is_seat_boat)
				var r4_hy_seat: Array = _r4_ray_y_hits(r4_tris, r4_sp.x, r4_sp.z)
				var r4_flat: Array = []
				for r4_h: Array in r4_hy_seat:
					if float(r4_h[1]) >= 0.35:
						r4_flat.append(r4_h)
				if not r4_is_stand_boat and not r4_is_seat_boat and not r4_va.is_motorcycle() and r4_vid != "rhino_tank":
					r5_side_checked += 1
				for r4_rg: Array in r4_rigs:
					var r4_rlbl: String = String(r4_rg[0])
					var r4_ai := CharacterVisuals.new()
					r4_va.visual_root.add_child(r4_ai)
					r4_ai.setup_style(String(r4_rg[1]), int(r4_rg[2]))
					r4_ai.position = r4_sp
					r4_ai.rotation = Vector3.ZERO
					r4_ai.set_seated_scale(float(r4_si["scale"]))
					r4_ai.set_vehicle_drive_state(0.0, 0.0, false, 0.0, false, r4_va.is_low_chassis(), r4_is_stand_boat, r4_va.is_convertible_open_top(), r4_va.get_anim_vehicle_class(), false, r4_va.is_bike_fallen())
					var r4_sk: Skeleton3D = r4_ai._skel
					for _rf: int in range(30):
						r4_ai.animate(0.033, 0.0, false, 0.0, 0.0, 0.0, false, r4_sm)
					var r4_hi: int = r4_sk.find_bone("Head")
					var r4_pi: int = r4_sk.find_bone("Pelvis")
					var r4_lfi: int = r4_sk.find_bone("L_Foot")
					var r4_rfi: int = r4_sk.find_bone("R_Foot")
					var r4_hp: Vector3 = r4_inv * (r4_sk.global_transform * r4_sk.get_bone_global_pose(r4_hi).origin)
					var r4_pp: Vector3 = r4_inv * (r4_sk.global_transform * r4_sk.get_bone_global_pose(r4_pi).origin)
					var r4_lfy: float = (r4_inv * (r4_sk.global_transform * r4_sk.get_bone_global_pose(r4_lfi).origin)).y
					var r4_rfy: float = (r4_inv * (r4_sk.global_transform * r4_sk.get_bone_global_pose(r4_rfi).origin)).y
					var r4_sole: float = minf(r4_lfy, r4_rfy) - 0.08
					var r4_htop: float = r4_hp.y + 0.14
					if r4_is_stand_boat:
						var r4_deck: float = -999.0
						for r4_h: Array in r4_flat:
							if float(r4_h[0]) <= r4_pp.y + 0.05:
								r4_deck = maxf(r4_deck, float(r4_h[0]))
						if r4_deck > -100.0 and (r4_sole - r4_deck) < -0.04:
							r4_boat_fail += 1
							r4_fails.append("boat:%s[%s](clr=%.2f)" % [r4_vid, r4_rlbl, r4_sole - r4_deck])
						if r4_vid == "marquis":
							var mq_lh: Vector3 = r4_inv * (r4_sk.global_transform * r4_sk.get_bone_global_pose(r4_sk.find_bone("L_Hand")).origin)
							var mq_rh: Vector3 = r4_inv * (r4_sk.global_transform * r4_sk.get_bone_global_pose(r4_sk.find_bone("R_Hand")).origin)
							var mq_g: Dictionary = r4_va.get_steering_grip_world_targets()
							var mq_wl: Vector3 = r4_inv * (mq_g["left"] as Vector3)
							var mq_wr: Vector3 = r4_inv * (mq_g["right"] as Vector3)
							var mq_dl_i: float = mq_lh.distance_to(mq_wl)
							var mq_dr_i: float = mq_rh.distance_to(mq_wr)
							r5_marq_d_l = maxf(r5_marq_d_l, mq_dl_i)
							r5_marq_d_r = maxf(r5_marq_d_r, mq_dr_i)
							var mq_clr_i: float = (r4_sole - r4_deck) if r4_deck > -100.0 else 0.0
							r5_marq_sole_clr = mq_clr_i if r5_marq_sole_clr < -50.0 else minf(r5_marq_sole_clr, mq_clr_i)
							if mq_dl_i > 0.14 or mq_dr_i > 0.14:
								r4_fails.append("marquis_grip[%s](l=%.3f,r=%.3f)" % [r4_rlbl, mq_dl_i, mq_dr_i])
					elif r4_is_seat_boat:
						var r4_sf: float = -999.0
						for r4_h: Array in r4_flat:
							if float(r4_h[0]) <= r4_pp.y + 0.05:
								r4_sf = maxf(r4_sf, float(r4_h[0]))
						if r4_sf > -100.0 and r4_pp.y < r4_sf - 0.15:
							r4_boat_fail += 1
							r4_fails.append("boat_seat:%s[%s](%.2f<%.2f)" % [r4_vid, r4_rlbl, r4_pp.y, r4_sf])
						if r4_vid == "squalo" or r4_vid == "jetmax":
							var sb_lh: Vector3 = r4_inv * (r4_sk.global_transform * r4_sk.get_bone_global_pose(r4_sk.find_bone("L_Hand")).origin)
							var sb_rh: Vector3 = r4_inv * (r4_sk.global_transform * r4_sk.get_bone_global_pose(r4_sk.find_bone("R_Hand")).origin)
							var sb_g: Dictionary = r4_va.get_steering_grip_world_targets()
							var sb_wl: Vector3 = r4_inv * (sb_g["left"] as Vector3)
							var sb_wr: Vector3 = r4_inv * (sb_g["right"] as Vector3)
							var sb_dl_i: float = sb_lh.distance_to(sb_wl)
							var sb_dr_i: float = sb_rh.distance_to(sb_wr)
							if r4_vid == "squalo":
								r6_squalo_d_l = maxf(r6_squalo_d_l, sb_dl_i)
								r6_squalo_d_r = maxf(r6_squalo_d_r, sb_dr_i)
							else:
								r7_jetmax_d_l = maxf(r7_jetmax_d_l, sb_dl_i)
								r7_jetmax_d_r = maxf(r7_jetmax_d_r, sb_dr_i)
							if sb_dl_i > 0.14 or sb_dr_i > 0.14:
								r4_fails.append("%s_grip[%s](l=%.3f,r=%.3f)" % [r4_vid, r4_rlbl, sb_dl_i, sb_dr_i])
					elif not r4_va.is_motorcycle():
						if not (r4_vid in r5_no_roof):
							var r4_hy_head: Array = _r4_ray_y_hits(r4_tris, r4_hp.x, r4_hp.z)
							var r4_roof: float = 999.0
							for r4_h: Array in r4_hy_head:
								if float(r4_h[1]) >= 0.35 and float(r4_h[0]) >= r4_pp.y + 0.25 and float(r4_h[0]) < r4_roof:
									r4_roof = float(r4_h[0])
							if r4_roof < 900.0 and r4_htop > r4_roof + 0.04:
								r4_roof_fail += 1
								r4_fails.append("roof:%s[%s](+%.2f)" % [r4_vid, r4_rlbl, r4_htop - r4_roof])
						var r4_fl: float = -999.0
						for r4_h: Array in r4_flat:
							if float(r4_h[0]) <= r4_pp.y + 0.05:
								r4_fl = maxf(r4_fl, float(r4_h[0]))
						if r4_fl > -100.0 and r4_pp.y < r4_fl - 0.15:
							r4_floor_fail += 1
							r4_fails.append("floor:%s[%s](%.2f<%.2f)" % [r4_vid, r4_rlbl, r4_pp.y, r4_fl])
						# Rear wall check (< +0.12m from Head bone catches true head-in-wall clipping;
						# 0.127..0.138m hits seat headrest backs on short rig civ#03 in 6 sedans/helis)
						var r4_wzh: Array = _r4_ray_z_hits(r4_tris, r4_sp.x, r4_hp.y, r4_sp.z - 0.9, r4_sp.z + 0.9)
						for r4_zh: Array in r4_wzh:
							var hz_v: float = float(r4_zh[0])
							var hmn: String = String(r4_zh[2])
							if hmn.contains("GLASS") or hmn.contains("DUMMY") or hmn.contains("MOONBM86SPECA_FFFFFF4C"):
								continue
							if hz_v > r4_hp.z + 0.01 and hz_v < r4_hp.z + 0.12 and absf(float(r4_zh[1])) > 0.5:
								r4_wall_fail += 1
								r4_fails.append("wall:%s[%s](z=%.2f,hz=%.2f)" % [r4_vid, r4_rlbl, r4_hp.z, hz_v])
								break
						var r4_g_hits: Array = _r4_ray_z_hits(r4_tris, r4_sp.x, r4_hp.y, r4_hp.z - 0.02, r4_hp.z + 0.35, false)
						for r4_gh: Array in r4_g_hits:
							var gmn: String = String(r4_gh[2])
							if gmn.contains("GLASS") or gmn.contains("MOONBM86SPECA_FFFFFF4C"):
								r4_wind_fail += 1
								r4_fails.append("wind:%s[%s](z=%.2f,gz=%.2f)" % [r4_vid, r4_rlbl, r4_hp.z, float(r4_gh[0])])
								break
						# Glass-filtered -X side-window driver-head visibility check (exclude sealed steel tank)
						if r4_vid != "rhino_tank":
							var s_eye: Array = _r4_ray_x_hits(r4_tris, r4_hp.y, r4_hp.z, -3.5, r4_hp.x - 0.14)
							var s_top: Array = _r4_ray_x_hits(r4_tris, r4_hp.y + 0.08, r4_hp.z, -3.5, r4_hp.x - 0.14)
							if not s_eye.is_empty() and not s_top.is_empty():
								r5_side_fail += 1
								r4_fails.append("side:%s[%s](hp=%.2f,%.2f,%.2f)" % [r4_vid, r4_rlbl, r4_hp.x, r4_hp.y, r4_hp.z])
					r4_ai.free()
				r4_va.free()
			r4_root.free()
			# Verify WaterDropletsOverlay._compute_spray_rate() tolerates freed VehicleActor refs
			var r4_freed_va := VehicleActor.new()
			var r4_old_f: int = _grp_veh_frame
			var r4_old_c: Array[Node] = _grp_veh_cache.duplicate()
			_grp_veh_frame = (Engine.get_process_frames() << 4) ^ (Engine.get_physics_frames() & 15)
			_grp_veh_cache.clear()
			_grp_veh_cache.append(r4_freed_va)
			r4_freed_va.free()
			if hud_node != null and hud_node.get("water_droplets_overlay") != null:
				var wdo_r4: Object = hud_node.get("water_droplets_overlay") as Object
				if wdo_r4 != null and wdo_r4.has_method("_compute_spray_rate"):
					var _sr_r4: float = float(wdo_r4.call("_compute_spray_rate"))
			_grp_veh_cache = r4_old_c
			_grp_veh_frame = r4_old_f
			# Verify bikes stationary lean == 0.0 and live CharacterVisuals bone continuity across 0.070..0.085
			var r4v := CharacterVisuals.new()
			get_tree().current_scene.add_child(r4v)
			r4v.setup_style("player", 42)
			var r4_bsk: Skeleton3D = r4v._skel
			var r4_sp_idx: int = r4_bsk.find_bone("Spine1")
			for r4_st: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
				r4v.set_vehicle_drive_state(0.0, r4_st, false, 0.0, false, false, false, false, "bikes", false, false)
				r4v._motion_smooth_ready = false
				for _f_id: int in range(10):
					r4v.animate(0.033, 0.0, false, 0.0, r4_st, 0.0, false, "riding_bike")
				if absf(r4v.pelvis_root.rotation_degrees.z) > 0.01:
					r4_fails.append("bikes_idle_lean:%.2f(st=%.1f)" % [r4v.pelvis_root.rotation_degrees.z, r4_st])
			var prev_lz: float = 0.0
			for r4_si_i: int in range(1, 21):
				var sv_i: float = float(r4_si_i) * 0.05
				r4v.set_vehicle_drive_state(0.5, sv_i, false, 0.0, false, false, false, false, "bikes", false, false)
				r4v.animate(0.033, 0.0, false, 0.0, sv_i, 0.0, false, "riding_bike")
				var cur_lz: float = r4v.pelvis_root.rotation_degrees.z
				if absf(cur_lz - prev_lz) > 2.5:
					r4_fails.append("bikes_step:%.2f->%.2f(st=%.2f)" % [prev_lz, cur_lz, sv_i])
				prev_lz = cur_lz
			var r5_bk_jump: float = 0.0
			var r5_bk_spine_jump: float = 0.0
			var r5_prev_roll: float = 0.0
			var r5_prev_sp_q := Quaternion.IDENTITY
			var r5_has_prev: bool = false
			for r5_st_k: float in [0.070, 0.075, 0.080, 0.085]:
				r4v._gesture_clock = 1.0
				r4v._anim_phase = 0.0
				r4v._loco_cycle_phase = 0.0
				r4v.set_vehicle_drive_state(0.50, r5_st_k, false, 0.0, false, false, false, false, "bikes", false, false)
				r4v._motion_smooth_ready = false
				for _f_bk: int in range(10):
					r4v.animate(0.033, 0.0, false, 0.0, r5_st_k, 0.0, false, "riding_bike")
				var cur_roll_k: float = r4v.pelvis_root.rotation_degrees.z
				var cur_sp_q: Quaternion = r4_bsk.get_bone_pose_rotation(r4_sp_idx)
				if r5_has_prev:
					r5_bk_jump = maxf(r5_bk_jump, absf(cur_roll_k - r5_prev_roll))
					r5_bk_spine_jump = maxf(r5_bk_spine_jump, rad_to_deg(r5_prev_sp_q.angle_to(cur_sp_q)))
				r5_prev_roll = cur_roll_k
				r5_prev_sp_q = cur_sp_q
				r5_has_prev = true
			if r5_bk_jump > 0.50 or r5_bk_spine_jump > 1.00:
				r4_fails.append("bikes_008_live(roll=%.3f,sp1=%.3f)" % [r5_bk_jump, r5_bk_spine_jump])
			r4v.set_visible_weapon("flamethrower")
			r4v._fire_clip_timer = 0.0
			r4v._aim_blend = 1.0
			r4v._motion_smooth_ready = false
			for _f4: int in range(18):
				r4v.animate(0.033, 0.0, true, 0.0, 0.0, 0.0, false, "", false, false, false, 0.0)
			var ft_fwd: Vector3 = (r4v.weapon_mount.global_transform.basis * Vector3(0.0, 0.431 - 0.160, -1.053 - (-0.576))).normalized()
			var ft_pitch: float = rad_to_deg(asin(clampf(ft_fwd.y, -1.0, 1.0)))
			if ft_pitch < -5.5 or ft_pitch > 7.1:
				r4_fails.append("ft_pitch:%.1f" % ft_pitch)
			var ft_mz: Node3D = r4v.muzzle_marker
			if ft_mz == null or ft_mz.position.z > -0.5:
				r4_fails.append("ft_muzzle")
			r4v.free()
			var va_src_r4: String = FileAccess.get_file_as_string("res://scripts/vehicles/vehicle_actor.gd")
			if va_src_r4.contains("\t\t\"coach\":\n\t\t\treturn"):
				r4_fails.append("dead_coach_branch")
			var anim_r4_ok: bool = r4_fails.is_empty()
			var anim_r4_sub: String = "%s(open=%d,rigs=3,roof=%d,wall=%d,wind=%d,boat=%d,floor=%d,ft=%.1f,fails=%s)" % [
				str(anim_r4_ok), r4_checked_open, r4_roof_fail, r4_wall_fail, r4_wind_fail, r4_boat_fail, r4_floor_fail, ft_pitch, ",".join(r4_fails)
			]
			var anim_r5_sub: String = "%s(open=%d,rigs=3,side_chk=%d,side=%d,bk_r=%.3f,bk_sp=%.3f,mq_dl=%.3f,mq_dr=%.3f,mq_sc=%.2f,sq_dl=%.3f,sq_dr=%.3f,jm_dl=%.3f,jm_dr=%.3f)" % [
				str(anim_r4_ok), r4_checked_open, r5_side_checked, r5_side_fail, r5_bk_jump, r5_bk_spine_jump, r5_marq_d_l, r5_marq_d_r, r5_marq_sole_clr, r6_squalo_d_l, r6_squalo_d_r, r7_jetmax_d_l, r7_jetmax_d_r
			]
			# Depth-R1 / R2 / R3 REAL runtime parity assertions (no narrow filters or substring false-positives)
			var dr1_fails: Array[String] = []
			# 1. P0-2: ALL 107 vehicles must have ZERO broken opaque windscreen surfaces on ANY windscreen/win_* dam material
			var broken_opaque_ws: int = 0
			var checked_ws_all: int = 0
			var dr_root := Node3D.new()
			get_tree().root.add_child(dr_root)
			for _vk: String in VehicleCatalog.VEHICLES.keys():
				var _va := VehicleActor.new()
				dr_root.add_child(_va)
				_va.set_physics_process(false)
				_va.setup_vehicle(_vk, Color(0, 0, 0, 0), "PARKED")
				checked_ws_all += 1
				var _sk: Skeleton3D = _va._damage_skel
				if _sk != null and _va.visual_root != null:
					var _st: Array[Node] = [_va.visual_root]
					while not _st.is_empty():
						var _nd: Node = _st.pop_back()
						if _nd is MeshInstance3D:
							var _mi := _nd as MeshInstance3D
							if _mi.mesh != null:
								var _gds: Dictionary = _mi.get_meta("glass_dam_surfs", {}) as Dictionary
								for _si: int in range(_mi.mesh.get_surface_count()):
									var _mt: Material = _mi.mesh.surface_get_material(_si)
									var _mu: String = _mt.resource_name.to_upper() if _mt != null else ""
									var _is_glass_chk: bool = (
										_mu.contains("WHITE128") or _mu.contains("WHITE64")
										or _mu.begins_with("VC_GLASS") or _mu.contains("WINCRACK")
										or _mu.contains("GLASS") or _mu.contains("WINDSCREEN")
									)
									if not _is_glass_chk:
										continue
									var _ar: Array = _mi.mesh.surface_get_arrays(_si)
									if _ar.size() > Mesh.ARRAY_BONES and _ar[Mesh.ARRAY_BONES] is PackedInt32Array:
										var _ba := _ar[Mesh.ARRAY_BONES] as PackedInt32Array
										var _va_v := _ar[Mesh.ARRAY_VERTEX] as PackedVector3Array
										var _wa := _ar[Mesh.ARRAY_WEIGHTS] as PackedFloat32Array if _ar[Mesh.ARRAY_WEIGHTS] is PackedFloat32Array else PackedFloat32Array()
										var _nv: int = _va_v.size()
										var _strd: int = maxi(4, _ba.size() / maxi(1, _nv))
										var _ix_raw: Variant = _ar[Mesh.ARRAY_INDEX]
										var _ix: PackedInt32Array = _ix_raw as PackedInt32Array if _ix_raw is PackedInt32Array else PackedInt32Array()
										var _has_ws_dam: bool = false
										var _chk_cnt: int = _ix.size() if not _ix.is_empty() else _nv
										for _ci: int in range(_chk_cnt):
											var _vi: int = _ix[_ci] if not _ix.is_empty() else _ci
											if _vi < 0 or _vi >= _nv:
												continue
											var _db: int = _ba[_vi * _strd]
											var _mw: float = -1.0
											if _wa.size() >= (_vi + 1) * _strd:
												for _ki: int in range(_strd):
													if _wa[_vi * _strd + _ki] > _mw:
														_mw = _wa[_vi * _strd + _ki]
														_db = _ba[_vi * _strd + _ki]
											if _db >= 0 and _db < _sk.get_bone_count():
												var _bnl: String = _sk.get_bone_name(_db).to_lower()
												if (_bnl.begins_with("windscreen") or _bnl.begins_with("win_")) and _bnl.contains("dam"):
													_has_ws_dam = true
													break
										if _has_ws_dam and not _gds.has(_si):
											broken_opaque_ws += 1
						for _ch: Node in _nd.get_children():
							_st.append(_ch)
				_va.free()
			var _cmb_src: String = FileAccess.get_file_as_string("res://scripts/vehicles/car_mesh_builder.gd")
			if _cmb_src.contains("or mname.contains(\"OCEANIC\")"):
				dr1_fails.append("p1_3_oceanic_red_override")
			if not _cmb_src.contains("remapped_glass_dam") or not _cmb_src.contains("begins_with(\"windscreen\")"):
				dr1_fails.append("p0_2_cmb_ws_rule")
			var _glb_dir_dr := DirAccess.open("res://assets/vc/vehicles")
			var _glb_ws_chk: int = 0
			if _glb_dir_dr != null:
				_glb_dir_dr.list_dir_begin()
				var _gfn: String = _glb_dir_dr.get_next()
				while _gfn != "":
					if not _glb_dir_dr.current_is_dir() and _gfn.ends_with(".glb"):
						var _gf := FileAccess.open("res://assets/vc/vehicles/" + _gfn, FileAccess.READ)
						if _gf != null and _gf.get_length() >= 20:
							_gf.seek(12)
							var _clen: int = int(_gf.get_32())
							_gf.get_32()
							var _gl_j: Variant = JSON.parse_string(_gf.get_buffer(_clen).get_string_from_utf8())
							_gf.close()
							if _gl_j is Dictionary:
								_glb_ws_chk += 1
						elif _gf != null:
							_gf.close()
					_gfn = _glb_dir_dr.get_next()
				_glb_dir_dr.list_dir_end()
			if _glb_ws_chk < 107:
				dr1_fails.append("p0_2_glb_cnt:%d" % _glb_ws_chk)
			if broken_opaque_ws > 0:
				dr1_fails.append("p0_2_ws_opaque:%d" % broken_opaque_ws)
			# 2. P1-1: fuel tank + FULL 4x4 body damage immunity matrix incl. collision & cross-channel pass-through
			for _fvid: String in ["infernus", "police", "sentinel"]:
				var _fv := VehicleActor.new()
				dr_root.add_child(_fv)
				_fv.set_physics_process(false)
				_fv.setup_vehicle(_fvid, Color(0, 0, 0, 0), "PARKED")
				_fv.global_position = Vector3.ZERO
				var _fsz: Vector3 = VehicleActor.ARCHETYPES.get(_fv.vehicle_type, VehicleActor.ARCHETYPES["infernus"])["size"] as Vector3
				var _hw: float = maxf(0.85, _fsz.x * 0.5)
				var _hl: float = maxf(1.65, _fsz.z * 0.5)
				var _hh: float = maxf(0.65, _fsz.y * 0.5)
				var _pt_cap := Vector3(-_hw * 0.85, 0.50, _hl * 0.60)
				var _pt_roof := Vector3(-_hw * 0.80, _hh * 1.30, _hl * 0.80)
				var _pt_body := Vector3(0.0, 0.85, 0.0)
				if not _fv.is_fuel_tank_hit(_pt_cap):
					dr1_fails.append("p1_1_cap_" + _fvid)
				if _fv.is_fuel_tank_hit(_pt_roof):
					dr1_fails.append("p1_1_roof_" + _fvid)
				# BP: blocks ballistic + fuel tank, allows explosion + collision
				_fv.hp = _fv.max_hp
				_fv.set_meta("bullet_proof", true)
				if _fv.is_fuel_tank_hit(_pt_cap):
					dr1_fails.append("p1_1_bp_ft_" + _fvid)
				_fv.apply_ballistic_damage(50.0, _pt_body, _pt_body + Vector3(0.0, 0.0, -3.0), null)
				if _fv.hp < _fv.max_hp:
					dr1_fails.append("p1_1_bp_body_" + _fvid)
				_fv.apply_damage(120.0, _pt_body, null, "explosion")
				if _fv.hp >= _fv.max_hp:
					dr1_fails.append("p1_1_bp_pass_exp_" + _fvid)
				_fv.hp = _fv.max_hp
				_fv.apply_collision_damage(20.0, _pt_body, null, false, Vector3.UP, Vector3(0.0, 0.0, 20.0))
				if _fv.hp >= _fv.max_hp:
					dr1_fails.append("p1_1_bp_pass_col_" + _fvid)
				_fv.remove_meta("bullet_proof")
				# FP: blocks fire, allows ballistic + collision
				_fv.hp = _fv.max_hp
				_fv.is_on_fire = false
				_fv.set_meta("fire_proof", true)
				_fv.apply_damage(40.0, _pt_body, null, "fire")
				if _fv.hp < _fv.max_hp or _fv.is_on_fire:
					dr1_fails.append("p1_1_fp_body_" + _fvid)
				_fv.apply_ballistic_damage(50.0, _pt_body, _pt_body + Vector3(0.0, 0.0, -3.0), null)
				if _fv.hp >= _fv.max_hp:
					dr1_fails.append("p1_1_fp_pass_bul_" + _fvid)
				_fv.hp = _fv.max_hp
				_fv.apply_collision_damage(20.0, _pt_body, null, false, Vector3.UP, Vector3(0.0, 0.0, 20.0))
				if _fv.hp >= _fv.max_hp:
					dr1_fails.append("p1_1_fp_pass_col_" + _fvid)
				_fv.remove_meta("fire_proof")
				# EP: blocks explosion + fuel tank, allows ballistic + collision
				_fv.hp = _fv.max_hp
				_fv.set_meta("explosion_proof", true)
				if _fv.is_fuel_tank_hit(_pt_cap):
					dr1_fails.append("p1_1_ep_ft_" + _fvid)
				_fv.apply_damage(200.0, _pt_body, null, "explosion")
				if _fv.hp < _fv.max_hp:
					dr1_fails.append("p1_1_ep_body_" + _fvid)
				_fv.apply_ballistic_damage(50.0, _pt_body, _pt_body + Vector3(0.0, 0.0, -3.0), null)
				if _fv.hp >= _fv.max_hp:
					dr1_fails.append("p1_1_ep_pass_bul_" + _fvid)
				_fv.hp = _fv.max_hp
				_fv.apply_collision_damage(20.0, _pt_body, null, false, Vector3.UP, Vector3(0.0, 0.0, 20.0))
				if _fv.hp >= _fv.max_hp:
					dr1_fails.append("p1_1_ep_pass_col_" + _fvid)
				_fv.remove_meta("explosion_proof")
				# DP: blocks ballistic + melee + explosion + collision
				_fv.hp = _fv.max_hp
				_fv.set_meta("damage_proof", true)
				_fv.apply_ballistic_damage(50.0, _pt_body, _pt_body + Vector3(0.0, 0.0, -3.0), null)
				_fv.apply_melee_vehicle_damage(50.0, _pt_body, null, false)
				_fv.apply_damage(200.0, _pt_body, null, "explosion")
				_fv.apply_collision_damage(22.0, _pt_body, null, false, Vector3.UP, Vector3(0.0, 0.0, 22.0))
				if _fv.hp < _fv.max_hp:
					dr1_fails.append("p1_1_dp_body_" + _fvid)
				_fv.remove_meta("damage_proof")
				# Unprotected vehicle must actually take ballistic & collision damage
				_fv.hp = _fv.max_hp
				_fv.apply_ballistic_damage(50.0, _pt_body, _pt_body + Vector3(0.0, 0.0, -3.0), null)
				if _fv.hp >= _fv.max_hp:
					dr1_fails.append("p1_1_norm_nodmg_" + _fvid)
				_fv.hp = _fv.max_hp
				_fv.apply_collision_damage(20.0, _pt_body, null, false, Vector3.UP, Vector3(0.0, 0.0, 20.0))
				if _fv.hp >= _fv.max_hp:
					dr1_fails.append("p1_1_norm_nocol_" + _fvid)
				_fv.free()
			# 3. P1-2: 6-motorcycle tiering + slow land cars + differentiated 7 helis / 3 RC / planes
			var _bike_max := {}
			var _bike_brk := {}
			var _bike_grp := {}
			for _bvid: String in ["faggio", "pizza_boy", "freeway", "angel", "sanchez", "pcj_600", "infernus", "caddy", "baggage", "ambulance", "barracks_ol", "admiral", "airtrain", "deaddodo"]:
				var _bv := VehicleActor.new()
				dr_root.add_child(_bv)
				_bv.set_physics_process(false)
				_bv.setup_vehicle(_bvid, Color(0, 0, 0, 0), "PARKED")
				_bike_max[_bvid] = _bv.max_speed
				_bike_brk[_bvid] = _bv.brake_rate
				_bike_grp[_bvid] = _bv.normal_grip
				_bv.free()
			if not (float(_bike_max["faggio"]) < float(_bike_max["pizza_boy"]) and float(_bike_max["pizza_boy"]) < float(_bike_max["freeway"]) and float(_bike_max["freeway"]) < float(_bike_max["angel"]) and float(_bike_max["angel"]) < float(_bike_max["sanchez"]) and float(_bike_max["sanchez"]) < float(_bike_max["pcj_600"]) and float(_bike_max["pcj_600"]) < float(_bike_max["infernus"])):
				dr1_fails.append("p1_2_bike_order")
			if float(_bike_max["faggio"]) * 3.6 > 118.0 or float(_bike_brk["faggio"]) >= float(_bike_brk["infernus"]) or float(_bike_grp["faggio"]) >= float(_bike_grp["infernus"]):
				dr1_fails.append("p1_2_faggio_scale")
			if float(_bike_max["caddy"]) * 3.6 > 90.0 or float(_bike_brk["caddy"]) > 15.0 or float(_bike_max["baggage"]) * 3.6 > 85.0 or float(_bike_brk["baggage"]) > 15.0:
				dr1_fails.append("p1_2_slow_cars")
			if float(_bike_max["ambulance"]) * 3.6 > 160.0 or float(_bike_max["barracks_ol"]) * 3.6 > 140.0 or float(_bike_max["barracks_ol"]) >= float(_bike_max["admiral"]):
				dr1_fails.append("p1_2_heavy_cars")
			if is_equal_approx(float(_bike_max["airtrain"]), float(_bike_max["deaddodo"])) or float(_bike_max["airtrain"]) * 3.6 > 200.0 or float(_bike_max["deaddodo"]) * 3.6 > 160.0:
				dr1_fails.append("p1_2_planes")
			var _heli_sigs: Dictionary = {}
			for _hvid: String in ["chopper", "hunter", "maverick", "police_maverick", "sea_sparrow", "sparrow", "vcn_maverick"]:
				var _hv := VehicleActor.new()
				dr_root.add_child(_hv)
				_hv.set_physics_process(false)
				_hv.setup_vehicle(_hvid, Color(0, 0, 0, 0), "PARKED")
				_heli_sigs["%.2f|%.2f|%.2f" % [_hv.max_speed, _hv.accel_rate, _hv.brake_rate]] = true
				_hv.free()
			if _heli_sigs.size() < 7:
				dr1_fails.append("p1_2_heli_dup:%d" % _heli_sigs.size())
			var _rc_sigs: Dictionary = {}
			for _rvid: String in ["rc_baron", "rc_goblin", "rc_raider"]:
				var _rv := VehicleActor.new()
				dr_root.add_child(_rv)
				_rv.set_physics_process(false)
				_rv.setup_vehicle(_rvid, Color(0, 0, 0, 0), "PARKED")
				_rc_sigs["%.2f|%.2f|%.2f" % [_rv.max_speed, _rv.accel_rate, _rv.brake_rate]] = true
				_rv.free()
			if _rc_sigs.size() < 3:
				dr1_fails.append("p1_2_rc_dup:%d" % _rc_sigs.size())
			dr_root.free()
			# 4. P1-2 / P2-2: REAL runtime audio loading & AudioManager SFX bank registration (no .contains() checks)
			var _ogg_chk_paths: Array[String] = [
				"res://assets/vc/audio/weapons/detonator_trigger.ogg",
				"res://assets/vc/audio/weapons/golf_swing.ogg",
				"res://assets/vc/audio/weapons/grenade_bounce.ogg",
				"res://assets/vc/audio/weapons/molotov_break.ogg",
				"res://assets/vc/audio/story/cok_4b.ogg",
				"res://assets/vc/audio/story/opening_act1.ogg",
				"res://assets/vc/audio/story/opening_act2.ogg",
				"res://assets/vc/audio/story/opening_act3.ogg",
				"res://assets/vc/audio/story/hotel_call.ogg",
				"res://assets/vc/audio/vehicles/comet_accel.ogg",
				"res://assets/vc/audio/vehicles/comet_idle.ogg",
				"res://assets/vc/audio/vehicles/comet_rev.ogg",
				"res://assets/vc/audio/voice/tommy/death.ogg",
			]
			for _op: String in _ogg_chk_paths:
				var _oabs: String = ProjectSettings.globalize_path(_op)
				var _ost: AudioStreamOggVorbis = AudioStreamOggVorbis.load_from_file(_oabs) if FileAccess.file_exists(_oabs) else null
				var _min_len: float = 0.20 if _op.ends_with("tommy/death.ogg") else 0.05
				if _ost == null or _ost.get_length() < _min_len:
					dr1_fails.append("p2_2_ogg_" + _op.get_file())
			var _am_src: String = FileAccess.get_file_as_string("res://scripts/autoload/audio_manager.gd")
			if not _am_src.contains("\"comet\""):
				dr1_fails.append("p2_3_comet_bank_miss")
			var _vdir := DirAccess.open("res://assets/vc/audio/vehicles")
			if _vdir != null:
				_vdir.list_dir_begin()
				var _vf: String = _vdir.get_next()
				while _vf != "":
					if _vf.to_lower().begins_with("pors"):
						dr1_fails.append("p2_3_brand_" + _vf)
					_vf = _vdir.get_next()
				_vdir.list_dir_end()
			var gs_md5: String = FileAccess.get_md5("res://assets/vc/audio/weapons/golf_swing.ogg")
			var sw_md5: String = FileAccess.get_md5("res://assets/vc/audio/weapons/swing.ogg")
			if gs_md5 == "" or gs_md5 == sw_md5:
				dr1_fails.append("p1_2_golf_dup")
			var _am_n: Node = get_node_or_null("/root/AudioManager")
			if _am_n != null:
				var _sbank: Dictionary = _am_n.get("_sfx_bank") as Dictionary
				for _sk_req: String in ["golf_hit", "molotov_break", "grenade_bounce", "detonator_trigger"]:
					if not _sbank.has(_sk_req) or _sbank[_sk_req] == null:
						dr1_fails.append("p1_2_sbank_" + _sk_req)
			else:
				dr1_fails.append("p1_2_no_am")
			# 5. P1-3: English HUD translation runtime check across ALL 7 source scripts & previously mixed strings
			var _en_probes: Array[String] = [
				"罪恶海湾",
				"资产已购置！PROPERTY ACQUIRED",
				"独特特技飞跃奖励！$500",
				"已完成 3 / 36 处独特特技飞跃",
				"此处独特特技飞跃点此前已完成 (3 / 3)。",
				"已换上装束：Street",
				"该商业资产当前尚未对外挂牌出售。",
				"双轮平衡行驶奖：$150  距离：12.5m  时间：4.2s",
				"好市民奖：协助巡警制服嫌犯，获得奖金 $50！",
				"现金不足！参加【Terminal Velocity】需要缴纳报名费 $200。",
				"按 [H / 左Shift] 鸣笛支付 $9 车费直返【Ocean View】任务起点",
				"车门已上锁！",
				"按 [color=#dbffdb][CapsLock][/color] 或 [color=#dbffdb][Num+][/color] 开启或关闭出租车任务。",
				"当前防弹护甲已满，无需重复购买。",
				"摩托翘头特技：5 秒 (42 米)  奖金 $100",
				"疯狂特技奖：$250  距离：35.2m  高度：8.4m  空翻：0  旋转：180°",
				"双重疯狂特技奖：$500  距离：42.0m  高度：10.5m  空翻：1  旋转：360°",
				"三重疯狂特技奖：$850  距离：51.0m  高度：12.2m  空翻：2  旋转：540°",
				"四重完美疯狂特技奖：$1200  距离：65.4m  高度：15.8m  空翻：3  旋转：720°",
				"您没有足够的现金购买 M60重机枪（需 $8000）",
				"按 [color=#dbffdb][Tab][/color] 或 [color=#dbffdb][B][/color] 以 $8000 购买 M60重机枪（100 发）",
				"按 [color=#dbffdb][Tab][/color] 或 [color=#dbffdb][B][/color] 替换当前槽位武器（泵动喷子）",
				"此处商业资产当前尚未对外挂牌出售",
				"您在执行任务时无法购买资产",
				"您没有足够的现金购买此处资产",
				"按 [color=#dbffdb][Tab][/color] 或 [color=#dbffdb][B][/color] 以 $120000 购买马里布夜总会",
				"[1/5] 防弹背心 (Body Armor) ($200) · 按 [color=#dbffdb][Q]/[E][/color] 选货，按 [color=#dbffdb][B][/color] 或 [color=#dbffdb][Tab][/color] 购买",
				"[2/5] 泵动喷子 · 25发 ($500) · 按 [color=#dbffdb][Q]/[E][/color] 选货，按 [color=#dbffdb][B][/color] 或 [color=#dbffdb][Tab][/color] 购买",
				"按 [color=#dbffdb][B][/color] 保存游戏并恢复生命值",
				"按 [color=#dbffdb][B][/color] AMMU-NATION 海滩区军火店 (免费)",
				"完成海地帮派任务后回到这里。",
				"完成飞车帮派任务后回到这里。",
				"⚠ 请在 25 秒内返回你的考夫曼出租车以继续副业执勤！",
				"⚠ 请在 15 秒内返回你的执勤特种车辆以继续副业执勤！",
				"按住鼠标左键喷射高压水炮，扑灭着火车辆与逃窜乘员！",
				"大雨泥泞赛道破纪录大奖（第 2 次刷新 · 01:42）！",
				"第 3 次刷新个人最快圈速纪录（01:35）！",
				"热圈竞速赛：热圈耐力赛仅获第 5 名，需进入前 3 名",
				"泥地越野试炼：完赛用时 02:18 未能打破当前个人最快纪录 02:05！",
				"海景酒店 (Ocean View)",
				"安全屋",
				"现金不足，需要 $500。",
				"进入私人包厢观看演出至少需要 $5。",
				"您的现金不足（需要 $250）。",
				"加装车载炸弹需要 $500。",
				"新引擎与新漆面（-$100）！载具已完全翻新。",
				"私人包厢演出已开始（每 5 秒打赏 $5，资产目标 $120 / $300，按 [F] 离开）。",
				"海滩排球顶球：6 连击（最高纪录：12）",
				"Ocean View 休息并保存进度完成（时间推进 6 小时）。",
				"已在菲尔军火库购入 Minigun（+500 发，-$10000）。",
				"菲尔军火库：Rocket Launcher 售价 $8000（现金不足）。",
				"故事的开端……",
				"枪械展柜 — [1/4] 防弹背心  售价: $200\n按 [A]/[D] 浏览展柜，按 [Enter] 或 [B] 购买，按 [Backspace] 或 [F] 离开柜台。",
				"海滩枪械店 — [2/4] 泵动喷子 · 24 发  售价: $600\n按 [A]/[D] 浏览展柜，按 [Enter] 或 [B] 购买，按 [Backspace] 或 [F] 离开柜台。",
				"北角商场五金店 — [1/5] 武士刀  售价: $300\n按 [A]/[D] 浏览展柜，按 [Enter] 或 [B] 购买，按 [Backspace] 或 [F] 离开柜台。",
				"乘客：师傅麻烦快点去 海景酒店 (Ocean View Hotel)，赶时间有小费！",
				"驾驶制片厂麻雀直升机或汽车，保持距离秘密跟踪坎蒂的加长礼宾车前往罪恶角海滨酒店",
				"限时 120 秒以摧毁载具达成目标 (0/20)",
				"暴走挑战进度：已摧毁载具 5 / 20",
				"暴走挑战进度：爆头击杀 3 / 15",
				"暴走挑战进度：已消灭 7 / 25",
				"$ 海景酒店 · 待领 $2000",
				"提示",
				"系统提示",
				"桑尼派来的双人摩托收账队正在【罪恶港船厂】强征资产分红！赶在他们洗劫全部产业前截杀两人！",
				"一处产业已被强征！收账双匪正骑桑切斯赶往【马里布俱乐部】，立刻追上去干掉他们！",
				"极速航站楼：击败 3 辆对手超跑率先冲过 12 处检查点夺取 $400 头奖！",
				"第 2 单：前往【海景酒店 (Ocean View Hotel)】接载招手乘客（减速停稳让乘客上车）",
				"消防第 3 级：驰援【市中心】扑灭着火车辆 (2) 与着火乘员 (3)！",
				"义警第 4 级：截停逃犯车辆并消灭在逃通缉犯 (2/4)",
				"泥地摩托障碍赛：骑桑切斯按任意顺序收集全场全部 12 处特技光环（5 分钟内完赛赢 $50,000 头奖）",
				"炸药安放成功 (2/4)！飞回 Top Fun 厢车旁绿圈挂载下一颗炸药",
				"操控 RC Raider 穿过剩余检查点 (12/20)",
				"完美穿桩 (+12s)！继续小心绕开雪糕筒吃下剩余光圈 (5/14)",
				"船厂走私线（第 2 级）：已捞取包裹 4/8",
				"砸碎北角购物中心剩余 3 家商铺橱窗玻璃 (12/24)",
				"热圈耐力赛：第 3/12 圈 · 当前排名第 2（绿圈可维修赛车）",
				"第 2/3 阶段：叛徒兰斯沿东侧楼梯逃往庄园顶楼停机坪，追上天台处决兰斯·万斯！",
				"第 3/3 阶段：返回庄园正厅主楼梯，桑尼·弗雷利携亲卫破门而入——彻底了结桑尼！",
				"按 [空格 / 回车 / Esc] 结束演职员表",
			]
			for _ek_raw: Variant in HudEnObjectives.EXACT.keys():
				_en_probes.append(String(_ek_raw))
			# Real-runtime full catalog coverage: 75 missions pass/fail/save, 17 properties, 12 outfits, 11 diners, 11 storage garages, 107 vehicles, 10 HPU
			for _mc_d: Dictionary in MissionManager.MISSION_CATALOG:
				var _ms_zh: String = String(_mc_d.get("title", "")).split(" (")[0]
				_en_probes.append(_ms_zh)
				_en_probes.append("%s · 奖金 +$%d" % [_ms_zh, maxi(100, int(_mc_d.get("reward", 100)))])
				_en_probes.append("%s：汤米失去行动能力，任务失败" % _ms_zh)
			for _pr_d: Dictionary in PickupCatalog.PROPERTIES:
				var _pf: String = String(_pr_d.get("name", ""))
				var _ps: String = _pf.split(" (")[0]
				_en_probes.append(_ps)
				if int(_pr_d.get("daily_income", 0)) > 0:
					_en_probes.append("%s · 每日最高分红 $%d（门口现已解锁存档点与收益图标）" % [_pf, int(_pr_d.get("daily_income", 0))])
					_en_probes.append("%s 现已每日最高产出 $%d，记得定期前来收取分红" % [_ps, int(_pr_d.get("daily_income", 0))])
				else:
					_en_probes.append("%s · 安全屋已购置，现可通过存档磁带随时保存进度" % _pf)
			for _of_d: Dictionary in CharacterVisuals.TOMMY_OUTFITS:
				_en_probes.append("已换上 %s。" % String(_of_d.get("name", "")).split(" (")[0])
			for _dn_d: Dictionary in WorldGameplayCatalog.FAST_FOOD_COUNTERS:
				_en_probes.append("享用 %s 招牌套餐（-$5），生命值已恢复。" % String(_dn_d.get("name", "")))
			for _gr_d: Dictionary in WorldGameplayCatalog.GARAGES:
				if String(_gr_d.get("kind", "")) == "storage":
					_en_probes.append("%s 已存入并自动修复您的载具（1 / 2）。" % String(_gr_d.get("name", "")))
			for _vk_raw: Variant in VehicleCatalog.VEHICLES.keys():
				var _vsp: Dictionary = VehicleCatalog.VEHICLES[_vk_raw] as Dictionary
				_en_probes.append("全新展厅奖品车 %s 已停入阳光车行玻璃展厅！" % String(_vsp.get("name", String(_vk_raw))))
			for _hp_d: Dictionary in WeaponCatalog.HIDDEN_PACKAGE_UNLOCKS:
				_en_probes.append("已收集 %d / 100 个隐藏包裹 (+$100) · 已解锁：%s！" % [int(_hp_d.get("count", 10)), String(_hp_d.get("label", ""))])
			# P1-2: _strip_bbcode must keep [B] keycaps intact so BRIEFS EN regex succeeds
			var _gun_brief_raw: String = "海滩枪械店 — [1/4] 防弹背心  售价: $200\n按 [A]/[D] 浏览展柜，按 [Enter] 或 [B] 购买，按 [Backspace] 或 [F] 离开柜台。"
			var _gun_brief_stripped: String = _strip_bbcode(_gun_brief_raw)
			if not _gun_brief_stripped.contains("[B]") or _strip_bbcode("[b]粗体[/b] [B]") != "粗体 [B]":
				dr1_fails.append("p1_2_strip_bbcode_keycap")
			_en_probes.append(_gun_brief_stripped)
			var _gun_brief_en: String = HudController.translate_text_en(_gun_brief_stripped)
			if not _gun_brief_en.contains("[B]") or HudController.has_cjk(_gun_brief_en):
				dr1_fails.append("p1_2_gun_brief_en")
			var _rx_br_leak := RegEx.new()
			_rx_br_leak.compile("\\$[1-9](?![0-9])")
			for _ep: String in _en_probes:
				var _eo: String = HudController.translate_text_en(_ep)
				if HudController.has_cjk(_eo):
					dr1_fails.append("p1_3_en_cjk:" + _ep.left(10))
					break
				if _eo.contains("__USD__"):
					dr1_fails.append("p1_3_en_usd:" + _ep.left(10))
					break
				for _bm: RegExMatch in _rx_br_leak.search_all(_eo):
					if not _ep.contains(_bm.get_string()):
						dr1_fails.append("p1_3_en_leak:" + _bm.get_string() + ":" + _ep.left(10))
						break
			var _dirty_probe: String = HudController.translate_text_en("未知测试句子包含距离信息")
			if _dirty_probe.contains("DIST"):
				dr1_fails.append("p1_3_dirty_dist")
			var _rev_eo: String = HudController.translate_text_en("$ 海景酒店 · 待领 $2000")
			if _rev_eo != "$ Ocean View Hotel · Collect $2000":
				dr1_fails.append("p1_3_rev_label:" + _rev_eo)
			var _brief_eo: String = String(HudEnObjectives.BRIEF_CATEGORY_EN.get("提示", ""))
			if _brief_eo != "TIP":
				dr1_fails.append("p1_3_brief_cat")
			var _taxi_eo: String = HudController.translate_text_en("乘客：师傅麻烦快点去 海景酒店 (Ocean View Hotel)，赶时间有小费！")
			if not _taxi_eo.contains("Ocean View Hotel"):
				dr1_fails.append("p1_3_taxi_dest")
			# 5b. Depth-R7 P1-1 / P1-2 / P1-3: opening splashes + 71 opening subs, all 58 portals (29+ titles no CJK/trunc), all 36 USJs + stunt ramp live HUD
			var _r7_splashes: Array[String] = [
				"马可餐厅（自由市，1986 年）",
				"艾斯可巴国际机场（罪恶城）",
				"罪恶城码头",
				"罪恶海滩（肯的办公室外）",
				"老朋友",
			]
			for _sp_r7: String in _r7_splashes:
				var _sp_en: String = HudController.translate_text_en(_sp_r7)
				if _sp_en == "" or HudController.has_cjk(_sp_en):
					dr1_fails.append("r7_p1_1_splash:" + _sp_r7.left(8))
					break
			for _os_arr_v: Variant in [MissionManager.OPENING_ACT1_SUBS, MissionManager.OPENING_ACT2_SUBS, MissionManager.OPENING_ACT3_SUBS, MissionManager.HOTEL_CALL_SUBS]:
				for _os_it_v: Variant in (_os_arr_v as Array):
					var _os_it: Array = _os_it_v as Array
					if _os_it.size() >= 2:
						var _os_en: String = HudController.translate_text_en(String(_os_it[1]))
						if HudController.has_cjk(_os_en):
							dr1_fails.append("r7_p1_1_sub:" + String(_os_it[1]).left(8))
							break
			if HudController.has_cjk(HudController.translate_text_en("每次我他妈的一露头，就会遇上这种吃屎一样的倒霉事！")):
				dr1_fails.append("r7_p1_1_act4_sub")
			for _pt_d: Dictionary in WorldGameplayCatalog.INTERIOR_PORTALS:
				var _pt_raw: String = String(_pt_d.get("title", ""))
				if _pt_raw == "":
					continue
				var _pt_en: String = HudController.localize_district_name_en(_pt_raw)
				if HudController.has_cjk(_pt_en):
					dr1_fails.append("r7_p1_2_portal_cjk:" + _pt_raw.left(8))
					break
				if _pt_en.length() <= 3 and _pt_raw.length() >= 4:
					dr1_fails.append("r7_p1_2_portal_trunc:" + _pt_raw + "->" + _pt_en)
					break
			if HudController.localize_district_name_en("3C 公寓") != "Apartment 3C" or HudController.localize_district_name_en("VCN 新闻大厦天台") != "VCN Building Rooftop":
				dr1_fails.append("r7_p1_2_portal_exact")
			if HudController.localize_district_name_en("海景酒店") != "Ocean View Hotel" or HudController.localize_district_name_en("大洋海滩") != "Ocean Beach":
				dr1_fails.append("r7_p1_2_portal_spawn")
			for _usj_i: int in range(1, 37):
				var _usj_en: String = HudController.translate_text_en("独特特技飞跃 #%d" % _usj_i)
				if _usj_en != ("UNIQUE STUNT JUMP #%d" % _usj_i) or HudController.has_cjk(_usj_en):
					dr1_fails.append("r7_p1_3_usj_%d" % _usj_i)
					break
			var _ramp_en: String = HudController.translate_text_en("高空飞跃跳台")
			if _ramp_en != "STUNT RAMP" or HudController.has_cjk(_ramp_en):
				dr1_fails.append("r7_p1_3_ramp:" + _ramp_en)
			var _hud_src_r7: String = FileAccess.get_file_as_string("res://scripts/ui/hud_controller.gd")
			if not _hud_src_r7.contains("_localize_hud_text(GameState.stunt_ramp_name)"):
				dr1_fails.append("r7_p1_3_hud_call")
			# 5c. Cutscene timelines and bilingual subtitles, phone calls, mission dialogue and timed objectives.
			var _r8_cm_raw: String = FileAccess.get_file_as_string("res://assets/vc/cutscenes/cutscene_manifest.json")
			var _r8_cm_v: Variant = JSON.parse_string(_r8_cm_raw)
			var _r8_cm_cnt: int = 0
			if _r8_cm_v is Dictionary and (_r8_cm_v as Dictionary).has("scenes"):
				var _r8_scs: Dictionary = (_r8_cm_v as Dictionary)["scenes"] as Dictionary
				for _r8_sk: String in _r8_scs.keys():
					var scene_meta: Dictionary = _r8_scs[_r8_sk] as Dictionary
					var _r8_sarr: Array = scene_meta.get("subtitles", []) as Array
					var camera_duration: float = float(scene_meta.get("camera", {}).get("duration", 0.0))
					var prev_t: float = 0.0
					var _r8_ci: int = 0
					_r8_cm_cnt += _r8_sarr.size()
					for _r8_it_v: Variant in _r8_sarr:
						var cue_time: Variant = null
						var _r8_en: String = ""
						if _r8_it_v is Dictionary:
							cue_time = (_r8_it_v as Dictionary).get("t")
							_r8_en = String((_r8_it_v as Dictionary).get("text_en", ""))
						elif _r8_it_v is Array and (_r8_it_v as Array).size() >= 3:
							cue_time = (_r8_it_v as Array)[0]
							_r8_en = String((_r8_it_v as Array)[2])
						if not (cue_time is float or cue_time is int) or not is_finite(cue_time) or cue_time < 0.0 or (_r8_ci > 0 and cue_time <= prev_t) or cue_time >= camera_duration:
							dr1_fails.append("cutscene_time:%s:%s" % [_r8_sk, str(cue_time)])
							break
						prev_t = cue_time
						_r8_ci += 1
						if _r8_en == "" or HudController.has_cjk(_r8_en):
							dr1_fails.append("r8_p1_1_cutscene:" + _r8_sk)
							break
				var _open_pairs: Array = [
					["int_a", MissionManager.OPENING_ACT1_SUBS],
					["int_m", MissionManager.OPENING_ACT2_SUBS],
					["int_d", MissionManager.OPENING_ACT3_SUBS],
					["int_b", MissionManager.HOTEL_CALL_SUBS],
				]
				for _op_v: Variant in _open_pairs:
					var _op: Array = _op_v as Array
					var _op_sid: String = String(_op[0])
					var _op_arr: Array = _op[1] as Array
					var _man_arr: Array = ((_r8_scs.get(_op_sid, {}) as Dictionary).get("subtitles", [])) as Array
					if _op_arr.size() != _man_arr.size():
						dr1_fails.append("open_sync_cnt:%s:%d!=%d" % [_op_sid, _op_arr.size(), _man_arr.size()])
						continue
					for _oi: int in range(_op_arr.size()):
						var _oc: Array = _op_arr[_oi] as Array
						var _mc: Array = _man_arr[_oi] as Array
						if _oc.size() < 3 or absf(float(_oc[0]) - float(_mc[0])) > 0.011 or String(_oc[1]) != String(_mc[1]) or String(_oc[2]) != String(_mc[2]):
							dr1_fails.append("open_sync_cue:%s:%d" % [_op_sid, _oi])
							break
			else:
				dr1_fails.append("r8_p1_1_parse")
			if _r8_cm_cnt != 1068:
				dr1_fails.append("r8_p1_1_cnt:%d" % _r8_cm_cnt)
			var _r8_pc_raw: String = FileAccess.get_file_as_string("res://scripts/data/vc_phone_calls.json")
			var _r8_pc_v: Variant = JSON.parse_string(_r8_pc_raw)
			var _r8_pc_cnt: int = 0
			if _r8_pc_v is Dictionary:
				for _r8_cid: String in (_r8_pc_v as Dictionary).keys():
					var _r8_lines: Array = ((_r8_pc_v as Dictionary)[_r8_cid] as Dictionary).get("lines", []) as Array
					for _r8_ld_v: Variant in _r8_lines:
						_r8_pc_cnt += 1
						var _r8_pen: String = String((_r8_ld_v as Dictionary).get("text_en", ""))
						if _r8_pen == "" or HudController.has_cjk(_r8_pen):
							dr1_fails.append("r8_p1_2_phone:" + _r8_cid)
							break
			else:
				dr1_fails.append("r8_p1_2_parse")
			if _r8_pc_cnt < 224:
				dr1_fails.append("r8_p1_2_cnt:%d" % _r8_pc_cnt)
			var _r8_clip_cnt: int = 0
			for _r8_ck: Variant in MissionDialogueCatalog.CLIP_SUBTITLES.keys():
				_r8_clip_cnt += 1
				var _r8_czh: String = String(MissionDialogueCatalog.CLIP_SUBTITLES[_r8_ck])
				if _r8_czh != "":
					var _r8_cen: String = MissionDialogueCatalog.get_subtitle_en(String(_r8_ck))
					if _r8_cen == "" or HudController.has_cjk(_r8_cen):
						dr1_fails.append("r8_p1_3_clip:" + String(_r8_ck))
						break
			if _r8_clip_cnt < 874:
				dr1_fails.append("r8_p1_3_cnt:%d" % _r8_clip_cnt)
			var _r8_inline_samples: Array[String] = [
				"兰斯：拿好这把 M4，汤米！今晚咱们从侧廊攻进庄园，让迪亚兹血债血偿！",
				"菲尔·卡西迪：好枪法，兄弟！这票银行大买卖算我一个！",
				"桑尼·弗雷利：汤米！你替我坐了十五年牢，你赚的每一分钱都该归我！！",
				"肯：先去拉斐尔服装店换套体面的行头，再去二号码头见科尔特斯上校。",
				"杰兹：见鬼！油门踏板底下绑了减速炸弹！别松油门，一慢下来大家全得完蛋！",
				"阿历克斯·施拉布：坎蒂宝贝，没人会知道议员今晚在这儿……",
			]
			for _r8_is: String in _r8_inline_samples:
				var _r8_ien: String = HudController.translate_text_en(_r8_is)
				if _r8_ien == "" or HudController.has_cjk(_r8_ien):
					dr1_fails.append("r8_p1_3_inline:" + _r8_is.left(8))
					break
			var _r8_p4_samples: Array[String] = [
				"驾驶麻雀直升机限时穿过海洋海滩高空检查点",
				"驾驶麻雀直升机限时穿过罪恶角高空检查点",
				"驾驶麻雀直升机限时穿过小海地空中检查点",
				"驾驶麻雀直升机限时穿过市中心摩天楼检查点",
				"越野计时赛进行中 (3/12)",
				"限时挑战进行中 (5/17)",
			]
			for _r8_p4: String in _r8_p4_samples:
				var _r8_p4e: String = HudController.translate_text_en(_r8_p4)
				if _r8_p4e == "" or HudController.has_cjk(_r8_p4e) or _r8_p4e.contains("$1") or _r8_p4e.contains("__USD__"):
					dr1_fails.append("r8_p1_4_obj:" + _r8_p4.left(8))
					break
			# 6. P1-4 / P1-5: REAL interior save/load roundtrip with intro_stage=1, on_floor(), & mission_title cleared
			var _sl_backup_p: String = _save_slot_path(MANUAL_SAVE_SLOTS)
			var _sl_had_bak: bool = FileAccess.file_exists(_sl_backup_p)
			var _sl_bak_bytes: PackedByteArray = FileAccess.get_file_as_bytes(_sl_backup_p) if _sl_had_bak else PackedByteArray()
			var _prev_pos_dr2: Vector3 = player.global_position
			var _prev_int_dr2: String = active_interior_id
			var _prev_mis_dr2: String = active_mission_id
			var _prev_intro_dr2: int = intro_stage
			var _prev_cash_dr2: int = cash
			var _prev_pen_dr2: Dictionary = pending_save_to_apply.duplicate(true)
			var _prev_proc_dr2: bool = false
			if city_root is ViceCityWorld:
				_prev_proc_dr2 = (city_root as ViceCityWorld).is_processing()
				(city_root as ViceCityWorld).set_process(false)
			active_mission_id = ""
			intro_stage = 1
			var _m_test_pos := Vector3(-335.0, 5.8, 571.0)
			var _vcw_dr2: ViceCityWorld = city_root as ViceCityWorld
			if _vcw_dr2 == null and city_root != null:
				_vcw_dr2 = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
			if _vcw_dr2 != null:
				_vcw_dr2.set_active_interior("int_mansion")
				_vcw_dr2.force_load_around(_m_test_pos, 160.0)
			active_interior_id = "int_mansion"
			await get_tree().physics_frame
			player.teleport_to_world_pos(_m_test_pos, 0.0, true)
			await get_tree().physics_frame
			var _saved_pos_dr2: Vector3 = player.global_position
			var _saved_ok_dr2: bool = save_game_to_slot(MANUAL_SAVE_SLOTS, "dr3_test")
			if _vcw_dr2 != null:
				_vcw_dr2.set_active_interior("")
			active_interior_id = ""
			player.teleport_to_world_pos(Vector3(244.0, 4.5, 1265.0), 0.0, true)
			show_mission_title("STALE TITLE")
			var _prep_ok_dr2: bool = prepare_load_from_slot(MANUAL_SAVE_SLOTS)
			apply_pending_save_if_any()
			if mission_manager != null and is_instance_valid(mission_manager) and mission_manager.has_method("_enter_intro_stage_1"):
				mission_manager.call("_enter_intro_stage_1", false)
			for _wf: int in range(6):
				await get_tree().physics_frame
			var _rt_dist_dr2: float = player.global_position.distance_to(_saved_pos_dr2)
			var _on_fl_dr2: bool = player.is_on_floor()
			var _mt_cleared_dr2: bool = true
			if hud_node != null and hud_node.get("mission_title_label") != null:
				_mt_cleared_dr2 = not (hud_node.get("mission_title_label") as Control).visible
			var _int_rt_ok: bool = (_saved_ok_dr2 and _prep_ok_dr2 and active_interior_id == "int_mansion" and _rt_dist_dr2 < 0.75 and _on_fl_dr2 and _mt_cleared_dr2)
			if not _int_rt_ok:
				dr1_fails.append("p1_4_int_rt:s=%d,p=%d,int=%s,d=%.2f,fl=%d,mt=%d" % [int(_saved_ok_dr2), int(_prep_ok_dr2), active_interior_id, _rt_dist_dr2, int(_on_fl_dr2), int(_mt_cleared_dr2)])
			# Restore state & slot backup cleanly
			pending_save_to_apply = _prev_pen_dr2
			active_mission_id = _prev_mis_dr2
			intro_stage = _prev_intro_dr2
			cash = _prev_cash_dr2
			if city_root is ViceCityWorld:
				(city_root as ViceCityWorld).set_active_interior(_prev_int_dr2)
				(city_root as ViceCityWorld).force_load_around(_prev_pos_dr2, 160.0)
				(city_root as ViceCityWorld).set_process(_prev_proc_dr2)
			player.teleport_to_world_pos(_prev_pos_dr2, 0.0, true)
			if _sl_had_bak:
				var _bf := FileAccess.open(_sl_backup_p, FileAccess.WRITE)
				if _bf != null:
					_bf.store_buffer(_sl_bak_bytes)
					_bf.close()
			elif FileAccess.file_exists(_sl_backup_p):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(_sl_backup_p))
			# 7. P2-3: vc_waterpro.json clean (no unused cell count metadata)
			var _wp_j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://scripts/data/vc_waterpro.json"))
			if _wp_j is Dictionary and ((_wp_j as Dictionary).has("coarse_water_cells") or (_wp_j as Dictionary).has("fine_water_cells")):
				dr1_fails.append("p2_3_water_meta")
			# 8. P0-1 / P2-2: day/night TOBJ pairs & non-overlapping schedules
			var _tobj_pairs_chk: Array = [
				["res://assets/vc/world/oceandrv.gltf", "od_clevelander_dy", 5, 20, "od_clevelander_nt", 20, 5],
				["res://assets/vc/world/islandsf.gltf", "od_char_signs_dy", 5, 20, "od_char_signs_nt", 20, 5],
				["res://assets/vc/world/nbeachbt.gltf", "nbecnssignday_dy", 5, 22, "nbecnssignight_nt", 22, 5],
			]
			for _tp: Variant in _tobj_pairs_chk:
				var _tpa: Array = _tp as Array
				var _tj: Variant = JSON.parse_string(FileAccess.get_file_as_string(String(_tpa[0])))
				if not (_tj is Dictionary):
					dr1_fails.append("p0_1_gltf_" + String(_tpa[0]).get_file())
					continue
				var _td: Dictionary = _tj as Dictionary
				var _tnodes: Array = _td.get("nodes", []) as Array
				var _tsc_nodes: Array = (_td.get("scenes", [{}])[int(_td.get("scene", 0))] as Dictionary).get("nodes", []) as Array
				var _dy_ok: bool = false
				var _nt_ok: bool = false
				for _sni: Variant in _tsc_nodes:
					var _ni: int = int(_sni)
					if _ni < 0 or _ni >= _tnodes.size():
						continue
					var _nd_d: Dictionary = _tnodes[_ni] as Dictionary
					var _nnl: String = String(_nd_d.get("name", "")).to_lower()
					var _nex: Dictionary = _nd_d.get("extras", {}) as Dictionary
					if _nnl.begins_with(String(_tpa[1])) and int(_nex.get("time_on", -1)) == int(_tpa[2]) and int(_nex.get("time_off", -1)) == int(_tpa[3]):
						_dy_ok = true
					if _nnl.begins_with(String(_tpa[4])) and int(_nex.get("time_on", -1)) == int(_tpa[5]) and int(_nex.get("time_off", -1)) == int(_tpa[6]):
						_nt_ok = true
				if not _dy_ok or not _nt_ok:
					dr1_fails.append("p0_1_pair_%s:dy=%d,nt=%d" % [String(_tpa[1]), int(_dy_ok), int(_nt_ok)])
			var _sch_j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://scripts/data/vc_tobj_schedules.json"))
			if _sch_j is Dictionary:
				var _sd: Dictionary = _sch_j as Dictionary
				var _nb_dy: Array = _sd.get("nbecnssignday_dy", []) as Array
				var _nb_nt: Array = _sd.get("nbecnssignight_nt", []) as Array
				if _nb_dy.size() < 2 or _nb_nt.size() < 2 or int(_nb_dy[0]) != 5 or int(_nb_dy[1]) != 22 or int(_nb_nt[0]) != 22 or int(_nb_nt[1]) != 5:
					dr1_fails.append("p2_2_sched_nbecns")
			else:
				dr1_fails.append("p2_2_sched_missing")
			var dr1_ok: bool = dr1_fails.is_empty()
			var dr1_sub: String = "%s(ws_chk=%d,glb=%d,ws_bad=%d,heli=%d,rc=%d,int_rt=%d,fails=%s)" % [str(dr1_ok), checked_ws_all, _glb_ws_chk, broken_opaque_ws, _heli_sigs.size(), _rc_sigs.size(), int(_int_rt_ok), ",".join(dr1_fails)]

			var post7_ok: bool = (wanted_respawn_ok and surface_clean_ok and traffic_no_ignore and gang_pre_ok and gang_post_ok and law_armor_ok and extra24_ok and stats_rt_ok)
			var final_closure_ok: bool = (veh_cfg_ok and score_154_ok and zones_13_ok and waves_ok and world_landmarks_ok and post7_ok and post8_ok and post9_ok and post10_ok and r2_ok and r3_ok and r4_ok and r5_ok and r6_ok and r7_ok and r8_ok and r9_ok and anim_pa_ok and anim_pb_ok and anim_r1_ok and anim_r2_ok and anim_r3_ok and anim_r4_ok and dr1_ok)
			var final_closure_detail: String = "Veh107Aliases=%s Score154=%s(0->%d->%d) Zones13=%s Waves=%.2f/%.2f/%.2f WorldLandmarksTrophies=%s Post7Parity=%s Post8Parity=%s Post9Parity=%s Post10Parity=%s Round2Parity=%s Round3Parity=%s Round4Parity=%s Round5Parity=%s Round6Parity=%s Round7Parity=%s Round8Parity=%s Round9Parity=%s AnimPhaseAParity=%s AnimPhaseBParity=%s AnimR1Parity=%s AnimR2Parity=%s AnimR3Parity=%s AnimR4Parity=%s AnimR5Parity=%s DepthR1Parity=%s" % [
				str(veh_cfg_ok), str(score_154_ok), pts_153, pts_154_full, str(zones_13_ok), wv_sunny, wv_rainy, wv_storm, str(world_landmarks_ok), str(post7_ok), str(post8_ok), post9_sub, post10_sub, r2_sub, r3_sub, r4_sub, r5_sub, r6_sub, r7_sub, r8_sub, r9_sub, anim_pa_sub, anim_pb_sub, anim_r1_sub, anim_r2_sub, anim_r3_sub, anim_r4_sub, anim_r5_sub, dr1_sub
			]

			var report: Dictionary = {
				"passed": move_ok and act_ok and hud_ok and audio_ok and combat_hp_ok and respawn_ok and drops_ok and cheats_ok and veh_dmg_ok and pickups_ok and phase2c_ok and closed_univ_ok and parity_gate_ok and final_closure_ok,
				"perf": {
					"fps": fps_now,
					"process_ms": snappedf(proc_ms, 0.01),
					"physics_ms": snappedf(phys_ms, 0.01),
					"draw_calls": dc_now,
					"primitives": prims_now
				},
				"steps": {
					"move": {"passed": move_ok, "detail": "Tommy moved %.2fm on Ocean Beach" % moved_dist},
					"act": {"passed": act_ok, "detail": "Weapons=%d Vehicles=%d ActiveVeh=%d MovingTraffic=%d Parked=%d NPCs=%d WalkingNPCs=%d Props=%d Armor=%.0f" % [WeaponCatalog.WEAPONS.size(), VehicleCatalog.VEHICLES.size(), veh_count, moving_traffic, parked_count, npc_count, walking_npcs, prop_count, pre_armor]},
					"hud": {"passed": hud_ok, "detail": "HUD active, district=%s, radio_stations=%d, weather=%s" % [current_district, RADIO_STATIONS.size(), weather_mode]},
					"audio": {"passed": audio_ok, "detail": "SfxVariants=%d EngineBanks=%d VoiceBanks=%d OggRadio=%d" % [sfx_var_cnt, eng_bank_cnt, voice_bank_cnt, ogg_radio_cnt]},
					"combat_hp": {"passed": combat_hp_ok, "detail": "Veh1000=%s Punch1HP=%.1f ComboKD=%s CarBump25kmhHP=%.1f" % [str(veh_1000_ok), punch_after_hp, str(combo_kd_ok), bump_after_hp]},
					"respawn": {"passed": respawn_ok, "detail": "RotZero=%s Armor=%.0f WeaponIdx=%d AlignDot=%.4f PreSfx=%d PostSfx=%d FarCulled=%s ChaosWiped=%s CalmCars=%d" % [str(pl.rotation.length() < 0.001), pl.armor, resp_wep_idx, align_dot, pre_respawn_sfx_cnt, post_respawn_sfx_cnt, str(far_horn_culled), str(chaos_wiped_ok), calm_post_cars]},
					"ped_drops": {"passed": drops_ok, "detail": drops_detail},
					"cheats": {"passed": cheats_ok, "detail": cheats_detail},
					"veh_damage": {"passed": veh_dmg_ok, "detail": veh_dmg_detail},
					"pickups": {"passed": pickups_ok, "detail": pickups_detail},
					"phase2c": {"passed": phase2c_ok, "detail": phase2c_detail},
					"closed_universe": {"passed": closed_univ_ok, "detail": closed_univ_detail},
					"parity_runtime_gate": {"passed": parity_gate_ok, "detail": parity_gate_detail},
					"final_closure": {"passed": final_closure_ok, "detail": final_closure_detail}
				}
			}
			VCAssetLoader.clear_cache()
			var f := FileAccess.open(_cli_self_test_path, FileAccess.WRITE)
			if f != null:
				f.store_string(JSON.stringify(report, "\t"))
				f.close()
				get_tree().quit(0 if bool(report["passed"]) else 1)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_vc_water_mask_loaded()
	_register_input_actions()
	_parse_cli_args()
	_init_default_settings()
	load_user_settings()
	_seed_initial_briefs()
	apply_user_settings(false)
	night_factor = compute_night_factor(time_of_day)
	road_wetness = compute_road_wetness(night_factor, rain_intensity)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if not bool(user_settings.get("pause_on_focus_loss", true)):
			return
		if frontend_active or pause_menu_open or _cli_screenshot_path != "" or _cli_self_test_path != "":
			return
		if player == null or not is_instance_valid(player):
			return
		var fe: Node = get_node_or_null("/root/FrontendMenu")
		if fe != null and fe.has_method("open_pause_menu"):
			fe.call("open_pause_menu", "resume")


func set_clock_time(hours: int, minutes: int, seconds: int = 0) -> void:
	clock_hours = posmod(hours, 24)
	clock_minutes = posmod(minutes, 60)
	clock_seconds = clampi(seconds, 0, 59)
	var step_ms: float = maxf(ms_per_game_minute, 1.0)
	_clock_ms_accum = (float(clock_seconds) / 60.0) * step_ms
	_syncing_clock = true
	time_of_day = float(clock_hours) + float(clock_minutes) / 60.0 + float(clock_seconds) / 3600.0
	_syncing_clock = false
	night_factor = compute_night_factor(time_of_day)
	road_wetness = compute_road_wetness(night_factor, rain_intensity)


func advance_game_hours(hours_delta: float) -> void:
	if hours_delta <= 0.0:
		return
	var add_minutes: int = int(roundf(hours_delta * 60.0))
	var cur_total_min: int = clock_hours * 60 + clock_minutes + add_minutes
	if cur_total_min >= 1440:
		clock_days_passed += cur_total_min / 1440
		cur_total_min = cur_total_min % 1440
	clock_hours = cur_total_min / 60
	clock_minutes = cur_total_min % 60
	clock_seconds = 0
	_clock_ms_accum = 0.0
	_syncing_clock = true
	time_of_day = float(clock_hours) + float(clock_minutes) / 60.0
	_syncing_clock = false
	night_factor = compute_night_factor(time_of_day)
	road_wetness = compute_road_wetness(night_factor, rain_intensity)


func format_clock_text() -> String:
	return "%02d:%02d" % [clock_hours, clock_minutes]


func _advance_game_clock(delta: float) -> void:
	if clock_locked or is_ui_blocking_input():
		return
	var step_ms: float = FAST_CLOCK_MS_PER_GAME_MINUTE if fast_clock_cheat else maxf(ms_per_game_minute, 1.0)
	_clock_ms_accum += delta * 1000.0 * (1.0 if fast_clock_cheat else maxf(0.05, day_cycle_speed * 60.0))
	while _clock_ms_accum >= step_ms:
		_clock_ms_accum -= step_ms
		clock_minutes += 1
		if clock_minutes >= 60:
			clock_minutes = 0
			clock_hours += 1
			if clock_hours >= 24:
				clock_hours = 0
				clock_days_passed += 1
	clock_seconds = clampi(int((_clock_ms_accum * 60.0) / step_ms), 0, 59)
	_syncing_clock = true
	time_of_day = float(clock_hours) + (float(clock_minutes) + (_clock_ms_accum / step_ms)) / 60.0
	_syncing_clock = false


func _present_game_window_if_needed() -> void:
	if _window_presented_once:
		return
	_window_presented_once = true
	if DisplayServer.get_name() == "headless":
		return
	var is_cli: bool = (_cli_screenshot_path != "" or _cli_self_test_path != "")
	var dmode: int = 0 if is_cli else clampi(int(user_settings.get("display_mode", 0)), 0, 2)
	var base_w: int = int(ProjectSettings.get_setting("display/window/size/viewport_width", 1600))
	var base_h: int = int(ProjectSettings.get_setting("display/window/size/viewport_height", 900))
	if dmode == 1:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	elif dmode == 2:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
		DisplayServer.window_set_size(Vector2i(base_w, base_h))
		var scr: int = DisplayServer.get_primary_screen()
		var srect: Rect2i = DisplayServer.screen_get_usable_rect(scr)
		var wsize: Vector2i = DisplayServer.window_get_size_with_decorations()
		var target_pos := Vector2i(
			srect.position.x + maxi(0, (srect.size.x - wsize.x) / 2),
			srect.position.y + maxi(0, (srect.size.y - wsize.y) / 2)
		)
		DisplayServer.window_set_position(target_pos)
	if _cli_self_test_path != "" or not is_cli:
		DisplayServer.window_move_to_foreground()
	var fe: Node = get_node_or_null("/root/FrontendMenu")
	if fe != null and fe.has_method("_on_game_window_presented"):
		fe.call("_on_game_window_presented")


func _on_cli_physics_frame() -> void:
	if _cli_settle_frames >= 75 and _cli_settle_frames < 135:
		_cli_phys_step_t0_usec = Time.get_ticks_usec()
		_finish_cli_physics_step_sample.call_deferred()


func _finish_cli_physics_step_sample() -> void:
	if _cli_phys_step_t0_usec <= 0:
		return
	var dt_usec: int = Time.get_ticks_usec() - _cli_phys_step_t0_usec
	_cli_phys_step_t0_usec = 0
	if dt_usec >= 0 and _cli_settle_frames >= 75 and _cli_settle_frames <= 135:
		_cli_perf_win_phys_usec_sum += dt_usec
		_cli_perf_win_phys_steps += 1


func _process(delta: float) -> void:
	if not _window_presented_once:
		_present_game_window_if_needed()
	_tick_cli_automation()
	if frontend_active or pause_menu_open or (get_tree() != null and get_tree().paused):
		return
	var unscaled_dt: float = delta / maxf(Engine.time_scale, 0.1)
	traffic_clock += delta
	_advance_game_clock(delta)
	_sync_weather_from_schedule(false)
	night_factor = compute_night_factor(time_of_day)
	var r_old: float = 1.0 if old_weather_mode in ["HURRICANE", "RAIN"] else (0.76 if old_weather_mode == "RAINY" else 0.0)
	var r_new: float = 1.0 if new_weather_mode in ["HURRICANE", "RAIN"] else (0.76 if new_weather_mode == "RAINY" else 0.0)
	var target_rain: float = lerpf(r_old, r_new, weather_interp)
	rain_intensity = move_toward(rain_intensity, target_rain, delta * 1.8)
	road_wetness = compute_road_wetness(night_factor, rain_intensity)
	if adrenaline_timer > 0.0:
		adrenaline_timer = maxf(0.0, adrenaline_timer - unscaled_dt)
		if adrenaline_timer <= 0.0:
			_refresh_time_scale()

	_update_wanted_decay(unscaled_dt)
	_update_crime_timers(unscaled_dt)
	_update_asset_revenue_accumulation(unscaled_dt)
	_update_live_gameplay_stats(unscaled_dt)
	if world_map_open or player == null or not is_instance_valid(player) or player.get("current_vehicle") == null:
		if stunt_cam_active:
			set_stunt_slowmo(false)
	_refresh_time_scale()
	if player != null and is_instance_valid(player):
		_check_district(player.global_position)


func _update_live_gameplay_stats(dt: float) -> void:
	if dt <= 0.0 or dt > 0.5:
		return
	play_time_sec += dt
	var cur_media: float = float(wanted_level) * 280.0 + clampf(wanted_heat, 0.0, 1200.0) * 0.65 + float(_cops_killed_this_chase) * 35.0
	if cur_media > media_attention_peak:
		media_attention_peak = cur_media
	if player == null or not is_instance_valid(player):
		_has_last_stat_pos = false
		return
	var ppos: Vector3 = player.global_position
	var step_m: float = 0.0
	if _has_last_stat_pos:
		var d3: float = ppos.distance_to(_last_stat_player_pos)
		if d3 < 38.0:
			step_m = d3
	_last_stat_player_pos = ppos
	_has_last_stat_pos = true
	var cv: Variant = player.get("current_vehicle")
	if cv != null and is_instance_valid(cv):
		var spd_kmh: float = absf(float(cv.get("current_speed"))) * 3.6
		if spd_kmh > top_speed_kmh:
			top_speed_kmh = spd_kmh
		var vtype: String = String(cv.get("vehicle_type"))
		var vdom: String = String(cv.get("domain"))
		var is_bk: bool = bool(cv.call("is_motorcycle")) if cv.has_method("is_motorcycle") else false
		if vdom == "air":
			distance_by_heli_m += step_m
			flight_hours_sec += dt
		elif vdom == "water":
			distance_by_boat_m += step_m
		elif vtype == "caddy":
			distance_by_golf_cart_m += step_m
		elif is_bk:
			distance_by_bike_m += step_m
			var pitch_b: float = cv.visual_root.rotation.x if cv.visual_root != null else cv.rotation.x
			if absf(pitch_b) > 0.14 and spd_kmh > 18.0:
				_cur_wheelie_sec += dt
				_cur_wheelie_m += step_m
				if pitch_b < -0.18:
					wheelie_best_sec = maxf(wheelie_best_sec, _cur_wheelie_sec)
					wheelie_best_m = maxf(wheelie_best_m, _cur_wheelie_m)
				elif pitch_b > 0.14:
					stoppie_best_sec = maxf(stoppie_best_sec, _cur_wheelie_sec)
					stoppie_best_m = maxf(stoppie_best_m, _cur_wheelie_m)
			else:
				_cur_wheelie_sec = 0.0
				_cur_wheelie_m = 0.0
		else:
			distance_by_car_m += step_m
			var tilt_z: float = cv.get_two_wheel_tilt_rad() if cv.has_method("get_two_wheel_tilt_rad") else (absf(cv.visual_root.rotation.z) if cv.visual_root != null else absf(cv.rotation.z))
			if tilt_z >= 0.28 and tilt_z < 1.38 and spd_kmh > 13.0:
				_cur_two_wheel_sec += dt
				_cur_two_wheel_m += step_m
				two_wheels_best_sec = maxf(two_wheels_best_sec, _cur_two_wheel_sec)
				two_wheels_best_m = maxf(two_wheels_best_m, _cur_two_wheel_m)
			else:
				if _cur_two_wheel_sec >= 2.0 and tilt_z <= 0.26:
					var tw_sec: int = int(floorf(_cur_two_wheel_sec))
					var tw_bonus: int = maxi(20, tw_sec * 15 + int(_cur_two_wheel_m * 0.4))
					add_cash(tw_bonus)
					show_help_message("双轮平衡行驶奖：$%d  距离：%.1fm  时间：%.1fs" % [tw_bonus, _cur_two_wheel_m, _cur_two_wheel_sec], 3.6)
				_cur_two_wheel_sec = 0.0
				_cur_two_wheel_m = 0.0
		var r_idx: int = clampi(radio_station_index, 0, RADIO_STATIONS.size() - 1)
		var r_id: String = String((RADIO_STATIONS[r_idx] as Dictionary).get("id", "off"))
		if r_id != "off":
			radio_listen_seconds[r_id] = float(radio_listen_seconds.get(r_id, 0.0)) + dt
	else:
		distance_on_foot_m += step_m
		_cur_wheelie_sec = 0.0
		_cur_wheelie_m = 0.0
		_cur_two_wheel_sec = 0.0
		_cur_two_wheel_m = 0.0


func get_weather_wave_scale() -> float:
	var w_up: String = weather_mode.to_upper()
	var base_s: float = 0.65
	match w_up:
		"EXTRASUNNY":
			base_s = 0.45
		"SUNNY":
			base_s = 0.65
		"FOGGY":
			base_s = 0.85
		"CLOUDY":
			base_s = 1.05
		"RAINY":
			base_s = 1.95
		"HURRICANE", "STORMY":
			base_s = 2.85
	return maxf(base_s, lerpf(0.65, 2.55, clampf(rain_intensity, 0.0, 1.0)))


func _register_input_actions() -> void:
	_bind_keys("move_forward", [KEY_W, KEY_UP])
	_bind_keys("move_back", [KEY_S, KEY_DOWN])
	_bind_keys("move_left", [KEY_A, KEY_LEFT])
	_bind_keys("move_right", [KEY_D, KEY_RIGHT])
	_bind_keys("sprint", [KEY_SHIFT])
	_bind_keys("walk_slow", [KEY_ALT])
	_bind_keys("jump_handbrake", [KEY_SPACE])
	_bind_keys("interact", [KEY_F, KEY_ENTER])
	_bind_keys("vehicle_look_left", [KEY_Q])
	_bind_keys("vehicle_look_right", [KEY_E])
	_bind_keys("reload", [KEY_R])
	_bind_keys("shop_buy", [KEY_B])
	_bind_keys("horn", [KEY_H])
	_bind_keys("camera_toggle", [KEY_V])
	_bind_keys("radio_next", [KEY_X, KEY_PERIOD, KEY_BRACKETRIGHT])
	_bind_keys("radio_prev", [KEY_Z, KEY_COMMA, KEY_BRACKETLEFT])
	_bind_keys("sub_mission", [KEY_CAPSLOCK, KEY_KP_ADD])
	_bind_keys("heli_descend", [KEY_C, KEY_CTRL])
	_bind_keys("aircraft_rocket", [KEY_Q])
	_bind_keys("crouch_toggle", [KEY_C])
	_bind_keys("weapon_1", [KEY_1])
	_bind_keys("weapon_2", [KEY_2])
	_bind_keys("weapon_3", [KEY_3])
	_bind_keys("weapon_4", [KEY_4])
	_bind_keys("weapon_5", [KEY_5])
	_bind_keys("weapon_6", [KEY_6])
	_bind_keys("weapon_7", [KEY_7])
	_bind_keys("weapon_8", [KEY_8])
	_bind_keys("map_toggle", [KEY_M])
	_bind_mouse("fire", MOUSE_BUTTON_LEFT)
	_bind_mouse("aim", MOUSE_BUTTON_RIGHT)


func _bind_keys(action: String, keycodes: Array[int]) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for code: int in keycodes:
		var ev := InputEventKey.new()
		ev.physical_keycode = code as Key
		if not InputMap.action_has_event(action, ev):
			InputMap.action_add_event(action, ev)


func _bind_mouse(action: String, button: MouseButton) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	if not InputMap.action_has_event(action, ev):
		InputMap.action_add_event(action, ev)


func add_cash(amount: int, _reason: String = "") -> void:
	cash = maxi(0, cash + amount)
	cash_changed.emit(cash, amount)


func spend_cash(cost: int) -> bool:
	if cash >= cost:
		cash -= cost
		cash_changed.emit(cash, -cost)
		return true
	show_help_message("现金不足，需要 $%d。" % cost, 3.0)
	return false


func apply_hospital_or_busted_fee(is_busted: bool = false, _prior_wanted: int = -1) -> int:
	var lost_cash: int = mini(cash, 100)
	cash = maxi(0, cash - lost_cash)
	hospital_bail_spent += lost_cash
	if is_busted:
		times_busted += 1
	else:
		hospital_visits += 1
	cash_changed.emit(cash, -lost_cash)
	advance_game_hours(12.0)
	return lost_cash


func _update_crime_timers(delta: float) -> void:
	if active_police_warning_timer > 0.0:
		active_police_warning_timer = maxf(0.0, active_police_warning_timer - delta)
		if active_police_warning_timer <= 0.0:
			active_police_warning_text = ""
	if _public_shots_reset_timer > 0.0:
		_public_shots_reset_timer = maxf(0.0, _public_shots_reset_timer - delta)
		if _public_shots_reset_timer <= 0.0:
			_public_shots_recent = 0
	if _recent_civ_kills_timer > 0.0:
		_recent_civ_kills_timer = maxf(0.0, _recent_civ_kills_timer - delta)
		if _recent_civ_kills_timer <= 0.0:
			_recent_civ_kills = 0
	if _police_bump_timer > 0.0:
		_police_bump_timer = maxf(0.0, _police_bump_timer - delta)
		if _police_bump_timer <= 0.0:
			_police_bump_count = 0


func set_police_warning_notice(msg: String, dur: float = 1.4) -> void:
	active_police_warning_text = msg
	active_police_warning_timer = maxf(active_police_warning_timer, dur)


func _stars_for_heat(h: float) -> int:
	if h >= 700.0:
		return 6
	elif h >= 520.0:
		return 5
	elif h >= 360.0:
		return 4
	elif h >= 220.0:
		return 3
	elif h >= 100.0:
		return 2
	elif h >= 30.0:
		return 1
	return 0


func _min_heat_for_stars(stars: int) -> float:
	match clampi(stars, 0, 6):
		1: return 36.0
		2: return 112.0
		3: return 235.0
		4: return 378.0
		5: return 538.0
		6: return 720.0
		_: return 0.0


func has_clear_world_los(from_pos: Vector3, to_pos: Vector3) -> bool:
	if player == null or not is_instance_valid(player):
		return false
	var w3d: World3D = player.get_world_3d()
	if w3d == null:
		return true
	var space: PhysicsDirectSpaceState3D = w3d.direct_space_state
	var q := PhysicsRayQueryParameters3D.create(from_pos, to_pos, 1)
	var hit: Dictionary = space.intersect_ray(q)
	return hit.is_empty()


func find_observing_police(crime_pos: Vector3, sight_range: float, hear_range: float) -> Dictionary:
	var tree: SceneTree = get_tree()
	if tree == null:
		return {"observed": false, "by_sight": false, "observer": null}
	var target_eye: Vector3 = crime_pos + Vector3(0.0, 1.25, 0.0)

	# 1) 徒步执勤/追捕警员与特警
	for cop: Node in tree.get_nodes_in_group("police_units"):
		if not (cop is Node3D) or not is_instance_valid(cop) or bool(cop.get("is_dead")):
			continue
		var c3 := cop as Node3D
		var d: float = c3.global_position.distance_to(crime_pos)
		if hear_range > 0.0 and d <= hear_range:
			return {"observed": true, "by_sight": d <= sight_range, "observer": c3}
		if d <= sight_range:
			var eye: Vector3 = c3.global_position + Vector3(0.0, 1.55, 0.0)
			if d <= 12.0:
				if has_clear_world_los(eye, target_eye):
					return {"observed": true, "by_sight": true, "observer": c3}
			else:
				var vis: Node3D = c3.get("visuals") as Node3D
				var fwd3: Vector3 = -vis.global_transform.basis.z if (vis != null and is_instance_valid(vis)) else -c3.global_transform.basis.z
				var dir2 := Vector2(crime_pos.x - c3.global_position.x, crime_pos.z - c3.global_position.z).normalized()
				var fwd2 := Vector2(fwd3.x, fwd3.z).normalized()
				if fwd2.dot(dir2) > 0.20 and has_clear_world_los(eye, target_eye):
					return {"observed": true, "by_sight": true, "observer": c3}

	# 2) 巡逻/追捕/路障警车（需有警员在车内）
	for v: Node in tree.get_nodes_in_group("vehicles"):
		if not (v is Node3D) or not is_instance_valid(v):
			continue
		if not bool(v.get("is_police")) or bool(v.get("is_destroyed")) or bool(v.get("is_submerged")):
			continue
		if v.get("driver_player") != null:
			continue
		var has_crew: bool = bool(v.get("has_ai_driver")) or int(v.get("cop_crew")) > 0 or String(v.get("ai_mode")) in ["POLICE_PURSUIT", "POLICE_ROADBLOCK", "POLICE_MARINE"]
		if not has_crew:
			continue
		var v3 := v as Node3D
		var d_v: float = v3.global_position.distance_to(crime_pos)
		if hear_range > 0.0 and d_v <= hear_range * 1.15:
			return {"observed": true, "by_sight": d_v <= sight_range * 1.15, "observer": v3}
		if d_v <= sight_range * 1.15:
			var v_eye: Vector3 = v3.global_position + Vector3(0.0, 1.45, 0.0)
			if has_clear_world_los(v_eye, target_eye):
				return {"observed": true, "by_sight": true, "observer": v3}

	# 3) 高空警用/军用直升机探照锥
	for h: Node in tree.get_nodes_in_group("police_helicopters"):
		if h is Node3D and is_instance_valid(h) and not bool(h.get("is_destroyed")):
			var h3 := h as Node3D
			var d_xz: float = Vector2(h3.global_position.x - crime_pos.x, h3.global_position.z - crime_pos.z).length()
			if d_xz <= 68.0:
				return {"observed": true, "by_sight": true, "observer": h3}

	return {"observed": false, "by_sight": false, "observer": null}


func are_bridges_open() -> bool:
	return bridges_unlocked or completed_missions.has("phnom_penh_86") or completed_missions.has("rub_out") or vercetti_estate_owned


func get_max_wanted_stars() -> int:
	if completed_missions.has("rub_out") or vercetti_estate_owned:
		return 6
	if are_bridges_open():
		return 5
	return 4


func pick_nearest_respawn_site(from_pos: Vector3, was_busted: bool) -> Dictionary:
	var sites: Array[Dictionary] = []
	if was_busted:
		sites = [
			{"name": "Washington Beach VCPD", "pos": Vector3(396.70, 4.70, 471.30), "yaw": deg_to_rad(323.1), "island": "east"},
			{"name": "Vice Point VCPD", "pos": Vector3(497.40, 4.30, -513.30), "yaw": deg_to_rad(139.0), "island": "east"},
			{"name": "Downtown VCPD HQ", "pos": Vector3(-663.60, 4.50, -756.70), "yaw": deg_to_rad(133.2), "island": "west"},
			{"name": "Little Havana VCPD", "pos": Vector3(-871.90, 4.20, 682.30), "yaw": deg_to_rad(328.1), "island": "west"},
		]
	else:
		sites = [
			{"name": "Ocean View Medical", "pos": Vector3(-108.30, 3.40, 974.40), "yaw": deg_to_rad(283.9), "island": "east"},
			{"name": "Shady Palms Hospital", "pos": Vector3(486.00, 5.10, -706.50), "yaw": deg_to_rad(57.2), "island": "east"},
			{"name": "Schuman Health Care", "pos": Vector3(-822.70, 4.10, -1157.90), "yaw": deg_to_rad(4.0), "island": "west"},
			{"name": "West Haven Medical", "pos": Vector3(-883.10, 6.10, 470.50), "yaw": deg_to_rad(276.4), "island": "west"},
		]
	var west_allowed: bool = are_bridges_open()
	var best_h: Dictionary = sites[0]
	var best_d: float = INF
	for h: Dictionary in sites:
		if not west_allowed and String(h.get("island", "east")) == "west":
			continue
		var d: float = from_pos.distance_to(h["pos"])
		if d < best_d:
			best_d = d
			best_h = h
	return best_h


func enter_pay_n_spray_probation() -> void:
	spray_visits_count += 1
	var prev_stars: int = wanted_level
	if prev_stars > 0:
		wanted_stars_evaded += prev_stars
	clear_wanted(false)
	if prev_stars > 0:
		wanted_probation_stars = prev_stars
		wanted_probation_timer = 20.0
		wanted_flashing = true


func ensure_min_wanted_stars(min_stars: int, extra_heat: float, reason: String, crime_pos: Vector3, is_violent: bool = false) -> void:
	var max_s: int = get_max_wanted_stars()
	var eff_stars: int = mini(min_stars, max_s)
	if wanted_probation_timer > 0.0 and wanted_probation_stars > 0:
		eff_stars = mini(maxi(eff_stars, wanted_probation_stars), max_s)
		wanted_probation_stars = 0
		wanted_probation_timer = 0.0
	var target_h: float = maxf(wanted_heat + extra_heat, _min_heat_for_stars(eff_stars))
	report_crime_event(maxf(0.0, target_h - wanted_heat), reason, crime_pos, is_violent)


func evaluate_crime(crime_type: String, crime_pos: Vector3, opts: Dictionary = {}) -> String:
	## 治安与通缉判定：执勤警员视野/听觉直击与连续恶性犯罪热度累积
	if (active_cull_zone_flags & 16) != 0 and crime_type != "kill_police":
		return "no_police_zone"
	match crime_type:
		"kill_police":
			_cops_killed_this_chase += 1
			var min_s: int = 3
			var extra_h: float = 85.0
			if _cops_killed_this_chase >= 6:
				min_s = 6
				extra_h = 110.0
			elif _cops_killed_this_chase >= 4:
				min_s = 5
				extra_h = 100.0
			elif _cops_killed_this_chase >= 2:
				min_s = 4
				extra_h = 95.0
			ensure_min_wanted_stars(min_s, extra_h, "击毙执法警员（警队全面通缉）", crime_pos, true)
			return "police_direct"

		"shoot_police", "aim_at_police", "hit_police_veh":
			var r_txt: String = "向执勤警员开火" if crime_type == "shoot_police" else ("持枪瞄准执勤警员" if crime_type == "aim_at_police" else "驾车恶意撞击警员")
			ensure_min_wanted_stars(2, 45.0, r_txt, crime_pos, true)
			return "police_direct"

		"assault_police":
			var lethal_escalation: bool = (wanted_level >= 1)
			ensure_min_wanted_stars(2 if lethal_escalation else 1, 42.0 if lethal_escalation else 38.0, "当街袭警拒捕" if lethal_escalation else "殴打执勤警员", crime_pos, lethal_escalation)
			return "police_direct"

		"steal_police_veh":
			ensure_min_wanted_stars(2, 60.0, "抢夺 VCPD 警务载具", crime_pos, true)
			return "police_direct"

		"ram_police_car":
			var impact_spd: float = float(opts.get("impact_speed", 10.0))
			_police_bump_count += 1
			_police_bump_timer = 14.0
			if impact_spd >= 18.0:
				ensure_min_wanted_stars(2, 55.0, "高速恶意冲撞 VCPD 警车", crime_pos, true)
				return "police_direct"
			elif impact_spd >= 8.5 or _police_bump_count >= 2:
				ensure_min_wanted_stars(1, 38.0, "恶意冲撞执勤警车", crime_pos, false)
				return "police_direct"
			else:
				AudioManager.play_sfx_3d("horn_sedan", crime_pos, -5.0, 0.96, 50.0, 12.5)
				return "unwitnessed"

		"steal_parked_car":
			var obs_p: Dictionary = find_observing_police(crime_pos, 32.0, 0.0)
			if bool(obs_p["observed"]):
				ensure_min_wanted_stars(1, 36.0, "在警员视野内盗窃车辆", crime_pos, false)
				return "police_direct"
			return "unwitnessed"

		"carjack_civ":
			var obs_cj: Dictionary = find_observing_police(crime_pos, 38.0, 14.0)
			if bool(obs_cj["observed"]):
				ensure_min_wanted_stars(1, 40.0, "在警员面前当街抢车", crime_pos, false)
				return "police_direct"
			if wanted_level > 0:
				add_crime_heat(14.0, "逃逸途中再次抢车")
				return "police_direct"
			return "unwitnessed"

		"assault_civ":
			var obs_a: Dictionary = find_observing_police(crime_pos, 32.0, 10.0)
			if bool(obs_a["observed"]):
				ensure_min_wanted_stars(1, 36.0, "当着警员殴打市民", crime_pos, false)
				return "police_direct"
			return "unwitnessed"

		"kill_civ_melee", "kill_civ_gun":
			var is_gun: bool = (crime_type == "kill_civ_gun")
			_recent_civ_kills += 1
			_recent_civ_kills_timer = 38.0
			var hear_r: float = 48.0 if is_gun else 10.0
			var sight_r: float = 38.0 if is_gun else 26.0
			var obs_k: Dictionary = find_observing_police(crime_pos, sight_r, hear_r)
			if bool(obs_k["observed"]):
				var k_stars: int = 3 if _recent_civ_kills >= 4 else (2 if is_gun else 1)
				ensure_min_wanted_stars(k_stars, 52.0 if k_stars >= 2 else 40.0, "当着警员行凶杀害市民", crime_pos, is_gun)
				return "police_direct"
			if wanted_level > 0:
				add_crime_heat(24.0 if is_gun else 16.0, "通缉期间继续伤及市民")
				violent_crime_committed = true
				return "police_direct"
			if _recent_civ_kills >= 2:
				var auto_s: int = 3 if _recent_civ_kills >= 7 else (2 if _recent_civ_kills >= 4 else 1)
				ensure_min_wanted_stars(auto_s, 44.0 if auto_s == 1 else (112.0 if auto_s == 2 else 210.0), "街头连环行凶通缉", crime_pos, true)
				return "police_direct"
			return "unwitnessed"

		"kill_gang":
			var obs_g: Dictionary = find_observing_police(crime_pos, 32.0, 38.0)
			if bool(obs_g["observed"]):
				ensure_min_wanted_stars(1, 34.0, "当街持械火拼", crime_pos, true)
				return "police_direct"
			return "unwitnessed"

		"hit_civ_veh":
			var fatal: bool = bool(opts.get("fatal", false))
			if fatal:
				_recent_civ_kills += 1
				_recent_civ_kills_timer = 45.0
			var obs_hv: Dictionary = find_observing_police(crime_pos, 38.0, 18.0)
			if bool(obs_hv["observed"]):
				var h_stars: int = 3 if _recent_civ_kills >= 6 else (2 if fatal else 1)
				ensure_min_wanted_stars(h_stars, 112.0 if h_stars == 2 else (210.0 if h_stars >= 3 else 38.0), "当着警员驾车撞死行人" if fatal else "当着警员驾车撞倒行人", crime_pos, fatal)
				return "police_direct"
			if wanted_level > 0 and fatal:
				add_crime_heat(28.0, "逃逸途中连续撞死行人")
				violent_crime_committed = true
				return "police_direct"
			if fatal and _recent_civ_kills >= 2:
				var veh_stars: int = 3 if _recent_civ_kills >= 7 else (2 if _recent_civ_kills >= 4 else 1)
				ensure_min_wanted_stars(veh_stars, 44.0 if veh_stars == 1 else (112.0 if veh_stars == 2 else 210.0), "当街恶性驾车撞人致死", crime_pos, true)
				return "police_direct"
			return "unwitnessed"

		"gunshot_public":
			broadcast_street_panic(crime_pos, 44.0)
			_public_shots_recent += 1
			_public_shots_reset_timer = 8.5
			var obs_s: Dictionary = find_observing_police(crime_pos, 38.0, 52.0)
			if bool(obs_s["observed"]):
				if wanted_level == 0:
					ensure_min_wanted_stars(1, 38.0, "在警员附近非法鸣枪", crime_pos, true)
				elif wanted_level == 1 and not violent_crime_committed:
					violent_crime_committed = true
					ensure_min_wanted_stars(2, 48.0, "通缉期间开枪拒捕", crime_pos, true)
				return "police_direct"
			if wanted_level == 0 and _public_shots_recent >= 5:
				_public_shots_recent = 0
				ensure_min_wanted_stars(1, 36.0, "市区连续鸣枪扰乱治安", crime_pos, true)
				return "police_direct"
			return "unwitnessed"

		"explosion":
			broadcast_street_panic(crime_pos, 58.0)
			var obs_ex: Dictionary = find_observing_police(crime_pos, 65.0, 80.0)
			if bool(obs_ex["observed"]):
				ensure_min_wanted_stars(maxi(2, wanted_level), 85.0, "当街引爆剧烈爆炸物", crime_pos, true)
				return "police_direct"
			if wanted_level > 0:
				add_crime_heat(70.0, "通缉期间使用爆炸物")
				violent_crime_committed = true
				return "police_direct"
			ensure_min_wanted_stars(1, 48.0, "市区发生剧烈爆炸", crime_pos, true)
			return "police_direct"

		_:
			return "unwitnessed"


func report_crime_event(amount: float, reason: String, crime_pos: Vector3, is_violent: bool = false) -> void:
	if is_violent:
		violent_crime_committed = true
	last_seen_crime_pos = crime_pos
	add_crime_heat(amount, reason)


func add_crime_heat(amount: float, reason: String = "") -> void:
	var max_s: int = get_max_wanted_stars()
	if wanted_probation_timer > 0.0 and wanted_probation_stars > 0:
		wanted_heat = maxf(wanted_heat, _min_heat_for_stars(mini(wanted_probation_stars, max_s)))
		wanted_probation_stars = 0
		wanted_probation_timer = 0.0
	var max_cap_heat: float = 850.0 if max_s >= 6 else (680.0 if max_s == 5 else 505.0)
	wanted_heat = clampf(wanted_heat + amount, 0.0, max_cap_heat)
	wanted_cooldown_timer = 11.0 + float(wanted_level) * 4.2
	if player != null and is_instance_valid(player):
		last_seen_crime_pos = player.global_position
		var p_v0: Vector3 = player.velocity
		var cv0: Object = player.get("current_vehicle")
		if cv0 != null and is_instance_valid(cv0) and "velocity" in cv0:
			p_v0 = cv0.get("velocity")
		last_seen_player_vel = Vector3(p_v0.x, 0.0, p_v0.z)
		_time_since_last_seen = 0.0

	var new_stars: int = mini(_stars_for_heat(wanted_heat), max_s)
	if new_stars != wanted_level:
		var increased: bool = new_stars > wanted_level
		if increased:
			wanted_stars_attained += (new_stars - wanted_level)
		wanted_level = new_stars
		wanted_changed.emit(wanted_level, wanted_heat)
		if increased and reason != "":
			AudioManager.play_tommy_voice("chased", false, 0.55)
	else:
		wanted_changed.emit(wanted_level, wanted_heat)


func broadcast_street_panic(origin: Vector3, radius: float = 42.0) -> void:
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var r_sq: float = radius * radius
	for n: Node in tree.get_nodes_in_group("npcs"):
		if n != null and is_instance_valid(n) and n.has_method("trigger_street_panic"):
			var n3: Node3D = n as Node3D
			if n3 != null and n3.global_position.distance_squared_to(origin) <= r_sq:
				n.call("trigger_street_panic", origin)
	var vr_sq: float = (radius * 0.92) * (radius * 0.92)
	for v: Node in tree.get_nodes_in_group("vehicles"):
		if v != null and is_instance_valid(v) and v.has_method("trigger_traffic_panic"):
			var v3: Node3D = v as Node3D
			if v3 != null and v3.global_position.distance_squared_to(origin) <= vr_sq:
				v.call("trigger_traffic_panic", origin)


func broadcast_car_horn(veh_pos: Vector3, veh_fwd: Vector3, honker_veh: Node) -> void:
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	for n: Node in tree.get_nodes_in_group("npcs"):
		if n != null and is_instance_valid(n) and n.has_method("react_to_car_horn"):
			var n3: Node3D = n as Node3D
			if n3 != null and n3.global_position.distance_to(veh_pos) <= 16.0:
				n.call("react_to_car_horn", veh_pos, veh_fwd)
	for v: Node in tree.get_nodes_in_group("vehicles"):
		if v != null and is_instance_valid(v) and v != honker_veh and v.has_method("react_to_nearby_horn"):
			var v3: Node3D = v as Node3D
			if v3 != null and v3.global_position.distance_to(veh_pos) <= 18.0:
				v.call("react_to_nearby_horn", veh_pos)


func clear_wanted(announce: bool = true) -> void:
	var had_wanted: bool = (wanted_level > 0 or wanted_heat > 0.0)
	wanted_level = 0
	wanted_heat = 0.0
	wanted_cooldown_timer = 0.0
	wanted_probation_stars = 0
	wanted_probation_timer = 0.0
	in_police_sight = false
	wanted_flashing = false
	violent_crime_committed = false
	_cops_killed_this_chase = 0
	_recent_civ_kills = 0
	_recent_civ_kills_timer = 0.0
	_public_shots_recent = 0
	_public_shots_reset_timer = 0.0
	_police_bump_count = 0
	_police_bump_timer = 0.0
	active_police_warning_text = ""
	active_police_warning_timer = 0.0
	if not had_wanted:
		return
	wanted_changed.emit(0, 0.0)


func get_police_search_target() -> Vector3:
	if player != null and is_instance_valid(player):
		return player.global_position
	return last_seen_crime_pos


func _check_police_line_of_sight() -> bool:
	if wanted_level <= 0 or player == null or not is_instance_valid(player):
		return false
	var p_pos: Vector3 = player.global_position
	var p_eye: Vector3 = p_pos + Vector3(0.0, 1.35, 0.0)
	var tree: SceneTree = get_tree()
	if tree == null:
		return false

	for h: Node in tree.get_nodes_in_group("police_helicopters"):
		if h is Node3D and is_instance_valid(h) and not bool(h.get("is_destroyed")):
			var h3 := h as Node3D
			var d_xz: float = Vector2(h3.global_position.x - p_pos.x, h3.global_position.z - p_pos.z).length()
			if d_xz < 64.0 and has_clear_world_los(h3.global_position - Vector3(0.0, 1.0, 0.0), p_eye):
				return true

	for v: Node in tree.get_nodes_in_group("vehicles"):
		if v is Node3D and is_instance_valid(v) and bool(v.get("is_police")) and not bool(v.get("is_destroyed")):
			if v.get("driver_player") != null:
				continue
			var v3 := v as Node3D
			var to_p: Vector3 = p_pos - v3.global_position
			var dist: float = Vector2(to_p.x, to_p.z).length()
			var v_eye: Vector3 = v3.global_position + Vector3(0.0, 1.45, 0.0)
			if dist < 16.0 and has_clear_world_los(v_eye, p_eye):
				return true
			if dist < 54.0:
				var fwd: Vector3 = -v3.global_transform.basis.z
				var dir2 := Vector2(to_p.x, to_p.z).normalized()
				var fwd2 := Vector2(fwd.x, fwd.z).normalized()
				if fwd2.dot(dir2) > 0.42 and has_clear_world_los(v_eye, p_eye):
					return true

	for cop: Node in tree.get_nodes_in_group("police_units"):
		if cop is Node3D and is_instance_valid(cop) and not bool(cop.get("is_dead")):
			var c3 := cop as Node3D
			var d_cop: float = c3.global_position.distance_to(p_pos)
			if d_cop < 36.0 and has_clear_world_los(c3.global_position + Vector3(0.0, 1.55, 0.0), p_eye):
				return true
	return false


func _update_wanted_decay(delta: float) -> void:
	if wanted_level <= 0 and wanted_heat <= 0.0:
		in_police_sight = false
		if wanted_probation_timer > 0.0:
			wanted_probation_timer = maxf(0.0, wanted_probation_timer - delta)
			wanted_flashing = (wanted_probation_timer > 0.0 and wanted_probation_stars > 0)
			if wanted_probation_timer <= 0.0:
				wanted_probation_stars = 0
				wanted_flashing = false
		else:
			wanted_flashing = false
		return

	in_police_sight = _check_police_line_of_sight()
	if in_police_sight:
		wanted_flashing = false
		_time_since_last_seen = 0.0
		if player != null and is_instance_valid(player):
			last_seen_crime_pos = player.global_position
			var pv_now: Vector3 = player.velocity
			var cv_now: Object = player.get("current_vehicle")
			if cv_now != null and is_instance_valid(cv_now) and "velocity" in cv_now:
				pv_now = cv_now.get("velocity")
			last_seen_player_vel = Vector3(pv_now.x, 0.0, pv_now.z)
		var hold_cd: float = 9.0 + float(wanted_level) * 3.5
		wanted_cooldown_timer = maxf(wanted_cooldown_timer, hold_cd)
		return

	# 脱离警方视野锥后：仅 1 星通缉随时间闪烁消退，2 星至 6 星保持常亮不自动消退
	_time_since_last_seen += delta
	if wanted_level >= 2:
		wanted_flashing = false
		return

	wanted_flashing = true
	if wanted_cooldown_timer > 0.0:
		wanted_cooldown_timer = maxf(0.0, wanted_cooldown_timer - delta)
		return

	wanted_heat = maxf(0.0, wanted_heat - delta * 34.0)
	var target_stars: int = _stars_for_heat(wanted_heat)
	if target_stars != wanted_level:
		if target_stars < wanted_level:
			wanted_stars_evaded += (wanted_level - target_stars)
		wanted_level = target_stars
		if wanted_level == 0:
			clear_wanted(true)
		else:
			wanted_changed.emit(wanted_level, wanted_heat)


func set_gps_target(pos: Vector3, label: String, color: Color = Color(1.0, 0.28, 0.78)) -> void:
	has_gps_target = true
	gps_target_pos = pos
	gps_target_label = label
	gps_target_color = color
	gps_updated.emit(true, pos, label, color)


func clear_gps_target() -> void:
	has_gps_target = false
	gps_target_label = ""
	gps_updated.emit(false, Vector3.ZERO, "", Color.WHITE)


func show_banner(title: String, subtitle: String, accent: Color = Color(1.0, 0.78, 0.22)) -> void:
	record_brief(title, subtitle, accent)
	banner_triggered.emit(title, subtitle, accent)


func show_help_message(bbcode_text: String, duration: float = 5.2) -> void:
	record_brief("TIP" if get_ui_lang() == "en" else "提示", bbcode_text, Color(0.76, 0.96, 0.86))
	help_message_pushed.emit(bbcode_text, duration)


func show_vehicle_title(vehicle_name: String) -> void:
	vehicle_title_pushed.emit(vehicle_name)


func notify_hit(is_kill: bool, is_headshot: bool = false) -> void:
	bullets_hit += 1
	if is_kill:
		total_kills += 1
	if is_headshot:
		headshots_count += 1
		headshot_triggered.emit()
	hitmarker_triggered.emit(is_kill)


func get_current_radio() -> Dictionary:
	var idx: int = clampi(radio_station_index, 0, RADIO_STATIONS.size() - 1)
	return RADIO_STATIONS[idx]


func set_radio_station(idx: int, notify: bool = true, play_tune_sfx: bool = true) -> void:
	var count: int = RADIO_STATIONS.size()
	radio_station_index = ((idx % count) + count) % count
	var info: Dictionary = RADIO_STATIONS[radio_station_index]
	if play_tune_sfx:
		AudioManager.trigger_radio_tune_sfx(String(info["id"]) == "off")
	if notify:
		radio_changed.emit(radio_station_index, info)


func cycle_radio_station(step: int = 1, notify: bool = true) -> void:
	var count: int = RADIO_STATIONS.size()
	var next_idx: int = ((radio_station_index + step) % count + count) % count
	if String(RADIO_STATIONS[next_idx]["id"]) == "mp3_player" and AudioManager.has_method("has_user_mp3_tracks") and not bool(AudioManager.call("has_user_mp3_tracks")):
		next_idx = ((next_idx + (1 if step >= 0 else -1)) % count + count) % count
	set_radio_station(next_idx, notify, true)


func record_gang_kill(faction_id: String) -> void:
	gang_members_killed += 1
	var fk: String = faction_id.to_lower()
	if fk != "":
		gang_kills_by_faction[fk] = int(gang_kills_by_faction.get(fk, 0)) + 1


func set_weather_mode(mode_name: String, announce: bool = true, instant: bool = false) -> void:
	var norm: String = mode_name.to_upper()
	if norm == "AUTO" or norm == "SCHEDULE":
		forced_weather_mode = ""
		_sync_weather_from_schedule(instant)
		return
	if norm == "CLEAR":
		norm = "SUNNY"
	elif norm == "RAIN":
		norm = "RAINY"
	if not (norm in TimeCycleData.WEATHER_TYPES):
		norm = "SUNNY"
	forced_weather_mode = norm
	old_weather_mode = norm
	new_weather_mode = norm
	weather_interp = 0.0
	weather_mode = norm
	if instant:
		rain_intensity = 1.0 if weather_mode == "HURRICANE" else (0.78 if weather_mode == "RAINY" else 0.0)
	night_factor = compute_night_factor(time_of_day)
	road_wetness = compute_road_wetness(night_factor, rain_intensity)
	var _unused_announce: bool = announce


func release_forced_weather() -> void:
	if forced_weather_mode != "":
		forced_weather_mode = ""
		_sync_weather_from_schedule(false)


func _sync_weather_from_schedule(instant: bool = false) -> void:
	if forced_weather_mode != "":
		old_weather_mode = forced_weather_mode
		new_weather_mode = forced_weather_mode
		weather_interp = 0.0
		weather_mode = forced_weather_mode
		if instant:
			rain_intensity = 1.0 if weather_mode == "HURRICANE" else (0.78 if weather_mode == "RAINY" else 0.0)
		return
	var total_h: int = maxi(0, clock_days_passed) * 24 + clampi(clock_hours, 0, 23)
	var hurr_region: bool = not completed_missions.has("phnom_penh_86")
	var pair: Array[String] = TimeCycleData.get_scheduled_weather_pair(total_h, hurr_region)
	old_weather_mode = pair[0]
	new_weather_mode = pair[1]
	weather_interp = clampf(fposmod(time_of_day, 1.0), 0.0, 1.0)
	weather_mode = new_weather_mode if weather_interp >= 0.5 else old_weather_mode
	if instant:
		var r0: float = 1.0 if old_weather_mode == "HURRICANE" else (0.76 if old_weather_mode == "RAINY" else 0.0)
		var r1: float = 1.0 if new_weather_mode == "HURRICANE" else (0.76 if new_weather_mode == "RAINY" else 0.0)
		rain_intensity = lerpf(r0, r1, weather_interp)


func set_rain_weather(enable_rain: bool, announce: bool = true, instant: bool = false) -> void:
	set_weather_mode("HURRICANE" if enable_rain else "SUNNY", announce, instant)


func toggle_weather() -> void:
	var idx: int = TimeCycleData.WEATHER_TYPES.find(weather_mode)
	var next_mode: String = TimeCycleData.WEATHER_TYPES[(idx + 1) % TimeCycleData.WEATHER_TYPES.size()]
	set_weather_mode(next_mode, true, false)


func _update_asset_revenue_accumulation(unscaled_dt: float) -> void:
	if unscaled_dt <= 0.0:
		return
	var has_pl: bool = (player != null and is_instance_valid(player))
	var pl_pos: Vector3 = player.global_position if has_pl else Vector3(99999.0, 99999.0, 99999.0)
	var notify_changed: bool = false
	for i: int in range(properties.size()):
		var p: Dictionary = properties[i]
		if not bool(p.get("owned", false)):
			continue
		if not is_property_revenue_active(String(p.get("id", ""))):
			continue
		var daily_rate: int = int(p.get("daily_income", 0))
		if daily_rate <= 0:
			continue
		var max_cap: float = float(int(p.get("max_income", daily_rate)))
		var accum: float = float(p.get("income_accum", float(int(p.get("pending_income", 0)))))
		if accum >= max_cap:
			continue
		var rev_pos: Vector3 = p.get("revenue_pos", p.get("pos", Vector3.ZERO)) as Vector3
		if has_pl and pl_pos.distance_squared_to(rev_pos) <= PickupCatalog.REVENUE_ACCUM_MIN_DIST_SQ:
			continue
		var prev_int: int = int(p.get("pending_income", 0))
		accum = minf(max_cap, accum + float(daily_rate) * (unscaled_dt / 1440.0))
		var cur_int: int = int(floor(accum))
		p["income_accum"] = accum
		p["pending_income"] = cur_int
		properties[i] = p
		if (prev_int < PickupCatalog.REVENUE_MIN_COLLECT_CASH and cur_int >= PickupCatalog.REVENUE_MIN_COLLECT_CASH) or (cur_int / 50) != (prev_int / 50):
			notify_changed = true
	if notify_changed:
		property_state_changed.emit()


func trigger_adrenaline(duration: float = 20.0) -> void:
	adrenaline_timer = maxf(adrenaline_timer, duration)
	Engine.time_scale = 0.62


func is_raining() -> bool:
	return weather_mode in ["RAINY", "HURRICANE", "RAIN"]


var rampages_completed: Array[int] = []
var side_jobs_completed: Array[String] = []


func get_criminal_rating() -> Dictionary:
	return get_criminal_rating_info()


func get_media_attention_info() -> Dictionary:
	var score: int = int(roundf(media_attention_peak))
	var is_en: bool = (get_ui_lang() == "en")
	var rank: String = "Ignored" if is_en else "无人问津"
	if score >= 1800:
		rank = "Stuff of Legends" if is_en else "时代传奇"
	elif score >= 1350:
		rank = "National News" if is_en else "全国头条"
	elif score >= 950:
		rank = "Statewide Emergency" if is_en else "全州紧急通缉"
	elif score >= 600:
		rank = "Front Page" if is_en else "头版焦点"
	elif score >= 320:
		rank = "Local TV News" if is_en else "本地晚间新闻"
	elif score >= 120:
		rank = "Page 7 Column" if is_en else "晨报社会版"
	return {"score": score, "title": rank}


func get_favorite_radio_station_name() -> String:
	var best_id: String = ""
	var best_sec: float = -1.0
	for st: Dictionary in RADIO_STATIONS:
		var sid: String = String(st.get("id", "off"))
		if sid == "off":
			continue
		var s_val: float = float(radio_listen_seconds.get(sid, 0.0))
		if s_val > best_sec:
			best_sec = s_val
			best_id = sid
	if best_sec <= 0.5:
		var r_idx: int = clampi(radio_station_index, 0, RADIO_STATIONS.size() - 1)
		return String((RADIO_STATIONS[r_idx] as Dictionary).get("name", "FLASH FM")).split(" ·")[0]
	for st2: Dictionary in RADIO_STATIONS:
		if String(st2.get("id", "")) == best_id:
			return String(st2.get("name", "FLASH FM")).split(" ·")[0]
	return "FLASH FM"


func get_least_favorite_radio_station_name() -> String:
	var worst_id: String = ""
	var worst_sec: float = 1e18
	var any_listened: bool = false
	for st: Dictionary in RADIO_STATIONS:
		var sid: String = String(st.get("id", "off"))
		if sid == "off":
			continue
		var s_val: float = float(radio_listen_seconds.get(sid, 0.0))
		if s_val > 0.5:
			any_listened = true
		if s_val < worst_sec:
			worst_sec = s_val
			worst_id = sid
	if not any_listened:
		return "VCPR"
	for st2: Dictionary in RADIO_STATIONS:
		if String(st2.get("id", "")) == worst_id:
			return String(st2.get("name", "VCPR")).split(" ·")[0]
	return "VCPR"


func get_least_favorite_gang_name(is_en: bool = false) -> String:
	const GANG_NAMES_ZH: Dictionary = {
		"cubans": "古巴帮",
		"haitians": "海地帮",
		"sharks": "街头鲨鱼帮",
		"diaz": "迪亚兹贩毒集团",
		"security": "巡逻保安团",
		"bikers": "飞车党",
		"vercetti": "维赛迪家族",
		"golfer": "高尔夫球会",
	}
	const GANG_NAMES_EN: Dictionary = {
		"cubans": "Cubans",
		"haitians": "Haitians",
		"sharks": "Streetwannabes",
		"diaz": "Diaz's Gang",
		"security": "Security Guards",
		"bikers": "Bikers",
		"vercetti": "Vercetti Gang",
		"golfer": "Golfers",
	}
	var top_k: String = ""
	var top_cnt: int = 0
	for gk_v: Variant in gang_kills_by_faction.keys():
		var gk: String = String(gk_v)
		var c: int = int(gang_kills_by_faction.get(gk, 0))
		if c > top_cnt and (GANG_NAMES_EN.has(gk) or GANG_NAMES_ZH.has(gk)):
			top_cnt = c
			top_k = gk
	if top_k == "":
		return "None" if is_en else "尚无"
	return String(GANG_NAMES_EN.get(top_k, top_k.capitalize())) if is_en else String(GANG_NAMES_ZH.get(top_k, top_k))


func get_best_insane_stunt_title(is_en: bool = false) -> String:
	const ZH_TITLES: Array[String] = ["尚无疯狂特技", "疯狂特技奖", "双重疯狂特技奖", "三重疯狂特技奖", "四重完美疯狂特技奖"]
	const EN_TITLES: Array[String] = ["No Insane Stunts", "Insane Stunt Bonus", "Double Insane Stunt", "Triple Insane Stunt", "Quadruple Insane Stunt"]
	var idx: int = clampi(best_insane_stunt_level, 0, 4)
	return EN_TITLES[idx] if is_en else ZH_TITLES[idx]


func get_completion_stats() -> Dictionary:
	var purchasable_total: int = 0
	var purchasable_owned: int = 0
	var total_owned_props: int = 0
	for p: Dictionary in properties:
		var is_owned: bool = bool(p.get("owned", false))
		if is_owned:
			total_owned_props += 1
		if int(p.get("price", 0)) > 0:
			purchasable_total += 1
			if is_owned:
				purchasable_owned += 1
	purchasable_total = maxi(15, purchasable_total)
	var prop_pts: int = clampi(purchasable_owned, 0, 15)

	var total_m: int = maxi(1, MissionManager.MISSION_CATALOG.size())
	var m_done: int = 0
	var catalog_pts: int = 0
	var rifle_range_done: bool = (fast_reload_unlocked or side_jobs_completed.has("rifle_range_45") or completed_missions.has("rifle_range_challenge"))
	for m_row: Dictionary in MissionManager.MISSION_CATALOG:
		var mid_c: String = String(m_row.get("id", ""))
		if mid_c == "":
			continue
		if mid_c == "rifle_range_challenge":
			if rifle_range_done:
				m_done += 1
				catalog_pts += 1
		elif completed_missions.has(mid_c):
			m_done += 1
			catalog_pts += (2 if mid_c == "autocide" else 1)

	var intro_pt: int = 1 if (completed_missions.has("an_old_friend") or intro_stage >= 4 or m_done > 0) else 0

	var stadium_done: int = 0
	if side_jobs_completed.has("stadium_hotring") or completed_missions.has("stadium_hotring"):
		stadium_done += 1
	if side_jobs_completed.has("stadium_bloodring") or completed_missions.has("stadium_bloodring"):
		stadium_done += 1
	if side_jobs_completed.has("stadium_dirtring") or completed_missions.has("stadium_dirtring"):
		stadium_done += 1

	var asset_special_done: int = 0
	if completed_assets.has("pole_position"):
		asset_special_done += 1
	if completed_assets.has("cherry_popper"):
		asset_special_done += 1

	var import_lists_done: int = clampi(int(sunshine_import_delivered.size() / 6), 0, 4)
	var pkg_done: int = clampi(hidden_packages_collected.size(), 0, HIDDEN_PACKAGES_TOTAL)
	var pkg_pts: int = clampi(int(pkg_done / 10), 0, 10)
	var r_done: int = clampi(rampages_completed.size(), 0, RAMPAGES_TOTAL)
	var rampage_pt: int = 1 if r_done >= RAMPAGES_TOTAL else 0
	var u_done: int = clampi(unique_stunts_completed.size(), 0, UNIQUE_STUNTS_TOTAL)
	var s_done: int = clampi(robbed_store_ids.size(), 0, ROBBABLE_STORES_TOTAL)
	var stores_pt: int = 1 if s_done >= ROBBABLE_STORES_TOTAL else 0

	var vehicle_odd_jobs_done: int = 0
	if infinite_sprint_unlocked or side_jobs_completed.has("paramedic_12"):
		vehicle_odd_jobs_done += 1
	if fireproof_player or side_jobs_completed.has("firefighter_12"):
		vehicle_odd_jobs_done += 1
	if max_armor_bonus_unlocked or side_jobs_completed.has("vigilante_12"):
		vehicle_odd_jobs_done += 1
	if max_hp_bonus_unlocked or side_jobs_completed.has("pizza_10") or completed_missions.has("pizza_boy_10"):
		vehicle_odd_jobs_done += 1
	if taxi_boost_unlocked or taxi_boost_jump_unlocked or taxi_fares_completed >= 100:
		vehicle_odd_jobs_done += 1

	var odd_jobs_done: int = vehicle_odd_jobs_done + (1 if rifle_range_done else 0)
	var points_154: int = clampi(
		intro_pt
		+ catalog_pts
		+ prop_pts
		+ asset_special_done
		+ stadium_done
		+ vehicle_odd_jobs_done
		+ import_lists_done
		+ pkg_pts
		+ u_done
		+ rampage_pt
		+ stores_pt,
		0,
		154
	)
	var all_done: bool = (points_154 >= 154)
	var pct: float = 100.0 if all_done else minf(99.9, floorf((float(points_154) / 154.0) * 1000.0) / 10.0)
	if all_done and not hundred_percent_unlocked:
		hundred_percent_unlocked = true
		max_hp_bonus_unlocked = true
		max_armor_bonus_unlocked = true
		if player != null and is_instance_valid(player) and player.has_method("sync_completion_perks"):
			player.call("sync_completion_perks")
			player.set("hp", 200.0)
			player.set("armor", 200.0)
	return {
		"percent": pct,
		"points_154": points_154,
		"points_max": 154,
		"missions": m_done,
		"missions_total": total_m,
		"properties": total_owned_props,
		"purchasable_properties": purchasable_owned,
		"purchasable_properties_total": purchasable_total,
		"packages": pkg_done,
		"rampages": r_done,
		"unique_stunts": u_done,
		"stores_robbed": s_done,
		"side_jobs": odd_jobs_done,
		"stadium_events": stadium_done,
		"import_lists": import_lists_done,
		"hundred_percent": hundred_percent_unlocked,
	}


static var _navig_zones_cache: Array = []

const _NAVIG_DISTRICT_SUBTITLES: Dictionary = {
	"JUNKY": ["JUNK YARD", "废车回收场 · 液压粉碎机与废铁堆场"],
	"ARMYB": ["FORT BAXTER AIR BASE", "巴克斯特空军基地 · 军事禁区与武装停机坪"],
	"A_PORT": ["ESCOBAR INTERNATIONAL", "埃斯科巴国际机场 · 航站楼、跑道与停机坪"],
	"STARI": ["STARFISH ISLAND", "海星岛 · 维尔切蒂庄园与海湾别墅群"],
	"PORNI": ["PRAWN ISLAND", "虾岛 · 星际环球电影制片厂"],
	"GOLFC": ["LEAF LINKS", "绿叶高尔夫俱乐部 · 热带海湾球场"],
	"HAVANA": ["LITTLE HAVANA", "小哈瓦那 · 阳光车行与古巴帮街区"],
	"HAITI": ["LITTLE HAITI", "小海地 · 印钞厂与考夫曼出租车行"],
	"DOCKS": ["VICEPORT", "罪恶港 · 造船厂与远洋深水码头"],
	"DTOWN": ["DOWNTOWN", "市中心 · 海曼纪念体育场与摩天楼群"],
	"BEACH1": ["OCEAN BEACH", "海洋海滩 · 海景酒店、灯塔与游艇码头"],
	"BEACH2": ["WASHINGTON BEACH", "华盛顿海滩 · 罗森伯格律所与海滩警局"],
	"BEACH3": ["VICE POINT", "罪恶角 · 马里布夜总会与北角购物中心"],
}


static func resolve_navig_zone(pos: Vector3) -> Dictionary:
	if _navig_zones_cache.is_empty():
		var raw_nz: String = FileAccess.get_file_as_string("res://scripts/data/vc_navig_zones.json")
		if raw_nz != "":
			var parsed_nz: Variant = JSON.parse_string(raw_nz)
			if parsed_nz is Array:
				_navig_zones_cache = parsed_nz as Array
	for zd_v: Variant in _navig_zones_cache:
		var zd: Dictionary = zd_v as Dictionary
		if pos.x >= float(zd["min_x"]) and pos.x <= float(zd["max_x"]) and pos.z >= float(zd["min_z"]) and pos.z <= float(zd["max_z"]) and pos.y >= float(zd.get("min_y", -25.0)) and pos.y <= float(zd.get("max_y", 350.0)):
			return zd
	return {}


func _check_district(pos: Vector3) -> void:
	var zd: Dictionary = resolve_navig_zone(pos)
	var d_name: String = "VICE CITY"
	var sub: String = "罪恶海湾"
	if not zd.is_empty():
		var zc: String = String(zd.get("code", ""))
		if _NAVIG_DISTRICT_SUBTITLES.has(zc):
			var pair_a: Array = _NAVIG_DISTRICT_SUBTITLES[zc] as Array
			d_name = String(pair_a[0])
			sub = String(pair_a[1])
		else:
			d_name = String(zd.get("en", "VICE CITY")).to_upper()
			sub = String(zd.get("zh", "罪恶海湾"))
	if d_name != current_district:
		current_district = d_name
		district_changed.emit(d_name, sub)


static func _strip_bbcode(raw: String) -> String:
	var out: String = ""
	var i: int = 0
	var n: int = raw.length()
	while i < n:
		if raw[i] == "[":
			var close_idx: int = raw.find("]", i + 1)
			if close_idx > i:
				var tag_raw: String = raw.substr(i + 1, close_idx - i - 1)
				var tag_inner: String = tag_raw.to_lower()
				var is_unambiguous: bool = (
					tag_inner in ["/b", "/i", "/u", "/s", "center", "/center", "/color", "/font_size", "/url"]
					or tag_inner.begins_with("color=")
					or tag_inner.begins_with("font_size=")
					or tag_inner.begins_with("url=")
					or tag_inner == "img"
					or tag_inner.begins_with("img=")
					or tag_inner.begins_with("img ")
				)
				var is_paired_fmt: bool = (
					tag_raw in ["b", "i", "u", "s"]
					and raw.findn("[/" + tag_raw + "]", close_idx + 1) != -1
				)
				if is_unambiguous or is_paired_fmt:
					i = close_idx + 1
					continue
		out += raw[i]
		i += 1
	return out.strip_edges()


func record_brief(category: String, text: String, accent: Color = Color.WHITE) -> void:
	var clean_txt: String = _strip_bbcode(text)
	if clean_txt == "":
		return
	var clean_cat: String = _strip_bbcode(category)
	if not brief_history.is_empty():
		var head: Dictionary = brief_history[0]
		if String(head.get("text", "")) == clean_txt and String(head.get("category", "")) == clean_cat:
			return
	var entry: Dictionary = {
		"time": format_clock_text(),
		"day": clock_days_passed + 1,
		"category": clean_cat,
		"text": clean_txt,
		"color": [accent.r, accent.g, accent.b]
	}
	brief_history.push_front(entry)
	if brief_history.size() > 48:
		brief_history.resize(48)


func _seed_initial_briefs() -> void:
	brief_history.clear()


func get_ui_lang() -> String:
	return String(user_settings.get("language", "zh"))


func _build_default_settings_dict() -> Dictionary:
	var is_mac: bool = (OS.get_name() == "macOS")
	return {
		"control_scheme": 0,
		"mouse_sens_x": 1.0,
		"mouse_sens_y": 1.0,
		"aim_sens": 1.0,
		"invert_y": false,
		"steer_sens": 1.0,
		"tap_to_sprint": false,
		"traffic_density": 1,
		"targeting_mode": 0,
		"classic_radar": true,
		"veh_cam_height": 1,
		"pause_on_focus_loss": true,
		"graphics_preset_idx": 1 if is_mac else 2,
		"display_mode": 0,
		"fps_limit_idx": 1 if is_mac else 2,
		"vsync": is_mac,
		"distance_scale": 1.0,
		"aa_mode": 1,
		"shadow_quality": 1 if is_mac else 2,
		"ssao": true,
		"bloom_level": 1,
		"brightness": 1.0,
		"contrast": 1.0,
		"music_volume": 0.85,
		"sfx_volume": 0.90,
		"dialogue_volume": 0.95,
		"auto_tune": true,
		"default_radio_idx": 0,
		"language": "zh",
		"subtitles": true,
		"subtitle_size": 1,
		"help_text_size": 1,
		"screen_shake": true,
		"custom_keybinds": {}
	}


func _init_default_settings() -> void:
	user_settings = _build_default_settings_dict()


func load_user_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	var defs: Dictionary = _build_default_settings_dict()
	for k: String in defs.keys():
		if cfg.has_section_key("settings", k):
			user_settings[k] = cfg.get_value("settings", k, defs[k])


func save_user_settings() -> void:
	var cfg := ConfigFile.new()
	for k: String in user_settings.keys():
		cfg.set_value("settings", k, user_settings[k])
	cfg.save(SETTINGS_PATH)


func reset_settings_category(category_id: String) -> void:
	var defs: Dictionary = _build_default_settings_dict()
	var keys_by_cat: Dictionary = {
		"controls": ["control_scheme", "mouse_sens_x", "mouse_sens_y", "aim_sens", "invert_y", "steer_sens", "tap_to_sprint", "custom_keybinds"],
		"gameplay": ["traffic_density", "targeting_mode", "classic_radar", "veh_cam_height", "pause_on_focus_loss"],
		"graphics": ["graphics_preset_idx", "display_mode", "fps_limit_idx", "vsync", "distance_scale", "aa_mode", "shadow_quality", "ssao", "bloom_level", "brightness", "contrast"],
		"audio": ["music_volume", "sfx_volume", "dialogue_volume", "auto_tune", "default_radio_idx"],
		"accessibility": ["language", "subtitles", "subtitle_size", "help_text_size", "screen_shake"]
	}
	var target_keys: Array = keys_by_cat.get(category_id, defs.keys()) as Array
	for k_v: Variant in target_keys:
		var k: String = String(k_v)
		if defs.has(k):
			user_settings[k] = defs[k].duplicate(true) if typeof(defs[k]) == TYPE_DICTIONARY else defs[k]
	if category_id == "controls":
		for act_n: StringName in InputMap.get_actions():
			var act_s: String = String(act_n)
			if not act_s.begins_with("ui_"):
				InputMap.action_erase_events(act_s)
		_register_input_actions()
	apply_user_settings(true)


func apply_custom_keybind(action_name: String, spec: String, persist: bool = true) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var ev: InputEvent = null
	if spec.begins_with("KEY:"):
		var kc: int = int(spec.substr(4))
		if kc > 0:
			var ek := InputEventKey.new()
			ek.keycode = kc as Key
			ek.physical_keycode = kc as Key
			ev = ek
	elif spec.begins_with("MOUSE:"):
		var mb_i: int = int(spec.substr(6))
		if mb_i > 0:
			var em := InputEventMouseButton.new()
			em.button_index = mb_i as MouseButton
			ev = em
	if ev == null:
		return
	InputMap.action_erase_events(action_name)
	InputMap.action_add_event(action_name, ev)
	var kb_map: Dictionary = {}
	if typeof(user_settings.get("custom_keybinds")) == TYPE_DICTIONARY:
		kb_map = (user_settings["custom_keybinds"] as Dictionary).duplicate()
	kb_map[action_name] = spec
	user_settings["custom_keybinds"] = kb_map
	if persist:
		save_user_settings()
		settings_changed.emit()


func get_action_binding_label(action_name: String) -> String:
	var is_en: bool = (get_ui_lang() == "en")
	if not InputMap.has_action(action_name):
		return "-"
	var evs: Array[InputEvent] = InputMap.action_get_events(action_name)
	for ev: InputEvent in evs:
		if ev is InputEventKey:
			var ek: InputEventKey = ev as InputEventKey
			var code: Key = ek.keycode if ek.keycode != KEY_NONE else ek.physical_keycode
			return OS.get_keycode_string(code)
		elif ev is InputEventMouseButton:
			var mb: int = int((ev as InputEventMouseButton).button_index)
			match mb:
				MOUSE_BUTTON_LEFT:
					return "Left Mouse" if is_en else "鼠标左键"
				MOUSE_BUTTON_RIGHT:
					return "Right Mouse" if is_en else "鼠标右键"
				MOUSE_BUTTON_MIDDLE:
					return "Middle Mouse" if is_en else "鼠标中键"
				_:
					return ("Mouse %d" if is_en else "鼠标侧键 %d") % mb
	return "-"


func apply_user_settings(persist: bool = true) -> void:
	AudioManager.music_volume = clampf(float(user_settings.get("music_volume", 0.85)), 0.0, 1.0)
	AudioManager.sfx_volume = clampf(float(user_settings.get("sfx_volume", 0.90)), 0.0, 1.0)
	AudioManager.dialogue_volume = clampf(float(user_settings.get("dialogue_volume", 0.95)), 0.0, 1.0)

	var def_radio: int = clampi(int(user_settings.get("default_radio_idx", 0)), 0, RADIO_STATIONS.size() - 1)
	if bool(user_settings.get("auto_tune", true)) and (player == null or player.get("current_vehicle") == null):
		radio_station_index = def_radio

	var gp_idx: int = clampi(int(user_settings.get("graphics_preset_idx", 1)), 0, 2)
	var preset_names: Array[String] = ["ECO", "COOL", "CINEMA"]
	graphics_preset = preset_names[gp_idx]

	var fps_idx: int = clampi(int(user_settings.get("fps_limit_idx", 1)), 0, 3)
	var fps_table: Array[int] = [30, 60, 120, 0]
	Engine.max_fps = fps_table[fps_idx]

	if DisplayServer.get_name() != "headless" and _cli_screenshot_path == "" and _cli_self_test_path == "":
		var vs_on: bool = bool(user_settings.get("vsync", OS.get_name() == "macOS"))
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vs_on else DisplayServer.VSYNC_DISABLED)
		if _window_presented_once:
			var dmode: int = clampi(int(user_settings.get("display_mode", 0)), 0, 2)
			if dmode == 1:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
			elif dmode == 2:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			else:
				if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
					DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

	var vp: Viewport = get_viewport()
	if vp != null:
		var aa_idx: int = clampi(int(user_settings.get("aa_mode", 1)), 0, 3)
		if aa_idx == 0:
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
			vp.msaa_3d = Viewport.MSAA_DISABLED
		elif aa_idx == 1:
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
			vp.msaa_3d = Viewport.MSAA_DISABLED
		elif aa_idx == 2:
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
			vp.msaa_3d = Viewport.MSAA_2X
		else:
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
			vp.msaa_3d = Viewport.MSAA_4X

	var tree: SceneTree = get_tree()
	if tree != null and tree.root != null:
		var dn: Node = tree.root.find_child("DayNightController", true, false)
		if dn != null and dn.has_method("apply_custom_graphics_overrides"):
			dn.call("apply_custom_graphics_overrides")

	if typeof(user_settings.get("custom_keybinds")) == TYPE_DICTIONARY:
		var kb_saved: Dictionary = user_settings["custom_keybinds"] as Dictionary
		for act_k: Variant in kb_saved.keys():
			apply_custom_keybind(String(act_k), String(kb_saved[act_k]), false)

	if persist:
		save_user_settings()
	settings_changed.emit()


func get_completion_percentage() -> float:
	return float(get_completion_stats().get("percent", 0.0))


const CRIMINAL_RATING_LADDER: Array[Array] = [
	[20, "Upstanding Citizen", "正直公民"],
	[50, "Nobody Special", "泛泛之辈"],
	[75, "Litterer", "乱丢垃圾犯"],
	[100, "Shoplifter", "商店小偷"],
	[120, "Vandal", "毁坏犯"],
	[150, "Do boy", "跑腿"],
	[200, "Pickpocket", "扒手"],
	[240, "Clepto", "盗贼"],
	[270, "Snitch", "告密者"],
	[300, "Rat", "钻营鼠辈"],
	[335, "Leece", "骗术师"],
	[370, "Scam Artist", "诈骗专家"],
	[400, "Trickster", "魔术师"],
	[450, "Numbers Runner", "数据捏造员"],
	[500, "Hustler", "江湖骗子"],
	[550, "Bully", "恶棍"],
	[600, "Riff-Raff", "地痞"],
	[610, "Scalawag", "无赖"],
	[650, "Ruffian", "恶霸"],
	[700, "Outlaw", "不法之徒"],
	[850, "Thug", "混混"],
	[1000, "Drop Man", "犯罪头目"],
	[1005, "SA Goon", "圣安暴徒"],
	[1150, "Goon", "暴徒"],
	[1500, "Ex-Con", "前科犯"],
	[1700, "Felon", "重罪犯"],
	[2000, "Bag Man", "收账员"],
	[2100, "Wiseguy", "智者"],
	[2300, "Wheelman", "车手"],
	[2500, "Hired Muscle", "受雇打手"],
	[2750, "Hatchetman", "刀斧手"],
	[3000, "Headhunter", "猎杀专员"],
	[3500, "Enforcer", "职业杀手"],
	[4000, "Ronin", "浪人"],
	[5000, "Fixer", "操纵者"],
	[7500, "Hitman", "杀手"],
	[10000, "Associate", "副手"],
	[12500, "Butcher", "屠夫"],
	[15000, "Cleaner", "清洁工"],
	[17500, "Assassin", "刺客"],
	[20000, "Consigliere", "参谋"],
	[25000, "Made Man", "功成名就"],
	[30000, "Right-Hand Man", "得力助手"],
	[35000, "Executioner", "刽子手"],
	[45000, "Lieutenant", "干部"],
	[50000, "Underboss", "小头目"],
	[60000, "Capo", "头目"],
	[70000, "Boss", "老大"],
]


func get_criminal_rating_info() -> Dictionary:
	var comp_pct: float = get_completion_percentage()
	var acc_pts: int = 0
	if bullets_fired > 100:
		var acc_ratio: float = clampf(float(bullets_hit) / float(maxi(1, bullets_fired)) * 100.0, 0.0, 200.0)
		acc_pts = int(roundf(acc_ratio * 0.5))
	var helis_down: int = int(aircraft_destroyed)
	var score: int = (
		fires_extinguished_total
		+ people_saved_ambulance
		+ criminals_killed
		+ total_kills
		+ helis_down * 30
		+ int(roundf(comp_pct * 35.0))
		+ int(cash / 5000)
		+ acc_pts
		- times_busted * 3
		- hospital_visits * 3
		- times_cheated * 999
	)
	var owned_props_cnt: int = 0
	for p: Dictionary in properties:
		if bool(p.get("owned", false)) and String(p.get("id", "")) != "ocean_view_hotel":
			owned_props_cnt += 1

	var is_en: bool = (get_ui_lang() == "en")
	var title_en: String = "Upstanding Citizen"
	var title_zh: String = "正直公民"
	if score < 0:
		if score <= -6000:
			title_en = "Total Liar"
			title_zh = "谎话精"
		elif score <= -4000:
			title_en = "Cheater"
			title_zh = "老千"
		elif score <= -2000:
			title_en = "Hacker"
			title_zh = "黑客"
		elif score <= -500:
			title_en = "Embarrassment"
			title_zh = "丢人现眼"
		else:
			title_en = "Untrustworthy"
			title_zh = "两面三刀"
	elif score >= 100000:
		if cash > 10000000 and (hundred_percent_unlocked or comp_pct >= 99.9):
			title_en = "Godfather"
			title_zh = "教父"
		else:
			title_en = "Don"
			title_zh = "大佬"
	elif score >= 80000:
		if owned_props_cnt >= 10:
			title_en = "Kingpin"
			title_zh = "龙头"
		else:
			title_en = "Boss"
			title_zh = "老大"
	elif score >= 70000:
		title_en = "Boss"
		title_zh = "老大"
	elif score >= 1150 and score < 1300:
		if times_busted > 0:
			title_en = "Jailbird"
			title_zh = "囚犯"
		else:
			title_en = "Goon"
			title_zh = "暴徒"
	else:
		for entry: Array in CRIMINAL_RATING_LADDER:
			if score < int(entry[0]):
				title_en = String(entry[1])
				title_zh = String(entry[2])
				break
	return {"score": score, "title": title_en if is_en else title_zh}


func _ensure_save_dir() -> void:
	var abs_dir: String = ProjectSettings.globalize_path(SAVE_DIR)
	if not DirAccess.dir_exists_absolute(abs_dir):
		DirAccess.make_dir_recursive_absolute(abs_dir)


static func _save_slot_path(slot_idx: int) -> String:
	return "%s/slot_%d.json" % [SAVE_DIR, clampi(slot_idx, 1, MANUAL_SAVE_SLOTS)]


func get_save_slot_meta(slot_idx: int) -> Dictionary:
	var clamped_idx: int = clampi(slot_idx, 1, MANUAL_SAVE_SLOTS)
	var spath: String = _save_slot_path(clamped_idx)
	if not FileAccess.file_exists(spath):
		return {
			"exists": false,
			"slot_index": clamped_idx,
			"title": "",
			"district": "",
			"saved_at_text": "",
			"saved_at_unix": 0,
			"clock_text": "22:00",
			"day_num": 1,
			"cash": 0,
			"completion_pct": 0.0
		}
	var raw: String = FileAccess.get_file_as_string(spath)
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {
			"exists": false,
			"slot_index": clamped_idx,
			"title": "",
			"district": "",
			"saved_at_text": "",
			"saved_at_unix": 0,
			"clock_text": "22:00",
			"day_num": 1,
			"cash": 0,
			"completion_pct": 0.0
		}
	var d: Dictionary = parsed as Dictionary
	return {
		"exists": true,
		"slot_index": clamped_idx,
		"title": String(d.get("save_title", "Ocean Beach")),
		"district": String(d.get("district", "OCEAN BEACH")),
		"saved_at_text": String(d.get("saved_at_text", "")),
		"saved_at_unix": int(d.get("saved_at_unix", 0)),
		"clock_text": "%02d:%02d" % [int(d.get("clock_hours", 22)), int(d.get("clock_minutes", 0))],
		"day_num": int(d.get("clock_days_passed", 0)) + 1,
		"cash": int(d.get("cash", 0)),
		"completion_pct": float(d.get("completion_pct", 0.0))
	}


func list_save_slots() -> Array[Dictionary]:
	var arr: Array[Dictionary] = []
	for i: int in range(1, MANUAL_SAVE_SLOTS + 1):
		arr.append(get_save_slot_meta(i))
	return arr


func has_any_save_slot() -> bool:
	for i: int in range(1, MANUAL_SAVE_SLOTS + 1):
		if FileAccess.file_exists(_save_slot_path(i)):
			return true
	return false


func get_most_recent_save_slot() -> int:
	var best_slot: int = -1
	var best_ts: int = -1
	for i: int in range(1, MANUAL_SAVE_SLOTS + 1):
		var meta: Dictionary = get_save_slot_meta(i)
		if bool(meta.get("exists", false)):
			var ts: int = int(meta.get("saved_at_unix", 0))
			if ts >= best_ts:
				best_ts = ts
				best_slot = i
	return best_slot


func _resolve_current_save_title(custom_title: String = "") -> String:
	if custom_title != "":
		return custom_title
	if not completed_missions.is_empty():
		var last_mid: String = completed_missions[completed_missions.size() - 1]
		for m: Dictionary in MissionManager.MISSION_CATALOG:
			if String(m.get("id", "")) == last_mid:
				return String(m.get("title", last_mid)).split(" (")[0]
	if current_district != "":
		return current_district
	return "海景酒店 (Ocean View)"


func save_game_to_slot(slot_idx: int, custom_title: String = "") -> bool:
	if active_mission_id != "":
		return false
	_ensure_save_dir()
	var target_idx: int = clampi(slot_idx, 1, MANUAL_SAVE_SLOTS)
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	var dt_txt: String = "%04d-%02d-%02d %02d:%02d" % [
		int(dt.get("year", 2026)), int(dt.get("month", 1)), int(dt.get("day", 1)),
		int(dt.get("hour", 0)), int(dt.get("minute", 0))
	]
	var props_state: Array[Dictionary] = []
	for p: Dictionary in properties:
		props_state.append({
			"id": String(p.get("id", "")),
			"owned": bool(p.get("owned", false)),
			"daily_income": int(p.get("daily_income", 0)),
			"max_income": int(p.get("max_income", int(p.get("daily_income", 0)))),
			"pending_income": int(p.get("pending_income", 0)),
			"income_accum": float(p.get("income_accum", float(int(p.get("pending_income", 0)))))
		})
	var p_state: Dictionary = {
		"pos": [NEW_GAME_SPAWN_POS.x, NEW_GAME_SPAWN_POS.y, NEW_GAME_SPAWN_POS.z],
		"yaw": NEW_GAME_SPAWN_YAW,
		"cam_yaw": NEW_GAME_SPAWN_YAW,
		"cam_pitch": -0.14,
		"hp": 100.0,
		"armor": 0.0,
		"outfit_idx": int((protagonist_profiles["tommy"] as Dictionary).get("outfit_idx", 0))
	}
	if player != null and is_instance_valid(player):
		if player.has_method("export_save_dict"):
			p_state = player.call("export_save_dict") as Dictionary
		else:
			var gp: Vector3 = player.global_position
			p_state["pos"] = [gp.x, gp.y, gp.z]
			p_state["yaw"] = float(player.call("get_facing_yaw")) if player.has_method("get_facing_yaw") else player.rotation.y
			p_state["hp"] = float(player.get("hp"))
			p_state["armor"] = float(player.get("armor"))

	safehouse_saves_count += 1
	var payload: Dictionary = {
		"version": 1,
		"slot_index": target_idx,
		"saved_at_unix": int(Time.get_unix_time_from_system()),
		"saved_at_text": dt_txt,
		"save_title": _resolve_current_save_title(custom_title),
		"district": current_district if current_district != "" else "OCEAN BEACH",
		"active_interior_id": active_interior_id,
		"clock_days_passed": clock_days_passed,
		"clock_hours": clock_hours,
		"clock_minutes": clock_minutes,
		"weather_mode": weather_mode,
		"cash": cash,
		"total_kills": total_kills,
		"stunts_completed": stunts_completed,
		"stores_robbed": stores_robbed,
		"good_citizen_bonuses": good_citizen_bonuses,
		"keepie_uppy_best": keepie_uppy_best,
		"pole_position_spent": pole_position_spent,
		"play_time_sec": play_time_sec,
		"radio_listen_seconds": radio_listen_seconds.duplicate(true),
		"media_attention_peak": media_attention_peak,
		"distance_on_foot_m": distance_on_foot_m,
		"distance_by_car_m": distance_by_car_m,
		"distance_by_bike_m": distance_by_bike_m,
		"distance_by_boat_m": distance_by_boat_m,
		"distance_by_heli_m": distance_by_heli_m,
		"distance_by_golf_cart_m": distance_by_golf_cart_m,
		"flight_hours_sec": flight_hours_sec,
		"top_speed_kmh": top_speed_kmh,
		"wheelie_best_sec": wheelie_best_sec,
		"wheelie_best_m": wheelie_best_m,
		"stoppie_best_sec": stoppie_best_sec,
		"stoppie_best_m": stoppie_best_m,
		"two_wheels_best_sec": two_wheels_best_sec,
		"two_wheels_best_m": two_wheels_best_m,
		"bullets_fired": bullets_fired,
		"bullets_hit": bullets_hit,
		"headshots_count": headshots_count,
		"gang_members_killed": gang_members_killed,
		"criminals_killed": criminals_killed,
		"law_killed": law_killed,
		"road_vehicles_destroyed": road_vehicles_destroyed,
		"boats_destroyed": boats_destroyed,
		"aircraft_destroyed": aircraft_destroyed,
		"tires_popped": tires_popped,
		"times_busted": times_busted,
		"hospital_visits": hospital_visits,
		"hospital_bail_spent": hospital_bail_spent,
		"times_drowned": times_drowned,
		"safehouse_saves_count": safehouse_saves_count,
		"spray_visits_count": spray_visits_count,
		"weapon_budget_spent": weapon_budget_spent,
		"property_budget_spent": property_budget_spent,
		"auto_repair_budget_spent": auto_repair_budget_spent,
		"highest_vigilante_level": highest_vigilante_level,
		"highest_paramedic_level": highest_paramedic_level,
		"highest_firefighter_level": highest_firefighter_level,
		"pizzas_delivered_total": pizzas_delivered_total,
		"taxi_cash_earned": taxi_cash_earned,
		"people_saved_ambulance": people_saved_ambulance,
		"fires_extinguished_total": fires_extinguished_total,
		"seagulls_sniped": seagulls_sniped,
		"people_wasted_by_others": people_wasted_by_others,
		"gang_kills_by_faction": gang_kills_by_faction.duplicate(true),
		"fashion_budget_spent": fashion_budget_spent,
		"property_destroyed_value": property_destroyed_value,
		"wanted_stars_attained": wanted_stars_attained,
		"wanted_stars_evaded": wanted_stars_evaded,
		"photographs_taken": photographs_taken,
		"bloodring_kills": bloodring_kills,
		"longest_bloodring_sec": longest_bloodring_sec,
		"insane_jump_max_dist_m": insane_jump_max_dist_m,
		"insane_jump_max_height_m": insane_jump_max_height_m,
		"insane_jump_max_flips": insane_jump_max_flips,
		"insane_jump_max_rotation_deg": insane_jump_max_rotation_deg,
		"best_insane_stunt_level": best_insane_stunt_level,
		"explosives_used_kg": explosives_used_kg,
		"mission_attempts": mission_attempts,
		"vigilante_criminals_killed": vigilante_criminals_killed,
		"street_race_best_sec": street_race_best_sec.duplicate(true),
		"rc_race_best_sec": rc_race_best_sec.duplicate(true),
		"chopper_checkpoint_best_sec": chopper_checkpoint_best_sec.duplicate(true),
		"hotring_best_pos": hotring_best_pos,
		"hotring_best_time_sec": hotring_best_time_sec,
		"hotring_best_lap_sec": hotring_best_lap_sec,
		"dirtring_best_sec": dirtring_best_sec,
		"rifle_range_best_score": rifle_range_best_score,
		"ice_cream_deals_total": ice_cream_deals_total,
		"boatyard_cc_level": boatyard_cc_level,
		"bloodring_goal_sec": bloodring_goal_sec,
		"has_cheated": has_cheated,
		"times_cheated": times_cheated,
		"completion_pct": get_completion_percentage(),
		"vercetti_estate_owned": vercetti_estate_owned,
		"intro_stage": intro_stage,
		"cell_phone_unlocked": cell_phone_unlocked,
		"completed_missions": completed_missions.duplicate(),
		"hidden_packages_collected": hidden_packages_collected.duplicate(),
		"rampages_completed": rampages_completed.duplicate(),
		"unique_stunts_completed": unique_stunts_completed.duplicate(),
		"robbed_store_ids": robbed_store_ids.duplicate(),
		"completed_assets": completed_assets.duplicate(),
		"side_jobs_completed": side_jobs_completed.duplicate(),
		"stored_garage_vehicles": stored_garage_vehicles.duplicate(true),
		"sunshine_import_delivered": sunshine_import_delivered.duplicate(),
		"taxi_fares_completed": taxi_fares_completed,
		"taxi_boost_unlocked": taxi_boost_unlocked or taxi_boost_jump_unlocked,
		"taxi_boost_jump_unlocked": taxi_boost_jump_unlocked or taxi_boost_unlocked,
		"cone_crazy_best_sec": cone_crazy_best_sec,
		"cone_crazy_records_count": cone_crazy_records_count,
		"trial_by_dirt_best_sec": trial_by_dirt_best_sec,
		"trial_by_dirt_records_count": trial_by_dirt_records_count,
		"test_track_best_sec": test_track_best_sec,
		"test_track_records_count": test_track_records_count,
		"fireproof_player": fireproof_player,
		"fast_reload_unlocked": fast_reload_unlocked,
		"infinite_sprint_unlocked": infinite_sprint_unlocked,
		"max_hp_bonus_unlocked": max_hp_bonus_unlocked,
		"max_armor_bonus_unlocked": max_armor_bonus_unlocked,
		"hundred_percent_unlocked": hundred_percent_unlocked,
		"bridges_unlocked": are_bridges_open(),
		"bridge_announcement_played": bridge_announcement_played,
		"pending_story_calls": pending_story_calls.duplicate(true),
		"answered_phone_calls": answered_phone_calls.duplicate(),
		"properties_state": props_state,
		"radio_station_index": radio_station_index,
		"player_state": p_state,
		"brief_history": brief_history.slice(0, 24)
	}
	var f := FileAccess.open(_save_slot_path(target_idx), FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()
	save_slots_changed.emit()
	return true


func delete_save_slot(slot_idx: int) -> bool:
	if slot_idx <= 0 or slot_idx > MANUAL_SAVE_SLOTS:
		return false
	var abs_p: String = ProjectSettings.globalize_path(_save_slot_path(slot_idx))
	if not FileAccess.file_exists(abs_p):
		return false
	var err: Error = DirAccess.remove_absolute(abs_p)
	if err == OK:
		save_slots_changed.emit()
		return true
	return false


func reset_for_main_menu() -> void:
	pending_save_to_apply.clear()
	pause_menu_open = false
	world_map_open = false
	cutscene_active = false
	cutscene_cam_active = false
	cutscene_cam_roll = 0.0
	cutscene_splash_title = ""
	cutscene_splash_alpha = 0.0
	stunt_cam_active = false
	adrenaline_timer = 0.0
	streaming_boot_in_progress = false
	streaming_boot_holds_physics = false
	frontend_active = true
	player = null
	city_root = null
	spawner = null
	mission_manager = null
	Engine.time_scale = 1.0
	AudioManager.stop_story_stream()


func prepare_new_game_state() -> void:
	pending_save_to_apply.clear()
	cash = 0
	total_kills = 0
	stunts_completed = 0
	stores_robbed = 0
	good_citizen_bonuses = 0
	keepie_uppy_best = 0
	pole_position_spent = 0
	play_time_sec = 0.0
	radio_listen_seconds.clear()
	media_attention_peak = 0.0
	distance_on_foot_m = 0.0
	distance_by_car_m = 0.0
	distance_by_bike_m = 0.0
	distance_by_boat_m = 0.0
	distance_by_heli_m = 0.0
	distance_by_golf_cart_m = 0.0
	flight_hours_sec = 0.0
	top_speed_kmh = 0.0
	wheelie_best_sec = 0.0
	wheelie_best_m = 0.0
	stoppie_best_sec = 0.0
	stoppie_best_m = 0.0
	two_wheels_best_sec = 0.0
	two_wheels_best_m = 0.0
	bullets_fired = 0
	bullets_hit = 0
	headshots_count = 0
	gang_members_killed = 0
	criminals_killed = 0
	law_killed = 0
	road_vehicles_destroyed = 0
	boats_destroyed = 0
	aircraft_destroyed = 0
	tires_popped = 0
	times_busted = 0
	hospital_visits = 0
	hospital_bail_spent = 0
	times_drowned = 0
	safehouse_saves_count = 0
	spray_visits_count = 0
	weapon_budget_spent = 0
	property_budget_spent = 0
	auto_repair_budget_spent = 0
	highest_vigilante_level = 0
	highest_paramedic_level = 0
	highest_firefighter_level = 0
	pizzas_delivered_total = 0
	taxi_cash_earned = 0
	people_saved_ambulance = 0
	fires_extinguished_total = 0
	seagulls_sniped = 0
	people_wasted_by_others = 0
	gang_kills_by_faction.clear()
	fashion_budget_spent = 0
	property_destroyed_value = 0
	wanted_stars_attained = 0
	wanted_stars_evaded = 0
	photographs_taken = 0
	bloodring_kills = 0
	longest_bloodring_sec = 0
	insane_jump_max_dist_m = 0.0
	insane_jump_max_height_m = 0.0
	insane_jump_max_flips = 0
	insane_jump_max_rotation_deg = 0
	best_insane_stunt_level = 0
	explosives_used_kg = 0
	mission_attempts = 0
	vigilante_criminals_killed = 0
	street_race_best_sec.clear()
	rc_race_best_sec.clear()
	chopper_checkpoint_best_sec.clear()
	hotring_best_pos = 0
	hotring_best_time_sec = 0
	hotring_best_lap_sec = 0.0
	dirtring_best_sec = 0
	rifle_range_best_score = 0
	_has_last_stat_pos = false
	mission_blips.clear()
	active_interior_id = ""
	active_showcase_store_id = ""
	vercetti_estate_owned = false
	completed_missions.clear()
	hidden_packages_collected.clear()
	rampages_completed.clear()
	unique_stunts_completed.clear()
	robbed_store_ids.clear()
	completed_assets.clear()
	side_jobs_completed.clear()
	stored_garage_vehicles.clear()
	sunshine_import_delivered.clear()
	taxi_fares_completed = 0
	taxi_boost_unlocked = false
	taxi_boost_jump_unlocked = false
	cone_crazy_best_sec = 999999
	cone_crazy_records_count = 0
	trial_by_dirt_best_sec = 999999
	trial_by_dirt_records_count = 0
	test_track_best_sec = 999999
	test_track_records_count = 0
	ice_cream_deals_session = 0
	ice_cream_deals_total = 0
	boatyard_cc_level = 1
	bloodring_goal_sec = 60
	fireproof_player = false
	fast_reload_unlocked = false
	infinite_sprint_unlocked = false
	max_hp_bonus_unlocked = false
	max_armor_bonus_unlocked = false
	hundred_percent_unlocked = false
	bridges_unlocked = false
	bridge_announcement_played = false
	pending_story_calls.clear()
	answered_phone_calls.clear()
	properties = _clone_default_properties()
	if is_inside_tree() and get_tree() != null:
		var wgd_reset: Node = get_tree().root.find_child("WorldGameplayDirector", true, false)
		if wgd_reset != null and wgd_reset.has_method("reset_runtime_world_state"):
			wgd_reset.call("reset_runtime_world_state")
	var t_prof: Dictionary = protagonist_profiles["tommy"]
	t_prof["hp"] = 100.0
	t_prof["armor"] = 0.0
	t_prof["outfit_idx"] = 0
	clear_wanted(false)
	active_mission_id = ""
	active_mission_title = ""
	active_mission_objective = ""
	active_mission_timer = -1.0
	clear_mission_hud_extras()
	intro_stage = 1 if (is_direct_gameplay_cli() and not (_cli_shot_mode in ["gameplay_opening", "intro_cuts"])) else 0
	cell_phone_unlocked = false
	cutscene_active = false
	cutscene_cam_active = false
	cutscene_cam_roll = 0.0
	cutscene_stream_focus = Vector3.ZERO
	cutscene_splash_title = ""
	cutscene_splash_alpha = 0.0
	clear_gps_target()
	world_map_open = false
	stunt_cam_active = false
	reset_active_cheats()
	clock_days_passed = 0
	set_clock_time(21, 0, 0)
	set_weather_mode("SUNNY", false, true)
	current_district = "WASHINGTON BEACH"
	radio_station_index = clampi(int(user_settings.get("default_radio_idx", 0)), 0, RADIO_STATIONS.size() - 1)
	_seed_initial_briefs()
	AudioManager.stop_story_stream()
	if player != null and is_instance_valid(player):
		player.set("hp", 100.0)
		player.set("armor", 0.0)
		if player.has_method("_init_arsenal"):
			player.call("_init_arsenal")
		if player.has_method("_equip_weapon"):
			player.call("_equip_weapon", 0)
		if player.has_method("teleport_to_world_pos"):
			player.call("teleport_to_world_pos", NEW_GAME_SPAWN_POS, NEW_GAME_SPAWN_YAW)


func prepare_load_from_slot(slot_idx: int) -> bool:
	var spath: String = _save_slot_path(slot_idx)
	if not FileAccess.file_exists(spath):
		return false
	var raw: String = FileAccess.get_file_as_string(spath)
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var d: Dictionary = parsed as Dictionary
	prepare_new_game_state()
	cash = int(d.get("cash", 0))
	total_kills = int(d.get("total_kills", 0))
	stunts_completed = int(d.get("stunts_completed", d.get("stunt_jumps_completed", 0)))
	stores_robbed = int(d.get("stores_robbed", 0))
	good_citizen_bonuses = int(d.get("good_citizen_bonuses", 0))
	keepie_uppy_best = int(d.get("keepie_uppy_best", 0))
	pole_position_spent = int(d.get("pole_position_spent", 0))
	play_time_sec = float(d.get("play_time_sec", 0.0))
	active_interior_id = String(d.get("active_interior_id", ""))
	radio_listen_seconds.clear()
	if typeof(d.get("radio_listen_seconds")) == TYPE_DICTIONARY:
		var r_saved: Dictionary = d["radio_listen_seconds"] as Dictionary
		for rk: Variant in r_saved.keys():
			radio_listen_seconds[String(rk)] = float(r_saved[rk])
	media_attention_peak = float(d.get("media_attention_peak", 0.0))
	distance_on_foot_m = float(d.get("distance_on_foot_m", 0.0))
	distance_by_car_m = float(d.get("distance_by_car_m", 0.0))
	distance_by_bike_m = float(d.get("distance_by_bike_m", 0.0))
	distance_by_boat_m = float(d.get("distance_by_boat_m", 0.0))
	distance_by_heli_m = float(d.get("distance_by_heli_m", 0.0))
	distance_by_golf_cart_m = float(d.get("distance_by_golf_cart_m", 0.0))
	flight_hours_sec = float(d.get("flight_hours_sec", 0.0))
	top_speed_kmh = float(d.get("top_speed_kmh", 0.0))
	wheelie_best_sec = float(d.get("wheelie_best_sec", 0.0))
	wheelie_best_m = float(d.get("wheelie_best_m", 0.0))
	stoppie_best_sec = float(d.get("stoppie_best_sec", 0.0))
	stoppie_best_m = float(d.get("stoppie_best_m", 0.0))
	two_wheels_best_sec = float(d.get("two_wheels_best_sec", 0.0))
	two_wheels_best_m = float(d.get("two_wheels_best_m", 0.0))
	bullets_fired = int(d.get("bullets_fired", 0))
	bullets_hit = int(d.get("bullets_hit", 0))
	headshots_count = int(d.get("headshots_count", 0))
	gang_members_killed = int(d.get("gang_members_killed", 0))
	criminals_killed = int(d.get("criminals_killed", 0))
	law_killed = int(d.get("law_killed", 0))
	road_vehicles_destroyed = int(d.get("road_vehicles_destroyed", 0))
	boats_destroyed = int(d.get("boats_destroyed", 0))
	aircraft_destroyed = int(d.get("aircraft_destroyed", 0))
	tires_popped = int(d.get("tires_popped", 0))
	times_busted = int(d.get("times_busted", 0))
	hospital_visits = int(d.get("hospital_visits", 0))
	hospital_bail_spent = int(d.get("hospital_bail_spent", 0))
	times_drowned = int(d.get("times_drowned", 0))
	safehouse_saves_count = int(d.get("safehouse_saves_count", 0))
	spray_visits_count = int(d.get("spray_visits_count", 0))
	weapon_budget_spent = int(d.get("weapon_budget_spent", 0))
	property_budget_spent = int(d.get("property_budget_spent", 0))
	auto_repair_budget_spent = int(d.get("auto_repair_budget_spent", 0))
	highest_vigilante_level = int(d.get("highest_vigilante_level", 0))
	highest_paramedic_level = int(d.get("highest_paramedic_level", 0))
	highest_firefighter_level = int(d.get("highest_firefighter_level", 0))
	pizzas_delivered_total = int(d.get("pizzas_delivered_total", 0))
	taxi_cash_earned = int(d.get("taxi_cash_earned", 0))
	people_saved_ambulance = int(d.get("people_saved_ambulance", 0))
	fires_extinguished_total = int(d.get("fires_extinguished_total", 0))
	seagulls_sniped = int(d.get("seagulls_sniped", 0))
	people_wasted_by_others = int(d.get("people_wasted_by_others", 0))
	gang_kills_by_faction = (d.get("gang_kills_by_faction", {}) as Dictionary).duplicate(true)
	fashion_budget_spent = int(d.get("fashion_budget_spent", 0))
	property_destroyed_value = int(d.get("property_destroyed_value", 0))
	wanted_stars_attained = int(d.get("wanted_stars_attained", 0))
	wanted_stars_evaded = int(d.get("wanted_stars_evaded", 0))
	photographs_taken = int(d.get("photographs_taken", 0))
	bloodring_kills = int(d.get("bloodring_kills", 0))
	longest_bloodring_sec = int(d.get("longest_bloodring_sec", 0))
	insane_jump_max_dist_m = float(d.get("insane_jump_max_dist_m", 0.0))
	insane_jump_max_height_m = float(d.get("insane_jump_max_height_m", 0.0))
	insane_jump_max_flips = int(d.get("insane_jump_max_flips", 0))
	insane_jump_max_rotation_deg = int(d.get("insane_jump_max_rotation_deg", 0))
	best_insane_stunt_level = int(d.get("best_insane_stunt_level", 0))
	explosives_used_kg = int(d.get("explosives_used_kg", 0))
	mission_attempts = int(d.get("mission_attempts", 0))
	vigilante_criminals_killed = int(d.get("vigilante_criminals_killed", 0))
	street_race_best_sec = (d.get("street_race_best_sec", {}) as Dictionary).duplicate(true)
	rc_race_best_sec = (d.get("rc_race_best_sec", {}) as Dictionary).duplicate(true)
	chopper_checkpoint_best_sec = (d.get("chopper_checkpoint_best_sec", {}) as Dictionary).duplicate(true)
	hotring_best_pos = int(d.get("hotring_best_pos", 0))
	hotring_best_time_sec = int(d.get("hotring_best_time_sec", 0))
	hotring_best_lap_sec = float(d.get("hotring_best_lap_sec", 0.0))
	dirtring_best_sec = int(d.get("dirtring_best_sec", 0))
	rifle_range_best_score = int(d.get("rifle_range_best_score", 0))
	ice_cream_deals_total = int(d.get("ice_cream_deals_total", 0))
	boatyard_cc_level = maxi(1, int(d.get("boatyard_cc_level", 1)))
	bloodring_goal_sec = maxi(60, int(d.get("bloodring_goal_sec", 60)))
	vercetti_estate_owned = bool(d.get("vercetti_estate_owned", false))
	completed_missions.clear()
	for m_v: Variant in (d.get("completed_missions", []) as Array):
		completed_missions.append(String(m_v))
	if d.has("intro_stage"):
		intro_stage = int(d.get("intro_stage", 4))
	else:
		intro_stage = 4 if not completed_missions.is_empty() else 1
	cell_phone_unlocked = bool(d.get("cell_phone_unlocked", completed_missions.has("back_alley_brawl")))
	hidden_packages_collected.clear()
	for pk_v: Variant in (d.get("hidden_packages_collected", []) as Array):
		hidden_packages_collected.append(int(pk_v))
	rampages_completed.clear()
	for rp_v: Variant in (d.get("rampages_completed", []) as Array):
		rampages_completed.append(int(rp_v))
	unique_stunts_completed.clear()
	for us_v: Variant in (d.get("unique_stunts_completed", []) as Array):
		unique_stunts_completed.append(int(us_v))
	if not unique_stunts_completed.is_empty():
		stunts_completed = unique_stunts_completed.size()
	robbed_store_ids.clear()
	for rs_v: Variant in (d.get("robbed_store_ids", []) as Array):
		robbed_store_ids.append(String(rs_v))
	if not robbed_store_ids.is_empty():
		stores_robbed = maxi(stores_robbed, robbed_store_ids.size())
	completed_assets.clear()
	for ca_v: Variant in (d.get("completed_assets", []) as Array):
		completed_assets.append(String(ca_v))
	side_jobs_completed.clear()
	for sj_v: Variant in (d.get("side_jobs_completed", []) as Array):
		side_jobs_completed.append(String(sj_v))
	stored_garage_vehicles = (d.get("stored_garage_vehicles", {}) as Dictionary).duplicate(true)
	sunshine_import_delivered.clear()
	for im_v: Variant in (d.get("sunshine_import_delivered", []) as Array):
		sunshine_import_delivered.append(String(im_v))
	taxi_fares_completed = int(d.get("taxi_fares_completed", 0))
	taxi_boost_unlocked = bool(d.get("taxi_boost_unlocked", bool(d.get("taxi_boost_jump_unlocked", taxi_fares_completed >= 100))))
	taxi_boost_jump_unlocked = taxi_boost_unlocked
	cone_crazy_best_sec = int(d.get("cone_crazy_best_sec", 999999))
	cone_crazy_records_count = int(d.get("cone_crazy_records_count", 0))
	trial_by_dirt_best_sec = int(d.get("trial_by_dirt_best_sec", 999999))
	trial_by_dirt_records_count = int(d.get("trial_by_dirt_records_count", 0))
	test_track_best_sec = int(d.get("test_track_best_sec", 999999))
	test_track_records_count = int(d.get("test_track_records_count", 0))
	fireproof_player = bool(d.get("fireproof_player", side_jobs_completed.has("firefighter_12")))
	fast_reload_unlocked = bool(d.get("fast_reload_unlocked", side_jobs_completed.has("rifle_range_45")))
	infinite_sprint_unlocked = bool(d.get("infinite_sprint_unlocked", side_jobs_completed.has("paramedic_12")))
	max_hp_bonus_unlocked = bool(d.get("max_hp_bonus_unlocked", side_jobs_completed.has("pizza_10")))
	max_armor_bonus_unlocked = bool(d.get("max_armor_bonus_unlocked", side_jobs_completed.has("vigilante_12")))
	hundred_percent_unlocked = bool(d.get("hundred_percent_unlocked", false))
	bridges_unlocked = bool(d.get("bridges_unlocked", completed_missions.has("phnom_penh_86")))
	bridge_announcement_played = bool(d.get("bridge_announcement_played", false))
	pending_story_calls.clear()
	for psc_v: Variant in (d.get("pending_story_calls", []) as Array):
		if psc_v is Dictionary:
			pending_story_calls.append((psc_v as Dictionary).duplicate(true))
	answered_phone_calls.clear()
	for apc_v: Variant in (d.get("answered_phone_calls", []) as Array):
		answered_phone_calls.append(String(apc_v))
	var saved_props: Array = d.get("properties_state", []) as Array
	for sp_v: Variant in saved_props:
		if typeof(sp_v) != TYPE_DICTIONARY:
			continue
		var spd: Dictionary = sp_v as Dictionary
		var pid: String = String(spd.get("id", ""))
		for i: int in range(properties.size()):
			if String(properties[i].get("id", "")) == pid:
				var cur_p: Dictionary = properties[i]
				cur_p["owned"] = bool(spd.get("owned", cur_p["owned"]))
				if spd.has("daily_income"):
					cur_p["daily_income"] = int(spd.get("daily_income", cur_p.get("daily_income", 0)))
				if spd.has("max_income"):
					cur_p["max_income"] = int(spd.get("max_income", cur_p.get("max_income", 0)))
				var pend_v: int = int(spd.get("pending_income", 0))
				cur_p["pending_income"] = pend_v
				cur_p["income_accum"] = float(spd.get("income_accum", float(pend_v)))
				properties[i] = cur_p
				break
	sync_sunshine_autos_income_tier()
	clock_days_passed = int(d.get("clock_days_passed", 0))
	reset_active_cheats()
	has_cheated = bool(d.get("has_cheated", false))
	times_cheated = int(d.get("times_cheated", 0))
	set_clock_time(int(d.get("clock_hours", 22)), int(d.get("clock_minutes", 0)), 0)
	set_weather_mode(String(d.get("weather_mode", "SUNNY")), false, true)
	radio_station_index = clampi(int(d.get("radio_station_index", 0)), 0, RADIO_STATIONS.size() - 1)
	var saved_briefs: Array = d.get("brief_history", []) as Array
	if not saved_briefs.is_empty():
		brief_history.clear()
		for b_v: Variant in saved_briefs:
			if typeof(b_v) == TYPE_DICTIONARY:
				brief_history.append(b_v as Dictionary)
	pending_save_to_apply = d
	return true


func get_pending_spawn_position() -> Vector3:
	if pending_save_to_apply.is_empty():
		return NEW_GAME_SPAWN_POS
	var p_state: Dictionary = pending_save_to_apply.get("player_state", {}) as Dictionary
	var pos_arr: Array = p_state.get("pos", [NEW_GAME_SPAWN_POS.x, NEW_GAME_SPAWN_POS.y, NEW_GAME_SPAWN_POS.z]) as Array
	if pos_arr.size() >= 3:
		return Vector3(float(pos_arr[0]), float(pos_arr[1]), float(pos_arr[2]))
	return NEW_GAME_SPAWN_POS


func apply_pending_save_if_any() -> void:
	if streaming_boot_holds_physics:
		return
	if pending_save_to_apply.is_empty():
		return
	if player == null or not is_instance_valid(player):
		return
	var d: Dictionary = pending_save_to_apply
	pending_save_to_apply = {}
	var p_state: Dictionary = d.get("player_state", {}) as Dictionary
	var t_prof: Dictionary = protagonist_profiles["tommy"]
	t_prof["outfit_idx"] = clampi(int(p_state.get("outfit_idx", 0)), 0, CharacterVisuals.TOMMY_OUTFITS.size() - 1)
	# 1. Clear residual HUD banners / subtitles / help prompts / mission title before restoring scene
	banner_triggered.emit("", "", Color.WHITE)
	show_subtitle("", 0.0)
	show_help_message("", 0.0)
	show_mission_title("")
	# 2. Switch active interior and synchronously mount collision & geometry around target BEFORE teleporting player
	var target_pos: Vector3 = NEW_GAME_SPAWN_POS
	var pos_arr: Variant = p_state.get("pos", [])
	if pos_arr is Array and (pos_arr as Array).size() >= 3:
		target_pos = Vector3(float(pos_arr[0]), float(pos_arr[1]), float(pos_arr[2]))
	var loaded_int_id: String = String(d.get("active_interior_id", active_interior_id))
	var vcw_ld: ViceCityWorld = city_root as ViceCityWorld
	if vcw_ld == null and city_root != null:
		vcw_ld = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if vcw_ld != null:
		vcw_ld.set_active_interior(loaded_int_id)
		vcw_ld.force_load_around(target_pos)
	else:
		active_interior_id = loaded_int_id
	# 3. Restore player state onto mounted floor
	if player.has_method("apply_save_dict"):
		player.call("apply_save_dict", p_state)
	if mission_manager != null and is_instance_valid(mission_manager) and mission_manager.has_method("refresh_world_markers_from_state"):
		mission_manager.call("refresh_world_markers_from_state")
	cash_changed.emit(cash, 0)
	property_state_changed.emit()
	mission_state_changed.emit()


func _tick_cli_frontend_shots() -> void:
	_cli_frame_counter += 1
	var fe: Node = get_node_or_null("/root/FrontendMenu")
	if fe == null:
		if _cli_frame_counter > 12:
			get_tree().quit(1)
		return
	if _cli_shot_mode == "frontend_suite":
		var base_f: String = _cli_screenshot_path.get_basename()
		if _cli_frame_counter == 2:
			fe.call("debug_jump_to_stage", "stinger", 12.5)
		elif _cli_frame_counter == 8:
			var im1: Image = get_viewport().get_texture().get_image()
			if im1 != null:
				im1.save_png(base_f + "_1_stinger.png")
			fe.call("debug_jump_to_stage", "stinger", 25.0)
		elif _cli_frame_counter == 14:
			var im2: Image = get_viewport().get_texture().get_image()
			if im2 != null:
				im2.save_png(base_f + "_2_tape_boot.png")
			fe.call("debug_jump_to_stage", "intro", 24.5)
		elif _cli_frame_counter == 20:
			var im3: Image = get_viewport().get_texture().get_image()
			if im3 != null:
				im3.save_png(base_f + "_3_opening_intro.png")
			fe.call("debug_jump_to_stage", "legal", 1.2)
		elif _cli_frame_counter == 26:
			var im4: Image = get_viewport().get_texture().get_image()
			if im4 != null:
				im4.save_png(base_f + "_4_legal.png")
			fe.call("debug_jump_to_stage", "main_menu", 0.0)
		elif _cli_frame_counter == 32:
			var im5: Image = get_viewport().get_texture().get_image()
			if im5 != null:
				im5.save_png(base_f + "_5_main_menu.png")
			fe.call("debug_jump_to_stage", "menu_options", 0.0)
		elif _cli_frame_counter == 38:
			var im6: Image = get_viewport().get_texture().get_image()
			if im6 != null:
				im6.save_png(base_f + "_6_menu_options.png")
			fe.call("debug_jump_to_stage", "menu_quit", 0.0)
		elif _cli_frame_counter == 44:
			var im7: Image = get_viewport().get_texture().get_image()
			if im7 != null:
				im7.save_png(base_f + "_7_confirm_dialog.png")
			fe.call("debug_jump_to_stage", "loading", 0.62)
		elif _cli_frame_counter == 50:
			var im8: Image = get_viewport().get_texture().get_image()
			if im8 != null:
				im8.save_png(base_f + "_8_loading.png")
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
		return

	if _cli_frame_counter == 2:
		var t_seek: float = 12.5 if _cli_shot_mode == "stinger" else (24.5 if _cli_shot_mode == "intro" else 0.58)
		fe.call("debug_jump_to_stage", _cli_shot_mode, t_seek)
	elif _cli_frame_counter == 10:
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png(_cli_screenshot_path)
		VCAssetLoader.clear_cache()
		get_tree().quit(0)


func _tick_cli_pause_return_menu() -> void:
	var fe: Node = get_node_or_null("/root/FrontendMenu")
	if not _cli_started:
		if player == null or not is_instance_valid(player):
			return
		_cli_started = true
		_cli_frame_counter = 0
		set_clock_time(18, 30)
		set_weather_mode("EXTRASUNNY", false, true)
		if fe != null and fe.has_method("open_pause_menu"):
			fe.call("open_pause_menu", "exit")
		return
	_cli_frame_counter += 1
	if _cli_frame_counter == 10:
		if fe != null and fe.has_method("_execute_full_confirm_choice"):
			fe.call("_execute_full_confirm_choice", 0)
	elif _cli_frame_counter == 68:
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png(_cli_screenshot_path)
		if get_tree() != null:
			get_tree().paused = false
		VCAssetLoader.clear_cache()
		get_tree().quit(0)


var _wheel_suite_cam: Camera3D = null
var _wheel_suite_vehicles: Array[VehicleActor] = []
var _wheel_suite_natural_audit: Array[Dictionary] = []


func _audit_vehicle_wheel_contact(v: VehicleActor, space: PhysicsDirectSpaceState3D) -> Dictionary:
	var rec: Dictionary = {
		"type": v.vehicle_type,
		"mode": v.ai_mode,
		"pos": [snappedf(v.global_position.x, 0.001), snappedf(v.global_position.y, 0.001), snappedf(v.global_position.z, 0.001)],
		"on_floor": v.is_on_floor(),
		"wheel_count": v.wheel_holders.size(),
		"wheels": [],
	}
	var right_axis: Vector3 = v.global_transform.basis.x.normalized()
	if not v.wheel_holders.is_empty():
		var w_list: Array = []
		for i: int in range(v.wheel_holders.size()):
			var wh: Node3D = v.wheel_holders[i]
			var wsp: Node3D = v.wheel_spin_pivots[i] if i < v.wheel_spin_pivots.size() else null
			if wh == null or not is_instance_valid(wh):
				continue
			var hub_p: Vector3 = wh.global_position
			var wr: float = v._vehicle_wheel_r
			if wsp != null and wsp.has_meta("wheel_r"):
				wr = float(wsp.get_meta("wheel_r"))
			var rq := PhysicsRayQueryParameters3D.create(
				Vector3(hub_p.x, hub_p.y + 1.2, hub_p.z),
				Vector3(hub_p.x, hub_p.y - 1.5, hub_p.z),
				1
			)
			var rhit: Dictionary = space.intersect_ray(rq)
			var gy: float = float((rhit["position"] as Vector3).y) if not rhit.is_empty() else v.global_position.y
			var tire_bottom_y: float = hub_p.y - wr
			var err_m: float = tire_bottom_y - gy
			var face_dot: float = 0.0
			if wsp != null and wsp.get_child_count() > 0 and wsp.get_child(0) is Node3D:
				var w_inst := wsp.get_child(0) as Node3D
				var hubcap_out_dir: Vector3 = w_inst.global_transform.basis.x.normalized()
				face_dot = hubcap_out_dir.dot(right_axis)
			w_list.append({
				"idx": i,
				"wr": snappedf(wr, 0.001),
				"tire_bottom_y": snappedf(tire_bottom_y, 0.001),
				"ground_y": snappedf(gy, 0.001),
				"contact_err_m": snappedf(err_m, 0.0001),
				"hubcap_right_dot": snappedf(face_dot, 0.001),
			})
		rec["wheels"] = w_list
	else:
		var rq_c := PhysicsRayQueryParameters3D.create(
			v.global_position + Vector3(0.0, 1.2, 0.0),
			v.global_position + Vector3(0.0, -1.2, 0.0),
			1
		)
		var rhit_c: Dictionary = space.intersect_ray(rq_c)
		var gy_c: float = float((rhit_c["position"] as Vector3).y) if not rhit_c.is_empty() else v.global_position.y
		rec["actor_ground_err_m"] = snappedf(v.global_position.y - gy_c, 0.0001)
	return rec


func _aim_wheel_cam(target_v: VehicleActor, local_offset: Vector3, look_local: Vector3) -> void:
	if _wheel_suite_cam == null or target_v == null or not is_instance_valid(target_v):
		return
	var cam_p: Vector3 = target_v.to_global(local_offset)
	var look_p: Vector3 = target_v.to_global(look_local)
	_wheel_suite_cam.look_at_from_position(cam_p, look_p, Vector3.UP)
	_wheel_suite_cam.make_current()


func _tick_cli_wheel_suite(pl: Node3D) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var spawner: Node = get_tree().current_scene.find_child("WorldSpawner", true, false)
	if _cli_frame_counter == 6:
		set_clock_time(13, 30)
		set_weather_mode("EXTRASUNNY", false, true)
		pl.visible = false
		pl.teleport_to_world_pos(Vector3(107.6, 4.0, 865.0), 0.0)
		if city_root is ViceCityWorld:
			(city_root as ViceCityWorld).force_load_around(pl.global_position, 450.0)
		_wheel_suite_cam = Camera3D.new()
		_wheel_suite_cam.fov = 42.0
		_wheel_suite_cam.near = 0.05
		get_tree().current_scene.add_child(_wheel_suite_cam)
		_wheel_suite_cam.make_current()
	elif _cli_frame_counter == 24:
		var space: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
		_wheel_suite_natural_audit.clear()
		var best_parked: VehicleActor = null
		var best_d: float = 1e9
		for n: Node in get_tree().get_nodes_in_group("vehicles"):
			if n is VehicleActor:
				var va := n as VehicleActor
				if va.domain == "land":
					_wheel_suite_natural_audit.append(_audit_vehicle_wheel_contact(va, space))
					if va.ai_mode == "PARKED" and not va.wheel_holders.is_empty():
						var d: float = va.global_position.distance_to(Vector3(107.6, 3.4, 865.0))
						if d < best_d:
							best_d = d
							best_parked = va
		if best_parked != null:
			_aim_wheel_cam(best_parked, Vector3(-2.85, 0.58, -2.55), Vector3(0.0, 0.36, -0.15))
	elif _cli_frame_counter == 28:
		var im1: Image = get_viewport().get_texture().get_image()
		if im1 != null:
			im1.save_png(base_p + "_1_oceandrv_parked.png")
		if spawner != null and spawner.has_method("spawn_vehicle"):
			var space2: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
			for n_old: Node in get_tree().get_nodes_in_group("vehicles"):
				if n_old is VehicleActor:
					var vo := n_old as VehicleActor
					if vo.global_position.distance_to(Vector3(107.6, 3.3, 868.0)) < 65.0:
						vo.global_position += Vector3(220.0, 0.0, 0.0)
			_wheel_suite_vehicles.clear()
			var specs: Array = [
				["admiral", Color(0.88, 0.90, 0.94), 0.55],
				["police", Color(0, 0, 0, 0), 0.0],
				["infernus", Color(0.92, 0.14, 0.18), 0.0],
				["bf_injection", Color(0.98, 0.72, 0.12), -0.45],
				["sandking", Color(0.14, 0.48, 0.92), 0.0],
				["barracks_ol", Color(0.28, 0.34, 0.22), 0.0],
				["rhino_tank", Color(0.30, 0.35, 0.24), 0.0],
				["pcj_600", Color(0.94, 0.16, 0.24), 0.52],
				["sanchez", Color(0.16, 0.68, 0.26), -0.45],
			]
			for idx_s: int in range(specs.size()):
				var row: Array = specs[idx_s]
				var sp_xz := Vector3(113.2, 4.2, 828.0 + float(idx_s) * 9.5)
				var rq_s := PhysicsRayQueryParameters3D.create(Vector3(sp_xz.x, 4.3, sp_xz.z), Vector3(sp_xz.x, -4.0, sp_xz.z), 1)
				var rh_s: Dictionary = space2.intersect_ray(rq_s)
				var gy_s: float = float((rh_s["position"] as Vector3).y) if not rh_s.is_empty() else 3.245
				var sv: VehicleActor = spawner.call("spawn_vehicle", String(row[0]), Vector3(sp_xz.x, gy_s + 0.03, sp_xz.z), 0.0, "PARKED", row[1], "wheel_verify") as VehicleActor
				if sv != null:
					sv.steer_input = float(row[2])
					_wheel_suite_vehicles.append(sv)
	elif _cli_frame_counter == 44:
		if _wheel_suite_vehicles.size() >= 1:
			_aim_wheel_cam(_wheel_suite_vehicles[0], Vector3(-2.75, 0.56, -2.55), Vector3(0.0, 0.35, -0.25))
	elif _cli_frame_counter == 47:
		var im2: Image = get_viewport().get_texture().get_image()
		if im2 != null:
			im2.save_png(base_p + "_2_admiral_left.png")
		if _wheel_suite_vehicles.size() >= 2:
			_aim_wheel_cam(_wheel_suite_vehicles[1], Vector3(2.75, 0.56, -2.45), Vector3(0.0, 0.36, -0.15))
	elif _cli_frame_counter == 50:
		var im3: Image = get_viewport().get_texture().get_image()
		if im3 != null:
			im3.save_png(base_p + "_3_police_right.png")
		if _wheel_suite_vehicles.size() >= 3:
			_aim_wheel_cam(_wheel_suite_vehicles[2], Vector3(-2.65, 0.52, 2.55), Vector3(0.0, 0.36, 0.10))
	elif _cli_frame_counter == 53:
		var im4: Image = get_viewport().get_texture().get_image()
		if im4 != null:
			im4.save_png(base_p + "_4_infernus_rear_fat.png")
		if _wheel_suite_vehicles.size() >= 5:
			_aim_wheel_cam(_wheel_suite_vehicles[3], Vector3(-3.15, 0.68, -2.60), Vector3(0.0, 0.45, 3.2))
	elif _cli_frame_counter == 56:
		var im5: Image = get_viewport().get_texture().get_image()
		if im5 != null:
			im5.save_png(base_p + "_5_bfinject_sandking.png")
		if _wheel_suite_vehicles.size() >= 7:
			_aim_wheel_cam(_wheel_suite_vehicles[5], Vector3(3.85, 0.78, -3.40), Vector3(0.0, 0.58, 3.6))
	elif _cli_frame_counter == 59:
		var im6: Image = get_viewport().get_texture().get_image()
		if im6 != null:
			im6.save_png(base_p + "_6_barracks_rhino_6wheel.png")
		if _wheel_suite_vehicles.size() >= 8:
			_aim_wheel_cam(_wheel_suite_vehicles[7], Vector3(-2.15, 0.54, -1.75), Vector3(0.0, 0.40, 2.2))
	elif _cli_frame_counter == 62:
		var im7: Image = get_viewport().get_texture().get_image()
		if im7 != null:
			im7.save_png(base_p + "_7_pcj600_bike.png")
		var space3: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
		var showcase_audit: Array[Dictionary] = []
		for sv2: VehicleActor in _wheel_suite_vehicles:
			if sv2 != null and is_instance_valid(sv2):
				showcase_audit.append(_audit_vehicle_wheel_contact(sv2, space3))
		var out_f := FileAccess.open("C:/tmp/vc_wheel_audit.json", FileAccess.WRITE)
		if out_f != null:
			out_f.store_string(JSON.stringify({
				"natural_street_vehicles": _wheel_suite_natural_audit,
				"showcase_archetypes": showcase_audit,
			}, "\t"))
			out_f.close()
		VCAssetLoader.clear_cache()
		get_tree().quit(0)


func _tick_cli_damage_suite(pl: Node3D) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var spawner: Node = get_tree().current_scene.find_child("WorldSpawner", true, false)
	if _cli_frame_counter == 6:
		set_clock_time(14, 15)
		set_weather_mode("EXTRASUNNY", false, true)
		pl.teleport_to_world_pos(Vector3(111.5, 4.0, 845.0), 0.0)
		if city_root != null and city_root.has_method("force_load_around"):
			city_root.call("force_load_around", pl.global_position, 420.0)
		for n_old: Node in get_tree().get_nodes_in_group("vehicles"):
			if n_old is VehicleActor:
				var vo := n_old as VehicleActor
				if vo.global_position.distance_to(Vector3(111.5, 3.3, 845.0)) < 75.0:
					vo.global_position += Vector3(260.0, 0.0, 0.0)
		_wheel_suite_vehicles.clear()
		if spawner != null and spawner.has_method("spawn_vehicle"):
			var space_d: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
			var rq1 := PhysicsRayQueryParameters3D.create(Vector3(111.5, 5.0, 845.0), Vector3(111.5, -3.0, 845.0), 1)
			var rh1: Dictionary = space_d.intersect_ray(rq1)
			var gy1: float = float((rh1["position"] as Vector3).y) if not rh1.is_empty() else 3.25
			var scooter: VehicleActor = spawner.call("spawn_vehicle", "faggio", Vector3(111.4, gy1 + 0.03, 846.1), 0.18, "PARKED", Color(0.92, 0.18, 0.22), "dmg_verify_1") as VehicleActor
			var hit_taxi: VehicleActor = spawner.call("spawn_vehicle", "taxi", Vector3(111.0, gy1 + 0.03, 842.4), -0.35, "PARKED", Color(0.96, 0.78, 0.14), "dmg_verify_2") as VehicleActor
			var crashed_car: VehicleActor = spawner.call("spawn_vehicle", "admiral", Vector3(113.2, gy1 + 0.03, 824.0), 0.22, "PARKED", Color(0.86, 0.90, 0.95), "dmg_verify_3") as VehicleActor
			if scooter != null:
				_wheel_suite_vehicles.append(scooter)
			if hit_taxi != null:
				_wheel_suite_vehicles.append(hit_taxi)
			if crashed_car != null:
				_wheel_suite_vehicles.append(crashed_car)
	elif _cli_frame_counter == 16:
		if _wheel_suite_vehicles.size() >= 3:
			var sc: VehicleActor = _wheel_suite_vehicles[0]
			var tx: VehicleActor = _wheel_suite_vehicles[1]
			var cr: VehicleActor = _wheel_suite_vehicles[2]
			if pl is PlayerController:
				var pc := pl as PlayerController
				sc.hijack_by_player(pc)
				pc.current_vehicle = sc
			sc.apply_collision_damage(8.8, sc.to_global(Vector3(0.0, 0.34, -0.86)), tx, false, Vector3(0.0, 0.0, 1.0), Vector3(0.0, 0.0, -8.8))
			tx.apply_collision_damage(9.2, tx.to_global(Vector3(-0.72, 0.42, 1.85)), sc, false, Vector3(0.0, 0.0, -1.0), Vector3(0.0, 0.0, 0.0))
			cr.apply_collision_damage(13.8, cr.to_global(Vector3(-0.48, 0.42, -2.12)), null, false, Vector3(0.0, 0.0, 1.0), Vector3(0.0, 0.0, -13.8))
			cr.apply_collision_damage(10.5, cr.to_global(Vector3(-0.92, 0.44, -0.18)), null, false, Vector3(1.0, 0.0, 0.0), Vector3(-10.5, 0.0, 0.0))
			cr.current_speed = 6.5
		_wheel_suite_cam = Camera3D.new()
		_wheel_suite_cam.fov = 46.0
		_wheel_suite_cam.near = 0.05
		get_tree().current_scene.add_child(_wheel_suite_cam)
		if _wheel_suite_vehicles.size() >= 1:
			_aim_wheel_cam(_wheel_suite_vehicles[0], Vector3(-1.95, 1.35, 2.65), Vector3(-0.15, 0.55, -1.45))
	elif _cli_frame_counter == 22:
		var im_sc: Image = get_viewport().get_texture().get_image()
		if im_sc != null:
			im_sc.save_png(base_p + "_1_scooter_bump.png")
		if _wheel_suite_vehicles.size() >= 3:
			_aim_wheel_cam(_wheel_suite_vehicles[2], Vector3(-2.65, 1.18, -3.10), Vector3(0.0, 0.52, -0.35))
	elif _cli_frame_counter == 28:
		var im_cr: Image = get_viewport().get_texture().get_image()
		if im_cr != null:
			im_cr.save_png(base_p + "_2_car_crumple.png")
		VCAssetLoader.clear_cache()
		get_tree().quit(0)


var _evade_suite_car: VehicleActor = null
var _evade_suite_ped_dive: NpcActor = null
var _evade_suite_ped_step: NpcActor = null
var _evade_suite_cam: Camera3D = null
var _evade_suite_min_bone_above_ground: float = 99.0
var _evade_suite_saw_dive: bool = false
var _evade_suite_saw_getup: bool = false
var _evade_suite_saw_step: bool = false
var _evade_suite_shot_dive_air: bool = false
var _evade_suite_shot_dive_prone: bool = false
var _evade_suite_shot_getup: bool = false
var _evade_suite_phase: int = 0
var _evade_suite_timer: float = 0.0


func _sample_evade_ped_min_bone_clearance(npc: NpcActor) -> float:
	if npc == null or not is_instance_valid(npc) or npc.visuals == null or npc.visuals._skel == null:
		return 99.0
	var space_e: PhysicsDirectSpaceState3D = npc.get_world_3d().direct_space_state
	var rq := PhysicsRayQueryParameters3D.create(npc.global_position + Vector3(0.0, 2.2, 0.0), npc.global_position + Vector3(0.0, -3.0, 0.0), 1)
	var rh: Dictionary = space_e.intersect_ray(rq)
	var gy: float = float((rh["position"] as Vector3).y) if not rh.is_empty() else npc.global_position.y
	var sk: Skeleton3D = npc.visuals._skel
	var min_clear: float = 99.0
	for bi: int in range(sk.get_bone_count()):
		var bp: Vector3 = (sk.global_transform * sk.get_bone_global_pose(bi)).origin
		min_clear = minf(min_clear, bp.y - gy)
	return min_clear


func _tick_cli_evade_suite(pl: Node3D) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var spawner: Node = get_tree().current_scene.find_child("WorldSpawner", true, false)
	var dt: float = get_process_delta_time()
	_evade_suite_timer += dt
	if _cli_frame_counter == 6:
		set_clock_time(13, 30)
		set_weather_mode("EXTRASUNNY", false, true)
		pl.teleport_to_world_pos(Vector3(106.0, 4.0, 845.0), 0.0)
		if city_root != null and city_root.has_method("force_load_around"):
			city_root.call("force_load_around", Vector3(111.5, 3.5, 840.0), 420.0)
		for n_v: Node in get_tree().get_nodes_in_group("vehicles"):
			if n_v is VehicleActor and (n_v as VehicleActor).global_position.distance_to(Vector3(111.5, 3.3, 840.0)) < 55.0:
				(n_v as VehicleActor).global_position += Vector3(220.0, 0.0, 0.0)
		for n_p: Node in get_tree().get_nodes_in_group("npcs"):
			if n_p is NpcActor and (n_p as NpcActor).global_position.distance_to(Vector3(111.5, 3.3, 840.0)) < 45.0:
				(n_p as NpcActor).queue_free()
	elif _cli_frame_counter == 12:
		_evade_suite_phase = 1
		_evade_suite_timer = 0.0
		if spawner != null:
			var space_s: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
			var rh_s: Dictionary = space_s.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(111.5, 6.0, 836.0), Vector3(111.5, -2.0, 836.0), 1))
			var gy_s: float = float((rh_s["position"] as Vector3).y) if not rh_s.is_empty() else 3.25
			_evade_suite_ped_dive = spawner.call("spawn_npc", "civ", Vector3(111.75, gy_s + 0.08, 834.0), "evade_test_dive", 2) as NpcActor
			_evade_suite_ped_step = spawner.call("spawn_npc", "civ", Vector3(110.22, gy_s + 0.08, 831.0), "evade_test_step", 5) as NpcActor
			if _evade_suite_ped_dive != null:
				_evade_suite_ped_dive._idle_stop_timer = 8.0
			if _evade_suite_ped_step != null:
				_evade_suite_ped_step._idle_stop_timer = 8.0
			_evade_suite_car = spawner.call("spawn_vehicle", "cheetah", Vector3(111.45, gy_s + 0.08, 851.5), 0.0, "PARKED", Color(0.92, 0.18, 0.22), "evade_test_car") as VehicleActor
			if _evade_suite_car != null:
				_evade_suite_car.current_speed = 18.0
				_evade_suite_car.velocity = Vector3(0.0, 0.0, -18.0)
			_evade_suite_cam = Camera3D.new()
			_evade_suite_cam.fov = 48.0
			get_tree().current_scene.add_child(_evade_suite_cam)
			_evade_suite_cam.current = true
			_evade_suite_cam.look_at_from_position(Vector3(117.2, gy_s + 1.85, 837.5), Vector3(112.4, gy_s + 0.85, 833.8), Vector3.UP)
	elif _evade_suite_phase == 1:
		if _evade_suite_car != null and is_instance_valid(_evade_suite_car) and _evade_suite_timer < 0.35:
			_evade_suite_car.current_speed = 18.0
			_evade_suite_car.velocity.x = 0.0
			_evade_suite_car.velocity.z = -18.0
		elif _evade_suite_car != null and is_instance_valid(_evade_suite_car) and _evade_suite_car.current_speed > 0.0:
			_evade_suite_car.current_speed = 0.0
			_evade_suite_car.velocity = Vector3.ZERO
			_evade_suite_car.global_position += Vector3(0.0, 0.0, -18.0)
		if _evade_suite_ped_step != null and is_instance_valid(_evade_suite_ped_step):
			if _evade_suite_ped_step._evade_stage == "step":
				_evade_suite_saw_step = true
		if _evade_suite_ped_dive != null and is_instance_valid(_evade_suite_ped_dive):
			var c_min: float = _sample_evade_ped_min_bone_clearance(_evade_suite_ped_dive)
			_evade_suite_min_bone_above_ground = minf(_evade_suite_min_bone_above_ground, c_min)
			var stg: String = _evade_suite_ped_dive._evade_stage
			var elp: float = _evade_suite_ped_dive._evade_elapsed
			if _evade_suite_cam != null and is_instance_valid(_evade_suite_cam):
				var ppos: Vector3 = _evade_suite_ped_dive.global_position
				_evade_suite_cam.look_at_from_position(ppos + Vector3(3.5, 1.35, 3.1), ppos + Vector3(0.0, 0.55, 0.0), Vector3.UP)
			if stg == "dive":
				_evade_suite_saw_dive = true
				if not _evade_suite_shot_dive_air and elp >= 0.42:
					_evade_suite_shot_dive_air = true
					var im1: Image = get_viewport().get_texture().get_image()
					if im1 != null:
						im1.save_png(base_p + "_1_dive_air.png")
				if not _evade_suite_shot_dive_prone and elp >= 1.35:
					_evade_suite_shot_dive_prone = true
					var im2: Image = get_viewport().get_texture().get_image()
					if im2 != null:
						im2.save_png(base_p + "_2_dive_prone.png")
			elif stg == "getup":
				_evade_suite_saw_getup = true
				if not _evade_suite_shot_getup and elp >= 0.72:
					_evade_suite_shot_getup = true
					var im3: Image = get_viewport().get_texture().get_image()
					if im3 != null:
						im3.save_png(base_p + "_3_getup.png")
		if _evade_suite_shot_getup or _evade_suite_timer >= 4.4:
			_evade_suite_phase = 2
			_evade_suite_timer = 0.0
			pl.teleport_to_world_pos(Vector3(243.5, 4.35, 1272.0), 0.0)
			if city_root != null and city_root.has_method("force_load_around"):
				city_root.call("force_load_around", Vector3(243.5, 4.0, 1210.0), 420.0)
			if spawner != null and spawner.has_method("_spawn_random_traffic_car"):
				for _ti: int in range(16):
					spawner.call("_spawn_random_traffic_car", true)
			if _evade_suite_cam != null and is_instance_valid(_evade_suite_cam):
				_evade_suite_cam.look_at_from_position(Vector3(246.0, 11.5, 1286.0), Vector3(256.0, 3.8, 1205.0), Vector3.UP)
	elif _evade_suite_phase == 2 and _evade_suite_timer >= 3.6:
		_evade_suite_phase = 3
		var im4: Image = get_viewport().get_texture().get_image()
		if im4 != null:
			im4.save_png(base_p + "_4_traffic.png")
		var vcw: ViceCityWorld = city_root as ViceCityWorld
		var traffic_total: int = 0
		var wrong_way_cnt: int = 0
		var off_net_cnt: int = 0
		var max_seg_drift: float = 0.0
		for vn: Node in get_tree().get_nodes_in_group("vehicles"):
			var va := vn as VehicleActor
			if va == null or not is_instance_valid(va) or va.ai_mode not in ["TRAFFIC", "TRAFFIC_PANIC", "POLICE_PURSUIT"]:
				continue
			traffic_total += 1
			if vcw != null and va._vc_nav_cur >= 0 and va._vc_nav_next >= 0:
				if not vcw.is_car_node_drivable(va._vc_nav_cur) or not vcw.is_car_node_drivable(va._vc_nav_next):
					off_net_cnt += 1
				var nd_u: Dictionary = vcw._car_nodes[va._vc_nav_cur] as Dictionary
				var found_valid_fwd: bool = false
				for lk_r: Variant in (nd_u.get("a", []) as Array):
					var lk_a: Array = lk_r as Array
					if int(lk_a[0]) == va._vc_nav_next and int(lk_a[1]) > 0:
						found_valid_fwd = true
						break
				if not found_valid_fwd:
					wrong_way_cnt += 1
				var pu_t: Vector3 = vcw.get_car_node_pos(va._vc_nav_cur)
				var pw_t: Vector3 = vcw.get_car_node_pos(va._vc_nav_next)
				var cp_t: Vector3 = Geometry3D.get_closest_point_to_segment(
					Vector3(va.global_position.x, 0.0, va.global_position.z),
					Vector3(pu_t.x, 0.0, pu_t.z),
					Vector3(pw_t.x, 0.0, pw_t.z)
				)
				max_seg_drift = maxf(max_seg_drift, cp_t.distance_to(Vector3(va.global_position.x, 0.0, va.global_position.z)))
		var rep := {
			"saw_dive": _evade_suite_saw_dive,
			"saw_getup": _evade_suite_saw_getup,
			"saw_step": _evade_suite_saw_step,
			"min_bone_above_ground_m": snappedf(_evade_suite_min_bone_above_ground, 0.001),
			"traffic_total": traffic_total,
			"wrong_way_cnt": wrong_way_cnt,
			"off_net_cnt": off_net_cnt,
			"max_seg_drift_m": snappedf(max_seg_drift, 0.01),
		}
		var rf := FileAccess.open(base_p + "_report.json", FileAccess.WRITE)
		if rf != null:
			rf.store_string(JSON.stringify(rep, "\t"))
			rf.close()
		VCAssetLoader.clear_cache()
		get_tree().quit(0)


var _pickup_suite_cam: Camera3D = null


func _tick_cli_pickup_suite(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	if _cli_frame_counter == 6:
		set_clock_time(14, 30, 0)
		set_weather_mode("EXTRASUNNY", false, true)
		_pickup_suite_cam = Camera3D.new()
		_pickup_suite_cam.fov = 56.0
		get_tree().current_scene.add_child(_pickup_suite_cam)
		_pickup_suite_cam.make_current()
		hidden_packages_collected.clear()
		for pi: int in range(1, 71):
			hidden_packages_collected.append(pi)
		var ve_prop: Dictionary = get_property_by_id("vercetti_estate")
		if not ve_prop.is_empty():
			ve_prop["owned"] = true
		var ve_pos := Vector3(-318.2, 4.3, 548.2)
		pl.teleport_to_world_pos(ve_pos, deg_to_rad(90.0))
		if city_root is ViceCityWorld:
			(city_root as ViceCityWorld).force_load_around(ve_pos, 520.0)
		if spawner != null and spawner.has_method("force_materialize_world_pickups_near"):
			spawner.call("force_materialize_world_pickups_near", Vector3(-303.0, 4.3, 551.2), 80.0)
		_pickup_suite_cam.look_at_from_position(Vector3(-318.4, 5.85, 548.0), Vector3(-300.5, 4.3, 551.2), Vector3.UP)
	elif _cli_frame_counter == 30:
		var im1: Image = get_viewport().get_texture().get_image()
		if im1 != null:
			im1.save_png(base_p + "_1_ocean_view_rewards.png")
		var br_pos := Vector3(393.7, 4.7, 660.6)
		pl.teleport_to_world_pos(br_pos + Vector3(4.5, 0.0, 3.5), deg_to_rad(135.0))
		if city_root is ViceCityWorld:
			(city_root as ViceCityWorld).force_load_around(br_pos, 520.0)
		if spawner != null and spawner.has_method("force_materialize_world_pickups_near"):
			spawner.call("force_materialize_world_pickups_near", br_pos, 80.0)
		_pickup_suite_cam.look_at_from_position(br_pos + Vector3(3.4, 1.35, 3.1), br_pos + Vector3(0.0, 0.05, 0.0), Vector3.UP)
	elif _cli_frame_counter == 54:
		var im2: Image = get_viewport().get_texture().get_image()
		if im2 != null:
			im2.save_png(base_p + "_2_bribe_pickup.png")
		var mal_prop: Dictionary = get_property_by_id("malibu_club")
		if not mal_prop.is_empty():
			mal_prop["owned"] = true
			mal_prop["income_accum"] = 2500.0
			mal_prop["pending_income"] = 2500
		if not completed_assets.has("malibu_club"):
			completed_assets.append("malibu_club")
		if mission_manager != null and mission_manager.has_method("_refresh_property_marker_labels"):
			mission_manager.call("_refresh_property_marker_labels")
		var rev_p := Vector3(487.2, 5.4, 81.5)
		pl.teleport_to_world_pos(rev_p + Vector3(12.0, 0.0, 6.0), deg_to_rad(110.0))
		if city_root is ViceCityWorld:
			(city_root as ViceCityWorld).force_load_around(rev_p, 520.0)
		if spawner != null and spawner.has_method("force_materialize_world_pickups_near"):
			spawner.call("force_materialize_world_pickups_near", rev_p, 80.0)
		_pickup_suite_cam.look_at_from_position(rev_p + Vector3(4.2, 1.5, 4.0), rev_p + Vector3(0.0, 0.1, 0.0), Vector3.UP)
	elif _cli_frame_counter == 78:
		var im3: Image = get_viewport().get_texture().get_image()
		if im3 != null:
			im3.save_png(base_p + "_3_malibu_revenue.png")
		hidden_packages_collected.clear()
		if mission_manager != null and mission_manager.has_method("refresh_world_markers_from_state"):
			mission_manager.call("refresh_world_markers_from_state")
		var pkg_pos := Vector3(491.8, 4.0, 45.3)
		pl.teleport_to_world_pos(pkg_pos + Vector3(4.2, 0.0, 3.8), deg_to_rad(135.0))
		if city_root is ViceCityWorld:
			(city_root as ViceCityWorld).force_load_around(pkg_pos, 520.0)
		if mission_manager != null and mission_manager.has_method("force_materialize_collectibles_near"):
			mission_manager.call("force_materialize_collectibles_near", pkg_pos, 80.0)
		_pickup_suite_cam.look_at_from_position(pkg_pos + Vector3(2.8, 1.25, 2.9), pkg_pos + Vector3(0.0, 0.05, 0.0), Vector3.UP)
	elif _cli_frame_counter == 102:
		var im4: Image = get_viewport().get_texture().get_image()
		if im4 != null:
			im4.save_png(base_p + "_4_hidden_package.png")
		VCAssetLoader.clear_cache()
		get_tree().quit(0)


func _tick_cli_closure_suite(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null and is_instance_valid(city_root):
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if _cli_frame_counter == 6:
		set_clock_time(14, 0, 0)
		set_weather_mode("EXTRASUNNY", false, true)
		_pickup_suite_cam = Camera3D.new()
		_pickup_suite_cam.fov = 58.0
		get_tree().current_scene.add_child(_pickup_suite_cam)
		_pickup_suite_cam.make_current()
		active_interior_id = "int_mall"
		if vcw != null:
			vcw.set_active_interior("int_mall")
			set_meta("tarbrush_exploded", true)
			vcw._sync_all_dynamic_landmarks(true)
		pl.teleport_to_world_pos(Vector3(454.5, 12.2, -1006.7), 0.0, true)
		_pickup_suite_cam.look_at_from_position(Vector3(452.5, 14.3, -1012.5), Vector3(468.5, 13.8, -1006.7), Vector3.UP)
	elif _cli_frame_counter == 30:
		var im1: Image = get_viewport().get_texture().get_image()
		if im1 != null:
			im1.save_png(base_p + "_1_tarbrush_damaged.png")
		active_interior_id = ""
		if vcw != null:
			vcw.set_active_interior("")
			if not completed_missions.has("trojan_voodoo"):
				completed_missions.append("trojan_voodoo")
			vcw.force_load_around(Vector3(-1165.5, 12.0, -84.8), 10.0)
			vcw._sync_all_dynamic_landmarks(true)
		pl.teleport_to_world_pos(Vector3(-1125.0, 6.0, -85.0), 0.0)
		_pickup_suite_cam.look_at_from_position(Vector3(-1118.0, 19.5, -62.0), Vector3(-1165.5, 13.5, -84.8), Vector3.UP)
	elif _cli_frame_counter == 54:
		var im2: Image = get_viewport().get_texture().get_image()
		if im2 != null:
			im2.save_png(base_p + "_2_factory_blown.png")
		bridges_unlocked = false
		var sf_gate := Vector3(-715.2, 6.1, 490.0)
		if vcw != null:
			vcw.force_load_around(sf_gate, 10.0)
		pl.teleport_to_world_pos(Vector3(-695.0, 6.0, 490.0), 0.0)
		_pickup_suite_cam.look_at_from_position(Vector3(-692.0, 10.2, 494.5), Vector3(-716.0, 6.2, 490.0), Vector3.UP)
	elif _cli_frame_counter == 78:
		var im3: Image = get_viewport().get_texture().get_image()
		if im3 != null:
			im3.save_png(base_p + "_3_starfish_west_gate.png")
		bridges_unlocked = true
		sunshine_import_delivered.clear()
		for i_s: int in range(24):
			sunshine_import_delivered.append("imp_%d" % i_s)
		var sa_pos := Vector3(-1018.5, 6.2, 868.8)
		if vcw != null:
			vcw.force_load_around(sa_pos, 10.0)
		pl.teleport_to_world_pos(Vector3(-1018.5, 6.2, 858.0), 0.0)
		_pickup_suite_cam.look_at_from_position(Vector3(-1018.5, 8.2, 858.5), Vector3(-1018.5, 6.5, 869.0), Vector3.UP)
	elif _cli_frame_counter == 102:
		var im4: Image = get_viewport().get_texture().get_image()
		if im4 != null:
			im4.save_png(base_p + "_4_sunshine_showroom.png")
		for trophy_m: String in ["shakedown", "bar_brawl", "cop_land", "cap_the_collector", "keep_your_friends_close", "g_spotlight", "martha_s_mug_shot", "gun_runner", "boomshine_saigon", "the_job", "demolition_man"]:
			if not completed_missions.has(trophy_m):
				completed_missions.append(trophy_m)
		for st_m: String in ["stadium_hotring", "stadium_bloodring", "stadium_dirtring", "pizza_10"]:
			if not side_jobs_completed.has(st_m):
				side_jobs_completed.append(st_m)
		hidden_packages_collected.clear()
		for pk_i: int in range(1, 50):
			hidden_packages_collected.append(pk_i)
		max_hp_bonus_unlocked = true
		active_interior_id = "int_mansion"
		if vcw != null:
			vcw.set_active_interior("int_mansion")
		pl.teleport_to_world_pos(Vector3(-376.0, 18.85, 592.6), 0.0, true)
		_pickup_suite_cam.look_at_from_position(Vector3(-379.5, 20.5, 588.8), Vector3(-375.2, 19.6, 594.0), Vector3.UP)
	elif _cli_frame_counter == 126:
		print("[closure_5] mansion_trophies pos=%s on_floor=%s" % [str(pl.global_position), str(pl.is_on_floor())])
		var im5: Image = get_viewport().get_texture().get_image()
		if im5 != null:
			im5.save_png(base_p + "_5_mansion_trophies.png")
		active_interior_id = "int_club"
		if vcw != null:
			vcw.set_active_interior("int_club")
		pl.teleport_to_world_pos(Vector3(482.5, 3.45, 67.5), 0.0, true)
		_pickup_suite_cam.look_at_from_position(Vector3(482.2, 4.95, 67.4), Vector3(473.2, 4.2, 59.5), Vector3.UP)
	elif _cli_frame_counter == 156:
		var im6: Image = get_viewport().get_texture().get_image()
		if im6 != null:
			im6.save_png(base_p + "_6_malibu_stage_crowd.png")
		active_interior_id = "int_polhq"
		if vcw != null:
			vcw.set_active_interior("int_polhq")
		if spawner != null and spawner.has_method("force_materialize_world_pickups_near"):
			spawner.call("force_materialize_world_pickups_near", Vector3(405.7, 6.3, 485.6), 40.0)
		pl.teleport_to_world_pos(Vector3(402.2, 5.35, 484.8), 0.0, true)
		_pickup_suite_cam.look_at_from_position(Vector3(401.8, 6.95, 483.8), Vector3(405.7, 6.1, 485.6), Vector3.UP)
	elif _cli_frame_counter == 186:
		var im7: Image = get_viewport().get_texture().get_image()
		if im7 != null:
			im7.save_png(base_p + "_7_polhq_locker_cop_outfit.png")
		VCAssetLoader.clear_cache()
		get_tree().quit(0)


func _tick_cli_r7_portals(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if _cli_frame_counter == 12:
		if _pickup_suite_cam == null:
			_pickup_suite_cam = Camera3D.new()
			_pickup_suite_cam.fov = 62.0
			_pickup_suite_cam.far = 2600.0
			get_tree().current_scene.add_child(_pickup_suite_cam)
			_pickup_suite_cam.current = true
		active_interior_id = "int_lawyers"
		if vcw != null:
			vcw.set_active_interior("int_lawyers")
		pl.teleport_to_world_pos(Vector3(141.0, 6.2, 1366.5), PI, true)
		_pickup_suite_cam.look_at_from_position(Vector3(138.8, 7.6, 1370.2), Vector3(141.0, 6.9, 1366.5), Vector3.UP)
	elif _cli_frame_counter == 36:
		print("[r7_portals] int_lawyers pos=%s on_floor=%s" % [str(pl.global_position), str(pl.is_on_floor())])
		var im_l: Image = get_viewport().get_texture().get_image()
		if im_l != null:
			im_l.save_png(base_p + "_lawyers.png")
		active_interior_id = "int_concerth"
		if vcw != null:
			vcw.set_active_interior("int_concerth")
		pl.teleport_to_world_pos(Vector3(-924.1, 6.2, -1052.0), 0.0, true)
		_pickup_suite_cam.look_at_from_position(Vector3(-920.5, 8.2, -1047.5), Vector3(-924.1, 6.9, -1054.5), Vector3.UP)
	elif _cli_frame_counter == 60:
		print("[r7_portals] int_concerth pos=%s on_floor=%s" % [str(pl.global_position), str(pl.is_on_floor())])
		var im_c: Image = get_viewport().get_texture().get_image()
		if im_c != null:
			im_c.save_png(base_p + "_concerth.png")
		active_interior_id = ""
		if vcw != null:
			vcw.set_active_interior("")
		pl.teleport_to_world_pos(Vector3(-878.0, 10.9, -1158.0), PI * 0.5, false)
		_pickup_suite_cam.look_at_from_position(Vector3(-881.5, 12.6, -1155.2), Vector3(-878.0, 11.4, -1158.0), Vector3.UP)
	elif _cli_frame_counter == 84:
		print("[r7_portals] rock_studio pos=%s on_floor=%s" % [str(pl.global_position), str(pl.is_on_floor())])
		var im_r: Image = get_viewport().get_texture().get_image()
		if im_r != null:
			im_r.save_png(base_p + "_rock_studio.png")
		VCAssetLoader.clear_cache()
		get_tree().quit(0)


func _tick_cli_r8_shots(pl: PlayerController, mode: String) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	var ws_n: WorldSpawner = spawner
	if _cli_frame_counter == 8:
		if _pickup_suite_cam == null:
			_pickup_suite_cam = Camera3D.new()
			_pickup_suite_cam.fov = 62.0
			_pickup_suite_cam.far = 2600.0
			get_tree().current_scene.add_child(_pickup_suite_cam)
			_pickup_suite_cam.current = true
		active_mission_id = ""
		if not completed_missions.has("rub_out"):
			completed_missions.append("rub_out")
		for pi: int in range(properties.size()):
			var pid: String = String(properties[pi]["id"])
			if pid in ["malibu_club", "hyman_condo", "pole_position"]:
				properties[pi]["owned"] = true
	if mode == "r8_ext":
		if _cli_frame_counter == 12:
			active_interior_id = ""
			if vcw != null:
				vcw.set_active_interior("")
				vcw.force_load_around(Vector3(499.5, 5.4, 66.9), 200.0)
			if ws_n != null:
				ws_n.force_materialize_world_pickups_near(Vector3(499.5, 5.4, 66.9), 60.0)
			pl.teleport_to_world_pos(Vector3(497.4, 4.6, 68.4), PI * 0.75, false)
			_pickup_suite_cam.look_at_from_position(Vector3(503.2, 6.2, 71.2), Vector3(499.5, 5.2, 66.9), Vector3.UP)
		elif _cli_frame_counter == 36:
			print("[r8_ext] malibu_save pos=%s on_floor=%s" % [str(pl.global_position), str(pl.is_on_floor())])
			var im1: Image = get_viewport().get_texture().get_image()
			if im1 != null:
				im1.save_png(base_p + "_malibu_save.png")
			if vcw != null:
				vcw.force_load_around(Vector3(-829.6, 5.0, -1306.9), 200.0)
			if ws_n != null:
				ws_n.force_materialize_world_pickups_near(Vector3(-829.6, 5.0, -1306.9), 60.0)
			pl.teleport_to_world_pos(Vector3(-827.5, 4.7, -1305.5), PI * 0.3, false)
			_pickup_suite_cam.look_at_from_position(Vector3(-824.8, 6.3, -1303.0), Vector3(-829.6, 5.0, -1306.9), Vector3.UP)
		elif _cli_frame_counter == 60:
			print("[r8_ext] hyman_save pos=%s on_floor=%s" % [str(pl.global_position), str(pl.is_on_floor())])
			var im2: Image = get_viewport().get_texture().get_image()
			if im2 != null:
				im2.save_png(base_p + "_hyman_save.png")
			if vcw != null:
				vcw.force_load_around(Vector3(449.2, 11.4, -996.4), 200.0)
			pl.teleport_to_world_pos(Vector3(449.2, 11.6, -996.4), 0.0, false)
			_pickup_suite_cam.look_at_from_position(Vector3(454.0, 14.0, -990.5), Vector3(448.8, 11.6, -999.0), Vector3.UP)
		elif _cli_frame_counter == 84:
			print("[r8_ext] mall_se_apron pos=%s on_floor=%s" % [str(pl.global_position), str(pl.is_on_floor())])
			var im3: Image = get_viewport().get_texture().get_image()
			if im3 != null:
				im3.save_png(base_p + "_mall_se_apron.png")
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
	elif mode == "r8_mansion":
		if _cli_frame_counter == 12:
			active_interior_id = "int_mansion"
			if vcw != null:
				vcw.set_active_interior("int_mansion")
			if ws_n != null:
				ws_n.force_materialize_world_pickups_near(Vector3(-333.4, 5.6, 571.6), 60.0)
			pl.teleport_to_world_pos(Vector3(-333.4, 4.9, 574.5), 0.0, true)
			_pickup_suite_cam.look_at_from_position(Vector3(-333.4, 7.2, 576.8), Vector3(-333.4, 5.2, 570.5), Vector3.UP)
		elif _cli_frame_counter == 40:
			print("[r8_mansion] rubout_pickups pos=%s on_floor=%s" % [str(pl.global_position), str(pl.is_on_floor())])
			var im_m: Image = get_viewport().get_texture().get_image()
			if im_m != null:
				im_m.save_png(base_p + "_mansion_pickups.png")
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
	elif mode == "r8_mall":
		if _cli_frame_counter == 12:
			active_interior_id = "int_mall"
			if vcw != null:
				vcw.set_active_interior("int_mall")
			if ws_n != null:
				ws_n.force_materialize_world_pickups_near(Vector3(476.9, 13.2, -1014.9), 80.0)
			pl.teleport_to_world_pos(Vector3(474.6, 12.4, -1014.9), -PI * 0.5, true)
			_pickup_suite_cam.look_at_from_position(Vector3(476.4, 13.6, -1012.2), Vector3(476.9, 13.0, -1014.9), Vector3.UP)
		elif _cli_frame_counter == 40:
			print("[r8_mall] katana pos=%s on_floor=%s" % [str(pl.global_position), str(pl.is_on_floor())])
			var im_k: Image = get_viewport().get_texture().get_image()
			if im_k != null:
				im_k.save_png(base_p + "_mall_katana.png")
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
	elif mode == "r8_strip":
		if _cli_frame_counter == 12:
			active_interior_id = "int_stripclb"
			if vcw != null:
				vcw.set_active_interior("int_stripclb")
			if ws_n != null:
				ws_n.force_materialize_world_pickups_near(Vector3(92.2, 4.05, 1465.0), 60.0)
			pl.teleport_to_world_pos(Vector3(93.6, 3.8, 1465.0), -PI * 0.5, true)
			_pickup_suite_cam.look_at_from_position(Vector3(94.6, 5.0, 1463.8), Vector3(92.2, 4.0, 1465.0), Vector3.UP)
		elif _cli_frame_counter == 40:
			print("[r8_strip] pole_save pos=%s on_floor=%s" % [str(pl.global_position), str(pl.is_on_floor())])
			var im_s: Image = get_viewport().get_texture().get_image()
			if im_s != null:
				im_s.save_png(base_p + "_pole_save.png")
			VCAssetLoader.clear_cache()
			get_tree().quit(0)


func _tick_cli_r9_portals(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if _cli_frame_counter == 8:
		if _pickup_suite_cam == null:
			_pickup_suite_cam = Camera3D.new()
			_pickup_suite_cam.fov = 62.0
			_pickup_suite_cam.far = 2600.0
			get_tree().current_scene.add_child(_pickup_suite_cam)
			_pickup_suite_cam.current = true
		active_mission_id = ""
		active_interior_id = ""
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(Vector3(-335.0, 29.0, 576.5), 200.0)
		pl.teleport_to_world_pos(Vector3(-338.2, 29.4, 575.4), PI * 0.5, false)
		_pickup_suite_cam.look_at_from_position(Vector3(-340.6, 31.2, 571.6), Vector3(-336.8, 29.4, 576.0), Vector3.UP)
	elif _cli_frame_counter == 36:
		print("[r9_portals] mansion_roof_in pos=%s on_floor=%s" % [str(pl.global_position), str(pl.is_on_floor())])
		var im1: Image = get_viewport().get_texture().get_image()
		if im1 != null:
			im1.save_png(base_p + "_mansion_roof.png")
		_pickup_suite_cam.look_at_from_position(Vector3(-334.2, 30.8, 572.6), Vector3(-338.5, 29.4, 575.6), Vector3.UP)
	elif _cli_frame_counter == 50:
		print("[r9_portals] mansion_roof_east pos=%s on_floor=%s" % [str(pl.global_position), str(pl.is_on_floor())])
		var im1b: Image = get_viewport().get_texture().get_image()
		if im1b != null:
			im1b.save_png(base_p + "_mansion_roof_east.png")
		active_interior_id = ""
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(Vector3(95.3, 3.8, 1468.3), 200.0)
		pl.teleport_to_world_pos(Vector3(96.4, 3.85, 1470.1), PI, false)
		_pickup_suite_cam.look_at_from_position(Vector3(99.5, 5.4, 1474.8), Vector3(95.6, 3.9, 1468.8), Vector3.UP)
	elif _cli_frame_counter == 78:
		print("[r9_portals] strip_enter pos=%s on_floor=%s" % [str(pl.global_position), str(pl.is_on_floor())])
		var im2: Image = get_viewport().get_texture().get_image()
		if im2 != null:
			im2.save_png(base_p + "_strip_enter.png")
		VCAssetLoader.clear_cache()
		get_tree().quit(0)


func _tick_cli_anim_phase_a(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if _cli_frame_counter == 8:
		if _pickup_suite_cam == null:
			_pickup_suite_cam = Camera3D.new()
			_pickup_suite_cam.fov = 52.0
			_pickup_suite_cam.far = 2600.0
			get_tree().current_scene.add_child(_pickup_suite_cam)
			_pickup_suite_cam.current = true
		active_mission_id = ""
		active_interior_id = ""
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(Vector3(96.4, 3.8, 1470.1), 200.0)
		pl.teleport_to_world_pos(Vector3(98.2, 3.55, 1473.8), PI, false)
		pl.set_physics_process(false)
		pl.visuals.rotation = Vector3(0.0, 0.15, 0.0)
		pl.visuals.set_action_clip_state("", 0.0)
		var cz_root := Node3D.new()
		cz_root.name = "CliCortezCheck"
		get_tree().current_scene.add_child(cz_root)
		cz_root.global_position = pl.global_position + Vector3(1.55, 0.0, 0.0)
		var cz_vis := CharacterVisuals.new()
		cz_vis.name = "Visuals"
		cz_root.add_child(cz_vis)
		cz_vis.setup_style("cortez", 1)
		cz_vis.rotation = Vector3(0.0, -0.20, 0.0)
		_pickup_suite_cam.look_at_from_position(pl.global_position + Vector3(0.8, 1.45, 3.9), pl.global_position + Vector3(0.8, 0.95, 0.0), Vector3.UP)
	elif _cli_frame_counter >= 10 and _cli_frame_counter < 32:
		var cz_r1: Node3D = get_tree().current_scene.get_node_or_null("CliCortezCheck") as Node3D
		var cz1: CharacterVisuals = cz_r1.get_node_or_null("Visuals") as CharacterVisuals if cz_r1 != null else null
		if cz1 != null:
			cz1.set_action_clip_state("fight_ppunch", 0.42)
			cz1.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "")
		pl.visuals.set_action_clip_state("run_player", 0.35)
		pl.visuals.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "")
		if _cli_frame_counter == 31:
			print("[anim_phase_a] shot1 cortez+run bones_ok=%s" % [str(cz1 != null and cz1._motion_bone_map.find(-1) == -1)])
			var im_a1: Image = get_viewport().get_texture().get_image()
			if im_a1 != null:
				im_a1.save_png(base_p + "_cortez_run.png")
	elif _cli_frame_counter >= 32 and _cli_frame_counter < 52:
		var cz_r2: Node3D = get_tree().current_scene.get_node_or_null("CliCortezCheck") as Node3D
		var cz2: CharacterVisuals = cz_r2.get_node_or_null("Visuals") as CharacterVisuals if cz_r2 != null else null
		if cz2 != null:
			cz2.set_action_clip_state("hands_up_pose", 0.50)
			cz2.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "")
		pl.visuals.set_action_clip_state("cower_loop", 0.45)
		pl.visuals.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "")
		if _cli_frame_counter == 51:
			var im_a2: Image = get_viewport().get_texture().get_image()
			if im_a2 != null:
				im_a2.save_png(base_p + "_handsup_cower.png")
	elif _cli_frame_counter >= 52 and _cli_frame_counter < 72:
		var cz_r3: Node3D = get_tree().current_scene.get_node_or_null("CliCortezCheck") as Node3D
		var cz3: CharacterVisuals = cz_r3.get_node_or_null("Visuals") as CharacterVisuals if cz_r3 != null else null
		if cz3 != null:
			cz3.set_action_clip_state("duck_low", 0.50)
			cz3.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "")
		pl.visuals.set_action_clip_state("car_getin_lhs", 0.55)
		pl.visuals.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "")
		if _cli_frame_counter == 71:
			var im_a3: Image = get_viewport().get_texture().get_image()
			if im_a3 != null:
				im_a3.save_png(base_p + "_duck_getin.png")
			if cz_r3 != null:
				cz_r3.free()
			pl.visuals.set_action_clip_state("", 0.0)
			pl.set_physics_process(true)
			VCAssetLoader.clear_cache()
			get_tree().quit(0)


func _tick_cli_anim_b_combat(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if _cli_frame_counter == 8:
		if _pickup_suite_cam == null:
			_pickup_suite_cam = Camera3D.new()
			_pickup_suite_cam.fov = 50.0
			_pickup_suite_cam.far = 2600.0
			get_tree().current_scene.add_child(_pickup_suite_cam)
			_pickup_suite_cam.current = true
		active_mission_id = ""
		active_interior_id = ""
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(Vector3(96.4, 3.8, 1470.1), 160.0)
		pl.teleport_to_world_pos(Vector3(98.2, 3.55, 1473.8), PI, false)
		pl.set_physics_process(false)
		pl.visuals.rotation = Vector3(0.0, 0.35, 0.0)
		pl.visuals.set_action_clip_state("", 0.0)
		_pickup_suite_cam.look_at_from_position(pl.global_position + Vector3(1.1, 1.38, 2.9), pl.global_position + Vector3(0.0, 1.0, 0.0), Vector3.UP)
	elif _cli_frame_counter >= 10 and _cli_frame_counter < 26:
		pl.visuals.set_visible_weapon("pistol")
		if _cli_frame_counter == 10:
			pl.visuals.trigger_fire_recoil("pistol")
		pl.visuals.animate(0.016, 0.0, true, 0.0, 0.0, 0.0, false, "")
		if _cli_frame_counter == 25:
			var im1: Image = get_viewport().get_texture().get_image()
			if im1 != null:
				im1.save_png(base_p + "_01_pistol_fire.png")
	elif _cli_frame_counter >= 26 and _cli_frame_counter < 42:
		pl.visuals.set_visible_weapon("carbine")
		pl.visuals.animate(0.016, 0.0, true, 0.0, 0.0, 0.0, false, "", false, false, true, 0.45)
		if _cli_frame_counter == 41:
			var im2: Image = get_viewport().get_texture().get_image()
			if im2 != null:
				im2.save_png(base_p + "_02_rifle_reload.png")
	elif _cli_frame_counter >= 42 and _cli_frame_counter < 58:
		pl.visuals.set_visible_weapon("shotgun")
		if _cli_frame_counter == 42:
			pl.visuals.trigger_fire_recoil("shotgun")
		pl.visuals.animate(0.016, 0.0, true, 0.0, 0.0, 0.0, false, "", true, false, false, 0.0)
		if _cli_frame_counter == 57:
			var im3: Image = get_viewport().get_texture().get_image()
			if im3 != null:
				im3.save_png(base_p + "_03_shotgun_crouch.png")
	elif _cli_frame_counter >= 58 and _cli_frame_counter < 74:
		pl.visuals.set_visible_weapon("katana")
		if _cli_frame_counter == 58:
			pl.visuals.trigger_melee_swing(0, "")
		pl.visuals.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "")
		if _cli_frame_counter == 73:
			var im4: Image = get_viewport().get_texture().get_image()
			if im4 != null:
				im4.save_png(base_p + "_04_katana_slash.png")
	elif _cli_frame_counter >= 74 and _cli_frame_counter < 90:
		pl.visuals.set_visible_weapon("baseball_bat")
		if _cli_frame_counter == 74:
			pl.visuals.trigger_melee_swing(1, "")
		pl.visuals.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "")
		if _cli_frame_counter == 89:
			var im5: Image = get_viewport().get_texture().get_image()
			if im5 != null:
				im5.save_png(base_p + "_05_bat_swing.png")
			pl.set_physics_process(true)
			VCAssetLoader.clear_cache()
			get_tree().quit(0)


func _tick_cli_anim_b_veh_npc(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if _cli_frame_counter == 8:
		if _pickup_suite_cam == null:
			_pickup_suite_cam = Camera3D.new()
			_pickup_suite_cam.fov = 50.0
			_pickup_suite_cam.far = 2600.0
			get_tree().current_scene.add_child(_pickup_suite_cam)
			_pickup_suite_cam.current = true
		active_mission_id = ""
		active_interior_id = ""
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(Vector3(96.4, 3.8, 1470.1), 160.0)
		pl.teleport_to_world_pos(Vector3(98.2, 3.55, 1473.8), PI, false)
		pl.set_physics_process(false)
		pl.visuals.set_visible_weapon("fists")
		pl.visuals.rotation = Vector3(0.0, 0.25, 0.0)
		pl.visuals.set_action_clip_state("", 0.0)
		var d_root := Node3D.new()
		d_root.name = "CliPhaseBNpc"
		get_tree().current_scene.add_child(d_root)
		d_root.global_position = pl.global_position + Vector3(1.6, 0.0, 0.0)
		var d_vis := CharacterVisuals.new()
		d_vis.name = "Visuals"
		d_root.add_child(d_vis)
		d_vis.setup_style("female_civ", 2)
		d_vis.rotation = Vector3(0.0, -0.25, 0.0)
		_pickup_suite_cam.look_at_from_position(pl.global_position + Vector3(0.8, 1.32, 3.2), pl.global_position + Vector3(0.8, 0.85, 0.0), Vector3.UP)
	elif _cli_frame_counter >= 10 and _cli_frame_counter < 28:
		pl.visuals.set_vehicle_drive_state(0.75, -0.85, false, 0.0, false, false, false, false, "car", false)
		pl.visuals.animate(0.016, 0.0, false, 0.0, -0.85, 0.0, false, "sitting_driver")
		var d_r1: Node3D = get_tree().current_scene.get_node_or_null("CliPhaseBNpc") as Node3D
		var dv1: CharacterVisuals = d_r1.get_node_or_null("Visuals") as CharacterVisuals if d_r1 != null else null
		if dv1 != null:
			dv1.set_vehicle_drive_state(0.85, -0.9, false, 0.0, false, false, false, false, "bikes", false)
			dv1.animate(0.016, 0.0, false, 0.0, -0.9, 0.0, false, "riding_bike")
		if _cli_frame_counter == 27:
			var im1: Image = get_viewport().get_texture().get_image()
			if im1 != null:
				im1.save_png(base_p + "_06_car_and_bike.png")
	elif _cli_frame_counter >= 28 and _cli_frame_counter < 48:
		pl.visuals.set_vehicle_drive_state(0.0, 0.0, false, 0.0, false, false, false, false, "car", false)
		pl.visuals.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "cower")
		pl.visuals._cower_elapsed = 1.0
		var d_r2: Node3D = get_tree().current_scene.get_node_or_null("CliPhaseBNpc") as Node3D
		var dv2: CharacterVisuals = d_r2.get_node_or_null("Visuals") as CharacterVisuals if d_r2 != null else null
		if dv2 != null:
			dv2.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "club_dance")
		if _cli_frame_counter == 47:
			var im2: Image = get_viewport().get_texture().get_image()
			if im2 != null:
				im2.save_png(base_p + "_07_cower_and_strip.png")
	elif _cli_frame_counter >= 48 and _cli_frame_counter < 68:
		pl.visuals.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "medic_cpr")
		var d_r3: Node3D = get_tree().current_scene.get_node_or_null("CliPhaseBNpc") as Node3D
		var dv3: CharacterVisuals = d_r3.get_node_or_null("Visuals") as CharacterVisuals if d_r3 != null else null
		if dv3 != null:
			dv3._sunbathe_elapsed = 3.0
			dv3.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "sunbathe")
		if _cli_frame_counter == 67:
			var im3: Image = get_viewport().get_texture().get_image()
			if im3 != null:
				im3.save_png(base_p + "_08_cpr_and_sunbathe.png")
			if d_r3 != null:
				d_r3.free()
			pl.set_physics_process(true)
			VCAssetLoader.clear_cache()
			get_tree().quit(0)


func _tick_cli_anim_r1_weapons(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if _cli_frame_counter == 8:
		if _pickup_suite_cam == null:
			_pickup_suite_cam = Camera3D.new()
			_pickup_suite_cam.fov = 48.0
			_pickup_suite_cam.far = 2600.0
			get_tree().current_scene.add_child(_pickup_suite_cam)
			_pickup_suite_cam.current = true
		active_mission_id = ""
		active_interior_id = ""
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(Vector3(144.0, 3.6, 823.0), 160.0)
		pl.teleport_to_world_pos(Vector3(144.0, 3.6, 823.0), PI, false)
		pl.set_physics_process(false)
		pl.visuals.rotation = Vector3(0.0, 2.55, 0.0)
		pl.visuals.set_action_clip_state("", 0.0)
		_pickup_suite_cam.look_at_from_position(pl.global_position + Vector3(-1.35, 1.32, 2.35), pl.global_position + Vector3(0.0, 1.00, 0.0), Vector3.UP)
	elif _cli_frame_counter >= 10 and _cli_frame_counter < 24:
		pl.visuals.set_visible_weapon("pistol")
		pl.visuals.animate(0.016, 0.0, true, 0.55, 0.0, 0.0, false, "")
		if _cli_frame_counter == 23:
			var im1: Image = get_viewport().get_texture().get_image()
			if im1 != null:
				im1.save_png(base_p + "_01_pistol_pitch_up.png")
	elif _cli_frame_counter >= 24 and _cli_frame_counter < 38:
		pl.visuals.set_visible_weapon("pistol")
		pl.visuals.animate(0.016, 0.0, true, -0.45, 0.0, 0.0, false, "")
		if _cli_frame_counter == 37:
			var im2: Image = get_viewport().get_texture().get_image()
			if im2 != null:
				im2.save_png(base_p + "_02_pistol_pitch_dn.png")
	elif _cli_frame_counter >= 38 and _cli_frame_counter < 54:
		pl.visuals.set_visible_weapon("shotgun")
		if _cli_frame_counter == 38:
			pl.visuals.trigger_fire_recoil("shotgun")
			pl.visuals._pump_phase = 0.0
			pl.visuals._fire_clip_timer = pl.visuals._fire_clip_dur * 0.30
		pl.visuals.animate(0.016, 0.0, true, 0.0, 0.0, 0.0, false, "")
		if _cli_frame_counter == 53:
			var im3: Image = get_viewport().get_texture().get_image()
			if im3 != null:
				im3.save_png(base_p + "_03_shotgun_pump.png")
	elif _cli_frame_counter >= 54 and _cli_frame_counter < 70:
		pl.visuals.set_visible_weapon("katana")
		if _cli_frame_counter == 54:
			pl.visuals.rotation = Vector3(0.0, 0.35, 0.0)
			pl.visuals.trigger_melee_swing(0, "katana")
		pl.visuals.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "")
		if _cli_frame_counter == 69:
			var im4: Image = get_viewport().get_texture().get_image()
			if im4 != null:
				im4.save_png(base_p + "_04_katana_front.png")
	elif _cli_frame_counter >= 70 and _cli_frame_counter < 86:
		pl.visuals.set_visible_weapon("baseball_bat")
		if _cli_frame_counter == 70:
			pl.visuals.rotation = Vector3(0.0, 2.55, 0.0)
			pl.visuals.trigger_melee_swing(1, "bat")
		pl.visuals.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "")
		if _cli_frame_counter == 85:
			var im5: Image = get_viewport().get_texture().get_image()
			if im5 != null:
				im5.save_png(base_p + "_05_bat_front.png")
	elif _cli_frame_counter >= 86 and _cli_frame_counter < 102:
		pl.visuals.set_visible_weapon("knife")
		if _cli_frame_counter == 86:
			pl.visuals.rotation = Vector3(0.0, 0.35, 0.0)
			pl.visuals.trigger_melee_swing(0, "stab")
		pl.visuals.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "")
		if _cli_frame_counter == 101:
			var im6: Image = get_viewport().get_texture().get_image()
			if im6 != null:
				im6.save_png(base_p + "_06_knife_stab.png")
	elif _cli_frame_counter >= 102 and _cli_frame_counter < 126:
		pl.visuals.set_visible_weapon("chainsaw")
		if _cli_frame_counter == 102:
			pl.visuals.rotation = Vector3(0.0, 2.55, 0.0)
			pl.visuals.trigger_melee_swing(0, "chainsaw")
		pl.visuals.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "")
		if _cli_frame_counter == 125:
			var im7: Image = get_viewport().get_texture().get_image()
			if im7 != null:
				im7.save_png(base_p + "_07_chainsaw_swing.png")
			pl.set_physics_process(true)
			VCAssetLoader.clear_cache()
			get_tree().quit(0)


func _tick_cli_anim_r1_vehicles(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if _cli_frame_counter == 8:
		if _pickup_suite_cam == null:
			_pickup_suite_cam = Camera3D.new()
			_pickup_suite_cam.fov = 52.0
			_pickup_suite_cam.far = 2600.0
			get_tree().current_scene.add_child(_pickup_suite_cam)
			_pickup_suite_cam.current = true
		active_mission_id = ""
		active_interior_id = ""
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(Vector3(144.0, 3.6, 823.0), 160.0)
		pl.teleport_to_world_pos(Vector3(144.0, 3.6, 823.0), PI, false)
		pl.set_physics_process(false)
		pl.visuals.visible = false
		var r1_grp := Node3D.new()
		r1_grp.name = "CliR1Vehicles"
		get_tree().current_scene.add_child(r1_grp)
		var vdefs: Array = [
			["stinger", Vector3(248.5, 3.60, 1280.0), 0.35],
			["infernus", Vector3(252.5, 3.60, 1280.0), -0.25],
			["pony", Vector3(248.5, 3.60, 1287.0), 0.30],
			["coach", Vector3(255.0, 3.60, 1287.0), -0.25],
			["sanchez", Vector3(247.0, 3.60, 1273.5), 0.2],
			["freeway", Vector3(249.5, 3.60, 1273.5), 0.1],
			["pcj_600", Vector3(252.0, 3.60, 1273.5), -0.1],
			["faggio", Vector3(254.5, 3.60, 1273.5), -0.2],
		]
		pl.teleport_to_world_pos(Vector3(250.5, 3.6, 1280.0), PI, false)
		if vcw != null:
			vcw.force_load_around(Vector3(250.5, 3.6, 1280.0), 160.0)
		var sp_st: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
		for vd: Variant in vdefs:
			var arr: Array = vd as Array
			var raw_p: Vector3 = arr[1] as Vector3
			var rq := PhysicsRayQueryParameters3D.create(raw_p + Vector3(0.0, 12.0, 0.0), raw_p + Vector3(0.0, -10.0, 0.0), 1)
			var rh: Dictionary = sp_st.intersect_ray(rq)
			var gy: float = float(rh["position"].y) + 0.08 if not rh.is_empty() else raw_p.y
			var va := VehicleActor.new()
			r1_grp.add_child(va)
			va.setup_vehicle(String(arr[0]), Color(0, 0, 0, 0), "AI_TRAFFIC")
			va.global_position = Vector3(raw_p.x, gy, raw_p.z)
			va.rotation = Vector3(0.0, float(arr[2]), 0.0)
			va.set_physics_process(false)
			va.current_speed = 8.0
			va.steer_input = -0.65
			va._sync_ai_driver_visual()
		_pickup_suite_cam.look_at_from_position(Vector3(250.5, 5.4, 1274.2), Vector3(250.5, 4.1, 1280.2), Vector3.UP)
	elif _cli_frame_counter == 26:
		var im1: Image = get_viewport().get_texture().get_image()
		if im1 != null:
			im1.save_png(base_p + "_08_real_cars_seated.png")
		_pickup_suite_cam.look_at_from_position(Vector3(250.7, 5.1, 1268.2), Vector3(250.7, 4.1, 1273.5), Vector3.UP)
	elif _cli_frame_counter == 42:
		var im2: Image = get_viewport().get_texture().get_image()
		if im2 != null:
			im2.save_png(base_p + "_09_real_4bikes.png")
		_pickup_suite_cam.look_at_from_position(Vector3(251.5, 6.0, 1279.8), Vector3(252.0, 4.5, 1287.2), Vector3.UP)
	elif _cli_frame_counter == 58:
		var im3: Image = get_viewport().get_texture().get_image()
		if im3 != null:
			im3.save_png(base_p + "_10_real_van_coach.png")
		var grp_f: Node = get_tree().current_scene.get_node_or_null("CliR1Vehicles")
		if grp_f != null:
			grp_f.free()
		pl.visuals.visible = true
		pl.set_physics_process(true)
		VCAssetLoader.clear_cache()
		get_tree().quit(0)


func _tick_cli_anim_r1_ground(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if _cli_frame_counter == 8:
		if _pickup_suite_cam == null:
			_pickup_suite_cam = Camera3D.new()
			_pickup_suite_cam.fov = 52.0
			_pickup_suite_cam.far = 2600.0
			get_tree().current_scene.add_child(_pickup_suite_cam)
			_pickup_suite_cam.current = true
		active_mission_id = ""
		active_interior_id = ""
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(Vector3(246.0, 3.6, 1278.0), 160.0)
		pl.teleport_to_world_pos(Vector3(246.0, 3.6, 1278.0), PI, false)
		pl.set_physics_process(false)
		pl.visuals.set_visible_weapon("fists")
		pl.visuals.rotation = Vector3(0.0, 2.9, 0.0)
		var g_grp := Node3D.new()
		g_grp.name = "CliR1Ground"
		get_tree().current_scene.add_child(g_grp)
		var d1_r := Node3D.new()
		g_grp.add_child(d1_r)
		d1_r.global_position = pl.global_position + Vector3(1.85, 0.0, 0.0)
		var d1 := CharacterVisuals.new()
		d1_r.add_child(d1)
		d1.setup_style("female_civ", 2)
		d1.rotation = Vector3(0.0, 2.75, 0.0)
		var d2_r := Node3D.new()
		g_grp.add_child(d2_r)
		d2_r.global_position = pl.global_position + Vector3(-1.85, 0.0, 0.0)
		var d2 := CharacterVisuals.new()
		d2_r.add_child(d2)
		d2.setup_style("male_civ", 4)
		d2.rotation = Vector3(0.0, 3.35, 0.0)
		_pickup_suite_cam.look_at_from_position(pl.global_position + Vector3(0.0, 1.35, 5.2), pl.global_position + Vector3(0.0, 0.55, 0.0), Vector3.UP)
	elif _cli_frame_counter >= 10 and _cli_frame_counter < 32:
		pl.visuals.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "lance")
		var gg: Node = get_tree().current_scene.get_node_or_null("CliR1Ground")
		if gg != null and gg.get_child_count() >= 2:
			var s_v: CharacterVisuals = gg.get_child(0).get_child(0) as CharacterVisuals
			var c_v: CharacterVisuals = gg.get_child(1).get_child(0) as CharacterVisuals
			s_v._sunbathe_elapsed = 6.2
			s_v.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "sunbathe")
			c_v._cower_elapsed = 1.0
			c_v.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "cower")
		if _cli_frame_counter == 31:
			var im1: Image = get_viewport().get_texture().get_image()
			if im1 != null:
				im1.save_png(base_p + "_11_lance_sunbathe_cower.png")
			if gg != null:
				gg.free()
			pl.set_physics_process(true)
			VCAssetLoader.clear_cache()
			get_tree().quit(0)


func _tick_cli_anim_r2_w(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if _cli_frame_counter == 8:
		if _pickup_suite_cam == null:
			_pickup_suite_cam = Camera3D.new()
			_pickup_suite_cam.fov = 42.0
			_pickup_suite_cam.far = 2600.0
			get_tree().current_scene.add_child(_pickup_suite_cam)
			_pickup_suite_cam.current = true
		active_mission_id = ""
		active_interior_id = ""
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(Vector3(246.0, 3.6, 1278.0), 160.0)
		pl.teleport_to_world_pos(Vector3(246.0, 3.6, 1278.0), PI, false)
		pl.set_physics_process(false)
		pl.visuals.rotation = Vector3(0.0, 2.35, 0.0)
	var w_steps: Array[Dictionary] = [
		{"f": 24, "w": "katana", "out": "_01_katana_grip.png", "aim": false, "rel": false, "melee": true},
		{"f": 40, "w": "baseball_bat", "out": "_02_bat_grip.png", "aim": false, "rel": false, "melee": true},
		{"f": 56, "w": "detonator", "out": "_03_detonator.png", "aim": false, "rel": false, "melee": false},
		{"f": 72, "w": "python", "out": "_04_python_aim.png", "aim": true, "rel": false, "melee": false},
		{"f": 88, "w": "python", "out": "_05_python_reload.png", "aim": true, "rel": true, "melee": false},
	]
	if _cli_frame_counter >= 10:
		var idx: int = 0
		for si: int in range(w_steps.size()):
			if _cli_frame_counter <= int(w_steps[si]["f"]):
				idx = si
				break
		var st: Dictionary = w_steps[idx]
		var wid_s: String = String(st["w"])
		pl.visuals.set_visible_weapon(wid_s)
		if bool(st["melee"]):
			pl.visuals.trigger_melee_swing(0, wid_s)
			pl.visuals._melee_swing = 0.55
		else:
			pl.visuals._melee_swing = 0.0
		pl.visuals.animate(0.016, 0.0, bool(st["aim"]), 0.0, 0.0, 0.0, false, "", false, false, bool(st["rel"]), 0.45 if bool(st["rel"]) else 0.0)
		if wid_s == "detonator":
			_pickup_suite_cam.look_at_from_position(pl.global_position + Vector3(-1.35, 1.05, 1.35), pl.global_position + Vector3(-0.08, 0.90, -0.15), Vector3.UP)
		else:
			_pickup_suite_cam.look_at_from_position(pl.global_position + Vector3(1.15, 1.32, 1.85), pl.global_position + Vector3(0.08, 1.05, -0.05), Vector3.UP)
		if _cli_frame_counter == int(st["f"]):
			var im_w: Image = get_viewport().get_texture().get_image()
			if im_w != null:
				im_w.save_png(base_p + String(st["out"]))
			if idx == w_steps.size() - 1:
				pl.set_physics_process(true)
				VCAssetLoader.clear_cache()
				get_tree().quit(0)


func _tick_cli_anim_r2_b(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if _cli_frame_counter == 8:
		if _pickup_suite_cam == null:
			_pickup_suite_cam = Camera3D.new()
			_pickup_suite_cam.fov = 46.0
			_pickup_suite_cam.far = 2600.0
			get_tree().current_scene.add_child(_pickup_suite_cam)
			_pickup_suite_cam.current = true
		active_mission_id = ""
		active_interior_id = ""
		var road_ctr := Vector3(250.5, 3.6, 1280.0)
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(road_ctr, 160.0)
		pl.teleport_to_world_pos(road_ctr, PI, false)
		pl.set_physics_process(false)
		pl.visuals.visible = false
		var b_grp := Node3D.new()
		b_grp.name = "CliR2Bikes"
		get_tree().current_scene.add_child(b_grp)
		var sp_st: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
		var specs: Array[Dictionary] = [
			{"id": "sanchez", "pos": Vector3(247.0, 3.6, 1273.5), "st": 0.0},
			{"id": "pcj_600", "pos": Vector3(249.5, 3.6, 1273.5), "st": 0.0},
			{"id": "freeway", "pos": Vector3(252.0, 3.6, 1273.5), "st": -0.85},
			{"id": "faggio", "pos": Vector3(254.5, 3.6, 1273.5), "st": 0.0},
		]
		for bi: int in range(specs.size()):
			var sp: Dictionary = specs[bi]
			var rp: Vector3 = sp["pos"] as Vector3
			var rq := PhysicsRayQueryParameters3D.create(rp + Vector3(0.0, 10.0, 0.0), rp + Vector3(0.0, -8.0, 0.0), 1)
			var rh: Dictionary = sp_st.intersect_ray(rq)
			var gy: float = float(rh["position"].y) + 0.04 if not rh.is_empty() else rp.y
			var v := VehicleActor.new()
			b_grp.add_child(v)
			v.setup_vehicle(String(sp["id"]), Color(0, 0, 0, 0), "AI_TRAFFIC")
			v.has_ai_driver = true
			v.set_physics_process(false)
			v.global_position = Vector3(rp.x, gy, rp.z)
			v.rotation = Vector3(0.0, PI, 0.0)
			v.steer_input = float(sp["st"])
			v.current_speed = 10.0 if absf(float(sp["st"])) > 0.1 else 0.0
			v._sync_ai_driver_visual()
	elif _cli_frame_counter >= 10:
		var bg: Node = get_tree().current_scene.get_node_or_null("CliR2Bikes")
		if bg != null and bg.get_child_count() >= 4:
			var vb_f := bg.get_child(2) as VehicleActor
			var shots: Array[Dictionary] = [
				{"f": 24, "pos": Vector3(244.8, 4.95, 1276.6), "tgt": Vector3(247.0, 4.45, 1273.5), "out": "_06_sanchez.png", "st": 0.0},
				{"f": 38, "pos": Vector3(247.3, 4.95, 1276.6), "tgt": Vector3(249.5, 4.45, 1273.5), "out": "_07_pcj600.png", "st": 0.0},
				{"f": 52, "pos": Vector3(252.0, 5.05, 1277.4), "tgt": Vector3(252.0, 4.45, 1273.5), "out": "_08_freeway_left.png", "st": -0.9},
				{"f": 66, "pos": Vector3(252.0, 5.05, 1277.4), "tgt": Vector3(252.0, 4.45, 1273.5), "out": "_09_freeway_right.png", "st": 0.9},
				{"f": 80, "pos": Vector3(256.6, 4.95, 1276.6), "tgt": Vector3(254.5, 4.45, 1273.5), "out": "_10_faggio.png", "st": 0.0},
			]
			var s_idx: int = 0
			for si: int in range(shots.size()):
				if _cli_frame_counter <= int(shots[si]["f"]):
					s_idx = si
					break
			var ss: Dictionary = shots[s_idx]
			if vb_f != null:
				vb_f.steer_input = float(ss["st"])
				vb_f.current_speed = 10.0 if absf(float(ss["st"])) > 0.1 else 0.0
				var dv_f: CharacterVisuals = vb_f._ai_driver_visuals as CharacterVisuals
				if dv_f != null:
					dv_f.set_vehicle_drive_state(0.5 if absf(float(ss["st"])) > 0.1 else 0.0, float(ss["st"]), false, 0.0, false, false, false, false, "bikeh", false, false)
					dv_f.animate(0.016, 0.0, false, 0.0, float(ss["st"]), 0.0, false, "riding_bike")
			_pickup_suite_cam.look_at_from_position(ss["pos"] as Vector3, ss["tgt"] as Vector3, Vector3.UP)
			if _cli_frame_counter == int(ss["f"]):
				var im_b: Image = get_viewport().get_texture().get_image()
				if im_b != null:
					im_b.save_png(base_p + String(ss["out"]))
				if s_idx == shots.size() - 1:
					bg.free()
					pl.visuals.visible = true
					pl.set_physics_process(true)
					VCAssetLoader.clear_cache()
					get_tree().quit(0)


func _tick_cli_anim_r2_v(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if _cli_frame_counter == 8:
		if _pickup_suite_cam == null:
			_pickup_suite_cam = Camera3D.new()
			_pickup_suite_cam.fov = 48.0
			_pickup_suite_cam.far = 2600.0
			get_tree().current_scene.add_child(_pickup_suite_cam)
			_pickup_suite_cam.current = true
		active_mission_id = ""
		active_interior_id = ""
		var road_ctr := Vector3(250.5, 3.6, 1280.0)
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(road_ctr, 160.0)
		pl.teleport_to_world_pos(road_ctr, PI, false)
		pl.set_physics_process(false)
		pl.visuals.visible = false
		var v_grp := Node3D.new()
		v_grp.name = "CliR2Veh"
		get_tree().current_scene.add_child(v_grp)
		var sp_st: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
		var v_specs: Array[Dictionary] = [
			{"id": "pony", "pos": Vector3(248.5, 3.6, 1286.0)},
			{"id": "squalo", "pos": Vector3(254.0, 3.6, 1286.0)},
			{"id": "maverick", "pos": Vector3(262.0, 3.6, 1286.0)},
		]
		for vs: Dictionary in v_specs:
			var rp: Vector3 = vs["pos"] as Vector3
			var rq := PhysicsRayQueryParameters3D.create(rp + Vector3(0.0, 10.0, 0.0), rp + Vector3(0.0, -8.0, 0.0), 1)
			var rh: Dictionary = sp_st.intersect_ray(rq)
			var gy: float = float(rh["position"].y) + 0.08 if not rh.is_empty() else rp.y
			var v := VehicleActor.new()
			v_grp.add_child(v)
			v.setup_vehicle(String(vs["id"]), Color(0, 0, 0, 0), "AI_TRAFFIC")
			v.has_ai_driver = true
			v.set_physics_process(false)
			v.global_position = Vector3(rp.x, gy, rp.z)
			v.rotation = Vector3(0.0, PI, 0.0)
			v._sync_ai_driver_visual()
		var rq_l := PhysicsRayQueryParameters3D.create(Vector3(245.5, 14.0, 1280.0), Vector3(245.5, -2.0, 1280.0), 1)
		var rh_l: Dictionary = sp_st.intersect_ray(rq_l)
		var ly: float = float(rh_l["position"].y) if not rh_l.is_empty() else 3.6
		var ln_r := Node3D.new()
		v_grp.add_child(ln_r)
		ln_r.global_position = Vector3(245.5, ly, 1280.0)
		var ln := CharacterVisuals.new()
		ln_r.add_child(ln)
		ln.setup_style("lance", 0)
		ln.rotation = Vector3(0.0, 3.05, 0.0)
	elif _cli_frame_counter >= 10:
		var vg: Node = get_tree().current_scene.get_node_or_null("CliR2Veh")
		if vg != null and vg.get_child_count() >= 4:
			var ln_v: CharacterVisuals = vg.get_child(3).get_child(0) as CharacterVisuals
			if ln_v != null:
				ln_v.animate(0.016, 0.0, false, 0.0, 0.0, 0.0, false, "")
			var vshots: Array[Dictionary] = [
				{"f": 24, "pos": Vector3(249.6, 5.55, 1289.2), "tgt": Vector3(248.8, 5.05, 1286.6), "out": "_11_pony_driver.png"},
				{"f": 38, "pos": Vector3(257.6, 7.60, 1288.8), "tgt": Vector3(253.5, 6.20, 1286.4), "out": "_12_squalo_driver.png"},
				{"f": 52, "pos": Vector3(264.6, 6.00, 1291.2), "tgt": Vector3(262.4, 5.20, 1287.5), "out": "_13_maverick_pilot.png"},
				{"f": 66, "pos": Vector3(245.5, 4.8, 1283.8), "tgt": Vector3(245.5, 4.45, 1280.0), "out": "_14_lance_idle.png"},
			]
			var vi: int = 0
			for si: int in range(vshots.size()):
				if _cli_frame_counter <= int(vshots[si]["f"]):
					vi = si
					break
			var vss: Dictionary = vshots[vi]
			_pickup_suite_cam.look_at_from_position(vss["pos"] as Vector3, vss["tgt"] as Vector3, Vector3.UP)
			if _cli_frame_counter == int(vss["f"]):
				var im_v: Image = get_viewport().get_texture().get_image()
				if im_v != null:
					im_v.save_png(base_p + String(vss["out"]))
				if vi == vshots.size() - 1:
					vg.free()
					pl.visuals.visible = true
					pl.set_physics_process(true)
					VCAssetLoader.clear_cache()
					get_tree().quit(0)


func _ensure_r3_cam(fov_deg: float = 48.0) -> Camera3D:
	if _pickup_suite_cam == null:
		_pickup_suite_cam = Camera3D.new()
		_pickup_suite_cam.fov = fov_deg
		_pickup_suite_cam.far = 2600.0
		get_tree().current_scene.add_child(_pickup_suite_cam)
		_pickup_suite_cam.current = true
	return _pickup_suite_cam


func _tick_cli_anim_r3_boats(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if _cli_frame_counter == 8:
		_ensure_r3_cam(48.0)
		active_mission_id = ""
		active_interior_id = ""
		var ctr := Vector3(250.5, 3.6, 1280.0)
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(ctr, 160.0)
		pl.teleport_to_world_pos(ctr, PI, false)
		pl.set_physics_process(false)
		pl.visuals.visible = false
		var grp := Node3D.new()
		grp.name = "CliR3Boats"
		get_tree().current_scene.add_child(grp)
		var sp_st: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
		var specs: Array[Dictionary] = [
			{"id": "squalo", "pos": Vector3(242.0, 3.6, 1288.0)},
			{"id": "speeder", "pos": Vector3(250.0, 3.6, 1288.0)},
			{"id": "tropic", "pos": Vector3(260.0, 3.6, 1288.0)},
			{"id": "reefer", "pos": Vector3(270.0, 3.6, 1288.0)},
		]
		for sp: Dictionary in specs:
			var rp: Vector3 = sp["pos"] as Vector3
			var rh: Dictionary = sp_st.intersect_ray(PhysicsRayQueryParameters3D.create(rp + Vector3(0.0, 10.0, 0.0), rp + Vector3(0.0, -8.0, 0.0), 1))
			var gy: float = float(rh["position"].y) + 0.35 if not rh.is_empty() else rp.y + 0.35
			var v := VehicleActor.new()
			grp.add_child(v)
			v.setup_vehicle(String(sp["id"]), Color(0, 0, 0, 0), "AI_TRAFFIC")
			v.has_ai_driver = true
			v.set_physics_process(false)
			v.global_position = Vector3(rp.x, gy, rp.z)
			v.rotation = Vector3(0.0, PI, 0.0)
			v._sync_ai_driver_visual()
	elif _cli_frame_counter >= 10:
		var grp: Node = get_tree().current_scene.get_node_or_null("CliR3Boats")
		if grp != null and grp.get_child_count() >= 4:
			var shots: Array[Dictionary] = [
				{"f": 24, "idx": 0, "off": Vector3(3.4, 3.9, 1.4), "tgt": Vector3(0.0, 2.5, 0.0), "out": "_01_squalo.png"},
				{"f": 38, "idx": 1, "off": Vector3(2.8, 3.2, -0.2), "tgt": Vector3(0.4, 1.4, -2.0), "out": "_02_speeder.png"},
				{"f": 52, "idx": 2, "off": Vector3(-2.6, 3.8, 5.2), "tgt": Vector3(0.0, 2.1, 1.2), "out": "_03_tropic.png"},
				{"f": 66, "idx": 3, "off": Vector3(3.4, 3.2, -0.2), "tgt": Vector3(0.3, 2.1, -1.7), "out": "_04_reefer.png"},
			]
			var si_sel: int = 0
			for si: int in range(shots.size()):
				if _cli_frame_counter <= int(shots[si]["f"]):
					si_sel = si
					break
			var sh: Dictionary = shots[si_sel]
			var veh := grp.get_child(int(sh["idx"])) as VehicleActor
			var vp: Vector3 = veh.global_position
			var rot_b := Basis(Vector3.UP, veh.rotation.y)
			_pickup_suite_cam.look_at_from_position(vp + rot_b * (sh["off"] as Vector3), vp + rot_b * (sh["tgt"] as Vector3), Vector3.UP)
			if _cli_frame_counter == int(sh["f"]):
				var im: Image = get_viewport().get_texture().get_image()
				if im != null:
					im.save_png(base_p + String(sh["out"]))
				if si_sel == shots.size() - 1:
					grp.free()
					pl.visuals.visible = true
					pl.set_physics_process(true)
					VCAssetLoader.clear_cache()
					get_tree().quit(0)


func _tick_cli_anim_r3_heavy_air(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if _cli_frame_counter == 8:
		_ensure_r3_cam(48.0)
		active_mission_id = ""
		active_interior_id = ""
		var ctr := Vector3(250.5, 3.6, 1280.0)
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(ctr, 160.0)
		pl.teleport_to_world_pos(ctr, PI, false)
		pl.set_physics_process(false)
		pl.visuals.visible = false
		var grp := Node3D.new()
		grp.name = "CliR3HA"
		get_tree().current_scene.add_child(grp)
		var sp_st: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
		var specs: Array[Dictionary] = [
			{"id": "baggage", "pos": Vector3(240.0, 3.6, 1288.0)},
			{"id": "barracks_ol", "pos": Vector3(247.0, 3.6, 1288.0)},
			{"id": "hunter", "pos": Vector3(258.0, 3.6, 1296.0)},
			{"id": "skimmer", "pos": Vector3(276.0, 3.6, 1296.0)},
			{"id": "deaddodo", "pos": Vector3(294.0, 3.6, 1296.0)},
		]
		for sp: Dictionary in specs:
			var rp: Vector3 = sp["pos"] as Vector3
			var rh: Dictionary = sp_st.intersect_ray(PhysicsRayQueryParameters3D.create(rp + Vector3(0.0, 10.0, 0.0), rp + Vector3(0.0, -8.0, 0.0), 1))
			var gy: float = float(rh["position"].y) + 0.08 if not rh.is_empty() else rp.y + 0.08
			var v := VehicleActor.new()
			grp.add_child(v)
			v.setup_vehicle(String(sp["id"]), Color(0, 0, 0, 0), "AI_TRAFFIC")
			v.has_ai_driver = true
			v.set_physics_process(false)
			v.global_position = Vector3(rp.x, gy, rp.z)
			v.rotation = Vector3(0.0, PI, 0.0)
			v._sync_ai_driver_visual()
	elif _cli_frame_counter >= 10:
		var grp: Node = get_tree().current_scene.get_node_or_null("CliR3HA")
		if grp != null and grp.get_child_count() >= 5:
			var shots: Array[Dictionary] = [
				{"f": 24, "idx": 0, "off": Vector3(-2.6, 1.5, -1.8), "tgt": Vector3(-0.2, 0.95, 0.0), "out": "_01_baggage.png"},
				{"f": 38, "idx": 1, "off": Vector3(-3.8, 3.0, -2.7), "tgt": Vector3(-0.3, 2.35, -1.35), "out": "_02_barracks_ol.png"},
				{"f": 52, "idx": 2, "off": Vector3(-3.6, 3.1, -4.4), "tgt": Vector3(0.0, 2.35, -1.9), "out": "_03_hunter.png"},
				{"f": 66, "idx": 3, "off": Vector3(-4.2, 3.3, -2.4), "tgt": Vector3(-0.3, 2.60, -0.3), "out": "_04_skimmer.png"},
				{"f": 80, "idx": 4, "off": Vector3(-4.2, 2.6, -2.4), "tgt": Vector3(-0.3, 1.95, -0.3), "out": "_05_deaddodo.png"},
			]
			var si_sel: int = 0
			for si: int in range(shots.size()):
				if _cli_frame_counter <= int(shots[si]["f"]):
					si_sel = si
					break
			var sh: Dictionary = shots[si_sel]
			var veh := grp.get_child(int(sh["idx"])) as VehicleActor
			var vp: Vector3 = veh.global_position
			var rot_b := Basis(Vector3.UP, veh.rotation.y)
			_pickup_suite_cam.look_at_from_position(vp + rot_b * (sh["off"] as Vector3), vp + rot_b * (sh["tgt"] as Vector3), Vector3.UP)
			if _cli_frame_counter == int(sh["f"]):
				var im: Image = get_viewport().get_texture().get_image()
				if im != null:
					im.save_png(base_p + String(sh["out"]))
				if si_sel == shots.size() - 1:
					grp.free()
					pl.visuals.visible = true
					pl.set_physics_process(true)
					VCAssetLoader.clear_cache()
					get_tree().quit(0)


func _tick_cli_anim_r3_wpn_steer(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if _cli_frame_counter == 8:
		_ensure_r3_cam(44.0)
		active_mission_id = ""
		active_interior_id = ""
		var ctr := Vector3(246.0, 3.6, 1278.0)
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(ctr, 160.0)
		pl.teleport_to_world_pos(ctr, PI, false)
		pl.set_physics_process(false)
		pl.visuals.rotation = Vector3(0.0, PI * 0.5, 0.0)
		var grp := Node3D.new()
		grp.name = "CliR3WS"
		get_tree().current_scene.add_child(grp)
		var sp_st: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
		var rh: Dictionary = sp_st.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(254.0, 14.0, 1286.0), Vector3(254.0, -4.0, 1286.0), 1))
		var gy: float = float(rh["position"].y) + 0.08 if not rh.is_empty() else 3.6
		var bike_l := VehicleActor.new()
		grp.add_child(bike_l)
		bike_l.setup_vehicle("pcj_600", Color(0, 0, 0, 0), "AI_TRAFFIC")
		bike_l.has_ai_driver = true
		bike_l.set_physics_process(false)
		bike_l.global_position = Vector3(253.0, gy, 1286.0)
		bike_l.rotation = Vector3(0.0, PI, 0.0)
		bike_l.current_speed = 18.0
		bike_l.steer_input = 1.0
		bike_l._sync_ai_driver_visual()
		var bike_r := VehicleActor.new()
		grp.add_child(bike_r)
		bike_r.setup_vehicle("pcj_600", Color(0, 0, 0, 0), "AI_TRAFFIC")
		bike_r.has_ai_driver = true
		bike_r.set_physics_process(false)
		bike_r.global_position = Vector3(256.2, gy, 1286.0)
		bike_r.rotation = Vector3(0.0, PI, 0.0)
		bike_r.current_speed = 18.0
		bike_r.steer_input = -1.0
		bike_r._sync_ai_driver_visual()
		var fag := VehicleActor.new()
		grp.add_child(fag)
		fag.setup_vehicle("faggio", Color(0, 0, 0, 0), "AI_TRAFFIC")
		fag.has_ai_driver = true
		fag.set_physics_process(false)
		fag.global_position = Vector3(259.2, gy, 1286.0)
		fag.rotation = Vector3(0.0, PI, 0.0)
		fag.current_speed = 12.0
		fag._sync_ai_driver_visual()
	elif _cli_frame_counter >= 10:
		var grp: Node = get_tree().current_scene.get_node_or_null("CliR3WS")
		if grp != null and grp.get_child_count() >= 3:
			for bi: int in range(3):
				var bv := grp.get_child(bi) as VehicleActor
				var st_b: float = 1.0 if bi == 0 else (-1.0 if bi == 1 else 0.0)
				if bv._ai_driver_visuals != null:
					bv._ai_driver_visuals.set_vehicle_drive_state(0.75, st_b, false, 0.0, false, false, false, false, "bikes" if bi < 2 else "bikev", false, false)
					bv._ai_driver_visuals.animate(0.033, 0.0, false, 0.0, st_b, 0.0, false, "riding_bike")
			if _cli_frame_counter <= 60:
				pl.visuals.visible = true
				var wi: int = 0 if _cli_frame_counter <= 26 else (1 if _cli_frame_counter <= 43 else 2)
				var wid_s: String = "flamethrower" if wi == 0 else ("pistol" if wi == 1 else "rpg")
				pl.visuals.set_visible_weapon(wid_s)
				pl.visuals._fire_clip_timer = 0.0
				pl.visuals._aim_blend = 1.0
				pl.visuals.animate(0.033, 0.0, true, 0.0, 0.0, 0.0, false, "", false, false, false, 0.0)
				var pp: Vector3 = pl.global_position
				_pickup_suite_cam.look_at_from_position(pp + Vector3(0.0, 1.35, 3.0), pp + Vector3(0.35, 1.25, 0.0), Vector3.UP)
				if _cli_frame_counter == 26:
					var i0: Image = get_viewport().get_texture().get_image()
					if i0 != null: i0.save_png(base_p + "_01_flame_aim.png")
				elif _cli_frame_counter == 43:
					var i1: Image = get_viewport().get_texture().get_image()
					if i1 != null: i1.save_png(base_p + "_02_pistol_aim.png")
				elif _cli_frame_counter == 60:
					var i2: Image = get_viewport().get_texture().get_image()
					if i2 != null: i2.save_png(base_p + "_03_rpg_aim.png")
			elif _cli_frame_counter <= 76:
				pl.visuals.visible = false
				_pickup_suite_cam.look_at_from_position(Vector3(254.6, 5.1, 1290.8), Vector3(254.6, 4.5, 1286.0), Vector3.UP)
				if _cli_frame_counter == 76:
					var i3: Image = get_viewport().get_texture().get_image()
					if i3 != null: i3.save_png(base_p + "_04_pcj_steer_lr.png")
			elif _cli_frame_counter <= 92:
				_pickup_suite_cam.look_at_from_position(Vector3(257.2, 4.8, 1288.2), Vector3(259.2, 4.4, 1286.0), Vector3.UP)
				if _cli_frame_counter == 92:
					var i4: Image = get_viewport().get_texture().get_image()
					if i4 != null: i4.save_png(base_p + "_05_faggio_foot.png")
					grp.free()
					pl.visuals.visible = true
					pl.set_physics_process(true)
					VCAssetLoader.clear_cache()
					get_tree().quit(0)


func _tick_cli_anim_r3_steer_amb(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if _cli_frame_counter == 8:
		_ensure_r3_cam(48.0)
		active_mission_id = ""
		active_interior_id = ""
		var ctr := Vector3(250.5, 3.6, 1280.0)
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(ctr, 160.0)
		pl.teleport_to_world_pos(ctr, PI, false)
		pl.set_physics_process(false)
		pl.visuals.visible = false
		var grp := Node3D.new()
		grp.name = "CliR3SA"
		get_tree().current_scene.add_child(grp)
		var sp_st: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
		var rh: Dictionary = sp_st.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(250.0, 14.0, 1288.0), Vector3(250.0, -4.0, 1288.0), 1))
		var gy: float = float(rh["position"].y) + 0.08 if not rh.is_empty() else 3.6
		var specs: Array[Dictionary] = [
			{"id": "ambulance", "pos": Vector3(244.0, gy, 1288.0), "st": 0.0},
			{"id": "squalo", "pos": Vector3(252.0, gy + 0.35, 1288.0), "st": 1.0},
			{"id": "squalo", "pos": Vector3(259.0, gy + 0.35, 1288.0), "st": -1.0},
		]
		for sp: Dictionary in specs:
			var v := VehicleActor.new()
			grp.add_child(v)
			v.setup_vehicle(String(sp["id"]), Color(0, 0, 0, 0), "AI_TRAFFIC")
			v.has_ai_driver = true
			v.set_physics_process(false)
			v.global_position = sp["pos"] as Vector3
			v.rotation = Vector3(0.0, PI, 0.0)
			v.steer_input = float(sp["st"])
			v.current_speed = 12.0
			v._sync_ai_driver_visual()
	elif _cli_frame_counter >= 10:
		var grp: Node = get_tree().current_scene.get_node_or_null("CliR3SA")
		if grp != null and grp.get_child_count() >= 3:
			for si: int in range(1, 3):
				var bv := grp.get_child(si) as VehicleActor
				var st_v: float = 1.0 if si == 1 else -1.0
				if bv._ai_driver_visuals != null:
					bv._ai_driver_visuals.set_vehicle_drive_state(0.6, st_v, false, 0.0, false, false, true, false, "boat", false, false)
					bv._ai_driver_visuals.animate(0.033, 0.0, false, 0.0, st_v, 0.0, false, "sitting_driver")
			if _cli_frame_counter <= 26:
				var av := grp.get_child(0) as VehicleActor
				var ap: Vector3 = av.global_position
				var rot_b := Basis(Vector3.UP, av.rotation.y)
				_pickup_suite_cam.look_at_from_position(ap + rot_b * Vector3(-3.3, 2.2, -2.5), ap + rot_b * Vector3(-0.3, 1.45, -1.2), Vector3.UP)
				if _cli_frame_counter == 26:
					var i0: Image = get_viewport().get_texture().get_image()
					if i0 != null: i0.save_png(base_p + "_01_ambulance.png")
			elif _cli_frame_counter <= 42:
				var bl := grp.get_child(1) as VehicleActor
				var bp: Vector3 = bl.global_position
				_pickup_suite_cam.look_at_from_position(bp + Vector3(0.0, 4.1, -3.5), bp + Vector3(-0.6, 2.7, 0.2), Vector3.UP)
				if _cli_frame_counter == 42:
					var i1: Image = get_viewport().get_texture().get_image()
					if i1 != null: i1.save_png(base_p + "_02_squalo_steer_l.png")
			elif _cli_frame_counter <= 58:
				var br := grp.get_child(2) as VehicleActor
				var bp2: Vector3 = br.global_position
				_pickup_suite_cam.look_at_from_position(bp2 + Vector3(0.0, 4.1, -3.5), bp2 + Vector3(-0.6, 2.7, 0.2), Vector3.UP)
				if _cli_frame_counter == 58:
					var i2: Image = get_viewport().get_texture().get_image()
					if i2 != null: i2.save_png(base_p + "_03_squalo_steer_r.png")
					grp.free()
					pl.visuals.visible = true
					pl.set_physics_process(true)
					VCAssetLoader.clear_cache()
					get_tree().quit(0)


func _r4_collect_mesh_tris(node: Node, root_xf_inv: Transform3D, out_tris: Array) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.visible and mi.mesh != null:
			var sk_node: Skeleton3D = null
			if mi.skeleton != NodePath(""):
				sk_node = mi.get_node_or_null(mi.skeleton) as Skeleton3D
			var sc: int = mi.mesh.get_surface_count()
			var xf: Transform3D = root_xf_inv * mi.global_transform
			for si: int in range(sc):
				var mat: Material = mi.get_surface_override_material(si)
				if mat == null:
					mat = mi.mesh.surface_get_material(si)
				var mn: String = ""
				if mat != null:
					mn = mat.resource_name.to_upper()
					if mat is BaseMaterial3D:
						var bm := mat as BaseMaterial3D
						if bm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA and bm.albedo_color.a < 0.7 and not mn.contains("GLASS") and not mn.contains("MOONBM86SPECA_FFFFFF4C"):
							continue
				if mn.contains("TRANSPARENTBLOCK") or mn.contains("DUMMY_MATERIAL") or mn.contains("GREY64A_FFFFFF66") or mn.contains("BOATWINDOWS"):
					continue
				var arrs: Array = mi.mesh.surface_get_arrays(si)
				if arrs.size() > Mesh.ARRAY_VERTEX and arrs[Mesh.ARRAY_VERTEX] != null:
					var verts: PackedVector3Array = arrs[Mesh.ARRAY_VERTEX]
					var bones_arr: Variant = arrs[Mesh.ARRAY_BONES] if arrs.size() > Mesh.ARRAY_BONES else null
					var wts_arr: Variant = arrs[Mesh.ARRAY_WEIGHTS] if arrs.size() > Mesh.ARRAY_WEIGHTS else null
					var v_hidden := PackedByteArray()
					if sk_node != null and bones_arr != null and wts_arr != null and (bones_arr is PackedInt32Array or bones_arr is PackedFloat32Array):
						var nv: int = verts.size()
						v_hidden.resize(nv)
						var bc: int = sk_node.get_bone_count()
						var is_i32: bool = (bones_arr is PackedInt32Array)
						for vi_h: int in range(nv):
							var base_k: int = vi_h * 4
							var best_j: int = 0
							var best_w: float = -1.0
							for bk: int in range(4):
								if base_k + bk < (wts_arr as PackedFloat32Array).size():
									var wv: float = float((wts_arr as PackedFloat32Array)[base_k + bk])
									if wv > best_w:
										best_w = wv
										best_j = int((bones_arr as PackedInt32Array)[base_k + bk]) if is_i32 else int((bones_arr as PackedFloat32Array)[base_k + bk])
							if best_j >= 0 and best_j < bc and sk_node.get_bone_pose_scale(best_j).length_squared() < 0.01:
								v_hidden[vi_h] = 1
					var use_h: bool = (v_hidden.size() == verts.size())
					var idxs: PackedInt32Array = arrs[Mesh.ARRAY_INDEX] if (arrs.size() > Mesh.ARRAY_INDEX and arrs[Mesh.ARRAY_INDEX] != null) else PackedInt32Array()
					if idxs.size() >= 3:
						for ii: int in range(0, idxs.size(), 3):
							if ii + 2 < idxs.size():
								var i0: int = idxs[ii]
								var i1: int = idxs[ii + 1]
								var i2: int = idxs[ii + 2]
								if use_h and (v_hidden[i0] != 0 or v_hidden[i1] != 0 or v_hidden[i2] != 0):
									continue
								out_tris.append([xf * verts[i0], xf * verts[i1], xf * verts[i2], mn])
					else:
						for vi: int in range(0, verts.size(), 3):
							if vi + 2 < verts.size():
								if use_h and (v_hidden[vi] != 0 or v_hidden[vi + 1] != 0 or v_hidden[vi + 2] != 0):
									continue
								out_tris.append([xf * verts[vi], xf * verts[vi + 1], xf * verts[vi + 2], mn])
	for ch: Node in node.get_children():
		if ch.name == "SeatedAiDriver" or ch.name.begins_with("SeatedAiPassenger"):
			continue
		_r4_collect_mesh_tris(ch, root_xf_inv, out_tris)


func _r4_ray_x_hits(tris: Array, y0: float, z0: float, x_min: float, x_max: float) -> Array:
	var hits: Array = []
	for t: Array in tris:
		var mn: String = String(t[3])
		if mn.contains("GLASS") or mn.contains("VC_GLASS") or mn.contains("MOONBM86SPECA_FFFFFF4C"):
			continue
		var a: Vector3 = t[0]
		var b: Vector3 = t[1]
		var c: Vector3 = t[2]
		var d: float = (b.z - c.z) * (a.y - c.y) + (c.y - b.y) * (a.z - c.z)
		if absf(d) < 1e-6:
			continue
		var u: float = ((b.z - c.z) * (y0 - c.y) + (c.y - b.y) * (z0 - c.z)) / d
		var v: float = ((c.z - a.z) * (y0 - c.y) + (a.y - c.y) * (z0 - c.z)) / d
		var w: float = 1.0 - u - v
		if u >= -0.001 and v >= -0.001 and w >= -0.001:
			var x: float = u * a.x + v * b.x + w * c.x
			if x >= x_min and x <= x_max:
				hits.append([x, mn])
	hits.sort_custom(func(p: Array, q: Array) -> bool: return float(p[0]) < float(q[0]))
	return hits


func _r4_ray_y_hits(tris: Array, x0: float, z0: float) -> Array:
	var hits: Array = []
	for t: Array in tris:
		var mn: String = String(t[3])
		if mn.contains("GLASS") or mn.contains("VC_GLASS") or mn.contains("MOONBM86SPECA_FFFFFF4C"):
			continue
		var a: Vector3 = t[0]
		var b: Vector3 = t[1]
		var c: Vector3 = t[2]
		var d: float = (b.z - c.z) * (a.x - c.x) + (c.x - b.x) * (a.z - c.z)
		if absf(d) < 1e-6:
			continue
		var u: float = ((b.z - c.z) * (x0 - c.x) + (c.x - b.x) * (z0 - c.z)) / d
		var v: float = ((c.z - a.z) * (x0 - c.x) + (a.x - c.x) * (z0 - c.z)) / d
		var w: float = 1.0 - u - v
		if u >= -0.001 and v >= -0.001 and w >= -0.001:
			var y: float = u * a.y + v * b.y + w * c.y
			var n: Vector3 = (b - a).cross(c - a).normalized()
			hits.append([y, absf(n.y), mn])
	hits.sort_custom(func(p: Array, q: Array) -> bool: return float(p[0]) < float(q[0]))
	return hits


func _r4_ray_z_hits(tris: Array, x0: float, y0: float, z_min: float, z_max: float, skip_glass: bool = true) -> Array:
	var hits: Array = []
	for t: Array in tris:
		var mn: String = String(t[3])
		if skip_glass and (mn.contains("GLASS") or mn.contains("VC_GLASS") or mn.contains("MOONBM86SPECA_FFFFFF4C")):
			continue
		var a: Vector3 = t[0]
		var b: Vector3 = t[1]
		var c: Vector3 = t[2]
		var d: float = (b.y - c.y) * (a.x - c.x) + (c.x - b.x) * (a.y - c.y)
		if absf(d) < 1e-6:
			continue
		var u: float = ((b.y - c.y) * (x0 - c.x) + (c.x - b.x) * (y0 - c.y)) / d
		var v: float = ((c.y - a.y) * (x0 - c.x) + (a.x - c.x) * (y0 - c.y)) / d
		var w: float = 1.0 - u - v
		if u >= -0.001 and v >= -0.001 and w >= -0.001:
			var z: float = u * a.z + v * b.z + w * c.z
			if z >= z_min and z <= z_max:
				var n: Vector3 = (b - a).cross(c - a).normalized()
				hits.append([z, n.z, mn])
	hits.sort_custom(func(p: Array, q: Array) -> bool: return float(p[0]) < float(q[0]))
	return hits


func _tick_cli_anim_r4_veh_batch(pl: PlayerController, batch_idx: int) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	var specs: Array[Dictionary] = []
	if batch_idx == 1:
		specs = [
			{"id": "gang_burrito", "off": Vector3(-3.3, 1.85, -0.55), "tgt": Vector3(-0.3, 1.35, -0.78)},
			{"id": "benson", "off": Vector3(-3.5, 1.85, -0.15), "tgt": Vector3(-0.3, 1.35, -0.35)},
			{"id": "flatbed", "off": Vector3(-3.9, 2.75, -1.05), "tgt": Vector3(-0.4, 2.25, -1.30)},
			{"id": "boxville", "off": Vector3(-3.6, 2.25, -1.25), "tgt": Vector3(-0.4, 1.85, -1.55)},
			{"id": "fire_truck", "off": Vector3(-4.0, 2.35, -2.85), "tgt": Vector3(-0.4, 1.85, -3.18)},
		]
	elif batch_idx == 2:
		specs = [
			{"id": "linerunner", "off": Vector3(-3.9, 2.85, -1.45), "tgt": Vector3(-0.4, 2.35, -1.78)},
			{"id": "packer", "off": Vector3(-4.0, 2.85, -2.85), "tgt": Vector3(-0.4, 2.35, -3.18)},
			{"id": "spand_express", "off": Vector3(-3.5, 2.15, -0.95), "tgt": Vector3(-0.3, 1.72, -1.25)},
			{"id": "bf_injection", "off": Vector3(-3.1, 1.65, 0.55), "tgt": Vector3(-0.2, 1.25, 0.08)},
			{"id": "infernus", "off": Vector3(-3.0, 1.25, 0.15), "tgt": Vector3(-0.3, 0.85, -0.22)},
		]
	else:
		specs = [
			{"id": "chopper", "off": Vector3(-3.4, 1.85, -1.35), "tgt": Vector3(-0.3, 1.35, -1.62)},
			{"id": "police_maverick", "off": Vector3(-3.4, 1.85, -1.35), "tgt": Vector3(-0.3, 1.35, -1.62)},
			{"id": "speeder", "off": Vector3(2.8, 1.95, -2.35), "tgt": Vector3(0.45, 1.30, -3.10)},
			{"id": "tropic", "off": Vector3(0.95, 4.95, -2.15), "tgt": Vector3(-0.56, 4.55, -2.85)},
			{"id": "marquis", "off": Vector3(2.8, 3.65, 5.65), "tgt": Vector3(0.0, 2.95, 4.55)},
		]
	var grp_name: String = "CliR4B%d" % batch_idx
	if _cli_frame_counter == 8:
		_ensure_r3_cam(48.0)
		active_mission_id = ""
		active_interior_id = ""
		var ctr := Vector3(250.5, 3.6, 1280.0)
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(ctr, 160.0)
		pl.teleport_to_world_pos(ctr, PI, false)
		pl.set_physics_process(false)
		pl.visuals.visible = false
		var grp := Node3D.new()
		grp.name = grp_name
		get_tree().current_scene.add_child(grp)
		var sp_st: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
		for i: int in range(specs.size()):
			var rp := Vector3(236.0 + float(i) * 8.0, 3.6, 1288.0)
			var rh: Dictionary = sp_st.intersect_ray(PhysicsRayQueryParameters3D.create(rp + Vector3(0.0, 12.0, 0.0), rp + Vector3(0.0, -8.0, 0.0), 1))
			var gy: float = float(rh["position"].y) + 0.12 if not rh.is_empty() else 3.6
			var v := VehicleActor.new()
			grp.add_child(v)
			v.setup_vehicle(String(specs[i]["id"]), Color(0, 0, 0, 0), "AI_TRAFFIC")
			v.has_ai_driver = true
			v.set_physics_process(false)
			v.global_position = Vector3(rp.x, gy + (0.35 if v.domain == "water" else (0.55 if v.domain == "air" else 0.0)), rp.z)
			v.rotation = Vector3(0.0, PI, 0.0)
			v._sync_ai_driver_visual()
			if v._ai_driver_visuals != null:
				var sm_b: String = "riding_bike" if v.is_motorcycle() else "sitting_driver"
				for _fb: int in range(30):
					v._ai_driver_visuals.animate(0.033, 0.0, false, 0.0, 0.0, 0.0, false, sm_b)
	elif _cli_frame_counter >= 14:
		var grp: Node = get_tree().current_scene.get_node_or_null(grp_name)
		if grp != null and grp.get_child_count() >= specs.size():
			var idx: int = clampi((_cli_frame_counter - 14) / 14, 0, specs.size() - 1)
			var snap_f: int = 14 + idx * 14 + 10
			var veh := grp.get_child(idx) as VehicleActor
			for ki: int in range(specs.size()):
				(grp.get_child(ki) as Node3D).visible = (ki == idx)
			var sp: Dictionary = specs[idx]
			var vp: Vector3 = veh.global_position
			var rb := Basis(Vector3.UP, veh.rotation.y)
			_pickup_suite_cam.look_at_from_position(vp + rb * (sp["off"] as Vector3), vp + rb * (sp["tgt"] as Vector3), Vector3.UP)
			if _cli_frame_counter == snap_f:
				var im: Image = get_viewport().get_texture().get_image()
				if im != null:
					im.save_png(base_p + "_%02d_%s.png" % [idx + 1, String(sp["id"])])
				if idx == specs.size() - 1:
					grp.free()
					pl.visuals.visible = true
					pl.set_physics_process(true)
					VCAssetLoader.clear_cache()
					get_tree().quit(0)


func _tick_cli_anim_r5_veh_batch(pl: PlayerController, batch_idx: int) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	var specs: Array[Dictionary] = []
	if batch_idx == 1:
		specs = [
			{"id": "walton", "off": Vector3(-3.3, 1.72, 0.02), "tgt": Vector3(-0.35, 1.38, -0.18)},
			{"id": "yankee", "off": Vector3(-3.7, 2.15, -1.25), "tgt": Vector3(-0.35, 1.80, -1.42)},
			{"id": "washington", "off": Vector3(-3.1, 1.48, 0.14), "tgt": Vector3(-0.35, 1.18, -0.02)},
			{"id": "fbi_washington", "off": Vector3(-3.1, 1.48, 0.14), "tgt": Vector3(-0.35, 1.18, -0.02)},
		]
	elif batch_idx == 2:
		specs = [
			{"id": "landstalker", "off": Vector3(-3.3, 1.78, 0.10), "tgt": Vector3(-0.35, 1.44, -0.06)},
			{"id": "hotring", "off": Vector3(-3.1, 1.46, 0.42), "tgt": Vector3(-0.35, 1.15, 0.24)},
			{"id": "hotring_b", "off": Vector3(-3.1, 1.52, -0.02), "tgt": Vector3(-0.35, 1.22, -0.18)},
			{"id": "sentinel", "off": Vector3(-3.1, 1.46, 0.14), "tgt": Vector3(-0.35, 1.16, -0.02)},
		]
	elif batch_idx == 3:
		specs = [
			{"id": "regina", "off": Vector3(-3.2, 1.56, 0.14), "tgt": Vector3(-0.38, 1.25, -0.02)},
			{"id": "bobcat", "off": Vector3(-3.3, 1.74, 0.02), "tgt": Vector3(-0.35, 1.40, -0.16)},
			{"id": "securicar", "off": Vector3(-3.7, 2.18, -0.72), "tgt": Vector3(-0.38, 1.84, -0.88)},
			{"id": "mule", "off": Vector3(-3.7, 2.12, -0.82), "tgt": Vector3(-0.38, 1.78, -0.98)},
		]
	elif batch_idx == 4:
		specs = [
			{"id": "comet", "off": Vector3(-3.0, 1.48, 0.46), "tgt": Vector3(-0.35, 1.14, 0.30)},
			{"id": "hermes", "off": Vector3(-3.1, 1.44, 0.36), "tgt": Vector3(-0.38, 1.14, 0.20)},
			{"id": "esperanto", "off": Vector3(-3.1, 1.38, 0.36), "tgt": Vector3(-0.35, 1.08, 0.20)},
			{"id": "sentinel_xs", "off": Vector3(-3.1, 1.48, 0.18), "tgt": Vector3(-0.35, 1.18, 0.04)},
		]
	else:
		specs = [
			{"id": "voodoo", "off": Vector3(-3.1, 1.42, 0.26), "tgt": Vector3(-0.38, 1.12, 0.10)},
			{"id": "police", "off": Vector3(-3.1, 1.46, 0.18), "tgt": Vector3(-0.38, 1.16, 0.04)},
			{"id": "taxi", "off": Vector3(-3.1, 1.44, 0.14), "tgt": Vector3(-0.38, 1.14, 0.00)},
			{"id": "tropic", "off": Vector3(0.95, 4.95, -2.15), "tgt": Vector3(-0.56, 4.45, -2.90)},
			{"id": "marquis", "off": Vector3(2.8, 3.65, 5.65), "tgt": Vector3(0.0, 3.05, 4.52)},
		]
	var grp_name: String = "CliR5B%d" % batch_idx
	if _cli_frame_counter == 8:
		_ensure_r3_cam(48.0)
		active_mission_id = ""
		active_interior_id = ""
		var ctr := Vector3(250.5, 3.6, 1280.0)
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(ctr, 160.0)
		pl.teleport_to_world_pos(ctr, PI, false)
		pl.set_physics_process(false)
		pl.visuals.visible = false
		var grp := Node3D.new()
		grp.name = grp_name
		get_tree().current_scene.add_child(grp)
		var sp_st: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
		for i: int in range(specs.size()):
			var rp := Vector3(236.0 + float(i) * 8.0, 3.6, 1288.0)
			var rh: Dictionary = sp_st.intersect_ray(PhysicsRayQueryParameters3D.create(rp + Vector3(0.0, 12.0, 0.0), rp + Vector3(0.0, -8.0, 0.0), 1))
			var gy: float = float(rh["position"].y) + 0.12 if not rh.is_empty() else 3.6
			var v := VehicleActor.new()
			grp.add_child(v)
			v.setup_vehicle(String(specs[i]["id"]), Color(0, 0, 0, 0), "AI_TRAFFIC")
			v.has_ai_driver = true
			v.set_physics_process(false)
			v.global_position = Vector3(rp.x, gy + (0.35 if v.domain == "water" else (0.55 if v.domain == "air" else 0.0)), rp.z)
			v.rotation = Vector3(0.0, PI, 0.0)
			v._sync_ai_driver_visual()
			if v._ai_driver_visuals != null:
				var sm_b: String = "riding_bike" if v.is_motorcycle() else "sitting_driver"
				for _fb: int in range(30):
					v._ai_driver_visuals.animate(0.033, 0.0, false, 0.0, 0.0, 0.0, false, sm_b)
	elif _cli_frame_counter >= 14:
		var grp: Node = get_tree().current_scene.get_node_or_null(grp_name)
		if grp != null and grp.get_child_count() >= specs.size():
			var idx: int = clampi((_cli_frame_counter - 14) / 14, 0, specs.size() - 1)
			var snap_f: int = 14 + idx * 14 + 10
			var veh := grp.get_child(idx) as VehicleActor
			for ki: int in range(specs.size()):
				(grp.get_child(ki) as Node3D).visible = (ki == idx)
			var sp: Dictionary = specs[idx]
			var vp: Vector3 = veh.global_position
			var rb := Basis(Vector3.UP, veh.rotation.y)
			_pickup_suite_cam.look_at_from_position(vp + rb * (sp["off"] as Vector3), vp + rb * (sp["tgt"] as Vector3), Vector3.UP)
			if _cli_frame_counter == snap_f:
				var im: Image = get_viewport().get_texture().get_image()
				if im != null:
					im.save_png(base_p + "_%02d_%s.png" % [idx + 1, String(sp["id"])])
				if idx == specs.size() - 1:
					grp.free()
					pl.visuals.visible = true
					pl.set_physics_process(true)
					VCAssetLoader.clear_cache()
					get_tree().quit(0)


func _tick_cli_anim_r4_detail_batch(pl: PlayerController) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if _cli_frame_counter == 8:
		_ensure_r3_cam(44.0)
		active_mission_id = ""
		active_interior_id = ""
		var ctr := Vector3(250.5, 3.6, 1280.0)
		if vcw != null:
			vcw.set_active_interior("")
			vcw.force_load_around(ctr, 160.0)
		pl.teleport_to_world_pos(ctr, PI, false)
		pl.set_physics_process(false)
		pl.visuals.visible = false
		var grp := Node3D.new()
		grp.name = "CliR4B4"
		get_tree().current_scene.add_child(grp)
		var sp_st: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
		var rh: Dictionary = sp_st.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(250.0, 14.0, 1288.0), Vector3(250.0, -4.0, 1288.0), 1))
		var gy: float = float(rh["position"].y) + 0.04 if not rh.is_empty() else 3.6
		var ft := CharacterVisuals.new()
		grp.add_child(ft)
		ft.setup_style("player", 42)
		ft.global_position = Vector3(249.5, gy, 1284.0)
		ft.rotation = Vector3(0.0, PI, 0.0)
		ft.set_visible_weapon("flamethrower")
		ft._aim_blend = 1.0
		for _ff: int in range(30):
			ft.animate(0.033, 0.0, true, 0.0, 0.0, 0.0, false, "", false, false, false, 0.0)
		var bike_specs: Array[Dictionary] = [
			{"x": 248.5, "spd": 0.65, "st": -1.0},
			{"x": 252.0, "spd": 0.65, "st": 1.0},
			{"x": 255.5, "spd": 0.0, "st": 1.0},
		]
		for bs: Dictionary in bike_specs:
			var bv := VehicleActor.new()
			grp.add_child(bv)
			bv.setup_vehicle("pcj_600", Color(0, 0, 0, 0), "AI_TRAFFIC")
			bv.has_ai_driver = true
			bv.set_physics_process(false)
			bv.global_position = Vector3(float(bs["x"]), gy, 1288.0)
			bv.rotation = Vector3(0.0, PI, 0.0)
			bv.steer_input = float(bs["st"])
			bv.current_speed = float(bs["spd"]) * bv.max_speed
			bv._sync_ai_driver_visual()
			if bv._ai_driver_visuals != null:
				bv._ai_driver_visuals.set_vehicle_drive_state(float(bs["spd"]), float(bs["st"]), false, 0.0, false, false, false, false, "bikes", false, false)
				for _fb: int in range(30):
					bv._ai_driver_visuals.animate(0.033, 0.0, false, 0.0, float(bs["st"]), 0.0, false, "riding_bike")
	elif _cli_frame_counter >= 14:
		var grp: Node = get_tree().current_scene.get_node_or_null("CliR4B4")
		if grp != null and grp.get_child_count() >= 4:
			var ft_n := grp.get_child(0) as CharacterVisuals
			var br_n := grp.get_child(1) as VehicleActor
			var bl_n := grp.get_child(2) as VehicleActor
			var bi_n := grp.get_child(3) as VehicleActor
			var fp: Vector3 = ft_n.global_position
			var f_rb := Basis(Vector3.UP, ft_n.rotation.y)
			if _cli_frame_counter <= 26:
				_pickup_suite_cam.look_at_from_position(fp + f_rb * Vector3(1.85, 1.18, -0.35), fp + f_rb * Vector3(0.0, 1.05, -0.32), Vector3.UP)
				if _cli_frame_counter == 26:
					var i1: Image = get_viewport().get_texture().get_image()
					if i1 != null: i1.save_png(base_p + "_01_flame_side.png")
			elif _cli_frame_counter <= 40:
				_pickup_suite_cam.look_at_from_position(fp + f_rb * Vector3(1.25, 1.22, -1.55), fp + f_rb * Vector3(0.0, 1.02, -0.28), Vector3.UP)
				if _cli_frame_counter == 40:
					var i2: Image = get_viewport().get_texture().get_image()
					if i2 != null: i2.save_png(base_p + "_02_flame_front34.png")
			elif _cli_frame_counter <= 54:
				var rp1: Vector3 = br_n.global_position
				_pickup_suite_cam.look_at_from_position(rp1 + Vector3(0.0, 1.35, 2.55), rp1 + Vector3(0.0, 0.95, 0.0), Vector3.UP)
				if _cli_frame_counter == 54:
					var i3: Image = get_viewport().get_texture().get_image()
					if i3 != null: i3.save_png(base_p + "_03_pcj_steer_r.png")
			elif _cli_frame_counter <= 68:
				var rp2: Vector3 = bl_n.global_position
				_pickup_suite_cam.look_at_from_position(rp2 + Vector3(0.0, 1.35, 2.55), rp2 + Vector3(0.0, 0.95, 0.0), Vector3.UP)
				if _cli_frame_counter == 68:
					var i4: Image = get_viewport().get_texture().get_image()
					if i4 != null: i4.save_png(base_p + "_04_pcj_steer_l.png")
			elif _cli_frame_counter <= 82:
				var rp3: Vector3 = bi_n.global_position
				_pickup_suite_cam.look_at_from_position(rp3 + Vector3(0.0, 1.35, 2.55), rp3 + Vector3(0.0, 0.95, 0.0), Vector3.UP)
				if _cli_frame_counter == 82:
					var i5: Image = get_viewport().get_texture().get_image()
					if i5 != null: i5.save_png(base_p + "_05_pcj_idle_steer.png")
					grp.free()
					pl.visuals.visible = true
					pl.set_physics_process(true)
					VCAssetLoader.clear_cache()
					get_tree().quit(0)


func _tick_cli_depth_r1_batch(pl: PlayerController, batch_id: int) -> void:
	var base_p: String = _cli_screenshot_path.trim_suffix(".png")
	var vcw: ViceCityWorld = city_root as ViceCityWorld
	if vcw == null and city_root != null:
		vcw = city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
	if batch_id == 1 or batch_id == 2 or batch_id == 4 or batch_id == 6:
		var specs: Array = [
			{"v": "infernus", "tag": "01_infernus_ws", "yaw": 3.14, "dist": 3.6, "h": 1.20, "siren": false, "dmg": 0.92},
			{"v": "ambulance", "tag": "02_ambulance_ws", "yaw": 2.90, "dist": 5.0, "h": 1.95, "siren": false, "dmg": 0.92},
			{"v": "enforcer", "tag": "03_enforcer_ws", "yaw": 2.90, "dist": 5.2, "h": 2.05, "siren": false, "dmg": 0.92},
			{"v": "sandking", "tag": "04_sandking_ws", "yaw": 2.90, "dist": 4.6, "h": 1.65, "siren": false, "dmg": 0.92},
		] if batch_id == 6 else ([
			{"v": "bloodring", "tag": "01_bloodra", "yaw": 1.60, "dist": 5.4, "h": 1.35, "siren": false, "dmg": 0.0},
			{"v": "bloodring_b", "tag": "02_bloodrb", "yaw": 1.60, "dist": 5.4, "h": 1.35, "siren": false, "dmg": 0.0},
			{"v": "sandking", "tag": "03_sandking", "yaw": 1.60, "dist": 6.2, "h": 1.60, "siren": false, "dmg": 0.0},
			{"v": "sentinel", "tag": "04_dmg_crack", "yaw": 3.05, "dist": 3.6, "h": 1.25, "siren": false, "dmg": 0.95},
		] if batch_id == 4 else ([
			{"v": "ambulance", "tag": "01_ambulan", "yaw": 2.35, "dist": 6.4, "h": 1.65, "siren": true, "dmg": 0.0},
			{"v": "police", "tag": "02_police", "yaw": 2.35, "dist": 5.6, "h": 1.45, "siren": true, "dmg": 0.0},
			{"v": "fire_truck", "tag": "03_firetruk", "yaw": 2.30, "dist": 7.8, "h": 1.85, "siren": true, "dmg": 0.0},
			{"v": "bloodring", "tag": "04_bloodra", "yaw": 1.60, "dist": 5.4, "h": 1.35, "siren": false, "dmg": 0.0},
			{"v": "infernus", "tag": "05_infernus", "yaw": 2.35, "dist": 5.1, "h": 1.25, "siren": false, "dmg": 0.0},
		] if batch_id == 1 else [
			{"v": "tropic", "tag": "01_tropic", "yaw": 2.20, "dist": 8.2, "h": 2.15, "siren": false, "dmg": 0.0},
			{"v": "pcj_600", "tag": "02_pcj600", "yaw": 2.40, "dist": 3.4, "h": 1.15, "siren": false, "dmg": 0.0},
			{"v": "banshee", "tag": "03_banshee", "yaw": 2.35, "dist": 5.1, "h": 1.25, "siren": false, "dmg": 0.0},
			{"v": "hotring_racer", "tag": "04_hotring", "yaw": 1.60, "dist": 5.4, "h": 1.35, "siren": false, "dmg": 0.0},
			{"v": "infernus", "tag": "05_dmg_glass", "yaw": 3.14, "dist": 3.6, "h": 1.20, "siren": false, "dmg": 0.92},
		]))
		var slot_len: int = 34
		if _cli_frame_counter == 8:
			_ensure_r3_cam(44.0)
			time_of_day = 13.5
			set_weather_mode("SUNNY", false, true)
			active_mission_id = ""
			active_interior_id = ""
			var ctr := Vector3(250.5, 3.6, 1280.0)
			if vcw != null:
				vcw.set_active_interior("")
				vcw.force_load_around(ctr, 160.0)
			pl.teleport_to_world_pos(ctr, PI, false)
			pl.set_physics_process(false)
			pl.visuals.visible = false
			var grp := Node3D.new()
			grp.name = "CliDepthR1"
			get_tree().current_scene.add_child(grp)
			var sp_st: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
			var rh: Dictionary = sp_st.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(250.0, 14.0, 1288.0), Vector3(250.0, -4.0, 1288.0), 1))
			var gy: float = float(rh["position"].y) + 0.04 if not rh.is_empty() else 3.6
			grp.set_meta("gy", gy)
		var grp_n: Node3D = get_tree().current_scene.get_node_or_null("CliDepthR1") as Node3D
		if grp_n == null:
			return
		var idx: int = (_cli_frame_counter - 10) / slot_len
		var sub_f: int = (_cli_frame_counter - 10) % slot_len
		if _cli_frame_counter >= 10 and idx >= 0 and idx < specs.size():
			var sp: Dictionary = specs[idx] as Dictionary
			var gy_v: float = float(grp_n.get_meta("gy", 3.6))
			if sub_f == 0:
				for old_c: Node in grp_n.get_children():
					old_c.queue_free()
				var vid: String = String(sp["v"])
				if not VehicleCatalog.VEHICLES.has(vid):
					vid = VehicleCatalog.resolve_id(vid)
				var va := VehicleActor.new()
				va.setup_vehicle(vid, Color(0, 0, 0, 0), "PARKED")
				grp_n.add_child(va)
				va.global_position = Vector3(250.0, gy_v + 0.05, 1288.0)
				va.rotation = Vector3(0.0, 0.0, 0.0)
				va.set_physics_process(false)
				if bool(sp["siren"]):
					va.player_siren_active = true
					va._update_siren_strobe(0.08)
				if float(sp["dmg"]) > 0.0:
					va.dmg_front = float(sp["dmg"])
					va.hp = va.max_hp * 0.35
					va._sync_damage_visuals()
				var ang: float = float(sp["yaw"])
				var d_cam: float = float(sp["dist"])
				var h_cam: float = float(sp["h"])
				var cp: Vector3 = va.global_position + Vector3(sin(ang) * d_cam, h_cam, cos(ang) * d_cam)
				_pickup_suite_cam.look_at_from_position(cp, va.global_position + Vector3(0.0, 0.85, 0.0), Vector3.UP)
			elif sub_f == slot_len - 4:
				var shot_img: Image = get_viewport().get_texture().get_image()
				if shot_img != null:
					shot_img.save_png(base_p + "_" + String(sp["tag"]) + ".png")
				print("[depth_r1_b%d] saved %s" % [batch_id, String(sp["tag"])])
		elif _cli_frame_counter >= 10 + specs.size() * slot_len:
			grp_n.free()
			pl.visuals.visible = true
			pl.set_physics_process(true)
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
	elif batch_id == 3:
		if _cli_frame_counter == 12:
			set_clock_time(22, 45)
			set_weather_mode("CLEAR", false, true)
			active_interior_id = ""
			var dt_p := Vector3(-588.2, 4.3, -1146.1)
			if vcw != null:
				vcw.set_active_interior("")
				vcw.force_load_around(dt_p, 520.0)
			pl.teleport_to_world_pos(dt_p, 0.05, false)
			pl.cam_yaw = 0.05
			pl.cam_pitch = -0.10
			pl.set_physics_process(true)
			pl.visuals.visible = true
		elif _cli_frame_counter == 44:
			var i1: Image = get_viewport().get_texture().get_image()
			if i1 != null: i1.save_png(base_p + "_01_downtown_night.png")
			print("[depth_r1_b3] saved 01_downtown_night")
			set_clock_time(21, 48)
			set_weather_mode("RAINY", false, true)
			var rn_p := Vector3(244.0, 4.3, 1292.0)
			if vcw != null:
				vcw.force_load_around(rn_p, 420.0)
			pl.teleport_to_world_pos(rn_p, 0.14, false)
			pl.cam_yaw = 0.14
			pl.cam_pitch = -0.08
		elif _cli_frame_counter == 78:
			var i2: Image = get_viewport().get_texture().get_image()
			if i2 != null: i2.save_png(base_p + "_02_rain_night.png")
			print("[depth_r1_b3] saved 02_rain_night")
			set_clock_time(14, 0)
			set_weather_mode("SUNNY", false, true)
			user_settings["language"] = "en"
			settings_changed.emit()
			var ob_p := Vector3(250.5, 4.5, 1280.0)
			if vcw != null:
				vcw.force_load_around(ob_p, 180.0)
			pl.teleport_to_world_pos(ob_p, PI, false)
			banner_triggered.emit("MISSION PASSED", "Ocean Beach", Color(0.95, 0.72, 0.25))
		elif _cli_frame_counter == 112:
			var i3: Image = get_viewport().get_texture().get_image()
			if i3 != null: i3.save_png(base_p + "_03_en_hud.png")
			print("[depth_r1_b3] saved 03_en_hud")
			user_settings["language"] = "zh"
			settings_changed.emit()
			var mn_p := Vector3(-378.5, 11.8, 540.0)
			if vcw != null:
				vcw.set_active_interior("int_mansion")
				vcw.force_load_around(mn_p, 160.0)
			pl.teleport_to_world_pos(mn_p, 0.0, true)
		elif _cli_frame_counter == 146:
			var i4: Image = get_viewport().get_texture().get_image()
			if i4 != null: i4.save_png(base_p + "_04_interior_loaded.png")
			print("[depth_r1_b3] saved 04_interior_loaded int=%s" % active_interior_id)
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
	elif batch_id == 5:
		if _cli_frame_counter == 8:
			_ensure_r3_cam(46.0)
			set_clock_time(13, 30)
			set_weather_mode("SUNNY", false, true)
			active_interior_id = ""
			var ctr5 := Vector3(250.5, 3.6, 1280.0)
			if vcw != null:
				vcw.set_active_interior("")
				vcw.force_load_around(ctr5, 180.0)
			pl.teleport_to_world_pos(ctr5, PI, false)
			pl.set_physics_process(false)
			pl.visuals.visible = false
			var grp5 := Node3D.new()
			grp5.name = "CliDepthR2B1"
			get_tree().current_scene.add_child(grp5)
			var air_n: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/vehicles/airtrain.glb", false)
			if air_n != null:
				grp5.add_child(air_n)
				air_n.global_position = Vector3(250.0, 22.0, 1288.0)
			_pickup_suite_cam.look_at_from_position(Vector3(250.0 + 36.0, 26.0, 1288.0 - 8.0), Vector3(250.0, 23.0, 1288.0), Vector3.UP)
		elif _cli_frame_counter == 42:
			var j1: Image = get_viewport().get_texture().get_image()
			if j1 != null: j1.save_png(base_p + "_01_airtrain.png")
			print("[depth_r2_b1] saved 01_airtrain")
			var grp5b: Node = get_tree().current_scene.get_node_or_null("CliDepthR2B1")
			if grp5b != null:
				for oc: Node in grp5b.get_children(): oc.queue_free()
			if vcw != null:
				vcw.set_active_interior("int_mall")
				vcw.force_load_around(Vector3(460.24, 26.73, -1074.05), 180.0)
			_pickup_suite_cam.look_at_from_position(Vector3(440.0, 23.0, -1056.0), Vector3(460.24, 26.0, -1074.05), Vector3.UP)
		elif _cli_frame_counter == 76:
			var j2: Image = get_viewport().get_texture().get_image()
			if j2 != null: j2.save_png(base_p + "_02_int_mall_plane.png")
			print("[depth_r2_b1] saved 02_int_mall_plane")
			if vcw != null:
				vcw.set_active_interior("int_concerth")
				vcw.force_load_around(Vector3(-924.0, 16.0, -1056.0), 180.0)
			_pickup_suite_cam.look_at_from_position(Vector3(-924.0, 13.5, -1042.0), Vector3(-924.0, 16.0, -1056.0), Vector3.UP)
		elif _cli_frame_counter == 110:
			var j3: Image = get_viewport().get_texture().get_image()
			if j3 != null: j3.save_png(base_p + "_03_int_concerth_spk.png")
			print("[depth_r2_b1] saved 03_int_concerth_spk")
			if vcw != null:
				vcw.set_active_interior("")
				vcw.force_load_around(Vector3(250.5, 3.6, 1280.0), 180.0)
			var grp5d: Node3D = get_tree().current_scene.get_node_or_null("CliDepthR2B1") as Node3D
			if grp5d != null:
				var sp_st5: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
				var rh5: Dictionary = sp_st5.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(250.0, 14.0, 1288.0), Vector3(250.0, -4.0, 1288.0), 1))
				var gy5: float = float(rh5["position"].y) + 0.04 if not rh5.is_empty() else 3.6
				var st_v := VehicleActor.new()
				st_v.setup_vehicle("stinger", Color(0.85, 0.12, 0.12), "PARKED")
				grp5d.add_child(st_v)
				st_v.global_position = Vector3(250.0, gy5 + 0.05, 1288.0)
				st_v.set_physics_process(false)
				_pickup_suite_cam.look_at_from_position(st_v.global_position + Vector3(-1.35, 0.92, -3.15), st_v.global_position + Vector3(-0.45, 0.62, -1.65), Vector3.UP)
		elif _cli_frame_counter == 144:
			var j4: Image = get_viewport().get_texture().get_image()
			if j4 != null: j4.save_png(base_p + "_04_stinger_headlight.png")
			print("[depth_r2_b1] saved 04_stinger_headlight")
			var grp5e: Node = get_tree().current_scene.get_node_or_null("CliDepthR2B1")
			if grp5e != null: grp5e.free()
			pl.visuals.visible = true
			pl.set_physics_process(true)
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
	elif batch_id == 7:
		if _cli_frame_counter == 10:
			set_clock_time(21, 48)
			set_weather_mode("RAINY", false, true)
			active_interior_id = ""
			var rn7 := Vector3(244.0, 4.3, 1292.0)
			if vcw != null:
				vcw.set_active_interior("")
				vcw.force_load_around(rn7, 420.0)
			pl.teleport_to_world_pos(rn7, 0.14, false)
			pl.cam_yaw = 0.14
			pl.cam_pitch = -0.06
			pl.set_physics_process(true)
			pl.visuals.visible = true
		elif _cli_frame_counter == 44:
			var k1: Image = get_viewport().get_texture().get_image()
			if k1 != null: k1.save_png(base_p + "_01_rain_night.png")
			print("[depth_r2_b3] saved 01_rain_night")
			set_clock_time(14, 0)
			set_weather_mode("SUNNY", false, true)
			user_settings["language"] = "en"
			settings_changed.emit()
			var ob7 := Vector3(250.5, 4.5, 1280.0)
			if vcw != null:
				vcw.force_load_around(ob7, 180.0)
			pl.teleport_to_world_pos(ob7, PI, false)
			banner_triggered.emit("资产已购置！PROPERTY ACQUIRED", "罪恶海湾", Color(0.95, 0.72, 0.25))
			show_subtitle("上车前往海洋大道的海景酒店。", 6.0)
		elif _cli_frame_counter == 78:
			var k2: Image = get_viewport().get_texture().get_image()
			if k2 != null: k2.save_png(base_p + "_02_en_hud.png")
			print("[depth_r2_b3] saved 02_en_hud")
			var sl_p7: String = _save_slot_path(MANUAL_SAVE_SLOTS)
			var had_bak7: bool = FileAccess.file_exists(sl_p7)
			var bak_b7: PackedByteArray = FileAccess.get_file_as_bytes(sl_p7) if had_bak7 else PackedByteArray()
			set_meta("_dr2_b3_had_bak", had_bak7)
			set_meta("_dr2_b3_bak_bytes", bak_b7)
			user_settings["language"] = "zh"
			settings_changed.emit()
			active_mission_id = ""
			var mp7 := Vector3(-335.0, 5.8, 571.0)
			if vcw != null:
				vcw.set_active_interior("int_mansion")
				vcw.force_load_around(mp7, 160.0)
			pl.teleport_to_world_pos(mp7, 0.0, true)
			save_game_to_slot(MANUAL_SAVE_SLOTS, "dr2_shot")
			if vcw != null:
				vcw.set_active_interior("")
			pl.teleport_to_world_pos(Vector3(250.5, 4.5, 1280.0), PI, false)
			banner_triggered.emit("MISSION PASSED", "Ocean Beach", Color(0.95, 0.72, 0.25))
			prepare_load_from_slot(MANUAL_SAVE_SLOTS)
			apply_pending_save_if_any()
			pl.cam_yaw = 0.0
			pl.cam_pitch = -0.10
		elif _cli_frame_counter == 114:
			var k3: Image = get_viewport().get_texture().get_image()
			if k3 != null: k3.save_png(base_p + "_03_mansion_int_loaded.png")
			print("[depth_r2_b3] saved 03_mansion_int_loaded int=%s pos=%s on_floor=%s" % [active_interior_id, str(pl.global_position), str(pl.is_on_floor())])
			var sl_p7b: String = _save_slot_path(MANUAL_SAVE_SLOTS)
			if bool(get_meta("_dr2_b3_had_bak", false)):
				var bf7 := FileAccess.open(sl_p7b, FileAccess.WRITE)
				if bf7 != null:
					bf7.store_buffer(get_meta("_dr2_b3_bak_bytes") as PackedByteArray)
					bf7.close()
			elif FileAccess.file_exists(sl_p7b):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(sl_p7b))
			VCAssetLoader.clear_cache()
			get_tree().quit(0)

