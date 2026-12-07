extends Node
## 《侠盗猎车手：罪恶都市 (1986)》全局状态与事件总线：汤米·维尔切蒂、双主岛+海星岛/绿叶高尔夫/虾岛+埃斯科巴国际机场、6大原版电台、9大可收购产业、20个隐藏包裹与经典作弊码引擎

signal cash_changed(new_cash: int, delta: int)
signal bank_changed(new_bank: int, delta: int)
signal wanted_changed(stars: int, heat: float)
signal district_changed(district_name: String, subtitle: String)
signal feed_message_pushed(speaker: String, text: String, accent: Color)
signal banner_triggered(title: String, subtitle: String, accent: Color)
signal hitmarker_triggered(is_kill: bool)
signal headshot_triggered()
signal gps_updated(has_target: bool, target_pos: Vector3, label: String, color: Color)
signal mission_state_changed()
signal radio_changed(station_idx: int, station_info: Dictionary)
signal lightning_struck(bolt_pos: Vector3, close_strike: bool)
signal protagonist_switched(protagonist_id: String)
signal loadout_changed()
signal social_post_pushed(post: Dictionary)
signal property_state_changed()
signal hidden_package_collected(collected_count: int, total_count: int)
signal screen_fade_requested(duration: float, tint: Color)
signal help_message_pushed(bbcode_text: String, duration: float)
signal vehicle_title_pushed(vehicle_name: String)
signal settings_changed()
signal save_slots_changed()

const WORLD_HALF_SIZE: float = 2000.0
const OCEAN_SHORE_X: float = 520.0
const OCEAN_WATER_X: float = 680.0
const WATER_SURFACE_Y: float = -0.35
const TRAFFIC_CYCLE_SEC: float = 26.0
const HIDDEN_PACKAGES_TOTAL: int = 20

const SWAMP_ISLANDS: Array[Dictionary] = []

var use_real_vc_world: bool = false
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
	AssetLibrary.clear_cache()
	CarMeshBuilder.clear_cache()
	WeaponSystem.clear_cache()
	CharacterVisuals.clear_cache()
	VehicleActor.clear_cache()


const WATER_GRID_MIN_X: float = -2448.0
const WATER_GRID_MIN_VY: float = -2048.0
const WATER_CELL_STEP: float = 32.0
const WATER_SUBCELL_STEP: float = 16.0
const WATER_CELL_DIM: int = 128
const WATER_SUBCELL_DIM: int = 256
const WATER_MASK_RES_PATH: String = "res://scripts/data/vc_water_mask.bin"

var _vc_water_mask_loaded: bool = false
var _vc_water_cells: PackedByteArray = PackedByteArray()
var _vc_open_water_subcells: PackedByteArray = PackedByteArray()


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


func has_water_cell_xz(x: float, z: float) -> bool:
	if not use_real_vc_world:
		return is_water_xz(x, z)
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
	if use_real_vc_world:
		_ensure_vc_water_mask_loaded()
		if _vc_open_water_subcells.size() == 8192:
			var sx: int = floori((x - WATER_GRID_MIN_X) / WATER_SUBCELL_STEP)
			var sy: int = floori(((-z) - WATER_GRID_MIN_VY) / WATER_SUBCELL_STEP)
			if sx < 0 or sx >= WATER_SUBCELL_DIM or sy < 0 or sy >= WATER_SUBCELL_DIM:
				return true
			var sidx: int = sx * WATER_SUBCELL_DIM + sy
			return (_vc_open_water_subcells[sidx >> 3] & (1 << (sidx & 7))) != 0
		# 备用双主岛与中湾岛屿粗略范围兜底判定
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
	# 1. 三座跨海大桥（北桥经虾岛 Z=-260、中桥经海星岛 Z=0、南桥连海滩与罪恶港 Z=+260）与东海岸观景木栈桥
	if absf(z + 260.0) <= 12.6 and x >= -125.0 and x <= 155.0:
		return false
	if absf(z - 260.0) <= 12.6 and x >= -125.0 and x <= 155.0:
		return false
	if absf(z) <= 12.6 and ((x >= -125.0 and x <= -52.0) or (x >= 72.0 and x <= 155.0)):
		return false
	if absf(z) <= 8.4 and x >= 325.0 and x <= 478.0:
		return false
	# 绿叶高尔夫俱乐部连接东岛的步行/球车桥 (Z = -175, X: +112..+154)
	if absf(z + 175.0) <= 9.0 and x >= 112.0 and x <= 154.0:
		return false
	# 海湾游艇码头（Ocean Bay Marina，科尔特斯上校游艇泊位）
	if x >= 112.0 and x <= 154.0 and z >= 280.0 and z <= 356.0:
		return false
	# 2. 中湾三座经典岛屿：海星岛 (Starfish Island)、绿叶高尔夫球场 (Leaf Links)、虾岛 (Prawn Island)
	if x >= -55.0 and x <= 75.0 and absf(z) <= 115.0:
		return false
	if x >= 26.0 and x <= 118.0 and z >= -224.0 and z <= -132.0:
		return false
	if x >= -48.0 and x <= 68.0 and z >= -364.0 and z <= -244.0:
		return false
	# 3. 西岸主大陆（Downtown / Little Haiti / Little Havana / Viceport）
	if x >= -600.0 and x <= -120.0 and absf(z) <= 520.0:
		return false
	# 4. 西南半岛：埃斯科巴国际机场 (Escobar International Airport) 与巴克斯特空军基地 (Fort Baxter)
	if x >= -620.0 and x <= -118.0 and z >= 520.0 and z <= 910.0:
		return false
	# 5. 东岸罪恶海滩长岛（Vice Point / Washington Beach / Ocean Beach 及黄金沙滩）
	if x >= 150.0 and x <= 404.0 and absf(z) <= 520.0:
		return false
	return true

## 1986 罪恶都市经典现金系统（开局身无分文 $00000000，纯绿字 8 位计数）
var cash: int = 0
var bank_balance: int = 0
var respect: int = 100
var total_kills: int = 0
var stunts_completed: int = 0
var stores_robbed: int = 0
var vercetti_estate_owned: bool = false
var completed_missions: Array[String] = []
var hidden_packages_collected: Array[int] = []

## 经典 1986 罪恶都市 9 大可收购产业资产
var properties: Array[Dictionary] = [
	{
		"id": "ocean_view_hotel",
		"name": "海景酒店 (Ocean View Hotel)",
		"district": "Ocean Beach",
		"price": 0,
		"daily_income": 0,
		"pending_income": 0,
		"owned": true,
		"pos": Vector3(226.0, 4.5, 1275.0),
		"desc": "汤米刚抵达罪恶都市的起点安全屋，内设存盘点与经典衣柜。"
	},
	{
		"id": "pole_position",
		"name": "钢管舞俱乐部 (Pole Position Club)",
		"district": "Ocean Beach",
		"price": 4000,
		"daily_income": 1500,
		"pending_income": 0,
		"owned": false,
		"pos": Vector3(95.0, 4.5, 1466.0),
		"desc": "海滩区霓虹夜店，收购后持续产生现金收益。"
	},
	{
		"id": "boatyard",
		"name": "罪恶港造船厂 (The Boatyard)",
		"district": "Viceport",
		"price": 4500,
		"daily_income": 1800,
		"pending_income": 0,
		"owned": false,
		"pos": Vector3(-638.0, 4.5, 1482.0),
		"desc": "罪恶港快艇码头与走私航运中心，停泊 Squalo / Jetmax 竞速艇。"
	},
	{
		"id": "kaufman_cabs",
		"name": "考夫曼出租车行 (Kaufman Cabs)",
		"district": "Little Haiti",
		"price": 5500,
		"daily_income": 2000,
		"pending_income": 0,
		"owned": false,
		"pos": Vector3(-1008.0, 5.2, -198.0),
		"desc": "小海地老牌出租车公司，院内常驻经典黄黑涂装考夫曼出租车。"
	},
	{
		"id": "interglobal_films",
		"name": "星际环球电影制片厂 (InterGlobal Films)",
		"district": "Prawn Island",
		"price": 7500,
		"daily_income": 2600,
		"pending_income": 0,
		"owned": false,
		"pos": Vector3(-48.9, 4.8, -950.7),
		"desc": "虾岛传奇电影制片基地，拥有大型摄影棚与高额票房分成。"
	},
	{
		"id": "sunshine_autos",
		"name": "阳光车行 (Sunshine Autos)",
		"district": "Little Havana",
		"price": 9000,
		"daily_income": 3200,
		"pending_income": 0,
		"owned": false,
		"pos": Vector3(-1012.0, 5.2, 862.0),
		"desc": "小哈瓦那双层豪车展厅，自带专属喷漆车库与名车收集榜单。"
	},
	{
		"id": "print_works",
		"name": "小海地印钞厂 (Print Works)",
		"district": "Little Haiti",
		"price": 10000,
		"daily_income": 3800,
		"pending_income": 0,
		"owned": false,
		"pos": Vector3(-1089.9, 5.2, 229.7),
		"desc": "伪钞印制核心基地，触发罪恶都市终局主线的关键产业。"
	},
	{
		"id": "malibu_club",
		"name": "马里布夜总会 (The Malibu Club)",
		"district": "Vice Point",
		"price": 12000,
		"daily_income": 4500,
		"pending_income": 0,
		"owned": false,
		"pos": Vector3(492.0, 5.0, 82.0),
		"desc": "罪恶角最负盛名的 80 年代霓虹夜总会，策划银行大劫案的据点。"
	},
	{
		"id": "vercetti_estate",
		"name": "维尔切蒂庄园 (Vercetti Estate)",
		"district": "Starfish Island",
		"price": 20000,
		"daily_income": 5000,
		"pending_income": 0,
		"owned": false,
		"pos": Vector3(-378.0, 10.4, 540.0),
		"desc": "海星岛顶级意大利式宫殿豪宅（原迪亚兹庄园），带楼顶直升机坪与私人码头。"
	}
]
var _asset_income_tick: float = 0.0
var _cheat_buffer: String = ""

## 唯一主角 Tommy Vercetti（汤米·维尔切蒂）与剧情拍档 Lance Vance（兰斯·万斯）
var active_protagonist: String = "tommy"
var partner_follow_enabled: bool = false
var partner_actor: CharacterBody3D = null
var protagonist_profiles: Dictionary = {
	"tommy": {
		"display_name": "Tommy Vercetti",
		"short_name": "TOMMY",
		"hp": 100.0,
		"armor": 50.0,
		"outfit_idx": 0,
		"sidearm_id": "pistol",
		"long_gun_id": "carbine",
		"trauma_kits": 2
	},
	"lance": {
		"display_name": "Lance Vance",
		"short_name": "LANCE",
		"hp": 150.0,
		"armor": 60.0,
		"outfit_idx": 0,
		"sidearm_id": "smg",
		"long_gun_id": "carbine",
		"trauma_kits": 2
	}
}

## 战术专注慢动作（Focus / Eagle Eye）与碰撞顿帧
var focus_meter: float = 100.0
var focus_active: bool = false
var impact_jolt_timer: float = 0.0
var weapon_wheel_open: bool = false
var world_map_open: bool = false
var frontend_active: bool = false
var pause_menu_open: bool = false
var pay_n_spray_busy: bool = false
var amphibious_cheat: bool = false
var help_overlay_expanded: bool = false

const SAVE_DIR: String = "user://saves"
const SETTINGS_PATH: String = "user://vc_settings.cfg"
const MANUAL_SAVE_SLOTS: int = 8

var brief_history: Array[Dictionary] = []
var pending_save_to_apply: Dictionary = {}
var user_settings: Dictionary = {}

## 6星视野锥搜捕与嫌犯暴露特征系统
var wanted_level: int = 0
var wanted_heat: float = 0.0
var wanted_cooldown_timer: float = 0.0
var in_police_sight: bool = false
var wanted_flashing: bool = false
var last_seen_crime_pos: Vector3 = Vector3.ZERO
var last_seen_player_vel: Vector3 = Vector3.ZERO
var _time_since_last_seen: float = 0.0
var suspect_outfit_known: bool = false
var suspect_vehicle_known: bool = false
var suspect_vehicle_ref: Object = null
var violent_crime_committed: bool = false
var active_witness_text: String = ""
var active_witness_timer: float = 0.0
var active_police_warning_text: String = ""
var active_police_warning_timer: float = 0.0
var _public_shots_recent: int = 0
var _public_shots_reset_timer: float = 0.0
var _recent_civ_kills: int = 0
var _recent_civ_kills_timer: float = 0.0
var _cops_killed_this_chase: int = 0
var _police_bump_count: int = 0
var _police_bump_timer: float = 0.0
var _last_witness_spawn_ms: int = -5000

## 时间与动态天气系统（24 小时时钟：1 秒现实时间对应 1 游戏分钟，新局默认 22:00）
const DEFAULT_MS_PER_GAME_MINUTE: float = 1000.0
const FAST_CLOCK_MS_PER_GAME_MINUTE: float = 33.333

var ms_per_game_minute: float = DEFAULT_MS_PER_GAME_MINUTE
var fast_clock_cheat: bool = false
var clock_locked: bool = false
var clock_days_passed: int = 0
var clock_hours: int = 22
var clock_minutes: int = 0
var clock_seconds: int = 0
var _clock_ms_accum: float = 0.0
var _syncing_clock: bool = false

var time_of_day: float = 22.0:
	set(value):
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
var rain_intensity: float = 0.0
var road_wetness: float = 0.0
var adrenaline_timer: float = 0.0
var flying_cars_cheat: bool = false
var grip_cheat: bool = false
## 性能与温控画质档位："COOL"(默认低温流畅60FPS) | "ECO"(极致省电45FPS) | "CINEMA"(电影全特效60FPS)
var graphics_preset: String = "COOL"

## 1986 罪恶都市大哥大/寻呼机来信记录（兼容旧信号名）
var social_posts: Array[Dictionary] = [
	{"handle": "Ken Rosenberg (律师)", "tag": "Washington Beach", "text": "汤米！快开车来华盛顿海滩的罗森伯格律师事务所，桑尼·福雷利的货被埋伏了，我们得马上想办法！", "likes": "1986"},
	{"handle": "Colonel Cortez (上校)", "tag": "Ocean Bay Marina", "text": "维尔切蒂先生，我在海湾码头的豪华游艇上举办派对，换件体面西装来见见罪恶都市的权贵们。", "likes": "1986"},
	{"handle": "Lance Vance (兰斯)", "tag": "Starfish Island", "text": "汤米，我查到幕后黑手就是海星岛上的迪亚兹！等时机成熟，我们冲进他的豪宅把一切夺回来！", "likes": "1986"},
	{"handle": "Sonny Forelli (桑尼)", "tag": "Liberty City", "text": "汤米，我的钱和货到底在哪？别以为去了温暖的罪恶都市就能忘了福雷利家族的规矩。", "likes": "1986"}
]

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
		"name": "EMOTION 98.3 · 经典抒情金曲",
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
var road_segments: Array[Dictionary] = []
var building_footprints: Array[Dictionary] = []
var shop_markers: Array[Dictionary] = []
var helipad_markers: Array[Dictionary] = []
var stunt_ramps: Array[Dictionary] = []
var interior_buildings: Array[Node3D] = []
var road_x_coords: Array[float] = [-520.0, -380.0, -250.0, -150.0, 185.0, 280.0]
var all_avenue_x: Array[float] = [-520.0, -380.0, -250.0, -150.0, 10.0, 185.0, 280.0]
var road_z_coords: Array[float] = [-440.0, -260.0, -130.0, 0.0, 130.0, 260.0, 440.0]
var causeway_z_coords: Array[float] = [-260.0, 0.0, 260.0]


func has_intersection(rx: float, rz: float) -> bool:
	if absf(rx - 10.0) < 2.0:
		return absf(rz) < 2.0
	for vx: float in road_x_coords:
		if absf(vx - rx) < 2.0:
			for vz: float in road_z_coords:
				if absf(vz - rz) < 2.0:
					return true
	return false


func get_signal_group(rx: float, rz: float) -> int:
	return absi(int(round(rx * 0.02)) + int(round(rz * 0.02))) % 4


func get_group_signal_state(group_id: int) -> Dictionary:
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


func can_ped_cross(rx: float, rz: float, walk_axis: String) -> bool:
	var st: Dictionary = get_intersection_light(rx, rz)
	return bool(st["ped_ns"]) if walk_axis == "ns" else bool(st["ped_ew"])

## GPS 导航状态
var has_gps_target: bool = false
var gps_target_pos: Vector3 = Vector3.ZERO
var gps_target_label: String = ""
var gps_target_color: Color = Color(1.0, 0.25, 0.72)

var current_district: String = ""

## 当前任务展示信息
var active_mission_id: String = ""
var active_mission_title: String = ""
var active_mission_objective: String = ""
var active_mission_timer: float = -1.0
var phone_open: bool = false

## 高架特技飞跃慢动作镜头状态
var stunt_cam_active: bool = false
var stunt_time_scale: float = 1.0
var stunt_air_height: float = 0.0
var stunt_air_dist: float = 0.0
var stunt_ramp_name: String = ""
var stunt_lineup_index: int = 0


func set_stunt_slowmo(active: bool, target_scale: float = 1.0) -> void:
	stunt_cam_active = active
	stunt_time_scale = clampf(target_scale, 0.24, 1.0) if active else 1.0
	_refresh_time_scale()


func trigger_impact_jolt(duration: float = 0.14) -> void:
	impact_jolt_timer = maxf(impact_jolt_timer, duration)
	_refresh_time_scale()


func set_focus_mode(enable: bool) -> void:
	if enable and focus_meter < 12.0:
		push_feed("专注能量不足", "命中敌人或高速驾驶可充能 Focus 专注值", Color(1.0, 0.65, 0.28))
		return
	if focus_active == enable:
		return
	focus_active = enable
	AudioManager.play_sfx("ui_click", -5.0, 0.72 if enable else 1.18)
	if enable:
		push_feed("汤米·维尔切蒂", "子弹时间专注模式已开启（再次按 CapsLock 或鼠标中键关闭）", Color(0.36, 0.96, 1.0))
	_refresh_time_scale()


func is_ui_blocking_input() -> bool:
	return frontend_active or pause_menu_open or phone_open or world_map_open


func trigger_screen_fade(duration: float = 0.42, tint: Color = Color(0.03, 0.02, 0.06, 0.92)) -> void:
	screen_fade_requested.emit(duration, tint)


func _refresh_time_scale() -> void:
	if frontend_active or pause_menu_open or phone_open or world_map_open:
		Engine.time_scale = 1.0
		return
	var target: float = 1.0
	if stunt_cam_active:
		target = minf(target, stunt_time_scale)
	if focus_active:
		target = minf(target, 0.38)
	if weapon_wheel_open:
		target = minf(target, 0.28)
	if impact_jolt_timer > 0.0:
		target = minf(target, 0.42)
	if adrenaline_timer > 0.0:
		target = minf(target, 0.62)
	if absf(Engine.time_scale - target) > 0.005:
		Engine.time_scale = target


func get_active_profile() -> Dictionary:
	return protagonist_profiles["tommy"]


func get_partner_id() -> String:
	return "lance"


func get_partner_profile() -> Dictionary:
	return protagonist_profiles["lance"]


func cycle_active_outfit(announce: bool = true) -> void:
	var prof: Dictionary = get_active_profile()
	prof["outfit_idx"] = (int(prof["outfit_idx"]) + 1) % 5
	var o_name: String = CharacterVisuals.get_outfit_name("tommy", int(prof["outfit_idx"]))
	if suspect_outfit_known:
		suspect_outfit_known = false
		wanted_cooldown_timer = minf(wanted_cooldown_timer, 4.5)
		push_feed("更换装束消星", "汤米换上了「%s」，VCPD 对原先服装的目击记录失效！" % o_name, Color(0.35, 1.0, 0.72))
	elif announce:
		push_feed("罪恶都市衣柜", "汤米换上了经典装束「%s」" % o_name, Color(1.0, 0.45, 0.82))
	if player != null and is_instance_valid(player) and player.has_method("refresh_protagonist_appearance"):
		player.call("refresh_protagonist_appearance")


func cycle_trunk_long_gun() -> String:
	var prof: Dictionary = get_active_profile()
	var order: Array[String] = ["carbine", "shotgun", "rpg"]
	var cur: String = String(prof["long_gun_id"])
	var idx: int = order.find(cur)
	var next_id: String = order[(idx + 1) % order.size()]
	prof["long_gun_id"] = next_id
	loadout_changed.emit()
	if player != null and is_instance_valid(player) and player.has_method("sync_loadout_from_profile"):
		player.call("sync_loadout_from_profile", true)
	return next_id


func cycle_trunk_sidearm() -> String:
	var prof: Dictionary = get_active_profile()
	var next_id: String = "smg" if String(prof["sidearm_id"]) == "pistol" else "pistol"
	prof["sidearm_id"] = next_id
	loadout_changed.emit()
	if player != null and is_instance_valid(player) and player.has_method("sync_loadout_from_profile"):
		player.call("sync_loadout_from_profile", false)
	return next_id


func is_partner_active() -> bool:
	return partner_follow_enabled or (active_mission_id in ["back_alley_brawl", "guardian_angels", "rub_out", "the_job", "supply_and_demand"])


func switch_protagonist() -> void:
	# 原版《罪恶都市》唯一主角为汤米·维尔切蒂，按 [~ / F2] 快捷切换汤米经典 80 年代装束
	cycle_active_outfit(true)


func get_property_by_id(prop_id: String) -> Dictionary:
	for p: Dictionary in properties:
		if String(p["id"]) == prop_id:
			return p
	return {}


func is_property_owned(prop_id: String) -> bool:
	var p: Dictionary = get_property_by_id(prop_id)
	return not p.is_empty() and bool(p["owned"])


func buy_property(prop_id: String, free_unlock: bool = false) -> bool:
	for i: int in range(properties.size()):
		var p: Dictionary = properties[i]
		if String(p["id"]) != prop_id:
			continue
		if bool(p["owned"]):
			return true
		var price: int = int(p["price"])
		if not free_unlock and not spend_cash(price):
			return false
		p["owned"] = true
		if prop_id == "vercetti_estate":
			vercetti_estate_owned = true
		properties[i] = p
		AudioManager.play_sfx("mission_pass", -3.0, 1.06)
		show_banner(
			"资产已收购！PROPERTY ACQUIRED",
			"%s · 每日分红 $%d（海星岛/大地图可收租）" % [String(p["name"]), int(p["daily_income"])],
			Color(0.28, 1.0, 0.72)
		)
		push_social_post("房产过户", String(p["district"]), "汤米·维尔切蒂已正式买下「%s」！每日产生 $%d 产业分红。" % [String(p["name"]), int(p["daily_income"])], "ASSET")
		property_state_changed.emit()
		trigger_autosave(String(p["name"]).split(" (")[0])
		return true
	return false


func collect_property_income(prop_id: String = "") -> int:
	var total_got: int = 0
	for i: int in range(properties.size()):
		var p: Dictionary = properties[i]
		if not bool(p["owned"]):
			continue
		if prop_id != "" and String(p["id"]) != prop_id:
			continue
		var amt: int = int(p["pending_income"])
		if amt > 0:
			total_got += amt
			p["pending_income"] = 0
			properties[i] = p
	if total_got > 0:
		add_cash(total_got, "罪恶都市产业分红")
		AudioManager.play_sfx("pickup", -3.0, 1.15)
		property_state_changed.emit()
	return total_got


func collect_hidden_package(pkg_id: int) -> bool:
	if hidden_packages_collected.has(pkg_id):
		return false
	hidden_packages_collected.append(pkg_id)
	var cnt: int = hidden_packages_collected.size()
	add_cash(100, "隐藏包裹 #%d" % pkg_id)
	AudioManager.play_sfx("pickup", -2.0, 1.24)
	var bonus_text: String = "已收集 %d / %d 个罪恶都市隐藏包裹 (+$100)" % [cnt, HIDDEN_PACKAGES_TOTAL]
	if cnt == 5:
		bonus_text += " · 解锁海景酒店护甲补给！"
		if player != null and is_instance_valid(player):
			player.set("armor", 100.0)
	elif cnt == 10:
		bonus_text += " · 解锁 SPAS-12 战斗霰弹枪！"
		add_cash(2500, "隐藏包裹里程碑奖励")
	elif cnt == 15:
		bonus_text += " · 解锁 M4 突击步枪与大额奖金！"
		add_cash(5000, "隐藏包裹里程碑奖励")
	elif cnt >= HIDDEN_PACKAGES_TOTAL:
		bonus_text += " · 全收集达成！奖励 $10,000 与巴克斯特基地阿帕奇武装直升机！"
		add_cash(10000, "隐藏包裹全收集终极大奖")
	show_banner("HIDDEN PACKAGE %d / %d" % [cnt, HIDDEN_PACKAGES_TOTAL], bonus_text, Color(0.28, 1.0, 0.72))
	hidden_package_collected.emit(cnt, HIDDEN_PACKAGES_TOTAL)
	return true


func _unhandled_key_input(event: InputEvent) -> void:
	if frontend_active or pause_menu_open:
		return
	var ke: InputEventKey = event as InputEventKey
	if ke == null or not ke.pressed or ke.echo:
		return
	var uc: int = ke.unicode
	if (uc >= 65 and uc <= 90) or (uc >= 97 and uc <= 122):
		var ch: String = char(uc).to_upper()
		_cheat_buffer = (_cheat_buffer + ch)
		if _cheat_buffer.length() > 24:
			_cheat_buffer = _cheat_buffer.substr(_cheat_buffer.length() - 24)
		for code: String in [
			"ASPIRINE", "PRECIOUSPROTECTION", "THUGSTOOLS", "PROFESSIONALTOOLS",
			"NUTTERTOOLS", "LEAVEMEALONE", "YOUWONTTAKEMEALIVE", "BIGBANG",
			"GETTHEREFAST", "GETTHEREAMAZINGLYFAST", "GETTHEREVERYFASTINDEED",
			"GETTHEREQUICKLY", "TRAVELINSTYLE", "ROCKANDROLLCAR", "BETTERTHANWALKING",
			"RUBBISHCAR", "THELASTRIDE", "PANZER", "ALOVELYDAY", "APLEASANTDAY",
			"ABITDRIEG", "CATSANDDOGS", "CANTSEEATHING", "ONSPEED", "BOOOOOORING",
			"LIFEISPASSINGMEBY", "STILLLIKEDRESSINGUP", "COMEFLYWITHME",
			"GRIPISEVERYTHING", "SEAWAYS", "HESOYAM"
		]:
			if _cheat_buffer.ends_with(code):
				_cheat_buffer = ""
				trigger_cheat_code(code)
				break


func _spawn_cheat_vehicle(v_type: String, label: String, col: Color = Color(0, 0, 0, 0)) -> void:
	var pl: CharacterBody3D = player
	if pl != null and is_instance_valid(pl) and spawner != null and spawner.has_method("spawn_vehicle"):
		var fwd: Vector3 = -pl.global_transform.basis.z
		if pl.has_method("get_camera_yaw"):
			var yw: float = float(pl.call("get_camera_yaw"))
			fwd = Vector3(-sin(yw), 0.0, -cos(yw))
		var spawn_p: Vector3 = pl.global_position + fwd * 8.2 + Vector3(0.0, 0.45, 0.0)
		spawner.call("spawn_vehicle", v_type, spawn_p, atan2(fwd.x, fwd.z), "PARKED", col)
	show_banner("CHEAT ACTIVATED", label, Color(1.0, 0.46, 0.84))


func trigger_cheat_code(code_raw: String) -> void:
	var code: String = code_raw.strip_edges().to_upper()
	var pl: CharacterBody3D = player
	match code:
		"ASPIRINE":
			if pl != null and is_instance_valid(pl):
				pl.set("hp", float(pl.get("max_hp")))
				var cv: Object = pl.get("current_vehicle")
				if cv != null and is_instance_valid(cv) and cv.has_method("repair_and_respray"):
					cv.call("repair_and_respray", false)
			show_banner("CHEAT ACTIVATED", "ASPIRINE · 满血恢复并修复当前载具", Color(1.0, 0.42, 0.78))
		"PRECIOUSPROTECTION":
			if pl != null and is_instance_valid(pl):
				pl.set("armor", 100.0)
			show_banner("CHEAT ACTIVATED", "PRECIOUSPROTECTION · 防弹衣已拉满 (100)", Color(0.32, 0.88, 1.0))
		"THUGSTOOLS", "PROFESSIONALTOOLS", "NUTTERTOOLS":
			if pl != null and is_instance_valid(pl):
				if pl.has_method("grant_weapon_pack"):
					pl.call("grant_weapon_pack", WeaponCatalog.CHEAT_PACKS.get(code, []))
				elif pl.has_method("refill_all_ammo"):
					pl.call("refill_all_ammo")
				pl.set("armor", 100.0)
			show_banner("CHEAT ACTIVATED", "%s · 罪恶都市经典武器套装已配备！" % code, Color(1.0, 0.80, 0.24))
		"LEAVEMEALONE":
			clear_wanted(false)
			show_banner("CHEAT ACTIVATED", "LEAVEMEALONE · 通缉星级已清零", Color(0.35, 1.0, 0.72))
		"YOUWONTTAKEMEALIVE":
			var tgt_stars: int = mini(6, wanted_level + 2)
			ensure_min_wanted_stars(tgt_stars, 140.0, "作弊码挑衅 VCPD", pl.global_position if pl != null else Vector3.ZERO, true)
			show_banner("CHEAT ACTIVATED", "YOUWONTTAKEMEALIVE · 通缉星级 +2（当前 %d ★）" % wanted_level, Color(1.0, 0.36, 0.32))
		"BIGBANG":
			if pl != null and is_instance_valid(pl):
				var p_pos: Vector3 = pl.global_position
				var cur_v: Object = pl.get("current_vehicle")
				for v_node: Node in get_tree().get_nodes_in_group("vehicles"):
					var vh: VehicleActor = v_node as VehicleActor
					if vh != null and is_instance_valid(vh) and vh != cur_v and not vh.is_destroyed:
						if vh.global_position.distance_to(p_pos) < 55.0:
							vh.apply_damage(999.0, vh.global_position, pl)
			show_banner("CHEAT ACTIVATED", "BIGBANG · 周围车辆瞬间引爆！", Color(1.0, 0.42, 0.16))
		"GETTHEREFAST":
			_spawn_cheat_vehicle("sabre_turbo", "GETTHEREFAST · Sabre Turbo 涡轮军刀已空投！")
		"GETTHEREAMAZINGLYFAST", "GETTHEREVERYFASTINDEED":
			_spawn_cheat_vehicle("hotring", "%s · Hotring Racer 赛道赛车已空投！" % code)
		"GETTHEREQUICKLY", "TRAVELINSTYLE":
			_spawn_cheat_vehicle("bloodring", "%s · Bloodring Banger 竞技车已空投！" % code)
		"ROCKANDROLLCAR":
			_spawn_cheat_vehicle("love_fist", "ROCKANDROLLCAR · Love Fist 摇滚礼宾车已空投！")
		"BETTERTHANWALKING":
			_spawn_cheat_vehicle("caddy", "BETTERTHANWALKING · 绿叶高尔夫球车已空投！")
		"RUBBISHCAR":
			_spawn_cheat_vehicle("trashmaster", "RUBBISHCAR · Trashmaster 重型垃圾车已空投！")
		"THELASTRIDE":
			_spawn_cheat_vehicle("voodoo", "THELASTRIDE · 复古低趴座驾已空投！")
		"PANZER":
			_spawn_cheat_vehicle("rhino_tank", "PANZER · Rhino 重型主战坦克已空投！(左键发射 120mm 主炮)", Color(0.28, 0.34, 0.24))
		"ALOVELYDAY":
			set_weather_mode("EXTRASUNNY", false, true)
			time_of_day = 15.0
			show_banner("CHEAT ACTIVATED", "ALOVELYDAY · 1986 罪恶都市艳阳高照", Color(1.0, 0.88, 0.36))
		"APLEASANTDAY":
			set_weather_mode("SUNNY", false, true)
			show_banner("CHEAT ACTIVATED", "APLEASANTDAY · 迈阿密海湾晴空万里", Color(1.0, 0.86, 0.44))
		"ABITDRIEG":
			set_weather_mode("CLOUDY", false, true)
			show_banner("CHEAT ACTIVATED", "ABITDRIEG · 海滨多云阴天", Color(0.74, 0.80, 0.88))
		"CATSANDDOGS":
			set_weather_mode("HURRICANE", false, true)
			show_banner("CHEAT ACTIVATED", "CATSANDDOGS · 热带飓风暴雨降临", Color(0.36, 0.86, 1.0))
		"CANTSEEATHING":
			set_weather_mode("FOGGY", false, true)
			show_banner("CHEAT ACTIVATED", "CANTSEEATHING · 海湾浓雾弥漫", Color(0.76, 0.82, 0.88))
		"STILLLIKEDRESSINGUP":
			cycle_active_outfit(true)
			show_banner("CHEAT ACTIVATED", "STILLLIKEDRESSINGUP · 汤米已即时更换经典行头！", Color(1.0, 0.44, 0.82))
		"LIFEISPASSINGMEBY":
			fast_clock_cheat = not fast_clock_cheat
			day_cycle_speed = (1000.0 / FAST_CLOCK_MS_PER_GAME_MINUTE) / 60.0 if fast_clock_cheat else (1.0 / 60.0)
			show_banner("CHEAT ACTIVATED", "LIFEISPASSINGMEBY · 昼夜时钟加速 %s" % ("已开启" if fast_clock_cheat else "已恢复"), Color(1.0, 0.78, 0.34))
		"COMEFLYWITHME":
			flying_cars_cheat = not flying_cars_cheat
			show_banner("CHEAT ACTIVATED", "COMEFLYWITHME · 飞车模式 %s" % ("已开启" if flying_cars_cheat else "已关闭"), Color(0.45, 0.94, 1.0))
		"GRIPISEVERYTHING":
			grip_cheat = not grip_cheat
			show_banner("CHEAT ACTIVATED", "GRIPISEVERYTHING · 赛道级超高抓地力 %s" % ("已开启" if grip_cheat else "已关闭"), Color(0.36, 1.0, 0.74))
		"ONSPEED":
			Engine.time_scale = 1.35 if Engine.time_scale < 1.2 else 1.0
			show_banner("CHEAT ACTIVATED", "ONSPEED · 罪恶都市极速时间 %s" % ("x1.35" if Engine.time_scale > 1.1 else "已恢复"), Color(1.0, 0.72, 0.28))
		"BOOOOOORING":
			Engine.time_scale = 0.65 if Engine.time_scale > 0.8 else 1.0
			show_banner("CHEAT ACTIVATED", "BOOOOOORING · 慢动作模式 %s" % ("x0.65" if Engine.time_scale < 0.8 else "已恢复"), Color(0.62, 0.82, 1.0))
		"SEAWAYS":
			amphibious_cheat = not amphibious_cheat
			if pl != null and is_instance_valid(pl) and spawner != null and spawner.has_method("spawn_vehicle"):
				var s_pos: Vector3 = Vector3(134.0, -0.24, 304.0) if pl.global_position.x > 80.0 else Vector3(-102.0, -0.24, 320.0)
				spawner.call("spawn_vehicle", "squalo", s_pos, 0.0, "PARKED", Color(0.08, 0.94, 0.88))
				set_gps_target(s_pos, "Squalo 竞速艇已备好", Color(0.12, 0.94, 0.92))
			show_banner("CHEAT ACTIVATED", "SEAWAYS · 车辆水面浮行%s + Squalo 竞速艇已备好！" % ("已开启" if amphibious_cheat else "已关闭"), Color(0.12, 0.94, 0.92))
		"HESOYAM":
			add_cash(25000, "经典秘籍注资")
			if pl != null and is_instance_valid(pl):
				pl.set("hp", float(pl.get("max_hp")))
				pl.set("armor", 100.0)
			show_banner("CHEAT ACTIVATED", "HESOYAM · 满血满甲 +$25,000！", Color(0.36, 1.0, 0.56))
	AudioManager.play_sfx("mission_pass", -5.0, 1.18)


func push_social_post(handle: String, tag: String, text: String, likes: String = "12.8K") -> void:
	var post := {"handle": handle, "tag": tag, "text": text, "likes": likes}
	social_posts.push_front(post)
	if social_posts.size() > 10:
		social_posts.resize(10)
	record_brief(handle, text, Color(1.0, 0.46, 0.84))
	social_post_pushed.emit(post)


var _cli_screenshot_path: String = ""
var _cli_shot_mode: String = "sunset"
var _cli_self_test_path: String = ""
var _cli_frame_counter: int = 0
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


func is_frontend_cli_shot_mode() -> bool:
	if _cli_screenshot_path == "":
		return false
	return _cli_shot_mode in [
		"stinger", "intro", "legal", "main_menu", "menu_game",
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
	if player == null or not is_instance_valid(player):
		return
	_cli_frame_counter += 1
	var pl: PlayerController = player as PlayerController
	if not _cli_started:
		_cli_started = true
		_cli_start_pos = pl.global_position
		if _cli_screenshot_path != "":
			var fe_node: Node = get_node_or_null("/root/FrontendMenu")
			if _cli_shot_mode.begins_with("pause_") and _cli_shot_mode != "pause_suite":
				set_clock_time(18, 30)
				set_weather_mode("EXTRASUNNY", false, true)
				if fe_node != null and fe_node.has_method("open_pause_menu"):
					fe_node.call("open_pause_menu", _cli_shot_mode.trim_prefix("pause_"))
				return
			elif _cli_shot_mode == "pause_suite":
				set_clock_time(18, 30)
				set_weather_mode("EXTRASUNNY", false, true)
				add_cash(15000, "")
				save_game_to_slot(1, false)
				if fe_node != null and fe_node.has_method("open_pause_menu"):
					fe_node.call("open_pause_menu", "map")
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
					pl.global_position = Vector3(84.5, 4.35, 1344.0)
					pl.rotation.y = -2.35
					pl.cam_yaw = -2.35
					pl.cam_pitch = -0.10
					if city_root is ViceCityWorld:
						(city_root as ViceCityWorld).force_load_around(pl.global_position)
				"ocean_sunset":
					set_clock_time(18, 35)
					set_weather_mode("EXTRASUNNY", false, true)
					pl.global_position = Vector3(244.5, 4.35, 1286.0)
					pl.rotation.y = 0.25
					pl.cam_yaw = 0.25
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
					pl.global_position = Vector3(244.5, 4.35, 1286.0)
					pl.rotation.y = 0.25
					pl.cam_yaw = 0.25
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
			pl.global_position = Vector3(83.0, 4.35, 849.8)
			pl.rotation.y = 2.65
			pl.cam_yaw = -1.32
			pl.cam_pitch = -0.05
			if city_root is ViceCityWorld:
				(city_root as ViceCityWorld).force_load_around(pl.global_position)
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
			var pim1: Image = get_viewport().get_texture().get_image()
			if pim1 != null:
				pim1.save_png(p_base + "_1_pause_map.png")
			if fe_p != null and fe_p.has_method("open_pause_menu"):
				fe_p.call("open_pause_menu", "game")
		elif _cli_frame_counter == 30:
			var pim2: Image = get_viewport().get_texture().get_image()
			if pim2 != null:
				pim2.save_png(p_base + "_2_pause_save.png")
			if fe_p != null and fe_p.has_method("open_pause_menu"):
				fe_p.call("open_pause_menu", "briefs")
		elif _cli_frame_counter == 42:
			var pim3: Image = get_viewport().get_texture().get_image()
			if pim3 != null:
				pim3.save_png(p_base + "_3_pause_briefs.png")
			if fe_p != null and fe_p.has_method("open_pause_menu"):
				fe_p.call("open_pause_menu", "stats")
		elif _cli_frame_counter == 54:
			var pim4: Image = get_viewport().get_texture().get_image()
			if pim4 != null:
				pim4.save_png(p_base + "_4_pause_stats.png")
			if fe_p != null and fe_p.has_method("open_pause_menu"):
				fe_p.call("open_pause_menu", "options_audio")
		elif _cli_frame_counter == 66:
			var pim5: Image = get_viewport().get_texture().get_image()
			if pim5 != null:
				pim5.save_png(p_base + "_5_pause_audio.png")
			if fe_p != null and fe_p.has_method("open_pause_menu"):
				fe_p.call("open_pause_menu", "exit")
		elif _cli_frame_counter == 78:
			var pim6: Image = get_viewport().get_texture().get_image()
			if pim6 != null:
				pim6.save_png(p_base + "_6_pause_exit.png")
			delete_save_slot(1)
			get_tree().paused = false
			VCAssetLoader.clear_cache()
			get_tree().quit(0)
			return
	elif _cli_screenshot_path != "" and _cli_frame_counter == 26:
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png(_cli_screenshot_path)
		VCAssetLoader.clear_cache()
		get_tree().quit(0)
		return

	if _cli_self_test_path != "":
		if _cli_frame_counter >= 4 and _cli_frame_counter <= 18:
			pl.velocity.z = -6.5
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
		if _cli_frame_counter == 180:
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
				c1.apply_melee_damage(fist_dmg, c1.global_position + Vector3(0.0, 1.0, 0.0), null, false)
				punch_after_hp = c1.hp
				c1.apply_melee_damage(fist_dmg * 1.65, c1.global_position + Vector3(0.0, 1.0, 0.0), null, true)
				combo_kd_ok = (not c1.is_dead and c1._knockdown_timer > 0.0 and c1.hp > 70.0)
				var c2: NpcActor = civ_cands[1]
				c2.max_hp = 100.0
				c2.hp = 100.0
				c2.apply_vehicle_hit(c2.global_position - Vector3(0.0, 0.0, 1.5), Vector3(0.0, 0.0, 7.0), null)
				bump_after_hp = c2.hp
				bump_survived_ok = (not c2.is_dead and c2._knockdown_timer > 0.0 and c2.hp > 60.0)
			var combat_hp_ok: bool = (veh_1000_ok and punch_after_hp >= 90.0 and combo_kd_ok and bump_survived_ok)
			var move_ok: bool = moved_dist > 0.35
			var act_ok: bool = (WeaponCatalog.WEAPONS.size() >= 30 and VehicleCatalog.VEHICLES.size() >= 75 and pl.armor >= 99.0 and moving_traffic >= 4 and walking_npcs >= 6 and prop_count > 10)
			var fps_now: float = Engine.get_frames_per_second()
			var proc_ms: float = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
			var phys_ms: float = Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
			var dc_now: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			var prims_now: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
			var report: Dictionary = {
				"passed": move_ok and act_ok and hud_ok and audio_ok and combat_hp_ok,
				"perf": {
					"fps": fps_now,
					"process_ms": snappedf(proc_ms, 0.01),
					"physics_ms": snappedf(phys_ms, 0.01),
					"draw_calls": dc_now,
					"primitives": prims_now
				},
				"steps": {
					"move": {"passed": move_ok, "detail": "Tommy moved %.2fm on Ocean Beach" % moved_dist},
					"act": {"passed": act_ok, "detail": "Weapons=%d Vehicles=%d ActiveVeh=%d MovingTraffic=%d Parked=%d NPCs=%d WalkingNPCs=%d Props=%d Armor=%.0f" % [WeaponCatalog.WEAPONS.size(), VehicleCatalog.VEHICLES.size(), veh_count, moving_traffic, parked_count, npc_count, walking_npcs, prop_count, pl.armor]},
					"hud": {"passed": hud_ok, "detail": "HUD active, district=%s, radio_stations=%d, weather=%s" % [current_district, RADIO_STATIONS.size(), weather_mode]},
					"audio": {"passed": audio_ok, "detail": "SfxVariants=%d EngineBanks=%d VoiceBanks=%d OggRadio=%d" % [sfx_var_cnt, eng_bank_cnt, voice_bank_cnt, ogg_radio_cnt]},
					"combat_hp": {"passed": combat_hp_ok, "detail": "Veh1000=%s Punch1HP=%.1f ComboKD=%s CarBump25kmhHP=%.1f" % [str(veh_1000_ok), punch_after_hp, str(combo_kd_ok), bump_after_hp]}
				}
			}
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
	_clock_ms_accum += delta * 1000.0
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


func _process(delta: float) -> void:
	_tick_cli_automation()
	if frontend_active or pause_menu_open or (get_tree() != null and get_tree().paused):
		return
	var unscaled_dt: float = delta / maxf(Engine.time_scale, 0.1)
	traffic_clock += delta
	_advance_game_clock(delta)
	night_factor = compute_night_factor(time_of_day)
	var target_rain: float = 1.0 if weather_mode in ["HURRICANE", "RAIN"] else (0.76 if weather_mode == "RAINY" else 0.0)
	rain_intensity = move_toward(rain_intensity, target_rain, delta * 1.8)
	road_wetness = compute_road_wetness(night_factor, rain_intensity)
	if adrenaline_timer > 0.0:
		adrenaline_timer = maxf(0.0, adrenaline_timer - unscaled_dt)
		if adrenaline_timer <= 0.0:
			_refresh_time_scale()

	if impact_jolt_timer > 0.0:
		impact_jolt_timer = maxf(0.0, impact_jolt_timer - unscaled_dt)
		if impact_jolt_timer <= 0.0:
			_refresh_time_scale()

	if focus_active:
		focus_meter = maxf(0.0, focus_meter - unscaled_dt * 14.5)
		if focus_meter <= 0.5:
			set_focus_mode(false)
	else:
		focus_meter = minf(100.0, focus_meter + unscaled_dt * 3.2)

	_update_wanted_decay(unscaled_dt)
	_update_crime_timers(unscaled_dt)
	_asset_income_tick += unscaled_dt
	if _asset_income_tick >= 45.0:
		_asset_income_tick = 0.0
		var generated_any: bool = false
		for i: int in range(properties.size()):
			var p: Dictionary = properties[i]
			if bool(p["owned"]) and int(p["daily_income"]) > 0:
				p["pending_income"] = mini(int(p["daily_income"]) * 4, int(p["pending_income"]) + int(p["daily_income"]))
				properties[i] = p
				generated_any = true
		if generated_any:
			property_state_changed.emit()
	if phone_open or world_map_open or player == null or not is_instance_valid(player) or player.get("current_vehicle") == null:
		if stunt_cam_active:
			set_stunt_slowmo(false)
	_refresh_time_scale()
	if player != null and is_instance_valid(player):
		_check_district(player.global_position)


func _register_input_actions() -> void:
	_bind_keys("move_forward", [KEY_W, KEY_UP])
	_bind_keys("move_back", [KEY_S, KEY_DOWN])
	_bind_keys("move_left", [KEY_A, KEY_LEFT])
	_bind_keys("move_right", [KEY_D, KEY_RIGHT])
	_bind_keys("sprint", [KEY_SHIFT])
	_bind_keys("walk_slow", [KEY_ALT])
	_bind_keys("jump_handbrake", [KEY_SPACE])
	_bind_keys("interact", [KEY_F, KEY_E])
	_bind_keys("reload", [KEY_R])
	_bind_keys("shop_buy", [KEY_B])
	_bind_keys("horn", [KEY_H])
	_bind_keys("camera_toggle", [KEY_V])
	_bind_keys("time_cycle", [KEY_T])
	_bind_keys("weather_toggle", [KEY_U])
	_bind_keys("thunder_bolt", [KEY_L])
	_bind_keys("wanted_boost", [KEY_P])
	_bind_keys("roadblock_trigger", [KEY_O])
	_bind_keys("radio_next", [KEY_X, KEY_PERIOD, KEY_BRACKETRIGHT])
	_bind_keys("radio_prev", [KEY_Z, KEY_COMMA, KEY_BRACKETLEFT])
	_bind_keys("mission_menu", [KEY_TAB])
	_bind_keys("drop_car", [KEY_G])
	_bind_keys("drop_heli", [KEY_J])
	_bind_keys("drop_boat", [KEY_K])
	_bind_keys("stunt_lineup", [KEY_Y])
	_bind_keys("heli_descend", [KEY_C, KEY_CTRL])
	_bind_keys("aircraft_rocket", [KEY_Q])
	_bind_keys("crouch_toggle", [KEY_C])
	_bind_keys("cover_shoulder", [KEY_Q])
	_bind_keys("char_switch", [KEY_QUOTELEFT, KEY_F2])
	_bind_keys("focus_toggle", [KEY_CAPSLOCK])
	_bind_keys("help_toggle", [KEY_F1])
	_bind_keys("graphics_preset", [KEY_F3])
	_bind_keys("surrender", [KEY_X])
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
	_bind_mouse("focus_toggle", MOUSE_BUTTON_MIDDLE)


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


func add_cash(amount: int, reason: String = "") -> void:
	cash = maxi(0, cash + amount)
	cash_changed.emit(cash, amount)
	if reason != "" and amount > 0:
		push_feed("现金入账", "%s (+$%d)" % [reason, amount], Color(0.36, 0.94, 0.54))


func spend_cash(cost: int) -> bool:
	if cash >= cost:
		cash -= cost
		cash_changed.emit(cash, -cost)
		return true
	push_feed("现金不足", "需要 $%d，汤米当前现金 $%d" % [cost, cash], Color(1.0, 0.36, 0.42))
	return false


func deposit_to_bank(_amount: int) -> bool:
	return false


func withdraw_from_bank(_amount: int) -> bool:
	return false


func apply_hospital_or_busted_fee(is_busted: bool = false) -> int:
	# 经典设定：医院医疗费 $100、被捕保释金按星级 $100~$600，出院/保释推进 12 小时游戏时间
	var fee: int = (100 * maxi(1, wanted_level)) if is_busted else 100
	var lost_cash: int = mini(cash, fee)
	cash = maxi(0, cash - lost_cash)
	cash_changed.emit(cash, -lost_cash)
	advance_game_hours(12.0)
	if is_busted:
		push_feed("VCPD 华盛顿海滩警局", "缴纳保释金 $%d，已释放至警局门口" % lost_cash, Color(0.42, 0.88, 1.0))
	else:
		push_feed("海滩综合医院 (Ocean View Hospital)", "急诊抢救费用 $%d，已恢复健康出院" % lost_cash, Color(1.0, 0.54, 0.78))
	return lost_cash


func _update_crime_timers(delta: float) -> void:
	if active_witness_timer > 0.0:
		active_witness_timer = maxf(0.0, active_witness_timer - delta)
		if active_witness_timer <= 0.0:
			active_witness_text = ""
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


func set_witness_alert_notice(msg: String, dur: float = 1.4) -> void:
	active_witness_text = msg
	active_witness_timer = maxf(active_witness_timer, dur)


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


func find_nearest_witness(crime_pos: Vector3, sight_range: float, hear_range: float, exclude_npc: Node = null) -> Node3D:
	var tree: SceneTree = get_tree()
	if tree == null:
		return null
	var target_eye: Vector3 = crime_pos + Vector3(0.0, 1.2, 0.0)
	var best: Node3D = null
	var best_d: float = 9999.0
	for n: Node in tree.get_nodes_in_group("npcs"):
		if n == exclude_npc or not (n is Node3D) or not is_instance_valid(n):
			continue
		if bool(n.get("is_dead")) or String(n.get("role")) != "civ":
			continue
		if String(n.get("ai_state")) == "driver_call_police":
			return n as Node3D # 已有目击者正在报警，不重复扎堆拨号
		var n3 := n as Node3D
		var d: float = n3.global_position.distance_to(crime_pos)
		if d >= best_d:
			continue
		var heard: bool = (hear_range > 0.0 and d <= hear_range)
		var saw: bool = (d <= sight_range and has_clear_world_los(n3.global_position + Vector3(0.0, 1.5, 0.0), target_eye))
		if heard or saw:
			best_d = d
			best = n3
	return best


func ensure_min_wanted_stars(min_stars: int, extra_heat: float, reason: String, crime_pos: Vector3, is_violent: bool = false) -> void:
	var target_h: float = maxf(wanted_heat + extra_heat, _min_heat_for_stars(min_stars))
	report_crime_event(maxf(0.0, target_h - wanted_heat), reason, crime_pos, is_violent)


func _dispatch_witness_911(crime_pos: Vector3, sight_r: float, hear_r: float, call_label: String, min_stars: int, heat_amt: float, is_violent: bool, call_dur: float = 4.6, exclude_npc: Node = null) -> bool:
	var now_ms: int = Time.get_ticks_msec()
	if now_ms - _last_witness_spawn_ms < 1800:
		return false
	var w: Node3D = find_nearest_witness(crime_pos, sight_r, hear_r, exclude_npc)
	if w == null:
		return false
	if String(w.get("ai_state")) == "driver_call_police":
		return true
	if w.has_method("start_witness_911_call"):
		_last_witness_spawn_ms = now_ms
		w.call("start_witness_911_call", call_label, min_stars, heat_amt, is_violent, call_dur)
		return true
	return false


func evaluate_crime(crime_type: String, crime_pos: Vector3, opts: Dictionary = {}) -> String:
	## 真实 GTA 5/6 三层犯罪判定引擎：警方直接目击/听见 -> 市民目击者 911 报警（可打断/可逃离） -> 无人目击保持 0 星
	var exclude_npc: Node = opts.get("exclude_npc", null)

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

		"brandish_refused":
			ensure_min_wanted_stars(1, 36.0, "无视警员警告公然持械", crime_pos, false)
			return "police_direct"

		"provoke_police":
			ensure_min_wanted_stars(1, 34.0, "当街挑衅并妨碍警员公务", crime_pos, false)
			return "police_direct"

		"steal_police_veh":
			ensure_min_wanted_stars(2, 60.0, "抢夺 VCPD 警务载具（车载电台报警）", crime_pos, true)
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
				set_police_warning_notice("⚠ 警车鸣笛警告：注意驾驶，切勿冲撞警车！", 2.4)
				AudioManager.play_sfx("horn", -5.0, 0.86)
				push_feed("VCPD 巡逻警车", "“喂！看路开车！再撞警车直接拘捕！”（轻微刮蹭未涨星）", Color(0.55, 0.88, 1.0))
				return "unwitnessed"

		"steal_parked_car":
			var obs_p: Dictionary = find_observing_police(crime_pos, 32.0, 0.0)
			if bool(obs_p["observed"]):
				ensure_min_wanted_stars(1, 36.0, "在警员视野内盗窃车辆", crime_pos, false)
				return "police_direct"
			return "unwitnessed"

		"carjack_civ":
			var obs_cj: Dictionary = find_observing_police(crime_pos, 38.0, 12.0)
			if bool(obs_cj["observed"]):
				ensure_min_wanted_stars(1, 40.0, "在警员面前当街抢车", crime_pos, false)
				return "police_direct"
			if wanted_level > 0:
				add_crime_heat(14.0, "逃逸途中再次抢车")
				return "witness_911"
			var victim: Node = opts.get("victim_npc", null)
			if victim != null and is_instance_valid(victim) and not bool(victim.get("is_dead")) and randf() < 0.55:
				if victim.has_method("start_witness_911_call"):
					victim.call("start_witness_911_call", "当街抢夺市民车辆", 1, 38.0, false, 4.8)
					return "witness_911"
			if _dispatch_witness_911(crime_pos, 24.0, 0.0, "当街抢夺市民车辆", 1, 38.0, false, 4.8, exclude_npc):
				return "witness_911"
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
			_recent_civ_kills_timer = 35.0
			var hear_r: float = 46.0 if is_gun else 8.0
			var sight_r: float = 36.0 if is_gun else 24.0
			var obs_k: Dictionary = find_observing_police(crime_pos, sight_r, hear_r)
			if bool(obs_k["observed"]):
				var k_stars: int = 3 if _recent_civ_kills >= 4 else 2
				ensure_min_wanted_stars(k_stars, 52.0, "当着警员行凶杀害市民" if is_gun else "当着警员殴打致死市民", crime_pos, true)
				return "police_direct"
			if wanted_level > 0:
				var extra_k: float = 24.0 if is_gun else 16.0
				add_crime_heat(extra_k, "通缉期间继续伤及市民")
				violent_crime_committed = true
				return "witness_911"
			# 经典罪恶都市治安规则：连续杀害市民 2 人起 VCPD 自动广播通缉，4 人升 2 星，7 人升 3 星！
			if _recent_civ_kills >= 2:
				var auto_s: int = 3 if _recent_civ_kills >= 7 else (2 if _recent_civ_kills >= 4 else 1)
				ensure_min_wanted_stars(auto_s, 44.0 if auto_s == 1 else (112.0 if auto_s == 2 else 210.0), "罪恶都市连环行凶通缉", crime_pos, true)
				return "police_direct"
			var w_sight: float = 28.0 if is_gun else 18.0
			var w_hear: float = 32.0 if is_gun else 0.0
			var w_stars: int = 1
			var w_heat: float = 42.0
			var w_label: String = "当街枪击致死市民" if is_gun else "街头暴力致死市民"
			if _dispatch_witness_911(crime_pos, w_sight, w_hear, w_label, w_stars, w_heat, true, 3.8, exclude_npc):
				return "witness_911"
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
				return "witness_911"
			if fatal and _recent_civ_kills >= 2:
				var veh_stars: int = 3 if _recent_civ_kills >= 7 else (2 if _recent_civ_kills >= 4 else 1)
				ensure_min_wanted_stars(veh_stars, 44.0 if veh_stars == 1 else (112.0 if veh_stars == 2 else 210.0), "当街恶性驾车撞人致死", crime_pos, true)
				return "police_direct"
			if fatal and _dispatch_witness_911(crime_pos, 30.0, 14.0, "驾车肇事撞死行人", 1, 42.0, true, 3.6, exclude_npc):
				return "witness_911"
			return "unwitnessed"

		"gunshot_public":
			broadcast_street_panic(crime_pos, 44.0)
			_public_shots_recent += 1
			_public_shots_reset_timer = 7.5
			var obs_s: Dictionary = find_observing_police(crime_pos, 36.0, 48.0)
			if bool(obs_s["observed"]):
				if wanted_level == 0:
					ensure_min_wanted_stars(1, 38.0, "在警员附近非法鸣枪", crime_pos, true)
				elif wanted_level == 1 and not violent_crime_committed:
					violent_crime_committed = true
					ensure_min_wanted_stars(2, 48.0, "通缉期间开枪拒捕", crime_pos, true)
				return "police_direct"
			if wanted_level == 0 and _public_shots_recent >= 3:
				if _dispatch_witness_911(crime_pos, 28.0, 34.0, "街头非法鸣枪扰乱治安", 1, 36.0, true, 4.5, exclude_npc):
					_public_shots_recent = 0
					return "witness_911"
			return "unwitnessed"

		"explosion":
			var obs_ex: Dictionary = find_observing_police(crime_pos, 65.0, 75.0)
			if bool(obs_ex["observed"]):
				ensure_min_wanted_stars(maxi(2, wanted_level), 85.0, "当街引爆剧烈爆炸物", crime_pos, true)
				return "police_direct"
			if wanted_level > 0:
				add_crime_heat(70.0, "通缉期间使用爆炸物")
				violent_crime_committed = true
				return "witness_911"
			if _dispatch_witness_911(crime_pos, 50.0, 62.0, "市区发生剧烈爆炸袭击", 2, 118.0, true, 3.6, exclude_npc):
				return "witness_911"
			return "unwitnessed"

		_:
			return "unwitnessed"


func report_crime_event(amount: float, reason: String, crime_pos: Vector3, is_violent: bool = false) -> void:
	if is_violent:
		violent_crime_committed = true
	last_seen_crime_pos = crime_pos
	suspect_outfit_known = true
	if player != null and is_instance_valid(player):
		var cv: Object = player.get("current_vehicle")
		if cv != null and is_instance_valid(cv):
			suspect_vehicle_known = true
			suspect_vehicle_ref = cv
	add_crime_heat(amount, reason)


func add_crime_heat(amount: float, reason: String = "") -> void:
	wanted_heat = clampf(wanted_heat + amount, 0.0, 850.0)
	var base_cd: float = 11.0 + float(wanted_level) * 4.2
	if suspect_outfit_known:
		base_cd += 2.5
	if suspect_vehicle_known:
		base_cd += 2.5
	wanted_cooldown_timer = base_cd
	if player != null and is_instance_valid(player):
		last_seen_crime_pos = player.global_position
		var p_v0: Vector3 = player.velocity
		var cv0: Object = player.get("current_vehicle")
		if cv0 != null and is_instance_valid(cv0) and "velocity" in cv0:
			p_v0 = cv0.get("velocity")
		last_seen_player_vel = Vector3(p_v0.x, 0.0, p_v0.z)
		_time_since_last_seen = 0.0
		suspect_outfit_known = true
		var cv: Object = player.get("current_vehicle")
		if cv != null and is_instance_valid(cv):
			suspect_vehicle_known = true
			suspect_vehicle_ref = cv

	var new_stars: int = _stars_for_heat(wanted_heat)
	if new_stars != wanted_level:
		var increased: bool = new_stars > wanted_level
		wanted_level = new_stars
		wanted_changed.emit(wanted_level, wanted_heat)
		if increased and reason != "":
			var agency: String = "美国陆军装甲部队" if wanted_level >= 6 else ("VCPD 特警战术队 (SWAT)" if wanted_level >= 4 else ("罪恶都市缉毒重案组 (Vice Squad)" if wanted_level == 3 else "VCPD 警务调度"))
			push_feed(agency, "通缉升至 %d 星：%s" % [wanted_level, reason], Color(1.0, 0.30, 0.42))
			if wanted_level == 3:
				push_feed("VCPD 空中支援", "3 星通缉生效：猎鹰警用直升机与前方钉刺带路障已获准出动！", Color(1.0, 0.52, 0.28))
			elif wanted_level == 4:
				push_social_post("VCPD 警务频道", "4 星通缉", "市区爆发重火力交火！SWAT 特警队与警用直升机已全面封锁街区！", "ALERT")
			elif wanted_level == 6:
				push_social_post("巴克斯特空军基地", "6 星戒严", "罪恶都市拉响最高 6 星通缉！国民警卫队与阿帕奇武装直升机正在封锁跨海大桥！", "LOCKDOWN")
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
	if wanted_level == 0 and wanted_heat <= 0.0:
		return
	wanted_level = 0
	wanted_heat = 0.0
	wanted_cooldown_timer = 0.0
	in_police_sight = false
	wanted_flashing = false
	suspect_outfit_known = false
	suspect_vehicle_known = false
	suspect_vehicle_ref = null
	violent_crime_committed = false
	_cops_killed_this_chase = 0
	_recent_civ_kills = 0
	_public_shots_recent = 0
	_police_bump_count = 0
	active_witness_text = ""
	active_witness_timer = 0.0
	active_police_warning_text = ""
	active_police_warning_timer = 0.0
	wanted_changed.emit(0, 0.0)
	if announce:
		push_feed("警报解除", "已彻底脱离警方视野搜捕锥，通缉清零", Color(0.35, 0.92, 1.0))


func get_suspect_description_tag() -> String:
	if wanted_level <= 0:
		return ""
	var tags: PackedStringArray = PackedStringArray()
	if in_police_sight:
		tags.append("视野锁定中")
	else:
		tags.append("隐蔽消星 %.0fs" % maxf(0.0, wanted_cooldown_timer))
	if suspect_vehicle_known:
		tags.append("车牌已通报")
	if suspect_outfit_known:
		tags.append("衣着已记录")
	return " · ".join(tags)


func trigger_helicopter_wanted_pursuit() -> void:
	var target_heat: float = 240.0
	if wanted_level == 3:
		target_heat = 380.0
	elif wanted_level == 4:
		target_heat = 540.0
	elif wanted_level >= 5:
		target_heat = 720.0
	add_crime_heat(maxf(30.0, target_heat - wanted_heat), "调度猎鹰警用/军用直升机探照灯搜捕锥")
	if spawner != null and is_instance_valid(spawner) and spawner.has_method("dispatch_police_helicopter_if_needed"):
		spawner.call("dispatch_police_helicopter_if_needed", true)


func trigger_police_roadblock_pursuit() -> void:
	var target_heat: float = maxf(240.0, wanted_heat)
	add_crime_heat(maxf(30.0, target_heat - wanted_heat), "VCPD 在前方干道布设封锁路障与破胎钉刺带")
	if spawner != null and is_instance_valid(spawner) and spawner.has_method("deploy_police_roadblock_ahead"):
		spawner.call("deploy_police_roadblock_ahead", true)


func get_police_search_target() -> Vector3:
	## 警方共享搜索目标：目视锁定期间追踪玩家真实位置；脱离视野后只搜查最后目击点与惯性外推方向（不再穿墙开透视！）
	if in_police_sight and player != null and is_instance_valid(player):
		return player.global_position
	var drift_t: float = clampf(_time_since_last_seen * 0.45, 0.0, 2.2)
	var est: Vector3 = last_seen_crime_pos + last_seen_player_vel * drift_t
	if est.length_squared() < 1.0 and player != null and is_instance_valid(player):
		return player.global_position
	return est


func _check_police_line_of_sight() -> bool:
	if wanted_level <= 0 or player == null or not is_instance_valid(player):
		return false
	var p_pos: Vector3 = player.global_position
	var p_eye: Vector3 = p_pos + Vector3(0.0, 1.35, 0.0)
	var disguise_mult: float = 0.62 if (not suspect_outfit_known and not suspect_vehicle_known) else 1.0
	var tree: SceneTree = get_tree()
	if tree == null:
		return false

	# 检查玩家是否已更换被通报的车辆
	var cur_veh: Object = player.get("current_vehicle")
	if suspect_vehicle_known and cur_veh != suspect_vehicle_ref and cur_veh != null:
		suspect_vehicle_known = false
		suspect_vehicle_ref = cur_veh
		push_feed("更换逃逸车辆", "新车辆车牌尚未录入警方电台，搜捕识别半径缩小！", Color(0.42, 0.96, 0.82))

	# 1) 警用/军用直升机高空探照锥 (68m 半径，且需高空视线不被摩天楼遮挡)
	for h: Node in tree.get_nodes_in_group("police_helicopters"):
		if h is Node3D and is_instance_valid(h) and not bool(h.get("is_destroyed")):
			var h3 := h as Node3D
			var d_xz: float = Vector2(h3.global_position.x - p_pos.x, h3.global_position.z - p_pos.z).length()
			if d_xz < 64.0 * disguise_mult and has_clear_world_los(h3.global_position - Vector3(0.0, 1.0, 0.0), p_eye):
				return true

	# 2) 警车前向 110 度扇形视野搜捕锥 (54m) 与近身环视 (16m)，增加真实建筑墙体遮挡检测
	for v: Node in tree.get_nodes_in_group("vehicles"):
		if v is Node3D and is_instance_valid(v) and bool(v.get("is_police")) and not bool(v.get("is_destroyed")):
			if v.get("driver_player") != null:
				continue
			var v3 := v as Node3D
			var to_p: Vector3 = p_pos - v3.global_position
			var dist: float = Vector2(to_p.x, to_p.z).length()
			var v_eye: Vector3 = v3.global_position + Vector3(0.0, 1.45, 0.0)
			if dist < 16.0 * disguise_mult and has_clear_world_los(v_eye, p_eye):
				return true
			if dist < 54.0 * disguise_mult:
				var fwd: Vector3 = -v3.global_transform.basis.z
				var dir2 := Vector2(to_p.x, to_p.z).normalized()
				var fwd2 := Vector2(fwd.x, fwd.z).normalized()
				if fwd2.dot(dir2) > 0.42 and has_clear_world_los(v_eye, p_eye):
					return true

	# 3) 徒步巡警/特警视野锥 (36m)，同样受真实建筑遮挡
	for cop: Node in tree.get_nodes_in_group("police_units"):
		if cop is Node3D and is_instance_valid(cop) and not bool(cop.get("is_dead")):
			var c3 := cop as Node3D
			var d_cop: float = c3.global_position.distance_to(p_pos)
			if d_cop < 36.0 * disguise_mult and has_clear_world_los(c3.global_position + Vector3(0.0, 1.55, 0.0), p_eye):
				return true
	return false


func _update_wanted_decay(delta: float) -> void:
	if wanted_level <= 0 and wanted_heat <= 0.0:
		in_police_sight = false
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

	# 脱离所有警方扇形视野搜捕锥：星星开始闪烁进入冷却读秒！
	_time_since_last_seen += delta
	wanted_flashing = true
	var decay_speed: float = 1.0
	if not suspect_outfit_known:
		decay_speed += 0.45
	if not suspect_vehicle_known:
		decay_speed += 0.35

	if wanted_cooldown_timer > 0.0:
		wanted_cooldown_timer = maxf(0.0, wanted_cooldown_timer - delta * decay_speed)
		return

	wanted_heat = maxf(0.0, wanted_heat - delta * 34.0 * decay_speed)
	var target_stars: int = _stars_for_heat(wanted_heat)
	if target_stars != wanted_level:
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


func compute_gps_route(from_pos: Vector3) -> PackedVector3Array:
	var pts := PackedVector3Array()
	if not has_gps_target:
		return pts
	pts.append(from_pos)
	var dist: float = Vector2(from_pos.x - gps_target_pos.x, from_pos.z - gps_target_pos.z).length()
	var non_road_travel: bool = false
	if player != null and is_instance_valid(player) and "current_vehicle" in player:
		var cv: Object = player.get("current_vehicle")
		if cv != null and is_instance_valid(cv) and "domain" in cv and String(cv.get("domain")) != "land":
			non_road_travel = true
	if dist > 28.0 and not non_road_travel:
		var from_east: bool = from_pos.x > 130.0
		var to_east: bool = gps_target_pos.x > 130.0
		var from_west: bool = from_pos.x < -105.0
		var to_west: bool = gps_target_pos.x < -105.0
		var crosses_bay: bool = (from_east and not to_east) or (to_east and not from_east) or (from_west and not to_west) or (to_west and not from_west)

		if crosses_bay:
			var best_bz: float = causeway_z_coords[0]
			var best_cost: float = 999999.0
			for bz: float in causeway_z_coords:
				var c: float = absf(from_pos.z - bz) + absf(gps_target_pos.z - bz)
				if c < best_cost:
					best_cost = c
					best_bz = bz
			var start_rx: float = _nearest_coord(from_pos.x, road_x_coords)
			var end_rx: float = _nearest_coord(gps_target_pos.x, road_x_coords)
			for wp: Vector3 in [
				Vector3(start_rx, 0.25, from_pos.z),
				Vector3(start_rx, 0.25, best_bz),
				Vector3(end_rx, 0.25, best_bz),
				Vector3(end_rx, 0.25, gps_target_pos.z),
			]:
				if pts[pts.size() - 1].distance_to(wp) > 8.0:
					pts.append(wp)
		else:
			var snap_x: float = _nearest_coord(from_pos.x, road_x_coords)
			var snap_z: float = _nearest_coord(gps_target_pos.z, road_z_coords)
			for wp2: Vector3 in [
				Vector3(snap_x, 0.25, from_pos.z),
				Vector3(snap_x, 0.25, snap_z),
				Vector3(gps_target_pos.x, 0.25, snap_z),
			]:
				if pts[pts.size() - 1].distance_to(wp2) > 8.0:
					pts.append(wp2)
	pts.append(gps_target_pos)
	return pts


func _nearest_coord(val: float, coords: Array[float]) -> float:
	var best: float = coords[0]
	var best_d: float = absf(val - best)
	for c: float in coords:
		var d: float = absf(val - c)
		if d < best_d:
			best_d = d
			best = c
	return best


func push_feed(speaker: String, text: String, accent: Color = Color(0.0, 0.96, 0.84)) -> void:
	record_brief(speaker, text, accent)
	feed_message_pushed.emit(speaker, text, accent)


func show_banner(title: String, subtitle: String, accent: Color = Color(1.0, 0.78, 0.22)) -> void:
	record_brief(title, subtitle, accent)
	banner_triggered.emit(title, subtitle, accent)


func show_help_message(bbcode_text: String, duration: float = 5.2) -> void:
	record_brief("提示", bbcode_text, Color(0.76, 0.96, 0.86))
	help_message_pushed.emit(bbcode_text, duration)


func show_vehicle_title(vehicle_name: String) -> void:
	vehicle_title_pushed.emit(vehicle_name)


func notify_hit(is_kill: bool, is_headshot: bool = false) -> void:
	if is_kill:
		total_kills += 1
		focus_meter = minf(100.0, focus_meter + (18.0 if is_headshot else 10.0))
	else:
		focus_meter = minf(100.0, focus_meter + 3.5)
	if is_headshot:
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
	set_radio_station(radio_station_index + step, notify, true)


func set_weather_mode(mode_name: String, announce: bool = true, instant: bool = false) -> void:
	var norm: String = mode_name.to_upper()
	if norm == "CLEAR":
		norm = "SUNNY"
	elif norm == "RAIN":
		norm = "RAINY"
	if not (norm in TimeCycleData.WEATHER_TYPES):
		norm = "SUNNY"
	weather_mode = norm
	var is_wet: bool = weather_mode in ["RAINY", "HURRICANE"]
	if instant:
		rain_intensity = 1.0 if weather_mode == "HURRICANE" else (0.78 if weather_mode == "RAINY" else 0.0)
	night_factor = compute_night_factor(time_of_day)
	road_wetness = compute_road_wetness(night_factor, rain_intensity)
	if announce:
		var labels: Dictionary = {
			"SUNNY": "晴朗海岸 (Sunny)",
			"EXTRASUNNY": "艳阳热浪 (Extra Sunny)",
			"CLOUDY": "热带多云 (Cloudy)",
			"RAINY": "热带阵雨 (Rainy)",
			"FOGGY": "海湾浓雾 (Foggy)",
			"HURRICANE": "迈阿密热带雷暴飓风 (Hurricane)",
		}
		push_feed("气象播报", "罪恶都市天气已切换为：%s" % String(labels.get(weather_mode, weather_mode)), Color(0.36, 0.88, 1.0) if is_wet else Color(1.0, 0.86, 0.44))


func set_rain_weather(enable_rain: bool, announce: bool = true, instant: bool = false) -> void:
	set_weather_mode("HURRICANE" if enable_rain else "SUNNY", announce, instant)


func toggle_weather() -> void:
	var idx: int = TimeCycleData.WEATHER_TYPES.find(weather_mode)
	var next_mode: String = TimeCycleData.WEATHER_TYPES[(idx + 1) % TimeCycleData.WEATHER_TYPES.size()]
	set_weather_mode(next_mode, true, false)


func trigger_adrenaline(duration: float = 16.0) -> void:
	adrenaline_timer = maxf(adrenaline_timer, duration)
	Engine.time_scale = 0.62
	push_feed("⚡ 肾上腺素药丸 (Adrenaline)", "时间流速放缓 · 近战与反应速度大幅强化 (%ds)" % int(duration), Color(1.0, 0.42, 0.88))


func is_raining() -> bool:
	return weather_mode in ["RAINY", "HURRICANE", "RAIN"]


var rampages_completed: Array[int] = []
var side_jobs_completed: Array[String] = []
var stunt_jumps_completed: int = 0


func get_criminal_rating() -> Dictionary:
	var owned_props: int = 0
	for p: Dictionary in properties:
		if bool(p.get("owned", false)):
			owned_props += 1
	var score: int = int(cash / 500) + completed_missions.size() * 120 + owned_props * 180 + hidden_packages_collected.size() * 35 + rampages_completed.size() * 90 + total_kills * 8
	var title: String = "Upstanding Citizen (守法市民)"
	if score >= 5000:
		title = "Godfather (罪恶教父)"
	elif score >= 3200:
		title = "Don (维尔切蒂教父)"
	elif score >= 2000:
		title = "Kingpin (海湾霸主)"
	elif score >= 1200:
		title = "Underboss (家族二把手)"
	elif score >= 700:
		title = "Capo (街区老大)"
	elif score >= 380:
		title = "Hitman (王牌枪手)"
	elif score >= 180:
		title = "Associate (黑帮干将)"
	elif score >= 60:
		title = "Cleaner (街头清道夫)"
	return {"score": score, "title": title}


func get_completion_stats() -> Dictionary:
	var owned_props: int = 0
	for p: Dictionary in properties:
		if bool(p.get("owned", false)):
			owned_props += 1
	var m_done: int = mini(completed_missions.size(), 16)
	var p_done: int = mini(owned_props, properties.size())
	var pkg_done: int = mini(hidden_packages_collected.size(), 20)
	var r_done: int = mini(rampages_completed.size(), 8)
	var j_done: int = mini(side_jobs_completed.size(), 5)
	var pct: float = (
		(float(m_done) / 16.0) * 40.0
		+ (float(p_done) / maxf(1.0, float(properties.size()))) * 20.0
		+ (float(pkg_done) / 20.0) * 18.0
		+ (float(r_done) / 8.0) * 12.0
		+ (float(j_done) / 5.0) * 10.0
	)
	return {
		"percent": clampf(pct, 0.0, 100.0),
		"missions": m_done,
		"properties": p_done,
		"packages": pkg_done,
		"rampages": r_done,
		"side_jobs": j_done,
	}


func cycle_time_preset() -> void:
	if time_of_day < 15.0:
		time_of_day = 17.75
		weather_mode = "CLEAR"
		push_feed("天气与时刻", "切换至：罪恶海岸粉金日落 (17:45)", Color(1.0, 0.56, 0.72))
	elif time_of_day < 20.0:
		time_of_day = 22.5
		weather_mode = "CLEAR"
		push_feed("天气与时刻", "切换至：霓虹不夜城 (22:30)", Color(0.45, 0.88, 1.0))
	elif time_of_day < 23.0 and weather_mode != "RAIN":
		time_of_day = 23.25
		weather_mode = "RAIN"
		rain_intensity = 1.0
		push_feed("天气与时刻", "切换至：罪恶暴雨夜 (23:15 · 倾盆大雨)", Color(0.32, 0.82, 1.0))
	elif time_of_day >= 20.0:
		time_of_day = 6.3
		weather_mode = "CLEAR"
		push_feed("天气与时刻", "切换至：大西洋热带破晓 (06:20)", Color(1.0, 0.76, 0.42))
	else:
		time_of_day = 13.0
		weather_mode = "CLEAR"
		push_feed("天气与时刻", "切换至：迈阿密艳阳正午 (13:00)", Color(0.98, 0.92, 0.48))
	night_factor = compute_night_factor(time_of_day)
	road_wetness = compute_road_wetness(night_factor, rain_intensity)


func cycle_graphics_preset() -> void:
	var is_macos: bool = (OS.get_name() == "macOS")
	match graphics_preset:
		"COOL":
			graphics_preset = "ECO"
			if is_macos:
				push_feed("画质与温控 [F3]", "切换至：极致省电静音 (40FPS · 极低发热)", Color(0.42, 0.96, 0.68))
			else:
				push_feed("画质与帧率 [F3]", "切换至：轻量省电模式 (60FPS · 低负载)", Color(0.42, 0.96, 0.68))
		"ECO":
			graphics_preset = "CINEMA"
			if is_macos:
				push_feed("画质与温控 [F3]", "切换至：电影全特效 (60FPS · SSR/体积雾/2xMSAA)", Color(1.0, 0.78, 0.36))
			else:
				push_feed("画质与帧率 [F3]", "切换至：电影全特效 (120FPS · 40步SSR/体积雾/2xMSAA)", Color(1.0, 0.78, 0.36))
		_:
			graphics_preset = "COOL"
			if is_macos:
				push_feed("画质与温控 [F3]", "切换至：低温流畅默认 (60FPS · 写实PBR/SSAO)", Color(0.45, 0.88, 1.0))
			else:
				push_feed("画质与帧率 [F3]", "切换至：高刷畅玩默认 (120FPS · SSR/SSAO/2xMSAA)", Color(0.45, 0.88, 1.0))


func _check_district(pos: Vector3) -> void:
	var d_name: String = "DOWNTOWN"
	var sub: String = "市中心 · 海曼纪念体育场与摩天楼群"
	if use_real_vc_world:
		# 原版罪恶都市 1:1 街区边界（Godot X = VC_X, Godot Z = -VC_Y）
		if pos.x >= -1890.0 and pos.x <= -1208.0 and pos.z >= -230.0 and pos.z <= 1780.0:
			if pos.z <= 280.0:
				d_name = "FORT BAXTER AIR BASE"
				sub = "巴克斯特空军基地 · 军事禁区与阿帕奇停机坪"
			else:
				d_name = "ESCOBAR INT'L AIRPORT"
				sub = "埃斯科巴国际机场 · 航站楼、跑道与停机坪"
		elif pos.x >= -253.0 and pos.z >= 930.0:
			d_name = "OCEAN BEACH"
			sub = "海滩区 · 海滩大道、海景酒店与科尔特斯码头"
		elif pos.x >= -104.0 and pos.z >= 351.0 and pos.z < 930.0:
			d_name = "WASHINGTON BEACH"
			sub = "华盛顿海滩 · 肯·罗森伯格律所与海滩警局"
		elif pos.x >= 163.0 and pos.z < 351.0:
			d_name = "VICE POINT"
			sub = "罪恶角 · 马里布夜总会与北点购物中心"
		elif pos.x >= -748.0 and pos.x < -104.0 and pos.z >= 241.0 and pos.z <= 818.0:
			d_name = "STARFISH ISLAND"
			sub = "海星岛 · 迪亚兹豪宅 / 维尔切蒂庄园"
		elif pos.x >= -214.0 and pos.x < 163.0 and pos.z >= -798.0 and pos.z < 241.0:
			d_name = "LEAF LINKS"
			sub = "绿叶高尔夫俱乐部 · 热带海湾球场"
		elif pos.x >= -214.0 and pos.x < 163.0 and pos.z < -798.0:
			d_name = "PRAWN ISLAND"
			sub = "虾岛 · 星际环球电影制片厂"
		elif pos.x < -214.0 and pos.z <= -413.0:
			d_name = "DOWNTOWN"
			sub = "市中心 · 海曼纪念体育场与摩天楼群"
		elif pos.x < -578.0 and pos.z > -413.0 and pos.z <= 241.0:
			d_name = "LITTLE HAITI"
			sub = "小海地 · 印钞厂与考夫曼出租车行"
		elif pos.x < -748.0 and pos.z > 241.0 and pos.z <= 899.0:
			d_name = "LITTLE HAVANA"
			sub = "小哈瓦那 · 阳光车行与古巴帮街区"
		elif pos.x < -253.0 and pos.z > 899.0:
			d_name = "VICEPORT"
			sub = "罪恶港 · 造船厂与远洋深水码头"
		else:
			d_name = "VICE BAY"
			sub = "罪恶海湾"
		if d_name != current_district:
			current_district = d_name
			district_changed.emit(d_name, sub)
		return
	if pos.z > 518.0 and pos.x <= -110.0:
		if pos.x <= -410.0 and pos.z <= 690.0:
			d_name = "FORT BAXTER AIR BASE"
			sub = "巴克斯特空军基地 · 军事禁区与阿帕奇停机坪"
		else:
			d_name = "ESCOBAR INT'L AIRPORT"
			sub = "埃斯科巴国际机场 · 双跑道、弧形航站楼与指挥塔台"
	elif pos.x >= 148.0:
		if pos.z <= -160.0:
			d_name = "VICE POINT"
			sub = "罪恶角 · 北点购物中心与马里布夜总会"
		elif pos.z < 125.0:
			d_name = "WASHINGTON BEACH"
			sub = "华盛顿海滩 · 罗森伯格律师事务所与海滩警局"
		else:
			d_name = "OCEAN BEACH"
			sub = "海滩区 · 海景酒店、海滩灯塔与科尔特斯游艇码头"
	elif pos.x > -120.0:
		if pos.z >= -120.0 and pos.z <= 120.0:
			d_name = "STARFISH ISLAND"
			sub = "海星岛 · 迪亚兹豪宅 / 维尔切蒂庄园"
		elif pos.z >= -232.0 and pos.z < -120.0 and pos.x >= 18.0:
			d_name = "LEAF LINKS"
			sub = "绿叶高尔夫俱乐部 · 热带岛屿球场"
		elif pos.z >= -372.0 and pos.z < -232.0:
			d_name = "PRAWN ISLAND"
			sub = "虾岛 · 星际环球电影制片厂"
		else:
			d_name = "VICE BAY CAUSEWAY"
			sub = "罪恶海湾跨海大桥"
	else:
		if pos.z <= -185.0:
			d_name = "DOWNTOWN"
			sub = "市中心 · 海曼纪念体育场与 VCN 新闻大楼"
		elif pos.z <= 45.0:
			d_name = "LITTLE HAITI"
			sub = "小海地 · 印钞厂与考夫曼出租车行"
		elif pos.z <= 268.0:
			d_name = "LITTLE HAVANA"
			sub = "小哈瓦那 · 阳光车行、罗宾娜咖啡馆与樱桃波普冰淇淋厂"
		else:
			d_name = "VICEPORT"
			sub = "罪恶港 · 造船厂与远洋深水集装箱码头"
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
				var tag_inner: String = raw.substr(i + 1, close_idx - i - 1).to_lower()
				if tag_inner in ["b", "/b", "i", "/i", "u", "/u", "center", "/center", "/color", "/font_size", "/url"] or tag_inner.begins_with("color=") or tag_inner.begins_with("font_size=") or tag_inner.begins_with("url=") or tag_inner.begins_with("img"):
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
	record_brief("肯·罗森伯格", "汤米，先回海滩大道的海景酒店安顿下来，随后去华盛顿海滩的律所找我商议对策。", Color(1.0, 0.78, 0.28))
	record_brief("桑尼·弗雷利", "汤米，把我们在罪恶都市被劫的钱和货查个水落石出，弗雷利家族从不吃哑巴亏。", Color(1.0, 0.36, 0.48))
	record_brief("海景酒店前台", "维尔切蒂先生，您的海景套房钥匙与存盘点已备妥，衣柜里挂好了迈阿密夏威夷衬衫。", Color(0.32, 0.92, 0.96))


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
		"autosave": true,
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
		"screen_shake": true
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
		"controls": ["control_scheme", "mouse_sens_x", "mouse_sens_y", "aim_sens", "invert_y", "steer_sens", "tap_to_sprint"],
		"gameplay": ["traffic_density", "targeting_mode", "classic_radar", "veh_cam_height", "pause_on_focus_loss", "autosave"],
		"graphics": ["graphics_preset_idx", "display_mode", "fps_limit_idx", "vsync", "distance_scale", "aa_mode", "shadow_quality", "ssao", "bloom_level", "brightness", "contrast"],
		"audio": ["music_volume", "sfx_volume", "dialogue_volume", "auto_tune", "default_radio_idx"],
		"accessibility": ["language", "subtitles", "subtitle_size", "help_text_size", "screen_shake"]
	}
	var target_keys: Array = keys_by_cat.get(category_id, defs.keys()) as Array
	for k_v: Variant in target_keys:
		var k: String = String(k_v)
		if defs.has(k):
			user_settings[k] = defs[k]
	apply_user_settings(true)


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

	if persist:
		save_user_settings()
	settings_changed.emit()


func get_completion_percentage() -> float:
	var mission_ratio: float = clampf(float(completed_missions.size()) / 16.0, 0.0, 1.0)
	var owned_props: int = 0
	for p: Dictionary in properties:
		if bool(p.get("owned", false)):
			owned_props += 1
	var prop_ratio: float = clampf(float(maxi(0, owned_props - 1)) / 8.0, 0.0, 1.0)
	var pkg_ratio: float = clampf(float(hidden_packages_collected.size()) / float(HIDDEN_PACKAGES_TOTAL), 0.0, 1.0)
	var extra_ratio: float = clampf(float(mini(stunts_completed, 5) + mini(stores_robbed, 5)) / 10.0, 0.0, 1.0)
	return snappedf((mission_ratio * 55.0 + prop_ratio * 25.0 + pkg_ratio * 15.0 + extra_ratio * 5.0), 0.1)


func get_criminal_rating_info() -> Dictionary:
	var score: int = int(cash / 250) + completed_missions.size() * 180 + total_kills * 12 + hidden_packages_collected.size() * 45 + stunts_completed * 35 + stores_robbed * 50
	for p: Dictionary in properties:
		if bool(p.get("owned", false)) and String(p.get("id", "")) != "ocean_view_hotel":
			score += 160
	var is_en: bool = (get_ui_lang() == "en")
	var title: String = "平民" if not is_en else "Citizen"
	if score >= 5000:
		title = "教父" if not is_en else "Godfather"
	elif score >= 3200:
		title = "罪恶霸主" if not is_en else "Kingpin"
	elif score >= 2000:
		title = "屠夫" if not is_en else "Butcher"
	elif score >= 1100:
		title = "家族副手" if not is_en else "Right-Hand Man"
	elif score >= 500:
		title = "金牌打手" if not is_en else "Enforcer"
	elif score >= 150:
		title = "街头马仔" if not is_en else "Associate"
	elif score >= 25:
		title = "街头混混" if not is_en else "Street Punk"
	return {"score": score, "title": title}


func _ensure_save_dir() -> void:
	var abs_dir: String = ProjectSettings.globalize_path(SAVE_DIR)
	if not DirAccess.dir_exists_absolute(abs_dir):
		DirAccess.make_dir_recursive_absolute(abs_dir)


static func _save_slot_path(slot_idx: int) -> String:
	return "%s/slot_%d.json" % [SAVE_DIR, clampi(slot_idx, 0, MANUAL_SAVE_SLOTS)]


func get_save_slot_meta(slot_idx: int) -> Dictionary:
	var is_auto: bool = (slot_idx == 0)
	var spath: String = _save_slot_path(slot_idx)
	if not FileAccess.file_exists(spath):
		return {
			"exists": false,
			"slot_index": slot_idx,
			"is_autosave": is_auto,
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
			"slot_index": slot_idx,
			"is_autosave": is_auto,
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
		"slot_index": slot_idx,
		"is_autosave": is_auto,
		"title": String(d.get("save_title", "Ocean Beach")),
		"district": String(d.get("district", "OCEAN BEACH")),
		"saved_at_text": String(d.get("saved_at_text", "")),
		"saved_at_unix": int(d.get("saved_at_unix", 0)),
		"clock_text": "%02d:%02d" % [int(d.get("clock_hours", 22)), int(d.get("clock_minutes", 0))],
		"day_num": int(d.get("clock_days_passed", 0)) + 1,
		"cash": int(d.get("cash", 0)),
		"completion_pct": float(d.get("completion_pct", 0.0))
	}


func list_save_slots(include_autosave: bool = true) -> Array[Dictionary]:
	var arr: Array[Dictionary] = []
	var start_idx: int = 0 if include_autosave else 1
	for i: int in range(start_idx, MANUAL_SAVE_SLOTS + 1):
		arr.append(get_save_slot_meta(i))
	return arr


func has_any_save_slot() -> bool:
	for i: int in range(0, MANUAL_SAVE_SLOTS + 1):
		if FileAccess.file_exists(_save_slot_path(i)):
			return true
	return false


func get_most_recent_save_slot() -> int:
	var best_slot: int = -1
	var best_ts: int = -1
	for i: int in range(0, MANUAL_SAVE_SLOTS + 1):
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


func save_game_to_slot(slot_idx: int, is_auto: bool = false, custom_title: String = "") -> bool:
	if active_mission_id != "" and not is_auto:
		return false
	_ensure_save_dir()
	var target_idx: int = 0 if is_auto else clampi(slot_idx, 1, MANUAL_SAVE_SLOTS)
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
			"pending_income": int(p.get("pending_income", 0))
		})
	var p_state: Dictionary = {
		"pos": [240.0, 4.4, 1272.0],
		"yaw": 0.0,
		"cam_yaw": 0.0,
		"cam_pitch": -0.14,
		"hp": 100.0,
		"armor": 50.0,
		"outfit_idx": int((protagonist_profiles["tommy"] as Dictionary).get("outfit_idx", 0))
	}
	if player != null and is_instance_valid(player):
		if player.has_method("export_save_dict"):
			p_state = player.call("export_save_dict") as Dictionary
		else:
			var gp: Vector3 = player.global_position
			p_state["pos"] = [gp.x, gp.y, gp.z]
			p_state["yaw"] = player.rotation.y
			p_state["hp"] = float(player.get("hp"))
			p_state["armor"] = float(player.get("armor"))

	var payload: Dictionary = {
		"version": 1,
		"slot_index": target_idx,
		"is_autosave": is_auto,
		"saved_at_unix": int(Time.get_unix_time_from_system()),
		"saved_at_text": dt_txt,
		"save_title": _resolve_current_save_title(custom_title),
		"district": current_district if current_district != "" else "OCEAN BEACH",
		"clock_days_passed": clock_days_passed,
		"clock_hours": clock_hours,
		"clock_minutes": clock_minutes,
		"weather_mode": weather_mode,
		"cash": cash,
		"bank_balance": bank_balance,
		"respect": respect,
		"total_kills": total_kills,
		"stunts_completed": stunts_completed,
		"stores_robbed": stores_robbed,
		"completion_pct": get_completion_percentage(),
		"vercetti_estate_owned": vercetti_estate_owned,
		"completed_missions": completed_missions.duplicate(),
		"hidden_packages_collected": hidden_packages_collected.duplicate(),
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


func trigger_autosave(reason_title: String = "") -> void:
	if not bool(user_settings.get("autosave", true)):
		return
	if _cli_self_test_path != "" or _cli_screenshot_path != "":
		return
	save_game_to_slot(0, true, reason_title)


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


func prepare_new_game_state() -> void:
	pending_save_to_apply.clear()
	cash = 0
	bank_balance = 0
	respect = 100
	total_kills = 0
	stunts_completed = 0
	stores_robbed = 0
	vercetti_estate_owned = false
	completed_missions.clear()
	hidden_packages_collected.clear()
	for i: int in range(properties.size()):
		var p: Dictionary = properties[i]
		p["owned"] = (String(p.get("id", "")) == "ocean_view_hotel")
		p["pending_income"] = 0
		properties[i] = p
	var t_prof: Dictionary = protagonist_profiles["tommy"]
	t_prof["hp"] = 100.0
	t_prof["armor"] = 50.0
	t_prof["outfit_idx"] = 0
	t_prof["sidearm_id"] = "pistol"
	t_prof["long_gun_id"] = "carbine"
	t_prof["trauma_kits"] = 2
	clear_wanted(false)
	active_mission_id = ""
	active_mission_title = ""
	active_mission_objective = ""
	active_mission_timer = -1.0
	phone_open = false
	world_map_open = false
	weapon_wheel_open = false
	focus_active = false
	focus_meter = 100.0
	stunt_cam_active = false
	fast_clock_cheat = false
	flying_cars_cheat = false
	grip_cheat = false
	amphibious_cheat = false
	clock_days_passed = 0
	set_clock_time(22, 0, 0)
	set_weather_mode("SUNNY", false, true)
	current_district = "OCEAN BEACH"
	radio_station_index = clampi(int(user_settings.get("default_radio_idx", 0)), 0, RADIO_STATIONS.size() - 1)
	_seed_initial_briefs()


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
	bank_balance = int(d.get("bank_balance", 0))
	respect = int(d.get("respect", 100))
	total_kills = int(d.get("total_kills", 0))
	stunts_completed = int(d.get("stunts_completed", 0))
	stores_robbed = int(d.get("stores_robbed", 0))
	vercetti_estate_owned = bool(d.get("vercetti_estate_owned", false))
	completed_missions.clear()
	for m_v: Variant in (d.get("completed_missions", []) as Array):
		completed_missions.append(String(m_v))
	hidden_packages_collected.clear()
	for pk_v: Variant in (d.get("hidden_packages_collected", []) as Array):
		hidden_packages_collected.append(int(pk_v))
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
				cur_p["pending_income"] = int(spd.get("pending_income", 0))
				properties[i] = cur_p
				break
	clock_days_passed = int(d.get("clock_days_passed", 0))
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


func apply_pending_save_if_any() -> void:
	if pending_save_to_apply.is_empty():
		return
	if player == null or not is_instance_valid(player):
		return
	var d: Dictionary = pending_save_to_apply
	pending_save_to_apply = {}
	var p_state: Dictionary = d.get("player_state", {}) as Dictionary
	var t_prof: Dictionary = protagonist_profiles["tommy"]
	t_prof["outfit_idx"] = clampi(int(p_state.get("outfit_idx", 0)), 0, 4)
	if player.has_method("apply_save_dict"):
		player.call("apply_save_dict", p_state)
	if city_root is ViceCityWorld:
		(city_root as ViceCityWorld).force_load_around(player.global_position)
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

